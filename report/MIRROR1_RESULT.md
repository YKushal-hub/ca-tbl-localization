# MIRROR-1 (scripts/mirror1_analyse.py)

Runs expected 738; problems 0; build stamps of the new build: ["('82eab7acb', '0')"]

## I (identity, seed 3101)

| cell | files compared | base = absent | absent = false |
|---|---|---|---|
| ROAD1 | 274 | True | True |
| ROAD3 | 274 | True | True |
| CLUS3 | 274 | True | True |
| RAND3 | 274 | True | True |
| ROAD3F4 | 274 | True | True |
| CREW10 | 399 | True | True |
| CREW15 | 524 | True | True |
| ROAD3MUL | 274 | True | True |
| CLUS3MUL | 274 | True | True |

**I: HOLDS**

## R (reachability)

ours, windows tested per cell: {'ROAD1': 2198, 'ROAD3': 1981, 'CLUS3': 1884, 'RAND3': 2358, 'ROAD3F4': 952, 'CREW10': 2088, 'CREW15': 2181, 'ROAD3MUL': 2054, 'CLUS3MUL': 2198}; DD79 lines missing: 0

**R: HOLDS**

## P1-P3 (judged arms)

| arm | locks off -> on (ROAD-type) | P1 | worse / better by > 120 s | P3 |
|---|---|---|---|---|
| ca_tbl_full | 7 -> 0 | True | 0 / 8 | True |
| fixed_threshold | 6 -> 1 | True | 0 / 9 | True |
| static_2p4 | 17 -> 2 | True | 0 / 21 | True |

Paired mean on - off time to reach (s) [95 % bootstrap]; P2 needs every upper bound < 120 s:

| cell | ca_tbl_full | fixed_threshold | static_2p4 |
|---|---|---|---|
| ROAD1 | +0 [+0, +0] | +0 [+0, +0] | -142 [-310, -3] |
| ROAD3 | -145 [-367, +0] | -138 [-353, +0] | -320 [-632, -81] |
| CLUS3 | +0 [+0, +0] | +0 [+0, +0] | +0 [+0, +0] |
| RAND3 | -2 [-5, +0] | -5 [-14, +0] | -143 [-365, +0] |
| ROAD3F4 | -68 [-202, +0] | -145 [-369, +0] | -146 [-369, +0] |
| CREW10 | -69 [-207, +0] | -69 [-208, +0] | -134 [-354, +1] |
| CREW15 | -276 [-561, -62] | -199 [-457, -1] | -382 [-695, -118] |
| ROAD3MUL | +0 [+0, +0] | +0 [+0, +0] | +0 [+0, +0] |
| CLUS3MUL | +0 [+0, +0] | +0 [+0, +0] | +0 [+0, +0] |

**P1: HOLDS  P2: HOLDS  P3: HOLDS**

B: ours, ROAD-type cells pooled (240 paired runs): -92.9 s [-162.4, -34.4] -> **B: HOLDS**

## Verdict: PASS WITH BENEFIT

## Reported, no prediction

Reflections (every arm): time of the first trace difference, error off -> on there; correct track = off error < 50 m.

- ROAD1 s3101 ca_tbl_full x1: t = 5902 s, error 1457 -> 219 m; time to reach 4200 -> 4200 s
- ROAD1 s3101 fixed_threshold x3: t = 5798 s, error 1436 -> 256 m; time to reach 4200 -> 4200 s
- ROAD1 s3110 static_2p4 x1: t = 4800 s, error 75 -> 13 m; time to reach 4200 -> 1960 s
- ROAD1 s3115 static_2p4 x1: t = 4512 s, error 45 -> 9 m **reflected a correct track**; time to reach 1678 -> 1542 s
- ROAD1 s3116 static_2p4 x1: t = 4535 s, error 862 -> 88 m; time to reach 4200 -> 1998 s
- ROAD1 s3136 static_2p4 x1: t = 5025 s, error 50 -> 9 m; time to reach 3128 -> 2045 s
- ROAD3 s3101 ca_tbl_full x2: t = 5398 s, error 1035 -> 229 m; time to reach 4200 -> 4200 s
- ROAD3 s3101 fixed_threshold x1: t = 4272 s, error 1096 -> 281 m; time to reach 4200 -> 4200 s
- ROAD3 s3101 static_2p4 x1: t = 5092 s, error 1764 -> 509 m; time to reach 4200 -> 4200 s
- ROAD3 s3101 poucet_fusion x1: t = 6028 s, error 288 -> 175 m; time to reach 4200 -> 3685 s
- ROAD3 s3102 static_2p4 x1: t = 278 s, error 499 -> 50 m; time to reach 4200 -> 1588 s
- ROAD3 s3104 ca_tbl_full x1: t = 230 s, error 537 -> 22 m; time to reach 4200 -> 1498 s
- ROAD3 s3104 fixed_threshold x1: t = 272 s, error 649 -> 23 m; time to reach 1495 -> 1495 s
- ROAD3 s3104 poucet_fusion x1: t = 218 s, error 519 -> 15 m; time to reach 4200 -> 1500 s
- ROAD3 s3109 ca_tbl_full x1: t = 275 s, error 567 -> 15 m; time to reach 4200 -> 1102 s
- ROAD3 s3109 fixed_threshold x1: t = 275 s, error 567 -> 15 m; time to reach 4200 -> 1102 s
- ROAD3 s3110 ca_tbl_full x1: t = 4632 s, error 266 -> 15 m; time to reach 4200 -> 4200 s
- ROAD3 s3110 fixed_threshold x1: t = 4638 s, error 268 -> 16 m; time to reach 4200 -> 1790 s
- ROAD3 s3116 static_2p4 x1: t = 250 s, error 547 -> 17 m; time to reach 4200 -> 2668 s
- ROAD3 s3119 static_2p4 x1: t = 5192 s, error 57 -> 9 m; time to reach 4200 -> 2228 s
- ROAD3 s3123 poucet_fusion x1: t = 5118 s, error 54 -> 11 m; time to reach 2160 -> 2148 s
- ROAD3 s3126 ca_tbl_full x5: t = 3842 s, error 1010 -> 453 m; time to reach 4200 -> 4200 s
- ROAD3 s3126 fixed_threshold x1: t = 3878 s, error 1101 -> 413 m; time to reach 4200 -> 4200 s
- ROAD3 s3128 static_2p4 x1: t = 295 s, error 624 -> 22 m; time to reach 4200 -> 792 s
- ROAD3 s3132 poucet_fusion x1: t = 265 s, error 512 -> 13 m; time to reach 4200 -> 1098 s
- ROAD3 s3134 static_2p4 x1: t = 248 s, error 448 -> 48 m; time to reach 4200 -> 945 s
- ROAD3 s3135 static_2p4 x1: t = 255 s, error 609 -> 28 m; time to reach 4200 -> 4200 s
- RAND3 s3103 static_2p4 x1: t = 362 s, error 325 -> 222 m; time to reach 4200 -> 1610 s
- RAND3 s3108 ca_tbl_full x1: t = 5305 s, error 67 -> 5 m; time to reach 2398 -> 2365 s
- RAND3 s3108 fixed_threshold x1: t = 5378 s, error 78 -> 19 m; time to reach 2708 -> 2548 s
- RAND3 s3128 static_2p4 x1: t = 4030 s, error 56 -> 16 m; time to reach 4200 -> 1058 s
- RAND3 s3137 poucet_fusion x1: t = 3612 s, error 4 -> 4 m **reflected a correct track**; time to reach 2150 -> 1488 s
- ROAD3F4 s3104 ca_tbl_full x1: t = 215 s, error 516 -> 16 m; time to reach 4200 -> 1500 s
- ROAD3F4 s3104 fixed_threshold x1: t = 215 s, error 514 -> 24 m; time to reach 4200 -> 1500 s
- ROAD3F4 s3104 static_2p4 x1: t = 268 s, error 642 -> 20 m; time to reach 4200 -> 1498 s
- ROAD3F4 s3104 poucet_fusion x1: t = 268 s, error 643 -> 6 m; time to reach 4200 -> 1498 s
- ROAD3F4 s3122 fixed_threshold x1: t = 232 s, error 253 -> 127 m; time to reach 4200 -> 1082 s
- ROAD3F4 s3122 static_2p4 x1: t = 238 s, error 283 -> 105 m; time to reach 4200 -> 1080 s
- CREW10 s3101 ca_tbl_full x1: t = 5718 s, error 594 -> 227 m; time to reach 4200 -> 4200 s
- CREW10 s3101 fixed_threshold x1: t = 7120 s, error 432 -> 134 m; time to reach 4200 -> 4200 s
- CREW10 s3109 poucet_fusion x1: t = 280 s, error 563 -> 39 m; time to reach 4200 -> 1085 s
- CREW10 s3112 static_2p4 x1: t = 275 s, error 580 -> 14 m; time to reach 4200 -> 2235 s
- CREW10 s3113 static_2p4 x1: t = 5262 s, error 85 -> 31 m; time to reach 1222 -> 1222 s
- CREW10 s3114 static_2p4 x1: t = 282 s, error 654 -> 15 m; time to reach 1768 -> 1765 s
- CREW10 s3116 ca_tbl_full x1: t = 232 s, error 485 -> 66 m; time to reach 4200 -> 1442 s
- CREW10 s3116 fixed_threshold x1: t = 232 s, error 494 -> 49 m; time to reach 4200 -> 1425 s
- CREW10 s3116 static_2p4 x1: t = 272 s, error 597 -> 18 m; time to reach 1558 -> 1572 s
- CREW10 s3116 poucet_fusion x1: t = 225 s, error 497 -> 6 m; time to reach 4200 -> 1448 s
- CREW10 s3122 poucet_fusion x1: t = 255 s, error 330 -> 91 m; time to reach 4200 -> 1100 s
- CREW10 s3123 poucet_fusion x1: t = 6905 s, error 140 -> 86 m; time to reach 4200 -> 4015 s
- CREW10 s3128 static_2p4 x1: t = 298 s, error 629 -> 22 m; time to reach 4200 -> 790 s
- CREW10 s3133 poucet_fusion x1: t = 5025 s, error 99 -> 30 m; time to reach 2285 -> 2082 s
- CREW10 s3135 static_2p4 x1: t = 265 s, error 642 -> 6 m; time to reach 4200 -> 4200 s
- CREW15 s3102 static_2p4 x1: t = 248 s, error 433 -> 58 m; time to reach 4200 -> 1590 s
- CREW15 s3104 ca_tbl_full x1: t = 228 s, error 546 -> 13 m; time to reach 4200 -> 1498 s
- CREW15 s3104 fixed_threshold x1: t = 310 s, error 723 -> 61 m; time to reach 4200 -> 1498 s
- CREW15 s3104 static_2p4 x1: t = 325 s, error 781 -> 24 m; time to reach 4200 -> 1498 s
- CREW15 s3107 poucet_fusion x1: t = 5422 s, error 101 -> 25 m; time to reach 2612 -> 2490 s
- CREW15 s3112 static_2p4 x1: t = 265 s, error 527 -> 63 m; time to reach 4200 -> 2202 s
- CREW15 s3116 ca_tbl_full x1: t = 232 s, error 507 -> 18 m; time to reach 4200 -> 1425 s
- CREW15 s3116 fixed_threshold x1: t = 235 s, error 515 -> 14 m; time to reach 4200 -> 1430 s
- CREW15 s3116 static_2p4 x1: t = 238 s, error 520 -> 17 m; time to reach 4200 -> 1742 s
- CREW15 s3125 ca_tbl_full x1: t = 270 s, error 596 -> 7 m; time to reach 4200 -> 1740 s
- CREW15 s3125 fixed_threshold x1: t = 268 s, error 579 -> 9 m; time to reach 4200 -> 1732 s
- CREW15 s3128 static_2p4 x1: t = 268 s, error 555 -> 46 m; time to reach 4200 -> 792 s
- CREW15 s3132 ca_tbl_full x1: t = 228 s, error 400 -> 33 m; time to reach 4200 -> 1102 s
- CREW15 s3132 static_2p4 x1: t = 258 s, error 502 -> 22 m; time to reach 1098 -> 1095 s
- CREW15 s3134 static_2p4 x1: t = 238 s, error 412 -> 72 m; time to reach 3088 -> 988 s
- CREW15 s3135 poucet_fusion x1: t = 4912 s, error 1905 -> 1100 m; time to reach 4200 -> 4200 s
- CLUS3MUL s3119 poucet_fusion x1: t = 6680 s, error 68 -> 72 m; time to reach 4200 -> 3755 s
- CLUS3MUL s3129 poucet_fusion x1: t = 4608 s, error 197 -> 103 m; time to reach 4200 -> 4200 s

Policy-runs with a reflection: 71 of 1800; of correct tracks: 2 (budget: at most 0.001 per policy-run, i.e. 1.80 expected at most)

Counters (on runs, sum over seeds): tested / reflections / skipped (C2') / voided (C3) / blocked (C4)

| cell | ca_tbl_full | fixed_threshold | static_868 | static_2p4 | poucet_fusion |
|---|---|---|---|---|---|
| ROAD1 | 2198/1/848/151/3 | 2192/3/849/150/3 | 56/0/1/27/0 | 815/4/377/138/4 | 2388/0/880/143/1 |
| ROAD3 | 1981/10/1794/145/18 | 2024/5/1765/175/25 | 938/0/118/801/0 | 1340/7/970/401/16 | 2176/4/1493/108/11 |
| CLUS3 | 1884/0/3682/736/0 | 1817/0/3746/783/0 | 1357/0/184/1075/21 | 1774/0/3775/1733/0 | 1752/0/3821/342/0 |
| RAND3 | 2358/1/1213/250/5 | 2280/1/1244/233/3 | 457/0/141/400/0 | 1018/2/784/258/3 | 2434/1/1137/142/14 |
| ROAD3F4 | 952/1/3013/96/21 | 1030/2/2948/98/25 | 457/0/757/416/0 | 905/2/1781/198/1 | 981/1/2925/29/12 |
| CREW10 | 2088/2/1625/186/12 | 2137/2/1582/230/22 | 890/0/112/726/0 | 1490/6/825/400/1 | 2090/5/1458/113/10 |
| CREW15 | 2181/4/1557/208/24 | 2226/3/1491/322/18 | 841/0/86/632/0 | 1519/7/963/413/7 | 2069/2/1443/116/24 |
| ROAD3MUL | 2054/0/1348/694/69 | 2044/0/1352/707/90 | 938/0/118/801/0 | 1188/0/637/506/15 | 1628/0/1150/512/81 |
| CLUS3MUL | 2198/0/3368/380/1063 | 2211/0/3353/419/1058 | 1357/0/184/1075/21 | 2014/0/3523/794/823 | 1871/2/3683/405/562 |

Error > 200 m at 300 s, runs off -> on:

| cell | ca_tbl_full | fixed_threshold | static_868 | static_2p4 | poucet_fusion |
|---|---|---|---|---|---|
| ROAD1 | 2 -> 2 | 2 -> 2 | 18 -> 18 | 18 -> 18 | 1 -> 1 |
| ROAD3 | 2 -> 0 | 2 -> 0 | 6 -> 6 | 5 -> 0 | 2 -> 0 |
| CLUS3 | 0 -> 0 | 0 -> 0 | 0 -> 0 | 0 -> 0 | 0 -> 0 |
| RAND3 | 2 -> 2 | 2 -> 2 | 15 -> 15 | 16 -> 16 | 2 -> 2 |
| ROAD3F4 | 1 -> 0 | 2 -> 0 | 8 -> 8 | 2 -> 0 | 1 -> 0 |
| CREW10 | 1 -> 0 | 1 -> 0 | 4 -> 4 | 6 -> 1 | 3 -> 0 |
| CREW15 | 4 -> 0 | 3 -> 1 | 6 -> 6 | 7 -> 1 | 0 -> 0 |
| ROAD3MUL | 0 -> 0 | 0 -> 0 | 6 -> 6 | 0 -> 0 | 0 -> 0 |
| CLUS3MUL | 0 -> 0 | 0 -> 0 | 0 -> 0 | 0 -> 0 | 0 -> 0 |

Unjudged arms, paired mean on - off time to reach (s) [95 %]:

| cell | static_868 | poucet_fusion |
|---|---|---|
| ROAD1 | +0 [+0, +0] | +0 [+0, +0] |
| ROAD3 | +0 [+0, +0] | -158 [-381, -0] |
| CLUS3 | +0 [+0, +0] | +0 [+0, +0] |
| RAND3 | +0 [+0, +0] | -17 [-50, +0] |
| ROAD3F4 | +0 [+0, +0] | -68 [-203, +0] |
| CREW10 | +0 [+0, +0] | -234 [-518, -10] |
| CREW15 | +0 [+0, +0] | -3 [-9, +0] |
| ROAD3MUL | +0 [+0, +0] | +0 [+0, +0] |
| CLUS3MUL | +0 [+0, +0] | -11 [-33, +0] |

Designs compared, mean time to reach difference (s) [95 %], off and on:

| cell | ours - threshold off | on | ours - 2.4 only off | on |
|---|---|---|---|---|
| ROAD1 | +17 [-0, +50] | +17 [-0, +50] | -976 [-1360, -601] | -834 [-1207, -485] |
| ROAD3 | +64 [-7, +202] | +57 [-7, +180] | -221 [-630, +171] | -47 [-216, +137] |
| CLUS3 | +0 [-1, +2] | +0 [-2, +2] | -10 [-19, -2] | -10 [-18, -2] |
| RAND3 | -119 [-297, +5] | -115 [-296, +6] | -927 [-1286, -598] | -786 [-1107, -489] |
| ROAD3F4 | -4 [-14, +6] | +74 [-12, +236] | -152 [-366, -7] | -73 [-337, +160] |
| CREW10 | +1 [-1, +4] | +2 [-1, +5] | -216 [-495, +42] | -151 [-318, -28] |
| CREW15 | +5 [-2, +16] | -72 [-231, +14] | -254 [-625, +103] | -148 [-358, -7] |
| ROAD3MUL | -112 [-284, +0] | -112 [-284, +0] | +288 [-133, +716] | +288 [-137, +713] |
| CLUS3MUL | +0 [+0, +0] | +0 [+0, +0] | -29 [-246, +158] | -29 [-246, +158] |
