# REG-B result: two-phase endgame (B_cur), W8 vs FT, seeds 3281-3300, keys 1-50

- **Pre-registration:** `report/PREREG_REG_B_TWO_PHASE_ENDGAME.md`, commit 3a1d65292 (branch work/2026-12-13-two-phase). Rules R0/R1/R2 and the headline were fixed there before any run.
- **Binary:** `/home/kushal/catbl_work/pilot_J/bin/ns3.47-ca_tbl_causal_sim-optimized`, sha256 2c2926099253e5d18313f8fe307ff0ca6add6a52f368fb96a6e7889284c6473f (stamped dirty, see the prereg). Analysis script `scripts/reg_b/anR.py`, sha256 1fbf8c9b13fc898a464fc533a194defcba2e9e6a8f57da0cb1bdf4d7e666b925 (identical to the copy that produced the output below).
- **Run window:** 2026-12-14 13:45 IST to about 20:20 IST, 2000 of 2000 runs, all rc 0. The run paused about 2 h (about 15:35-17:30 IST) while the host slept; the runs are deterministic and independent, so the pause has no effect on the results. The second (resumable) launch pass was a no-op: no failed run, no missing key.
- **Headline (as pre-registered): R1 (mdA_s >= -0.0025) holds on all 20 seeds, together with mdE_s < 0 on all 20 seeds.** R2 also 20 of 20. **R0 (strict, mdA_s >= 0) holds on only 10 of 20 seeds**; most R0 failures are -0.0001 or round to -0.0000. The claim is therefore "cheaper on every seed, accuracy within 0.0025 of FT on every seed", not "more accurate on every seed".
- **Seed 3298** (SE 0.0023): one key (31, key-level dA5 +0.1153, about 415 cycles in W8's favour) lifts its mean to +0.0024; without it the seed mean is +0.0001 (median key difference 0.0000). It is a positive lottery key and does not affect any rule. No negative lottery key of the seed-9067 kind occurred: the worst seed is 3291 (mdA_s -0.00089, no single key dominates, mean without its largest key -0.00082).

Output of `anR.py` (`/home/kushal/catbl_work/reg_B/anR.out`), unedited:

## anR.py output: REG-B result: B_cur, W8 vs FT, seeds 3281-3300, keys 1..50, jitter 3 m

Runs present: W8 1000, FT 1000; expected 1000 each. Missing keys: 0.

## Per seed

| seed | keys used | mdE_s (J) | mdA_s | SE(mdA_s) | energy | R0 | R1 | R2 |
|---|---|---|---|---|---|---|---|---|
| 3281 | 50 | -1.502 | +0.0001 | 0.0001 | pass | pass | pass | pass |
| 3282 | 50 | -1.787 | -0.0000 | 0.0002 | pass | FAIL | pass | pass |
| 3283 | 50 | -1.525 | +0.0001 | 0.0001 | pass | pass | pass | pass |
| 3284 | 50 | -1.325 | +0.0003 | 0.0002 | pass | pass | pass | pass |
| 3285 | 50 | -1.546 | +0.0001 | 0.0001 | pass | pass | pass | pass |
| 3286 | 50 | -1.480 | +0.0001 | 0.0001 | pass | pass | pass | pass |
| 3287 | 50 | -1.221 | +0.0003 | 0.0002 | pass | pass | pass | pass |
| 3288 | 50 | -1.060 | +0.0023 | 0.0003 | pass | pass | pass | pass |
| 3289 | 50 | -1.474 | -0.0001 | 0.0001 | pass | FAIL | pass | pass |
| 3290 | 50 | -1.673 | -0.0001 | 0.0002 | pass | FAIL | pass | pass |
| 3291 | 50 | -1.676 | -0.0009 | 0.0003 | pass | FAIL | pass | pass |
| 3292 | 50 | -1.728 | -0.0001 | 0.0004 | pass | FAIL | pass | pass |
| 3293 | 50 | -1.506 | -0.0001 | 0.0001 | pass | FAIL | pass | pass |
| 3294 | 50 | -1.524 | -0.0001 | 0.0001 | pass | FAIL | pass | pass |
| 3295 | 50 | -1.240 | -0.0000 | 0.0000 | pass | FAIL | pass | pass |
| 3296 | 50 | -1.151 | -0.0001 | 0.0001 | pass | FAIL | pass | pass |
| 3297 | 50 | -1.682 | +0.0000 | 0.0001 | pass | pass | pass | pass |
| 3298 | 50 | -1.287 | +0.0024 | 0.0023 | pass | pass | pass | pass |
| 3299 | 50 | -1.439 | -0.0001 | 0.0000 | pass | FAIL | pass | pass |
| 3300 | 50 | -1.234 | +0.0003 | 0.0001 | pass | pass | pass | pass |

## Pass counts

| rule | seeds passing accuracy | seeds passing accuracy AND energy | all 20 pass (with energy rule) |
|---|---|---|---|
| R0 strict (mdA_s >= 0) | 10 of 20 | 10 of 20 | no |
| R1 (mdA_s >= -0.0025) | 20 of 20 | 20 of 20 | YES |
| R2 (mdA_s >= -0.005) | 20 of 20 | 20 of 20 | YES |

Energy rule (mdE_s < 0): 20 of 20 seeds; max mdE_s -1.060 J.
Worst seed mdA_s: seed 3291, mdA_s -0.00089 (margin to -0.0025: +0.00161; to -0.005: +0.00411).

## Headline (fixed in the preregistration)

**Strictest rule passed on all 20 seeds together with the energy rule: R1 (mdA_s >= -0.0025).**

Descriptive: grand mean dA5 +0.0002 [-0.0001, +0.0006], dE -1.453 J [-1.540, -1.365] (bootstrap over seeds B=10000, rng 20261004).


## Reproduced with a clean build (2026-12-15)

The registered binary was stamped dirty (`pilot_J/bin`, sha256 2c292609..., "build source e3b80d710 dirty 4"; TP-1 was committed afterwards as ae50bac48). A sample was re-run from a clean build of the branch (the one that carries TP-1 and TP-2, flags off where not given).

- **Binary:** sha256 9f6efda8aeea083ddba930a8dbc12b55db08d83a41637d3909dc7c7d3b05eef6, `run_id.txt` "build source bf6e12ca5 dirty 0".
- **Pairs (4 runs, the registered command lines of `scripts/reg_b/runone.py`, 1800 s):** B_cur seed 3281 key 1 and seed 3290 key 17, W8 and FT each.
- **Result: every trace, `subject_summary.csv` and `arm_summary.csv` is byte-identical to the registered tars in all 4 runs;** `rc` 0. `run.log` differs only on line 1 (spec-profile NOTE counts 142/7 against 144/5) because of the two provenance flags `--stampBuildCommit --stampBinaryHash`, which change `run_id.txt` only (same finding as REG-C, where a re-run without the flags matched exactly). `wall` was not compared.
- This is a sample of 4 of the 2000 registered runs. It shows the code added after the pilot_J build (TP-2, RS-2, DV-1, diagnostics, all off here) leaves the W8 outputs unchanged.
