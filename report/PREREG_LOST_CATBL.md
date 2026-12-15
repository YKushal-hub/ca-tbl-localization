# LOST-CATBL — pre-registration (to be committed before the first cell; nothing has been launched)

**Question.** Does the lost-mode detector `--lostModeInflate` (LOST-1) cure the persistently lost filter that BEN-CATBL found, and does CA-TBL with the benefit rule then beat the flat threshold?

**Why.** BEN-CATBL (`report/PREREG_BEN_CATBL.md`, campaign dir `/home/kushal/catbl_work/campaigns/ben_catbl_2026-12-11/`): CA-TBL did not beat the flat threshold in A_cur. On its traces 17.1 % of `ca_tbl_full` tag-0 cycles in A_cur had
`errM` > 100 m (median 1.26 km) while `traceSigma` stayed 5-50 m². Almost all of that is three seeds (3201, 3209, 3214) lost from t = 2.5-10 s to the end of the run, in all three arms (3201 and 3209 in every arm).
The filter's covariance never re-opens, so nothing can recover it. The innovations see it: with `--nisLog` (commit `a2bbee880`) the 2.4 GHz range NIS on those seeds had mean 350-1300 and 42-58 % of updates above chi^2_1(0.99) = 6.635,
against 1-2 % on the tracking seeds 3202-3204. The 868 MHz range NIS does not separate (5.9 % lost, 5.3 % tracking).

## The detector (commit `27caad7d3`, flag `--lostModeInflate`, default off, byte-identical when off)

- **Signal.** Every ekf5 filter counts, over its last 10 ungated range updates (all sources), those whose NIS exceeds 6.635 = chi^2_1(0.99). It fires at a count of 3 or more, once ten entries exist.
- **Action.** Pxx, Pyy <- max(current, the variance the filter was initialised with); Pxy <- 0; the position's cross-covariance with heading, bias, stride and the finder offsets is zeroed (positive semi-definite);
  the estimate is kept; the window smoother is cleared (as `ReinitPosition` does; its next solve would replace P by its own marginal and undo the re-opening); the count restarts (refractory: ten new updates).
- **Constants 10, 6.635, 3 are fixed and may not change after any cell.** Applies to every arm and every measured node alike (it is in the filter, not in CA-TBL's policy), under `--imuFilter=ekf5`, which the preset sets.
- **Disclosure: the form was chosen after the diagnosis.** A mean-NIS window (mean of the last 10 > chi^2_10(0.99)/10) was stated first and false-alarmed on 5.6 % of tracking cycles (heavy-tailed NIS); the sign test was chosen after seeing that.
  The diagnosis used BEN seeds 3201-3214 (and 3206). **This campaign uses fresh seeds.** The sign-test constants were fixed before the detector had run on anything.
- **Not expected to be caught:** seed-3206-type drift (errors 100-300 m, near-calibrated NIS; on 3206 the mean-NIS detector had hit 0.41 against false-alarm 0.45). The detector targets never-acquired / persistently lost filters.
- Seen before registering (sanity run, 1800 s, A_cur flags, seeds 3199, 3200, 3201, all three arms, flag off against on; NOT used to choose anything; seeds are outside 3221-3240). Tag-0 fraction of cycles with errM > 100, off -> on, firings (all nodes / tag 0):
  3199: ca_tbl_full 0.003 -> 0.003 (5/0), fixed_threshold 0.003 -> 0.035 (11/4), static_2p4 0.018 -> 0.018 (0/0);
  3200: 0.000 -> 0.000 (7/0), 0.000 -> 0.000 (2/0), 0.008 -> 0.008 (0/0);
  3201: ca_tbl_full 0.983 -> 0.022 (10/4), fixed_threshold 0.981 -> 0.053 (9/4), static_2p4 1.000 -> 0.172 (20/20).
  A single seed's cross-arm difference is not a result; fixed_threshold on 3199 got worse. These are why the campaign tests rather than assumes.

## Design

One invocation per (configuration, flag, seed); each is `--arms=ca_tbl_full,fixed_threshold,static_2p4` with the BEN common flags and the BEN benefit rule on the CA-TBL arm.

| item | value |
|---|---|
| common flags KEPT on every cell | `--specProfile=true --sparseRangeGeometry=true --peerSplitCi=true --sharedDuty868=true --dutyReport868=true --duration=1800 --trace=true --reportAirtime=true` |
| treatment (BEN) | `--arms=ca_tbl_full,fixed_threshold,static_2p4 --benefitArm=ca_tbl --benefitLambda=100 --benefitSkip868=true` |
| **A_cur** | the kept common flags, current preset deployment, 5 km full site (exactly BEN's amended A_cur, commit `8677424fc`) |
| **B_cur** | A_cur + `--boxHalf=750 --finderMode=1` (exactly BEN's amended B_cur) |
| detector flag | `--lostModeInflate=false` (OFF) and `--lostModeInflate=true` (ON), each cell run twice |
| seeds | **3221-3240** (20), the same on OFF and ON (pairing by seed) |
| cells | 2 configurations x 20 seeds x 2 flag states = **80 invocations** (240 arm-runs); directories `<A_cur|B_cur>_<off|on>/s<seed>` |
| duration | 1800 s |
| runner / analysis | `scripts/lost_catbl_run.sh`, `scripts/lost_catbl_analyse.py`, `scripts/lost_catbl_toy.py`; not edited after the first cell |

No pinned (PIN_PRE_DD27) configuration: it tests a deployment the current preset does not run.
The OFF cells reproduce BEN's cells on new seeds with the new binary (the flag-off outputs are byte-identical to BEN's frozen binary on the 60 s check: 170 of 171 files, `run_id.txt` the only difference).

**Seeds are fresh.** BEN used 3201-3220 and the diagnosis 3199-3214; 3221-3240 occur in no `report/PREREG_*.md`, no runner or analysis script, no committed `report/ docs/ scripts/` text (git grep over the last 400
commits of all refs and over the files of every `/home/kushal/ns/catbl-*` worktree's `report/ scripts/ docs/`), and no run directory or `*seed32[2-4]N.csv` under `/home/kushal/ns` or `/home/kushal/catbl_work` (the only hits
were the toy directories of the analysis self-test). Search population: those places; seeds quoted only in prose elsewhere are not covered.

**Frozen binary.** `build/scratch/ns3.47-ca_tbl_causal_sim-optimized` built from commit `e2cc76315` (source under `src/ scratch/` identical to `27caad7d3`; `git diff --stat 27caad7d3 HEAD -- src scratch` is empty),
SHA-256 `5f4fec75d1d27f9ecf914f1afe82232c68c602dca893959cecc9db20fdc85ddf`, copied with `build/lib` to `/home/kushal/catbl_work/campaigns/lost_catbl_2026-12-11/bin/`, with `build.sha256` (binary and every `lib/*.so`) and `RUN.md`. The runner refuses a source binary or a manifest
that is not the registered hash and verifies the manifest before every cell. The binary's compile-time `build source` line names the commit it was built at (`e2cc76315`); the runtime `source ... dirty 0` line (the tree it runs from)
is what the analysis reads, and it is the registration commit, which differs from `e2cc76315` only in `report/` and the hash lines of the two scripts.

## Metrics (as BEN, plus the detector's)

- **A(25 m), five-worker** and **E** (five-worker mean subject energy, J): exactly as BEN (`scripts/goal_report.py` cell function).
- **Lost fraction:** tag-0 fraction of the 720 cycles with `errM` > 100 m, per arm-run.
- **Firings:** the `LOST-1 lostModeInflate (<arm>): fired N times (tag 0 M)` line (N over all nodes' filters, M tag 0), flag-ON cells.
- Bootstrap: B = 10 000, numpy `default_rng(20261004)` re-seeded before every interval (`camp_spec_analyse.ci`), paired by seed, 95 % percentile interval, n = 20.

## PRIMARY verdict (evaluated on the flag-ON cells only)

Win rule, BEN's text verbatim, with the ca_tbl_full and fixed_threshold arms of the flag-ON cells:

> CA-TBL BEATS the flat threshold iff, in EVERY registered configuration, the upper bound of the energy difference CI is below 0 AND the lower bound of the A(25 m) difference CI is above −0.010. If energy is lower everywhere but A(25 m) fails the margin anywhere: TRADES. Otherwise: DOES NOT BEAT.

"Every registered configuration" = A_cur and B_cur. The margin −0.010 and λ = 100 may not change after any cell. Energy difference = ca_tbl_full − fixed_threshold, A(25 m) = five-worker, both paired by seed.
Note that the detector acts on both arms alike, so the primary comparison is of CA-TBL+BEN against the flat threshold *each with the detector*.

## DETECTOR predictions (flag ON − OFF, paired by seed), each with its falsifier

| id | prediction | falsified if |
|---|---|---|
| D1 | A_cur, ca_tbl_full: the tag-0 fraction of cycles with errM > 100 falls | the CI upper bound of (ON − OFF) is >= 0 |
| D2 | A_cur, ca_tbl_full: five-worker A(25 m) rises | the CI lower bound of (ON − OFF) is <= 0 |
| D3 | B_cur, ca_tbl_full: the detector does little harm where there is nothing to cure | tag-0 firings per tag-0 cycle (pooled over the 20 ON cells) exceed 1 %, OR the five-worker A(25 m) (ON − OFF) CI is not inside ±0.010 |

Reported descriptively (no prediction): energy ON − OFF for every arm and both configurations; the same for `fixed_threshold` and `static_2p4` (is the flat arm helped as much?), and the difference in differences on A_cur
(`ca_tbl_full` ON−OFF minus `fixed_threshold` ON−OFF) for the lost fraction, five-worker A(25 m) and energy; tag-0 CEP95; the 868 MHz skip counts per cell group.

## INVALID — no verdict, no detector claim (the tables are then descriptive only)

`scripts/lost_catbl_analyse.py` prints INVALID if any holds:
1. any cell exits non-zero or has no `rc`; a missing cell or fewer than 20 usable seeds in any (configuration, flag) group or arm;
2. the SHA-256 manifest does not verify, its binary is not the registered hash, a cell's `run_id.txt` binary hash differs from the manifest's, or `RUN.md` records a manifest mismatch;
3. a cell's `run_id.txt` is not `dirty 0`, or more than one source commit appears across cells;
4. a cell's recorded command line lacks a registered flag (including the right `--lostModeInflate=` value, and `--boxHalf=750 --finderMode=1` on B_cur) or its seed;
5. the **LOST-1 line is missing for any arm on any flag-ON cell**, or **present on a flag-OFF cell** (the flag leaked);
6. the **TII-1 line missing, or showing 0 skipped slots, for `ca_tbl_full` on any cell** (the benefit rule did not run), a TII-1 lambda other than 100, or a TII-1 line for `fixed_threshold`;
7. **0 firings of `ca_tbl_full` in A_cur ON summed over all seeds** (the detector did not run);
8. an unreadable arm row or trace.
No cell is dropped or chosen. An interrupted run resumes the same frozen binary (`bash scripts/lost_catbl_run.sh`). The worktree must stay clean during the campaign.

## Self-test of the analysis (run before registration, on synthetic toy data, `scripts/lost_catbl_toy.py`)

Outputs of `lost_catbl_analyse.py --selftest` on toy directories (8 seeds, synthetic numbers): `beats` -> CA-TBL BEATS; `trades` -> TRADES; `notbeat` -> DOES NOT BEAT; `invalid` (one flag-ON cell lacking a
LOST-1 line) -> INVALID, with D1-D3 INVALID; `d3fail` (the detector firing in 5.6 % of B_cur tag-0 cycles) -> D3 FALSIFIED. Toy numbers are not evidence about anything.

## Disclosures

- **The detector's form was chosen after Phase A on BEN seeds 3201-3214** (above); the constants were fixed before it ran on anything. The Phase A criterion (hit >= 0.5 at false alarm <= 0.02) was not written down before the data were seen.
- **Between-seed evidence.** The three lost BEN seeds were lost from the first cycles (failed acquisition), not after tracking; the diagnosis separates seeds more than cycles. Whether P re-opening *recovers* a lost filter is
  untested before this campaign beyond the three-seed sanity run above. Seed-3206-type drift is not expected to be caught.
- **Same decision code on both arms.** As in BEN, with `integrityCheck=false`, `ca_tbl_full` under `--benefitArm=ca_tbl` runs the same decision code as `fixed_threshold` under the benefit rule; against the flat arm the contrast is the benefit rule
  against T = 12 m². The detector is in the filter and treats all arms alike.
- **Window clear.** Firing clears the window smoother (as every position reset does); the smoother then rebuilds from the new cycles. This is part of the registered action.
- **Other limits.** The detector counts range updates of all sources; position-fix updates (none occurred in A_cur on the diagnosed seeds) are not counted. 1800 s runs; subject devices only; single λ; the three REALISTIC sites are not registered
  (see BEN's disclosure). The `ca_tbl_imu_test` unit fixture (52 pass) covers the detector's logic on a synthetic filter: a consistent stream never fires, a +50 m biased stream fires at the tenth update and is refractory.

## Result

(appended after the run, whatever it says)
