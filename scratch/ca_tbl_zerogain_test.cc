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
    std::cout << "\n  " << g_pass << " passed, " << g_fail << " failed\n";
    return g_fail == 0 ? 0 : 1;
}
