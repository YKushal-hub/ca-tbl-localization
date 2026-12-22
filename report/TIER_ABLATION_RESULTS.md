# What each radio adds: UWB, 2.4 GHz and 868 MHz removed in turn (2026-12-22)

Registrations: `report/PREREG_UWB_OFF.md` (U1-U3) and `report/PREREG_TIER_ABLATION.md` (V1-V4). Nine emergency cells, seeds 2401-2420, 7200 s, alarm at 3000 s, 20 paired runs per
variant and cell. Differences are variant - FULL with paired 95 % bootstrap intervals; a run in which no searcher comes within 10 m counts as 4200 s. The radio is removed
from the field nodes' tier logic; the gateway and searcher LoRa radios are untouched.

## In short

| radio removed | runs in which the searcher arrived (FULL: 121 of 180) | change in arrival time | worker radio energy | approach error |
|---|---|---|---|---|
| UWB | 119 | no effect shown (-141 to +263 s, every interval includes 0) | -4.7 to -18.3 % | no effect shown (at most 0.64 m) |
| 2.4 GHz | 15 | +770 to +2384 s in 8 of 9 cells | -28.6 to -62.4 % | not measurable, too few arrivals |
| 868 MHz | 111 | +178 to +1091 s in 4 cells, -462 s in 1, no effect shown in 4 | -37.5 to -48.4 % | no loss of 1 m shown in any cell |

- **2.4 GHz is what brings the searcher to the worker.** It is the one radio whose removal breaks the rescue.
- **868 MHz buys first contact and coverage, not in every setting.** Without it the searcher is later in the road and random cells, and the share of time a worker is within 250 m of their
  estimate falls by 0.035 to 0.292 in all nine cells (every interval below 0). With 10 or 15 workers nearby no delay was
  shown (CREW15 was earlier). It costs about 40 % of the energy.
- **UWB's value was not shown.** Removing it changed neither arrival nor approach error measurably and saved 5 to 18 % of energy. This is not proof of equivalence: the arrival intervals are
  wide, and UWB was active in only 5 % of the cycles in which approach error was measured. Among the measures without a prediction, a few intervals exclude 0 against no-UWB (ROAD3F4: the
  estimate reached 25 m 462 s later and 5 m 619 s later; CREW10: 0.047 less time within 25 m) and one for it (ROAD1: 0.037 more time within 250 m); no pattern across cells.
- **Every removal saves energy**, because FULL ranges on both LoRa radios each cycle. The full design is the dearest of the four; its case is reliability of arrival and coverage, not energy.

## Verdicts

| prediction | verdict |
|---|---|
| U1 no-UWB arrival within +/-120 s in at least 7 of 9 cells | FAILS (6) |
| U2 no-UWB approach error worse by at least 1 m | FAILS (0 of 7 evaluated) |
| U3 no-UWB saves 1 to 8 % in every cell | FAILS (six cells save more) |
| V1 no-2.4 arrival more than 120 s later in at least 5 of 9 cells | HOLDS (8) |
| V2 no-868 energy at least 20 % above FULL in every cell | FAILS (sign reversed in all 9) |
| V3 no-868 arrival within +/-120 s in at least 7 of 9 cells | FAILS (3) |
| V4 cells with approach error worse by at least 1 m strictly most for no-UWB | FAILS (0 / 0 / 0) |

One of seven registered predictions held.

## Problems and how they were handled

- **First tier campaign void for no-868.** In the new arm the other workers' 868 MHz radios were awake for the first 2.5 s, and in 39 of 180 runs relayed one or two frames. All 180 were
  voided, the arm fixed, a gate check added that fails on the old binary, and all 369 runs repeated. The verdicts had been seen by then, so the second campaign is not blind. The repeat gave
  the same verdicts; the no-868 averages moved only in the last digit. Details: PREREG_TIER_ABLATION, note and Result.
- **Known and left.** The existing no-2.4 arm has the same start-up wake; one run (CREW15 seed 2407) sent one 0.7 mJ frame. It can only help that arm.

## Limits

- Simulation only; surface emergency cells only, not the collapse or depth scenarios.
- FULL's rules and thresholds were set for three radios. A two-radio system tuned for itself could do better, so these are effects of removing a radio from this design.
- FULL and no-UWB come from the UWB-off campaign's binary; its ca_tbl_full trace was byte-identical to this binary's in all nine cells (seed 2401).
- More than 150 intervals are reported without correction for multiple comparisons.

## Tables

## Arrival: variant - FULL, treach_s (s) [95 %]

| cell | no-UWB | no-2.4 | no-868 | arrived FULL / no-UWB / no-2.4 / no-868 |
|---|---|---|---|---|
| ROAD1 | 2 [0, 6] | 2020 [1529, 2439] | 1064 [602, 1541] | 16 / 16 / 1 / 10 |
| ROAD3 | 138 [-7, 420] | 2041 [1545, 2467] | 178 [8, 476] | 16 / 15 / 0 / 15 |
| CLUS3 | -3 [-17, 8] | 2145 [1804, 2448] | 8 [-8, 21] | 20 / 20 / 5 / 20 |
| RAND3 | -141 [-463, 41] | 2384 [2072, 2608] | 1091 [613, 1601] | 19 / 20 / 1 / 14 |
| ROAD3F4 | 263 [-15, 671] | 1996 [1468, 2454] | 311 [16, 718] | 16 / 14 / 1 / 14 |
| CREW10 | 4 [-392, 388] | 1772 [1226, 2274] | -126 [-396, 14] | 14 / 14 / 0 / 15 |
| CREW15 | 46 [-277, 416] | 1485 [962, 1995] | -462 [-941, -76] | 13 / 12 / 2 / 16 |
| ROAD3MUL | -58 [-552, 434] | 770 [303, 1274] | -2 [-551, 554] | 7 / 8 / 0 / 7 |
| CLUS3MUL | 0 [0, 0] | -402 [-739, -107] | 0 [0, 0] | 0 / 0 / 5 / 0 |

**V1: HOLDS** (8 of 9 cells more than 120 s later)

**V3: FAILS** (3 of 9 cells within 120 s)

## Energy: J/h, and variant - FULL as % of FULL [95 %]

| cell | FULL J/h | no-UWB | no-2.4 | no-868 |
|---|---|---|---|---|
| ROAD1 | 36.0 | -11.0 [-14.1, -8.2] | -58.3 [-65.1, -51.9] | -41.2 [-44.8, -37.5] |
| ROAD3 | 32.0 | -10.8 [-13.5, -7.8] | -56.4 [-63.4, -49.8] | -38.9 [-42.0, -35.7] |
| CLUS3 | 27.1 | -18.3 [-20.2, -16.3] | -45.1 [-50.9, -39.1] | -43.8 [-47.2, -40.7] |
| RAND3 | 32.1 | -15.8 [-18.8, -13.4] | -62.4 [-68.5, -55.9] | -42.2 [-45.3, -39.4] |
| ROAD3F4 | 31.8 | -11.0 [-14.0, -7.8] | -53.1 [-58.7, -47.7] | -42.0 [-45.4, -38.8] |
| CREW10 | 22.4 | -7.5 [-9.4, -5.4] | -36.9 [-40.7, -32.9] | -43.6 [-45.6, -41.7] |
| CREW15 | 20.5 | -4.7 [-6.3, -3.1] | -28.6 [-31.3, -26.1] | -41.7 [-43.6, -39.5] |
| ROAD3MUL | 31.4 | -9.0 [-14.9, -4.3] | -55.7 [-64.0, -47.9] | -37.5 [-43.8, -31.9] |
| CLUS3MUL | 23.6 | -4.8 [-8.5, -1.9] | -37.0 [-45.0, -28.7] | -48.4 [-54.6, -43.1] |

**V2: FAILS** (0 of 9 cells at least 20 % above FULL)

## Approach error: variant - FULL, median error of tag 0 over the 120 s before arrival (m) [95 %] (seeds both arrived)

| cell | no-UWB | no-2.4 | no-868 |
|---|---|---|---|
| ROAD1 | 0.14 [-0.76, 1.20] (16) | excluded (1) | -3.98 [-14.32, 2.44] (10) |
| ROAD3 | 0.64 [-0.86, 2.58] (15) | excluded (0) | -0.14 [-1.48, 1.14] (15) |
| CLUS3 | 0.02 [-0.37, 0.29] (20) | excluded (5) | -0.28 [-0.62, -0.02] (20) |
| RAND3 | -0.35 [-1.59, 1.11] (19) | excluded (1) | -1.11 [-2.39, 0.14] (14) |
| ROAD3F4 | 0.59 [-0.06, 1.39] (14) | excluded (0) | 0.47 [-0.29, 1.23] (14) |
| CREW10 | 0.58 [-0.63, 1.95] (13) | excluded (0) | 0.23 [-0.58, 1.04] (14) |
| CREW15 | 0.35 [-0.43, 1.05] (12) | excluded (2) | 0.11 [-0.93, 0.92] (13) |
| ROAD3MUL | excluded (5) | excluded (0) | excluded (4) |
| CLUS3MUL | excluded (0) | excluded (0) | excluded (0) |

**V4: FAILS** (cells worse by >= 1 m: no-UWB 0, no-2.4 0, no-868 0)

## Reported without a prediction (variant - FULL)

| cell | metric | no-UWB | no-2.4 | no-868 |
|---|---|---|---|---|
| ROAD1 | t25_s | -4 [-86, 73] | 3065 [2331, 3706] | 1215 [646, 1846] |
| ROAD1 | t5_s | -277 [-653, 36] | 2913 [2183, 3582] | 1403 [706, 2082] |
| ROAD1 | A25_five | 0.033 [-0.000, 0.085] | -0.223 [-0.263, -0.183] | -0.161 [-0.198, -0.126] |
| ROAD1 | A250_five | 0.037 [0.004, 0.090] | -0.240 [-0.277, -0.205] | -0.164 [-0.199, -0.130] |
| ROAD1 | UWB cycles per run (FULL 282.0) | 0.0 | 13.8 | 37.6 |
| ROAD3 | t25_s | -65 [-196, 0] | 3378 [2660, 3990] | 181 [-87, 630] |
| ROAD3 | t5_s | 188 [-179, 701] | 3400 [2698, 3981] | 501 [65, 1065] |
| ROAD3 | A25_five | 0.008 [-0.019, 0.033] | -0.371 [-0.426, -0.319] | -0.196 [-0.242, -0.149] |
| ROAD3 | A250_five | 0.009 [-0.018, 0.034] | -0.391 [-0.450, -0.335] | -0.222 [-0.270, -0.173] |
| ROAD3 | UWB cycles per run (FULL 261.1) | 0.0 | 18.8 | 38.4 |
| CLUS3 | t25_s | 0 [0, 0] | 3679 [3152, 4112] | 0 [0, 0] |
| CLUS3 | t5_s | 0 [0, 0] | 3907 [3585, 4200] | 0 [0, 0] |
| CLUS3 | A25_five | 0.013 [-0.020, 0.061] | -0.625 [-0.705, -0.544] | -0.157 [-0.202, -0.113] |
| CLUS3 | A250_five | 0.008 [-0.004, 0.024] | -0.579 [-0.664, -0.492] | -0.207 [-0.276, -0.143] |
| CLUS3 | UWB cycles per run (FULL 386.1) | 0.0 | 29.9 | 266.9 |
| RAND3 | t25_s | -83 [-307, 58] | 3824 [3371, 4164] | 1511 [857, 2155] |
| RAND3 | t5_s | 5 [-335, 395] | 3562 [3230, 3885] | 1404 [748, 2048] |
| RAND3 | A25_five | 0.023 [-0.012, 0.057] | -0.390 [-0.489, -0.302] | -0.262 [-0.370, -0.167] |
| RAND3 | A250_five | 0.013 [-0.021, 0.046] | -0.383 [-0.479, -0.296] | -0.292 [-0.393, -0.198] |
| RAND3 | UWB cycles per run (FULL 320.0) | 0.0 | 16.9 | 27.6 |
| ROAD3F4 | t25_s | 462 [26, 1014] | 3647 [3017, 4136] | 188 [-362, 802] |
| ROAD3F4 | t5_s | 619 [21, 1309] | 3407 [2807, 3897] | 311 [-285, 1017] |
| ROAD3F4 | A25_five | -0.008 [-0.059, 0.036] | -0.408 [-0.478, -0.338] | -0.231 [-0.291, -0.171] |
| ROAD3F4 | A250_five | -0.019 [-0.065, 0.024] | -0.433 [-0.501, -0.367] | -0.257 [-0.322, -0.193] |
| ROAD3F4 | UWB cycles per run (FULL 258.1) | 0.0 | 28.6 | 30.1 |
| CREW10 | t25_s | 52 [-766, 867] | 3123 [2330, 3800] | -80 [-799, 593] |
| CREW10 | t5_s | 72 [-503, 675] | 2980 [2154, 3719] | -199 [-697, 234] |
| CREW10 | A25_five | -0.047 [-0.080, -0.016] | -0.322 [-0.371, -0.272] | -0.219 [-0.265, -0.175] |
| CREW10 | A250_five | -0.053 [-0.091, -0.022] | -0.358 [-0.405, -0.311] | -0.251 [-0.296, -0.209] |
| CREW10 | UWB cycles per run (FULL 226.8) | 0.0 | 15.9 | 31.7 |
| CREW15 | t25_s | 162 [-308, 712] | 2812 [1972, 3605] | -747 [-1566, -46] |
| CREW15 | t5_s | 189 [-260, 743] | 2796 [1925, 3606] | -622 [-1413, 71] |
| CREW15 | A25_five | 0.016 [-0.008, 0.038] | -0.286 [-0.320, -0.254] | -0.203 [-0.233, -0.175] |
| CREW15 | A250_five | 0.011 [-0.015, 0.035] | -0.324 [-0.360, -0.290] | -0.236 [-0.270, -0.205] |
| CREW15 | UWB cycles per run (FULL 192.8) | 0.0 | 15.2 | 77.9 |
| ROAD3MUL | t25_s | -424 [-1040, 158] | 1118 [593, 1669] | -417 [-1099, 194] |
| ROAD3MUL | t5_s | -62 [-625, 505] | 769 [306, 1284] | -75 [-564, 392] |
| ROAD3MUL | A25_five | -0.005 [-0.022, 0.013] | -0.065 [-0.085, -0.045] | -0.009 [-0.026, 0.008] |
| ROAD3MUL | A250_five | -0.008 [-0.048, 0.031] | -0.355 [-0.419, -0.290] | -0.198 [-0.262, -0.136] |
| ROAD3MUL | UWB cycles per run (FULL 128.1) | 0.0 | 18.8 | 36.1 |
| CLUS3MUL | t25_s | -75 [-609, 429] | 114 [-716, 960] | 62 [-421, 534] |
| CLUS3MUL | t5_s | 0 [0, 0] | -293 [-635, 0] | 0 [0, 0] |
| CLUS3MUL | A25_five | -0.000 [-0.016, 0.014] | -0.017 [-0.043, 0.005] | -0.008 [-0.023, 0.004] |
| CLUS3MUL | A250_five | -0.008 [-0.030, 0.013] | -0.239 [-0.315, -0.163] | -0.035 [-0.053, -0.018] |
| CLUS3MUL | UWB cycles per run (FULL 90.6) | 0.0 | 29.9 | 28.8 |

## Energy by radio (exploratory, `scripts/tier_ablation_posthoc.py`)

Mean per worker, J/h: 868 MHz / 2.4 GHz / UWB / total. When one LoRa radio is removed its share disappears and the other rises by about 2 J/h; UWB use also falls, as fewer cycles qualify.

| cell | full | no-UWB | no-2.4 | no-868 |
|---|---|---|---|---|
| ROAD1 | 12.7 / 19.4 / 4.0 / 36.0 | 12.7 / 19.4 / 0.0 / 32.1 | 14.4 / 0.0 / 0.6 / 15.0 | 0.0 / 20.9 / 0.3 / 21.2 |
| ROAD3 | 11.0 / 17.3 / 3.6 / 32.0 | 11.1 / 17.4 / 0.0 / 28.5 | 13.0 / 0.0 / 0.9 / 13.9 | 0.0 / 18.8 / 0.7 / 19.5 |
| CLUS3 | 11.7 / 10.5 / 5.0 / 27.1 | 11.6 / 10.5 / 0.0 / 22.2 | 14.6 / 0.0 / 0.3 / 14.9 | 0.0 / 11.8 / 3.4 / 15.2 |
| RAND3 | 11.4 / 16.0 / 4.7 / 32.1 | 11.2 / 15.8 / 0.0 / 27.0 | 11.2 / 0.0 / 0.9 / 12.1 | 0.0 / 17.9 / 0.6 / 18.5 |
| ROAD3F4 | 11.8 / 16.2 / 3.8 / 31.8 | 12.0 / 16.3 / 0.0 / 28.3 | 13.5 / 0.0 / 1.4 / 14.9 | 0.0 / 17.8 / 0.6 / 18.4 |
| CREW10 | 10.6 / 10.1 / 1.7 / 22.4 | 10.6 / 10.1 / 0.0 / 20.7 | 13.7 / 0.0 / 0.4 / 14.1 | 0.0 / 12.3 / 0.3 / 12.6 |
| CREW15 | 11.1 / 8.4 / 1.0 / 20.5 | 11.1 / 8.4 / 0.0 / 19.5 | 14.3 / 0.0 / 0.2 / 14.6 | 0.0 / 11.4 / 0.5 / 11.9 |
| ROAD3MUL | 11.0 / 17.5 / 3.0 / 31.4 | 11.0 / 17.6 / 0.0 / 28.6 | 13.0 / 0.0 / 0.9 / 13.9 | 0.0 / 18.7 / 0.9 / 19.6 |
| CLUS3MUL | 11.6 / 10.9 / 1.2 / 23.6 | 11.6 / 10.9 / 0.0 / 22.5 | 14.6 / 0.0 / 0.3 / 14.9 | 0.0 / 11.8 / 0.4 / 12.2 |
| mean | 11.4 / 14.0 / 3.1 / 28.5 | 11.4 / 14.0 / 0.0 / 25.5 | 13.6 / 0.0 / 0.7 / 14.3 | 0.0 / 15.7 / 0.8 / 16.6 |

UWB-off tables, including the flat-threshold and 2.4-only arms and the after-arrival window: `report/PREREG_UWB_OFF.md`, Result.
