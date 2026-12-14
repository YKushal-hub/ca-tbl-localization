/*
 * ZG-1 --benefitZeroGainCheapest: unit fixture. A node on 868 MHz under the benefit rule with no 2.4 GHz anchor in reach
 * (zero predicted gain on every tier) escalates to 2.4 GHz only when its MEASURED per-cycle energy there is below its
 * measured per-cycle energy on 868 MHz, each from >= 10 cycles, and only with the flag on.
 */
#include "ns3/ca-tbl-policy.h"
#include "ns3/core-module.h"

#include <iostream>
#include <vector>

using namespace ns3;

static int g_pass = 0;
static int g_fail = 0;

static void
Check(bool ok, const char* what)
{
    if (ok)
    {
        ++g_pass;
        std::cout << "  ok    " << what << "\n";
    }
    else
    {
        ++g_fail;
        std::cout << "  FAIL  " << what << "\n";
    }
}

static CaTblPolicy
MakeRs(bool flag, double sigma, bool escOnly = false)
{
    CaTblPolicyConfig cfg;
    cfg.benefitReachSigmaEscOnly = escOnly;
    cfg.mode = CA_TBL_MODE_FULL;
    cfg.benefitLambda = 100.0;
    cfg.benefitReachSigma = flag;
    CaTblPolicy p;
    p.Configure(cfg);
    p.Initialize(0.0, 0.0, sigma, 5.0);
    return p;
}

static CaTblPolicy
Make(bool flag)
{
    CaTblPolicyConfig cfg;
    cfg.mode = CA_TBL_MODE_FULL;
    cfg.benefitLambda = 100.0;
    cfg.benefitZeroGainCheapest = flag;
    CaTblPolicy p;
    p.Configure(cfg);
    p.Initialize(0.0, 0.0, 20.0, 5.0);
    return p;
}

// n cycles of `cost` joules attributed to `tier`
static void
Feed(CaTblPolicy& p, CaTblTier tier, int n, double cost, double& total)
{
    for (int i = 0; i < n; ++i)
    {
        total += cost;
        p.NoteCumulativeEnergy(tier, total);
    }
}

static CaTblRangeMeasurement
R(double x, double y, double r)
{
    CaTblRangeMeasurement m;
    m.anchorX = x;
    m.anchorY = y;
    m.rangeM = r;
    m.sigmaM = 8.0;
    return m;
}

// three anchors 400-500 m away: the 868 MHz tier delivers (>= 3 ranges, so the node is not on the blind path), none is inside
// the 2.4 GHz radius, so the predicted gain of 2.4 GHz and of UWB is zero.
static std::vector<CaTblRangeMeasurement>
Far()
{
    return {R(500.0, 0.0, 500.0), R(0.0, 450.0, 450.0), R(-400.0, 0.0, 400.0)};
}

// two anchors in reach (positive predicted gain, but fewer than the 3 the existing rule needs) and one far one.
static std::vector<CaTblRangeMeasurement>
TwoNear()
{
    return {R(90.0, 0.0, 90.0), R(0.0, 90.0, 90.0), R(-400.0, 0.0, 400.0)};
}

// TP-1 --twoPhaseFlatUntilLock. mode FULL under the benefit rule; `ft` builds the FIXED_THRESHOLD comparator on the same inputs.
static CaTblPolicy
MakeTp(bool flag, double sigma, CaTblPolicyMode mode = CA_TBL_MODE_FULL)
{
    CaTblPolicyConfig cfg;
    cfg.mode = mode;
    cfg.benefitLambda = (mode == CA_TBL_MODE_FULL) ? 100.0 : 0.0; // the pilot hands lambda to the CA arm only
    cfg.twoPhaseFlatUntilLock = flag;
    cfg.fixedVarThresholdM2 = 400.0; // so that the process-noise floor of tr(P) (~70 m^2 here) is under the demotion threshold 200
    CaTblPolicy p;
    p.Configure(cfg);
    p.Initialize(0.0, 0.0, sigma, 5.0);
    return p;
}

// three anchors inside the 2.4 GHz radius: the benefit rule escalates (3 in reach); FT's variance trigger does not once P is small.
static std::vector<CaTblRangeMeasurement>
ThreeNear()
{
    return {R(90.0, 0.0, 90.0), R(0.0, 90.0, 90.0), R(-90.0, 0.0, 90.0)};
}

static std::vector<CaTblRangeMeasurement>
Weak()
{
    auto v = Far();
    for (auto& m : v)
    {
        m.sigmaM = 1.0e5;
    }
    return v;
}

// RS-2 --caFilterReseed fixtures
static CaTblPolicy
MakeRs2(bool flag, double x0, double y0, CaTblPolicyMode mode = CA_TBL_MODE_FULL)
{
    CaTblPolicyConfig cfg;
    cfg.mode = mode;
    cfg.imuFilterEkf5 = true;
    cfg.caFilterReseed = flag;
    CaTblPolicy p;
    p.Configure(cfg);
    p.Initialize(x0, y0, 5.0, 1.0);
    return p;
}
static std::vector<CaTblRangeMeasurement>
RangesFrom(const std::vector<std::pair<double, double>>& anchors, double px, double py, double bias = 0.0)
{
    std::vector<CaTblRangeMeasurement> v;
    for (const auto& a : anchors)
    {
        CaTblRangeMeasurement m = R(a.first, a.second, std::hypot(px - a.first, py - a.second) + bias);
        m.tier = CA_TBL_TIER_2P4; // RS-2 uses only 2.4 GHz / UWB ranges to static anchors: the defaults are such ranges
        m.sourceKind = CA_TBL_SRC_SURVEYED_GATEWAY;
        v.push_back(m);
    }
    return v;
}
// a range of another kind: 868 MHz RSSI (sigma 1000 m), a peer, or a finder
static CaTblRangeMeasurement
Other(double ax, double ay, double px, double py, uint8_t tier, uint8_t kind, double sigma)
{
    CaTblRangeMeasurement m = R(ax, ay, std::hypot(px - ax, py - ay));
    m.tier = tier;
    m.sourceKind = kind;
    m.sigmaM = sigma;
    return m;
}

int
main(int argc, char* argv[])
{
    CommandLine cmd;
    cmd.Parse(argc, argv);
    std::cout << "ZG-1 benefitZeroGainCheapest suite\n\n";
    double tot = 0.0;
    {
        CaTblPolicy p = Make(true);
        Feed(p, CA_TBL_TIER_868, 11, 0.0195, tot);
        Feed(p, CA_TBL_TIER_2P4, 11, 0.0150, tot);
        CaTblDecision d = p.Step(2.5, Far(), 0, 3, 3, 7u);
        Check(d.escalated && p.GetActiveTier() == CA_TBL_TIER_2P4 && p.ZeroGainEscalations() == 1,
              "zero gain on every tier, 2.4 GHz measured cheaper: escalates 868 -> 2.4 and counts it");
    }
    tot = 0.0;
    {
        CaTblPolicy p = Make(true);
        Feed(p, CA_TBL_TIER_868, 11, 0.0150, tot);
        Feed(p, CA_TBL_TIER_2P4, 11, 0.0195, tot);
        CaTblDecision d = p.Step(2.5, Far(), 0, 3, 3, 7u);
        Check(!d.escalated && p.GetActiveTier() == CA_TBL_TIER_868 && p.ZeroGainEscalations() == 0,
              "zero gain, 868 MHz measured cheaper: stays");
    }
    tot = 0.0;
    {
        CaTblPolicy p = Make(true);
        Feed(p, CA_TBL_TIER_868, 9, 0.0195, tot);
        Feed(p, CA_TBL_TIER_2P4, 11, 0.0150, tot);
        CaTblDecision d = p.Step(2.5, Far(), 0, 3, 3, 7u);
        Check(!d.escalated && p.ZeroGainEscalations() == 0, "fewer than 10 samples on 868 MHz: cost unknown, stays");
    }
    tot = 0.0;
    {
        CaTblPolicy p = Make(true);
        Feed(p, CA_TBL_TIER_868, 11, 0.0195, tot);
        Feed(p, CA_TBL_TIER_2P4, 9, 0.0150, tot);
        CaTblDecision d = p.Step(2.5, Far(), 0, 3, 3, 7u);
        Check(!d.escalated && p.ZeroGainEscalations() == 0, "fewer than 10 samples on 2.4 GHz: cost unknown, stays");
    }
    tot = 0.0;
    {
        CaTblPolicy p = Make(true);
        Feed(p, CA_TBL_TIER_868, 11, 0.0195, tot);
        Feed(p, CA_TBL_TIER_2P4, 11, 0.0150, tot);
        CaTblDecision d = p.Step(2.5, TwoNear(), 0, 3, 3, 7u);
        Check(!d.escalated && p.ZeroGainEscalations() == 0,
              "nonzero predicted gain (two anchors in reach): the existing rule decides (needs 3), the new one does not fire");
    }
    tot = 0.0;
    {
        CaTblPolicy p = Make(false);
        Feed(p, CA_TBL_TIER_868, 11, 0.0195, tot);
        Feed(p, CA_TBL_TIER_2P4, 11, 0.0150, tot);
        CaTblDecision d = p.Step(2.5, Far(), 0, 3, 3, 7u);
        Check(!d.escalated && p.GetActiveTier() == CA_TBL_TIER_868 && p.ZeroGainEscalations() == 0,
              "flag off, otherwise the escalating case: stays (existing behaviour)");
    }
    // RS-1 --benefitReachSigma: three anchors measured at 400-500 m (outside the 156 m radius). The large-sigma cases use
    // ranges of sigma 1e5 m, so that the update leaves the position covariance large (as in an acquisition with no usable
    // geometry); with sigma-8 m ranges three anchors would collapse it before the predicate reads it.
    auto weak = [] { auto v = Far(); for (auto& m : v) { m.sigmaM = 1.0e5; } return v; };
    {
        CaTblPolicy p = MakeRs(true, 1000.0);
        CaTblDecision d = p.Step(2.5, weak(), 0, 3, 3, 7u);
        Check(d.escalated && p.GetActiveTier() == CA_TBL_TIER_2P4, "RS-1: sigma 1000 m, anchors at 400-500 m: escalates to 2.4 GHz");
    }
    {
        CaTblPolicy p = MakeRs(true, 2.0);
        CaTblDecision d = p.Step(2.5, Far(), 0, 3, 3, 7u);
        Check(!d.escalated && p.GetActiveTier() == CA_TBL_TIER_868, "RS-1: sigma 2 m, anchors at 400-500 m: stays on 868 MHz");
    }
    {
        CaTblPolicy p = MakeRs(false, 1000.0);
        CaTblDecision d = p.Step(2.5, weak(), 0, 3, 3, 7u);
        Check(!d.escalated && p.GetActiveTier() == CA_TBL_TIER_868, "RS-1 flag off, sigma 1000 m: stays (existing behaviour)");
    }
    // RS-2 --benefitReachSigmaEscOnly: escalation still fires at sigma 1000 m, and BenefitTierGain(2.4) equals its flag-off value.
    {
        CaTblPolicy p = MakeRs(true, 1000.0, true);
        const double gOn = p.BenefitTierGain(CA_TBL_TIER_2P4, weak());
        CaTblPolicy q = MakeRs(false, 1000.0, false);
        const double gOff = q.BenefitTierGain(CA_TBL_TIER_2P4, weak());
        CaTblPolicy r = MakeRs(true, 1000.0, false);
        const double gRs1 = r.BenefitTierGain(CA_TBL_TIER_2P4, weak());
        CaTblDecision d = p.Step(2.5, weak(), 0, 3, 3, 7u);
        Check(d.escalated && p.GetActiveTier() == CA_TBL_TIER_2P4, "RS-2: sigma 1000 m, escalation count widened: escalates");
        Check(gOn == gOff, "RS-2: BenefitTierGain(2.4 GHz) at sigma 1000 m equals its flag-off value");
        Check(gRs1 != gOff, "RS-2 control: without EscOnly, RS-1 changes BenefitTierGain(2.4 GHz) (so the equality above is not vacuous)");
    }

    // ---- TP-1 --twoPhaseFlatUntilLock
    std::cout << "\nTP-1 twoPhaseFlatUntilLock\n";
    {
        // large trace P (sigma 1000 m -> ~2e6 m^2), CA's own rule says stay (no range inside 156 m): phase 1 escalates like FT.
        CaTblPolicy on = MakeTp(true, 1000.0);
        CaTblPolicy off = MakeTp(false, 1000.0);
        CaTblPolicy ft = MakeTp(false, 1000.0, CA_TBL_MODE_FIXED_THRESHOLD);
        CaTblDecision dOn = on.Step(2.5, Weak(), 0, 3, 3, 7u);
        CaTblDecision dOff = off.Step(2.5, Weak(), 0, 3, 3, 7u);
        CaTblDecision dFt = ft.Step(2.5, Weak(), 0, 3, 3, 7u);
        Check(!dOff.escalated && off.GetActiveTier() == CA_TBL_TIER_868, "TP-1 control: flag off, large P, own rule says stay: stays on 868");
        Check(dFt.escalated && ft.GetActiveTier() == CA_TBL_TIER_2P4, "TP-1 control: FT escalates on the variance trigger");
        Check(dOn.escalated && on.GetActiveTier() == ft.GetActiveTier(), "TP-1: flag on, large P: CA escalates exactly as FT does");
        Check(on.TwoPhaseFlat() && !off.TwoPhaseFlat(), "TP-1: phase 1 reports flat (floor slot never skipped); off reports not");
        Check(on.TwoPhaseCycles() == 1 && on.TwoPhaseUncertainCycles() == 1 && on.TwoPhaseToFalse() == 0, "TP-1: counters after one uncertain cycle");
    }
    {
        // small trace P (sigma 2 m): U goes false on the first cycle; CA's own rule (3 anchors in reach) escalates, FT does not.
        CaTblPolicy on = MakeTp(true, 2.0);
        CaTblPolicy ft = MakeTp(false, 2.0, CA_TBL_MODE_FIXED_THRESHOLD);
        CaTblDecision dOn = on.Step(2.5, ThreeNear(), 0, 3, 3, 7u);
        CaTblDecision dFt = ft.Step(2.5, ThreeNear(), 0, 3, 3, 7u);
        Check(!dFt.escalated, "TP-1 control: FT does not escalate at small P");
        Check(dOn.escalated && !on.TwoPhaseFlat() && on.TwoPhaseToFalse() == 1, "TP-1: small P: U -> false, CA's own rule governs (escalates on 3 anchors in reach)");
    }
    {
        // hysteresis: U true -> false at tr(P) <= 0.5 thr, stays false inside the band (0.5 thr, thr], true again above thr.
        CaTblPolicyConfig cfg;
        cfg.mode = CA_TBL_MODE_FULL;
        cfg.benefitLambda = 100.0;
        cfg.twoPhaseFlatUntilLock = true;
        cfg.fixedVarThresholdM2 = 400.0;
        CaTblPolicy p;
        p.Configure(cfg);
        p.Initialize(0.0, 0.0, 1000.0, 5.0);
        p.Step(2.5, Weak(), 0, 3, 3, 7u);
        Check(p.TwoPhaseFlat(), "TP-1 hysteresis: starts uncertain, a large-P cycle keeps U true");
        for (int i = 0; i < 12; ++i)
        {
            p.Step(2.5, ThreeNear(), 0, 3, 3, 7u);
        }
        Check(!p.TwoPhaseFlat() && p.TwoPhaseToFalse() == 1, "TP-1 hysteresis: tr(P) collapses to <= 0.5 thr: U false, one transition");
        // grow P again with uninformative ranges and long steps until the trigger exceeds thr
        for (int i = 0; i < 40 && !p.TwoPhaseFlat(); ++i)
        {
            p.Step(60.0, Weak(), 0, 3, 3, 7u);
        }
        Check(p.TwoPhaseFlat(), "TP-1 hysteresis: tr(P) > thr again: U back to true");
    }
    {
        // flag off, FIXED_THRESHOLD and other modes: no TP-1 state touched
        CaTblPolicy p = MakeTp(false, 1000.0);
        p.Step(2.5, Weak(), 0, 3, 3, 7u);
        Check(p.TwoPhaseCycles() == 0 && !p.TwoPhaseFlat(), "TP-1 flag off: no counters, never flat");
        CaTblPolicy q = MakeTp(true, 1000.0, CA_TBL_MODE_FIXED_THRESHOLD);
        q.Step(2.5, Weak(), 0, 3, 3, 7u);
        Check(q.TwoPhaseCycles() == 0, "TP-1: a FIXED_THRESHOLD node is unaffected by the flag");
    }

    // ---- RS-2 --caFilterReseed
    std::cout << "\nRS-2 caFilterReseed\n";
    const std::vector<std::pair<double, double>> four = {{100, 0}, {0, 100}, {-100, 0}, {0, -100}};
    {
        CaTblPolicy p = MakeRs2(true, 500.0, 500.0);
        CaTblDecision d = p.Step(2.5, RangesFrom(four, 0.0, 0.0), 0, 3, 3, 7u);
        Check(p.Reseeds() == 1 && std::hypot(d.estX, d.estY) < 15.0, "RS-2: wrong filter estimate + 4 good ranges: reseeds onto the fix");
        CaTblDecision d2 = p.Step(2.5, RangesFrom(four, 0.0, 0.0), 0, 3, 3, 7u);
        Check(p.Reseeds() == 1, "RS-2: refractory: no second reseed on the next cycle");
    }
    {
        CaTblPolicy p = MakeRs2(true, 0.0, 0.0);
        p.Step(2.5, RangesFrom(four, 0.0, 0.0), 0, 3, 3, 7u);
        Check(p.Reseeds() == 0 && p.ReseedAttempts() == 1 && p.ReseedAccepted() == 1, "RS-2: correct estimate: sound fix, no disagreement, no reseed");
    }
    {
        const std::vector<std::pair<double, double>> line = {{-200, 0}, {0, 0}, {200, 0}};
        CaTblPolicy p = MakeRs2(true, 500.0, 500.0);
        p.Step(2.5, RangesFrom(line, 50.0, 80.0), 0, 3, 3, 7u);
        Check(p.Reseeds() == 0 && p.ReseedAmbiguous() == 1, "RS-2: collinear 3-anchor set (mirror root 160 m away): rejected as ambiguous");
    }
    {
        CaTblPolicy p = MakeRs2(true, 500.0, 500.0);
        auto m = RangesFrom(four, 0.0, 0.0);
        m[0].rangeM += 300.0;
        m[2].rangeM -= 60.0;
        p.Step(2.5, m, 0, 3, 3, 7u);
        Check(p.Reseeds() == 0 && p.ReseedAccepted() == 0, "RS-2: ranges that contradict each other (bad residual): rejected");
    }
    {
        CaTblPolicy on = MakeRs2(false, 500.0, 500.0);
        CaTblPolicy ref = MakeRs2(false, 500.0, 500.0);
        CaTblDecision a = on.Step(2.5, RangesFrom(four, 0.0, 0.0), 0, 3, 3, 7u);
        CaTblDecision b = ref.Step(2.5, RangesFrom(four, 0.0, 0.0), 0, 3, 3, 7u);
        Check(on.ReseedAttempts() == 0 && a.estX == b.estX && a.estY == b.estY, "RS-2 flag off: no attempts, state as before");
        CaTblPolicy ft = MakeRs2(true, 500.0, 500.0, CA_TBL_MODE_FIXED_THRESHOLD);
        ft.Step(2.5, RangesFrom(four, 0.0, 0.0), 0, 3, 3, 7u);
        Check(ft.ReseedAttempts() == 0 && ft.Reseeds() == 0, "RS-2: a FIXED_THRESHOLD node is untouched by the flag");
        CaTblPolicy ni = MakeRs2(true, 500.0, 500.0, CA_TBL_MODE_NO_INTEGRITY);
        ni.Step(2.5, RangesFrom(four, 0.0, 0.0), 0, 3, 3, 7u);
        Check(ni.Reseeds() == 1, "RS-2: the ca_tbl_no_integrity arm reseeds too");
    }
    // RS-2 corrected design: static ToF ranges only, >= 3 static sites (finders = one site), original trigger only.
    {
        // an 868-heavy set with only 2 static ToF sites: the 868 ranges would make 5 'distinct anchors', but the fix is not attempted
        CaTblPolicy p = MakeRs2(true, 500.0, 500.0);
        auto m = RangesFrom({{100, 0}, {0, 100}}, 0.0, 0.0);
        m.push_back(Other(-100, 0, 0, 0, CA_TBL_TIER_868, CA_TBL_SRC_SURVEYED_GATEWAY, 1000.0));
        m.push_back(Other(0, -100, 0, 0, CA_TBL_TIER_868, CA_TBL_SRC_SURVEYED_GATEWAY, 1000.0));
        m.push_back(Other(200, 200, 0, 0, CA_TBL_TIER_868, CA_TBL_SRC_SURVEYED_GATEWAY, 1000.0));
        p.Step(2.5, m, 0, 3, 3, 7u);
        Check(p.ReseedAttempts() == 0 && p.Reseeds() == 0, "RS-2 corrected: 868-heavy set with only 2 static ToF sites: rejected, no attempt");
    }
    {
        // 868 ranges are ignored when 3 ToF sites exist: the fix equals the ToF-only fix
        CaTblPolicy p = MakeRs2(true, 500.0, 500.0);
        auto m = RangesFrom({{100, 0}, {0, 100}, {-100, 0}, {0, -100}}, 0.0, 0.0);
        m[3] = Other(0, -100, 30.0, 40.0, CA_TBL_TIER_868, CA_TBL_SRC_SURVEYED_GATEWAY, 1000.0); // a wrong 868 range replaces the 4th ToF range
        p.Step(2.5, m, 0, 3, 3, 7u);
        Check(p.ReseedAttempts() == 1 && p.Reseeds() == 1, "RS-2 corrected: 3 static ToF sites + a wrong 868 range: reseeds on the ToF fix");
    }
    {
        // peer ToF ranges (estimated positions) do not count as sites
        CaTblPolicy p = MakeRs2(true, 500.0, 500.0);
        auto m = RangesFrom({{100, 0}, {0, 100}}, 0.0, 0.0);
        m.push_back(Other(-100, 0, 0, 0, CA_TBL_TIER_2P4, CA_TBL_SRC_PEER, 5.0));
        m.push_back(Other(0, -100, 0, 0, CA_TBL_TIER_2P4, CA_TBL_SRC_RELAY, 5.0));
        p.Step(2.5, m, 0, 3, 3, 7u);
        Check(p.ReseedAttempts() == 0 && p.Reseeds() == 0, "RS-2 corrected: peer and relayed ToF ranges are not static sites: rejected");
    }
    {
        // two finders at nearly the same place are one site: 1 gateway + 2 finders = 2 sites
        CaTblPolicy p = MakeRs2(true, 500.0, 500.0);
        auto m = RangesFrom({{100, 0}}, 0.0, 0.0);
        m.push_back(Other(-100, 50, 0, 0, CA_TBL_TIER_2P4, CA_TBL_SRC_FINDER, 5.0));
        m.push_back(Other(-102.5, 51, 0, 0, CA_TBL_TIER_2P4, CA_TBL_SRC_FINDER, 5.0));
        m.push_back(RangesFrom({{0, 100}}, 0.0, 0.0)[0]);
        p.Step(2.5, m, 0, 3, 3, 7u);
        Check(p.ReseedAttempts() == 1, "RS-2 corrected: gateway + gateway + two finders = 3 sites: attempted");
        CaTblPolicy q = MakeRs2(true, 500.0, 500.0);
        auto m2 = RangesFrom({{100, 0}}, 0.0, 0.0);
        m2.push_back(Other(-100, 50, 0, 0, CA_TBL_TIER_2P4, CA_TBL_SRC_FINDER, 5.0));
        m2.push_back(Other(-102.5, 51, 0, 0, CA_TBL_TIER_2P4, CA_TBL_SRC_FINDER, 5.0));
        q.Step(2.5, m2, 0, 3, 3, 7u);
        Check(q.ReseedAttempts() == 0, "RS-2 corrected: gateway + two finders = 2 sites (finders count once): rejected");
    }
    {
        // original trigger: only the first >= 3-range cycle after a cycle with fewer than 3 ranges
        CaTblPolicy p = MakeRs2(true, 0.0, 0.0);
        p.Step(2.5, RangesFrom(four, 0.0, 0.0), 0, 3, 3, 7u); // first Step: counts as out of a coast; correct filter, accepted, no reseed
        Check(p.ReseedAttempts() == 1, "RS-2 trigger: first Step is an attempt");
        p.Step(2.5, RangesFrom(four, 0.0, 0.0), 0, 3, 3, 7u); // previous cycle had 4 ranges: no attempt
        Check(p.ReseedAttempts() == 1, "RS-2 trigger: a >= 3-range cycle after a >= 3-range cycle is not an attempt");
        p.Step(2.5, RangesFrom({{100, 0}}, 0.0, 0.0), 0, 3, 3, 7u); // a coast cycle
        p.Step(2.5, RangesFrom(four, 0.0, 0.0), 0, 3, 3, 7u);
        Check(p.ReseedAttempts() == 2, "RS-2 trigger: the first >= 3-range cycle after a coast is an attempt");
    }

    // ---- TP-2 --twoPhaseExitDwell / lock and re-entry levels
    std::cout << "\nTP-2 exit dwell\n";
    {
        auto mk = [](uint32_t dwell, double lock, double reentry, double sigma) {
            CaTblPolicyConfig cfg;
            cfg.mode = CA_TBL_MODE_FULL;
            cfg.benefitLambda = 100.0;
            cfg.twoPhaseFlatUntilLock = true;
            cfg.fixedVarThresholdM2 = 400.0;
            cfg.twoPhaseExitDwell = dwell;
            cfg.twoPhaseLockLevelM2 = lock;
            cfg.twoPhaseReentryM2 = reentry;
            CaTblPolicy p;
            p.Configure(cfg);
            p.Initialize(0.0, 0.0, sigma, 5.0);
            return p;
        };
        // sigma 2 m: tr(P) is far under 200, so every counted cycle is "at or below the lock level".
        CaTblPolicy d1 = mk(1, 0.0, 0.0, 2.0);
        d1.Step(2.5, ThreeNear(), 0, 3, 3, 7u);
        Check(!d1.TwoPhaseFlat() && d1.TwoPhaseToFalse() == 1, "TP-2: dwell 1 (default) leaves on the first counted cycle, as TP-1");
        CaTblPolicy d3 = mk(3, 0.0, 0.0, 2.0);
        d3.Step(2.5, ThreeNear(), 0, 3, 3, 7u);
        d3.Step(2.5, ThreeNear(), 0, 3, 3, 7u);
        Check(d3.TwoPhaseFlat() && d3.TwoPhaseToFalse() == 0, "TP-2: dwell 3: still in phase 1 after two counted cycles");
        // a coast cycle (no ranges) is not counted: it neither advances nor resets the run
        d3.Step(2.5, std::vector<CaTblRangeMeasurement>(), 0, 3, 3, 7u);
        Check(d3.TwoPhaseCycles() == 2 && d3.TwoPhaseFlat(), "TP-2: a coast cycle is not a counted cycle");
        d3.Step(2.5, ThreeNear(), 0, 3, 3, 7u);
        Check(!d3.TwoPhaseFlat() && d3.TwoPhaseToFalse() == 1, "TP-2: dwell 3: leaves on the third counted cycle");
        // the run resets on a counted cycle above the lock level: lock level 1e-3 is never met after the first (large) P
        CaTblPolicy r = mk(2, 1.0e-3, 0.0, 2.0);
        for (int i = 0; i < 5; ++i)
        {
            r.Step(2.5, ThreeNear(), 0, 3, 3, 7u);
        }
        Check(r.TwoPhaseFlat() && r.TwoPhaseToFalse() == 0, "TP-2: tr(P) above the lock level never completes the dwell");
        // lock level and re-entry level: lock 1e6, re-entry 1e-6 (below any tr(P)): leaves at once, comes straight back
        CaTblPolicy lv = mk(1, 1.0e6, 1.0e-6, 2.0);
        lv.Step(2.5, ThreeNear(), 0, 3, 3, 7u);
        Check(!lv.TwoPhaseFlat(), "TP-2: lock level 1e6: leaves");
        lv.Step(2.5, ThreeNear(), 0, 3, 3, 7u);
        Check(lv.TwoPhaseFlat(), "TP-2: re-entry level 1e-6: tr(P) above it, U true again");
    }
    // ---- DV-1 dead-poll veto sequencing
    std::cout << "\nDV-1 CaTblDeadPollVeto\n";
    {
        CaTblDeadPollVeto off(0);
        Check(!off.Decide(CA_TBL_TIER_2P4) && off.Vetoes() == 0, "DV-1: N = 0 never vetoes");
        CaTblDeadPollVeto v(2);
        Check(!v.Decide(CA_TBL_TIER_2P4), "DV-1: no history: polls");
        v.NotePoll(CA_TBL_TIER_2P4, 0);
        v.NoteFloor(0);
        Check(!v.Decide(CA_TBL_TIER_2P4), "DV-1: one dead poll < N = 2: polls");
        v.NotePoll(CA_TBL_TIER_2P4, 0);
        Check(v.Decide(CA_TBL_TIER_2P4) && v.Decide(CA_TBL_TIER_2P4) && v.Decide(CA_TBL_TIER_2P4),
              "DV-1: two dead polls and a silent floor: the next three eligible cycles are vetoed");
        Check(!v.Decide(CA_TBL_TIER_2P4) && v.Probes() == 1 && v.Vetoes() == 3, "DV-1: the 4th eligible cycle is a probe (polls)");
        v.NotePoll(CA_TBL_TIER_2P4, 0);
        Check(v.Decide(CA_TBL_TIER_2P4) && v.Decide(CA_TBL_TIER_2P4) && v.Decide(CA_TBL_TIER_2P4) && !v.Decide(CA_TBL_TIER_2P4) &&
                  v.Probes() == 2 && v.Vetoes() == 6,
              "DV-1: a dead probe: three more vetoes, then the next probe");
        v.NotePoll(CA_TBL_TIER_2P4, 2);
        Check(!v.Decide(CA_TBL_TIER_2P4), "DV-1: a probe that finds a static range ends the veto");
        v.NotePoll(CA_TBL_TIER_2P4, 0);
        v.NotePoll(CA_TBL_TIER_2P4, 0);
        v.NoteFloor(3);
        Check(!v.Decide(CA_TBL_TIER_2P4), "DV-1: a floor poll that found ranges ends the veto");
        v.NoteFloor(0);
        Check(v.Decide(CA_TBL_TIER_2P4), "DV-1: silent floor again: vetoed");
        Check(!v.Decide(CA_TBL_TIER_868), "DV-1: the 868 MHz tier is never vetoed");
        Check(!v.Decide(CA_TBL_TIER_UWB), "DV-1: a tier change resets the history (polls)");
    }
    {
        // afterFix hold and probe period M
        CaTblDeadPollVeto h(2, 4, true);
        h.NotePoll(CA_TBL_TIER_2P4, 0);
        h.NotePoll(CA_TBL_TIER_2P4, 0);
        h.NoteFloor(0);
        Check(!h.Decide(CA_TBL_TIER_2P4) && !h.Decide(CA_TBL_TIER_2P4) && h.Vetoes() == 0, "DV-1 afterFix: no fix yet: every poll happens");
        h.NoteFix();
        h.NotePoll(CA_TBL_TIER_2P4, 0);
        h.NotePoll(CA_TBL_TIER_2P4, 0);
        Check(h.Decide(CA_TBL_TIER_2P4) && h.Vetoes() == 1, "DV-1 afterFix: after the first fix the veto acts");
        CaTblDeadPollVeto d(2, 4, false);
        d.Decide(CA_TBL_TIER_2P4); // sets the tier
        d.NotePoll(CA_TBL_TIER_2P4, 0);
        d.NotePoll(CA_TBL_TIER_2P4, 0);
        d.NoteFloor(0);
        Check(d.Decide(CA_TBL_TIER_2P4), "DV-1 afterFix off: the veto acts with no fix");
        CaTblDeadPollVeto m2(2, 2, false);
        m2.Decide(CA_TBL_TIER_2P4);
        m2.NotePoll(CA_TBL_TIER_2P4, 0);
        m2.NotePoll(CA_TBL_TIER_2P4, 0);
        m2.NoteFloor(0);
        Check(m2.Decide(CA_TBL_TIER_2P4) && !m2.Decide(CA_TBL_TIER_2P4) && m2.Decide(CA_TBL_TIER_2P4) && !m2.Decide(CA_TBL_TIER_2P4) &&
                  m2.Vetoes() == 2 && m2.Probes() == 2,
              "DV-1 M = 2: veto, probe, veto, probe");
        CaTblDeadPollVeto m0(2, 0, false);
        m0.Decide(CA_TBL_TIER_2P4);
        m0.NotePoll(CA_TBL_TIER_2P4, 0);
        m0.NotePoll(CA_TBL_TIER_2P4, 0);
        m0.NoteFloor(0);
        bool allVeto = true;
        for (int i = 0; i < 9; ++i)
        {
            allVeto = allVeto && m0.Decide(CA_TBL_TIER_2P4);
        }
        Check(allVeto && m0.Probes() == 0, "DV-1 M = 0: never probes");
    }
    std::cout << "\n  " << g_pass << " passed, " << g_fail << " failed\n";
    return g_fail == 0 ? 0 : 1;
}
