# reportQ: why two-phase W8 cannot beat FT on A_cur (5 km), and what could be switched more aptly

Existing data only (pilot J A_cur/B_cur W8 and FT, pilot G A_cur W7 and FT; per-cycle files extracted from `archive/pilot_J_percycle.tar.gz` and `pilot_G_percycle.tar.gz`, then deleted). No runs, no commits, no engine edits. Scripts in this directory: `load.py` (builds the cache), `q0.py`, `q1.py`, `q2.py`, `q3.py`, `q4.py`, `q5.py`, `q5b.py`, `q5c.py`; outputs `q*.md` are pasted below unedited. Population everywhere: 200 runs per arm per config (20 seeds x 10 keys), 5 workers each, 720 cycles per worker.

## 0. What was already tested or ruled out (from ANALYSIS_REPORT.md, reportG/H/I/J/K/L/M/M2/N)

1. ZEROGAIN (sit on the cheaper tier when nothing is predicted to help) fixed CA's 868 MHz occupancy on A_cur subjects (63.6% against FT's 20%) and gave dE -0.63 J, but dA -0.027 (campaign, TRADES).
2. W7 (ZEROGAIN + KeepLift + ReachSigma + EscOnly), pilot G: A_cur dE -0.30 J, dA5 -0.0097, 6/20 strict wins. reportI: the A_cur lock losses are class (i): CA on a lower tier just before FT locks (-39.8 of -34.8 cycles per run).
3. reportK: A_cur subjects' trace P is in the millions and above 12 on 100% of cycles; the cycles where W7 saved energy and the cycles where it lost lock both sit in the trace-P > 12 band, so no trace-P threshold separates them.
4. W8 (two-phase flat-until-lock): A_cur became FT (96% of node-cycles flat): dE -0.035 J, dA5 -0.0002, four seeds identical to FT.
5. reportL: no radio lever exists (UWB is the only extra range source, 0.5 J per cycle, bought with the 1.42 J B_cur saving would recover at most about 2 cycles); the strict rule needs about +0.067 dA5 in A_cur, i.e. a real accuracy edge, not savings.
6. reportM: A_cur subjects' lost cycles are 94% "fewer than 3 ranges", so no filter fix exists to recover them; the reseed (W9, then corrected) is destructive as built and inert when corrected.
7. Per-key A_cur dA5 within-seed variance is 0.0068 (SD about 0.08): any change that alters a subject's trajectory re-rolls the subject lock lottery, so the per-seed accuracy sign is a coin flip.

## Summary of Q0-Q5 (numbers in the sections below)

**Q0 (population).** The TP-1 counter sits after the coast return (`ca-tbl-policy.cc` 2420-2455, counter at 3092-3103), so it counts only cycles that reach the tier decision: `nAnchors >= 3` or `nAnchors == 1` (case D). Cycles with 0 ranges (coast) and with exactly 2 ranges (cases A/B, solved in the scenario) are skipped. This rule reproduces the run.log TP-1 numbers (uncertain, counted, U->false) exactly on 200 of 200 A_cur runs and 200 of 200 B_cur runs, so `traceSigma` in the trace IS the quantity the rule reads (trace P, m^2). A_cur: counted share of the 720 cycles is 64.3% for tag 0 and 28-31% for subjects. "About 95% flat" is correct as printed (96.0% of counted node-cycles); over all 720 cycles per worker with U carried through the uncounted cycles it is 98.3% (tag 0 91.5%, subjects 100.0%). Tag 0 is NOT permanently flat by the filter's state: its locked trace P sits at 7-140 (median 33), i.e. above 12 on 85.5% of its cycles and at or below 6 on 2.7%.

**Q1 (FT energy, A_cur, J per worker-run).** Tag 0 15.95 J: active tier 868 7.1%, 2.4 GHz 71.9%, UWB 21.0%. Subjects 11.09 J: 868 24.2%, 2.4 GHz 75.8%. DEAD POLLS (active tier >= 2.4 GHz and the active tier delivered no range, fix from the 868 floor or none): tag 0 9.12 J = 57.2% (2.4 GHz 5.98 J, UWB 3.15 J); subjects 7.92 J = 71.4%. Cycles in which NO tier delivered any range (nAnchors = 0, so nothing but the IMU prediction can move the estimate): 18.4% of tag-0 energy (2.94 J) and 51.3% of subject energy (5.70 J). hadFix = 0 cycles: 35.0% (tag 0), 87.2% (subjects). (b) "zero visible gateways at the active tier" is 62.0% for tag 0 but counts static gateways only, so it overstates (finders, peers and relays still deliver ranges); polled>0 with no range in the EKF is 7.2%. B_cur by contrast: dead polls are 21% of tag 0 (almost all UWB, 3.16 J) and 2.5% of subjects.

**Q2 (W7 vs FT, A_cur).** Reproduced: dA5 -0.0097, dE -0.3013 J. By worker: tag 0 dE -1.02 J, subjects -0.12 J each. Tier accounting: the saving is the cheaper 868 MHz cycles (the 868 slot skip, TII-1: 653 of 2156 slots skipped per run = 30%): rate effect -1.40 J (tag 0) and -1.36 J (subjects). Offsetting for subjects: the benefit rule keeps them on 868 MHz for 43 more cycles per run, and an 868 cycle costs 30 mJ against 12 mJ on 2.4 GHz in A_cur: occupancy effect +1.28 J on 868, -0.53 J on 2.4 GHz. ZEROGAIN (147 escalations per run, 16 on tag 0) is the counter-mechanism that moves subjects back to 2.4 GHz. Per cycle: where W7 is on a lower tier than FT, tag 0 saves 0.28 J per run (34 cycles) and subjects COST 0.39 J more (124 cycles); where W7 is higher, subjects save 0.29 J (81 cycles, the ZG effect). 25 m cycles per worker-run (W7 minus FT): tag 0 -2.2 (of 682); subjects -38.8, -4.0, +13.5, -3.2. So the savings come from the 868 skip and from W7 declining UWB at start-up on tag 0; the lock losses are in the subjects (first lock later: subject 2 cycle 434 -> 512), where W7's lower-tier cycles also save nothing.

**Q3 (separating feature).** None found. For W7-lower cycles on tag 0 the lock-loss-flagged share is 0.9-1.9% for every value of nAnchors, nRangesEkf, polled, vis2p4 and 1.3% on 868; the savings are concentrated where W7 sat on 2.4 GHz while FT was on UWB (0.67 cycles per run, +0.326 J, i.e. all of tag 0's lower-tier saving) and there the flagged share is 6.7% (vs 1.3%). For subjects the flagged share RISES with nAnchors (3.8% at 0, 4.7% at 1, 6.0% at 2, 9.1% at 3, 12.4% at 4) while the saving per cycle is negative (-7 to -10 mJ) for nAnchors >= 1 and +0.3 mJ at nAnchors = 0. The only "harmless" subset (nAnchors = 0, no range at all) saves nothing (+0.024 J per run over 72 cycles). Tables in section 3.

**Q4 (lock-level sweep, offline, FT/W8 traceSigma).** Re-entry at 2L. Phase-1 share of counted node-cycles (tag 0 / subjects / all 5): L=6 (today): 89.6 / 100 / 96.3%; L=25: 36.5 / 98.9 / 76.8%; L=100: 2.7 / 89.8 / 58.9%; L=1e3: 1.0 / 80.1 / 52.1%; L=1e4: 0.7 / 75.7 / 49.0%; L=1e6: 0.2 / 67.1 / 43.3%. Quality of "trace P <= L means locked" (precision / recall of errM <= 25 m): tag 0 at L=100: 97.1% / 91.4%; at L=1e3: 96.2% / 99.9%. Subjects at L=100: 70.5% / 40.7%; L=1e3: 56.3% / 97.8% (about 44% of the cycles that leave phase 1 are not within 25 m). Every level that releases tag 0 (L >= 25, effectively L=100) hands CA cycles that lie INSIDE the trace-P > 12 band (tag 0's locked P is 17-140), the band where W7's losses also sit; but on tag 0 that costs only -2.2 25 m cycles per run (-0.3%) for -1.02 J. For subjects no level helps: their P is 1e5-1e7 except in the rare lock (precision 56-70%), so levels up to 1e3 release 10-20% of subject cycles with poor precision and levels above release cycles that are mostly not locked. The 12/6 levels were set for B_cur (locked P ~3) and are 5-10x below A_cur tag 0's locked P, which is why W8 keeps tag 0 flat 89% of the time.

**Q5 (recommendations, all default-off, CA arms only; savings assume FT unchanged, so they add to dE directly).**
1. *Floor-first veto of the 2.4 GHz / UWB poll when the 868 floor is silent* (zero regret for the counted cycles). Predicate: in a CA cycle with active tier >= 2.4 GHz, range the 868 floor first; if it returns zero ranges, skip the active-tier ranging (charge CAD only, as the preemption path does at `ca_tbl_causal_sim.cc` ~14764-14765). Observable-only; 868 MHz reaches farther than 2.4 GHz to the same anchors. Lower-bound saving (cycles where both floor and active tier were silent, minus a 6.6 mJ floor slot): A_cur tag 0 1.78 J (11.2%), subjects 2.63 J each (23.7%) per worker-run, mean over 5 workers about -2.4 J; B_cur 0.07 / 0.08 J (inert). Cycles where the estimate could still change: 0 for the counted cycles (no range of any tier in the logged cycle); the unmeasured residual is cycles where the floor is silent but the 2.4 GHz poll would have delivered, which the trace cannot show (floor ranges per cycle are not logged); physical expectation ~0. Code: driver changes at the tag-0 ranging block (`ca_tbl_causal_sim.cc` 14768-14773 and 14803-14806, 14833-14839) and the subject block (~13150-13180: `actM = rangeS(act)` before the floor), plus a policy gate in `CaTblPolicy::Step` (a `CaTblPolicyConfig` bool, read where `flatPhase` is formed, ca-tbl-policy.cc ~3090-3103) so FT is untouched. Caveat: skipping the poll may also skip neighbour-table discovery frames that later feed relays and peers; not measurable here.
2. *UWB dead-poll exit in phase 1* (history, tiny regret). Predicate: on UWB, if `activeTierRanges == 0` for N = 3 consecutive cycles, step down to 2.4 GHz and veto UWB re-entry for the backoff; this is the existing DD 46 block (`ca-tbl-policy.cc` 3317-3361, `uwbFutilityCycles`, default 0, applies to every mode) restricted to CA arms by adding `m_config.mode != CA_TBL_MODE_FIXED_THRESHOLD`. All UWB cycles are in the first 20 cycles (median cycle 7-8), 78-84% of them dead. Savings per tag-0 run (offline on W8): A_cur 1.40-1.51 J (8.8-9.5% of tag 0 energy, 0.28-0.30 J mean over 5 workers), B_cur 1.28-1.42 J (8.6-9.5%); regret 0.04 (A_cur) / 0.13 (B_cur) usable-fix UWB cycles per run. These cycles are before the first lock, so the estimate could still change; the regret is those 0.04-0.13 cycles.
3. *Phase-1 exit level for two-phase* (the tuning the owner asked for). New constant `twoPhaseLockLevelM2` (default = `fixedVarThresholdM2`, i.e. unchanged) replacing `fixedVarThresholdM2 * 0.5` and `fixedVarThresholdM2` in the U rule (`ca-tbl-policy.cc` 3092-3101); proposed L = 100 (re-entry 200). Offline: tag 0 is in phase 1 2.7% of the time instead of 89.6% (precision 97%), subjects 89.8% (almost unchanged). Estimated from W7's tag-0 numbers: -1.0 J per tag-0 run (about -0.20 J on the 5-worker mean) for -2.2 25 m cycles (dA5 about -0.0006). This is an estimate, not "by construction": CA rules would then run on tag 0, and its different estimate may perturb subject peer ranges and re-roll the subject lock lottery (the A_cur per-key dA5 SD is about 0.08).

**Bottom line.** The two-phase scheme gives CA nothing on A_cur because the 12/6 level keeps tag 0 flat and the subjects can never leave it; and W7 (CA everywhere) lost the subjects' lock lottery without a separable saving. The savings that are free of accuracy effect are not switching changes but dead-poll vetoes (rec. 1: about -2.4 J on the 5-worker mean on A_cur, 3 orders of magnitude above W8's -0.035 J). None of this creates the accuracy edge the strict rule needs on A_cur (+0.067); per-seed accuracy on A_cur remains a coin flip whenever a subject trajectory changes.



---

# Q0 population check (pilot J W8, A_cur and B_cur; code rule: ca-tbl-policy.cc 3092-3103 on trigVar = traceSigma)

## A_cur

| counted-cycle definition | runs whose per-run TP-1 (uncertain, counted, to-false) == run.log | tag-0 only match |
|---|---|---|
| nAnchors>=3 or nAnchors==1 (caseD) | 200 of 200 | 200 of 200 |
| hadFix or nAnchors==1 | 0 of 200 | 0 of 200 |
| hadFix only | 0 of 200 | 0 of 200 |
| nAnchors>=3 | 0 of 200 | 0 of 200 |
| nAnchors>=1 | 0 of 200 | 0 of 200 |

Per worker (mean over 200 runs): share of the 720 cycles that reach the decision (counted); phase-1 share over counted cycles (what TP-1 prints); phase-1 share over ALL 720 cycles with U carried through coast cycles; share of all 720 cycles with traceSigma > 12; share with traceSigma <= 6

| worker | counted share | U share (counted) | U share (all 720) | traceSigma>12 (all) | traceSigma<=6 (all) |
|---|---|---|---|---|---|
| tag 0 | 64.3% | 89.0% | 91.5% | 85.5% | 2.7% |
| subject 2 | 30.6% | 100.0% | 100.0% | 100.0% | 0.0% |
| subject 3 | 28.5% | 100.0% | 100.0% | 100.0% | 0.0% |
| subject 4 | 27.8% | 100.0% | 100.0% | 100.0% | 0.0% |
| subject 5 | 29.8% | 100.0% | 100.0% | 100.0% | 0.0% |
| all 5 | 36.2% | 96.0% (cycle-weighted) | 98.3% | 97.1% | 0.5% |

## B_cur

| counted-cycle definition | runs whose per-run TP-1 (uncertain, counted, to-false) == run.log | tag-0 only match |
|---|---|---|
| nAnchors>=3 or nAnchors==1 (caseD) | 200 of 200 | 200 of 200 |
| hadFix or nAnchors==1 | 0 of 200 | 0 of 200 |
| hadFix only | 1 of 200 | 3 of 200 |
| nAnchors>=3 | 0 of 200 | 2 of 200 |
| nAnchors>=1 | 0 of 200 | 0 of 200 |

Per worker (mean over 200 runs): share of the 720 cycles that reach the decision (counted); phase-1 share over counted cycles (what TP-1 prints); phase-1 share over ALL 720 cycles with U carried through coast cycles; share of all 720 cycles with traceSigma > 12; share with traceSigma <= 6

| worker | counted share | U share (counted) | U share (all 720) | traceSigma>12 (all) | traceSigma<=6 (all) |
|---|---|---|---|---|---|
| tag 0 | 96.1% | 4.6% | 4.5% | 2.1% | 89.7% |
| subject 2 | 83.9% | 7.0% | 7.4% | 5.4% | 88.3% |
| subject 3 | 90.2% | 6.6% | 7.1% | 4.8% | 88.9% |
| subject 4 | 93.8% | 5.8% | 6.2% | 4.0% | 90.3% |
| subject 5 | 95.4% | 5.1% | 5.6% | 3.9% | 91.1% |
| all 5 | 91.9% | 5.7% (cycle-weighted) | 6.2% | 4.1% | 89.7% |

Skipped (not counted) tag-0 cycles in A_cur W8, all runs: nAnchors distribution among skipped / counted:
skipped {0: 29657, 2: 21770}  counted {1: 22444, 3: 29644, 4: 17324, 5: 23161}

---

fixTier semantics (ca_tbl_causal_sim.cc 15378-15385 and the comment at 9485): fixTier is the radio that produced the fix; on a hybrid arm it is 868 whenever the escalated tier returned fewer than three ranges and the floor was used (usedFloor), and with fuseFA it is the active tier only if the active tier returned at least one range. vis* columns count static GATEWAYS inside the nominal range (VisibleCount on dep.anchors): finders, relays and peers are not counted, and visUwb excludes finders unless uwbCoverageIncludesFinders, so vis = 0 does not mean no ranges.

# Q1 FT energy decomposition (pilot J FT runs, 200 per config; per run per worker, J). Per-cycle energy = diff(cumJ), booked to the row's activeTier.

## A_cur (FT)

max |cumJ[-1] - totalJ| over all workers/runs: 0.0122 J (per-cycle energies sum to the totals)

**tag 0**: total 15.95 J per worker-run

| bucket | J per worker-run | % of total |
|---|---|---|
| (a) active tier 868 | 1.134 | 7.1% |
| (a) active tier 2.4 | 11.472 | 71.9% |
| (a) active tier UWB | 3.342 | 21.0% |
| (e) DEAD POLL: active tier >= 2.4 and fixTier < activeTier (the active tier delivered no ranges; the fix came from the 868 floor or there was none) | 9.123 | 57.2% |
|     on 2.4 GHz | 5.976 | 37.5% |
|     on UWB | 3.147 | 19.7% |
| (d) cycles with hadFix = 0 | 5.575 | 35.0% |
|     of which on 2.4/UWB (tier >= 1) | 5.081 | 31.9% |
| nAnchors = 0 (no range at all), any tier | 2.939 | 18.4% |
|     on 2.4 GHz | 2.667 | 16.7% |
|     on UWB | 0.000 | 0.0% |
| nAnchors in {1,2} | 3.764 | 23.6% |
| nAnchors >= 3 | 9.245 | 58.0% |
| 2.4/UWB cycles with nAnchors < 3 (fewer than a 2-D fix) | 6.141 | 38.5% |
| (b) visible anchors at the active tier = 0, any tier | 9.891 | 62.0% |
|     on 2.4/UWB (tier >= 1) | 9.891 | 62.0% |
|     tier 868 | 0.000 | 0.0% |
|     tier 2.4 | 8.117 | 50.9% |
|     tier UWB | 1.775 | 11.1% |
| (c) polled > 0 but nRangesEkf = 0 | 1.148 | 7.2% |
|     on 2.4/UWB | 0.881 | 5.5% |
| nRangesEkf = 0, any | 2.939 | 18.4% |
|     on 2.4/UWB | 2.667 | 16.7% |
| rejected or suspect | 0.000 | 0.0% |

**subjects 2-5 (mean per subject)**: total 11.09 J per worker-run

| bucket | J per worker-run | % of total |
|---|---|---|
| (a) active tier 868 | 2.688 | 24.2% |
| (a) active tier 2.4 | 8.405 | 75.8% |
| (a) active tier UWB | 0.000 | 0.0% |
| (e) DEAD POLL: active tier >= 2.4 and fixTier < activeTier (the active tier delivered no ranges; the fix came from the 868 floor or there was none) | 7.923 | 71.4% |
|     on 2.4 GHz | 7.923 | 71.4% |
|     on UWB | 0.000 | 0.0% |
| (d) cycles with hadFix = 0 | 9.671 | 87.2% |
|     of which on 2.4/UWB (tier >= 1) | 7.314 | 65.9% |
| nAnchors = 0 (no range at all), any tier | 5.696 | 51.3% |
|     on 2.4 GHz | 4.198 | 37.8% |
|     on UWB | 0.000 | 0.0% |
| nAnchors in {1,2} | 4.437 | 40.0% |
| nAnchors >= 3 | 0.960 | 8.7% |
| 2.4/UWB cycles with nAnchors < 3 (fewer than a 2-D fix) | 7.669 | 69.1% |

## B_cur (FT)

max |cumJ[-1] - totalJ| over all workers/runs: 0.00764 J (per-cycle energies sum to the totals)

**tag 0**: total 15.93 J per worker-run

| bucket | J per worker-run | % of total |
|---|---|---|
| (a) active tier 868 | 6.168 | 38.7% |
| (a) active tier 2.4 | 6.045 | 37.9% |
| (a) active tier UWB | 3.720 | 23.4% |
| (e) DEAD POLL: active tier >= 2.4 and fixTier < activeTier (the active tier delivered no ranges; the fix came from the 868 floor or there was none) | 3.392 | 21.3% |
|     on 2.4 GHz | 0.237 | 1.5% |
|     on UWB | 3.156 | 19.8% |
| (d) cycles with hadFix = 0 | 0.555 | 3.5% |
|     of which on 2.4/UWB (tier >= 1) | 0.121 | 0.8% |
| nAnchors = 0 (no range at all), any tier | 0.174 | 1.1% |
|     on 2.4 GHz | 0.064 | 0.4% |
|     on UWB | 0.003 | 0.0% |
| nAnchors in {1,2} | 0.994 | 6.2% |
| nAnchors >= 3 | 14.766 | 92.7% |
| 2.4/UWB cycles with nAnchors < 3 (fewer than a 2-D fix) | 0.232 | 1.5% |
| (b) visible anchors at the active tier = 0, any tier | 1.651 | 10.4% |
|     on 2.4/UWB (tier >= 1) | 1.651 | 10.4% |
|     tier 868 | 0.000 | 0.0% |
|     tier 2.4 | 0.000 | 0.0% |
|     tier UWB | 1.651 | 10.4% |
| (c) polled > 0 but nRangesEkf = 0 | 0.170 | 1.1% |
|     on 2.4/UWB | 0.064 | 0.4% |
| nRangesEkf = 0, any | 0.174 | 1.1% |
|     on 2.4/UWB | 0.067 | 0.4% |
| rejected or suspect | 0.000 | 0.0% |

**subjects 2-5 (mean per subject)**: total 11.25 J per worker-run

| bucket | J per worker-run | % of total |
|---|---|---|
| (a) active tier 868 | 6.374 | 56.7% |
| (a) active tier 2.4 | 4.877 | 43.3% |
| (a) active tier UWB | 0.000 | 0.0% |
| (e) DEAD POLL: active tier >= 2.4 and fixTier < activeTier (the active tier delivered no ranges; the fix came from the 868 floor or there was none) | 0.279 | 2.5% |
|     on 2.4 GHz | 0.279 | 2.5% |
|     on UWB | 0.000 | 0.0% |
| (d) cycles with hadFix = 0 | 0.793 | 7.1% |
|     of which on 2.4/UWB (tier >= 1) | 0.402 | 3.6% |
| nAnchors = 0 (no range at all), any tier | 0.173 | 1.5% |
|     on 2.4 GHz | 0.103 | 0.9% |
|     on UWB | 0.000 | 0.0% |
| nAnchors in {1,2} | 1.480 | 13.2% |
| nAnchors >= 3 | 9.599 | 85.3% |
| 2.4/UWB cycles with nAnchors < 3 (fewer than a 2-D fix) | 0.737 | 6.5% |


---

# Q2 W7 vs FT on A_cur (pilot G, seeds 9036-9055, K=10 -> 200 paired runs)

Reproduced (pooled over runs): dA5 -0.0097, dE -0.3013 J (pilot G reports -0.0097 and -0.3013).

## 2a. Energy by tier (J per worker-run), occupancy effect vs rate effect

**tag 0**

| tier | cycles W7 | cycles FT | J W7 | J FT | J/cycle W7 | J/cycle FT | dJ | occupancy effect (dc * r_FT) | rate effect (c_W7 * dr) |
|---|---|---|---|---|---|---|---|---|---|
| 868 | 46.5 | 44.4 | 3.339 | 4.524 | 71.78 mJ | 101.97 mJ | -1.185 | +0.219 | -1.404 |
| 2.4 | 665.8 | 667.6 | 7.818 | 7.570 | 11.74 mJ | 11.34 mJ | +0.248 | -0.020 | +0.268 |
| UWB | 7.6 | 8.0 | 3.495 | 3.581 | 457.21 mJ | 446.51 mJ | -0.086 | -0.167 | +0.082 |
| total | | | 14.652 | 15.674 | | | -1.022 | +0.032 | -1.054 |

**subjects 2-5 (mean per subject)**

| tier | cycles W7 | cycles FT | J W7 | J FT | J/cycle W7 | J/cycle FT | dJ | occupancy effect (dc * r_FT) | rate effect (c_W7 * dr) |
|---|---|---|---|---|---|---|---|---|---|
| 868 | 189.9 | 147.0 | 4.321 | 4.401 | 22.75 mJ | 29.93 mJ | -0.080 | +1.284 | -1.364 |
| 2.4 | 530.1 | 573.0 | 6.970 | 7.011 | 13.15 mJ | 12.24 mJ | -0.041 | -0.525 | +0.484 |
| UWB | 0.0 | 0.0 | 0.004 | 0.004 | 0.00 mJ | 0.00 mJ | +0.000 | +0.000 | +0.000 |
| total | | | 11.295 | 11.416 | | | -0.121 | +0.759 | -0.880 |

## 2b. Mechanism counters (run.log, W7, per run): ZG-1 escalations 147.1 (tag 0 16.3); 868 slots considered 2156, skipped 653 (30%). Switch counts (subject_summary escalations / deescalations per worker-run): W7 tag0 22.0/21.0, subj 43.4/42.6, FT tag0 21.6/20.7, subj 40.1/39.3

## 2c. Per-cycle tier difference at the same (seed, key, worker, t) (trajectories diverge, so this is descriptive, not causal)

| class | relation | cycles per worker-run | dE (W7 - FT) over those cycles, J per worker-run |
|---|---|---|---|
| tag0 | W7 lower tier | 34.3 | -0.282 |
| tag0 | same tier | 653.9 | -0.830 |
| tag0 | W7 higher tier | 31.8 | +0.090 |
| subj | W7 lower tier | 124.3 | +0.393 |
| subj | same tier | 514.3 | -0.229 |
| subj | W7 higher tier | 81.4 | -0.285 |

## 2d. 25 m cycles per worker-run and first-lock cycle

| worker | 25 m cycles FT | 25 m cycles W7 | diff | first lock FT (cycle, runs locked) | first lock W7 |
|---|---|---|---|---|---|
| tag 0 | 682.4 | 680.2 | -2.2 | 4 (200/200) | 4 (200/200) |
| subject 2 | 71.9 | 33.1 | -38.8 | 434 (60/200) | 512 (36/200) |
| subject 3 | 40.1 | 36.1 | -4.0 | 493 (38/200) | 539 (37/200) |
| subject 4 | 58.6 | 72.1 | +13.5 | 467 (59/200) | 315 (53/200) |
| subject 5 | 56.0 | 52.7 | -3.2 | 444 (46/200) | 500 (55/200) |

---

# Q3 Among cycles where W7 is on a LOWER tier than FT (same seed, key, worker, t): saving vs lock loss, by candidate feature (W7 row observables)

Definitions: a W7-lower cycle c; saving = FT cycle energy minus W7 cycle energy at c (positive = W7 cheaper; negative = W7 costs more, e.g. 868 is dearer than 2.4 on A_cur); LOCK-LOSS flag = within cycles c..c+5 there is a cycle where FT errM <= 25 m and W7 errM > 25 m (a 25 m cycle W7 lost). Trajectories diverge, so this is an association, not an intervention. Pilot G, A_cur, 200 paired runs.

## tag 0: 34.3 W7-lower cycles per worker-run, saving +0.282 J per worker-run, lock-loss-flagged 0.5 cycles per worker-run (1.4% of them)

**nAnchors**

| value | cycles/worker-run | saving J/worker-run | saving per cycle (mJ) | lock-loss flagged / worker-run | flagged share |
|---|---|---|---|---|---|
| 0 | 9.43 | +0.0531 | +5.63 | 0.115 | 1.2% |
| 1 | 4.17 | +0.0143 | +3.42 | 0.070 | 1.7% |
| 2 | 5.71 | +0.0207 | +3.63 | 0.110 | 1.9% |
| 3 | 8.31 | +0.1873 | +22.54 | 0.105 | 1.3% |
| 4 | 6.67 | +0.0063 | +0.95 | 0.085 | 1.3% |

**hadFix**

| value | cycles/worker-run | saving J/worker-run | saving per cycle (mJ) | lock-loss flagged / worker-run | flagged share |
|---|---|---|---|---|---|
| 0 | 17.38 | +0.0595 | +3.43 | 0.245 | 1.4% |
| 1 | 16.91 | +0.2223 | +13.14 | 0.240 | 1.4% |

**FT nAnchors(higher tier, non-causal)**

| value | cycles/worker-run | saving J/worker-run | saving per cycle (mJ) | lock-loss flagged / worker-run | flagged share |
|---|---|---|---|---|---|
| 0 | 12.54 | -0.0506 | -4.04 | 0.145 | 1.2% |
| 1 | 5.71 | -0.0226 | -3.95 | 0.070 | 1.2% |
| 2 | 4.25 | +0.0649 | +15.27 | 0.065 | 1.5% |
| 3 | 5.91 | +0.1189 | +20.13 | 0.105 | 1.8% |
| 4 | 5.88 | +0.1712 | +29.14 | 0.100 | 1.7% |

**W7 tier**

| value | cycles/worker-run | saving J/worker-run | saving per cycle (mJ) | lock-loss flagged / worker-run | flagged share |
|---|---|---|---|---|---|
| 0 | 33.62 | -0.0443 | -1.32 | 0.440 | 1.3% |
| 1 | 0.67 | +0.3261 | +486.67 | 0.045 | 6.7% |

**FT tier**

| value | cycles/worker-run | saving J/worker-run | saving per cycle (mJ) | lock-loss flagged / worker-run | flagged share |
|---|---|---|---|---|---|
| 1 | 33.60 | -0.0531 | -1.58 | 0.440 | 1.3% |
| 2 | 0.69 | +0.3349 | +488.93 | 0.045 | 6.6% |

**vis2p4**

| value | cycles/worker-run | saving J/worker-run | saving per cycle (mJ) | lock-loss flagged / worker-run | flagged share |
|---|---|---|---|---|---|
| 0 | 31.74 | -0.0539 | -1.70 | 0.300 | 0.9% |
| 1 | 2.54 | +0.3357 | +131.89 | 0.185 | 7.3% |

**polled>0**

| value | cycles/worker-run | saving J/worker-run | saving per cycle (mJ) | lock-loss flagged / worker-run | flagged share |
|---|---|---|---|---|---|
| 0 | 0.01 | -0.0007 | -65.66 | 0.000 | 0.0% |
| 1 | 34.27 | +0.2824 | +8.24 | 0.485 | 1.4% |

**nRangesEkf**

| value | cycles/worker-run | saving J/worker-run | saving per cycle (mJ) | lock-loss flagged / worker-run | flagged share |
|---|---|---|---|---|---|
| 0 | 9.43 | +0.0531 | +5.63 | 0.115 | 1.2% |
| 1 | 4.17 | +0.0143 | +3.42 | 0.070 | 1.7% |
| 2 | 5.71 | +0.0207 | +3.63 | 0.110 | 1.9% |
| 3 | 8.31 | +0.1873 | +22.54 | 0.105 | 1.3% |
| 4 | 6.67 | +0.0063 | +0.95 | 0.085 | 1.3% |

**nbr2p4>0**

| value | cycles/worker-run | saving J/worker-run | saving per cycle (mJ) | lock-loss flagged / worker-run | flagged share |
|---|---|---|---|---|---|
| 0 | 8.30 | -0.1243 | -14.97 | 0.090 | 1.1% |
| 1 | 25.98 | +0.4061 | +15.63 | 0.395 | 1.5% |

**usedFloor**

| value | cycles/worker-run | saving J/worker-run | saving per cycle (mJ) | lock-loss flagged / worker-run | flagged share |
|---|---|---|---|---|---|
| 0 | 34.19 | +0.2450 | +7.16 | 0.470 | 1.4% |
| 1 | 0.10 | +0.0368 | +387.38 | 0.015 | 15.8% |

**sigmaGeoM band**

| value | cycles/worker-run | saving J/worker-run | saving per cycle (mJ) | lock-loss flagged / worker-run | flagged share |
|---|---|---|---|---|---|
| <0 | 34.28 | +0.2818 | +8.22 | 0.485 | 1.4% |

**mahalanobis band**

| value | cycles/worker-run | saving J/worker-run | saving per cycle (mJ) | lock-loss flagged / worker-run | flagged share |
|---|---|---|---|---|---|
| 0 | 34.28 | +0.2818 | +8.22 | 0.485 | 1.4% |

**trace P band**

| value | cycles/worker-run | saving J/worker-run | saving per cycle (mJ) | lock-loss flagged / worker-run | flagged share |
|---|---|---|---|---|---|
| 12-1e3 | 33.20 | +0.0540 | +1.63 | 0.430 | 1.3% |
| <=12 | 0.94 | +0.1969 | +208.39 | 0.055 | 5.8% |
| >1e3 | 0.14 | +0.0309 | +212.90 | 0.000 | 0.0% |

## subjects 2-5: 124.3 W7-lower cycles per worker-run, saving -0.393 J per worker-run, lock-loss-flagged 5.8 cycles per worker-run (4.7% of them)

**nAnchors**

| value | cycles/worker-run | saving J/worker-run | saving per cycle (mJ) | lock-loss flagged / worker-run | flagged share |
|---|---|---|---|---|---|
| 0 | 72.46 | +0.0239 | +0.33 | 2.729 | 3.8% |
| 1 | 26.53 | -0.1929 | -7.27 | 1.246 | 4.7% |
| 2 | 16.58 | -0.1399 | -8.44 | 1.000 | 6.0% |
| 3 | 6.70 | -0.0647 | -9.66 | 0.611 | 9.1% |
| 4 | 2.01 | -0.0198 | -9.86 | 0.249 | 12.4% |

**hadFix**

| value | cycles/worker-run | saving J/worker-run | saving per cycle (mJ) | lock-loss flagged / worker-run | flagged share |
|---|---|---|---|---|---|
| 0 | 111.13 | -0.2606 | -2.35 | 4.665 | 4.2% |
| 1 | 13.15 | -0.1328 | -10.10 | 1.170 | 8.9% |

**FT nAnchors(higher tier, non-causal)**

| value | cycles/worker-run | saving J/worker-run | saving per cycle (mJ) | lock-loss flagged / worker-run | flagged share |
|---|---|---|---|---|---|
| 0 | 77.39 | -0.3616 | -4.67 | 3.248 | 4.2% |
| 1 | 26.54 | -0.0315 | -1.19 | 1.215 | 4.6% |
| 2 | 13.67 | +0.0015 | +0.11 | 0.748 | 5.5% |
| 3 | 5.25 | -0.0002 | -0.03 | 0.436 | 8.3% |
| 4 | 1.43 | -0.0016 | -1.15 | 0.189 | 13.2% |

**W7 tier**

| value | cycles/worker-run | saving J/worker-run | saving per cycle (mJ) | lock-loss flagged / worker-run | flagged share |
|---|---|---|---|---|---|
| 0 | 124.28 | -0.3934 | -3.17 | 5.835 | 4.7% |

**FT tier**

| value | cycles/worker-run | saving J/worker-run | saving per cycle (mJ) | lock-loss flagged / worker-run | flagged share |
|---|---|---|---|---|---|
| 1 | 124.28 | -0.3934 | -3.17 | 5.835 | 4.7% |


---

# Q4 Offline lock-level sweep on A_cur trajectories (pilot J FT and W8, 200 runs each). ESTIMATE on fixed trajectories: raising the level changes what CA does, so the real traceSigma path would change.

## FT trajectories

traceSigma quantiles over all 720 cycles (m^2): 5/25/50/75/95
- tag 0: 6.94 / 17.2 / 33.6 / 60.8 / 141
- subjects: 97.7 / 1.62e+05 / 4.24e+06 / 8.09e+06 / 3.38e+07

U->false level L (re-entry 2L): share of counted node-cycles in phase 1 (U true) and share of node-cycles that leave phase 1; also the lock-detection quality of the level: of cycles with traceSigma <= L, the share that are truly within 25 m (precision), and of the 25 m cycles, the share with traceSigma <= L (recall). All 720 cycles of the workers.

| L (m^2) | tag 0 phase-1 share | subjects phase-1 share | all 5 phase-1 (cycle-weighted) | tag 0 precision / recall | subjects precision / recall |
|---|---|---|---|---|---|
| 6 | 89.6% | 100.0% | 96.3% | 82.1% / 2.3% | 0.0% / 0.0% |
| 25 | 36.5% | 98.9% | 76.8% | 95.2% / 38.0% | 80.3% / 2.6% |
| 100 | 2.7% | 89.8% | 58.9% | 97.1% / 91.4% | 70.5% / 40.7% |
| 1000 | 1.0% | 80.1% | 52.1% | 96.2% / 99.9% | 56.3% / 97.8% |
| 10000 | 0.7% | 75.7% | 49.0% | 96.0% / 99.9% | 44.4% / 99.3% |
| 100000 | 0.4% | 71.6% | 46.3% | 95.9% / 100.0% | 36.6% / 99.8% |
| 1e+06 | 0.2% | 67.1% | 43.3% | 95.7% / 100.0% | 30.5% / 99.9% |

## W8 trajectories

traceSigma quantiles over all 720 cycles (m^2): 5/25/50/75/95
- tag 0: 6.92 / 17.2 / 34.4 / 60.8 / 137
- subjects: 99.7 / 1.03e+05 / 4.29e+06 / 8.3e+06 / 3.66e+07

U->false level L (re-entry 2L): share of counted node-cycles in phase 1 (U true) and share of node-cycles that leave phase 1; also the lock-detection quality of the level: of cycles with traceSigma <= L, the share that are truly within 25 m (precision), and of the 25 m cycles, the share with traceSigma <= L (recall). All 720 cycles of the workers.

| L (m^2) | tag 0 phase-1 share | subjects phase-1 share | all 5 phase-1 (cycle-weighted) | tag 0 precision / recall | subjects precision / recall |
|---|---|---|---|---|---|
| 6 | 88.6% | 100.0% | 96.0% | 82.7% / 2.3% | 0.0% / 0.0% |
| 25 | 37.8% | 98.9% | 77.2% | 95.3% / 37.6% | 79.7% / 2.7% |
| 100 | 2.7% | 89.8% | 58.9% | 97.2% / 91.4% | 72.0% / 40.8% |
| 1000 | 1.0% | 79.7% | 51.7% | 96.3% / 99.9% | 54.3% / 96.3% |
| 10000 | 0.6% | 75.0% | 48.6% | 96.1% / 99.9% | 42.7% / 99.3% |
| 100000 | 0.4% | 70.9% | 45.9% | 96.0% / 100.0% | 35.4% / 99.9% |
| 1e+06 | 0.2% | 66.9% | 43.2% | 95.8% / 100.0% | 30.4% / 100.0% |

## traceSigma at the cycles that count for A5 (errM <= 25 m), FT

- tag 0: 687.9 cycles per worker-run with errM <= 25 m; their traceSigma quantiles 5/25/50/75/95: 7.25 / 17.5 / 33.4 / 59 / 128; share with traceSigma > 12: 86.4%, > 1e3: 0.1%, > 1e5: 0.0%
- subjects: 64.1 cycles per worker-run with errM <= 25 m; their traceSigma quantiles 5/25/50/75/95: 31.6 / 69.1 / 121 / 214 / 571; share with traceSigma > 12: 99.9%, > 1e3: 2.2%, > 1e5: 0.2%

---

# Q5 dead-poll veto: offline simulation on the logged W8 (and FT) trajectories

Observable (available to the policy as `activeTierRanges` in Step()): the number of ranges the ACTIVE tier delivered this cycle. In the trace, "the active tier delivered no range" is `fixTier < activeTier` (usedFloor / empty activeMeas, see ca_tbl_causal_sim.cc 15378-15385). Predicate P(N, M): on tier T in {2.4 GHz, UWB}, if the last N polls of T each delivered zero ranges, skip T's poll (run the cycle on the 868 floor slot only) for M-1 cycles, then probe once; a probe that delivers >= 1 range resets the count. Applied per worker, per tier, on the logged cycles. Saving per skipped cycle = cycle energy - 6.6 mJ (floor slot; an assumption, the upper bound is the whole cycle energy). A skipped cycle where the tier WOULD have delivered ranges is a MISSED cycle (the filter would have lost them); missed3 = the tier would have delivered a usable fix (nAnchors >= 3 in the logged cycle).

## A_cur, W8 trajectories (200 runs)

| N | M | class | cycles skipped / worker-run | J saved / worker-run | of which UWB | missed (would have delivered) / worker-run | missed3 (usable fix) / worker-run | % of FT-class energy |
|---|---|---|---|---|---|---|---|---|
| 1 | 5 | tag 0 | 330.1 | 6.415 | 2.316 | 136.56 | 65.51 | 40.5% |
| 1 | 5 | subjects | 455.0 | 4.160 | 0.000 | 36.32 | 10.29 | 37.6% |
| 1 | 10 | tag 0 | 421.4 | 7.531 | 2.587 | 192.23 | 93.76 | 47.5% |
| 1 | 10 | subjects | 517.5 | 4.702 | 0.000 | 42.63 | 12.08 | 42.5% |
| 1 | 20 | tag 0 | 487.9 | 8.175 | 2.649 | 237.82 | 120.31 | 51.6% |
| 1 | 20 | subjects | 549.8 | 4.980 | 0.000 | 46.35 | 13.10 | 45.0% |
| 3 | 5 | tag 0 | 193.8 | 4.406 | 1.412 | 53.32 | 22.94 | 27.8% |
| 3 | 5 | subjects | 430.9 | 3.989 | 0.000 | 30.64 | 8.49 | 36.0% |
| 3 | 10 | tag 0 | 261.7 | 5.262 | 1.525 | 82.77 | 35.99 | 33.2% |
| 3 | 10 | subjects | 500.8 | 4.583 | 0.000 | 38.75 | 10.81 | 41.4% |
| 3 | 20 | tag 0 | 322.2 | 5.842 | 1.528 | 114.57 | 51.23 | 36.9% |
| 3 | 20 | subjects | 538.8 | 4.903 | 0.000 | 43.79 | 12.28 | 44.3% |
| 5 | 5 | tag 0 | 139.0 | 2.813 | 0.454 | 32.12 | 13.56 | 17.8% |
| 5 | 5 | subjects | 409.0 | 3.819 | 0.000 | 26.77 | 7.19 | 34.5% |
| 5 | 10 | tag 0 | 192.5 | 3.553 | 0.520 | 51.41 | 21.85 | 22.4% |
| 5 | 10 | subjects | 484.3 | 4.461 | 0.000 | 35.69 | 9.77 | 40.3% |
| 5 | 20 | tag 0 | 245.9 | 4.160 | 0.520 | 75.16 | 32.63 | 26.3% |
| 5 | 20 | subjects | 528.0 | 4.823 | 0.000 | 41.87 | 11.70 | 43.5% |
Baseline for tag 0: cycles on 2.4/UWB where the active tier delivered ranges and the cycle had >= 3 ranges (usable fix): 238.3 per worker-run; with >= 1 range: 405.7. missed3 above divided by the first number is the share of the tier's usable-fix cycles the veto would withhold.
Baseline for subjects: cycles on 2.4/UWB where the active tier delivered ranges and the cycle had >= 3 ranges (usable fix): 14.2 per worker-run; with >= 1 range: 50.0. missed3 above divided by the first number is the share of the tier's usable-fix cycles the veto would withhold.

## A_cur, FT trajectories (200 runs)

| N | M | class | cycles skipped / worker-run | J saved / worker-run | of which UWB | missed (would have delivered) / worker-run | missed3 (usable fix) / worker-run | % of FT-class energy |
|---|---|---|---|---|---|---|---|---|
| 1 | 5 | tag 0 | 329.5 | 6.393 | 2.316 | 135.96 | 66.08 | 40.1% |
| 1 | 5 | subjects | 453.5 | 4.142 | 0.000 | 35.65 | 9.94 | 37.3% |
| 1 | 10 | tag 0 | 419.9 | 7.503 | 2.587 | 190.73 | 94.08 | 47.0% |
| 1 | 10 | subjects | 516.0 | 4.683 | 0.000 | 42.08 | 11.75 | 42.2% |
| 1 | 20 | tag 0 | 485.9 | 8.151 | 2.649 | 235.85 | 119.70 | 51.1% |
| 1 | 20 | subjects | 548.1 | 4.963 | 0.000 | 45.79 | 12.80 | 44.7% |
| 3 | 5 | tag 0 | 195.6 | 4.397 | 1.412 | 54.15 | 23.91 | 27.6% |
| 3 | 5 | subjects | 429.7 | 3.978 | 0.000 | 30.17 | 8.26 | 35.9% |
| 3 | 10 | tag 0 | 262.8 | 5.238 | 1.525 | 83.16 | 36.97 | 32.8% |
| 3 | 10 | subjects | 499.3 | 4.566 | 0.000 | 38.13 | 10.50 | 41.2% |
| 3 | 20 | tag 0 | 323.5 | 5.826 | 1.528 | 114.77 | 51.91 | 36.5% |
| 3 | 20 | subjects | 537.4 | 4.886 | 0.000 | 43.24 | 12.04 | 44.0% |
| 5 | 5 | tag 0 | 139.0 | 2.795 | 0.454 | 32.24 | 13.94 | 17.5% |
| 5 | 5 | subjects | 408.2 | 3.814 | 0.000 | 26.48 | 7.09 | 34.4% |
| 5 | 10 | tag 0 | 194.6 | 3.562 | 0.520 | 52.35 | 22.41 | 22.3% |
| 5 | 10 | subjects | 483.3 | 4.444 | 0.000 | 35.30 | 9.67 | 40.1% |
| 5 | 20 | tag 0 | 246.4 | 4.134 | 0.520 | 75.44 | 33.35 | 25.9% |
| 5 | 20 | subjects | 526.5 | 4.809 | 0.000 | 41.29 | 11.42 | 43.3% |
Baseline for tag 0: cycles on 2.4/UWB where the active tier delivered ranges and the cycle had >= 3 ranges (usable fix): 229.8 per worker-run; with >= 1 range: 398.1. missed3 above divided by the first number is the share of the tier's usable-fix cycles the veto would withhold.
Baseline for subjects: cycles on 2.4/UWB where the active tier delivered ranges and the cycle had >= 3 ranges (usable fix): 13.8 per worker-run; with >= 1 range: 49.3. missed3 above divided by the first number is the share of the tier's usable-fix cycles the veto would withhold.

## B_cur, W8 trajectories (200 runs)

| N | M | class | cycles skipped / worker-run | J saved / worker-run | of which UWB | missed (would have delivered) / worker-run | missed3 (usable fix) / worker-run | % of FT-class energy |
|---|---|---|---|---|---|---|---|---|
| 1 | 5 | tag 0 | 104.2 | 3.308 | 2.417 | 91.36 | 84.58 | 22.3% |
| 1 | 5 | subjects | 98.8 | 0.659 | 0.000 | 81.39 | 59.09 | 6.8% |
| 1 | 10 | tag 0 | 186.6 | 4.287 | 2.651 | 168.71 | 157.39 | 28.8% |
| 1 | 10 | subjects | 163.6 | 1.113 | 0.000 | 139.69 | 104.38 | 11.4% |
| 1 | 20 | tag 0 | 288.5 | 5.294 | 2.717 | 265.44 | 249.78 | 35.6% |
| 1 | 20 | subjects | 241.1 | 1.659 | 0.000 | 211.71 | 163.19 | 17.0% |
| 3 | 5 | tag 0 | 3.2 | 1.303 | 1.296 | 0.80 | 0.65 | 8.8% |
| 3 | 5 | subjects | 10.7 | 0.065 | 0.000 | 6.90 | 4.33 | 0.7% |
| 3 | 10 | tag 0 | 4.8 | 1.456 | 1.438 | 2.02 | 1.70 | 9.8% |
| 3 | 10 | subjects | 20.6 | 0.126 | 0.000 | 14.55 | 9.45 | 1.3% |
| 3 | 20 | tag 0 | 6.8 | 1.480 | 1.444 | 3.95 | 3.38 | 10.0% |
| 3 | 20 | subjects | 35.5 | 0.224 | 0.000 | 26.81 | 18.05 | 2.3% |
| 5 | 5 | tag 0 | 0.6 | 0.400 | 0.400 | 0.00 | 0.00 | 2.7% |
| 5 | 5 | subjects | 2.7 | 0.016 | 0.000 | 1.65 | 1.01 | 0.2% |
| 5 | 10 | tag 0 | 0.8 | 0.484 | 0.484 | 0.00 | 0.00 | 3.3% |
| 5 | 10 | subjects | 5.4 | 0.032 | 0.000 | 3.57 | 2.22 | 0.3% |
| 5 | 20 | tag 0 | 0.8 | 0.484 | 0.484 | 0.00 | 0.00 | 3.3% |
| 5 | 20 | subjects | 9.6 | 0.058 | 0.000 | 6.88 | 4.41 | 0.6% |
Baseline for tag 0: cycles on 2.4/UWB where the active tier delivered ranges and the cycle had >= 3 ranges (usable fix): 651.5 per worker-run; with >= 1 range: 679.5. missed3 above divided by the first number is the share of the tier's usable-fix cycles the veto would withhold.
Baseline for subjects: cycles on 2.4/UWB where the active tier delivered ranges and the cycle had >= 3 ranges (usable fix): 575.5 per worker-run; with >= 1 range: 673.7. missed3 above divided by the first number is the share of the tier's usable-fix cycles the veto would withhold.

## B_cur, FT trajectories (200 runs)

| N | M | class | cycles skipped / worker-run | J saved / worker-run | of which UWB | missed (would have delivered) / worker-run | missed3 (usable fix) / worker-run | % of FT-class energy |
|---|---|---|---|---|---|---|---|---|
| 1 | 5 | tag 0 | 50.1 | 3.005 | 2.604 | 42.40 | 39.19 | 18.9% |
| 1 | 5 | subjects | 51.3 | 0.331 | 0.000 | 42.61 | 28.57 | 2.9% |
| 1 | 10 | tag 0 | 86.8 | 3.609 | 2.863 | 76.55 | 71.47 | 22.7% |
| 1 | 10 | subjects | 85.2 | 0.567 | 0.000 | 73.21 | 50.48 | 5.0% |
| 1 | 20 | tag 0 | 133.8 | 4.151 | 2.938 | 121.33 | 114.31 | 26.1% |
| 1 | 20 | subjects | 126.8 | 0.861 | 0.000 | 112.01 | 79.33 | 7.7% |
| 3 | 5 | tag 0 | 2.9 | 1.456 | 1.454 | 0.36 | 0.30 | 9.1% |
| 3 | 5 | subjects | 5.4 | 0.032 | 0.000 | 3.66 | 2.21 | 0.3% |
| 3 | 10 | tag 0 | 3.5 | 1.629 | 1.624 | 0.64 | 0.52 | 10.2% |
| 3 | 10 | subjects | 10.0 | 0.060 | 0.000 | 7.26 | 4.53 | 0.5% |
| 3 | 20 | tag 0 | 4.3 | 1.644 | 1.633 | 1.30 | 1.01 | 10.3% |
| 3 | 20 | subjects | 18.3 | 0.113 | 0.000 | 14.29 | 9.15 | 1.0% |
| 5 | 5 | tag 0 | 0.8 | 0.482 | 0.482 | 0.01 | 0.01 | 3.0% |
| 5 | 5 | subjects | 1.1 | 0.006 | 0.000 | 0.65 | 0.38 | 0.1% |
| 5 | 10 | tag 0 | 0.9 | 0.585 | 0.585 | 0.01 | 0.01 | 3.7% |
| 5 | 10 | subjects | 2.2 | 0.013 | 0.000 | 1.50 | 0.90 | 0.1% |
| 5 | 20 | tag 0 | 0.9 | 0.585 | 0.585 | 0.01 | 0.01 | 3.7% |
| 5 | 20 | subjects | 4.1 | 0.024 | 0.000 | 2.97 | 1.84 | 0.2% |
Baseline for tag 0: cycles on 2.4/UWB where the active tier delivered ranges and the cycle had >= 3 ranges (usable fix): 329.8 per worker-run; with >= 1 range: 342.9. missed3 above divided by the first number is the share of the tier's usable-fix cycles the veto would withhold.
Baseline for subjects: cycles on 2.4/UWB where the active tier delivered ranges and the cycle had >= 3 ranges (usable fix): 258.7 per worker-run; with >= 1 range: 330.4. missed3 above divided by the first number is the share of the tier's usable-fix cycles the veto would withhold.


---

# Q5b "All tiers silent" veto Z(N, M): skip the 2.4 GHz / UWB poll when the previous N cycles each ended with ZERO ranges from every tier (nAnchors = 0; i.e. the 868 floor slot and the active tier both returned nothing); probe every M cycles. W8 trajectories, per worker-run.

This predicate uses the floor result as well as the active tier, which is the physical argument: 868 MHz reaches farther than 2.4 GHz to the same static anchors, so a silent floor means 2.4 GHz has nothing to add from them. It is history-based (previous cycles), so misses are still possible.

## A_cur

| N | M | class | skipped cycles | J saved | of which UWB | missed (would have delivered) | missed3 (usable fix) | % of energy |
|---|---|---|---|---|---|---|---|---|
| 1 | 5 | tag 0 | 238.1 | 3.231 | 0.000 | 90.66 | 42.74 | 20.4% |
| 1 | 5 | subjects | 395.4 | 3.697 | 0.000 | 29.76 | 8.47 | 33.4% |
| 1 | 10 | tag 0 | 343.9 | 4.470 | 0.000 | 144.15 | 75.30 | 28.2% |
| 1 | 10 | subjects | 494.9 | 4.681 | 0.000 | 40.29 | 12.59 | 42.3% |
| 3 | 5 | tag 0 | 5.0 | 0.113 | 0.000 | 0.77 | 0.26 | 0.7% |
| 3 | 5 | subjects | 99.0 | 1.014 | 0.000 | 4.21 | 0.59 | 9.2% |
| 3 | 10 | tag 0 | 10.7 | 0.216 | 0.000 | 1.89 | 0.76 | 1.4% |
| 3 | 10 | subjects | 170.9 | 1.727 | 0.000 | 8.58 | 1.75 | 15.6% |
| 5 | 5 | tag 0 | 0.2 | 0.005 | 0.000 | 0.01 | 0.01 | 0.0% |
| 5 | 5 | subjects | 14.3 | 0.145 | 0.000 | 0.38 | 0.03 | 1.3% |
| 5 | 10 | tag 0 | 0.3 | 0.010 | 0.000 | 0.01 | 0.01 | 0.1% |
| 5 | 10 | subjects | 25.4 | 0.252 | 0.000 | 0.89 | 0.13 | 2.3% |

## B_cur

| N | M | class | skipped cycles | J saved | of which UWB | missed (would have delivered) | missed3 (usable fix) | % of energy |
|---|---|---|---|---|---|---|---|---|
| 1 | 5 | tag 0 | 27.2 | 0.251 | 0.006 | 25.16 | 22.89 | 1.7% |
| 1 | 5 | subjects | 59.5 | 0.397 | 0.000 | 47.38 | 33.79 | 4.1% |
| 1 | 10 | tag 0 | 57.3 | 0.591 | 0.070 | 52.93 | 48.83 | 4.0% |
| 1 | 10 | subjects | 108.4 | 0.751 | 0.000 | 89.92 | 66.92 | 7.7% |
| 3 | 5 | tag 0 | 0.0 | 0.000 | 0.000 | 0.00 | 0.00 | 0.0% |
| 3 | 5 | subjects | 0.8 | 0.003 | 0.000 | 0.47 | 0.22 | 0.0% |
| 3 | 10 | tag 0 | 0.0 | 0.000 | 0.000 | 0.00 | 0.00 | 0.0% |
| 3 | 10 | subjects | 1.5 | 0.007 | 0.000 | 0.97 | 0.51 | 0.1% |
| 5 | 5 | tag 0 | 0.0 | 0.000 | 0.000 | 0.00 | 0.00 | 0.0% |
| 5 | 5 | subjects | 0.1 | 0.000 | 0.000 | 0.03 | 0.01 | 0.0% |
| 5 | 10 | tag 0 | 0.0 | 0.000 | 0.000 | 0.00 | 0.00 | 0.0% |
| 5 | 10 | subjects | 0.1 | 0.001 | 0.000 | 0.06 | 0.03 | 0.0% |


---

# Q5c UWB-only dead-poll veto U(N, M): on UWB, if the last N UWB polls delivered zero ranges (fixTier < UWB), skip the UWB poll (cycle on the lower tier) for M-1 cycles then probe. Saving = cycle energy minus the energy of a 2.4 GHz cycle of the same worker (median over that worker-run, i.e. the cycle drops to 2.4 GHz), floored at 0. W8 trajectories.

## A_cur, tag 0 (the only worker that reaches UWB: subjects 2-5 have 0 UWB cycles in total)

| N | M | UWB cycles / run | skipped | J saved / run | % of tag-0 energy | missed (UWB would have delivered) | missed3 |
|---|---|---|---|---|---|---|---|
| 1 | 5 | 7.4 | 5.4 | 2.284 | 14.4% | 0.91 | 0.91 |
| 1 | 10 | 7.4 | 6.0 | 2.551 | 16.1% | 0.92 | 0.92 |
| 1 | 20 | 7.4 | 6.1 | 2.613 | 16.5% | 0.92 | 0.92 |
| 2 | 5 | 7.4 | 3.8 | 1.922 | 12.1% | 0.19 | 0.19 |
| 2 | 10 | 7.4 | 4.1 | 2.079 | 13.1% | 0.20 | 0.20 |
| 2 | 20 | 7.4 | 4.1 | 2.086 | 13.2% | 0.20 | 0.20 |
| 3 | 5 | 7.4 | 2.6 | 1.396 | 8.8% | 0.04 | 0.04 |
| 3 | 10 | 7.4 | 2.8 | 1.507 | 9.5% | 0.04 | 0.04 |
| 3 | 20 | 7.4 | 2.8 | 1.511 | 9.5% | 0.04 | 0.04 |

## B_cur, tag 0 (the only worker that reaches UWB: subjects 2-5 have 0 UWB cycles in total)

| N | M | UWB cycles / run | skipped | J saved / run | % of tag-0 energy | missed (UWB would have delivered) | missed3 |
|---|---|---|---|---|---|---|---|
| 1 | 5 | 7.2 | 5.1 | 2.376 | 16.0% | 0.96 | 0.96 |
| 1 | 10 | 7.2 | 5.6 | 2.605 | 17.5% | 0.99 | 0.99 |
| 1 | 20 | 7.2 | 5.7 | 2.671 | 18.0% | 0.99 | 0.99 |
| 2 | 5 | 7.2 | 3.4 | 1.853 | 12.5% | 0.27 | 0.27 |
| 2 | 10 | 7.2 | 3.7 | 2.018 | 13.6% | 0.28 | 0.28 |
| 2 | 20 | 7.2 | 3.8 | 2.039 | 13.7% | 0.28 | 0.28 |
| 3 | 5 | 7.2 | 2.3 | 1.277 | 8.6% | 0.13 | 0.13 |
| 3 | 10 | 7.2 | 2.5 | 1.417 | 9.5% | 0.13 | 0.13 |
| 3 | 20 | 7.2 | 2.6 | 1.423 | 9.6% | 0.13 | 0.13 |


---

# Q5d Upper bound for an in-cycle "floor first, skip the 2.4/UWB poll if the 868 floor returned nothing" veto

Bound = energy of 2.4 GHz / UWB cycles in which NO tier delivered any range (nAnchors = 0), minus 6.6 mJ per cycle (floor slot); exactly these cycles are ones where the floor was silent AND the active tier was silent, so skipping the active poll changes nothing the filter sees. The predicate fires only if the floor is ranged BEFORE the active tier in the cycle (today the driver ranges the active tier first: ca_tbl_causal_sim.cc ~14768-14773 tag 0, ~13160-13175 subjects). Cycles where the floor was silent but the active tier was not are NOT included (floor ranges per cycle are not in the trace), so this is a lower bound on the predicate's savings and an exact bound on its regret for these cycles (0).

| config | arm | class | cycles / worker-run | J saved / worker-run | % of worker energy |
|---|---|---|---|---|---|
| A_cur | W8 | tag 0 | 135.7 | 1.782 | 11.2% |
| A_cur | W8 | subjects | 333.2 | 2.629 | 23.7% |
| A_cur | FT | tag 0 | 136.9 | 1.783 | 11.2% |
| A_cur | FT | subjects | 332.6 | 2.625 | 23.7% |
| B_cur | W8 | tag 0 | 7.3 | 0.067 | 0.5% |
| B_cur | W8 | subjects | 21.3 | 0.083 | 0.9% |
| B_cur | FT | tag 0 | 4.5 | 0.038 | 0.2% |
| B_cur | FT | subjects | 11.1 | 0.033 | 0.3% |

---

Note: the extracted per-cycle files (x/) and cache.pkl were deleted after the analysis; re-create them by extracting archive/pilot_J_percycle.tar.gz and pilot_G_percycle.tar.gz into x/ and running load.py.

---

# 6. Feasibility checks (coordinator follow-up; existing data only; script c1.py, output c1.out)

## C1. Trajectory divergence without CA action (pilot J A_cur, 200 W8/FT pairs by seed and key)

| group (tp1_u_to_false) | keys | exact dA5 = 0 AND dE = 0 | SD key-level dA5 | SD key-level dE (J) | mean dA5 | mean dE |
|---|---|---|---|---|---|---|
| = 0 (CA never acted) | 54 | 54 of 54 (100%) | 0.0000 | 0.0000 | 0 | 0 |
| >= 1 | 146 | 0 of 146 | 0.0970 | 0.2632 | -0.0003 | -0.048 |

- Every zero-transition key is bit-identical to FT in A5 and E, so there is no phase-1 divergence to trace (no RNG, 868-skip, ZG, ReachSigma, KeepLift or policy-state leak in phase 1) and no archive extraction was needed. Every >= 1 key has a tag-0 transition (tp1_tag0_u_to_false 1-3, mean 1.5).
- So the whole A_cur spread of W8 vs FT comes from the 73% of keys where tag 0 left phase 1 once; the 12/6 level lets tag 0 leave at trace P <= 6, which is a rare event but, when it happens, re-rolls the run.
- Arithmetic, per-seed mean of K keys, true effect 0, test "seed mean dA5 >= -0.0025", normal approximation, SE = s/sqrt(K):
  - zero-transition group: SE = 0, P(seed) = 1, P(all 20) = 1 (trivially: identical to FT).
  - >= 1 group, s = 0.0970: K=50, SE = 0.0137, P(one seed) = 0.572, P(all 20) = 1e-5 (K=10: SE 0.0307, 0.533, about 0).
  - Mixed population as run (73% transition keys, pooled s about 0.083): K=50, SE about 0.0118, P(one seed) about 0.58, P(all 20) about 3e-5.
  - Consequence: with zero true effect only a negligible share of campaigns pass R1 on all 20 seeds; a real accuracy edge or a lower transition rate (fewer tag-0 re-entries) is needed for R1, adding keys does not help.

## C2. Regret of the floor-first veto: the data does not exist

- `tar tzf archive/pilot_J_percycle.tar.gz | grep -i -E 'nlos|link'` returns nothing. The archive holds only wall, rc, run.log, subject_summary.csv, arm_summary.csv and trace_<arm>_seed<N>.csv per run (pilot G likewise). No per-range link log was archived.
- Tag-0 trace column `floorRanged` is a boolean "the 868 floor poll was executed this cycle" (set at `ca_tbl_causal_sim.cc` 14774, 14807, 14840 when `rangeTier(868)` is called; it is true even if it returned nothing; the comment at 9524 says it separates "skipped" from "ran and found nothing"). It is 1 on every tag-0 cycle with active tier >= 2.4 GHz in FT A_cur (135k of 135k). It does not count ranges, and subjects have no such column. The trace's nAnchors / nRangesEkf are totals over tiers, so the floor-only range count cannot be separated from the active tier's.
- Therefore P(active tier delivers >= 1 range | floor delivered 0), the removed-range count per run and the within-20-cycles-before-first-lock count cannot be computed from existing data. The Q5 recommendation 1 savings are a lower bound with no regret measured. A shadow flag (log, per cycle, floor ranges and active-tier ranges separately, without acting) would be needed; not built, awaiting decision.

---

# 7. Follow-up work (coordinator message: route (i) dwell, (ii) energy-only veto)

## 7a. Exit-dwell offline estimate (a_dwell.py, a_sim.py -> a_dwell.md; data re-extracted from pilot_J_percycle.tar.gz, traces only, then deleted)

Rule simulated per node on the counted-cycle population of Q0 (nAnchors >= 3 or == 1): U goes false only after D consecutive counted cycles with trace P <= Lx; U goes true again on a counted cycle with trace P > Re. All five nodes are simulated; "exit" counts any node, and every exit in A_cur is on tag 0 (the any-node and tag-0 columns are equal). Offline on fixed FT/W8 trajectories, so a real run would diverge after the first changed exit.

Validation: at D = 1, Lx/Re = 6/12 the rule gives 146 of 200 A_cur keys with >= 1 exit on the W8 traces (= the 146 of compact_runs.csv) and also 146 on the FT traces; phase-1 share 96.0% (W8, counted) = TP-1's 96.0%, B_cur W8 5.7% = TP-1's 5.7%.

| D | Lx / Re | A_cur W8: keys with >=1 exit (any node) | A_cur W8: keys with tag-0 exit | A_cur FT: keys with >=1 exit | A_cur FT: keys with tag-0 exit | A_cur phase-1 share (counted, all 5) | B_cur FT phase-1 share (counted, all 5) | B_cur W8 phase-1 share | B_cur extra phase-1 node-cycles/run vs D=1 (all-720 basis, FT) | est. B_cur J lost / run (5 workers) |
|---|---|---|---|---|---|---|---|---|---|---|
(B_cur: mean 5-worker saving FT-W8 = 7.070 J per run; phase-2 node-cycles per run at D=1 on FT trajectories = 3375; implied 2.09 mJ per phase-2 node-cycle. Lost-J estimate = extra phase-1 node-cycles x this rate; it assumes the saving accrues uniformly per phase-2 cycle.)

| 1 | 6/12 | 146 | 146 | 146 | 146 | 96.0% | 6.2% | 5.7% | 0.0 | 0.000 |
| 3 | 6/12 | 138 | 138 | 137 | 137 | 96.6% | 7.1% | 6.6% | 30.9 | 0.065 |
| 5 | 6/12 | 126 | 126 | 124 | 124 | 97.1% | 8.0% | 7.4% | 60.5 | 0.127 |
| 10 | 6/12 | 87 | 87 | 78 | 78 | 98.2% | 10.1% | 9.3% | 135.7 | 0.284 |
| 20 | 6/12 | 35 | 35 | 31 | 31 | 99.3% | 13.8% | 12.5% | 264.5 | 0.554 |
| 40 | 6/12 | 4 | 4 | 6 | 6 | 99.9% | 19.3% | 18.1% | 461.8 | 0.967 |
| 50 | 6/12 | 3 | 3 | 2 | 2 | 99.9% | 21.7% | 20.3% | 545.7 | 1.143 |
| 60 | 6/12 | 2 | 2 | 0 | 0 | 100.0% | 23.8% | 22.5% | 621.2 | 1.301 |
| 80 | 6/12 | 0 | 0 | 0 | 0 | 100.0% | 28.0% | 26.4% | 774.6 | 1.622 |
| 120 | 6/12 | 0 | 0 | 0 | 0 | 100.0% | 35.8% | 33.7% | 1052.7 | 2.205 |
| 1 | 3/6 | 2 | 2 | 2 | 2 | 100.0% | 19.2% | 18.8% | 461.4 | 0.966 |
| 3 | 3/6 | 1 | 1 | 1 | 1 | 100.0% | 20.4% | 20.0% | 503.6 | 1.055 |
| 5 | 3/6 | 1 | 1 | 1 | 1 | 100.0% | 21.5% | 20.9% | 542.3 | 1.136 |
| 10 | 3/6 | 0 | 0 | 0 | 0 | 100.0% | 23.7% | 22.7% | 619.9 | 1.298 |
| 20 | 3/6 | 0 | 0 | 0 | 0 | 100.0% | 27.5% | 26.2% | 759.9 | 1.592 |
| 40 | 3/6 | 0 | 0 | 0 | 0 | 100.0% | 33.8% | 32.5% | 985.7 | 2.065 |

Reading of the table (the J-lost column is the sum over 5 workers; divide by 5 for the mean-per-subject dE, which at D = 1 is -1.416 J):
- Smallest D with zero A_cur exits in all 200 keys at 6/12: D = 80 on W8 traces (D = 60 on the FT traces; W8 still has 2 keys at D = 60). At D = 80 B_cur phase 1 is 26-28% of node-cycles and the estimated saving lost is 1.62 J per run summed over 5 workers (0.32 J per worker, 23% of the -1.416 J B_cur saving).
- At lock level 3 (re-entry 6) A_cur has 2 keys with exits at D = 1 and 0 at D = 10; B_cur phase 1 is then 19.2% (D = 1) to 23.7% (D = 10), 0.97 to 1.30 J summed lost (0.19-0.26 J per worker).
- No (D, level) pair reaches zero A_cur exits with B_cur phase 1 under about 10%: at 6/12 the B_cur share passes 10% at D = 10 where 87 of 200 A_cur keys still exit; the two populations overlap in how long trace P sits low. The best trade in this grid is the 3/6 rule with D around 10 (0 A_cur exits, B_cur phase 1 23.7%, 0.26 J per worker lost of 1.416 J, i.e. 18% of the B_cur saving). A rule that keeps B_cur under 10% and A_cur at zero needs a discriminator other than a dwell (B_cur exits are early, in the first cycles; an "exit only after cycle N" would not help A_cur). Caveats: the J-lost estimate assumes the B_cur saving accrues uniformly per phase-2 node-cycle (2.09 mJ per node-cycle), but the real saving comes in the later cycles, so the estimate is more likely over than under; and the whole table is on FT/W8 trajectories.

## 7b. RNG and side effects when a node skips its 2.4 GHz / UWB poll (code read, no edit; ca_tbl_causal_sim.cc unless named)

Skipping means not calling `rangeTier(active)` (tag 0, lines 14764-14808; lambda 14095) or `rangeS(act)` (subjects, lambda 12791; call ~13160). What each call does, and what disappears:
1. RNG: the three engines are shared by all nodes (7967-7972) and draw from `m_sampler`. With `--rngKeyed=true` (set by `--specProfile`, table line 19001) every draw is a hash of (seed, band, link, time, occurrence, index) (`lora-2p4-physics-engine.cc` 243-246, `lora-distribution-sampler.cc` 72-160). So a skipped poll does NOT displace any other link's or node's draws; the run.log line `RNGKEYED unkeyed_draws=0` (24555) confirms no unkeyed draws. Without rngKeyed a skip would shift every later draw on that engine for all nodes. Other draw sources (MAC beacons, IMU, walkers) have their own streams (8542-8548) and are not touched by ranging.
2. Engine state, not RNG: (a) per-link hidden Markov NLOS state `m_hiddenChannelStates` / `m_lastStateTransition` updated at each call (`lora-2p4-physics-engine.cc` 333-346; the transition probability is proportional to the time since the last call, and the new state is a keyed draw, so a skip leaves the link state one update behind: the next poll on that link sees a state that differs from the un-vetoed run); (b) the correlation engine `m_correlation->GetCorrelatedState` (353) and (c) the interference registry `RegisterActiveTransmission` (574-589): the skipped transmission no longer appears in the shared active-transmission list, so OTHER nodes' collision/capture penalty on the same band changes (observable by another node). The UWB engine has the same structure (not read line by line).
3. Billing and ledgers: `energy.AccountCad` (14210, still charged on a skip in the preempt path 14766) and `energy.AccountRangingExchange` (14588; 5467 for relays; 13087 subjects) are the per-node energy. `billFinder` (14434) bills the FINDER that answered, so a skipped poll saves energy on another device; `edgeUp->frames/records/airS` (14611) the edge uplink (airtime reports); `tdoa->NoteExchange` (14620, 868 only); `noteUwbEvidence` (14572) updates policy evidence state; `rangedThisCycle`, `directEngineCalls` (14234), `FinderReplyBlocked` (DD 60) and the finder-entry reads at 14434-14470 feed run counters and the entry-prediction log.
4. What another node observes: the interference registry and finder billing (above). Ranging does not create MAC frames, so neighbour tables, beacons and duty ledgers are not changed by a skipped 2.4 GHz / UWB poll (`SharedDutySkip` applies to 868 only, 14119, and the veto leaves the 868 floor alone).
5. Draw-neutral variant: yes, for the RNG. Because draws are keyed, no "draw and discard" is needed. To keep engine state and the interference registry identical as well, call `rangeTier` but suppress only the billing (`AccountRangingExchange`, `billFinder`, edge uplink) and discard the result (a ghost poll). That keeps the trajectory identical when the discarded set was empty, and the energy saved is exactly the billed exchange. A real skip (no engine call) changes (2a) and (2c) and so cannot be promised bit-identical.

## 7c. Shadow flag `--shadowFloorVeto` (local commit 33e4d5013 on catbl-2phase, default off, no push)

- Output: shadowveto_<arm>_seed<N>.csv, one row per node-cycle (tag 0 = node 1, subjects 2-5): nodeId, t, activeTier, floorRan, floorStatic, floorAll, activeStatic, activeAll, otherLoraAll, predicate, dJ868, dJ2p4, dJUwb. Static = surveyed gateways (ids 101-499); "All" adds finders (501+) and peers. The predicate = floor ran AND floor delivered 0 static-anchor ranges AND active tier >= 2.4 GHz. The three per-tier J columns are the energy booked since the node's previous row (the whole cycle, not only its ranging). Logged at ca_tbl_causal_sim.cc after all polls of the cycle (tag 0 right before `cache868`, subjects before `actSolved`), before relays are appended.
- Verification (60 s, seed 9056 key 1, A_cur and B_cur, FT and W8 flags, 12 runs): every output file is byte-identical between the REG-B binary (pilot_J/bin) and the new binary with the flag off, and between flag off and flag on, except run_id.txt, the output directory path inside run.log, and the extra file (flag on). run.log diff after normalising the path is empty in all four cells. (The binary hash differs from the pilot_J/bin copy because of the build stamp.)
- Ordering: in the code the active tier is ranged FIRST and the 868 floor SECOND, in both paths. Tag 0: active at 14764 / 14805, floor after it at 14768-14776 / 14806-14809, and whether the floor runs at all depends on the active result (`FloorRangingWanted(activeMeas.size())`, `skip868Now`, `benefitSkip868(..., activeMeas)`). Subjects: `actM = rangeS(act)` at ~13160, floor ~13170-13180. So "skip the active poll because the floor was silent this cycle" is NOT causal as the code stands. Causal options: (1) floor-first: range the 868 floor before the active tier and drop the floor's dependence on the active count (FloorRangingWanted, skip868Now, benefitSkip868 would then have to use the previous cycle's set, which changes today's floor-on-demand behaviour); (2) a history predicate: use the previous cycle's floor result (and a probe every M cycles) instead of the current one.

## 7d. Shadow-run regret (seed 9056 keys 1-3, FT arm, 1800 s, A_cur and B_cur: 3 runs each; c3.py -> c3.md; small sample)

| config | class | runs (node) | pred-true cycles / run (of 720) | P(active tier delivered >= 1 range: any source / static gateway only, given predicate true) | pred-true cycles with active >= 1 / run | within 20 cycles before first 25 m lock / run | pred-true J / run (whole cycle, upper bound on saving) | J of regret cycles / run |
|---|---|---|---|---|---|---|---|---|
| A_cur | tag 0 | 3 | 369.3 | 0.439 / 0.292 | 162.0 | 2.33 | 8.17 | 2.86 |
| A_cur | subjects | 12 | 380.3 | 0.055 / 0.053 | 20.8 | 0.00 | 4.33 | 0.15 |
| B_cur | tag 0 | 3 | 180.0 | 0.857 / 0.824 | 154.3 | 0.00 | 5.28 | 2.74 |
| B_cur | subjects | 12 | 179.2 | 0.919 / 0.894 | 164.8 | 1.83 | 1.71 | 1.58 |

Numbers read: on A_cur subjects the veto is nearly regret-free (5.5% of predicate-true cycles would have removed a range; 20.8 per run, almost all before any lock; 4.33 J of cycle energy in the predicate-true cycles, 0.15 J in the regret cycles). On A_cur tag 0 it is NOT: 44% of predicate-true cycles had an active-tier range (29% a static-gateway range), because tag 0 is where the 2.4 GHz tier reaches anchors the 868 floor does not (162 cycles per run); 2.33 of them are within 20 cycles before its first 25 m lock (cycle ~4). On B_cur it must not be used: 86-92% of the predicate-true cycles have an active-tier range. Consistent with Q5d (a lower bound from nAnchors = 0 cycles), but the earlier "regret 0" claim holds only for cycles where the ACTIVE tier was also silent; the floor-silent predicate alone is a subjects-in-A_cur lever. Whole-cycle J overstates the saving (the floor slot is still paid).
