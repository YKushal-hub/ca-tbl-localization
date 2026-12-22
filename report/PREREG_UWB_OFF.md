# UWB-OFF — pre-registration (committed before the first measurement run)

**Why.** The paper argues for the UWB tier from ranging accuracy and reach (mean range error in canopy 1543 m, 4.7 m and 0.08 m on the three tiers;
UWB's 80 % delivery range 5.4 m) and says plainly that no UWB-off arm was run. The simulator has no way to run the same decision rule without UWB
(`static_2p4` and `fuse_lora` differ from TriLoc in far more than UWB; `ca_tbl_two_tier` is the opposite ablation; the DD 46 veto backs off for at
most 960 s). DD 92 adds `--maxActiveTier` (default 3 = unchanged; 2 = the ladder ends at 2.4 GHz). This campaign measures what UWB adds to the same
decision rule on the emergency cells.

**Binary and design.** A frozen binary built from the commit that carries DD 92, `dirty 0`, SHA-256 checked before every cell (the runner does it).
Null control before any cell: G200 N0r against origin/main 29b914eaa (default byte-identical), N1, N2; and the full gate suite with the same three
expected reds (G11, G24, G93). The cells are REALISTIC-14's nine emergency cells, with its flags (the DD 67 preset, `--finderDigestBothLora=true`, the
REALISTIC-5 emergency flags, 7200 s, alarm at 3000 s, `--incidentRandom=true`): ROAD1, ROAD3, CLUS3, RAND3, ROAD3F4, CREW10, CREW15, ROAD3MUL, CLUS3MUL.
Seeds **2401-2420**, never used (the highest seed range used in any registration under 3000 is 2301-2320). Per cell and seed two runs, both from the
same binary:
- **FULL**: `--arms=ca_tbl_full,fixed_threshold,static_2p4` with the default ladder;
- **CAP**: `--arms=ca_tbl_full,fixed_threshold --maxActiveTier=2`.

2 runs x 9 cells x 20 seeds = 360 runs (REALISTIC-14's 180 took 2 h 47 min on eight jobs). `scripts/uwboff_run.sh` and `scripts/uwboff_analyse.py`
are committed after this file and before any cell, and not edited after the first cell. Outputs go outside the repository.

**What the capped arm is, and is not.** A device with the 868 MHz and 2.4 GHz radios and no DW3000: no field node asks for, is granted or enters UWB.
The UWB signalling flags of the preset (arbitration, requester and finder-requester escalation) are left as they are, so a capped run can still send and
bill requests that nothing accepts. That overstates the capped arm's energy slightly; U3 is therefore stated as a bound. Searchers' own radios are not
changed (a searcher is billed per answered exchange on the tier it is asked on).

**Seen before registering.** REALISTIC-14 in full (seeds 2301-2320; ours - 2.4 GHz only: ROAD1 -1083 s [-1597, -595], ROAD3 +220 [-300, 790], CLUS3 -1
[-5, 3], RAND3 -1008 [-1514, -549], ROAD3F4 -110 [-505, 252]); UWB active on 1.3-3.3 % of emergency cycles; the CAMP-FINAL and CAMP-FINAL2 runs of the 10 km
setting (no UWB-delivered fix on any of 20 seeds, and on 3 of 20); the endgame runs of REG-B and REG-C (the lost node's UWB-active cycles per 30 min: mean 7.6,
10-90 % range 5-12); and the paper's mission model (UWB 5.5 % of the mission energy). No capped run of any kind has been made except the G200 gate runs
(one B_cur run, seed 3301, 1800 s), which test the flag and are not data for this registration.

## Predictions (fixed now; paired 95 % bootstrap over seeds, `camp_spec_analyse.ci`; "never" = 4200 s as in REALISTIC-14)

- **U1 (arrival).** For `ca_tbl_full`, CAP minus FULL on `treach_s` (the searcher within 10 m): the mean paired difference is within +/-120 s in at least
  7 of the 9 cells. Reported with its interval. The intervals of REALISTIC-14 were several hundred seconds wide, so non-inferiority by interval is **not**
  predicted and is not the criterion. Falsified if the difference exceeds 120 s in 3 or more cells; the sign says which way.
- **U2 (final approach).** Approach error = the median `errM` of tag 0 over the 48 cycles (120 s) ending at the cycle where `treach_s` is met, on seeds where the
  searcher arrived in both runs. Prediction: CAP is worse than FULL by at least 1.0 m (mean paired difference) with the 95 % interval's lower bound above 0, in at
  least 5 of the 9 cells. This is the claim the paper's "Why UWB" paragraph currently only argues. Falsified if it holds in 4 or fewer cells; then the paragraph
  is weakened to say UWB's value was not shown in these scenarios. A cell with fewer than 10 seeds on which both runs arrived is excluded from U2 and listed.
- **U3 (energy, a bound).** `subjJ_per_h` of `ca_tbl_full`: CAP uses less than FULL in every cell, by 1 to 8 % (mean paired difference over the FULL mean). Falsified by
  any cell outside that band or with the sign reversed.

**Reported without a prediction.** The same three metrics for `fixed_threshold`, FULL against CAP; `static_2p4` against both `ca_tbl_full` runs on `treach_s`,
`t25_s`, `A250_five`, `subjJ_per_h`; `t25_s`, `t5_s`, `A25_five`, `A250_five` for CAP minus FULL; UWB-active cycles per run in FULL; the count of steps refused by
the cap (MT-1 lines).

**Completeness and abort.** Every cell and seed is kept; none is dropped or chosen afterwards. A run with a non-zero exit, a missing summary, or any
`cycles_uwb` or UWB transmit energy above zero in a CAP run is a problem and is listed; more than 5 problem runs in a cell, or any CAP run with UWB cycles, stops the
campaign for investigation (a cap that leaks is an engine defect, not a result). The manifest check before every cell is as in REALISTIC-14. A Result section is
appended to this file after the run, whatever it says.

**Not covered.** The collapse scenario (L2, depth); the quiet shift; any change to the UWB signalling flags; the 10 km preset cells of CAMP-FINAL; hardware.


## Result (appended 2026-12-22, after the last cell)

360 of 360 runs, all exit 0, binary 7abe8c44a dirty 0; 0 problems; no UWB cycle or transmit energy in any CAP run. The campaign was interrupted twice (a machine restart
after 12 runs; all processes ended together after 206 runs, cause not established) and resumed from the frozen binary each time; unfinished runs were redone.

**U1 FAILS (6 of 9 cells). U2 FAILS (0 of 7 evaluated cells; 2 excluded). U3 FAILS (6 of 9 cells outside the band).**

- **U1.** Outside +/-120 s: ROAD3 +138, RAND3 -141 and ROAD3F4 +263 s. The signs disagree and all three intervals include 0, so no effect of UWB on arrival is shown in either
  direction; nor is equivalence shown.
- **U2.** The largest evaluated difference is 0.64 m and every interval includes 0. As registered, the paper's paragraph is weakened: UWB's value was not shown in these scenarios.
- **U3.** The sign is as predicted in all nine cells, but the saving is larger than the band in six: 4.7 to 18.3 %. UWB costs more than was registered.

### U1 (CAP - FULL, ca_tbl_full, treach_s)

| cell | mean diff (s) [95 %] | within +/-120 s |
|---|---|---|
| ROAD1 | 2 [0, 6] | yes |
| ROAD3 | 138 [-7, 420] | NO |
| CLUS3 | -3 [-17, 8] | yes |
| RAND3 | -141 [-463, 39] | NO |
| ROAD3F4 | 263 [-15, 674] | NO |
| CREW10 | 4 [-390, 389] | yes |
| CREW15 | 46 [-277, 416] | yes |
| ROAD3MUL | -58 [-559, 431] | yes |
| CLUS3MUL | 0 [0, 0] | yes |

**U1: FAILS** (6 of 9 cells within 120 s)

### U2 (CAP - FULL, ca_tbl_full, median error of tag 0 over the 120 s before arrival, m)

| cell | seeds both arrived | mean diff [95 %] | worse by >= 1 m, lower bound > 0 |
|---|---|---|---|
| ROAD1 | 16 | 0.14 [-0.78, 1.19] | no |
| ROAD3 | 15 | 0.64 [-0.89, 2.60] | no |
| CLUS3 | 20 | 0.02 [-0.36, 0.29] | no |
| RAND3 | 19 | -0.35 [-1.59, 1.10] | no |
| ROAD3F4 | 14 | 0.59 [-0.06, 1.39] | no |
| CREW10 | 13 | 0.58 [-0.64, 2.00] | no |
| CREW15 | 12 | 0.35 [-0.43, 1.07] | no |
| ROAD3MUL | 5 | excluded (< 10 seeds) | - |
| CLUS3MUL | 0 | excluded (< 10 seeds) | - |

**U2: FAILS** (0 of 7 evaluated cells; 2 excluded)

### U3 (ca_tbl_full J/h, CAP vs FULL)

| cell | FULL J/h | CAP J/h | saving % [95 %] | in 1-8 % |
|---|---|---|---|---|
| ROAD1 | 36.0 | 32.1 | 11.0 [8.1, 14.1] | NO |
| ROAD3 | 32.0 | 28.5 | 10.8 [7.7, 13.4] | NO |
| CLUS3 | 27.1 | 22.2 | 18.3 [16.3, 20.2] | NO |
| RAND3 | 32.1 | 27.0 | 15.8 [13.4, 18.8] | NO |
| ROAD3F4 | 31.8 | 28.3 | 11.0 [7.9, 14.1] | NO |
| CREW10 | 22.4 | 20.7 | 7.5 [5.4, 9.5] | yes |
| CREW15 | 20.5 | 19.5 | 4.7 [3.1, 6.3] | yes |
| ROAD3MUL | 31.4 | 28.6 | 9.0 [4.4, 14.9] | NO |
| CLUS3MUL | 23.6 | 22.5 | 4.8 [1.9, 8.4] | yes |

**U3: FAILS**

### Reported without a prediction

| cell | metric | CAP - FULL (ours) | CAP - FULL (flat threshold) | 2.4 only - FULL (ours) |
|---|---|---|---|---|
| ROAD1 | t25_s | -4 [-86, 73] | 36 [0, 97] | 1215 [638, 1845] |
| ROAD1 | t5_s | -277 [-636, 47] | -245 [-638, 120] | 1403 [716, 2094] |
| ROAD1 | A25_five | 0.033 [0.000, 0.084] | 0.036 [0.003, 0.089] | -0.164 [-0.201, -0.129] |
| ROAD1 | A250_five | 0.037 [0.004, 0.090] | 0.038 [0.006, 0.090] | -0.167 [-0.203, -0.133] |
| ROAD1 | treach_s | 2 [0, 6] | 2 [0, 6] | 1060 [597, 1554] |
| ROAD1 | subjJ_per_h | -4.0 [-5.0, -2.9] | -3.8 [-4.8, -2.9] | -15.1 [-16.5, -13.8] |
| ROAD3 | t25_s | -65 [-196, 0] | -190 [-587, 101] | 356 [-127, 986] |
| ROAD3 | t5_s | 188 [-177, 702] | -66 [-289, 159] | 383 [-120, 1040] |
| ROAD3 | A25_five | 0.008 [-0.019, 0.034] | -0.026 [-0.066, 0.017] | -0.213 [-0.266, -0.163] |
| ROAD3 | A250_five | 0.009 [-0.018, 0.035] | -0.020 [-0.058, 0.019] | -0.241 [-0.300, -0.186] |
| ROAD3 | treach_s | 138 [-7, 420] | 19 [-5, 62] | 330 [10, 750] |
| ROAD3 | subjJ_per_h | -3.4 [-4.3, -2.5] | -3.6 [-4.4, -2.7] | -13.0 [-14.0, -11.8] |
| CLUS3 | t25_s | 0 [0, 0] | 0 [0, 0] | 0 [0, 0] |
| CLUS3 | t5_s | 0 [0, 0] | 0 [0, 0] | 0 [0, 0] |
| CLUS3 | A25_five | 0.013 [-0.019, 0.061] | 0.013 [-0.021, 0.059] | -0.168 [-0.214, -0.122] |
| CLUS3 | A250_five | 0.008 [-0.004, 0.024] | 0.008 [-0.015, 0.031] | -0.216 [-0.284, -0.152] |
| CLUS3 | treach_s | -3 [-17, 8] | 2 [-14, 20] | 20 [-7, 52] |
| CLUS3 | subjJ_per_h | -5.0 [-5.5, -4.4] | -5.5 [-6.0, -5.0] | -15.1 [-16.1, -14.3] |
| RAND3 | t25_s | -83 [-307, 58] | -123 [-422, 54] | 1511 [847, 2148] |
| RAND3 | t5_s | 5 [-341, 391] | -50 [-385, 342] | 1404 [753, 2060] |
| RAND3 | A25_five | 0.023 [-0.011, 0.058] | 0.010 [-0.019, 0.041] | -0.260 [-0.368, -0.166] |
| RAND3 | A250_five | 0.013 [-0.021, 0.045] | 0.023 [-0.003, 0.054] | -0.292 [-0.397, -0.199] |
| RAND3 | treach_s | -141 [-462, 39] | -105 [-359, 48] | 1090 [601, 1598] |
| RAND3 | subjJ_per_h | -5.1 [-6.0, -4.3] | -4.6 [-5.1, -4.2] | -14.1 [-15.0, -13.2] |
| ROAD3F4 | t25_s | 462 [13, 1014] | 283 [-56, 772] | 86 [-355, 637] |
| ROAD3F4 | t5_s | 619 [18, 1328] | 465 [-75, 1097] | 32 [-382, 578] |
| ROAD3F4 | A25_five | -0.008 [-0.059, 0.037] | -0.023 [-0.065, 0.011] | -0.216 [-0.272, -0.163] |
| ROAD3F4 | A250_five | -0.019 [-0.065, 0.024] | -0.025 [-0.055, 0.002] | -0.240 [-0.297, -0.186] |
| ROAD3F4 | treach_s | 263 [-14, 675] | 130 [-9, 400] | 282 [1, 690] |
| ROAD3F4 | subjJ_per_h | -3.5 [-4.5, -2.5] | -3.4 [-4.4, -2.3] | -14.0 [-15.1, -13.0] |
| CREW10 | t25_s | 52 [-741, 858] | 93 [-644, 830] | -110 [-830, 588] |
| CREW10 | t5_s | 72 [-517, 672] | 50 [-631, 768] | -230 [-785, 207] |
| CREW10 | A25_five | -0.047 [-0.080, -0.016] | -0.002 [-0.033, 0.029] | -0.213 [-0.255, -0.171] |
| CREW10 | A250_five | -0.053 [-0.090, -0.022] | -0.002 [-0.032, 0.029] | -0.245 [-0.288, -0.203] |
| CREW10 | treach_s | 4 [-392, 388] | -3 [-396, 380] | -126 [-397, 14] |
| CREW10 | subjJ_per_h | -1.7 [-2.1, -1.2] | -1.8 [-2.4, -1.2] | -10.0 [-10.5, -9.5] |
| CREW15 | t25_s | 162 [-308, 712] | 461 [-115, 1153] | -409 [-1238, 384] |
| CREW15 | t5_s | 189 [-277, 739] | 270 [-225, 877] | -323 [-1179, 498] |
| CREW15 | A25_five | 0.016 [-0.008, 0.039] | 0.004 [-0.023, 0.033] | -0.214 [-0.244, -0.185] |
| CREW15 | A250_five | 0.011 [-0.014, 0.035] | -0.000 [-0.026, 0.026] | -0.247 [-0.280, -0.216] |
| CREW15 | treach_s | 46 [-277, 416] | 153 [-255, 575] | -207 [-613, 81] |
| CREW15 | subjJ_per_h | -1.0 [-1.3, -0.6] | -1.1 [-1.4, -0.8] | -8.9 [-9.3, -8.6] |
| ROAD3MUL | t25_s | -424 [-1033, 168] | -423 [-1047, 163] | 64 [-686, 790] |
| ROAD3MUL | t5_s | -62 [-616, 527] | 49 [-520, 629] | 514 [144, 940] |
| ROAD3MUL | A25_five | -0.005 [-0.023, 0.013] | -0.004 [-0.022, 0.014] | -0.028 [-0.048, -0.011] |
| ROAD3MUL | A250_five | -0.008 [-0.048, 0.032] | -0.009 [-0.049, 0.029] | -0.194 [-0.259, -0.134] |
| ROAD3MUL | treach_s | -58 [-558, 444] | 49 [-498, 607] | 169 [-395, 710] |
| ROAD3MUL | subjJ_per_h | -2.8 [-4.6, -1.4] | -2.6 [-4.3, -1.2] | -12.8 [-14.5, -11.3] |
| CLUS3MUL | t25_s | -75 [-599, 430] | 181 [-185, 575] | 424 [0, 938] |
| CLUS3MUL | t5_s | 0 [0, 0] | 0 [0, 0] | 0 [0, 0] |
| CLUS3MUL | A25_five | -0.000 [-0.016, 0.014] | -0.004 [-0.018, 0.007] | -0.008 [-0.021, 0.000] |
| CLUS3MUL | A250_five | -0.008 [-0.030, 0.012] | -0.007 [-0.029, 0.013] | -0.027 [-0.046, -0.010] |
| CLUS3MUL | treach_s | 0 [0, 0] | 0 [0, 0] | 0 [0, 0] |
| CLUS3MUL | subjJ_per_h | -1.1 [-2.0, -0.5] | -1.2 [-2.1, -0.5] | -11.8 [-13.3, -10.7] |

### UWB activity

| cell | FULL UWB cycles per run | CAP steps refused per run |
|---|---|---|
| ROAD1 | 282.0 | 94.2 |
| ROAD3 | 261.1 | 75.8 |
| CLUS3 | 386.1 | 128.2 |
| RAND3 | 320.0 | 108.0 |
| ROAD3F4 | 258.1 | 70.2 |
| CREW10 | 226.8 | 72.4 |
| CREW15 | 192.8 | 60.7 |
| ROAD3MUL | 128.1 | 39.9 |
| CLUS3MUL | 90.6 | 15.3 |

### Exploratory, after the verdicts (`scripts/uwboff_posthoc.py`); changes none of them

The U2 window ends where the searcher comes within 10 m, while UWB's 80 % delivery range is 5.4 m. In that window UWB was active on 261 of 5232 cycles (5 %) in the seven evaluated
cells; in the 120 s after arrival, on 2139 of 5232 (41 %). The registered window therefore mostly precedes UWB. Moving the window does not rescue the claim: after arrival CAP is
worse in all eight cells with data, but by 0.2 to 1.2 m in the seven evaluated ones, with only CREW15's interval reaching 0 from above and the rest including it (ROAD3MUL +2.75 m
[0.68, 5.81] on 5 seeds). These windows were chosen after seeing the result and are not corrected for multiple comparisons. A test of UWB's value would need to be registered on the last
5 m, on new seeds.

#### pre

| cell | seeds | FULL median err (m) | CAP median err (m) | CAP - FULL [95 %] | FULL cycles | UWB active | UWB fix |
|---|---|---|---|---|---|---|---|
| ROAD1 | 16 | 7.87 | 8.01 | 0.14 [-0.78, 1.23] | 768 | 77 | 24 |
| ROAD3 | 15 | 2.96 | 3.60 | 0.64 [-0.87, 2.58] | 720 | 48 | 28 |
| CLUS3 | 20 | 0.87 | 0.89 | 0.02 [-0.36, 0.29] | 960 | 23 | 20 |
| RAND3 | 19 | 4.11 | 3.76 | -0.35 [-1.62, 1.11] | 912 | 41 | 13 |
| ROAD3F4 | 14 | 1.38 | 1.97 | 0.59 [-0.07, 1.38] | 672 | 19 | 7 |
| CREW10 | 13 | 1.70 | 2.27 | 0.58 [-0.61, 1.97] | 624 | 24 | 4 |
| CREW15 | 12 | 1.93 | 2.27 | 0.35 [-0.44, 1.05] | 576 | 29 | 17 |
| ROAD3MUL | 5 | 17.91 | 24.70 | 6.79 [-10.08, 23.66] | 240 | 95 | 30 |
| CLUS3MUL | 0 | - | - | - | - | - | - |

#### post

| cell | seeds | FULL median err (m) | CAP median err (m) | CAP - FULL [95 %] | FULL cycles | UWB active | UWB fix |
|---|---|---|---|---|---|---|---|
| ROAD1 | 16 | 2.11 | 3.31 | 1.19 [-0.13, 2.68] | 768 | 363 | 331 |
| ROAD3 | 15 | 1.94 | 2.24 | 0.30 [-1.01, 1.43] | 720 | 313 | 296 |
| CLUS3 | 20 | 0.67 | 0.84 | 0.17 [-0.05, 0.39] | 960 | 294 | 289 |
| RAND3 | 19 | 2.36 | 3.26 | 0.90 [-0.06, 1.93] | 912 | 429 | 382 |
| ROAD3F4 | 14 | 1.55 | 2.13 | 0.58 [-0.38, 1.96] | 672 | 258 | 239 |
| CREW10 | 13 | 1.54 | 1.77 | 0.23 [-0.35, 0.83] | 624 | 239 | 223 |
| CREW15 | 12 | 1.09 | 2.03 | 0.94 [0.00, 2.24] | 576 | 243 | 225 |
| ROAD3MUL | 5 | 3.20 | 5.96 | 2.75 [0.68, 5.81] | 240 | 99 | 92 |
| CLUS3MUL | 0 | - | - | - | - | - | - |

#### close

| cell | seeds | FULL median err (m) | CAP median err (m) | CAP - FULL [95 %] | FULL cycles | UWB active | UWB fix |
|---|---|---|---|---|---|---|---|
| ROAD1 | 8 | 1.63 | 2.73 | 1.10 [0.01, 2.77] | 8418 | 2747 | 2530 |
| ROAD3 | 6 | 1.88 | 2.34 | 0.46 [-1.01, 1.95] | 6096 | 2136 | 2074 |
| CLUS3 | 11 | 0.74 | 1.05 | 0.31 [-0.05, 0.64] | 11326 | 4356 | 4346 |
| RAND3 | 7 | 1.95 | 1.89 | -0.05 [-1.13, 1.16] | 7123 | 2248 | 2177 |
| ROAD3F4 | 7 | 1.92 | 3.49 | 1.57 [-0.46, 3.91] | 6997 | 2178 | 2028 |
| CREW10 | 7 | 2.30 | 2.59 | 0.29 [-0.88, 1.96] | 6413 | 2005 | 1892 |
| CREW15 | 6 | 1.18 | 1.86 | 0.68 [0.02, 1.45] | 5943 | 1732 | 1677 |
| ROAD3MUL | 3 | 2.54 | 6.22 | 3.68 [-1.41, 8.57] | 2416 | 583 | 531 |
| CLUS3MUL | 0 | - | - | - | - | - | - |

#### closest approach of a searcher, FULL, arrived seeds (m): median, max
- ROAD1: 5.29, 8.44 (n=16)
- ROAD3: 5.03, 7.10 (n=16)
- CLUS3: 4.13, 8.22 (n=20)
- RAND3: 6.15, 8.81 (n=19)
- ROAD3F4: 5.15, 6.77 (n=16)
- CREW10: 4.46, 7.05 (n=14)
- CREW15: 4.70, 7.09 (n=13)
- ROAD3MUL: 6.07, 9.94 (n=7)
- CLUS3MUL: none arrived
