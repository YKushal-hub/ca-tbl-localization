# REG-C result: W14 (W8 + TP-2 dwell rule) vs FT, B_cur primary and A_cur secondary, seeds 3301-3320, keys 1-10

Pre-registration: `report/PREREG_REG_C_DWELL.md`, commit fb8988642 (scripts under `scripts/reg_c/`; `anC.py` in `reg_C/` is byte-identical to the committed copy, checked with `cmp`).
Binary: `pilot_Q/bin2/ns3.47-ca_tbl_causal_sim-optimized`, sha256 22e026ea3713a7b3cbc1a2077b73ae3f644bfe2eb9f4836a2179cb2ffe8a722d (stamped "build source d02650250 dirty 3", as disclosed in the prereg), used for both arms.
Runs: 800 of 800 (B_cur 400, A_cur 400), all rc 0, no missing key. Window 2026-12-14 23:31 IST (first tar) to 2026-12-15 10:44 IST (last tar). The second `launch.sh` pass (the registered one-time rerun) was a no-op: `launch.log` is 0 bytes and the row count stayed 800.

**Headline, as pre-registered: B_cur R1 (mdA_s >= -0.0025) holds on all 20 seeds, together with mdE_s < 0 on all 20 seeds. R2 20 of 20. Strict R0 16 of 20. A_cur exact tie HOLDS on 200 of 200 pairs.**

The R0 failures are a handful of 25 m cycles. Each key has 5 workers x 720 cycles = 3600 cycles, so a seed's 10 keys are 36,000 cycles. Net cycles at 25 m, W14 minus FT, over the seed:
- seed 3301: mdA_s -0.00008 = -3 cycles of 36,000 (key 1 -5, key 5 +2);
- seed 3304: -0.00011 = -4 cycles (key 1 -1, key 2 +5, key 5 -9, key 7 +1);
- seed 3307: -0.00003 = -1 cycle (key 6 -1);
- seed 3314: -0.00003 = -1 cycle (key 9 -1).
All other keys of these seeds are exactly 0. The margin of the worst seed (3304) to the R1 line is +0.0024. The headline was fixed in advance as the strictest of R0, R1, R2 passed on all seeds, which is R1; R0 is reported, not claimed. The claim this supports is "cheaper on every seed and within 0.0025 of FT on every seed (strict on 16 of 20)", NOT "never less accurate than FT".
Other non-zero keys are positive (seed 3309 +20 cycles, seed 3319 +10, 3308 +4, 3302 +1). Worst seed energy saving: seed 3319, mdE_s -0.915 J.

A_cur does not meet "cheaper on every seed": W14 is FT bit for bit there (parity by construction, ANALYSIS_REPORT.md sections 7e and 7f).

## anC.py output (unedited, `reg_C/anC.out`)

# REG-C result, B_cur (primary): W14 vs FT, seeds 3301-3320, keys 1..10, jitter 3 m

Runs present: W14 200, FT 200; expected 200 each. Missing keys: 0.

## Per seed

| seed | keys used | mdE_s (J) | mdA_s | SE(mdA_s) | energy | R0 | R1 | R2 |
|---|---|---|---|---|---|---|---|---|
| 3301 | 10 | -1.048 | -0.00008 | 0.00016 | pass | FAIL | pass | pass |
| 3302 | 10 | -1.139 | +0.00003 | 0.00003 | pass | pass | pass | pass |
| 3303 | 10 | -1.087 | +0.00000 | 0.00000 | pass | pass | pass | pass |
| 3304 | 10 | -1.261 | -0.00011 | 0.00030 | pass | FAIL | pass | pass |
| 3305 | 10 | -1.706 | +0.00000 | 0.00000 | pass | pass | pass | pass |
| 3306 | 10 | -1.328 | +0.00000 | 0.00000 | pass | pass | pass | pass |
| 3307 | 10 | -1.512 | -0.00003 | 0.00003 | pass | FAIL | pass | pass |
| 3308 | 10 | -1.458 | +0.00011 | 0.00008 | pass | pass | pass | pass |
| 3309 | 10 | -1.720 | +0.00056 | 0.00041 | pass | pass | pass | pass |
| 3310 | 10 | -1.499 | +0.00000 | 0.00000 | pass | pass | pass | pass |
| 3311 | 10 | -1.598 | +0.00000 | 0.00000 | pass | pass | pass | pass |
| 3312 | 10 | -1.077 | +0.00000 | 0.00000 | pass | pass | pass | pass |
| 3313 | 10 | -0.955 | +0.00000 | 0.00000 | pass | pass | pass | pass |
| 3314 | 10 | -1.150 | -0.00003 | 0.00003 | pass | FAIL | pass | pass |
| 3315 | 10 | -1.297 | +0.00000 | 0.00000 | pass | pass | pass | pass |
| 3316 | 10 | -1.679 | +0.00000 | 0.00000 | pass | pass | pass | pass |
| 3317 | 10 | -1.547 | +0.00000 | 0.00000 | pass | pass | pass | pass |
| 3318 | 10 | -0.975 | +0.00000 | 0.00000 | pass | pass | pass | pass |
| 3319 | 10 | -0.915 | +0.00028 | 0.00028 | pass | pass | pass | pass |
| 3320 | 10 | -1.070 | +0.00000 | 0.00000 | pass | pass | pass | pass |

## Pass counts

| rule | seeds passing accuracy | seeds passing accuracy AND energy | all seeds pass (with energy rule) |
|---|---|---|---|
| R0 strict (mdA_s >= 0) | 16 of 20 | 16 of 20 | no |
| R1 (mdA_s >= -0.0025) | 20 of 20 | 20 of 20 | YES |
| R2 (mdA_s >= -0.005) | 20 of 20 | 20 of 20 | YES |

Energy rule (mdE_s < 0): 20 of 20 seeds. Worst mdE_s (largest): seed 3319, -0.9151 J.
Worst seed mdA_s: seed 3304, mdA_s -0.000111 (margin to -0.0025: +0.002389; to -0.005: +0.004889).

## Headline B_cur (fixed in the preregistration)

**Strictest rule passed on all 20 seeds together with the energy rule: R1 (mdA_s >= -0.0025).**

Descriptive: grand mean dA5 +0.00004 [-0.00001, +0.00011], dE -1.301 J [-1.416, -1.191] (bootstrap over seeds, B=10000, rng 20261004).
Key level (200 keys): dA5 exactly 0 on 186; key SD of dA5 0.00043; largest |dA5| 0.00389; dE range [-1.950, -0.596] J, SD 0.300 J.

# REG-C result, A_cur (secondary): exact tie of W14 with FT, seeds 3301-3320, keys 1..10

A_cur does NOT meet the "cheaper on every seed" goal: the claim is parity by construction (ANALYSIS_REPORT section 7e).

Pairs expected 200; missing 0; E exactly equal 200; A5 exactly equal 200; per-cycle traces identical in every shared column (5 nodes) 200.

**A_cur exact-tie claim (200 of 200 pairs identical): HOLDS.**

## Reproduced with a clean build (2026-12-15)

The registered binary was stamped dirty (`pilot_Q/bin2`, sha256 22e026ea..., "build source d02650250 dirty 3"; the TP-2 code was committed afterwards). RULES section 4.5 needs `dirty 0`, so a sample was re-run from a clean build of the branch.

- **Binary:** `build/scratch/ns3.47-ca_tbl_causal_sim-optimized`, sha256 9f6efda8aeea083ddba930a8dbc12b55db08d83a41637d3909dc7c7d3b05eef6, `run_id.txt` "build source bf6e12ca5 dirty 0" (`git status` clean before and after; commit bf6e12ca5 is the HEAD of `work/2026-12-13-two-phase` at that time). This sha differs from the registered one because the build stamp is compiled in; the outputs below show it is the same simulation.
- **Pairs (16 runs, the registered command lines of `scripts/reg_c/runone.py`, 1800 s):** B_cur seeds 3301 key 1, 3304 key 5, 3314 key 7, 3320 key 10; A_cur seeds 3309 key 2, 3304 key 5 (the key with the -9 cycle), 3314 key 4, 3320 key 9; W14 and FT each.
- **Result: every trace (`trace_*`, `subjtrace_*`), `subject_summary.csv` and `arm_summary.csv` is byte-identical to the registered tars in all 16 runs;** `rc` was 0. `run.log` is identical after normalising the output path, except line 1 (the spec-profile NOTE), which counts "142 settings set, 7 given explicitly" instead of "144, 5": the two extra command-line flags, `--stampBuildCommit` and `--stampBinaryHash`, are spec-profile settings that now count as given. They change `run_id.txt` only (RULES section 2). A re-run of the B_cur seed 3304 key 5 pair without the two flags gave an identical `run.log` as well. `wall` was not compared.
- Scripts and outputs (not in the repo): `report/records/catbl_two_phase/run_repro.py`, `report/records/catbl_two_phase/repro.out` (copies; originals under `/home/kushal/catbl_work/repro/`, with the run directories `work/` not copied).
- This is a sample of 16 of the 800 registered runs, not a re-run of the campaign. The registered numbers above stand; this section only lifts the dirty-build objection for the sampled runs.
