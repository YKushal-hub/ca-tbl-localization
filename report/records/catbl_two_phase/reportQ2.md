# reportQ2: decisive dev pilot, W10 vs FT (dev seeds 9116-9125, K = 10, A_cur and B_cur, 400 runs, all rc 0)

W10 = W8 (ZEROGAIN + KeepLift + ReachSigma + EscOnly + TP-1) + `--twoPhaseLockLevelM2=3 --twoPhaseReentryM2=6 --twoPhaseExitDwell=10` (F1, F2) + `--subjDeadPollVeto=2` (F3). FT is the same binary, no flags. Binary: pilot_Q/bin (built from local commit d02650250 of catbl-2phase; flags default off, byte-identical to the REG-B binary on 60 s runs of A_cur and B_cur with FT and W8 flags; checked). Runner pilot_Q/runone.py (from reg_B), launcher launch.sh, compact rows rows/, per-run traces tars/, analysis anQ.py (output analysis.md, pasted below), divergence script anDiv.py. Seeds 9116-9125 had not been used before. Run time: A_cur 11-27 s per run (200 runs in about 13 min on 6 workers), B_cur about 50 s (about 28 min); whole pilot 15:32-16:12 UTC (21:02-21:42 IST).

Counted-cycle population for the dwell (F2): the cycles that reach TP-1's own counter, i.e. after the coast return (nAnchors >= 3 or nAnchors == 1); a coast cycle neither advances nor resets the run (fixture-tested). DV-1 history: "dead" = zero static-gateway ranges (ids 101-499; finders and peers excluded) on the previous N polls on the current active tier, floor silent = the last 868 MHz floor poll delivered zero static-gateway ranges; every 4th eligible cycle is a probe; CAD is still billed on a vetoed cycle.

## Headline

- **B_cur: F1 + F2 work as designed.** dE -1.336 J (REG-B -1.453, pilot J -1.416, pilot P -1.349: 92% of REG-B's saving kept), dA5 +0.00004, cheaper on 10 of 10 seeds (worst -1.046 J), R1 and R2 10 of 10, R0 6 of 10. dA5 is exactly 0 on 76% of keys (key-level SD 0.0015). Phase-1 share 21.5% (was 5.7%).
- **A_cur: the combination fails.** dE -0.131 J [-0.184, -0.081], dA5 -0.0261 [-0.0488, -0.0025]; energy 9 of 10 seeds, R0/R1/R2 3 of 10 seeds. dA5 is exactly 0 on only 4 of 100 keys (key-level SD 0.105; dE SD 0.27 J). Tag-0 exits are 0 in all 100 runs (as designed), yet no key is trajectory-preserving.
- **The A_cur divergence is entirely F3 (DV-1), not F1/F2.** Control (6 keys of seed 9116, same binary, W8 flags + F1 + F2, no DV-1): E equal to FT to 9 digits on all six keys. So TP-2 with L3/R6/D10 turns A_cur W8 into bit-identical-to-FT (zero tag-0 exits).
- DV-1 vetoes 250 polls per subject-run on A_cur (35% of 720 cycles), 14 probes; on B_cur 15 vetoes, 0.3 probes.

## Divergence in A_cur despite zero tag-0 exits (anDiv.py, 100 keys)

- Subjects: all 4 subjects diverge in all 100 keys; the first differing subject cycle is median 5 (p10 3, p90 6.2). It is first a cumJ-only difference (the vetoed cycle pays CAD only): 311 of 400 subject-runs. In 89 of 400 the first difference already includes nAnchors, fixTier and errM, i.e. a vetoed poll removed a range or fix (example, seed 9116 key 1, subject 2: FT's 2.4 GHz poll at cycle 8 delivered 3 ranges and a fix, the W10 subject, vetoed, had 2 and no fix). A first nAnchors/errM divergence occurs in all 400 subject-runs: median cycle 30, p10 5, p90 78.
- Tag 0: diverges in 100 of 100 keys although it takes no veto, first at median cycle 23.5. First differing columns: errM/estX/estY (38 keys), covariance columns (16), macEvals (16). So a subject's veto changes tag 0 through shared state: peer/relay ranges tag 0 takes from the subjects and the shared engine state (interference registry, per-link NLOS state; code read in section 7b of reportQ.md).
- Hence the A_cur pairs are decorrelated trajectories, not preserved ones; the key-level dA5 SD (0.105) is the same size as in the earlier W7 (CA everywhere) pilots, and the mean dA5 -0.026 is a real loss: the shadow regret (5.5% of floor-silent cycles on A_cur subjects had an active-tier range) falls on the few cycles that give a subject its fix, and A_cur subjects lock in only 18-30% of runs.

## Recommendation from the numbers

- Keep F1 + F2 (lock 3 / re-entry 6 / dwell 10): A_cur bit-identical to FT with zero tag-0 exits, B_cur still cheaper on every seed.
- Do not use F3 as built on A_cur: a history veto that is regret-free in counts still costs 2.6 points of A5, because the removed ranges are the rare lock-enabling ones. If an A_cur energy lever is wanted it has to either keep the veto from acting where the subject has not yet had a fix (it is acting from cycle 5), or be tested as a ghost-free variant with N larger/probe more frequent; not run.

## Full analysis output (anQ.py)

# A_cur: W10 vs FT, seeds 9116-9125, keys 1-10

Pairs present: 100 of 100.

## Per seed (mean over keys)

| seed | keys | mdE_s (J) | mdA_s | SE | energy | R0 | R1 | R2 |
|---|---|---|---|---|---|---|---|---|
| 9116 | 10 | -0.071 | -0.0567 | 0.0600 | pass | FAIL | FAIL | FAIL |
| 9117 | 10 | -0.128 | +0.0191 | 0.0397 | pass | pass | pass | pass |
| 9118 | 10 | +0.017 | +0.0218 | 0.0227 | FAIL | pass | pass | pass |
| 9119 | 10 | -0.145 | +0.0333 | 0.0224 | pass | pass | pass | pass |
| 9120 | 10 | -0.286 | -0.0742 | 0.0324 | pass | FAIL | FAIL | FAIL |
| 9121 | 10 | -0.138 | -0.0327 | 0.0233 | pass | FAIL | FAIL | FAIL |
| 9122 | 10 | -0.158 | -0.0328 | 0.0195 | pass | FAIL | FAIL | FAIL |
| 9123 | 10 | -0.027 | -0.0131 | 0.0274 | pass | FAIL | FAIL | FAIL |
| 9124 | 10 | -0.223 | -0.0680 | 0.0315 | pass | FAIL | FAIL | FAIL |
| 9125 | 10 | -0.148 | -0.0574 | 0.0265 | pass | FAIL | FAIL | FAIL |

Grand mean dA5 -0.02608 [-0.04883, -0.00245], dE -0.1308 J [-0.1836, -0.0805] (bootstrap over seeds, B=10000, rng 20261004). Key-level: mean dA5 -0.02608, mean dE -0.1308.

| rule | seeds passing accuracy | accuracy AND energy |
|---|---|---|
| R0 strict (mdA_s >= 0) | 3 of 10 | 2 of 10 |
| R1 (mdA_s >= -0.0025) | 3 of 10 | 2 of 10 |
| R2 (mdA_s >= -0.005) | 3 of 10 | 2 of 10 |

Energy rule (mdE_s < 0): 9 of 10 seeds; max mdE_s +0.017 J, min -0.286 J. Worst mdA_s -0.07419.

Key level: dA5 exactly 0 on 4 of 100 keys (4.0%); dA5 = 0 AND dE = 0 on 0; SD of key-level dA5 0.10524, of dE 0.2655 J.
TP-1 U->false per run: tag 0 mean 0.000 (0 of 100 runs with >= 1); all five nodes mean 0.000 (0 runs).
Keys with ZERO tag-0 exits: 100; of those dA5 exactly 0: 4, dA5 = 0 and dE = 0: 0; SD key-level dA5 there 0.10524, mean dE -0.1308 J.
DV-1 per subject-run (4 subjects per run): vetoes 250.0, probes 14.1 (of 720 cycles each).
Phase-1 share (counted node-cycles, all 5 nodes): mean 100.0%.

Reference levels: pilot J W8 A_cur: dE -0.035 J, dA5 -0.0002; pilot G W7 A_cur: dE -0.301 J, dA5 -0.0097.

# B_cur: W10 vs FT, seeds 9116-9125, keys 1-10

Pairs present: 100 of 100.

## Per seed (mean over keys)

| seed | keys | mdE_s (J) | mdA_s | SE | energy | R0 | R1 | R2 |
|---|---|---|---|---|---|---|---|---|
| 9116 | 10 | -1.046 | +0.0005 | 0.0005 | pass | pass | pass | pass |
| 9117 | 10 | -1.416 | +0.0000 | 0.0000 | pass | pass | pass | pass |
| 9118 | 10 | -1.071 | +0.0000 | 0.0000 | pass | pass | pass | pass |
| 9119 | 10 | -1.453 | -0.0000 | 0.0001 | pass | FAIL | pass | pass |
| 9120 | 10 | -1.543 | +0.0000 | 0.0000 | pass | pass | pass | pass |
| 9121 | 10 | -1.366 | -0.0012 | 0.0013 | pass | FAIL | pass | pass |
| 9122 | 10 | -1.620 | +0.0004 | 0.0003 | pass | pass | pass | pass |
| 9123 | 10 | -1.311 | +0.0008 | 0.0004 | pass | pass | pass | pass |
| 9124 | 10 | -1.357 | -0.0001 | 0.0001 | pass | FAIL | pass | pass |
| 9125 | 10 | -1.170 | -0.0000 | 0.0000 | pass | FAIL | pass | pass |

Grand mean dA5 +0.00004 [-0.00030, +0.00033], dE -1.3355 J [-1.4455, -1.2190] (bootstrap over seeds, B=10000, rng 20261004). Key-level: mean dA5 +0.00004, mean dE -1.3355.

| rule | seeds passing accuracy | accuracy AND energy |
|---|---|---|
| R0 strict (mdA_s >= 0) | 6 of 10 | 6 of 10 |
| R1 (mdA_s >= -0.0025) | 10 of 10 | 10 of 10 |
| R2 (mdA_s >= -0.005) | 10 of 10 | 10 of 10 |

Energy rule (mdE_s < 0): 10 of 10 seeds; max mdE_s -1.046 J, min -1.620 J. Worst mdA_s -0.00122.

Key level: dA5 exactly 0 on 76 of 100 keys (76.0%); dA5 = 0 AND dE = 0 on 0; SD of key-level dA5 0.00153, of dE 0.2220 J.
TP-1 U->false per run: tag 0 mean 1.190 (100 of 100 runs with >= 1); all five nodes mean 6.040 (100 runs).
Keys with >= 1 tag-0 exit: 100; SD key-level dA5 0.00153, mean dA5 +0.00004, mean dE -1.3355 J.
DV-1 per subject-run (4 subjects per run): vetoes 15.2, probes 0.3 (of 720 cycles each).
Phase-1 share (counted node-cycles, all 5 nodes): mean 21.5%.

Reference levels: pilot J W8 B_cur dE -1.416 J, dA5 -0.0004; pilot P W8 B_cur dE -1.349 J (seeds 9096-9115); REG-B W8 B_cur dE -1.453 J, dA5 +0.0002 (seeds 3281-3300).
# Gentler DV-1 (A_cur only, W11 and W12 vs FT, seeds 9116-9125, 10 keys; 200 runs, all rc 0)

Base = W8 + TP-2 (L=3, R=6, D=10); DV-1 as below; binary pilot_Q/bin2 (local commit 02365a92c; with the new knobs at default it is byte-identical to the d02650250 build on a 60 s A_cur W10 run, and with all flags off to the REG-B binary, 60 s, A_cur and B_cur, FT and W8 flags). FT rows are those of the W10 pilot above: re-running seed 9116 keys 1 and 2 with the new binary reproduces their E and A5 exactly.
- W11: `--subjDeadPollVeto=2 --subjDeadPollVetoAfterFix=true --subjDeadPollVetoProbeEvery=4`
- W12: `--subjDeadPollVeto=4 --subjDeadPollVetoAfterFix=true --subjDeadPollVetoProbeEvery=2`

## Summary

| | W10 (N2, no hold, M4) | W11 (N2, afterFix, M4) | W12 (N4, afterFix, M2) |
|---|---|---|---|
| dE (J) | -0.131 [-0.184, -0.081] | -0.119 [-0.177, -0.064] | -0.061 [-0.121, -0.002] |
| dA5 | -0.0261 [-0.0488, -0.0025] | -0.0307 [-0.0497, -0.0105] | -0.0137 [-0.0341, +0.0042] |
| seeds passing energy | 9 of 10 | 9 of 10 | 7 of 10 |
| R0 / R1 / R2 (accuracy) | 3 / 3 / 3 of 10 | 3 / 3 / 3 of 10 | 5 / 5 / 6 of 10 |
| R0 / R1 / R2 with energy | 2 / 2 / 2 | 3 / 3 / 3 | 3 / 3 / 4 |
| keys with dA5 exactly 0 | 4 of 100 | 4 of 100 | 5 of 100 |
| key-level SD of dA5 (dE) | 0.105 (0.27 J) | 0.093 (0.25 J) | 0.102 (0.27 J) |
| vetoes / probes per subject-run | 250 / 14.1 | 246 / 13.8 | 151 / 38.6 |
| keys diverging (any subject / tag 0) | 100 / 100 | 100 / 100 | 100 / 100 |
| first subject divergence cycle, median (p10-p90) | 5 (3-6) | 8 (6-24) | 15 (8-30) |
| subject-runs whose first divergence already includes a lost range or fix (nAnchors / fixTier / errM) | 89 of 400 | 67 of 400 | 81 of 400 |
| first nAnchors/errM divergence, median cycle | 30 | 44.5 | 56 |
| tag-0 first divergence, median cycle | 23.5 | 34 | 47.5 |

All tag-0 exits are 0 in all 200 runs (phase 1 stays 100%): the A_cur divergence is DV-1 only, as established by the TP-2-only control.

## Reading

- AfterFix barely delays the veto (first divergence cycle 5 -> 8): subjects get a hadFix = 1 early (floor fixes), so the hold lifts within a few cycles. W11 is not better than W10: dA5 -0.031, 3 of 10 seeds.
- W12 (N=4, probe every 2) is the gentlest: 151 vetoes per subject-run and dA5 -0.0137 with a CI that includes 0, but the saving shrinks to -0.061 J (7 of 10 seeds cheaper; three seeds cost energy because extra probes/regressions outweigh the saved polls) and 5 of 10 seeds pass R0/R1. The combined energy-and-accuracy rule passes on 3-4 of 10 seeds, as for W11; none of the three variants preserves trajectories (dA5 exactly 0 on 4-5% of keys).
- Every variant still removes some lock-enabling ranges (67-89 of 400 subject-runs lose a range or fix at the very first divergence) and tag 0 is perturbed through the shared state in all keys.

## Per-variant analysis output

### W11

# A_cur: W11 vs FT, seeds 9116-9125, keys 1-10

Pairs present: 100 of 100.

## Per seed (mean over keys)

| seed | keys | mdE_s (J) | mdA_s | SE | energy | R0 | R1 | R2 |
|---|---|---|---|---|---|---|---|---|
| 9116 | 10 | +0.021 | -0.0491 | 0.0391 | FAIL | FAIL | FAIL | FAIL |
| 9117 | 10 | -0.136 | -0.0333 | 0.0304 | pass | FAIL | FAIL | FAIL |
| 9118 | 10 | -0.005 | +0.0153 | 0.0211 | pass | pass | pass | pass |
| 9119 | 10 | -0.165 | +0.0050 | 0.0223 | pass | pass | pass | pass |
| 9120 | 10 | -0.287 | -0.0746 | 0.0324 | pass | FAIL | FAIL | FAIL |
| 9121 | 10 | -0.095 | +0.0196 | 0.0231 | pass | pass | pass | pass |
| 9122 | 10 | -0.129 | -0.0309 | 0.0201 | pass | FAIL | FAIL | FAIL |
| 9123 | 10 | -0.023 | -0.0424 | 0.0342 | pass | FAIL | FAIL | FAIL |
| 9124 | 10 | -0.194 | -0.0677 | 0.0345 | pass | FAIL | FAIL | FAIL |
| 9125 | 10 | -0.178 | -0.0485 | 0.0254 | pass | FAIL | FAIL | FAIL |

Grand mean dA5 -0.03066 [-0.04974, -0.01054], dE -0.1192 J [-0.1765, -0.0643] (bootstrap over seeds, B=10000, rng 20261004). Key-level: mean dA5 -0.03066, mean dE -0.1192.

| rule | seeds passing accuracy | accuracy AND energy |
|---|---|---|
| R0 strict (mdA_s >= 0) | 3 of 10 | 3 of 10 |
| R1 (mdA_s >= -0.0025) | 3 of 10 | 3 of 10 |
| R2 (mdA_s >= -0.005) | 3 of 10 | 3 of 10 |

Energy rule (mdE_s < 0): 9 of 10 seeds; max mdE_s +0.021 J, min -0.287 J. Worst mdA_s -0.07456.

Key level: dA5 exactly 0 on 4 of 100 keys (4.0%); dA5 = 0 AND dE = 0 on 0; SD of key-level dA5 0.09290, of dE 0.2518 J.
TP-1 U->false per run: tag 0 mean 0.000 (0 of 100 runs with >= 1); all five nodes mean 0.000 (0 runs).
Keys with ZERO tag-0 exits: 100; of those dA5 exactly 0: 4, dA5 = 0 and dE = 0: 0; SD key-level dA5 there 0.09290, mean dE -0.1192 J.
DV-1 per subject-run (4 subjects per run): vetoes 246.1, probes 13.8 (of 720 cycles each).
Phase-1 share (counted node-cycles, all 5 nodes): mean 100.0%.

Reference levels: pilot J W8 A_cur: dE -0.035 J, dA5 -0.0002; pilot G W7 A_cur: dE -0.301 J, dA5 -0.0097.

### W12

# A_cur: W12 vs FT, seeds 9116-9125, keys 1-10

Pairs present: 100 of 100.

## Per seed (mean over keys)

| seed | keys | mdE_s (J) | mdA_s | SE | energy | R0 | R1 | R2 |
|---|---|---|---|---|---|---|---|---|
| 9116 | 10 | +0.033 | -0.0713 | 0.0361 | FAIL | FAIL | FAIL | FAIL |
| 9117 | 10 | -0.085 | -0.0259 | 0.0340 | pass | FAIL | FAIL | FAIL |
| 9118 | 10 | +0.105 | +0.0238 | 0.0198 | FAIL | pass | pass | pass |
| 9119 | 10 | +0.020 | +0.0094 | 0.0352 | FAIL | pass | pass | pass |
| 9120 | 10 | -0.235 | +0.0091 | 0.0431 | pass | pass | pass | pass |
| 9121 | 10 | -0.048 | +0.0041 | 0.0165 | pass | pass | pass | pass |
| 9122 | 10 | -0.072 | +0.0078 | 0.0303 | pass | pass | pass | pass |
| 9123 | 10 | -0.035 | -0.0253 | 0.0369 | pass | FAIL | FAIL | FAIL |
| 9124 | 10 | -0.114 | -0.0048 | 0.0271 | pass | FAIL | FAIL | pass |
| 9125 | 10 | -0.174 | -0.0636 | 0.0326 | pass | FAIL | FAIL | FAIL |

Grand mean dA5 -0.01366 [-0.03412, +0.00421], dE -0.0606 J [-0.1208, -0.0021] (bootstrap over seeds, B=10000, rng 20261004). Key-level: mean dA5 -0.01366, mean dE -0.0606.

| rule | seeds passing accuracy | accuracy AND energy |
|---|---|---|
| R0 strict (mdA_s >= 0) | 5 of 10 | 3 of 10 |
| R1 (mdA_s >= -0.0025) | 5 of 10 | 3 of 10 |
| R2 (mdA_s >= -0.005) | 6 of 10 | 4 of 10 |

Energy rule (mdE_s < 0): 7 of 10 seeds; max mdE_s +0.105 J, min -0.235 J. Worst mdA_s -0.07128.

Key level: dA5 exactly 0 on 5 of 100 keys (5.0%); dA5 = 0 AND dE = 0 on 0; SD of key-level dA5 0.10157, of dE 0.2662 J.
TP-1 U->false per run: tag 0 mean 0.000 (0 of 100 runs with >= 1); all five nodes mean 0.000 (0 runs).
Keys with ZERO tag-0 exits: 100; of those dA5 exactly 0: 5, dA5 = 0 and dE = 0: 0; SD key-level dA5 there 0.10157, mean dE -0.0606 J.
DV-1 per subject-run (4 subjects per run): vetoes 150.9, probes 38.6 (of 720 cycles each).
Phase-1 share (counted node-cycles, all 5 nodes): mean 100.0%.

Reference levels: pilot J W8 A_cur: dE -0.035 J, dA5 -0.0002; pilot G W7 A_cur: dE -0.301 J, dA5 -0.0097.
keys 100
subjects diverging per key (of 4): mean 4.0
first subject divergence cycle: median 15.0 p10 7.800000000000001 p90 30.0 ; keys with no subject divergence 0
tag0 diverges in 100 keys; first cycle median 47.5
first-differing column set (subject first diffs): count with only cumJ 319  of 400
[(('errM', 'fixTier', 'nAnchors'), 55), (('errM', 'fixTier', 'hadFix', 'nAnchors'), 19), (('errM',), 6), (('errM', 'hadFix', 'nAnchors'), 1)]
tag0 first-diff column sets: [(('errM', 'estX', 'estXhp', 'estY'), 34), (('macEvals',), 21), (('estXhp', 'estYhp', 'meanSigmaM', 'meanSigmaRawM'), 16)]
subject-runs with an nAnchors/errM divergence: 400 of 400 ; first such cycle median 56.0 p10 23.0 p90 118.30000000000007
```

Conclusion: both fail on A_cur. Subjects reach a first fix within the first ~5-15 cycles, so the first-fix hold delays the veto only briefly; all 400 subject-runs and all 100 tag-0 runs still diverge from FT, and the gentler veto still removes fix-giving polls (about 80 of 400 first divergences include a lost range/fix). dA5 -0.031 (W11) and -0.014 (W12); energy saving 0.12 and 0.06 J.


---

# W13 tag-0 UWB futility (stopped after the isolation test: the subjects diverge)

W13 = W8 + TP-2 (L=3, R=6, D=10) + `--uwbFutilityCycles=3` (existing DD 46 flag, no DV-1), A_cur seed 9116 keys 1-6, 1800 s, binary bin2, compared with the pilot-Q FT traces (w13test/).

Code read: the flag is per run (it is part of the command line of the arm that sets it); it is inside the tier decision after the FT/flatPhase branch (ca-tbl-policy.cc 3330-3370, exit at 3591), so it acts in phase 1; the policy config is shared by tag 0 and the subjects, but the subjects never reach UWB on A_cur. It worked as-is (2 futile exits per run). The interference registry is per engine (separate objects for 868 MHz, 2.4 GHz and UWB, so band-specific) and distance-aware only through the interferer's power at the VICTIM'S GATEWAY (`lora-interference-submodule.cc` 116-200: time overlap, power above the noise floor); it is not a node-to-node coupling.

Result (6 keys): the subjects are NOT identical. Tag 0 first differs at cycle 8 in every key (nextTier / deescalated: it steps down from UWB, where its ranges at cycles 6-10 were not dead: 3-7 anchors). Every subject diverges 13-27 cycles later, in all 24 subject-traces; the first difference is energy only (cumJ differs by -12 to -45 mJ or +0.8 mJ at a cycle with every other column equal), and 1-3 cycles later nAnchors / hadFix / estimates differ. Per key (E and A5 against FT): dE +0.43 / +0.36 / -0.15 / +0.27 / +0.21 / +0.52 J; dA5 -0.185 / -0.060 / -0.019 / +0.231 / +0.003 / -0.123.

Where the coupling comes from: not the interference registry. Run.log of key 1 shows the mesh counters differing between FT and W13 (NW-0 link evaluations 147404 vs 147665, mesh pairs 68249 vs 68421, peers kept out of poll sets 1403 vs 1368): tag 0 being awake on a different tier set changes which frames reach the subjects over the `meshLinks=all` MAC (receptions are refused when the receiver is asleep, neighbour tables and relayed entries change, and rebroadcasts are billed per awake radio), and the first subject difference is a listen-sized energy delta (neighbour-table / delivered-frame driven), before any range changes. So tag 0's radio state IS observable by subjects through the MAC mesh at km distance, and a tag-0-only UWB saving does not keep the subjects bit-identical. I could not identify the exact frame without instrumenting the MAC (inference from the counters and the energy deltas). Step 3 (10 seeds x 10 keys, A_cur and B_cur) was not run, as instructed.


---

# W14 dwell only

W14 = W8 + TP-2 dwell rule alone: `--twoPhaseLockLevelM2=3 --twoPhaseReentryM2=6 --twoPhaseExitDwell=10`. No DV-1, no uwbFutility, no shadow flags. FT unchanged (the pilot-Q FT rows and tars are reused). Seeds 9116-9125, K = 10, A_cur and B_cur: 200 runs, all rc 0.
Binary: `pilot_Q/bin2/ns3.47-ca_tbl_causal_sim-optimized`, sha256 `22e026ea3713a7b3cbc1a2077b73ae3f644bfe2eb9f4836a2179cb2ffe8a722d`, built from catbl-2phase 02365a92c (not the newer ac7a0828f build, which only adds the log-only shadow flag). Its flags-off output was verified byte-identical to the REG-B binary (60 s, A_cur and B_cur, FT and W8; sv/ run6.sh). Runner `runone3.py`, launcher `launch3.sh` (6 parallel), rows in `rows/*_W14_*`, per-run tars in `tars/`, analysis `anQ3.py` (output `an_W14.md`, pasted below), per-cycle comparison `cmpW14.py`.

## Headline

- **A_cur: W14 is identical to FT on all 100 keys.** dA5 = 0 and dE = 0 exactly on 100 of 100 keys. A stricter check than the compact rows: `cmpW14.py` compared every shared column of every per-cycle trace (tag 0 and the four subjects, 720 cycles each, all columns except the arm name) of W14 against FT, and found 0 differing keys of 100. So there is no first differing cycle or column. Zero tag-0 TP-1 exits in all 100 runs, phase-1 share 100%. The dwell rule alone removes the whole A_cur divergence. The A_cur energy rule (dE < 0) fails on every seed, as it must for an exact tie: W14 is FT on A_cur, it saves nothing.
- **B_cur: cheaper on 10 of 10 seeds with accuracy a tie.** dE -1.300 J [-1.413, -1.183] (REG-B -1.453, pilot P -1.349, W10 -1.336), grand mean dA5 +0.00001 [+0.00000, +0.00002]. Worst seed (smallest saving) 9116: mdE_s -1.012 J; best 9122 -1.583 J. mdA_s is >= 0 on every seed (worst +0.00000), so R0, R1 and R2 each pass 10 of 10 with the energy rule.
- dA5 is exactly 0 on 99 of 100 B_cur keys; the one exception is seed 9119 key 7 at +0.00083. Key-level SD of dA5 is 0.00008 (W10 with DV-1: 0.0015; REG-B W8, no dwell rule: ~0.02, with positive lottery keys as large as +0.115). E is never exactly equal on B_cur (0 of 100 keys; dE ranges from -1.854 to -0.846 J, SD 0.230 J).
- B_cur TP-1 exits: tag 0 mean 1.17 per run (100 of 100 runs have >= 1), all five nodes mean 6.06. Phase-1 share 20.8% (W8 alone about 5.7%).
- So the dwell rule does all of the accuracy-neutralising work; DV-1 adds nothing on B_cur (it slightly lowers the saving, W10 -1.336 vs W14 -1.300 is within seed noise, and it makes some keys differ).

## Output of anQ3.py (an_W14.md)


# A_cur: W14 vs FT, seeds 9116-9125, keys 1-10

Pairs present: 100 of 100.

## Per seed (mean over keys)

| seed | keys | mdE_s (J) | mdA_s | SE | energy | R0 | R1 | R2 |
|---|---|---|---|---|---|---|---|---|
| 9116 | 10 | +0.000 | +0.0000 | 0.0000 | FAIL | pass | pass | pass |
| 9117 | 10 | +0.000 | +0.0000 | 0.0000 | FAIL | pass | pass | pass |
| 9118 | 10 | +0.000 | +0.0000 | 0.0000 | FAIL | pass | pass | pass |
| 9119 | 10 | +0.000 | +0.0000 | 0.0000 | FAIL | pass | pass | pass |
| 9120 | 10 | +0.000 | +0.0000 | 0.0000 | FAIL | pass | pass | pass |
| 9121 | 10 | +0.000 | +0.0000 | 0.0000 | FAIL | pass | pass | pass |
| 9122 | 10 | +0.000 | +0.0000 | 0.0000 | FAIL | pass | pass | pass |
| 9123 | 10 | +0.000 | +0.0000 | 0.0000 | FAIL | pass | pass | pass |
| 9124 | 10 | +0.000 | +0.0000 | 0.0000 | FAIL | pass | pass | pass |
| 9125 | 10 | +0.000 | +0.0000 | 0.0000 | FAIL | pass | pass | pass |

Grand mean dA5 +0.00000 [+0.00000, +0.00000], dE +0.0000 J [+0.0000, +0.0000] (bootstrap over seeds, B=10000, rng 20261004). Key-level: mean dA5 +0.00000, mean dE +0.0000.

| rule | seeds passing accuracy | accuracy AND energy |
|---|---|---|
| R0 strict (mdA_s >= 0) | 10 of 10 | 0 of 10 |
| R1 (mdA_s >= -0.0025) | 10 of 10 | 0 of 10 |
| R2 (mdA_s >= -0.005) | 10 of 10 | 0 of 10 |

Energy rule (mdE_s < 0): 0 of 10 seeds; max mdE_s +0.000 J, min +0.000 J. Worst mdA_s +0.00000.
Keys with E exactly equal to FT (|dE| == 0): 100 of 100; keys with A5 exactly equal: 100; max |dE| 0 J, max |dA5| 0.

Key level: dA5 exactly 0 on 100 of 100 keys (100.0%); dA5 = 0 AND dE = 0 on 100; SD of key-level dA5 0.00000, of dE 0.0000 J.
TP-1 U->false per run: tag 0 mean 0.000 (0 of 100 runs with >= 1); all five nodes mean 0.000 (0 runs).
Keys with ZERO tag-0 exits: 100; of those dA5 exactly 0: 100, dA5 = 0 and dE = 0: 100; SD key-level dA5 there 0.00000, mean dE +0.0000 J.
Phase-1 share (counted node-cycles, all 5 nodes): mean 100.0%.

Reference levels: pilot J W8 A_cur: dE -0.035 J, dA5 -0.0002; pilot G W7 A_cur: dE -0.301 J, dA5 -0.0097.

# B_cur: W14 vs FT, seeds 9116-9125, keys 1-10

Pairs present: 100 of 100.

## Per seed (mean over keys)

| seed | keys | mdE_s (J) | mdA_s | SE | energy | R0 | R1 | R2 |
|---|---|---|---|---|---|---|---|---|
| 9116 | 10 | -1.012 | +0.0000 | 0.0000 | pass | pass | pass | pass |
| 9117 | 10 | -1.390 | +0.0000 | 0.0000 | pass | pass | pass | pass |
| 9118 | 10 | -1.026 | +0.0000 | 0.0000 | pass | pass | pass | pass |
| 9119 | 10 | -1.447 | +0.0001 | 0.0001 | pass | pass | pass | pass |
| 9120 | 10 | -1.525 | +0.0000 | 0.0000 | pass | pass | pass | pass |
| 9121 | 10 | -1.276 | +0.0000 | 0.0000 | pass | pass | pass | pass |
| 9122 | 10 | -1.583 | +0.0000 | 0.0000 | pass | pass | pass | pass |
| 9123 | 10 | -1.256 | +0.0000 | 0.0000 | pass | pass | pass | pass |
| 9124 | 10 | -1.329 | +0.0000 | 0.0000 | pass | pass | pass | pass |
| 9125 | 10 | -1.157 | +0.0000 | 0.0000 | pass | pass | pass | pass |

Grand mean dA5 +0.00001 [+0.00000, +0.00002], dE -1.3002 J [-1.4130, -1.1828] (bootstrap over seeds, B=10000, rng 20261004). Key-level: mean dA5 +0.00001, mean dE -1.3002.

| rule | seeds passing accuracy | accuracy AND energy |
|---|---|---|
| R0 strict (mdA_s >= 0) | 10 of 10 | 10 of 10 |
| R1 (mdA_s >= -0.0025) | 10 of 10 | 10 of 10 |
| R2 (mdA_s >= -0.005) | 10 of 10 | 10 of 10 |

Energy rule (mdE_s < 0): 10 of 10 seeds; max mdE_s -1.012 J, min -1.583 J. Worst mdA_s +0.00000.
Keys with E exactly equal to FT (|dE| == 0): 0 of 100; keys with A5 exactly equal: 99; max |dE| 1.85377 J, max |dA5| 0.000833333.

Key level: dA5 exactly 0 on 99 of 100 keys (99.0%); dA5 = 0 AND dE = 0 on 0; SD of key-level dA5 0.00008, of dE 0.2297 J.
TP-1 U->false per run: tag 0 mean 1.170 (100 of 100 runs with >= 1); all five nodes mean 6.060 (100 runs).
Keys with >= 1 tag-0 exit: 100; SD key-level dA5 0.00008, mean dA5 +0.00001, mean dE -1.3002 J.
Phase-1 share (counted node-cycles, all 5 nodes): mean 20.8%.

Reference levels: pilot J W8 B_cur dE -1.416 J, dA5 -0.0004; pilot P W8 B_cur dE -1.349 J (seeds 9096-9115); REG-B W8 B_cur dE -1.453 J, dA5 +0.0002 (seeds 3281-3300).
