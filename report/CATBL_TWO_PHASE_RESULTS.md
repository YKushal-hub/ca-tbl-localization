# CA-TBL against the flat threshold: from `--benefitArm` to REG-C (2026-12-11 to 2026-12-15)

This report ties together the line of work on branch `work/2026-12-13-two-phase`. It separates three kinds of evidence, and marks each number with its kind:
**REGISTERED** (pre-registration committed before the first run, fresh seeds, rules fixed in advance), **DEV** (development pilots on dev seeds; not registered; used to choose designs and tolerances), and **DIAGNOSTIC**
(measurements on existing runs). The small text records it cites were copied into `report/records/catbl_two_phase/` (see its README.md for the original `/home/kushal/catbl_work/` paths); run data, tars and the pilot and campaign directories stay outside the repository, and `DATASETS_SUMMARY.md` (copied there) is their inventory.

**Terms.** CA = `ca_tbl_full`. FT = `fixed_threshold` (escalates when tr(P) > 12 m^2, demotes after five cycles below 6 m^2). A5 = pooled share of cycles with errM <= 25 m over the five workers. E = mean totalJ over subject rows 1-5.
A_cur = the 5 km preset configuration. B_cur = the endgame (`--boxHalf=750 --finderMode=1`). dA, dE = CA minus FT. The owner's goal: on every seed, lower energy and dA >= 0 (strict), seed means taken over jitter keys.

## 1. The question and the four campaigns (REGISTERED, 2026-12-11)

`--benefitArm=ca_tbl` (DD 82) lets TII-1's predicted-benefit rule drive CA-TBL itself. Four 20-seed campaigns followed, each registered before its run (`report/BEN_CATBL_RESULT.md`, `LOST_CATBL_RESULT.md`,
`MIRROR_CATBL_RESULT.md`, `ZEROGAIN_CATBL_RESULT.md`):

| Campaign | Seeds | Verdict | A_cur dE (J) | A_cur dA5 | B_cur dE (J) | B_cur dA5 |
|---|---|---|---|---|---|---|
| BEN | 3201-3220 | DOES NOT BEAT | +0.16 | -0.0066 | -3.11 | +0.0003 |
| LOST (flag on) | 3221-3240 | DOES NOT BEAT | +0.39 | +0.005 | -2.97 | +0.011 |
| MIRROR | 3241-3260 | DOES NOT BEAT | +0.24 | -0.015 | -3.15 | +0.001 |
| ZEROGAIN (flag on) | 3261-3280 | TRADES | -0.63 | -0.027 | -3.21 | -0.001 |

B_cur always saves about 3 J with accuracy unchanged. A_cur costs more energy than FT in the first three, because CA's unreachable subjects sat on 868 MHz 63.6% of the time against FT's 20.0%. ZEROGAIN fixes that (-1.13 J) and
trades it for accuracy. Disclosures: BEN has no analysis file; LOST and MIRROR share binary 5f4fec75; `report/records/catbl_two_phase/zerogain_strict.txt` reads INVALID because its analyser carried that wrong hash (the corrected file carries the verdict).

## 2. Failure diagnosis (DEV and DIAGNOSTIC, 2026-12-11 to 12-13)

The owner's strict goal needs dA >= 0 on each seed. Pilots on dev seeds (800 runs each, 10 jitter keys per seed, `--worldJitterM=3`, DD 85) found:
- **Pilot G, W7 = ZEROGAIN + KeepLift + ReachSigma + EscOnly (DEV, seeds 9036-9055).** A_cur dA5 -0.0097, dE -0.301 J, 6/20 strict wins; B_cur dA5 -0.0010, dE -1.521 J, 9/20. The dev screen's A_cur +0.025 did not replicate.
  - H: B_cur has a start-up lag (FT escalates at cycle 0 off the huge prior covariance; CA needs three ranges), and ranging more never gained accuracy.
  - I: A_cur's loss is class (i), CA on a lower tier just before FT locks (-39.8 of -34.8 cycles per run); the rest is lottery. 64% of B_cur's saving comes from staying on 2.4 GHz after lock, not from the skip.
- **K.** A_cur subjects' filters never lock (trace P in the millions, above 12 on 100% of cycles); the cycles where W7 saved and the cycles where it lost lock share one band, so no tr(P) threshold separates them.
- **L: no radio lever.** The strict rule needs a real edge (+0.0047 in B_cur, +0.067 in A_cur). UWB, CA's only extra measurement, costs about 0.5 J per cycle; the 1.42 J saving would buy at most about 2 recovered cycles.
- **M: FT's losses are filter-limited.** In B_cur 70% of lost cycles have at least three ranges; a fresh multilateration is within 25 m on 94% of those. This led to a CA-only filter reseed (DD 90).
- **M2 (W9 = W8 + reseed, DEV, seeds 9076-9095):** destructive as built (A_cur dA5 -0.0901, B_cur -0.2318, 0 of 20 wins). Cause: 868 MHz RSSI ranges in the multilateration; 81% of reseeds hitting an already-locked filter pushed it off.
  Corrected (86fc5dcc8: 2.4 GHz / UWB ToF ranges to at least three static sites only) it is harmless but fires almost never. Not adopted.
Led to: make CA behave exactly like FT until the filter has locked.

## 3. The two-phase design (DD 88, 89; `Architecture.md` sections 2.3 and 9.2)

A per-node uncertainty flag U. Phase 1 (U true): CA takes FT's escalation and demotion branches and keeps the 868 MHz floor slot; the benefit rule, ZEROGAIN and ReachSigma do not run. Phase 2 (U false): CA's own rules run. U leaves phase 1 when
tr(P) <= L for D consecutive counted cycles and returns when tr(P) > R. Counted cycles are those that reach the tier decision (`nAnchors >= 3` or `nAnchors == 1`). TP-1: L = 6, R = 12, D = 1 (FT's own hysteresis). TP-2 (W14): L = 3, R = 6, D = 10.

- **Pilot J (W8 = W7 + TP-1, DEV, seeds 9056-9075).** A_cur dA5 -0.0002, dE -0.035 J (W8 is FT for 96% of node-cycles); B_cur dA5 -0.0004, dE -1.416 J, cheaper on 20/20, strict 10/20; phase-1 share 5.7%. Pilot P (B_cur only, DEV, seeds 9096-9115):
  dE -1.349 J, strict 9/20, R1 and R2 20/20; pooled with J the only R1/R2 failure of 40 seeds is 9067 (one key, -0.0764). These fixed the tolerance of the registration at 0.0025 and 0.005.

## 4. REG-B (REGISTERED; B_cur, W8 vs FT; `report/REG_B_RESULT.md`, prereg 3a1d65292, result 14faf1f1c)

Seeds 3281-3300, 50 keys each, 2000 runs, all rc 0. Headline as fixed in advance: **R1 (mdA_s >= -0.0025) on all 20 seeds with mdE_s < 0 on all 20**; R2 20/20; strict R0 10/20. dE -1.453 J [-1.540, -1.365]; worst mdE_s -1.060 J;
worst mdA_s -0.00089. A_cur was out of scope (W8 saves nothing there). Claim supported: cheaper on every seed, within 0.0025 of FT on every seed. NOT "more accurate on every seed".

## 5. Why the strict goal fails at 5 km, and what was tried (DIAGNOSTIC and DEV)

`report/records/catbl_two_phase/ANALYSIS_REPORT.md` section 7e (non-repo) and `report/records/catbl_two_phase/reportQ.md`, `report/records/catbl_two_phase/reportR.md`, `report/records/catbl_two_phase/reportS7.md`, `report/records/catbl_two_phase/reportQ2.md`:
- **All A_cur divergence is tag-0 phase-1 exits (C1).** Of 200 pilot-J A_cur pairs, the 54 keys with no exit are bit-identical to FT (dA5 = 0 and dE = 0); the 146 keys with at least one exit have key SD of dA5 0.097. A zero-effect campaign passes "seed mean >= -0.0025 on all 20 seeds"
  with probability about 1e-5 at K = 50: more keys do not help.
- **TP-2 (lock 3, re-entry 6, dwell 10) makes A_cur identical to FT** (zero tag-0 exits in 100 of 100 dev runs).
- **Every energy saving on top of it lost accuracy (A_cur, DEV, seeds 9116-9125, K = 10).** DV-1 dead-poll veto W10: dE -0.131 J, dA5 -0.0261, R0/R1/R2 3/10 seeds, dA5 exactly 0 on 4 of 100 keys. W11: dE -0.119, dA5 -0.0307. W12: dE -0.061, dA5 -0.0137. W13 (tag-0 UWB futility, six keys):
  tag 0 differs at cycle 8, all 24 subject traces diverge 13-27 cycles later, through a mesh coupling inferred from the NW-0 mesh counters (the exact frame was not identified); per-key dE +0.2 to +0.5 J, dA5 -0.185 to +0.231.
- **Radio-neutral levers are 1-5% of totalJ** (uplink, downlink, CAD, idle, sleep about 0.05 J); the large pieces would only score on A5 because errM is the node's own onboard estimate and no edge-side estimate is simulated. The "ghost poll" (billing suppressed for an exchange that still
  happens) was rejected as energy-accounting fraud.
- **Brute force:** at key SD 0.10 and a true effect of 0, K = 10,475 keys per seed gives P(all 20 pass) >= 0.9: about 419,000 runs.
- **S7, finder contact (30 A_cur runs).** The nearest finder is never within 1856 m of a subject (two searchers at 1.2 m/s from a camp 4.5-5 km away); no 2.4 GHz or UWB finder contact exists; 72% of missed in-reach 868 contacts are duty-cap skips; realistic dA5 +0.001, ceiling +0.022. No rule.

## 6. REG-C (REGISTERED; W14 vs FT, B_cur primary and A_cur secondary; `report/REG_C_RESULT.md`, prereg fb8988642, result 4e3f2706d)

W14 = W8 + `--twoPhaseLockLevelM2=3 --twoPhaseReentryM2=6 --twoPhaseExitDwell=10`. Seeds 3301-3320, keys 1-10, 800 runs, all rc 0, binary 22e026ea (stamped dirty, disclosed; clean-build reproduction in the result file).
- **B_cur, as fixed in advance: R1 on all 20 seeds with the energy rule on all 20**; R2 20/20; strict R0 16/20 (four seeds lose 1-4 cycles of 36,000). dE -1.301 J [-1.416, -1.191]; worst mdE_s -0.915 J; worst mdA_s -0.00011; 186 of 200 keys exactly 0; key SD 0.00043.
- **Cost of the dwell:** the B_cur saving is -1.301 J here against -1.453 J in REG-B (different seeds, about 10% less); on the same dev seeds -1.336 J (W10) against -1.300 J (W14), about 0.15 J per worker, in exchange for strict R0 on 16 of 20 seeds instead of 10 of 20.
- **A_cur, exact tie: HOLDS on 200 of 200 pairs** (E, A5 and every trace column of all five nodes). No saving, by construction.
- **DEV evidence it was built on** (seeds 9116-9125, K = 10, `report/records/catbl_two_phase/reportQ2.md` "W14 dwell only"): B_cur dE -1.300 J, R0 10/10, dA5 exactly 0 on 99 of 100 keys; A_cur 100/100 identical.

## 7. The claim, exactly

- **On the endgame (B_cur):** cheaper on every one of 20 registered seeds (dE -1.30 J to -1.45 J in the two registered tests) and within 0.0025 of FT in accuracy on every seed; strictly no worse on 16 of 20 (REG-C) and 10 of 20 (REG-B, without the dwell rule).
- **At 5 km (A_cur):** CA with the dwell rule is FT, run for run, with no saving. No mechanism tried could save energy there without losing accuracy and re-rolling the lock lottery.
- **Not claimed:** "more accurate than FT on every seed"; any A_cur saving.

## 8. Mechanisms and their status

| DD | Flag(s) | Status |
|---|---|---|
| 82 | `--benefitArm` | component of every system above (gate G198) |
| 83 | `--benefitZeroGainCheapest` | TRADES alone; component of W7/W8/W14 |
| 84 | `--benefitSkipKeepLift`, `--benefitReachSigma`, `--benefitReachSigmaEscOnly` | components of W7/W8/W14 |
| 85 | `--worldJitterM/Key` | measurement design |
| 86 | `--lostModeInflate` | not adopted (DOES NOT BEAT) |
| 87 | `--floorLog`, `--nisLog`, `--shadowFloorVeto`, `--shadowFinderContact` | diagnostic only |
| 88 | `--twoPhaseFlatUntilLock` | registered positive (REG-B) |
| 89 | `--twoPhaseLockLevelM2`, `--twoPhaseReentryM2`, `--twoPhaseExitDwell` | registered positive (REG-C) |
| 90 | `--caFilterReseed` | not adopted (negative) |
| 91 | `--subjDeadPollVeto*` | not adopted (negative) |

All are default off. Gate G199 (`scripts/two_phase_gate.sh`) covers 88-91 and the off identity of 83-87.

## 9. Provenance caveats (carried over)

- BEN has no analysis file. LOST and MIRROR share binary 5f4fec75 although their registered commits differ. `report/records/catbl_two_phase/zerogain_strict.txt` is INVALID by an analyser-hash error, disclosed; the corrected file carries the same tables.
- The pilot binaries are stamped "dirty": built from working trees whose edits were committed afterwards (G 7441b222f, J e3b80d710, M2 ae50bac48; REG-C's binary: built at d02650250 dirty 3, committed as 02365a92c). The sha256 of each binary is exact; the commit labels are approximate.
- `report/records/catbl_two_phase/anJ.py`'s header names pilot J's binary; the real M2 binary is 735237f5.
- `lostwFTdn2` ran on BEN's registered seeds 3201-3214 as Phase A development material, before the LOST prereg.
- Screens C-F (dev seeds 9011-9035) lived in /tmp and were lost to a reboot on 2026-12-13; only their numbers survive, from the session record.
