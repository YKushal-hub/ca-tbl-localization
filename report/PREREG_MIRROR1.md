# MIRROR-1 — pre-registration (committed before the first run)

**Why.** DD 79 (`--acquireMirrorTest`) passed its development rule with benefit in v10 (seeds 1069-1092; DEV_PLAN_741). v10 was the second
development round of the v9 design, so its result is not a confirmation. MIRROR-1 tests the same design, unchanged, on fresh seeds and on every
REALISTIC-14 emergency cell, not only the three cells it was developed on.

**Binary and design.** Frozen binary from this commit (SHA-256 manifest checked before every run; stamp `dirty 0`). Behaviour is that of 63e562c81
(v10): this commit adds source-row comments, the sources check, this file and the two scripts only. REALISTIC-14's nine emergency cells and flags,
unchanged (ROAD1, ROAD3, CLUS3, RAND3, ROAD3F4, CREW10, CREW15, ROAD3MUL, CLUS3MUL), five designs per run. Seeds 3101-3140, never used. Each
cell and seed runs twice: flag absent (off) and `--acquireMirrorTest=true` (on). 720 runs, plus 18 identity runs on seed 3101 (the 807f55b26
simulator, and the new one with the flag written false), 738 in all. `scripts/mirror1_run.sh`, `scripts/mirror1_analyse.py`, committed with this
file. Expected about 11 h at 8 parallel runs (REALISTIC-14: 180 runs in 2 h 47 min) and about 14 GB (REALISTIC-14: 3.5 GB for 180 runs).

**Seen before registering.** The development rounds v4-v10 (seeds 949-1092 and 2313; ROAD3, ROAD3F4, CREW10 only) and REALISTIC-14 in full.
The analysis script was tested on v10's runs before this commit. It reproduces v10's lock counts and seed counts. On those runs, P2 below would
have **failed** for 2.4 GHz only at ROAD3: +219 s upper bound, from seed 1082, where a correct reflection was followed by no searcher arriving
(+2520 s). The rule was not changed after seeing this. P2 can fail on one such seed per cell.

## Rule (fixed now; numbers in docs/SOURCES_COLLAPSE.md row MIR-RULE)

Judged designs: ours (`ca_tbl_full`), the flat threshold (`fixed_threshold`), 2.4 GHz only (`static_2p4`). ROAD-type cells: ROAD1, ROAD3,
ROAD3F4, CREW10, CREW15, ROAD3MUL. In these, the searchers' camp lies on the line x = −4000 m. CLUS3, CLUS3MUL and RAND3 camp elsewhere, so
there the camp-line lock is not defined and those cells are judged for harm only.

**Definitions:**
- **Locked at 300 s:** error > 200 m, and the estimate is within 100 m of the truth reflected across x = −4000 m.
- **Time to reach:** a searcher within 10 m of the worker (`realistic_analyse.emergency`); never = 4200 s.
- **Intervals:** paired 95 % bootstrap over seeds (`camp_spec_analyse.ci`).

**Checks that void the campaign (no verdict if either fails):**
- **I (identity).** Seed 3101, every cell: the 807f55b26 simulator and the new one, with the flag absent and with it false, give identical output
  files (all hashed before pruning; run.log and run_id.txt excepted).
- **R (reachability).** Ours tests at least one window in every ROAD-type cell, and every on run logs its DD79 line for all five designs.

**Predictions (judged designs):**
- **P1 (locks).** Each judged design, ROAD-type cells pooled: fewer runs locked at 300 s with the test on than off, or none in either.
- **P2 (no harm per cell).** Each judged design, every one of the nine cells: the paired mean of on − off time to reach has a 95 % upper bound
  below +120 s (REALISTIC-6's margin).
- **P3 (no harm per seed).** Each judged design, all cells pooled: seeds worse by more than 120 s are no more than seeds better by more than 120 s.
- **B (benefit).** Ours, ROAD-type cells pooled (240 paired runs): the paired mean of on − off time to reach has a 95 % upper bound below 0.

**Verdict:**
- **PASS WITH BENEFIT:** I, R, P1, P2, P3 and B hold.
- **PASS, NO HARM ONLY:** I, R, P1, P2 and P3 hold; B fails.
- **FAIL:** otherwise.

**Reported, no prediction:**
- Reflections of correct tracks (error under 50 m just before the reflection), over all five designs. The design bounds them at 0.001 per
  policy-run if its chi-square approximation holds (row MIR-SPEND), i.e. at most 1.8 expected in 1800 policy-runs.
- Runs with error > 200 m at 300 s, per cell.
- The test's counters (tested, reflected, skipped by C2', voided by C3, blocked by C4).
- 868 MHz only and Poucet fusion, on − off.
- Ours against the threshold and against 2.4 GHz only, off and on.

**Not covered.** Collapse cells, the quiet shift (no searchers), the guarded-skip cells, DD 79 combined with other off-by-default switches, and
any paired comparison with REALISTIC-14 (other seeds).

**Abort / completeness.** Every one of the 738 runs exits 0 under one clean build stamp; no cell or seed is dropped or chosen. A run that fails
is re-run unchanged (the script resumes against its manifest). If C: falls below 1000 MB free the script stops, and it resumes after space is
freed. DD 79 enters the preset only if the owner decides after this result. A Result section is appended here after the run, whatever it says.

## Result (appended after the run, 2026-11-29)

**Run.** Launched 2026-11-28T19:50:16Z from 82eab7acb (stamp `dirty 0`), done 2026-11-29T03:25:27Z (7 h 35 min). All 738 runs exited 0, one
build stamp, no run re-run, no stop for disk. Output in `~/catbl_work/campaigns/mirror1` (14 GB; manifest `build.sha256` SHA-256 de910056...).
Full analysis output copied unchanged to `report/MIRROR1_RESULT.md` (SHA-256 5b72d74f..., written by `scripts/mirror1_analyse.py` at this
commit's parent).

**Verdict: PASS WITH BENEFIT.**

- **I holds.** In all nine cells, seed 3101: the 807f55b26 simulator, the new one with the flag absent, and the new one with it false give
  identical output files (274-524 files per cell).
- **R holds.** Ours tests 952-2358 windows per cell; no DD79 line missing.
- **P1 holds.** Locked at 300 s, ROAD-type cells pooled, off -> on: ours 7 -> 0, threshold 6 -> 1, 2.4 GHz only 17 -> 2.
- **P2 holds.** Largest 95 % upper bound of on - off time to reach over the 27 judged cell-design pairs: +1 s (2.4 GHz only, CREW10). Cells
  where the test never changed a run (CLUS3, ROAD3MUL, CLUS3MUL for the judged designs) give +0 [+0, +0].
- **P3 holds.** Seeds worse / better by more than 120 s: ours 0 / 8, threshold 0 / 9, 2.4 GHz only 0 / 21.
- **B holds.** Ours, ROAD-type cells pooled, 240 paired runs: -92.9 s [-162.4, -34.4].

**Reported, no prediction:**
- **Reflections of correct tracks.** 71 of 1800 policy-runs reflected at least once. 2 of them reflected a correct track (off error under 50 m
  at the first trace difference): ROAD1 s3115 2.4 GHz only (45 -> 9 m; time to reach 1678 -> 1542 s) and RAND3 s3137 Poucet (4 -> 4 m;
  2150 -> 1488 s). The design bound is at most 1.80 expected. 2 is above that number, but a Poisson count with mean 1.80 is 2 or more with
  probability 0.54, so this is not evidence against the bound. Neither of the two slowed the searchers.
- **Late reflections that did not help.** In some runs ours reflected late (t > 3800 s) on a track already wrong by about 1 km, and no searcher
  arrived either way, e.g. ROAD3 s3126 (5 reflections, 1010 -> 453 m, 4200 -> 4200 s) and ROAD1/ROAD3/CREW10 s3101.
- **Error > 200 m at 300 s.** Unchanged where the cause is not the camp-line mirror: ROAD1 2 -> 2 for ours, RAND3 2 -> 2, 868 MHz only in
  every cell.
- **868 MHz only.** The test never changed a run (+0 in every cell). **Poucet fusion.** Never later; CREW10 -234 s [-518, -10].
- **Ours against the threshold.** ROAD3F4 moves from -4 s [-14, +6] off to +74 s [-12, +236] on: the threshold gains more from the test than
  ours does in that cell. Not a judged comparison.

**Not changed by this result.** The switch stays off by default. Whether it enters the preset is the owner's decision. The "Not covered" list
above still applies.
