# ZEROGAIN-CATBL — pre-registration (to be committed before the first cell; nothing has been launched)

**Question.** With DD 79 (`--acquireMirrorTest=true`) on, does adding the zero-gain rule `--benefitZeroGainCheapest` (ZG-1) to CA-TBL's benefit rule let CA-TBL beat the flat variance threshold at the 5 km setup (A_cur) and in the endgame (B_cur)?

**Why.** MIRROR-CATBL (DD 79 on every cell) left the A_cur energy gap at +0.24 J (CI [0.03, 0.47]; verdict DOES NOT BEAT; M1 supported, M3 falsified, the energy expectation HELD). Tracing that gap found the subjects that cannot reach 2.4 GHz anchors
(workers 2-5, far from the gateways) sitting on active 868 MHz in about 60 % of cycles under `ca_tbl_full`. The benefit rule's only 868 -> 2.4 GHz trigger needs `t2PredictMinAnchors` ranges inside `t2PredictRadiusM` = 156 m. With none in reach the predicted gain of 2.4 GHz is
zero, so nothing makes the node leave 868 MHz, and an 868 MHz cycle costs MORE than a 2.4 GHz cycle on this build (about 19.5 mJ against 14-15.6 mJ in the MIRROR traces; the benefit rule's constants `benefitCost868J = 0.015` < `benefitCost2p4J = 0.03` rank them the other way round).
ZG-1 is "when nothing is worth buying, sit on the cheaper tier", with the cost taken from the node's own measurement rather than a constant.

## The rule (code: `src/lora-physics-engine/model/ca-tbl-policy.cc`, commit `ab5eb2c8c`; switch `--benefitZeroGainCheapest`, default false)

Only where the benefit rule is armed (ca_tbl_full under `--benefitArm=ca_tbl`), on the 868 MHz tier, a node ALSO escalates to 2.4 GHz when ALL hold:

1. `BenefitTierGain(2.4 GHz, meas) <= 0` and `BenefitTierGain(UWB, meas) <= 0` (no tier predicts a gain);
2. the node's measured mean per-cycle energy on active 2.4 GHz is below its measured mean on active 868 MHz;
3. each of the two means rests on at least **10 sampled cycles** (`kZgWarm = 10`); a tier with fewer is UNKNOWN and the policy keeps its current behaviour (no escalation).

The cost is the driver's running per-node mean of per-cycle joules by the tier active that cycle (differences of `GetTotalJ()`, fed by `CaTblPolicy::NoteCumulativeEnergy`; tag 0 and subjects alike). The escalation re-uses the normal escalate path; no new state besides the sums and counts.
**The constants, written before any run of this campaign: 10 cycles of warm-up (25 s at dt 2.5 s); no other constant; no hysteresis.** The 10 is a statistical choice (a mean of N cycles has relative error cv/sqrt(N)), not fitted to any outcome. It is not to be changed after a cell.
The rule only escalates on cycles where the active tier delivered >= 3 ranges (fewer takes the existing blind path, unchanged), and de-escalation is unchanged.

**Byte-identity, flag off.** 60 s, A_cur, seed 3199, three arms, MIRROR's primary flags, against the frozen MIRROR/LOST binary `5f4fec75...`: 171 files in each, **170 identical**, `run_id.txt` the only difference. Flag on (60 s): 169 identical, `run.log` and `run_id.txt` differ.
**Unit fixture** `scratch/ca_tbl_zerogain_test.cc`: 6 pass (zero gain and 2.4 GHz measured cheaper escalates and is counted; 868 MHz cheaper stays; fewer than 10 samples on either tier stays; nonzero gain leaves the existing rule in charge; flag off stays).

**Flapping 2.4 -> 868 -> 2.4 (measured, diagnostic).** The existing de-escalation is unchanged. In the diagnostic runs below, 868 <-> 2.4 GHz switches per subject over 1800 s in A_cur `ca_tbl_full` rose from 42.5 (OFF) to 101.2 (ON) on seed 3199 and from 40.8 to 93.5 on seed 3200,
while the five-worker energy FELL (15.75 -> 14.24 J, 16.28 -> 14.48 J). The flap rate is therefore reported as a descriptive column and is not a stop condition: flapping is not shown to cost energy. No hysteresis constant is added.

## Design

One invocation per (configuration, `--benefitZeroGainCheapest` state, seed). Each is `--arms=ca_tbl_full,fixed_threshold,static_2p4` with MIRROR's primary flags.

| item | value |
|---|---|
| common flags on every cell | `--specProfile=true --sparseRangeGeometry=true --peerSplitCi=true --sharedDuty868=true --dutyReport868=true --duration=1800 --trace=true --reportAirtime=true` |
| DD 79, every cell | `--acquireMirrorTest=true` |
| LOST-1, every cell | `--lostModeInflate=false` (explicit) |
| treatment (BEN) | `--arms=ca_tbl_full,fixed_threshold,static_2p4 --benefitArm=ca_tbl --benefitLambda=100 --benefitSkip868=true` |
| **A_cur** | the common flags, current preset deployment |
| **B_cur** | A_cur + `--boxHalf=750 --finderMode=1` |
| **PRIMARY group** | `--benefitZeroGainCheapest=true`, cell dirs `A_cur_on`, `B_cur_on` |
| control group | `--benefitZeroGainCheapest=false`, dirs `A_cur_off`, `B_cur_off`: a replication of MIRROR-CATBL's primary on new seeds; descriptive, **not part of the verdict** |
| seeds | **3261-3280** (20), the same in both groups (pairing by seed) |
| cells | 2 configurations x 20 seeds x 2 groups = **80 invocations** (240 arm-runs) |
| runner / analysis | `scripts/zerogain_catbl_run.sh`, `scripts/zerogain_catbl_analyse.py`, `scripts/zerogain_catbl_toy.py`; not edited after the first cell |

**Seeds are fresh:** 3261-3280 occur in no `report/PREREG_*.md`, runner or analysis script and in no run directory under `/home/kushal/catbl_work` (BEN used 3201-3220, LOST 3221-3240, MIRROR 3241-3260; the diagnostic and sanity runs used 3199 and 3200).

**Frozen binary: built from commit `ab5eb2c8c` (clean tree), SHA-256 `571c2b0dbcc4bb98c0011b28699c11ccd73ba257dcafdf18f49daee9d66aa64c`.** The runner refuses a source binary or manifest that is not this hash, refuses a dirty `src/` or `scratch/`, copies the binary and `build/lib` to
`/home/kushal/catbl_work/campaigns/zerogain_catbl_2026-12-11/bin/`, and verifies `build.sha256` before every cell. The registration commit differs from `ab5eb2c8c` only in `report/` and `scripts/`.

## Metrics

Five-worker **A(25 m)** and **E** (five-worker mean subject energy, J) from `scripts/goal_report.py`; tag-0 fraction of cycles with errM > 100 m; **subjects 2-5 mean fraction of cycles on active 868 MHz** (from `subjtrace_*`); 868 <-> 2.4 GHz switches per subject; the DD79 line and the **ZG-1 line**
(`ZG-1 benefitZeroGainCheapest (<arm>): escalations N (tag 0 M)`, printed on flag-ON cells only). Bootstrap B = 10 000, numpy `default_rng(20261004)` re-seeded before every interval, paired by seed, 95 % percentile interval, n = 20.

## PRIMARY verdict (the `--benefitZeroGainCheapest=true` cells)

> CA-TBL BEATS the flat threshold iff, in EVERY registered configuration, the upper bound of the energy difference CI is below 0 AND the lower bound of the A(25 m) difference CI is above −0.010. If energy is lower everywhere but A(25 m) fails the margin anywhere: TRADES. Otherwise: DOES NOT BEAT.

"Every registered configuration" = A_cur and B_cur; energy difference = ca_tbl_full − fixed_threshold; A(25 m) five-worker; paired by seed. The margin −0.010 and λ = 100 may not change after any cell.

## Registered predictions, each with its falsifier (ON minus OFF, paired by seed, 95 % CI)

| id | prediction | falsified if |
|---|---|---|
| Z1 | A_cur `ca_tbl_full`: subjects 2-5 mean active-868 occupancy falls | the CI upper bound of ON − OFF is >= 0 |
| Z2 | A_cur `ca_tbl_full`: five-worker E falls | the CI upper bound of ON − OFF is >= 0 |
| Z3 | B_cur `ca_tbl_full` is unaffected | the mean ON − OFF energy difference has magnitude >= 0.2 J, or the A(25 m) ON − OFF CI is not inside ±0.010 |
| Z4 | `fixed_threshold` and `static_2p4` are byte-identical OFF vs ON | any per-arm output file (cmp) or arm/subject summary row differs in any cell |

**Stated expectation for the primary, written before any run.** The verdict is **TRADES**: A_cur energy is lower (ON dE below 0 with the CI upper bound below 0) and the A(25 m) margin is not met somewhere. Reasoning from the trace numbers:
the A_cur gap was +0.24 J, and the diagnostic runs (below) moved `ca_tbl_full` five-worker energy by −1.5 and −1.8 J, so a negative A_cur dE is expected. BEATS needs the A(25 m) dE lower bound above −0.010 in both configurations, but MIRROR's A_cur dA CI was [−0.049, 0.020],
a width the 20-seed design does not narrow unless ZG-1 moves accuracy, so a failure of the margin in A_cur is the likelier outcome. **The tag-0 risk is real:** ZG-1 also acts on tag 0, where the diagnostic runs showed 6 and 1 zero-gain escalations, and tag 0's accuracy is not protected by the rule;
a TRADES outcome in which A_cur A(25 m) falls would be the signature. The expectation is reported HELD iff the verdict is TRADES with the A_cur energy upper bound below 0. **It is formed from the diagnostic runs and from MIRROR's data, which were seen.**

## INVALID — no verdict, no prediction claim (the tables are then descriptive only)

`scripts/zerogain_catbl_analyse.py` prints INVALID if any holds:
1. any cell exits non-zero or has no `rc`; a missing cell, or fewer than 20 usable seeds in any (configuration, group, arm);
2. the SHA-256 manifest does not verify, its binary is not the registered hash, a cell's `run_id.txt` binary hash differs from the manifest's, or `RUN.md` records a manifest mismatch;
3. a cell's `run_id.txt` is not `dirty 0`, or more than one source commit appears across cells;
4. a cell's recorded command line lacks a registered flag (including `--acquireMirrorTest=true`, `--lostModeInflate=false`, the right `--benefitZeroGainCheapest=` value, `--boxHalf=750 --finderMode=1` on B_cur) or its seed;
5. the DD79 line is missing for any arm on any cell, or any LOST-1 line appears;
6. the **ZG-1 line is missing for any arm on a flag-ON cell, or present on a flag-OFF cell**; or the **A_cur flag-ON `ca_tbl_full` ZG-1 escalation total over the 20 seeds is 0**;
7. the TII-1 line missing, or showing 0 skipped slots, for `ca_tbl_full` on any cell, a TII-1 lambda other than 100, or a TII-1 line for `fixed_threshold`;
8. an unreadable arm row or trace.
No cell is dropped or chosen. An interrupted run resumes the same frozen binary. The worktree must stay clean during the campaign.

## Self-test of the analysis (synthetic toy data from `scripts/zerogain_catbl_toy.py`, 8 seeds; not evidence about anything)

`zerogain_catbl_analyse.py --selftest`: `beats` -> CA-TBL BEATS (Z1-Z4 SUPPORTED); `trades` -> TRADES (Z3 FALSIFIED); `notbeat` -> DOES NOT BEAT (Z2, Z3 FALSIFIED); `invalid` (A_cur ZG-1 total 0) -> INVALID; `z4fail` -> Z4 FALSIFIED.

## Disclosures

- **The mechanism was found on MIRROR seeds 3241-3260** (the trace of the +0.24 J A_cur gap), which were seen. This campaign's seeds 3261-3280 are fresh.
- **Six diagnostic runs with the radius opened** (4 earlier, 2 more with ZG-1 on, seeds 3199 and 3200, 1800 s, A_cur and B_cur, flag off and on). Those runs showed `ca_tbl_full` E 15.75 -> 14.24 and 16.28 -> 14.48 J and subject-868 occupancy 0.647 -> 0.257 and 0.613 -> 0.221 in A_cur;
  B_cur unchanged (9.45, 8.82 J; 1 escalation each). No constant was set from them (10 cycles was fixed before they ran).
- **Fourth registered attempt at the CA-TBL-versus-flat question.** BEN-CATBL: DOES NOT BEAT. LOST-CATBL: DOES NOT BEAT. MIRROR-CATBL: DOES NOT BEAT (A_cur dE +0.24 J, CI [0.03, 0.47]; B_cur dE −3.15 J). The family of attempts should be read with that in mind;
  each follow-up here is a fix aimed at a mechanism found in the previous one.
- **The fix arms only on `ca_tbl_full`** (the benefit-rule arm), justified as CA-TBL's own decision logic. `fixed_threshold` has no benefit rule, so ZG-1 cannot act on it; a flat arm with its own cost-aware rule is not tested.
- **The cost comparison uses the node's own measured joules** on whatever tier it was on, which includes the cost of handshakes and relays on that tier, not only its radio; a node that sat on 868 MHz for reasons of geometry has a different mix than one that sat on 2.4 GHz.
- **Flapping.** 868 <-> 2.4 GHz switches per subject rose about 2.4-fold in the diagnostic runs and are reported, not controlled.
- **Other limits.** 1800 s runs; subject devices only; single λ; the three REALISTIC sites are not registered. A_cur A(25 m) is about 0.24 for reasons other than energy policy.

## Result

(appended after the run, whatever it says)
