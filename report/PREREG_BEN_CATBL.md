# BEN-CATBL — pre-registration (committed before the first cell; amended once, before any cell, see "Amendment 1")

**Question.** Does CA-TBL with the covariance-based predicted-benefit rule (TII-1, `--benefitArm=ca_tbl`, DD 82) beat the flat variance threshold?

**Why.** `report/CATBL_VS_FLAT_DIAGNOSIS.md` §4-5 (physt worktree, not in this branch): in the preset CA-TBL's score is a threshold on trace(P) at the flat arm's own values, and the one
rule that beat the flat threshold in three registered campaigns (PARETO-1/2/3, on the `fixed_threshold` arm) decides on expected benefit per joule. DD 82 lets that rule drive `ca_tbl_full`.
This campaign asks the question the DD left open ("any claim that the benefit rule helps or hurts `ca_tbl_full` needs a registered campaign").

## Design

One run per (configuration, seed). Every run is `--arms=ca_tbl_full,fixed_threshold,static_2p4` plus PARETO-3's common flags (with or without its deployment pin, below) plus the benefit rule on the CA-TBL arm.
The verdict rests on the **current-preset** configurations A_cur and B_cur. The pinned configurations replicate PARETO-3's deployment, which the current preset no longer runs (DD 27 moved the deployment to three gateways on a line, a trailhead camp and searchers on lost contact); they are reported with the same statistics and are NOT part of the verdict.

| item | value |
|---|---|
| common flags (PARETO-3, `scripts/pareto3_run.sh`) KEPT on every cell | `--specProfile=true --sparseRangeGeometry=true --peerSplitCi=true --sharedDuty868=true --dutyReport868=true --duration=1800 --trace=true --reportAirtime=true` |
| PARETO-3's deployment pin `PIN_PRE_DD27`, DROPPED from the primary configurations, kept on the secondary ones | `--nGateways=12 --gwLayout=legacy --gwRidge=false --baseCampFrac=0 --nFinders=12 --searchLaunchOnLoss=0` (all six flags of the group) |
| treatment | `--arms=ca_tbl_full,fixed_threshold,static_2p4 --benefitArm=ca_tbl --benefitLambda=100 --benefitSkip868=true` |
| **A_cur** (primary) | the kept common flags, current preset deployment, 5 km full site |
| **B_cur** (primary) | A_cur + `--boxHalf=750 --finderMode=1` (endgame) |
| A_pin (secondary) | the kept common flags + `PIN_PRE_DD27` (exactly PARETO-3's A) |
| B_pin (secondary) | A_pin + `--boxHalf=750 --finderMode=1` (exactly PARETO-3's B) |
| duration | 1800 s simulated per run |
| seeds | **3201-3220** (20) |
| cells | 4 configurations x 20 seeds = **80 invocations** (240 arm-runs); directories `<A_cur|B_cur|A_pin|B_pin>/s<seed>` |
| λ | 100 m²/J, one value, chosen now. No `--benefitSkip868Min3`, no TII-2/TII-3 option. |
| runner / analysis | `scripts/ben_catbl_run.sh`, `scripts/ben_catbl_analyse.py`, committed with this file and not edited after the first cell |

Arms share one invocation, so with `--benefitArm=ca_tbl` the `fixed_threshold` arm is the plain flat variance threshold (T = 12 m² from the preset); G198 V2 showed its `arm_summary.csv` row byte-identical to a run
without the benefit flags. `static_2p4` is untouched by the benefit flags (the policy hands the lambda only to the selected arm).

**Seeds are fresh.** The highest seed in any `report/PREREG_*.md` or registered runner (all worktrees under `/home/kushal/ns/`, all `PREREG_*.md` and `scripts/*.{sh,py}`, plus a search of every commit's
`report/ docs/ scripts/`) is **3140**, in `report/PREREG_MIRROR1.md` (seeds 3101-3140; also `scripts/mirror1_run.sh`). 3201-3220 are above it; 3141-3200 are left unused. No run directory under any
worktree or `catbl-work` has a seed above 2320. (Search population: the above files; development seeds quoted only in prose elsewhere are not covered by a pattern search and none above 3140 was seen.)

**Frozen binary.** `build/scratch/ns3.47-ca_tbl_causal_sim-optimized`, SHA-256 `aa4f5d2762ea9b03a7530f4c66ea1710460553fee2270607ccb83b17b4ab08c9`, copied with `build/lib` to
`/home/kushal/catbl_work/campaigns/ben_catbl_2026-12-11/bin/`; `build.sha256` is the SHA-256 manifest of the binary and every `lib/*.so`. The runner refuses a source binary or a manifest that is not the registered
hash, and verifies the manifest before every cell. Campaign outputs live there, outside the repository, and are not committed.

**Metrics.** From each run's own traces and summaries (`scripts/goal_report.py`, `scripts/ben_catbl_analyse.py`):
- **A(25 m), five-worker:** share of all decision cycles of tag 0 and the four subjects (720 cycles each at 2.5 s, 3600 per run) with position error `errM` <= 25 m, pooled; cycles without a fix count by the held estimate.
  Denominator: every cycle of the five workers, per run.
- **E:** five-worker mean subject energy in J, the mean of `totalJ` over `subject_summary.csv` rows of the arm (subjects 1-5, subject 1 = tag 0), per run.
- Secondary, same source: tag-0 CEP95 (`cep95M` in `arm_summary.csv`), mean CEP95 of the four other workers, seconds to tag 0's first cycle with `errM` <= 25 m (NaN if never; a paired difference uses only seeds
  where both arms reach it, n printed), `tFirstFixS`, and the TII-1 line's counts.

## Registered primary comparison

Paired by seed, `ca_tbl_full` minus `fixed_threshold`, **per configuration** (all four), mean and 95 % bootstrap interval: **E** (J) and **A(25 m)** (five-worker). Bootstrap = `camp_spec_analyse.ci` as in
PARETO-3's analysis: B = 10 000 resamples of the 20 paired differences, 2.5 % and 97.5 % quantiles of the resampled means, numpy `default_rng(20261004)`. One difference from PARETO-3: the generator is
re-seeded to 20261004 before every interval (PARETO-3 let one stream run on, so its intervals depended on print order). n = 20 per configuration; a configuration with fewer usable seeds makes the campaign INVALID.

### Win rule (verbatim; the margin -0.010 and λ = 100 may not be changed after any cell)

> CA-TBL BEATS the flat threshold iff, in EVERY registered configuration, the upper bound of the energy difference CI is below 0 AND the lower bound of the A(25 m) difference CI is above −0.010. If energy is lower everywhere but A(25 m) fails the margin anywhere: TRADES. Otherwise: DOES NOT BEAT.

No other outcome label is used for the primary comparison. "Every registered configuration" in the rule means **A_cur and B_cur** (see "Sites" below for why no site configuration is registered). The pinned configurations A_pin and B_pin are reported with the same statistics and do not affect the verdict. A single seed's difference is never a result; the unit is the 20-seed paired interval.

## Secondary (reported; not part of the rule)

- Tag-0 CEP95 and the lost worker's CEP95: the same quantity in this code (the lost worker is tag 0; `cep95M`); reported once. PARETO-1 saw it rise from about 4 m to 7-10 m under the benefit rule on the flat arm.
  Also the other four workers' mean CEP95.
- Time to the first 25 m fix (tag 0), and `tFirstFixS`.
- 868 MHz slots skipped by `ca_tbl_full`: totals of "considered" and "skipped" from the TII-1 line (all five measured nodes, whole run), the share, and the smallest per-cell count.
- Both rule arms against `static_2p4` (the E* that made every PARETO campaign NO-GO): paired E and A(25 m) differences with intervals, and a plain statement whether `ca_tbl_full` has an energy upper bound below 0 and an
  A(25 m) lower bound above -0.010 against 2.4 GHz only in every primary configuration. **This is a disclosure; it does not affect the verdict.** Expectation on PARETO-3's evidence: it does not (2.4 GHz only, 0.984 at 7.53 J, was cheaper than every hybrid by 1.5x).

## Abort / falsifier: the campaign is reported INVALID, not given a verdict

`scripts/ben_catbl_analyse.py` prints INVALID if any of these holds (the primary table is then descriptive only):
1. any cell's (all 80, pinned ones too)
   TII-1 log line reports **0 skipped 868 MHz slots for `ca_tbl_full`**, or the line is missing (the mechanism did not run);
2. any cell (all 80) exits non-zero or has no `rc` file; a missing cell or fewer than 20 seeds in a configuration;
3. the SHA-256 manifest does not verify, the manifest's binary is not the registered hash, a cell's `run_id.txt` binary hash differs from the manifest's, or `RUN.md` records a manifest mismatch;
4. (added checks, same spirit) a cell's recorded command line lacks a registered flag or its seed; `run_id.txt` not `dirty 0`; more than one source commit across cells; a TII-1 line for `fixed_threshold`
   (the flat arm then ran the benefit rule); a TII-1 lambda other than 100; an unreadable arm row or trace.
No cell is dropped or chosen. An interrupted run resumes the same frozen binary (`bash scripts/ben_catbl_run.sh`; cells with `rc` 0 are kept, others re-run). The worktree must stay clean during the campaign
(`dirty 0` is read from every cell).

## Disclosures

- **Not an independent discovery.** λ = 100 and the rule were chosen because PARETO-1/2/3 showed the rule beating FT12 on energy on the `fixed_threshold` arm. This campaign replicates that rule on another arm
  (`ca_tbl_full`); a BEATS here would partly reflect a rule already known to cut energy, and its saving there came from the 868 MHz skip, not the trigger (PARETO-3 P3).
- **Same decision code on both arms.** With `integrityCheck=false` in the preset, `ca_tbl_full` under `--benefitArm=ca_tbl` runs the same decision code as `fixed_threshold` under the benefit rule (DD 82: the rule
  is tested before the PCS branch, the integrity and suspect logic is untouched and idle). Against the flat threshold the contrast is therefore the benefit rule against T = 12 m², not CA-TBL's PCS machinery against
  anything.
- **Seen before registering.** DD 82's G198 run (seed 7, 300 s, one run: `ca_tbl_full` 2.475 to 2.066 J, 115 of 327 slots skipped); two 60 s probes at seed 3199 (not a registered seed; output discarded, looked at only to confirm the files and log lines the analysis reads): the pinned command line (timing probe; TII-1 line: 88 of 101 slots skipped for `ca_tbl_full`) and, before this amendment, the A_cur command line (exit 0; `TII-1 benefitSkip868 (ca_tbl_full, lambda 100.000000 m^2/J): 868 MHz slots considered 55, skipped 18 (all measured nodes)`). PARETO-1/2/3 on the flat
  arm (the motivation). No cell of this campaign has run.
- **Binary provenance.** The binary's `run_id.txt` build line reads `build source 017b2ca4e dirty 3`: it was compiled from commit 017b2ca4e plus three uncommitted files, which are the `--benefitArm` change committed
  afterwards (`git diff --stat 017b2ca4e HEAD -- scratch src` shows exactly three files: `scratch/ca_tbl_causal_sim.cc`, `src/lora-physics-engine/model/ca-tbl-policy.{cc,h}`). The working tree compiled at 017b2ca4e dirty 3 is
  stated to equal the code of commit 660a57d64 (the owner's statement; not re-verified here by a rebuild). The registered object is the hash.
- **The preset has moved since PARETO-3** (source `7e63e296b`, 2026-11-25): DD 65, 67, 77 and 80 added DD 54/56/57/59/60/62/63/75/78 to the preset. PARETO-3's common flags are copied and the later
  preset changes are NOT pinned off (`PIN_PRE_DD65` etc. are not used): the question is about the current system. Levels here are not claimed comparable with PARETO-3's, even on A_pin/B_pin.
- **Sites (office / random gateways / road).** DD 55 (development seeds 711-716, not evidence) names the three sites but gives no flags, duration or script. The sites exist as flags only in the REALISTIC
  campaigns (`site()` in `scripts/realistic14_run.sh`: ROAD3, CLUS3 = the office, RAND3 = random gateways), built on a different base (7200 s emergency incident, the DD 27 deployment with searchers, REALISTIC-14's
  device flags, crew-availability metrics), which is not PARETO-3's pinned deployment (`--nGateways=12 --gwLayout=legacy`). Combining them would be an invention, so **they are not registered here.** A BEATS
  or TRADES on A_cur and B_cur says nothing about the three sites where DD 55 saw the 868 MHz skip cost crew availability; a follow-up registration on the REALISTIC-14 base is needed for that.
- **Other limits.** Single λ; two primary configurations; 1800 s runs (the 868 MHz duty budget binds less than in an hour); subject devices only; the lost worker's CEP95 rise under the rule is reported, not gated.

## Amendment 1 (before any cell; no cell of this campaign had run)

The first registration (commit 18a25b298) put PARETO-3's `PIN_PRE_DD27` group on every cell. That tests a deployment the current preset does not run, so it cannot answer whether CA-TBL+BEN beats the flat
threshold in the current system. Amended: the verdict configurations are A_cur and B_cur (the pin group dropped; every other PARETO-3 common flag kept, listed in the design table); A_pin and B_pin are exactly the
first registration's two configurations, now secondary; 80 invocations instead of 40; seeds 3201-3220, λ = 100, the margin -0.010, the bootstrap, the win rule text and the INVALID conditions unchanged. Runner and
analysis updated in the same commit; binary and manifest unchanged.

## Result

(appended after the run, whatever it says)
