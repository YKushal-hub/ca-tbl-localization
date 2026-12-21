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
