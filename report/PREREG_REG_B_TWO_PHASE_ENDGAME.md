# REG-B: two-phase endgame (B_cur) -- pre-registration (to be committed before the first run; nothing has been launched)

**Hypothesis.** On the endgame configuration B_cur (`--boxHalf=750 --finderMode=1` plus the common CC flags below), CA-TBL variant W8 (`ca_tbl_full` with ZEROGAIN, KeepLift, ReachSigma, EscOnly and `--twoPhaseFlatUntilLock=true`; no reseed) beats `fixed_threshold` (FT) on EVERY one of 20 registered seeds: lower subject energy, and 25 m accuracy not worse than FT's (within the tolerance of the rule that is met, see the headline).

**Scope.** B_cur only. A_cur (5 km) is OUT OF SCOPE for this registration: W8 does not save energy there (pilot J: dE -0.035 J, 6 of 20 dev seeds), so it does not meet the goal; no A_cur runs are made in this registration. Nothing about A_cur is claimed.

## Design

- **Seeds** 3281-3300 (20). **Jitter keys** 1-50 per seed at `--worldJitterM=3` (`--worldJitterKey=k`). **Arms** W8 and FT, each on every (seed, key): 20 x 50 x 2 = **2000 runs**, 1800 s each. The key shifts the start positions of the five workers (+-3 m per axis), identically in both arms (WJ-1).
- **Common flags (CC)**: `--specProfile=true --sparseRangeGeometry=true --peerSplitCi=true --sharedDuty868=true --dutyReport868=true --duration=1800 --trace=true --reportAirtime=true --acquireMirrorTest=true`.
- **B_cur flags**: `--boxHalf=750 --finderMode=1`.
- **V (both arms)**: `--benefitArm=ca_tbl --benefitLambda=100 --benefitSkip868=true --lostModeInflate=false --benefitZeroGainCheapest=true`.
- **W8 arm** (`--arms=ca_tbl_full`) adds: `--benefitSkipKeepLift=true --benefitReachSigma=true --benefitReachSigmaEscOnly=true --twoPhaseFlatUntilLock=true`. **FT arm**: `--arms=fixed_threshold` and no extra flags. The command is the one in `scripts/reg_b/runone.py` (`CC`, `V`, `W7`, `W8`, `GB`), unchanged from the dev pilots except the seed and key lists; there is no `--caFilterReseed` (RS-2 is not part of W8).
- Per run, the launcher extracts a compact row, packs the per-cycle files (trace_*, subjtrace_*, subject_summary.csv, arm_summary.csv, run.log, rc, wall) into a per-run tar.gz and deletes the raw directory. Rows: `reg_B/rows/`, tars: `reg_B/tars/`.

## Estimators

- **A5** of a run = the pooled share of cycles with `errM <= 25 m` over the five workers (tag 0 trace and subject traces 2-5). **E** of a run = the mean `totalJ` over `subject_summary.csv` rows with `subjectId` 1-5 of the arm.
- Per seed s: **mdA_s = mean over keys of A5(W8) minus mean over keys of A5(FT)**; **mdE_s = mean over keys of E(W8) minus mean over keys of E(FT)** (paired by key).

## Rules

- **Energy rule (every claim):** mdE_s < 0 on all 20 seeds.
- **Accuracy rules** (plain floating-point comparison on mdA_s, no epsilon): **R0 strict** mdA_s >= 0; **R1** mdA_s >= -0.0025; **R2** mdA_s >= -0.005. The rules are nested: passing R0 implies R1 implies R2; one run evaluates all three.
- **Headline (fixed now, before any run):** the strictest of R0, R1, R2 that ALL 20 seeds pass, together with the energy rule on all 20 seeds. If none of them is passed on all 20 seeds (or the energy rule fails on any seed), **the registered goal FAILS**, and it is reported as such. The headline is not changed after the data are seen, and no other tolerance is considered.
- **Always reported:** the pass counts of all three rules (and with the energy rule), the per-seed table, and the worst seed's mdA_s. The grand means and bootstrap CIs (over seeds, B=10000, rng 20261004) are descriptive only.
- **Failed runs (rc != 0):** the identical command is rerun ONCE (by running `launch.sh` a second time; it is resumable and skips finished runs). If a (seed, key) still fails in either arm, that key is MISSING, and **any seed with a missing key FAILS every accuracy rule** (and cannot satisfy the headline). No other reruns, no replacement keys and no extra keys under any circumstances. Missing keys are listed in the result.

## Development evidence (dev seeds only; none of it is registered)

- Pilots J (seeds 9056-9075) and P (seeds 9096-9115), B_cur, W8 vs FT, K=10 keys, same binary and flags. Pooled 40 seeds: grand mean dA5 -0.0002 (CI [-0.0006, +0.0001]), dE -1.383 J (CI [-1.456, -1.305]); mdE_s < 0 on 40 of 40 seeds (worst -0.778 J). Strict (R0): 19 of 40. **R1 and R2: 39 of 40 each; the single failure is seed 9067** (mdA_s -0.0066), caused by one key (key 2, key-level dA5 -0.0764, about 275 cycles of 3600); without that key it would be +0.0011. No dev seed lies between -0.005 and -0.0025, so dev data cannot separate R1 from R2. Pilot P alone: R1, R2 20 of 20 (worst seed 9105, -0.0013), R0 9 of 20.
- **Projection (a model, not a measurement; assumes the registered seeds are draws like the dev seeds):** P(all 20 seeds pass at K=50): resampling 50 keys from the pooled 400 dev key-level dA5 values gives **0.87 at R1 and 1.00 at R2** (R0: 0.00). Resampling 50 keys within each seed's own 10 keys, which over-weights the single lottery key, gives 0.58 at R1 and 0.71 at R2. The two methods bracket the answer; the P(all 20) is essentially the probability that no lottery key of the 9067 kind occurs, with heavy dependence on how rare such a key is. None of this changes the rules above.

## Provenance

- **Binary:** `/home/kushal/catbl_work/pilot_J/bin/ns3.47-ca_tbl_causal_sim-optimized`, run with `LD_LIBRARY_PATH=/home/kushal/catbl_work/pilot_J/bin/lib`; **sha256 2c2926099253e5d18313f8fe307ff0ca6add6a52f368fb96a6e7889284c6473f**. It produced all the dev evidence (pilots J and P) and is used unchanged; it is not rebuilt.
- **Stamp (disclosed): the binary is stamped dirty.** `bin/build.sha256` records "build source e3b80d710 dirty 4" (HEAD at build time was the merge e3b80d710 with 4 uncommitted modified files, the TP-1 feature), and the runtime `run_id.txt` of every run says "source unknown dirty 0 profile optimized". The TP-1 feature was committed afterwards as **ae50bac48** (feature commit) on branch `work/2026-12-13-two-phase`; the later commits 0bd70162f and 86fc5dcc8 (RS-2 `--caFilterReseed`, off by default and not used here) are not in this binary. That the binary equals the committed ae50bac48 source is supported by the flag-off byte-identity checks against later builds (60 s, seed 3199, three arms: only `run_id.txt` differs), but it is not proven by a clean rebuild.
- **Scripts** (committed with this file under `scripts/reg_b/`, copies of those run from `/home/kushal/catbl_work/reg_B/`): `runone.py` sha256 adb555d333b4626eb1b0d394cbd8e2206ed4ac932428dc0f36160f6052a18178; `launch.sh` sha256 560345aba82a8795bd6fb4fcc45a0c3a751053d12b9dafb335fee3e2e638f6af; **analysis script `anR.py` sha256 1fbf8c9b13fc898a464fc533a194defcba2e9e6a8f57da0cb1bdf4d7e666b925**. `runone.py`/`launch.sh` differ from the pilot P versions only in the output directory, the seed range (3281-3300) and the key range (1-50); a dry run of `anR.py` on pilot P's rows reproduces pilot P (dA5 -0.0000, dE -1.349, R0 9 of 20, R1 and R2 20 of 20).
- **Fresh seeds:** 3281-3300 appear in no run, directory name, archive listing, prereg, runner or campaign under `/home/kushal/catbl_work` (campaigns, every pilot, the tar listings under `archive/`) or any `results/` under `/home/kushal/ns/*` (checked before this commit). The registered campaigns used 3199-3280.
- **Jitter keys are distinct worlds:** `worldJitterKey` enters only the seed of a `std::mt19937_64` as `seed*0x9E3779B97F4A7C15 + key*0xD1B54A32D192ED03 + 0x57A1 (+ worker*0x632BE59BD9B4E019)` (uint64 arithmetic, an odd multiplier, so distinct keys give distinct seeds); no modulo and no small-range hash, so there is no wrap at 50. Checked: dev seed 9096, B_cur W8, 120 s, keys 1, 11, 50 and 51 give four different trace files (sha256 all different) and different first-cycle positions.
- **Not touched:** `results/`, `run_id.txt` files, `campaigns/`. Nothing is pushed or merged.
