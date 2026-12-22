# DATASETS_SUMMARY: inventory of /home/kushal/catbl_work

Written 2026-12-13 (IST). Sizes are apparent bytes from `du -sb` (GiB = bytes / 2^30); `du -sh` shows slightly different figures. The disk has 791 GB free, so deletion is housekeeping, not an emergency. Nothing was deleted by this exercise. `campaigns/` and `pilot_M2/` were only read (listings, `run_id.txt`, `rc` counts, and the registered campaign cells through `goal_report.cell`); nothing was written there.

Worktrees (code): `/home/kushal/ns/catbl-lost` (branch work/2026-12-11-lostmode, up to 637d9351a) and `/home/kushal/ns/catbl-2phase` (branch work/2026-12-13-two-phase: e3b80d710 merge of main ba8dc20de, ae50bac48 twoPhaseFlatUntilLock, 0bd70162f caFilterReseed). Nothing is pushed. Commit ids below come from the task brief, the reports and the run files (`run_id.txt`, `RUN.md`); I did not run git.

## 1. Inventory

Status vocabulary: REGISTERED-KEEP, IN USE, DELETE-AFTER-EXTRACTION, LOST, DEV-KEEP, OPTIONAL.

| Path | Size (bytes) | Purpose | Seeds / runs | Binary (sha256) and source stamp | Variant flags | Analysed by | Status |
|---|---|---|---|---|---|---|---|
| `campaigns/ben_catbl_2026-12-11` | 8,231,530,829 | BEN-CATBL registered campaign; cells A_cur, B_cur, A_pin, B_pin | 3201-3220; 20 seeds x 4 cells, 3 arms per dir | aa4f5d27... (build stamp 017b2ca4e dirty 3; `RUN.md`: freeze at source 18a25b298, resume at 8677424fc, done 2026-12-11 08:47 UTC) | CA-TBL vs FT vs static_2p4; flags in `RUN.md`/prereg | No analysis text file in catbl_work (see section 3, item 4). Analyser: `catbl-lost/scripts/ben_catbl_analyse.py` | REGISTERED-KEEP |
| `campaigns/lost_catbl_2026-12-11` | 2,641,903,610 | LOST-CATBL: lost-mode detector `--lostModeInflate` off/on | 3221-3240; cells A_cur_off/on, B_cur_off/on | 5f4fec75... (build stamp e2cc76315 clean; registered source b6ab531a8) | `--lostModeInflate` off vs on | `lost_analysis.txt` | REGISTERED-KEEP |
| `campaigns/mirror_catbl_2026-12-11` | 2,635,932,303 | MIRROR-CATBL: `--acquireMirrorTest` in the current preset | 3241-3260; cells A_cur_off/on, B_cur_off/on (off = primary) | 5f4fec75..., the same binary as LOST (build stamp e2cc76315; registered source d5bc7e45f) | `--acquireMirrorTest=true`; `--lostModeInflate` off (primary) / on | `mirror_analysis.txt` | REGISTERED-KEEP |
| `campaigns/zerogain_catbl_2026-12-11` | 2,604,859,978 | ZEROGAIN-CATBL: `--benefitZeroGainCheapest` on/off | 3261-3280; cells A_cur_on/off, B_cur_on/off | 571c2b0d... (build stamp d5bc7e45f dirty 3; registered source d7d18bb43) | `--benefitZeroGainCheapest` on (primary) / off | `zerogain_strict.txt` (INVALID: analyser carried the wrong hash 5f4fec75...) and `zerogain_corrected.txt` (TRADES) | REGISTERED-KEEP |
| `pilot_G` | 10,124,275,378 (`out` 10,058,867,140; `bin` 62,436,632; `keep` ~1.5 MB) | Dev pilot G: W7 vs FT, K=10 jitter keys. H and I are analyses of the same runs | Headline seeds 9036-9055 (20 seeds x 10 keys x 2 arms x 2 cfgs = 800 runs). **860 runs in total**: 60 more are B_cur floorLog reruns of seeds 9022, 9028, 9029 (K=10, W7 and FT; `--floorLog=true` on the W7 command) that reportG section 5 and reportH 2b use. All 860 rc 0 | 46266597... Build stamp in `run_id.txt`: 7441b222f dirty 4 ("source unknown" in the runner stamp). reportG says "build of commit 637d9351a" (see section 3, item 5) | W7 = ZEROGAIN + `--benefitSkipKeepLift` + `--benefitReachSigma` + `--benefitReachSigmaEscOnly`; common flags `--specProfile --sparseRangeGeometry --peerSplitCi --sharedDuty868 --dutyReport868 --duration=1800 --trace --reportAirtime --acquireMirrorTest --lostModeInflate=false --benefitArm=ca_tbl --benefitLambda=100 --benefitSkip868 --benefitZeroGainCheapest --worldJitterM=3 --worldJitterKey=1..10`; B_cur adds `--boxHalf=750 --finderMode=1`; FT arm = `--arms=fixed_threshold` without the W7 flags | reportG.md (anG.py), reportH.md (anH.py, anH2.py), reportI.md (anI.py); also reused by reportK, reportL, reportM | Data: DELETE-AFTER-EXTRACTION (see caveats in section 2). Compact table and reports: kept |
| `pilot_J` | 9,504,413,148 (`out` 9,223,005,685; `bin` 62,430,633; `sanity` ~136 MB; `id`+`id2` ~9.3 MB; `anM.pkl` 69,604,959) | Dev pilot J: W8 vs FT. K, L, M are further analyses of its data (and G's) | Seeds 9056-9075 (800 runs, all rc 0). Directories are `out/<cfg>/<W8|FT>/s<seed>/k<key>/` as expected. Sanity: seeds 9001-9003, K=1 (reportS). `id`, `id2`: 60 s byte-identity checks on seed 3199 and a seed-9076 run | 2c292609... (`build.sha256` and `bin_sha256.txt`). Build stamp in `run_id.txt`: e3b80d710 dirty 4. reportJ says "build of local commit ae50bac48" (see section 3, item 5) | W8 = W7 flags + `--twoPhaseFlatUntilLock=true`; same CC/V and jitter flags as G | reportJ.md (anJ.py), reportK.md (anK.py), reportL.md (anL*.py), reportM.md (anM.py, anM2.py), sanity/reportS.md (anS.py) | Data: DELETE-AFTER-EXTRACTION. Compact table and reports: kept |
| `pilot_M2` | 5,837,195,141 (growing) | Pilot M2: W9 vs FT, W9 = W8 + `--caFilterReseed=true` (CA arms only) | Seeds 9076-9095, K=10, 800 runs; 435 `rc` files present at 23:13 IST on 2026-12-13 | 735237f5... (`bin/build.sha256`; identical to the current `catbl-2phase/build/scratch` binary, built 22:32 IST). Build stamp in `run_id.txt`: ae50bac48 dirty 4 | W9 flags as W8 plus `--caFilterReseed` | `pilot_M2/anJ.py` (in use; header text is stale, see section 3, item 6) | IN USE (do not touch) |
| `lostwFTdn2` | 464,297,393 | Phase A dev material for the LOST prereg (`A`: nisLog traces of the CA arm on seeds 3201/3202/3203/3204/3206/3209/3214; `B`: seeds 3199/3200/3201, three arms, `--lostModeInflate` false/true; `Z`: A_cur and B_cur on 3199/3200 with `--benefitZeroGainCheapest` false/true; `ident*` byte-identity checks). Scripts: ana.py, ana2.py, run*.sh, ident*.sh | A: 7 seeds, one arm; B: 3 seeds x 2 flag values, 3 arms; Z: 2 cfgs x 2 seeds x 2 flag values, 3 arms | Built from `catbl-lost` worktree `build/scratch` at run time; sha not recorded | `--arms=ca_tbl_full` (A) / three arms (B, Z); `--nisLog` (A); `--lostModeInflate` false/true (B); `--benefitZeroGainCheapest` false/true (Z) | No report in catbl_work records its results; `ana.py`/`ana2.py` read it | DEV-KEEP unless the owner confirms it is not needed (OPTIONAL delete). Scripts copied to `keep_misc/` |
| `toyKKrYtS`, `toyV7bp0M`, `toytM6RnS`, `toyvjNxuL` | 17,991,526 / 22,430,949 / 22,430,949 / 22,430,529 | Analyser self-test fixtures: synthetic campaigns named beats / trades / invalid / notbeat (and d3fail in three of them); each `.out` is headed "SELFTEST on toy data: not a campaign result" | Toy seeds 3241-3248 | Toy ("Source commit(s): deadbeef") | n/a | `.out` files beside each toy | DELETE-AFTER-EXTRACTION (regenerable by running the analyser self-test; one sample `.out` copied to `keep_misc/`) |
| `devscreen_dir`, `devscreen2_dir`, `devscreen3_dir` | 20 bytes each | Not empty directories: 20-byte FILES, each holding a `/tmp/tmp.*` path (tmp.91v0X3IyvQ, tmp.cMI7Ih4FY3, tmp.OARR2lK830). The targets are gone. Only surviving trace of where screens C-F lived | | | | | LOST target; the pointer files are harmless (keep or delete) |
| Screens C-F (seeds 9011-9035) | n/a | Earlier dev screens: W0-W7 single-run screen and jitter study D | 9011-9035 | not recorded | W0-W7 variants | Nothing on disk. Headline numbers survive only in the task brief | LOST (wiped from /tmp by a reboot) |
| `lost_analysis.txt`, `mirror_analysis.txt`, `zerogain_strict.txt`, `zerogain_corrected.txt` | 4,227 / 4,931 / 5,943 / 5,813 | Registered analysis outputs | | | | | REGISTERED-KEEP (root-owned) |
| `build5.log`, `build6.log`, `build7.log`; `*_launch.log`, `*_launch.pid` | few KB | Build and launch logs (build logs are root-owned; launch logs are empty) | | | | | OPTIONAL, trivial |
| `keep_misc` (new) | 23,815 | Scripts copied from `lostwFTdn2`, one toy sample `.out` | | | | | KEEP |
| `pilot_G/keep`, `pilot_J/keep` (new) | 1,462,855 / ~2.5 MB | Reports, scripts, cmds, launch logs, binary sha, `compact_runs.csv`, verification output (J also: identity-check logs and sha manifests) | | | | | KEEP |

## 2. Recommended deletion list

Never includes `campaigns/` or `pilot_M2/`. Everything in tier A can go once the owner accepts the caveats under it. Sizes are apparent bytes.

**Tier A: raw runs whose compact table and reports are already extracted**

| Path | Bytes | MiB |
|---|---|---|
| `pilot_G/out` | 10,058,867,140 | 9,592.9 |
| `pilot_J/out` | 9,223,005,685 | 8,795.7 |
| `pilot_J/sanity/A_cur` | 47,607,495 | 45.4 |
| `pilot_J/sanity/B_cur` | 88,274,682 | 84.2 |
| `pilot_J/id` | 3,268,337 | 3.1 |
| `pilot_J/id2` | 5,987,082 | 5.7 |
| `pilot_J/anM.pkl` | 69,604,959 | 66.4 |
| Tier A total | 19,496,615,380 | 18.16 GiB |

**Tier B: not extracted by this exercise, owner decision**

| Path | Bytes | Note |
|---|---|---|
| `toyKKrYtS`, `toyV7bp0M`, `toytM6RnS`, `toyvjNxuL` | 85,283,953 total | Self-test fixtures; safe |
| `lostwFTdn2` | 464,297,393 | Dev material; its scripts are in `keep_misc/`, but its results are recorded in no report. Delete only if the owner does not need them |
| Tier B total | 549,581,346 | |

**Keep**: `pilot_G/bin` (62,436,632) and `pilot_J/bin` (62,430,633). The only built copy of the ae50bac48-era binary used in pilot J is `pilot_J/bin`; the `catbl-2phase` worktree build was overwritten at 22:32 IST by the pilot M2 binary, and nothing is pushed. Deleting these two (125 MB) would make G and J unreproducible without rebuilding from sources that carry uncommitted ("dirty 4") changes at build time.

Caveats to read next to the sizes:

1. **What the compact CSV does and does not preserve.** `compact_runs.csv` (one row per run) reproduces the headline numbers of reportG and reportJ (section 3 of this file and `keep/compact_verify_output.txt`). It does NOT hold per-cycle data (errM, activeTier, traceSigma, nAnchors, floorState), the 60 floorlog files, `events_*`, or `run.log` bodies. reportH, I, K, L, M, S and reportG section 5 need those. Their numbers survive in the reports as text, but none of those analyses can be re-run after `out/` is deleted. If re-running them matters, first archive the per-cycle files: `trace_*`, `subjtrace_*`, `subject_summary.csv`, `arm_summary.csv`, `run.log`, `floorlog_*` come to about 495 MB (pilot_G) and 456 MB (pilot_J) uncompressed, most likely 100 MB or less compressed. I did not do this (not asked); it is the one thing I would do before deleting.
2. **`pilot_J/anM.pkl`** is the cache `anM2.py` loads; deleting it together with `out/` makes reportM section 1b/2 non-rerunnable (it is derived from `out/`).
3. **`pilot_J/id`, `id2`**: the sha256 manifests and logs are in `pilot_J/keep/identity_checks/`; the byte-identity verdicts themselves are not stored in any file, only the hashes, so a comparison can still be redone from the manifests.
4. **pilot_G contains 3 extra seeds** (9022, 9028, 9029) in B_cur. The compact CSV has their rows (860 rows) but no floorlog columns.

## 3. Mismatches and unresolved points found while building this inventory

1. **Campaign table.** All eight verdict numbers in the brief match the analysis files (details in `ANALYSIS_REPORT.md` section 1). ZEROGAIN's strict file is INVALID with binary hash 5f4fec75...; the corrected file uses 571c2b0d... and gives TRADES with dA -0.027 [-0.063, 0.007]. No mismatch.
2. **BEN verdict not file-verifiable.** No BEN analysis output exists under catbl_work. I recomputed BEN from the raw cells (read-only, `goal_report.cell`, E = mean totalJ of subject rows 1-5): A_cur dE +0.155, dA5 -0.0066; B_cur dE -3.112, dA5 +0.0003. These match the brief's +0.16 and -3.11, but the "DOES NOT BEAT" verdict itself rests on the brief only. `PREREG_BEN_CATBL.md` exists in `catbl-lost/report/`; I found no BEN result file there.
3. **Provenance stamps.** BEN's `RUN.md` records a freeze at 18a25b298 and a resume at 8677424fc, under one binary. LOST and MIRROR share binary 5f4fec75 (both stamped e2cc76315), so their registered source commits (b6ab531a8, d5bc7e45f) are not what the binary was built from. The ZEROGAIN binary is stamped d5bc7e45f with 3 dirty files while its registered source is d7d18bb43. That is consistent with the zerogain strict analyser having used 5f4fec75 by mistake.
4. **Dev vs registered seeds.** `lostwFTdn2/A` ran on seeds 3201-3214, which are BEN's registered seeds (3201-3220); `B` also ran seed 3201; `Z` used 3199/3200, as did the `pilot_J/id` identity runs.
5. **Pilot binaries are not tied to a clean commit.** `run_id.txt` in pilot_G says "source unknown" with build stamp 7441b222f dirty 4; reportG says "build of commit 637d9351a". pilot_J's stamp is e3b80d710 dirty 4; reportJ says "local commit ae50bac48". pilot_M2's stamp is ae50bac48 dirty 4 (the reseed code, committed later as 0bd70162f per the brief). The sha256 values are exact; the commit labels in the reports were not verifiable from the run files and "dirty 4" means uncommitted changes were present at build time.
6. **pilot_M2/anJ.py header** (read only, not edited) still states "binary ... commit ae50bac48 ... sha256 2c292609..." and copies pilot J's text, but `pilot_M2/bin` is 735237f5.... The M2 report header will name the wrong binary unless that line is corrected.
7. **devscreen*_dir are not empty directories** (see inventory).
8. **Screens C-F numbers** (13/20, 6-11/20, sd 0.095, outcomes uncorrelated across keys) appear in no file. reportG note 4 quotes the earlier jitter-test noise as "sd about 0.002". The pilots measure within-seed sd of dA5 of 0.080 (G A_cur), 0.082 (J A_cur), 0.0030 (G B_cur) and 0.0058 (J B_cur). The brief's 0.095 against reportG's 0.002 cannot be reconciled (probably different configs); it is unresolved. Note also that J's B_cur within-seed sd (0.0058) is almost twice G's (0.0030), unexplained.
9. **Unit note on reportK.** reportK summary item 3 says "measured dE -1.51 J" for pilot_G A_cur. That is the per-run sum over five workers, i.e. 5 x reportG's per-worker mean (-0.301 J); its own section 2 table totals -1.506. It is a units difference, not a conflict, but easy to misread: -1.52 J is also reportG's B_cur mean.
10. **reportK section 0** documents that the sanity hand-back prose swapped A_cur and B_cur; reportS.md itself is unaffected. The run logs give A_cur W8 in phase 1 for 94-100 % of node-cycles and B_cur for 5-8 %; the CSV reproduces the pilot-wide 95.96 % and 5.73 %.

## 4. Checks on the compact tables

All from the CSV alone (`compact_verify.py`, output in `keep/compact_verify_output.txt`), 4-decimal comparison to the report text:

| Pilot | Config | Quantity | CSV | Report | Result |
|---|---|---|---|---|---|
| G (20 seeds) | A_cur | dA5 | -0.0097 (-0.009658) | -0.0097 | match |
| G | A_cur | dE (J) | -0.3013 (-0.301324) | -0.3013 | match |
| G | A_cur | wins | 6 | 6 of 20 | match |
| G | B_cur | dA5 | -0.0010 (-0.000979) | -0.0010 | match |
| G | B_cur | dE (J) | -1.5214 (-1.521373) | -1.5214 | match |
| G | B_cur | wins | 9 | 9 of 20 | match |
| J (20 seeds) | A_cur | dA5 | -0.0002 (-0.000238) | -0.0002 | match |
| J | A_cur | dE (J) | -0.0350 (-0.035037) | -0.0350 | match |
| J | A_cur | wins | 6 | 6 of 20 | match |
| J | B_cur | dA5 | -0.0004 (-0.000396) | -0.0004 | match |
| J | B_cur | dE (J) | -1.4162 (-1.416161) | -1.4162 | match |
| J | B_cur | wins | 10 | 10 of 20 | match |

Further cross-checks: A5 and E in the CSV agree with `goal_report.cell()` on 40 random runs per pilot (max abs difference 4.4e-10); TP-1 totals from the CSV (A_cur 250049 of 260587 = 95.96 %, 223 U->false; tag 0 82035 of 92573; B_cur 5.73 %) match reportK 1b; pilot_G wall means for runs finished after 18:17 IST (A_cur W7 24.2 s, FT 26.4 s, n=126 each) match reportG's 24 and 26. The statement "B_cur dE negative on all seeds" holds for G (20 of 20, largest seed mean -1.090 J) and J (20 of 20, largest -0.778 J); in A_cur it holds for 19 of 20 (G) and 11 of 20 (J).

## Deletion record (2026-12-13, ~23:28 IST)

Deleted after checking the compact CSVs against reportG and reportJ (all headline numbers match to 4 decimals; see `pilot_G/keep/compact_verify_output.txt` and `pilot_J/keep/compact_verify_output.txt`). Total about 19 GB:
- `pilot_G/out` (raw runs, 860)
- `pilot_J/out` (raw runs, 800)
- `pilot_J/sanity/A_cur`, `pilot_J/sanity/B_cur` (`reportS.md` kept)
- `pilot_J/id`, `pilot_J/id2` (identity-check logs and sha manifests kept in `pilot_J/keep/identity_checks/`)
- `pilot_J/anM.pkl` (can be regenerated from the archive)
- `toyKKrYtS`, `toyV7bp0M`, `toytM6RnS`, `toyvjNxuL` (analyser self-test fixtures)
- `lostwFTdn2` (archived first)
- the `devscreen*_dir` pointer files (they pointed to /tmp folders the reboot had already wiped)

Archived first in `archive/`. Reports H, I, K, L, M and S can be rerun from these:
- `pilot_G_percycle.tar.gz` (160 MB, 8,660 files): traces, subject traces, summaries, run logs, floor logs, rc and wall time
- `pilot_J_percycle.tar.gz` (148 MB, 8,000 files): the same set
- `lostwFTdn2.tar.gz` (75 MB): the whole folder

Kept unchanged:
- `campaigns/` (registered evidence)
- `pilot_M2/` (in use)
- `pilot_G/bin` and `pilot_J/bin` (the only built copies of those binaries)

## Deletion record (2026-12-14, ~00:35 IST): pilot_M2

Deleted `pilot_M2/out` (raw runs, 800, all rc 0, about 9.2 GB) after two checks passed:
- `pilot_M2/compact_runs.csv` (800 rows, built with `pilot_G/compact_build.py`) reproduces reportM2.md to 4 decimals: A_cur dA5 -0.0901, dE -0.0162, 0 of 20 wins; B_cur dA5 -0.2318, dE -0.3798, 0 of 20 wins. The independent `compact_verify.py` (CSV only) agrees (`pilot_M2/keep/compact_build_output.txt`, `compact_verify_output.txt`).
- `archive/pilot_M2_percycle.tar.gz` (150 MB, 8,000 files: trace_*, subjtrace_*, subject_summary.csv, arm_summary.csv, run.log, rc, wall): `gzip -t` passes and its member list is identical to the 8,000-file list taken from `out/` before deletion (`pilot_M2/keep/archive_filelist.txt`). Not archived (regenerable only by rerunning): nlos_links, subjnlos_links, airtime, arb, entries and the other per-run csv files, and `out/` run dirs' remaining files (50,400 files in all).

Also deleted: `pilot_N2/chk` (six 1800 s debug runs of the corrected W9, B_cur and A_cur seeds 9076-9078, K=1) and `pilot_N2/id` (60 s byte-identity runs) after extracting their results into `pilot_M2/keep/checkN.md` and `pilot_M2/keep/identity_checks/`. `pilot_M2/dbg` (gz per-fix logs of the first W9 debug runs, 280 KB) is kept in `pilot_M2/keep/dbg`.

Kept in `pilot_M2/keep/`: reports (reportM2, reportN), scripts (anJ, anN*, anC, jobs, launch.sh, id.sh, chk.sh), cmds, launch log, compact CSV, verification output, binary sha256 (the 0bd70162f build, 735237f5...), the corrected build's check outputs. `pilot_M2/bin` (the only built copy of the 0bd70162f binary) kept. The corrected build is the commit 86fc5dcc8 on work/2026-12-13-two-phase (local only).

## Record (2026-12-14, IST): pilot_P and reg_B

- `pilot_P/` (71 MB): dev pilot P, W8 vs FT, B_cur, seeds 9096-9115, K=10, 400 runs, all rc 0. Per-run `tars/` (400 tar.gz of the per-cycle files), `rows/` and `compact_runs.csv`, `reportP.md`, `anP.py`, `runone.py`, `launch.sh`. Raw run directories were deleted per run after the compact row and the tar were verified (checked against `goal_report.cell` on run 1). Binary: `pilot_J/bin` (sha 2c292609...).
- `reg_B/` (about 350 MB): the registered endgame test REG-B, W8 vs FT, B_cur, seeds 3281-3300, keys 1-50, 2000 runs, all rc 0 (prereg commit 3a1d65292, result commit 14faf1f1c in catbl-2phase). Contents: `rows/` (2000 compact rows), `tars/` (2000 per-run tar.gz, 347 MB, the per-cycle files: trace_*, subjtrace_*, subject_summary.csv, arm_summary.csv, run.log, rc, wall), `anR.out` (the analysis output), `anR.py`, `runone.py`, `launch.sh`, `jobs.txt`, `launch.log` (0 bytes), `nohup.out`, `launch.done`. The empty `work/` subdirectories were removed (rmdir only). Status: REGISTERED-KEEP (registered evidence; do not delete).

## Record (2026-12-14, IST): pilot_Q, diag_A, S7, W14

Code, all local in `/home/kushal/ns/catbl-2phase`, nothing pushed, all flags default off and byte-identical to the REG-B binary with flags off (60 s A_cur and B_cur, FT and W8 flags):
- 33e4d5013: `--shadowFloorVeto` (log-only `shadowveto_*.csv`).
- d02650250: TP-2 (`--twoPhaseLockLevelM2`, `--twoPhaseReentryM2`, `--twoPhaseExitDwell`) and DV-1 `--subjDeadPollVeto`.
- 02365a92c: `--subjDeadPollVetoAfterFix`, `--subjDeadPollVetoProbeEvery`.
- ac7a0828f: `--shadowFinderContact` (log-only `shadowfinder_*.csv`).

Datasets:
- `pilot_Q/` (313 MiB after cleanup): dev pilot Q, seeds 9116-9125, K = 10. 800 runs, all rc 0: FT, W10 (A_cur and B_cur), W11 and W12 (A_cur only), W14 (A_cur and B_cur; the 200 W14 runs are the dwell-only test, 2026-12-14). `rows/` (800 compact rows), `tars/` (800 per-run per-cycle tar.gz, KEEP: everything else rebuilds from them), `reportQ2.md` (all pilot sections incl. gentler DV-1, W13 test, "W14 dwell only"), `an_W1*.md`, `analysis.md`, scripts `runone.py`, `runone2.py`, `runone3.py`, `launch*.sh`, `anQ*.py`, `anDiv*.py`, `cmpW14.py`. Binaries: `bin/` (d02650250 build, sha256 ffe74ba7...) and `bin2/` (02365a92c build, sha256 22e026ea3713a7b3cbc1a2077b73ae3f644bfe2eb9f4836a2179cb2ffe8a722d, used for W11, W12, W14). `w13test/` (52 MB) is the six W13 raw runs (not in tars; kept because W13 has no tar).
- `diag_A/` (208 MiB after cleanup): reportQ.md, reportR.md, reportS7.md and scripts. `S7/` (90 MB: `bin/` with the ac7a0828f build sha256 248aec61..., `runs/` 30 A_cur FT 1800 s runs with `shadowfinder_*.csv`, traces and summaries, analysis scripts). `R/` (42 MB, FT runs with subject energy buckets), `full/` (66 MB, six 1800 s shadowveto runs), `sv/` (60 s byte-identity runs).
- Removed (rebuildable): `pilot_Q/work` (scratch run dirs, all already in tars), `pilot_Q/tp2only` (three TP-2-only raw runs, superseded by the 100 A_cur W14 tars), `diag_A/dwell_cache.pkl` (45 MB cache; rebuild with `a_dwell.py` after extracting `archive/pilot_J_percycle.tar.gz` to `diag_A/x2/out`).

## Record (2026-12-15, IST): reg_C

- `reg_C/` (141 MiB, 148,077,459 bytes): the registered dwell-rule test REG-C, W14 vs FT, seeds 3301-3320, keys 1-10, B_cur and A_cur, 800 runs, all rc 0 (prereg commit fb8988642, result commit 4e3f2706d in catbl-2phase). Contents: `rows/` (800 compact rows), `tars/` (800 per-run per-cycle tar.gz), `anC.py`, `anC.out`, `anC.stdout`, `runone.py`, `launch.sh`, `launch.log` (0 bytes), `jobs.txt`, `dryrun.md` (anC.py on pilot_Q), freshness-check output. Binary: `pilot_Q/bin2` (sha256 22e026ea3713a7b3cbc1a2077b73ae3f644bfe2eb9f4836a2179cb2ffe8a722d; do not delete while REG-C may be rerun). Status: REGISTERED-KEEP. The empty `work/` tree was removed with rmdir only.
