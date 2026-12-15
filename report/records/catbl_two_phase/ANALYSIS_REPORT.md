# CA-TBL against the flat threshold: what was tried, what happened, why, and what is left

Written 2026-12-13 (IST) for the owner. Every number comes from the file named beside it, or is marked as coming from the task brief. The inventory and the deletion record are in `DATASETS_SUMMARY.md`.

**Terms**
- **CA** is `ca_tbl_full`. **FT** is `fixed_threshold`: it escalates when trace P > 12 m² and demotes after 5 cycles below 6 m² (`pilot_J/reportK.md` §1 confirms 12/6, not 100/50).
- **A5** is the pooled share of cycles with errM ≤ 25 m over the five workers. **E** is the mean totalJ over subject rows 1–5.
- **A_cur** is the 5 km configuration. **B_cur** is the endgame (`--boxHalf=750 --finderMode=1`).
- **dA** and **dE** are CA minus FT.
- **The owner's goal is strict:** on every seed, lower energy and dA ≥ 0, averaged over 10 jitter keys.
- **The registered campaigns used a margin rule instead:** the lower CI bound of dA > −0.010 (`zerogain_corrected.txt`).

## 1. The four registered campaigns (2026-12-11)

20 seeds each, paired by seed, bootstrap B = 10000, rng 20261004.

| Campaign | Seeds | Verdict | A_cur dE (J) | A_cur dA5 | B_cur dE (J) | B_cur dA5 | Source |
|---|---|---|---|---|---|---|---|
| BEN | 3201-3220 | DOES NOT BEAT | +0.16 (raw recompute +0.155) | −0.0066 (raw recompute) | −3.11 (raw −3.112) | +0.0003 (raw recompute) | no analysis file; analyser at `catbl-lost/scripts/ben_catbl_analyse.py` |
| LOST (flag on) | 3221-3240 | DOES NOT BEAT | +0.39 [0.12, 0.66] | +0.005 [−0.046, 0.057] | −2.97 [−3.17, −2.76] | +0.011 [0.005, 0.020] | `lost_analysis.txt` |
| MIRROR | 3241-3260 | DOES NOT BEAT | +0.24 [0.03, 0.47] | −0.015 [−0.049, 0.020] | −3.15 [−3.27, −3.04] | +0.001 [−0.001, 0.003] | `mirror_analysis.txt` |
| ZEROGAIN (flag on) | 3261-3280 | TRADES (corrected) | −0.63 [−0.83, −0.45] | −0.027 [−0.063, 0.007] | −3.21 [−3.39, −3.03] | −0.001 [−0.005, 0.001] | `zerogain_corrected.txt` |

`zerogain_strict.txt` reads INVALID because its analyser carried the wrong binary hash, 5f4fec75 (the LOST/MIRROR binary). The campaign binary is 571c2b0d. The hash was fixed after the run and the fix was disclosed. The tables in the two files are identical.

**What happened and why**
- **B_cur works.** Every campaign saves 2.97–3.21 J, with accuracy within ±0.011. The skip rule (TII-1) skips 99.5% of the 868 MHz slots it considers (`lost_analysis.txt`).
- **A_cur fails on energy unless ZEROGAIN is on.** Without it CA spends more than FT: +0.16, +0.39 and +0.24 J.
- **ZEROGAIN's traced cause.** CA's subjects sat on 868 MHz 63.6% of the time, against 20.0% for FT. The zero-gain rule fixes that (energy −1.13 J), but switches per subject go from 39.4 to 84.8, and dA is −0.022 [−0.051, 0.006]. The result is TRADES.
- **Led to:** ZEROGAIN on as the base for all later pilots.

## 2. Screens C–F (dev seeds 9011–9035): data lost

These lived in /tmp and were wiped by a reboot on 2026-12-13. Only the numbers survive, and they come from the conversation:
- **W0–W7 screen, single run per seed:** best B_cur result 13/20 wins (W3 and W7). A_cur 6–11/20.
- **Jitter study D:** CA and FT outcomes are uncorrelated across jitter keys, so pairing does not cancel noise.

**Led to:** the 10-key jitter design (`--worldJitterM=3`).

The noise figures quoted then (A_cur sd 0.095, B_cur about 0.002) are of the same order as the pilots' measured within-seed sd (A_cur 0.080/0.082, B_cur 0.0030/0.0058), but they cannot be rechecked.

## 3. Pilot G (W7 against FT), with decompositions H and I

Dev seeds 9036–9055, 10 keys, 800 runs plus 60 floor-log reruns. W7 is ZEROGAIN + KeepLift + ReachSigma + EscOnly. Source: `pilot_G/reportG.md`.

| Config | dA5 [95% CI] | dE (J) [95% CI] | Strict wins | ICC dA5 |
|---|---|---|---|---|
| A_cur | −0.0097 [−0.0267, +0.0063] | −0.3013 [−0.4006, −0.1965] | 6 / 20 | 0.116 |
| B_cur | −0.0010 [−0.0021, +0.0001] | −1.5214 [−1.6411, −1.4083] | 9 / 20 | 0.368 |

The dev screen had shown A_cur +0.025, and it did not replicate. This is parity, not an edge.

**H** (`reportH.md`)
- **B_cur start-up lag.** FT escalates at cycle 0 off the huge prior covariance. CA needs 3 measured ranges in reach, and on average it has 2.06 in the cases where it lags.
- **Floor slot.** TII-1 skips it on 41% of applicable cycles; FT never does.
- **No gain from ranging more.** Ranging more than FT never gained accuracy.

**I** (`reportI.md`)
- **A_cur:** −34.8 cycles per run. Class (i), CA on a lower tier just before FT locks, accounts for −39.8 (115%). The other classes are lottery and cancel.
- **B_cur:** a small start-up lag, no heavy cases.
- **Where the saving comes from.** 64% of B_cur's saving comes from staying on 2.4 GHz rather than 868 MHz after lock, not from the skip.

**Led to:** make CA behave exactly like FT until the filter locks (two-phase).

## 4. Pilot J (W8 = W7 + two-phase flat-until-lock), with K

Seeds 9056–9075, 10 keys, 800 runs. Source: `pilot_J/reportJ.md`.

| Config | dA5 [95% CI] | dE (J) [95% CI] | Strict wins | ICC dA5 / dE | Phase-1 share |
|---|---|---|---|---|---|
| A_cur | −0.0002 [−0.0120, +0.0120] | −0.0350 [−0.0585, −0.0128] | 6 / 20 | 0.016 / 0.000 | 96.0% |
| B_cur | −0.0004 [−0.0012, +0.0001] | −1.4162 [−1.5211, −1.3026] | 10 / 20 | 0.000 / 0.563 | 5.7% |

**A_cur:** W8 removed the accuracy loss only by becoming FT. The saving fell to −0.035 J, and four seeds are exactly identical to FT.

**B_cur:** cheaper on all 20 seeds. Accuracy is a per-seed coin flip (ICC 0), and more keys make the strict test worse: the projection falls from 8.3 to 3.3 winners.

**K** (`reportK.md`)
- **The A_cur subjects' filters never lock.** Trace P is in the millions and above 12 on 100% of cycles.
- **Savings and losses share a band.** Pilot G's A_cur saving and its lock losses are in the same band (trace P > 12), so no threshold can keep one and drop the other.

## 5. L: no radio lever exists (`reportL.md`, existing data and code reading)

- **The strict rule needs a real edge.** About +0.0047 in B_cur (3.4 recovered cycles per worker-run) and about +0.067 in A_cur.
- **Every range-adding mechanism is already on for both arms.** CA's only extra measurement is UWB, at about 0.5 J per cycle. The 1.42 J saving buys about 2.8 UWB cycles, which would recover at most about 2 cycles.
- **A_cur:** recovering all of tag 0's lost cycles would add only +0.009.

## 6. M: FT's losses are filter-limited (`reportM.md`), leading to the CA-only reseed

| Quantity | Value |
|---|---|
| B_cur filter-limited lost cycles per worker-run (≥3 ranges from ≥3 sites) | 10.8 of 15.3 (70%): 4.6 before first lock, 6.2 after |
| Fresh multilateration on those cycles, B_cur | computable 49%; within 25 m on 94% of those (32% of all lost cycles); median 6.7 m vs filter 143 m |
| A_cur tag 0 | 5.1 of 32.1 filter-limited; fix computable 3% |
| A_cur subjects | 94% of lost cycles have < 3 ranges |

**Owner decision:** CA alone gets a covariance-aware filter recovery. This is disclosed as a system-level comparison.

**Built:** `--caFilterReseed` (local commit 0bd70162f). A fresh fix from the cycle's own ranges passes a χ² 99% residual test and a mirror-ambiguity test. If the filter disagrees with the fix by d² > 9.21, the position is reseeded. There is a 5-cycle refractory period.

## 7. Pilot M2 (W9 = W8 + caFilterReseed against FT): running

Seeds 9076–9095, 10 keys, 800 runs (all rc 0), binary sha 735237f5. Source: `pilot_M2/reportM2.md`.

| Config | dA5 [95% CI] | dE (J) [95% CI] | Strict wins | Phase-1 share | Reseeds per run |
|---|---|---|---|---|---|
| A_cur | −0.0901 [−0.1076, −0.0733] | −0.016 [−0.055, +0.025] | 0 / 20 | 98.5% | 25.7 |
| B_cur | −0.2318 [−0.2526, −0.2125] | −0.380 [−0.502, −0.255] | 0 / 20 | 63.4% | 160.3 |

**The reseed as built is destructive.** In B_cur most of the loss is in the "tie" class, −700 to −1200 cycles per run: both arms lock at the same time and W9 then loses the lock. The reseeds are firing on filters that were already locked and pushing them off. The phase-1 share also rose from 5.7% to 63.4%.

The trigger was widened from "before first lock or out of a coast" to "every cycle with ≥3 sites". The fix also may use different ranges from those reportM measured (2.4 GHz ToF to static anchors). Both are under diagnosis (`pilot_M2/reportN.md`).

### 7b. Cause and correction (`pilot_M2/reportN.md`, `pilot_M2/keep/checkN.md`)

**Cause.** The fix was solved from every range in the cycle, including 868 MHz RSSI ranges with a median σ of about 1.3 km. The ≥3 gate counted ranges from any tier, so a fix could pass with fewer than 3 precise sites. Those fixes were 250–850 m off, with an invalid P_fix.
- 45% of reseeds hit a filter that was already within 25 m, and 81% of those were pushed off.
- Every reseed left trace P > 12, which sent the node back to phase 1.

**Correction (commit 86fc5dcc8).** Fixes use only 2.4 GHz and UWB ToF ranges to static anchors. They require at least 3 distinct static sites. The trigger is the original one (after a coast).

**Check (3 seeds per config, K=1).**
- B_cur: +0.5 cycles per worker-run.
- A_cur: −4.1, which comes from the two-phase design, not the reseed.
- Only 1 reseed fired in 30 worker-runs, and it hurt.

**Conclusion.** The corrected reseed is harmless but almost never fires. Most lost cycles have fewer than 3 static sites in range, so no fix exists to reseed from. The recoverable gain is under 1 cycle per worker-run, against the 3.4 the strict rule needs.

Pilot M2's raw output was archived (`archive/pilot_M2_percycle.tar.gz`) and deleted after the compact CSV reproduced reportM2.

## 7c. Pilot P (W8 against FT, B_cur only, dev seeds 9096-9115; `pilot_P/reportP.md`)

Run to choose the per-seed accuracy tolerance for the endgame registration: 20 seeds, K=10, 400 runs (all rc 0), same binary and flags as pilot J (sha 2c292609).

| Set | Seeds | dA5 [95% CI] | dE (J) [95% CI] | R0 strict | tol -0.0025 | tol -0.005 |
|---|---|---|---|---|---|---|
| Pilot P | 20 | -0.0000 [-0.0002, +0.0002] | -1.349 [-1.449, -1.249] | 9 / 20 | 20 / 20 | 20 / 20 |
| Pooled with pilot J | 40 | -0.0002 [-0.0006, +0.0001] | -1.383 [-1.456, -1.305] | 19 / 40 | 39 / 40 | 39 / 40 |

The only failing seed in the pool is 9067 (mdA_s -0.0066), caused by one key (key 2, dA5 -0.0764). The dev data cannot separate -0.0025 from -0.005. The projection of P(all 20 pass) at K=50 depends on how the lottery key is modelled: 0.87 (R1) and 1.00 (R2) with pooled-key resampling, 0.58 and 0.71 with within-seed resampling.

## 7d. REG-B: the registered endgame test (`report/REG_B_RESULT.md` in the catbl-2phase repo; prereg commit 3a1d65292)

B_cur, W8 against FT, fresh seeds 3281-3300, 50 jitter keys per seed, 2000 runs (all rc 0, no missing key), binary sha 2c292609. Run 2026-12-14 13:45 to about 20:20 IST (a 2 h host-sleep pause in the middle, no effect on results).

**Headline, as pre-registered: R1 (mdA_s >= -0.0025) holds on all 20 seeds, together with mdE_s < 0 on all 20 seeds.**

| Rule | Seeds passing (with energy rule) |
|---|---|
| R0 strict (mdA_s >= 0) | 10 / 20 |
| R1 (>= -0.0025) | 20 / 20 |
| R2 (>= -0.005) | 20 / 20 |

- Grand mean dA5 +0.0002 [-0.0001, +0.0006]; dE -1.453 J [-1.540, -1.365]. Max mdE_s -1.060 J (all 20 negative).
- Worst seed 3291: mdA_s -0.00089 (margin +0.00161 to R1).
- Seed 3298 has SE 0.0023 because of one positive key (key 31, +0.1153); without it the seed mean is +0.0001. No negative lottery key of the seed-9067 kind appeared.

**What this does and does not say.** Strict (R0) holds on only 10 of 20 seeds, and most of those failures are -0.0001 or round to -0.0000. The supported claim is "cheaper on every seed, accuracy within 0.0025 of FT on every seed", NOT "more accurate on every seed". The owner's original strict goal (dA >= 0 on every seed) is not met. A_cur stays not met (no energy saving under W8) and is out of scope of this registration.

## 7e. 5 km (A_cur): why flat plus CA cannot beat flat on every seed

Sources: `diag_A/reportQ.md`, `diag_A/reportR.md`, `diag_A/reportS7.md`, `pilot_Q/reportQ2.md`. Dev seeds 9116-9125 unless stated; nothing here is registered evidence.

**Where W8 differs from FT on A_cur.** TP-1 keeps 96% of A_cur node-cycles in the flat phase (reportQ, Q4/C1), so W8 is FT for most of the run. The whole spread comes from the 73% of keys (146 of 200, pilot J) in which tag 0 leaves phase 1 at least once. Every key with zero exits is bit-identical to FT (54 of 54, dA5 = 0 and dE = 0); the 146 keys with an exit have key-level dA5 SD 0.097 and mean dA5 -0.0003, mean dE -0.048 J (reportQ section 6, C1). Every exit in A_cur is on tag 0. A zero-true-effect campaign therefore passes "seed mean >= -0.0025 on all 20 seeds" with probability about 1e-5 at K = 50 (about 3e-5 for the mixed population): adding keys does not help.

**TP-2 (lock 3, re-entry 6, exit dwell 10) makes A_cur identical.** Tag-0 exits go to zero in all 100 runs and the run is FT: W14 (W8 + the three TP-2 flags, nothing else), 100 keys, dA5 = 0 and dE = 0 exactly on 100 of 100, and a per-cycle comparison of every trace column of all five nodes shows 0 differing keys (reportQ2, "W14 dwell only"). An exact tie, which also means no energy saving on A_cur.

**Every attempt to save energy on A_cur on top of the tie loses accuracy (reportQ2).**
- DV-1 (skip active-tier polls after dead ones), W10 = W14 + DV-1 N=2: dE -0.131 J, dA5 -0.0261 [-0.0488, -0.0025]; R0/R1/R2 pass on 3 of 10 seeds; dA5 is exactly 0 on only 4 of 100 keys, key SD 0.105. The 250 vetoed polls per subject-run (35% of cycles) include rare lock-enabling ranges.
- Gentler DV-1: W11 (N2, after first fix, probe every 4) dE -0.119 J, dA5 -0.0307; W12 (N4, probe every 2) dE -0.061 J, dA5 -0.0137. Neither preserves trajectories (4% of W11 keys have dA5 exactly 0).
- W13 (TP-2 + tag-0 UWB futility exit, 6 keys): tag 0 differs at cycle 8 and all 24 subject traces diverge 13-27 cycles later, through the MAC mesh coupling (tag 0 and subjects, 3-4 km apart, share neighbour tables, relays and refused receptions to sleeping nodes), not the interference registry. Per-key dE +0.2 to +0.5 J, dA5 -0.185 to +0.231. Any change to what tag 0 does re-rolls the subjects.

**Radio-neutral energy is 1-5% and the large part would game the metric (reportR).** totalJ is radio only; CAD + idle + sleep is about 0.05 J. Edge uplink and downlink cuts would score on A5 only because the error is the node's own onboard estimate and no edge-side estimate is simulated. The remaining 95-99% is ranging exchanges. The "ghost poll" (suppressing billing for an exchange that still happens) was rejected as energy-accounting fraud: any skip must be a real skip.

**Brute force does not work either (reportR).** At key-level SD 0.10 and a true effect of 0, K = 10,475 keys per seed gives P(all 20 seeds pass R1) >= 0.9: about 419,000 runs, 388 h (16 days) at 20 s per run, 6 in parallel. A true effect of +0.0025 / +0.005 / +0.01 would need K = 2619 / 1164 / 419.

**Finder geometry leaves no accuracy lever (reportS7).** 30 A_cur FT runs, 120 subject-runs, 86,400 subject-cycles: the nearest finder is never closer than 1856 m (median 4647 m; two searchers at 1.2 m/s starting at the camp, mode 2 sweep after 300 s without gateway contact, at most 2.16 km of walking). Cycles with a finder within 900 m (2.4 GHz) or 30 m (UWB): 0. Finder ranges that arrive are long-range 868 MHz LoRa ranges. Of 4825 missed contacts within 3000 m, 72% are 868 duty-cap skips and 17% link loss; none is a wrong-tier choice. A delivered contact adds about +0.04 cycles at 25 m in the next 10; 65 of the 66 entries into 25 m had a gateway range. Realistic dA5 about +0.001; the hard ceiling is +0.022 pooled (above +0.04 on 3 of 10 seeds). No rule proposed.

**W14 on B_cur (dwell only, no DV-1).** Cheaper on 10 of 10 dev seeds: dE -1.300 J [-1.413, -1.183] (REG-B -1.453, pilot P -1.349); worst seed mdE_s -1.012 J. dA5 +0.00001, key SD 0.00008, exactly 0 on 99 of 100 keys; R0, R1 and R2 each pass on 10 of 10 seeds with the energy rule. The dwell rule keeps the B_cur saving and removes almost all of the per-key accuracy lottery.

**Conclusion.** On A_cur the available choices are an exact tie with FT (TP-2, W14) or an energy saving bought with lost accuracy and a re-rolled lottery (W10-W13). There is no radio-neutral lever, no tier lever in finder contacts, and brute-force K is impractical. "CA beats flat on every seed" cannot be shown at 5 km; "CA equals flat exactly, and is cheaper at 750 m" can.

## 7f. REG-C: the registered dwell-rule test (`report/REG_C_RESULT.md` in the catbl-2phase repo; prereg commit fb8988642, result commit 4e3f2706d)

W14 (W8 + TP-2 dwell rule: lock 3, re-entry 6, exit dwell 10) against FT, fresh seeds 3301-3320, 10 jitter keys per seed, both configurations, 800 runs (all rc 0, no missing key; the one-time rerun pass was a no-op). Binary `pilot_Q/bin2`, sha 22e026ea (stamped dirty, disclosed). Run 2026-12-14 23:31 to 2026-12-15 10:44 IST.

**B_cur (primary), as pre-registered: R1 (mdA_s >= -0.0025) passes on all 20 seeds, together with the energy rule on all 20.**

| Rule | Seeds passing (with energy rule) |
|---|---|
| R0 strict (mdA_s >= 0) | 16 / 20 |
| R1 (>= -0.0025) | 20 / 20 |
| R2 (>= -0.005) | 20 / 20 |

- dE -1.301 J [-1.416, -1.191]; worst seed 3319 mdE_s -0.915 J (all 20 negative). dA5 +0.00004 [-0.00001, +0.00011].
- 186 of 200 keys exactly 0 in dA5; key SD 0.00043 (REG-B W8: about 0.02); largest |dA5| 0.00389.
- The four strict failures are 3301 (-0.00008), 3304 (-0.00011), 3307 (-0.00003), 3314 (-0.00003), that is net -3, -4, -1 and -1 cycles at 25 m out of 36,000 per seed. Worst margin to R1: +0.0024.

**A_cur (secondary): exact tie holds.** 200 of 200 pairs have E and A5 equal to FT's exactly, and the per-cycle traces are identical in every shared column of all five nodes. No saving, by construction (section 7e).

**The claim.** On the endgame (B_cur): cheaper on every seed and within 0.0025 of FT in accuracy on every seed (strictly no worse on 16 of 20; the other four lose 1-4 cycles of 36,000). On 5 km (A_cur): identical to FT on every run, with no energy saving.

## 8. Current state

| Candidate | B_cur dE | B_cur dA5 | A_cur dE | A_cur dA5 | Strict wins A / B |
|---|---|---|---|---|---|
| ZEROGAIN (registered) | −3.21 | −0.001 | −0.63 | −0.027 | n/a |
| W7 (pilot G) | −1.52 | −0.0010 | −0.30 | −0.0097 | 6 / 9 |
| W8 (pilot J) | −1.42 | −0.0004 | −0.035 | −0.0002 | 6 / 10 |
| W9 (pilot M2) | −0.38 | −0.232 | −0.016 | −0.090 | 0 / 0 |
| W8 REG-B (registered, seeds 3281-3300, K=50) | −1.453 | +0.0002 | not run | not run | B: 10 / 20 strict; R1 (≥ −0.0025) 20 / 20; R2 20 / 20 |
| W14 REG-C (registered, seeds 3301-3320, K=10) | −1.301 | +0.00004 | 0 (identical to FT, 200/200 runs) | 0 | B: 16 / 20 strict; R1 20 / 20; R2 20 / 20; A: exact tie |

The campaign and pilot rows use different seeds; only the pilots are jitter-averaged.

**Where things stand**
1. **Energy** is solved in B_cur (REG-B and REG-C: cheaper on all 20 registered seeds each) and not in A_cur, where W14 is identical to FT.
2. **Accuracy** is at parity, not ahead. The dwell rule cut the strict failures from 10 of 20 seeds (REG-B, W8) to 4 of 20 (REG-C, W14), each of 1-4 cycles of 36,000; within 0.0025, all 20 registered seeds pass in both tests.
3. **A_cur is blocked by subject filters that never lock.** No radio lever exists, and the reseed has almost nothing to work with there. With the TP-2 dwell rule A_cur is an exact tie with FT, confirmed on 200 of 200 registered runs (sections 7e, 7f).
4. **The only identified source of a real edge is the filter in B_cur.** M2 tests it.

## Provenance caveats

- **BEN has no analysis file.**
- **LOST and MIRROR share binary 5f4fec75** although their registered commits differ.
- **The pilot binaries are stamped "dirty".** They were built from working trees whose edits were committed afterwards: G 7441b222f, J e3b80d710, M2 ae50bac48. The sha256 of each binary is exact; the commit labels in the reports are approximate.
- **`pilot_M2/anJ.py`'s header names pilot J's binary.** The real M2 binary is 735237f5.
- **`lostwFTdn2` ran on BEN's registered seeds 3201–3214** as Phase A development material, before the LOST prereg.
