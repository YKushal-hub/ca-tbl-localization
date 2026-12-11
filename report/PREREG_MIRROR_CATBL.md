# MIRROR-CATBL — pre-registration (to be committed before the first cell; nothing has been launched)

**Question.** With the camp-line mirror lock removed by DD 79 (`--acquireMirrorTest=true`), does CA-TBL with the covariance-based benefit rule beat the flat variance threshold at the 5 km setup (A_cur) and in the endgame (B_cur)?

**Why.** A root-cause pass over the lost seeds of BEN-CATBL (3201, 3209, 3214; also 3206) and of the LOST-CATBL flag-OFF cells (3224, 3225, 3228, 3232, 3234) found a mirror lock across the line x = -4000 in every one.
Searchers 501 and 502 stand at the camp (-4000, 2350), directly below gateway 101 (-4000, 2750), so every precise anchor lies on that vertical line. The worker starts 3 m from the line and walks east; hand-over lands on the
west side about half the time, and the filter then tracks the reflection (estimated dx = minus true dx). This is the camp-line mirror of DD 79 (`docs/DESIGN_DECISIONS.md` §79, `report/DIAG_MIRROR_2026-11-27.md`).
Three diagnostic runs with the flag on (BEN frozen binary, seeds 3201, 3209, 3214, scratch dir `/tmp/tmp.1YegEjAQOF`, not evidence) cut the tag-0 fraction of cycles with errM > 100 m from 0.98 to 0.11.
MIRROR-1 (`report/MIRROR1_RESULT.md`) validated the flag across designs for all arms. It has not entered the preset; **adopting DD 79 into the preset stays the owner's decision, whatever this campaign shows.**

## The flag's requirements, checked

- `--acquireMirrorTest` needs `--ekf5Window > 0` (the test runs in the window smoother; the driver exits with FATAL otherwise: `scratch/ca_tbl_causal_sim.cc`, "needs --ekf5Window"). The preset sets `ekf5Window=60` and `ekf5WindowThetaWalk=true` (DD 59; the test is also in `WinSolveWalk`),
  `imuFilter=ekf5` and `acquireParticles=true` (read from a LOST cell's `spec_profile.txt`). `acquireMirrorTest` is not in the preset (0 occurrences), so the flag is added explicitly on every cell.
- The flag is in the build at `b6ab531a8` (`pcfg.acquireMirrorTest`, the `DD79 acquireMirrorTest (<arm>): tag-0 windows tested N, reflections applied M; ...` summary line, the `--acquireMirrorTest` option).
- Off (absent or false) it is byte-identical to the build without it (DD 79; MIRROR-1 identity check). Here it is ON on every cell, so no identity claim is needed.

## Design

One invocation per (configuration, `--lostModeInflate` state, seed). Each is `--arms=ca_tbl_full,fixed_threshold,static_2p4`, the BEN/LOST common flags, the BEN benefit rule on the CA-TBL arm, and `--acquireMirrorTest=true`.

| item | value |
|---|---|
| common flags KEPT on every cell | `--specProfile=true --sparseRangeGeometry=true --peerSplitCi=true --sharedDuty868=true --dutyReport868=true --duration=1800 --trace=true --reportAirtime=true` |
| **DD 79, every cell, every arm** | `--acquireMirrorTest=true` |
| treatment (BEN) | `--arms=ca_tbl_full,fixed_threshold,static_2p4 --benefitArm=ca_tbl --benefitLambda=100 --benefitSkip868=true` |
| **A_cur** | the kept common flags, current preset deployment, 5 km full site (as BEN's amended A_cur and LOST's) |
| **B_cur** | A_cur + `--boxHalf=750 --finderMode=1` (endgame) |
| **PRIMARY group** | `--lostModeInflate=false`, cell dirs `A_cur_off`, `B_cur_off` |
| SECONDARY group | `--lostModeInflate=true`, cell dirs `A_cur_on`, `B_cur_on`: the same statistics, reported, **not part of the verdict** |
| seeds | **3241-3260** (20), the same in both groups (pairing by seed) |
| cells | 2 configurations x 20 seeds x 2 groups = **80 invocations** (240 arm-runs) |
| duration | 1800 s |
| runner / analysis | `scripts/mirror_catbl_run.sh`, `scripts/mirror_catbl_analyse.py`, `scripts/mirror_catbl_toy.py`; not edited after the first cell |

**The choice of primary is fixed now: the `--lostModeInflate=false` cells.** DD 79 alone is the treatment under test; LOST-1 is the secondary group.

**Seeds are fresh.** 3241-3260 occur in no `report/PREREG_*.md`, runner or analysis script, no committed `report/ docs/ scripts/` text (git grep over the last 400 commits of all refs, and the `report/ scripts/` of every
`/home/kushal/ns/catbl-*` worktree), and no run directory or `*seed32[4-6]N*.csv` under `/home/kushal/ns` or `/home/kushal/catbl_work` other than toy directories. (Search population: those places; seeds quoted only in prose elsewhere are not covered.)
BEN used 3201-3220, LOST 3221-3240.

**Frozen binary: the LOST binary, reused.** `git diff --stat b6ab531a8 -- src scratch` against the LOST registration commit is empty (HEAD of this registration differs only in `report/` and `scripts/`),
so nothing that is compiled changed. SHA-256 `5f4fec75d1d27f9ecf914f1afe82232c68c602dca893959cecc9db20fdc85ddf` (compile-time stamp: built at `e2cc76315`). The runner refuses a source binary or manifest that is not this hash, copies
`build/scratch/...` and `build/lib` to `/home/kushal/catbl_work/campaigns/mirror_catbl_2026-12-11/bin/`, and verifies `build.sha256` before every cell. The runtime `source <commit> dirty 0` line is the registration commit.

## Metrics

As LOST: five-worker **A(25 m)** and **E** (five-worker mean subject energy, J) from `scripts/goal_report.py`; **tag-0 fraction of the 720 cycles with errM > 100 m**; the **DD79** line (windows tested / reflections applied, tag 0)
and, on `=true` cells, the **LOST-1** line. Bootstrap B = 10 000, numpy `default_rng(20261004)` re-seeded before every interval, paired by seed, 95 % percentile interval, n = 20.

## PRIMARY verdict (the `--lostModeInflate=false` cells)

> CA-TBL BEATS the flat threshold iff, in EVERY registered configuration, the upper bound of the energy difference CI is below 0 AND the lower bound of the A(25 m) difference CI is above −0.010. If energy is lower everywhere but A(25 m) fails the margin anywhere: TRADES. Otherwise: DOES NOT BEAT.

"Every registered configuration" = A_cur and B_cur; energy difference = ca_tbl_full − fixed_threshold; A(25 m) five-worker; paired by seed. The margin −0.010 and λ = 100 may not change after any cell.

## Registered predictions, each with its falsifier

| id | prediction (primary cells) | falsified if |
|---|---|---|
| M1 | A_cur `ca_tbl_full`: the mean over the 20 seeds of the tag-0 fraction of cycles with errM > 100 is below 0.05 | the mean is >= 0.05 |
| M2 | A_cur `ca_tbl_full` five-worker A(25 m) rises above BEN's 0.24 (BEN's A_cur `ca_tbl_full` mean) | **descriptive only**: a different seed set, so the comparison is across campaigns; the value, its interval and whether it exceeds 0.24 are reported, with no falsifier |
| M3 | the DD79 line is present for every arm on every cell, and `ca_tbl_full`'s tag-0 windows tested is > 0 in every A_cur cell | any line missing (then also INVALID) or any A_cur `ca_tbl_full` cell with 0 windows tested |

**Stated expectation for the energy sign, written before any run.** In A_cur the CA-TBL − flat energy difference (primary cells) is **not below 0** (CI upper bound >= 0), so the verdict is **DOES NOT BEAT**; in B_cur it is negative (about −3 J).
Reasoning: the saving comes from the benefit rule's 868 MHz skip, which is nearly total in B_cur (LOST: 99.5 % of slots skipped) and moderate in A_cur (46 %), where the flat arm's trigger-driven escalation costs less than CA-TBL's. In the LOST OFF cells the 15 seeds where both arms
tracked (tag-0 lost fraction < 0.05 for both) had a mean A_cur energy difference of +0.36 J (CA-TBL costlier) with five-worker A(25 m) 0.030 higher for CA-TBL; the 5 lost seeds gave +0.35 J. Removing the lock therefore removes the lost seeds' accuracy penalty but not the energy gap.
**This expectation is formed from LOST-CATBL's OFF data, which was seen; it is a hypothesis about the new seeds, not independent of that data.** It is reported HELD / NOT HELD by the analysis (held iff the A_cur CI upper bound of dE is >= 0).

## INVALID — no verdict, no prediction claim (the tables are then descriptive only)

`scripts/mirror_catbl_analyse.py` prints INVALID if any holds:
1. any cell exits non-zero or has no `rc`; a missing cell, or fewer than 20 usable seeds in any (configuration, group, arm);
2. the SHA-256 manifest does not verify, its binary is not the registered hash, a cell's `run_id.txt` binary hash differs from the manifest's, or `RUN.md` records a manifest mismatch;
3. a cell's `run_id.txt` is not `dirty 0`, or more than one source commit appears across cells;
4. a cell's recorded command line lacks a registered flag (including `--acquireMirrorTest=true`, the right `--lostModeInflate=` value, `--boxHalf=750 --finderMode=1` on B_cur) or its seed;
5. the **DD79 line is missing for any arm on any cell**;
6. the **LOST-1 line missing for any arm on a `--lostModeInflate=true` cell, or present on a `=false` cell**;
7. the TII-1 line missing, or showing 0 skipped slots, for `ca_tbl_full` on any cell, a TII-1 lambda other than 100, or a TII-1 line for `fixed_threshold`;
8. an unreadable arm row or trace.
No cell is dropped or chosen. An interrupted run resumes the same frozen binary (`bash scripts/mirror_catbl_run.sh`). The worktree must stay clean during the campaign.

## Self-test of the analysis (run before registration; synthetic toy data from `scripts/mirror_catbl_toy.py`, 8 seeds)

`mirror_catbl_analyse.py --selftest`: `beats` -> CA-TBL BEATS (M1, M3 SUPPORTED; the energy expectation printed NOT HELD, as it should be on those data); `trades` -> TRADES; `notbeat` -> DOES NOT BEAT (expectation HELD); `invalid` (one cell lacking a DD79 line) -> INVALID, M1 and M3 INVALID.
Toy numbers are not evidence about anything.

## Disclosures

- **The diagnosis used seeds already seen:** BEN seeds 3201-3220 and the LOST flag-OFF cells 3221-3240 (the lost seeds there: 3224, 3225, 3228, 3232, 3234). This campaign's seeds 3241-3260 are fresh.
- **Three diagnostic runs with the flag on** (3201, 3209, 3214, BEN binary; 0.98 -> 0.11). They are the only runs of DD 79 on these deployments before this registration; they were not used to set any constant.
- **Third registered attempt at the CA-TBL-versus-flat question.** BEN-CATBL: DOES NOT BEAT (A_cur energy not lower; CA-TBL lost seeds in all arms). LOST-CATBL (the LOST-1 detector on top): DOES NOT BEAT (A_cur dE +0.39 J, CI [0.12, 0.66]; B_cur dE −2.97 J,
  A margin met); D1 and D3 supported, D2 falsified. The question has now been registered three times; the family of attempts should be read with that in mind.
- **Lost seeds beyond the mirror.** The lock explanation covers the lost seeds named above; other loss modes (seed-3206-type drift: 100-300 m errors with near-calibrated innovations) are not expected to be cured by DD 79.
- **Same decision code on both arms.** As in BEN, with `integrityCheck=false`, `ca_tbl_full` under `--benefitArm=ca_tbl` runs the same decision code as `fixed_threshold` under the benefit rule; against the flat arm the contrast is the benefit rule against T = 12 m².
  DD 79 and LOST-1 are in the filter and act on all arms alike.
- **The secondary group** (LOST-1 on top of DD 79) is reported with the same statistics and does not enter the verdict; its firings interact with the window smoother (LOST-1 clears it), so it is not DD 79 alone.
- **Other limits.** 1800 s runs; subject devices only; single λ; the three REALISTIC sites are not registered (BEN's disclosure). `ca_tbl_full`'s five-worker A(25 m) was 0.24 in BEN even on its tracking seeds, so A(25 m) can stay low for reasons other than the lock (the subjects' filters).

## Result

(appended after the run, whatever it says)
