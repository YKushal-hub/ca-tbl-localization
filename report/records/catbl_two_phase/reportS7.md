# reportS7 - probe finder contacts on A_cur (S7)

Source: commit ac7a0828f in /home/kushal/ns/catbl-2phase (local, no push). Data: diag_A/S7/runs/ (30 runs A_cur FT, seeds 9116-9125, keys 1-3, 1800 s, `--shadowFinderContact=true`).
Scripts: diag_A/S7/anS7.py, anS7b.py, anS7c.py. Times in this file are simulation seconds.

## 1. The flag

`--shadowFinderContact` (default off, log-only). Writes `shadowfinder_<arm>_seed<N>.csv`, one row per subject-cycle (nodes 2-5; tag 0 NOT logged, see caveats).
Columns: t, node, nearFinderM, nearFinderId, nF868/nF2p4/nFUwb (finders within each tier's nominal reach), nearGwM, activeTier, preempt, errM, hadFix, traceSigma, then for each of tier 868/2p4/uwb: poll (rangeS entered), dead, duty, still (early returns), keepF/keepG (finders/gateways in the poll set = heard on the mesh), blk (finder reply blocked), notRcv (finder polled, no usable range), noEnt (finder replied, no position entry, dropped), delF/delG (finder/gateway ranges delivered to the filter), delFNlos (delivered finder ranges tagged NLOS).
Code: globals and S7Idx/S7Cyc near line 2327; counters inside the subject `rangeS` lambda (~12940-13130); delivered counts after `shadowRow` (~13340); writer `s7Write` before `std::ofstream trace` (~9560) called at the subject trace row (~14114).

Reach values (the "nominal" ones the engine's coverage label uses): `dep.nominalRangeM` = 868 MHz 3000 m, 2.4 GHz 900 m, UWB 30 m (ca_tbl_causal_sim.cc:266-268). They are NOT a reception gate (comment at line 164: the physics engines decide). `--uwbCoverageIncludesFinders` (specProfile, line ~16672) counts finders within `nominalRangeM[UWB]` = 30 m. Distances use the true positions the ranging poll itself uses (`anchorPosById`, `sb.pos`).

Byte identity (60 s, A_cur and B_cur, FT and W8, 12 runs per row of the matrix): REG-B binary (pilot_J/bin) vs new binary flag off: identical (diff -rq ignoring run_id.txt and run.log; run.log identical after path normalisation). Flag on vs off: identical except `shadowfinder_*.csv`. In addition the 30 measurement runs (flag on) reproduce the pilot_Q A_cur FT A5 exactly on 30 of 30.

## 2. How finders move in A_cur

A_cur = specProfile defaults + 5 km box. specProfile table (ca_tbl_causal_sim.cc:19224-19252): boxHalf 5000, baseCampFrac 0.9 (camp at about (4500, 4500)), nFinders 2, searchLaunchOnLoss 300 s, finderMode 2 (two-phase search), finderTasking pairs. (B_cur overrides to finderMode 1 and a 750 m box.)
- Speed: `--finderSpeed` unset, so finders walk at `--speed` = 1.2 m/s (default 19401; passed at 25376-25378). Step = finderSpeedMps * dt (12239).
- Until 300 s of no gateway contact the party stands at camp (hold branch 11882-11900).
- Mode 2 phase 1 sweeps an expanding spiral from the last known position (11964, `finderMode == 2 && dep.hasBaseCamp`), phase 2 converges on the system's position ESTIMATE of the tasked lost node, standing off 8 m (12237-12246; mode 1 at 12265).
- Both finders start together at the camp, so at 1.2 m/s they can cover at most 1800 * 1.2 = 2.16 km in the whole run.

## 3. Measured geometry (30 runs, 120 subject-runs, 86,400 subject-cycles)

- Nearest finder to a subject: min 1856 m, 1st percentile 2223 m, median 4647 m. Cycles with a finder within 30 m: 0. Within 900 m: 0. Within 1500 m: 0. Within 3000 m: 7311 (8.5 %).
- Nearest gateway: within 3000 m on 73.9 % of cycles, within 1500 m on 2.2 %, never within 900 m.
- Per subject-run minimum nearest-finder distance: min 1856, median 3802, max 5831 m.
- Active tier over all cycles: 868 MHz 17.5 %, 2.4 GHz 82.5 %, UWB 0 %. Both LoRa tiers are polled EVERY cycle (868 as floor, 2.4 as active), so poll counts are 86,400 on each.

## 4. Sizing (items a-e)

### a. Cycles with at least one finder within ToF reach
- 2.4 GHz nominal reach (900 m): 0 cycles. UWB (30 m): 0 cycles. So (i) delivered and (ii) err <= 25 m are both 0 of 0. The question has an empty population on A_cur in 1800 s.
- Using the 868 nominal reach (3000 m) as the only reach any finder ever satisfies: 7311 cycles. Of these a finder range was delivered on 2486 (34.0 %), and errM <= 25 m on 3737 (51.1 %).
- Delivered finder ranges overall: 13,664 cycles (15.8 %): 13,159 of them on 868, 758 on 2.4 GHz, 0 on UWB. They arrive at finder distances of 1.9-6+ km (LoRa ranging, not short-range ToF): at 5-6 km 2023 of 24,101 polled 868 cycles still delivered.
- Of the 10,550 cycles with err <= 25 m only 2357 had a finder range delivered that cycle.

### b. Missed contacts (finder in reach, no finder range delivered on any tier)
Reach 900 m and 30 m: empty. Reach 3000 m (4825 missed of 7311):
| reason | cycles | share |
|---|---|---|
| 868 poll skipped by the shared 868 duty cap (`SharedDutySkip`, DD 56) | 3489 | 72.3 % |
| finder polled, no usable range (link loss / beyond real reach) | 812 | 16.8 % |
| finder not heard on the mesh (not in any poll set) | 496 | 10.3 % |
| finder reply blocked by the finder's own duty (DD 60) | 28 | 0.6 % |
| wrong tier active / asleep / preempted / NLOS-dropped / no entry | 0 | 0 % |
Over ALL cycles the same split is 57.5 % duty skip, 26.1 % not heard, 16.3 % no usable range. Duty skips total 42,174 of 86,400 subject 868 floor polls (49 %); the 2.4 GHz tier is never skipped. "Wrong tier" cannot occur here because both LoRa tiers are polled every cycle and no finder ever reaches UWB range.
So the pool a CA rule could capture is not a tier-selection pool. It is the 868 duty budget (72 %), a legal/modelled cap that a rule could only get around by spending airtime the model does not allow (or by reallocating it from gateway polls), plus channel loss.

### c. What a delivered contact adds (finder within 3000 m, matched by 250 m distance bin and by the subject's state now)
Number of err <= 25 m cycles in the next 10 cycles:
- subject currently > 25 m: delivered vs missed differ by +0.08, +0.16, +0.05, +0.00 (bins 2000-3000 m); weighted uplift +0.038 cycles per missed contact (n = 2182 missed contacts).
- subject currently <= 25 m: delivered vs missed differ by 0.00 (it stays at 25 m either way, 10.0 of 10).
Rising edges into <= 25 m: 66 in total over 120 subject-runs (0.55 per subject-run). In 65 of 66 a gateway range was delivered in the 3 cycles up to the edge; in 35 a finder range was too, in 30 not, in 1 a finder alone. Finder ranges are not what produces the locks on A_cur; the 3 gateways do.

### d. dA5 on A_cur if every missed contact were captured
A5 pools 5 workers; subjects are 4/5 of it, so subject-cycle fractions are multiplied by 0.8.
- Realistic: 0.038 * 2182 / 86,400 * 0.8 = about +0.0008 (the 10-cycle windows overlap, so this is if anything high).
- Hard ceiling (every missed in-reach cycle with err > 25 m became a 25 m cycle): 2334 / 86,400 * 0.8 = +0.0216 pooled. Per seed: 9116 0.032, 9117 0.049, 9118 0.000, 9119 0.018, 9120 0.040, 9121 0.059, 9122 0.000, 9123 0.009, 9124 0.001, 9125 0.008. Even the ceiling exceeds +0.04 on only 3 of 10 seeds and is 0 on 2.
- A5 of the subjects on these runs is 0.122 (4-subject pool).

### e. Energy and causal inputs of the rule "escalate to the tier whose finder is predicted within reach"
- A rule keyed to 2.4 GHz (900 m) or UWB (30 m) reach never fires on A_cur: no finder gets within 1856 m. dE = 0 and dA5 = 0 by construction.
- A rule keyed to 868 reach (3000 m) needs no escalation: 868 is already polled every cycle as the floor. Its only possible lever is more 868 airtime, which the duty cap (72 % of missed contacts) forbids.
- Cost scale from the data (mean subject): j_868 4.38 J, j_2p4 6.46 J, j_uwb 0.70 J, totalJ 11.55 J per run. One more 868 poll per cycle for the 4825 missed cycles would cost about 4825 / 120 = 40 polls per subject-run; at j_868 / 720 = 6.1 mJ per floor cycle about 0.24 J per subject-run (a 5-worker mean of about +0.2 J), but it is not available under the cap. A UWB escalation would cost the UWB rate of 0.7 J over 1.8 cycles, i.e. on the order of 0.4 J per UWB cycle.
- Causal and legitimate inputs: finder beacons heard on the mesh (the subject's neighbour tables, `keepF`), the last finder range and the finder's reported position (the table entry, `fe`, which the pseudo-anchor code already uses), and the finder tasking/path as a system assumption (finders converge on the lost node's estimate at 1.2 m/s). Not legitimate: `finderPos` or `anchorPosById` truth positions (this log uses them for geometry only).

## 5. Verdict

NO. The lever is not worth building on A_cur.
- No finder is ever within 1.8 km of a subject in 1800 s (two searchers at 1.2 m/s from a camp 4.5-5 km away). The 2.4 GHz and UWB "finder in reach" populations are empty, so a rule to escalate toward them never fires.
- The only finder contacts are long-range 868 MHz LoRa ranges. 72 % of the ones that are missed are 868 duty-cap skips and 17 % channel loss; none is a tier choice.
- Delivered finder ranges add about +0.04 25 m-cycles per missed contact in the next 10 cycles. Realistic dA5 is about +0.001 per seed; even a perfect capture of every missed in-reach cycle gives at most +0.022 pooled and above +0.04 on only 3 of 10 seeds.
- Locks on A_cur come from gateways (65 of 66 entries into <= 25 m).
The +0.04 per seed edge needed to dominate the +-0.1 per-key lottery is not there. I propose no rule and no code hook.

## 6. Caveats
- Nearest-finder distance only is logged, not a per-finder distance or the id of the finder that answered. With two finders that start together and share tasking, the second finder is at least as far, so every "finder within X" count is a lower bound on how far the real contact is; the zero populations at 900 m and 30 m are exact.
- Tag 0 is not logged (it is at 25 m on 709 of 720 cycles and 3-4 km from any subject, so it has no recoverable misses).
- Tier "reach" counts use nominal ranges; the engine delivers finder ranges well beyond them (868 up to 6+ km), so the 3000 m cut is a convention, not a physical limit.
- "Filter rejection" is not visible from the poll code; delivered ranges are counted as delivered. NLOS flag counts are in the delFNlos columns.
- The next-10-cycle comparison is observational, matched on distance and current state only.
