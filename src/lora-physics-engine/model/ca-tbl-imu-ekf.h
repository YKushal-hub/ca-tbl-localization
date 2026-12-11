/*
 * CaTblImuEkf -- the 5-state inertial filter [x, y, theta, b, s], ported from the local line on
 * 2026-10-16 (docs/LOCAL_LINE_INTEGRATION.md). It ESTIMATES the gyro bias b and stride scale s
 * from range fixes, where DC-1 (CaTblImuDeadReckoner, ca-tbl-imu-model.h) draws them and leaves
 * them unobserved.
 *
 * Standalone and NOT wired into CaTblPolicy here: it changes no scenario output. It is
 * exercised by scratch/ca_tbl_imu_validator.cc and gates G91 (closed forms, NEES) and G94
 * (a 1000 s outage). Wiring it into the policy, through Case B, Case D and the witness, is
 * listed as left in docs/LOCAL_LINE_INTEGRATION.md sect 4.
 */

#ifndef CA_TBL_IMU_EKF_H
#define CA_TBL_IMU_EKF_H

#include "ca-tbl-imu-sensor-model.h"

#include <array>
#include <cstdint>
#include <cmath>
#include <deque>
#include <map>
#include <vector>

namespace ns3
{

// Forward-declared, not included: ca-tbl-policy.h includes this header (--imuFilter=ekf5).
// Only references are taken here; ca-tbl-imu-ekf.cc includes the full definition.
struct CaTblRangeMeasurement;

/** --nisLog: one filter update as the filter saw it, against the state BEFORE that update.
 *  path 0 = scalar range (dof 1; innov = measured - predicted range, S its innovation variance);
 *  path 1 = position fix (dof 2; innov = the innovation's norm, S = trace of its covariance).
 *  ctx: 0 the policy's cycle update, 1 a sparse pair (--sparseRangeGeometry), 2 the TDoA/aux position fix,
 *  3 the driver's sparse Case A/B position fix, 4 the driver's IMU-anchor position fix. */
struct CaTblNisRec
{
    uint8_t path = 0;
    uint8_t ctx = 0;
    uint8_t tier = 255;
    uint8_t src = 0;
    uint8_t gated = 0; //!< the update was skipped by a gate / not fused
    uint16_t anchorId = 0;
    double innov = 0.0;
    double S = 0.0;
    double nis = 0.0;
    double winRms = 0.0; //!< the last window solve's rms residual, as of this record
    double trP = 0.0;    //!< trace of the position covariance before the update
};

/**
 * \brief C3: range-only EKF whose predict step is IMU dead reckoning.
 *
 * State [x, y, theta, b, s]:
 *   theta  offset between the IMU's integrated heading and the map heading, rad
 *   b      gyro bias, rad/s
 *   s      stride-model scale error, fraction
 *
 * None of theta, b or s is measured. They become observable through the position
 * corrections range updates make: a heading offset bends the dead-reckoned path
 * sideways, a stride error stretches it along track.
 *
 * WHY s IS A STATE AND NOT PROCESS NOISE. The stride scale error is one number for
 * the whole run. Modelled as white noise it would grow like sqrt(n) when it really
 * grows like n: at the nominal 3 % over a 120 s outage the filter would claim
 * 0.78 m along-track against a true 5.4 m -- seven times overconfident on exactly
 * the cycles where a fix returns after a gap. An overconfident prior there makes
 * the integrity check fire on a correct fix. The same argument puts b in the state.
 *
 * A separate class rather than a mode of CaTblEkf so the constant-velocity filter's
 * code -- and therefore every committed result -- is not touched at all.
 */
class CaTblImuEkf
{
  public:
    static const int N = 5;

    CaTblImuEkf();

    /** All cross-covariances zero; theta = b = s = 0 with the given variances. */
    void Init(double x,
              double y,
              double posVar,
              double thetaVar,
              double biasVar,
              double strideVar);

    /**
     * Dead-reckoning prediction from one cycle of IMU output. Stores the prior.
     *
     *   theta' = theta + b dt                 bias accumulates into heading
     *   phi    = rawHeading - theta'          map heading of this cycle's step
     *   D      = dist / (1 + s)               stride-corrected distance
     *   x' = x + D cos(phi),  y' = y + D sin(phi),  b' = b,  s' = s
     *
     * \param qStep2   per-step stride noise variance along the direction of travel,
     *                 m^2 (the per-RUN scale error is the state s, not noise)
     * \param qTheta2  variance added to theta this cycle, rad^2. It moves the
     *                 position through phi, so it is propagated with the heading
     *                 Jacobian rather than added to the position block alone
     * \param qBias2   random-walk variance added to b, (rad/s)^2
     */
    void Predict(double dt,
                 double distM,
                 double rawHeadingRad,
                 double qStep2,
                 double qTheta2,
                 double qBias2);

    /**
     * The same motion model as Predict(), propagated with sigma points instead of the
     * Jacobian. Under heading uncertainty the dead-reckoned position is curved -- a heading
     * error rotates the path, and the along-track shortening L(1 - cos d) is second-order,
     * which the Jacobian drops. Sigma points in theta carry it through every cycle.
     * Symmetric set, 2N points, weights 1/(2N). Process noise is added as in Predict().
     */
    void PredictUnscented(double dt,
                          double distM,
                          double rawHeadingRad,
                          double qStep2,
                          double qTheta2,
                          double qBias2);

    /**
     * A cycle with no displacement: theta' = theta + b dt with its variance grown by qTheta2 and the
     * bias's, the position unmoved but given posVar2 per axis (the dwell noise). The prior is
     * re-snapshotted, as every prediction does.
     */
    void PredictDwell(double dt, double qTheta2, double qBias2, double posVar2);

    /** REINIT recovery: new position and variance; theta, b, s and their block kept. */
    void ReinitPosition(double x, double y, double posVar);

    /** --imuMagSigmaDeg: a direct reading z of the heading offset theta with variance r (a magnetometer's
     *  raw-minus-magnetic heading). Scalar update, H = e_theta, innovation wrapped to (-pi, pi]. */
    void FuseHeading(double z, double r);

    /** Set the position and its full 2x2 covariance, as CaTblEkf::SetPositionCov does for
     *  --acquireParticles' handover. Position's cross-covariance with theta, b and s is zeroed:
     *  the cloud says nothing about them, and what the filter has learned of them is kept. */
    void SetPositionCov(double x, double y, double pxx, double pxy, double pyy);

    /** DD 29 --acquireSideOfRoad: reflect the position across the line a x + b y + c = 0, with the position rows and
     *  columns of P mapped by the reflection R = I - 2 n n' (n the unit normal). Ranges to anchors on the line are
     *  identical at both points, so this moves no likelihood they carry; the window is cleared (its path was the
     *  mirror's). Heading, bias and stride are kept. */
    void ReflectAcross(double a, double b, double c);

    /** --relayNisInflate: running mean (EWMA, weight 0.02) of the range updates' NIS, nu^2 / S,
     *  exactly as CaTblEkf's. Observation only: the update's arithmetic is unchanged. */
    void EnableNisTracking() { m_trackNis = true; }
    /** --nisLog: append one record per filter update (range, or position fix) to *sink; nullptr (default) logs nothing.
     *  Observation only: nothing the update computes reads these. ctx labels who is fusing (set by the policy). */
    /** --lostModeInflate (LOST-1; default off, then nothing below is read or written by an update).
     *  DETECTOR. Over the last kLostN = 10 ungated range updates of this filter (every source), count those whose NIS
     *  exceeds kLostChi = 6.635 = chi^2_1(0.99). Fire when the count is >= kLostK = 3.
     *  DERIVATION. Under a consistent filter a range's NIS is chi^2_1, so P(NIS > 6.635) = 1 %; measured on the BEN
     *  A_cur tracking seeds (3202-3204) the exceedance is ~2 % (868 MHz 5 %, 2.4 GHz 1-2 %: tails heavier than chi^2).
     *  P(>= 3 of 10 | p = 0.02) = 8.6e-4, ~1e-3 per update; with p = 0.01 it is 1.1e-4. On the persistently lost
     *  seeds 2.4 GHz exceedance is 42-58 %, P(>= 3 of 10) ~ 0.9. A count is used, not a mean, because the mean of
     *  NIS is dominated by its heavy tail (mean10 > chi^2_10(0.99)/10 false-alarmed in 5.6 % of tracking cycles).
     *  DISCLOSURE. This FORM (a sign test) was chosen AFTER the Phase A analysis on BEN seeds 3201-3214; the constants
     *  10, 6.635, 3 were fixed before any run of it and are not to be changed after one. It will not catch
     *  seed-3206-type drift (100-300 m errors with near-calibrated NIS).
     *  ACTION. Re-open the position covariance to the acquisition prior: Pxx, Pyy <- max(current, the variance the filter
     *  was Init()-ed with), Pxy <- 0, position's cross-covariance with theta, b, s zeroed (as SetPositionCov does, which
     *  keeps P positive semi-definite); the estimate is kept. The window smoother is cleared (as ReinitPosition and
     *  SetPositionCov do): otherwise its next solve replaces P by the window's own marginal and undoes the re-opening.
     *  REFRACTORY. The count restarts from empty; 10 new updates must accrue before it can fire again.
     *  Applies to every CaTblPolicy filter configured with the flag (every arm, every measured node), under
     *  --imuFilter=ekf5 only. */
    void SetLostMode(bool on) { m_lostOn = on; }
    uint64_t LostModeFirings() const { return m_lostFired; }
    static constexpr int kLostN = 10;
    static constexpr double kLostChi = 6.635;
    static constexpr int kLostK = 3;
    void SetNisLog(std::vector<CaTblNisRec>* sink) { m_nisLog = sink; }
    void SetNisCtx(int ctx) { m_nisCtx = ctx; }
    double NisMean() const { return m_nisN > 0 ? m_nisMean : 1.0; }

    /**
     * Process noise for one cycle, from the ASSUMED sensor parameters only -- never
     * from a realised error. One definition, used by the policy and by the validator's
     * consistency test, so the thing tested is the thing that runs.
     *
     *   qTheta2 = N^2 dt + (scale_err * turn)^2   angle random walk, plus scale factor
     *                                            acting on this cycle's rotation
     *   qStep2  = step_err^2 * L * dist           per-step stride noise; the per-run
     *                                            scale error is the state s, not noise
     *   qBias2  = sigma_gm^2 (1 - exp(-2 dt/tau)) Gauss-Markov increment, applied as a
     *                                            random walk: never decays where the
     *                                            true process does, so it errs wide
     *
     * \param turnRad  rotation this cycle as the tag sees it (raw heading change)
     */
    static void ProcessNoise(const CaTblImuSensorParams& p,
                             double dt,
                             double distM,
                             double turnRad,
                             double& qStep2,
                             double& qTheta2,
                             double& qBias2);

    void Update(const std::vector<CaTblRangeMeasurement>& meas,
                const std::vector<double>& varM2);
    void RevertToPrior();
    void InflatePos(double factor);
    double X() const { return m_x[0]; }
    double Y() const { return m_x[1]; }
    double TracePos() const { return m_P[0][0] + m_P[1][1]; }
    double PriorX() const { return m_xPrior[0]; }
    double PriorY() const { return m_xPrior[1]; }
    double MahalanobisFromPrior(double zx, double zy) const;
    double MahalanobisFromPriorWithR(double zx,
                                     double zy,
                                     double rxx,
                                     double rxy,
                                     double ryy) const;
    void PosCov(double& pxx, double& pxy, double& pyy) const
    {
        pxx = m_P[0][0];
        pxy = m_P[0][1];
        pyy = m_P[1][1];
    }

    // --- The rest of the interface CaTblPolicy uses on its filter (--imuFilter=ekf5) ---
    // Each mirrors the constant-velocity CaTblEkf's method of the same name over five states;
    // a position observation corrects theta, b and s through their covariance with position.

    /** Fuse an absolute position with isotropic variance (CaTblEkf::FusePosition). Leaves the
     *  stored prior alone, as that one does. Ends a coast. */
    void FusePosition(double zx, double zy, double varM2);
    /** NIS of a position observation with covariance R against the current state, or -1. */
    double PositionNis(double zx, double zy, double rxx, double rxy, double ryy) const;
    /** Fuse a position with a full 2x2 covariance; false (nothing changed) if R or S is bad. */
    bool FusePositionCov(double zx, double zy, double rxx, double rxy, double ryy);
    double Pxx() const { return m_P[0][0]; }
    double Pxy() const { return 0.5 * (m_P[0][1] + m_P[1][0]); }
    double Pyy() const { return m_P[1][1]; }
    /** Any covariance element, read only (the unit suite's CONSIDER cases). */
    double Cov(int i, int j) const { return m_P[i][j]; }
    /** Velocity is not a state here: the last prediction's displacement over its dt. */
    double Vx() const { return m_vx; }
    double Vy() const { return m_vy; }

    // --- N.33: robustness of the sensor states to bad fixes (default off: mode 0) ---------
    // Bad fixes -- a range to a stale pseudo-anchor, an NLOS excess -- reach theta, b and s
    // through their covariance with position, and can rotate the heading estimate until the
    // filter dead-reckons the wrong way and never recovers (EKF5-PRESET: every catastrophic
    // seed had a final heading error > 0.3 rad). Bits, combinable:
    //   GATE     skip a range whose innovation NIS > gate1 (chi^2_1 0.999 = 10.83), a position
    //            fix whose NIS > gate2 (chi^2_2 0.999 = 13.82)
    //   PROTECT  when the fix as a whole is inconsistent with the prior (mean range NIS >
    //            protect1 = 6.63, or position NIS > protect2 = 9.21), update position only:
    //            zero gain on theta, b, s; Joseph-form covariance, valid for that gain
    //   RECOVER  if a majority of a fix's ranges fail the gate on recoverAfter consecutive
    //            fixes, the FILTER is presumed wrong, not the ranges: reopen position and
    //            heading variance and take that fix ungated -- so gating cannot lock it out
    // Mode 0 runs exactly the original arithmetic. All thresholds OURS except the chi^2 values.
    static const int ROBUST_GATE = 1;
    static const int ROBUST_PROTECT = 2;
    static const int ROBUST_RECOVER = 4;
    // CONSIDER  a range update with fewer than 3 ranges cannot observe heading, bias or scale
    //           (one range fixes a circle, two a pair of points): a Schmidt (consider) update --
    //           zero gain on theta, b, s, Joseph covariance, so their uncertainty is kept and
    //           carried in P but no single-range innovation is spent learning them.
    static const int ROBUST_CONSIDER = 8;
    void SetRobust(int mode) { m_robust = mode; }
    /** --ekf5StateBounds: estimate projection onto the physically admissible region (Simon & Chia 2002): after
     *  every update the gyro bias and stride scale are clamped to +/- k times their prior sigmas. A 34 % stride
     *  error is not a step estimator's; letting the linear update put the scale there converts a position
     *  inconsistency into a dead-reckoning runaway. k <= 0 (default): no projection. */
    void SetStateBounds(double k, double sigmaB, double sigmaS) { m_bndK = k; m_bndB = sigmaB; m_bndS = sigmaS; }
    /** DD 33 --ekf5CoarsePosOnly: an 868 MHz range (tier 0) corrects position only. Heading, gyro bias and stride
     *  scale are consider states for it (Schmidt-Kalman: zero gain, covariance updated in the general-gain form), and
     *  it is kept out of the sliding window, so a kilometre-scale RSSI error cannot be explained away through the
     *  walking model. Off (default): every range updates every state, as before. */
    void SetCoarsePosOnly(bool on) { m_coarsePosOnly = on; }
    uint64_t CoarsePosOnlyApplied() const { return m_coarseN; }
    uint64_t BoundsApplied() const { return m_bndN; }
    /** --ekf5FinderConsider: each finder's GNSS position offset is a Schmidt consider parameter -- not
     *  estimated, but its covariance var I and its cross-covariance with the state are carried, so ranges to
     *  the same offset finder are not fused as independent. Off (default): ranges are fused as given. */
    void SetFinderConsider(bool on, double var) { m_consOn = on; m_consVar = var; }
    void SetPeerSplitCi(bool on) { m_peerSci = on; } //!< DD 57
    bool m_peerSci = false;
    double m_sciW = 1.0;       //!< the last omega
    uint64_t m_sciN = 0;       //!< peer ranges fused by split covariance intersection
    uint64_t m_sciSkipped = 0; //!< peer ranges that could not shrink tr(P) and were not fused
    //! DD 57: choose omega and scale P by 1/omega; returns the variance to fuse with, or < 0 when the range adds nothing.
    __attribute__((noinline)) double SplitCiScale(double H0, double H1, double varM2, double relayVar);
    uint64_t ConsiderUpdates() const { return m_consN; }
    /** --ekf5RelayGate: a RELAYED range (anchored on another node's estimate) whose NIS against this filter's
     *  prior exceeds chi^2_1(0.999) = 10.83 is not fused. Only that class: the filter's own ranges are never
     *  gated, so it cannot lock itself out. Off (default): every range is fused. */
    void SetRelayGate(bool on) { m_relayGate = on; }
    uint64_t RelayGated() const { return m_relayGated; }
    uint64_t RelaySeen() const { return m_relaySeen; }
    /** --ekf5Iterate (TECH_DEBT N.58): the iterated EKF update (IEKF) in its Gauss-Newton form (Bell & Cathey,
     *  IEEE TAC 38(2), 1993). A cycle's whole range set is applied from the prior, linearised at a fixed point
     *  instead of at the running state. The first pass uses the prior position, and each later pass the
     *  previous pass's posterior position. It stops when the posterior moves less than tolM, or after
     *  maxPasses. With a fixed linearisation point a sequential scalar update of the linearised model equals
     *  the batch update, so every update path (plain, finder consider, relay gate, robust) iterates unchanged.
     *  Only the point at which each range is linearised moves. Position-only observations are linear and are
     *  not iterated. maxPasses <= 0 (default): the original sequential update, arithmetic untouched. */
    void SetIterate(int maxPasses, double tolM) { m_iterMax = maxPasses; m_iterTol = tolM; }
    /** --ekf5Window (TECH_DEBT N.62): a sliding-window smoother over the last W cycles of what this filter was given
     *  -- IMU increments, the ranges it fused with their variances, magnetometer headings, position fixes. After each
     *  range update the window is solved jointly (Gauss-Newton, Levenberg-damped) for the path, the heading offset at
     *  the window's start, the gyro bias, the stride scale and, under --ekf5FinderConsider, each finder's offset; the
     *  filter's state and covariance are then replaced by the solution at the newest cycle (its marginal from the
     *  inverse normal matrix). The window never takes the FILTER's posterior as a prior -- that posterior, possibly
     *  overconfident, is what locks a one-anchor geometry onto the wrong side. When a cycle leaves the window its
     *  factors are marginalised (Schur complement at the last solution) into a prior on the next cycle, so the
     *  window keeps what it learned without counting anything twice. Priors on b and s are
     *  the sensor model's (biasSigma, scaleSigma). Cleared whenever the position is reset (Init, SetPositionCov,
     *  ReinitPosition). W <= 0 (default): off, nothing is buffered. */
    void SetWindow(int cycles, int minCycles, double biasSigma, double scaleSigma)
    {
        m_winW = cycles;
        m_winMin = minCycles;
        m_winBiasSigma = biasSigma;
        m_winScaleSigma = scaleSigma;
    }
    /** DD 59 --ekf5WindowThetaWalk: the window carries heading per cycle, with the angle random walk the filter's own
     *  prediction has. Off: heading is a straight line over the window and its prior, unchanged. */
    void SetWindowThetaWalk(bool on) { m_winWalk = on; }
    uint64_t WindowSolves() const { return m_winSolves; }
    uint64_t WindowFailures() const { return m_winFails; }
    //! DD 79 --acquireMirrorTest (v4): every 20th full-window solve, a likelihood-ratio test against the reflected trajectory.
    void SetMirrorTest(bool on) { m_mirOn = on; }
    uint64_t MirrorTests() const { return m_mirTests; }
    uint64_t MirrorFlips() const { return m_mirFlips; }
    //! DD 79 v6 diagnostics (report only): largest statistic seen, and tests above v5's flat chi2_1(0.999) = 10.83.
    double MirrorMaxStat() const { return m_mirMaxStat; }
    uint64_t MirrorOverFlat() const { return m_mirOverFlat; }
    //! DD 79 v7 diagnostics: tests skipped because the ranges already separate the sides (C2), and tests voided because the
    //! reflected solve did not converge to the mirror root (C3).
    uint64_t MirrorSkipNotAmbiguous() const { return m_mirSkipAmb; }
    uint64_t MirrorVoidNotMirror() const { return m_mirVoidRoot; }
    //! DD 79 v9 diagnostic: tests that passed C3 and the threshold but were blocked by C4 (no motion evidence).
    uint64_t MirrorBlockNoMotion() const { return m_mirBlockMotion; }
    double WindowLastRms() const { return m_winLastRms; }
    uint64_t IteratedUpdates() const { return m_iterUpdates; }
    uint64_t IteratedPasses() const { return m_iterPasses; }
    uint64_t IteratedUnconverged() const { return m_iterUnconv; }
    //! Diagnostics only (the validator's wrong-start case): set the heading-offset state.
    void ForceHeadingOffsetForTest(double th) { m_x[2] = th; SnapshotPrior(); }
    int Robust() const { return m_robust; }
    uint64_t RobustGated() const { return m_nGated; }
    uint64_t RobustProtected() const { return m_nProtected; }
    uint64_t RobustRecoveries() const { return m_nRecoveries; }
    uint64_t RobustConsidered() const { return m_nConsidered; }

    double HeadingOffset() const { return m_x[2]; }
    double GyroBias() const { return m_x[3]; }
    double StrideScale() const { return m_x[4]; }

    /**
     * Moment-matched coasting. A heading error d rotates the whole dead-reckoned path since
     * the last fix, and the along-track consequence is second order -- E[cos d] = exp(-s^2/2),
     * Var(cos d) = (1 + exp(-2 s^2))/2 - exp(-s^2) -- so the Jacobian drops it, and the filter
     * is overconfident once the heading sigma s is no longer small (report/IMU_PRIOR_RESULT.md
     * §3). With this on, after every Predict() the position mean is pulled back along the path
     * by |path|(1 - exp(-s^2/2)) and the along-track variance gains |path|^2 Var(cos d), both
     * applied incrementally and both reset by the next range update. The heading error is
     * treated as common to the whole path at its CURRENT variance, which over-states the early
     * part -- conservative by construction. Added variance is PSD, so P stays positive definite.
     */
    void SetMomentMatched(bool on) { m_mm = on; }
    //! Apply the variance correction only and leave the mean on the straight dead-reckoned
    //! path (diagnostic switch; the mean shrink uses the current heading sigma for the whole
    //! path, which over-corrects its early part).
    void SetMomentMatchedMeanShift(bool on) { m_mmShift = on; }
    double Var(int i) const { return m_P[i][i]; }

  private:
    void SnapshotPrior();
    void Symmetrise();

    double m_x[N];
    double m_P[N][N];
    double m_xPrior[N];
    double m_PPrior[N][N];

    void MomentMatch();
    void ResetCoast();
    bool m_mm = false;
    bool m_mmShift = true;
    double m_pathX = 0.0;    //!< dead-reckoned displacement since the last range update
    double m_pathY = 0.0;
    double m_shiftX = 0.0;   //!< mean correction already applied this outage
    double m_shiftY = 0.0;
    double m_varApplied = 0.0; //!< along-track variance already added this outage
    double m_vx = 0.0;         //!< last prediction's displacement / dt (Vx())
    double m_vy = 0.0;
    int m_robust = 0;
    uint32_t m_badStreak = 0;
    uint64_t m_nGated = 0;
    uint64_t m_nProtected = 0;
    uint64_t m_nRecoveries = 0;
    uint64_t m_nConsidered = 0;
    struct ConsAnchor
    {
        double X[N][2] = {}; //!< cross-covariance state x anchor offset
    };
    bool m_consOn = false;
    double m_bndK = 0.0;
    bool m_coarsePosOnly = false; //!< DD 33
    uint64_t m_coarseN = 0;       //!< DD 33: tier-0 updates applied position-only
    double m_bndB = 0.0;
    double m_bndS = 0.0;
    uint64_t m_bndN = 0;
    void ApplyBounds();
    void UpdateBody(const std::vector<CaTblRangeMeasurement>& meas, const std::vector<double>& varM2);
    void FuseHeadingBody(double z, double r);
    bool FusePositionCovBody(double zx, double zy, double rxx, double rxy, double ryy);
    void FusePositionBody(double zx, double zy, double varM2);
    // --ekf5Window: one record per cycle, opened by a prediction.
    struct WinRange
    {
        double ax, ay, r, var;
        int finder; //!< anchor id when the range is to a finder under consider, else -1
    };
    struct WinCycle
    {
        double th = 0.0; //!< DD 59: heading offset at this cycle (--ekf5WindowThetaWalk)
        double dt = 0.0, dist = 0.0, raw = 0.0, qStep2 = 0.0, qTheta2 = 0.0, dwellVar = 0.0;
        bool dwell = false;
        bool hasMag = false;
        double magZ = 0.0, magR = 0.0;
        std::vector<WinRange> ranges;
        std::vector<std::array<double, 5>> fixes; //!< zx, zy, rxx, rxy, ryy
        double x = 0.0, y = 0.0;                  //!< initial guess: the last solution, else the filter's mean
        bool solved = false;
    };
    int m_winW = 0;
    bool m_mirOn = false;      //!< DD 79
    uint64_t m_mirCount = 0;   //!< DD 79: full-window solves seen
    uint64_t m_mirTests = 0;   //!< DD 79
    uint64_t m_mirFlips = 0;   //!< DD 79
    double m_mirMaxStat = -1.0; //!< DD 79 v6 diagnostic; -1 = no finite test yet
    uint64_t m_mirOverFlat = 0; //!< DD 79 v6 diagnostic
    //! DD 79 v6: counts the test and returns whether the cost drop ca - cb clears the k-th test's alpha-spending threshold.
    bool MirrorDecide(double ca, double cb);
    uint64_t m_mirSkipAmb = 0;  //!< DD 79 v7 diagnostic (C2)
    uint64_t m_mirVoidRoot = 0; //!< DD 79 v7 diagnostic (C3)
    uint64_t m_mirBlockMotion = 0; //!< DD 79 v9 diagnostic (C4)
    double m_mirThr = 0.0;         //!< DD 79 v9: the k-th threshold of the last MirrorDecide (C4 uses the same one)
    //! DD 79 v8: the joint-mirror line (through two window points, fixed anchors or finder effective positions, minimising the
    //! jointly reflected range + offset-prior cost J1), whether the mirror is not rejected (J1 <= J0 + kGate1), and the
    //! reflected finder offsets vb starts from. False if no line exists.
    bool MirrorLine(const std::map<int, int>& fidx, int iC, const std::vector<double>& x, int W, double& nx, double& ny,
                    double& lc, bool& ambiguous, std::vector<double>& offB) const;
    //! DD 79 v7 C3, then v6's MirrorDecide: reflect only if vb converged to the mirror root and the cost drop clears alpha_k.
    //! v9 C4: ma, mb are the motion terms alone (odometry incl. dwell, heading walk, magnetometer) at va and vb.
    bool MirrorAccept(const std::vector<double>& va, const std::vector<double>& vb, int W, double nx, double ny, double lc,
                      double ca, double cb, double ma, double mb);
    int m_winMin = 8;
    double m_winBiasSigma = 0.0;
    double m_winScaleSigma = 0.0;
    std::deque<WinCycle> m_win;
    double m_winTheta0 = 0.0, m_winB = 0.0, m_winS = 0.0; //!< last solution's sensor states
    bool m_winHaveSol = false;
    uint64_t m_winSolves = 0, m_winFails = 0;
    double m_winLastRms = 0.0;
    // Marginalisation prior on the window's first cycle: 0.5 d'L d + beta'd, d = (p0x, p0y, theta0, b, s, offsets of
    // m_winPriorF in order) - mu. Built by Schur complement when a cycle leaves the window, so its factors are kept
    // exactly once (linearised at the solution it was dropped at).
    bool m_winWalk = false; //!< DD 59
    void WinMarginaliseFrontWalk();
    void WinSolveWalk();
    bool m_winPriorOn = false;
    std::vector<int> m_winPriorF;
    std::vector<double> m_winPriorMu, m_winPriorL, m_winPriorBeta;
    std::map<int, std::array<double, 2>> m_winOff; //!< last solution's finder offsets
    void WinOpen(double dt, double dist, double raw, double qStep2, double qTheta2, bool dwell, double dwellVar);
    void WinMarginaliseFront();
    void WinClear()
    {
        m_win.clear();
        m_winHaveSol = false;
        m_winPriorOn = false;
        m_winOff.clear();
    }
    void WinSolve();
    // --ekf5Iterate. While m_linOn, every range is linearised at (m_linX, m_linY): h(x) ~ h(lin) + H (x - lin).
    int m_iterMax = 0;
    double m_iterTol = 0.01;
    uint64_t m_iterUpdates = 0;
    uint64_t m_iterPasses = 0;
    uint64_t m_iterUnconv = 0;
    bool m_linOn = false;
    double m_linX = 0.0;
    double m_linY = 0.0;
    void UpdateIterated(const std::vector<CaTblRangeMeasurement>& meas, const std::vector<double>& varM2);
    /** The relative position used to linearise a range to (ax, ay): the state's, or the fixed point. */
    void LinDelta(double ax, double ay, double& dx, double& dy) const
    {
        dx = (m_linOn ? m_linX : m_x[0]) - ax;
        dy = (m_linOn ? m_linY : m_x[1]) - ay;
    }
    /** The linearised model's predicted range at the CURRENT state, given h(lin) = r and gradient H = (h0, h1).
     *  Without a fixed point the state is the linearisation point, so the prediction is r itself. */
    double LinPred(double r, double h0, double h1) const
    {
        return m_linOn ? r + h0 * (m_x[0] - m_linX) + h1 * (m_x[1] - m_linY) : r;
    }
    bool m_relayGate = false;
    uint64_t m_relayGated = 0;
    uint64_t m_relaySeen = 0;
    double m_consVar = 4.0;
    uint64_t m_consN = 0;
    std::map<uint16_t, ConsAnchor> m_cons;
    std::map<uint16_t, ConsAnchor> m_consPrior;
    void ConsAfterGain(const double* K, int nK, const double* HP); //!< X_b -= K (H X_b), every anchor
    void ConsAfterTransition(const double F[N][N]);
    void UpdateConsider(const std::vector<CaTblRangeMeasurement>& meas, const std::vector<double>& varM2);
    bool m_lostOn = false;
    bool m_lostPending = false;
    uint64_t m_lostFired = 0;
    double m_initVar = 1e4; //!< the position variance Init() seeded: the acquisition prior
    std::array<uint8_t, kLostN> m_lostBuf{};
    int m_lostCount = 0; //!< entries held (<= kLostN)
    int m_lostHead = 0;
    void NoteLost(double nis); //!< no-op unless m_lostOn
    void ApplyLostMode();
    std::vector<CaTblNisRec>* m_nisLog = nullptr;
    int m_nisCtx = 0;
    void LogRange(const CaTblRangeMeasurement& m, double innov, double S, bool gated);
    void LogPosition(double nis, double dxm, double dym, double trR, bool fused);
    bool m_trackNis = false;
    double m_nisMean = 1.0;
    uint64_t m_nisN = 0;
    void NoteNis(double v)
    {
        if (m_trackNis && std::isfinite(v))
        {
            m_nisMean = (m_nisN == 0) ? v : 0.98 * m_nisMean + 0.02 * v;
            ++m_nisN;
        }
    }
    void UpdateRobust(const std::vector<CaTblRangeMeasurement>& meas, const std::vector<double>& varM2);
    bool FusePositionCovRobust(double zx, double zy, double rxx, double rxy, double ryy);
    void JosephScalar(const double H[5], const double K[5], double r);
    bool NoteFixVerdict(bool majorityOut);
    void FuseAxis(int axis, double z, double varM2);
};

} // namespace ns3

#endif // CA_TBL_IMU_EKF_H
