# TIER-ABLATION — pre-registration (committed before the first measurement run)

**Why.** PREREG_UWB_OFF measures what the UWB tier adds. This registration removes the other two tiers one at a time, on the same nine emergency
cells and seeds 2401-2420, so the three ablations can be read side by side against FULL (the ca_tbl_full runs of the UWB-off campaign).

| variant | node has | how it is run |
|---|---|---|
| FULL | 868, 2.4, UWB | `ca_tbl_full` from the UWB-off campaign |
| no UWB | 868, 2.4 | `--maxActiveTier=2` (UWB-off campaign) |
| no 2.4 GHz | 868, UWB | arm `ca_tbl_two_tier` (existing; LIMITS L2 measured it on other scenarios) |
| no 868 MHz | 2.4, UWB | NEW arm `ca_tbl_no868` (DD 93), by name only |

**The no-868 arm (mirror of ca_tbl_two_tier).** The subject's policy never selects tier 1: its base tier is 2.4 GHz, it escalates 2.4 -> UWB, and demotes
UWB -> 2.4 and no lower. The subject's 868 MHz leg of the dual base is not ranged, woken or billed. Infrastructure (gateway and finder radios, the mesh
request path) is NOT touched, so the arm keeps every advantage the full arm's anchors give it, exactly as ca_tbl_two_tier does; the choices favour or
leave level the ablated arm. Default-off, selected by arm name only; with the arm not selected the binary is byte-identical (null control, gate G201).
The no-868 arm's base tier is the dearer one, so its energy will rise; that is a result, not a defect.

**Design.** One frozen binary built from the commit that carries DD 93, `dirty 0`, SHA-256 checked before every cell. Cells, flags and the 7200 s horizon are
those of PREREG_UWB_OFF (ROAD1, ROAD3, CLUS3, RAND3, ROAD3F4, CREW10, CREW15, ROAD3MUL, CLUS3MUL). Seeds 2401-2420. Per cell and seed one run per new variant
(`--arms=ca_tbl_two_tier` and `--arms=ca_tbl_no868`): 2 x 9 x 20 = 360 runs. Pairing is against FULL of the UWB-off campaign, which uses another binary;
before pairing, the independence check of LIMITS L2 is repeated (the default ca_tbl_full arm of both binaries must agree on a shared cell and seed).
Where it does not, the new binary also runs `ca_tbl_full` and pairing uses that.

## Predictions (fixed now; paired 95 % bootstrap over seeds, `camp_spec_analyse.ci`; "never" = 4200 s)
- **V1 (no 2.4 GHz, arrival).** `treach_s` of the two-tier arm minus FULL exceeds +120 s in at least 5 of 9 cells. Falsified if it does in 4 or fewer.
- **V2 (no 868 MHz, energy).** `subjJ_per_h` of no-868 exceeds FULL by at least 20 % in every cell. Falsified by any cell below 20 % or with the sign reversed.
- **V3 (no 868 MHz, arrival).** `treach_s` of no-868 minus FULL is within +/-120 s in at least 7 of 9 cells. Falsified if it exceeds 120 s in 3 or more cells; then 868 MHz
  is needed for first contact, which is the stronger finding.
- **V4 (accuracy is UWB's).** Approach error (median `errM` of tag 0 over the 48 cycles ending at `treach_s`, seeds where both runs arrived; cells with fewer than 10
  such seeds excluded) is worse than FULL by at least 1.0 m with the interval's lower bound above 0, in more cells for no-UWB than for no-2.4 and for no-868. Falsified
  if no-UWB does not have the strictly largest count.

**Reported without a prediction.** `t25_s`, `t5_s`, `A25_five`, `A250_five` for each variant minus FULL; UWB-active cycles per run; the energy of all four variants in one table.

**Completeness and abort.** Every cell and seed is kept. A run with a non-zero exit or a missing summary is a problem and is listed; more than 5 problem runs in a cell stops
the campaign. In a no-868 run any tier-1 cycle of the subject (`cycles_868` of tag 0 above zero) is a leak and stops the campaign. A Result section is appended after the
run, whatever it says.

**Not covered.** Collapse and depth scenarios; removing infrastructure radios; hardware.

## Note added 2026-12-22, after the registration and before any cell (no prediction changed)
- **Seen since.** The G201 gate run (endgame B_cur, seed 3301, 1800 s; not a cell or seed of this registration): over the five subjects ca_tbl_no868 used less energy than
  ca_tbl_full, not more, because it also loses the 868 MHz leg of the dual base, which the full arm ranges and bills on every cycle. The reasoning behind V2 ("the base tier is
  the dearer one, so its energy will rise") overlooked that leg. V2 stays as registered and is now expected to fail.
- **Leak rule, tightened.** For both new variants the analysis lists as a LEAK any transmit energy, as well as any active cycle, on the removed radio.
- **Independence check.** Nine extra runs (one per cell, seed 2401, arms ca_tbl_two_tier and ca_tbl_full) carry it; they enter no estimate. `scripts/tier_ablation_run.sh`
  and `scripts/tier_ablation_analyse.py` are committed before any cell and not edited after the first.
- **Smoke runs (also seen before any cell).** ROAD3 and CREW10, seed 3302 (outside the registration), full 7200 s, one run per new arm. ca_tbl_two_tier never brought the searcher
  within 10 m in either cell; ca_tbl_no868 did in both (1538 s and 1535 s). No active cycle or transmit energy on a removed radio. If the two-tier arm also rarely arrives in
  the registered cells, V4's no-2.4 column will be excluded cells rather than a measured error: that is a failure to arrive, not evidence of accuracy, and is reported so.

## Note added 2026-12-22, after a first campaign that is void for no-868, and before any run of the second (no prediction, seed, cell or criterion changed)
- **What happened.** The first campaign (binary c2a6454ab; 369 of 369 runs exit 0; independence check 9 of 9 cells identical) listed 40 LEAK lines: 39 no-868 runs with 868 MHz
  transmit energy above zero (one or two frames, 7.6-16 mJ, on subjects other than tag 0; `cycles_868` zero on every subject) and one no-2.4 run (CREW15 seed 2407, one subject,
  0.7 mJ). ROAD1 and ROAD3F4 had seven problem runs each, above the limit of five.
- **Cause.** Tag 0's radios are put to sleep when the mesh is set up; the other field nodes' radios start awake and first sleep at their own first step. A no-868 node could
  therefore hear, and once relay, an 868 MHz frame in the first cycle. An energy above zero shows only the nodes that relayed; nodes in the other runs were awake too, so no
  no-868 run of the first campaign is known to be clean and all 180 are void. Leaving out the listed runs is not used as a remedy.
- **Fix.** With ca_tbl_no868 only, the other field nodes' 868 MHz radios are put to sleep at the same point as tag 0's. ca_tbl_full and ca_tbl_two_tier are untouched (G201 N0r, N1r).
  G201 gains C5 (no subject transmit energy on 868 MHz, emergency flags, seed 3305), which fails on the first campaign's binary.
- **Not fixed.** ca_tbl_two_tier has the same first-cycle wake on its 2.4 GHz radio. It is an existing arm with published numbers and can only be helped by it, so it is left as it
  is; the CREW15 seed 2407 line is expected to appear again and is disclosed, not treated as a stop.
- **Verdicts seen in the first campaign.** V1 held (8 of 9 cells); V2 failed (no-868 used 37 to 48 % less than FULL); V3 failed (3 of 9 cells within 120 s); V4 failed (no cell in any
  column). The second campaign is therefore not blind.
- **Second campaign.** All 369 runs again, from one new frozen binary, with `scripts/tier_ablation_run.sh` and `scripts/tier_ablation_analyse.py` unchanged. The no-2.4 and VERIFY traces
  must equal the first campaign's byte for byte. Both campaigns are reported.
