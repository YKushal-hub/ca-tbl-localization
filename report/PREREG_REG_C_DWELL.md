# REG-C: two-phase with the exit-dwell rule (W14), B_cur primary and A_cur secondary -- pre-registration (to be committed before the first run; nothing has been launched)

**Hypotheses.**
1. **B_cur (primary).** On B_cur (`--boxHalf=750 --finderMode=1` plus the common flags below), CA-TBL variant W14 (`ca_tbl_full` with ZEROGAIN, KeepLift, ReachSigma, EscOnly, `--twoPhaseFlatUntilLock=true` and the TP-2 dwell rule `--twoPhaseLockLevelM2=3 --twoPhaseReentryM2=6 --twoPhaseExitDwell=10`; no DV-1, no uwbFutility, no reseed, no shadow flags) beats `fixed_threshold` (FT) on EVERY one of 20 registered seeds: lower subject energy, and 25 m accuracy not worse than FT's (within the tolerance of the rule that is met, see the headline).
2. **A_cur (secondary): exact tie.** On A_cur (the 5 km specProfile configuration, no extra geometry flags) W14 IS FT: for every one of the 200 (seed, key) pairs the run's E and A5 equal FT's exactly, and the per-cycle traces are identical in every shared column.

**A_cur does NOT meet the "cheaper on every seed" goal. The A_cur claim is parity by construction, not an energy saving.** W14 on A_cur never leaves phase 1 on tag 0, so it reproduces FT bit for bit and saves nothing; every attempt to save energy on top of that on A_cur lost accuracy (ANALYSIS_REPORT.md section 7e, "5 km (A_cur): why flat plus CA cannot beat flat on every seed"; `pilot_Q/reportQ2.md`, `diag_A/reportQ.md`, `diag_A/reportR.md`, `diag_A/reportS7.md`). The A_cur arm is registered only to show that the dwell rule makes CA harmless at 5 km, and it is judged only on identity.

**Why the dwell rule was added.** REG-B (W8 against FT on B_cur, seeds 3281-3300, K=50) met R1 and R2 on all 20 seeds with the energy rule, but the strict rule R0 on only 10 of 20 (report/REG_B_RESULT.md). Strict failures are lottery: a tag-0 phase-1 exit re-rolls the run. The dwell rule (leave phase 1 only after 10 consecutive counted cycles at trace P <= 3, re-enter above 6) removes almost all exits that matter, and the dev data below show the per-key spread collapsing.

## Design

- **Seeds** 3301-3320 (20). **Jitter keys** 1-10 per seed at `--worldJitterM=3` (`--worldJitterKey=k`). **Arms** W14 and FT, each on every (seed, key), in each of two configurations: 20 x 10 x 2 = 400 runs per configuration, **800 runs in all**, 1800 s each. The key shifts the start positions of the five workers (+-3 m per axis), identically in both arms (WJ-1).
- **Common flags (CC)**: `--specProfile=true --sparseRangeGeometry=true --peerSplitCi=true --sharedDuty868=true --dutyReport868=true --duration=1800 --trace=true --reportAirtime=true --acquireMirrorTest=true`.
- **B_cur flags (GB)**: `--boxHalf=750 --finderMode=1`. **A_cur**: no GB flags.
- **V (both arms)**: `--benefitArm=ca_tbl --benefitLambda=100 --benefitSkip868=true --lostModeInflate=false --benefitZeroGainCheapest=true`.
- **W14 arm** (`--arms=ca_tbl_full`) adds: `--benefitSkipKeepLift=true --benefitReachSigma=true --benefitReachSigmaEscOnly=true --twoPhaseFlatUntilLock=true --twoPhaseLockLevelM2=3 --twoPhaseReentryM2=6 --twoPhaseExitDwell=10`. **FT arm**: `--arms=fixed_threshold` and no extra flags. The command is the one in `scripts/reg_c/runone.py` (`CC`, `V`, `W7`, `W8`, `W14`, `GB`), the same strings as pilot Q's `runone3.py` that produced the dev evidence; only paths and the variant list differ.
- Both arms in both configurations use the same binary (below).
- Per run, the launcher extracts a compact row, packs the per-cycle files (trace_*, subjtrace_*, subject_summary.csv, arm_summary.csv, run.log, rc, wall) into a per-run tar.gz and deletes the raw directory. Rows: `reg_C/rows/`, tars: `reg_C/tars/`, named `<cfg>_<variant>_s<seed>_k<key>`.
- **Launch plan (not started):** `scripts/reg_c/launch.sh` runs both configurations, B_cur first and then A_cur, 6 runs in parallel, `nohup`, resumable; expected about 1.5 h.

## Estimators

- **A5** of a run = the pooled share of cycles with `errM <= 25 m` over the five workers (tag 0 trace and subject traces 2-5). **E** of a run = the mean `totalJ` over `subject_summary.csv` rows with `subjectId` 1-5 of the arm. Identical to REG-B.
- Per seed s: **mdA_s = mean over keys of A5(W14) minus mean over keys of A5(FT)**; **mdE_s = mean over keys of E(W14) minus mean over keys of E(FT)** (paired by key).

## Rules

### B_cur (primary)
- **Energy rule:** mdE_s < 0 on all 20 seeds.
- **Accuracy rules** (plain floating-point comparison on mdA_s, no epsilon): **R0 strict** mdA_s >= 0; **R1** mdA_s >= -0.0025; **R2** mdA_s >= -0.005. Nested; one run evaluates all three.
- **Headline (fixed now, before any run):** the strictest of R0, R1, R2 that ALL 20 seeds pass, together with the energy rule on all 20 seeds. If none of them is passed on all 20 seeds (or the energy rule fails on any seed), **the registered B_cur goal FAILS**, and it is reported as such. The headline is not changed after the data are seen, and no other tolerance is considered.
- **Always reported:** the pass counts of all three rules (alone and with the energy rule), the per-seed table, the worst seed's mdA_s, and the worst mdE_s (the largest, i.e. the smallest saving). Grand means and bootstrap CIs (over seeds, B=10000, rng 20261004) and key-level statistics are descriptive only.

### A_cur (secondary): exact tie
- The claim holds **only if all 200 (seed, key) pairs match**: E(W14) == E(FT) and A5(W14) == A5(FT) exactly (float `==` on the compact-row values), AND the per-cycle traces (tag 0 `trace_*` and the four `subjtrace_*`, 720 cycles each, from the per-run tars) are identical in every column the two arms share, the arm-name column excepted. One differing pair, one missing pair, or one rc != 0 that survives the rerun **fails the claim**. If it fails, the first differing cycle and column of each differing pair are reported.
- A_cur has no energy or accuracy goal and no per-seed rule. It is stated again that it does not meet "cheaper on every seed".

### Failed runs (rc != 0), both configurations
The identical command is rerun ONCE (by running `launch.sh` a second time; it is resumable and skips finished runs). If a (seed, key) still fails in either arm, that key is MISSING. In B_cur **any seed with a missing key FAILS every accuracy rule and the energy rule** (it cannot satisfy the headline). In A_cur a missing pair fails the exact-tie claim. No other reruns, no replacement keys and no extra keys under any circumstances. Missing keys are listed in the result.

## Development evidence (dev seeds 9116-9125, K=10, pilot Q `W14 dwell only`, section of `pilot_Q/reportQ2.md`; none of it is registered)

All 200 dev runs (W14, both configurations) rc 0, with the binary registered here. FT rows are pilot Q's (FT unchanged; see Provenance).
- **B_cur:** dE -1.300 J [-1.413, -1.183] (REG-B -1.453, pilot P -1.349); cheaper on 10 of 10 seeds, worst seed 9116 mdE_s -1.012 J. Grand mean dA5 +0.00001. **R0, R1 and R2 each 10 of 10 (with the energy rule).** dA5 exactly 0 on 99 of 100 keys; the single non-zero key is seed 9119 key 7 at +0.00083; key-level SD of dA5 0.00008 (REG-B W8: strict 10 of 20 with lottery keys up to +0.115). TP-1 exits per run: tag 0 mean 1.17, all five nodes 6.06; phase-1 share 20.8%.
- **A_cur:** all 100 keys identical to FT: dA5 = 0 and dE = 0 exactly on 100 of 100, and the per-cycle comparison of every shared column of all five nodes finds 0 differing keys (`pilot_Q/cmpW14.py`). Zero tag-0 exits in all 100 runs; phase-1 share 100%.
- **Risk, not a projection:** R0 on all 20 registered seeds is not assured. It fails on any seed where W14 loses a single net 25 m cycle over the 10 keys. In the dev data 99 of 100 keys were exactly 0 and the one other was positive, so no dev seed fails R0, but 10 dev seeds do not bound the rate of a rare negative key. R1 and R2 have 0.0025 and 0.005 of room.
- Dev analysis dry run of the registered script `anC.py` on pilot Q's W14 and FT rows and tars (seeds 9116-9125) reproduces the numbers above: B_cur dE -1.300 J, worst mdE_s -1.0122 J (seed 9116), R0, R1, R2 10 of 10 with energy, dA5 exactly 0 on 99 of 100 keys, key SD 0.00008; A_cur 100 of 100 pairs with E, A5 and every trace column identical.

## Provenance

- **Binary:** `/home/kushal/catbl_work/pilot_Q/bin2/ns3.47-ca_tbl_causal_sim-optimized`, run with `LD_LIBRARY_PATH=/home/kushal/catbl_work/pilot_Q/bin2/lib`; **sha256 22e026ea3713a7b3cbc1a2077b73ae3f644bfe2eb9f4836a2179cb2ffe8a722d**. Built from local commit 02365a92c of `catbl-2phase`, branch work/2026-12-13-two-phase. It is used unchanged; it is not rebuilt. It produced all W14 dev evidence (pilot Q's `runone3.py` uses this binary).
- **Stamp (disclosed): the binary is stamped dirty.** The runtime `run_id.txt` of its runs says "build source d02650250 dirty 3" (HEAD at build time was the TP-2/DV-1 commit d02650250 with 3 modified tracked files, the DV-1 gentler-skip edits) and "source unknown dirty 0 profile optimized". Those edits were committed afterwards as **02365a92c**. The W14 mechanism (TP-1, TP-2) is in d02650250 and unchanged by 02365a92c; DV-1 is not used here. The sha256 of the binary is exact; the commit label is approximate (built from d02650250 + the uncommitted 02365a92c diff, no clean rebuild).
- **Flags-off identity with the REG-B binary** (`pilot_J/bin`, sha256 2c292609..., used for REG-B): 60 s runs, seed 9056, key 1, A_cur and B_cur, FT and W8 flags: every output file byte-identical (`diff -rq`, `run_id.txt` and `run.log` excluded; `run.log` identical after normalising the output path) for the four combinations (`diag_A/sv/<cfg>-<FT|W8>-ref` against `-off`). The W14 flags themselves are on only in the W14 arm and were never compared with the REG-B binary; they are the new mechanism under test.
- **FT in the dev evidence:** pilot Q's FT rows came from the d02650250 build (`pilot_Q/bin`, sha256 ffe74ba7...) and W14 from this binary; FT output of the two builds is identical with flags off (A_cur W14 equal to FT in every column confirms it end to end). In REG-C both arms use this one binary.
- **Scripts** (committed with this file under `scripts/reg_c/`; copies run from `/home/kushal/catbl_work/reg_C/`, kushal-owned): `runone.py` sha256 c312903d658fb53545514101d249941588bf4315e9b90c890a9ad073a1649343; `launch.sh` sha256 66161bf079305d62d5395a20f99e7e6004135c47ee74f7fb8e6046aa1ae868ee; **analysis script `anC.py` sha256 7bd1afe43b5ade942779a79cdfcd38cb95c5b22f6782f0b2d093b2b338139c04**. `anC.py` is `scripts/reg_b/anR.py` extended to two configurations, with the worst mdE_s and key-level statistics added and the exact-tie trace check of `pilot_Q/cmpW14.py` added for A_cur.
- **Fresh seeds:** 3301-3320 appear in no run, directory name, archive listing, prereg, runner or campaign under `/home/kushal/catbl_work` (campaigns, every pilot incl. pilot Q, reg_B, the tar listings under `archive/`), the report and scripts directories of the repository, or any `results/` under `/home/kushal/ns/*` (checked before this commit; the only text hit is this registration's own seed range). REG-B used 3281-3300; the registered campaigns used 3199-3280. No seeds had to be skipped.
- **Jitter keys are distinct worlds** (as REG-B): `worldJitterKey` enters only the seed of a `std::mt19937_64` through an odd multiplier, no modulo, so keys 1-10 give ten distinct worlds.
- **Not touched:** `results/`, `run_id.txt` files, `campaigns/`. Nothing is pushed or merged.
