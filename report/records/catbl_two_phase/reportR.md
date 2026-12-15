# reportR: radio-neutral energy levers on A_cur, and alternative mechanisms (code reading plus cheap measurements; no behaviour change)

Data: two FT runs per config, 1800 s, seed 9056 keys 1-2, `--subjectEnergyBuckets=true` (diag_A/R/, brk.py, brk.txt; the flag only adds columns to subject_summary.csv); deployment and traces of the same runs; the 100 FT A_cur traces of pilot Q (pilot_Q/tars) for the headroom counts; reportQ, reportQ2 for earlier results.

## 1. What a node's totalJ is made of

`totalJ` is the sum over the three tiers of one `TierEnergyAccount` (tx, rx, cad, idle, sleep joules; `ca-tbl-energy-model.cc` 757-770). It is RADIO ENERGY ONLY: there is no IMU, MCU, GNSS or display term anywhere in the energy model (every billing entry point is a radio call, listed below). Measured breakdown (FT, mean of 2 keys; tag 0 n = 2, subjects n = 8; J per worker-run):

| config / class | totalJ | TX | RX | CAD | idle | sleep |
|---|---|---|---|---|---|---|
| A_cur tag 0 | 19.03 | 7.08 (37%) | 11.90 (63%) | 0.020 | 0.026 | 0.004 |
| A_cur subjects | 9.83 | 4.98 (51%) | 4.81 (49%) | 0.020 | 0.011 | 0.004 |
| B_cur tag 0 | 18.45 | 9.03 (49%) | 9.38 (51%) | 0.020 | 0.024 | 0.004 |
| B_cur subjects | 10.88 | 8.63 (79%) | 2.21 (20%) | 0.020 | 0.017 | 0.004 |

By tier (J): A_cur tag 0: TX 868 3.78 / 2.4 3.29; RX 868 0.72 / 2.4 5.90 / UWB 5.29. A_cur subjects: TX 868 3.67 / 2.4 1.32; RX 868 0.58 / 2.4 4.23. B_cur subjects: TX 868 5.51 / 2.4 3.12; RX 868 0.82 / 2.4 1.39 (full table in R/brk.txt). CAD + idle + sleep together are 0.05 J (0.3-0.5% of totalJ).

Billing sites (ca_tbl_causal_sim.cc unless named; subject site / tag-0 site):

| component | what is billed | site |
|---|---|---|
| ranging exchange on the active tier and on the 868 floor: wake (idle), poll TX per addressed anchor, reply RX window or RX timeout per non-responder | the bulk of TX and RX | `AccountRangingExchange` energy-model 546-671; called 13163 / 14684 (relays 5250, 5481, 15275; finders 4275, 9347 bill the FINDER's own ledger) |
| CAD + wake before a poll | 0.1-0.2% | `AccountCad` energy-model 511; 12934 (inside `rangeS`), 14306; also the veto / preempt paths 13228-13266, 14862-14874 |
| escalation handshake TX + RX | small | `AccountEscalationHandshake` energy-model 673; 13199 / 14820, 16339, 16393 |
| edge uplink: the ranges of the cycle sent to the gateway edge server, 2.4 GHz / UWB only | TX | `AccountFrameTx` 13181 (subjects), 14706 (tag 0), tally `EdgeUplinkTally` 9887 |
| edge downlink: the fix returned to the node, on a cycle with a fix | RX | `AccountEdgeServerDownlink` energy-model 526; 13800 / 16041 |
| beacon reception and search windows: RX for each delivered MAC frame, plus an RX window `min(dt, beaconPeriod) x searchDutyFrac` whenever the awake tier has no neighbour | RX | `AccountListen` 13911, 13919 / 16566, 16611 |
| mesh rebroadcast of other nodes' floods | TX | `AccountTx` 13893 / 16538 |
| triggered updates, last gasp | TX | `AccountMacFrameTx` 13830, 13854 / 16096, 16122 |
| sleep of the tiers not awake this cycle | sleep current | `AccountSleep` 13929 / 16617 |
| GrantGossip MAC (tier 1 only) | TX, CAD, RX | 1546-1555 |
| MAC beacon / discovery TX | NOT BILLED ("like every MAC beacon, it is not billed in joules", sim line 22359) | - |

Sizes I could measure. Edge uplink TX: from the run.log tally, airtime x 24 mA x 3.3 V: A_cur tag 0 0.21 J (1.1%), subjects 0.024 J (0.2%); B_cur tag 0 0.46 J (2.5%), subjects 0.49 J (4.5%). Edge downlink RX: not logged; my estimate 0.2 mJ per fix cycle on 2.4 GHz (SF7, 800 kHz, 12 bytes: 8.4 ms RX at 23 mW; about 0.9 mJ if the fix tier is 868) times fixCycles (A_cur tag 0 352, subjects 43; B_cur tag 0 624, subjects 606): A_cur tag 0 0.07-0.3 J, subjects ~0.01-0.04 J; B_cur 0.12-0.55 J. CAD + idle + sleep: 0.05 J. The RX column mixes reply windows / timeouts, beacon listening, search windows and the downlink; the instrumentation does not split it and I did not add any (that needs a counter, a code change). For the A_cur subjects the 2.4 GHz RX of 4.2 J is the largest single item; it is reply RX plus timeouts for polling anchors that do not answer plus listening.

## 2. Which components are radio-neutral

Definitions checked in the code. (a) filter inputs: ranges from `rangeTier` / `rangeS`, relays, finders' reported positions. (b) shared state: the engines are shared by all nodes (7967-7972); every `ProcessTransmission` registers the transmission in the interference registry (`lora-2p4-physics-engine.cc` 574: a nominal on-air interval, SF, bandwidth, power, position; later evaluations at overlapping times read it as interferers) and updates the per-link hidden-Markov NLOS state and the correlation engine (333-353; the Markov transition probability is proportional to the time since the link's last evaluation); MAC frames change neighbour tables; `ArmDutyCycle` updates the 868 MHz duty ledger. (c) RNG: with `--rngKeyed` (set by `--specProfile`, table line 19001) each draw is a hash of (seed, band, tx, rx, time ns, occurrence, draw index) (`lora-distribution-sampler.cc` 88-112); the occurrence counter counts evaluations of the SAME link at the SAME instant, so a skipped poll never shifts another link's draw. It does change the Markov state (the next evaluation sees a longer dt, hence a different transition probability) and removes an interference-registry entry. (d) errM is `hypot(ds.estX - truth)` with `ds` the node's own `CaTblPolicy::Step` decision (subjects 13708, tag 0 16739): the node's ONBOARD estimate. The edge server is only a billing/tally object (`edgeUp` has counters, no estimate) and no edge-side estimate is simulated.

| component | (a) filter input | (b) shared state | (c) RNG / keyed state | (d) A5 estimate | verdict |
|---|---|---|---|---|---|
| ranging TX/RX, active tier and floor | yes | yes (registry, Markov, duty) | Markov dt | yes | NOT neutral |
| search window / beacon RX | indirectly: neighbour tables define the poll set | tables | no | via polls | NOT neutral |
| mesh rebroadcast, triggered updates, handshake | no direct, but relayed entries, grants and escalations ride on them | yes (MAC occupancy) | MAC streams | indirect | NOT neutral |
| CAD / idle / wake | no | LBT is not modelled as contention for ranging polls (energy only) | no | no | neutral in the simulator; 0.05 J |
| sleep | no | no | no | no | neutral; 0.004 J |
| edge uplink TX (13181, 14706) | no (tally only) | no (`AccountFrameTx` bills energy and `ArmDutyCycle`; 2.4 GHz has no duty cap; it is not an engine call, so it does not enter the interference registry) | no | no (A5 reads the onboard estimate) | neutral IN THE SIMULATOR; see section 3: NOT acceptable to cut |
| edge downlink RX (13800, 16041) | no (the node's estimate is its own EKF) | no | no | no | neutral in the simulator; same objection |
| tag-1 floor / UWB reply RX not billed under the edge server | already free | - | - | - | - |

## 3. Radio-neutral components: size, possible information-driven rule, legitimacy

| component | J per worker-run A_cur (tag 0 / subject) | B_cur (tag 0 / subject) | information-driven rule | legitimate? |
|---|---|---|---|---|
| edge uplink TX | 0.21 / 0.024 | 0.46 / 0.49 | send only when the estimate or the range set changed by more than k sigma (delta-compression) | NO as a saving that A5 cannot see. The uplink is how the operator learns the position; A5 here is the node's own filter, which is unaffected by suppressing it, so the saving would be invisible to the metric and would silently degrade what the rescue team sees. An honest metric needs an edge-side estimate (the estimate the edge computes from received ranges) and its error against truth; it is not simulated. Dropping every uplink would "improve" E by 0.2-0.5 J with zero A5 effect while making the operator blind; delta-compression could be acceptable only if the edge-side error is measured and shown not to grow, which needs new code to model it. |
| edge downlink RX | ~0.1-0.3 / 0.01-0.04 | ~0.1-0.5 / 0.1-0.5 | skip the downlink when the node's own filter already holds a fix | same issue: the downlink is how the operator-side result reaches the worker; the node does not use it. Not acceptable without an edge-side metric. |
| CAD + idle + sleep | 0.05 | 0.05 | none (they are the floor cost of keeping radios available) | negligible; no honest rule |

So the radio-neutral part of totalJ is at most 1-5% (uplink + downlink + CAD/idle/sleep) and the only large pieces of it are exactly the ones whose suppression would game the metric. There is no radio-neutral lever that is both material and legitimate. The remaining 95-99% of energy is ranging exchanges and listening, which are the radio.

## 4. Brute force: what K per seed makes "all 20 seeds >= -0.0025" likely at true effect 0 and key-level SD 0.10

Per-seed SE = 0.10 / sqrt(K); P(seed passes) = Phi(0.0025 sqrt(K) / 0.10) = Phi(0.025 sqrt(K)); P(all 20) = that to the 20th power.

| K per seed | P(one seed) | P(all 20) |
|---|---|---|
| 10 | 0.53 | 3e-6 |
| 50 | 0.57 | 1.3e-5 |
| 200 | 0.64 | 1.3e-4 |
| 1000 | 0.79 | 0.008 |
| 5324 | 0.966 | 0.50 |
| 10475 | 0.9947 | 0.90 |

K = 10475 keys per seed for P(all 20) >= 0.9: 20 seeds x 10475 x 2 arms = 419,000 runs; at 20 s per A_cur run, 6 in parallel, that is 388 h = 16.2 days of wall clock (8.2 days for P = 0.5). If the true effect were +0.0025 / +0.005 / +0.01 instead of 0, K = 2619 / 1164 / 419 (97 h / 43 h / 16 h at the same rate). Conclusion: the brute-force route is not practical at true effect 0, and an effect of about +0.01 or more would bring it to about a day. Note it applies only to a diverging (lottery) variant; a bit-identical variant has SD 0 and needs no K.

## 5. Alternative mechanisms that could make A_cur beat FT on every seed

Two facts constrain every candidate. (i) Any change in the ranging polls makes every node's trajectory diverge (reportQ2: 400 of 400 subject-runs, tag 0 in 100 of 100 keys), key SD about 0.10. (ii) A candidate must therefore either keep every node bit-identical while saving energy, or give an accuracy edge of roughly +0.04 or more per seed to dominate noise at K = 50 (SE 0.014).

Measured facts about A_cur that decide the headroom (from the pilot-Q FT traces, 100 runs, and the deployment):
- Tag 0 is at 25 m on 709 of 720 cycles (98.5%); it has only 10.8 lost cycles per run, 78% of them with >= 3 ranges. The most tag 0 can add is +0.003 (10.8 / 3600).
- Subjects are at 25 m on 85.8 cycles per run (12%); 634 lost cycles each. Pooled A5 is about 0.29, of which 0.197 is tag 0 and 0.095 the four subjects.
- Geometry: A_cur has 3 gateways on the edge of the 10 km box (e.g. (-4000, 2750)); the median distance from a subject to its nearest gateway is 1.9-3.9 km, the median number of gateways within 3 km is 0-1, and no subject is ever within 1 km of tag 0 (median distance 3.0-4.4 km; 0.0% of cycles within 1 km). In B_cur every subject has all 3 gateways within 1-2 km, and 0-7% of cycles within 156 m of tag 0.
- Subject cycles with >= 3 ranges: 66.5 per run, of which 53.6 are lost (error median 1.7 km, 4% within 200 m, 2% within 50 m, hadFix = 1 on all of them, trace P median 2.5e6 m^2). The ranges are there but are not precise enough (868 MHz RSSI ranges, about 50% of distance in error; ToF reaches only about 156 m): the cycle gives a fix, the fix is kilometres off. A free, perfect filter recovering every one of those cycles would add +0.062 (4 x 53.6 + 8.4 over 3600 cycles); the part within 200 m of the truth is 4% of that, i.e. about +0.0025.

Candidates, each against the two facts:

| # | mechanism | hooks | expected dA5 / dE on A_cur (how estimated) | B_cur pass | cost | verdict |
|---|---|---|---|---|---|---|
| S1 | Make the shared state causal-local: a skipped poll still registers its slot in the interference registry | `RegisterActiveTransmission` lora-2p4-physics-engine.cc 574 (and the 868 / UWB engines) | not an edge: the registry entry models an actual on-air transmission (interval, SF, bandwidth, power, position) that later overlapping evaluations treat as an interferer; a reserved but unused TDMA slot radiates nothing, so registering it would add interference that does not exist, which would be the same kind of fraud as a ghost poll (it would degrade other nodes' links to preserve a trajectory). What IS physically wrong in today's engine is the other half: the hidden-Markov and correlation state advance only when a link is evaluated (333-353), so the channel realisation depends on the poll pattern; a real channel evolves with time regardless of polls. Making that state poll-independent (evaluate lazily with a bridge distribution or advance every link each cycle) is a fidelity fix, honest, and removes that coupling. It does not remove the information coupling (a subject's changed estimate reaches tag 0 through relayed ranges and finder entries), which dominated: tag 0's first divergence was errM/estX in 26-38 of 100 keys, macEvals (channel/MAC) in 16-24, covariance 16. dA5 stays a lottery with a smaller SD, mean effect set by the removed ranges (-0.014 to -0.031 in W10-W12) | would keep B_cur's pass (B_cur has little veto activity) but re-baselines every earlier result | medium-high (engines, and a new baseline for FT) | Low value: does not produce an edge; at best reduces SD |
| S2 | Reallocate energy: spend more on lock-enabling moments (UWB or 2.4 GHz when a finder / gateway is near), save on dead cycles | policy escalation block ca-tbl-policy.cc 3159-3375; reach gates 3220-3245, 3318-3350 | The lock moments are finder passes. FT already sits on 2.4 GHz (80% of subject cycles) because trace P is millions, so it is already "spending" there; the only additional spend is UWB at 0.5 J per cycle (reportL: the 1.42 J B_cur saving buys at most about 2.8 UWB cycles and recovers at most about 2 locked cycles; A_cur subject locks need 3 anchors, which UWB's range of tens of metres does not supply). Dead-cycle savings are the DV-1 vetoes that cost -0.014 to -0.031 (reportQ2). Estimate: dA5 about 0 (+0.001 from the 2 recovered cycles), dE as W12 -0.06 to -0.13 J, lottery SD 0.10 | not changed | low | Not an edge; refuted by reportL plus the DV-1 pilots |
| S3 | Peer / relay assistance: tag 0 or other workers as anchors or relays for subjects | `relayedRanging`, `relayChain`, `subjectRelayChain`, `maxRelayDepth=2`, `peerSplitCi` (all already on in spec_profile for both arms); C5 admission, run.log "C5 relayed measurements: admitted 0, A2(depth) 56"; sparse DC-11 case B (anchor + peer) 29 per run | Impossible on A_cur by geometry: the nearest worker is 3.0-4.4 km from every subject and never within 1 km (2.4 GHz reach about 156 m); the relay-node traces in run.log show subject estimates with trace P of 1e6-2e7 m^2 and errors of 1.9-4.1 km, so there is nothing precise to relay. On B_cur workers are within 156 m on 0-7% of cycles, and relays are already on in FT. dA5 about 0 | n/a | n/a | Refuted for A_cur |
| S4 | Filter-only (reseed, mirror handling, covariance recovery) | RS-2 `--caFilterReseed` (86fc5dcc8), ekf5 | Bound measured above: lost cycles with >= 3 ranges are 53.6 per subject-run but the filter's fix on them is km-off because the ranges are poor (868 RSSI); only 4% are within 200 m of truth. Upper bound for a free perfect filter +0.062; realistic +0.0025 or less (pilot M2: corrected reseed harmless, rarely fires). reportM's claim (A_cur subjects measurement-limited) is confirmed by this count and refined: the subjects are range-quality-limited more than range-count-limited (66.5 cycles per run with >= 3 ranges, 13 of them within 25 m) | unchanged | n/a | Confirmed unlikely: no +0.04 here |
| S5 | Extend 868 MHz reach on lost cycles (higher SF for the floor poll, ADR style), or more power on probe cycles | `ProcessTransmission(..., sf, ...)` call sites 14250 / 14320 (`phy[0].sf`); duty ledger `SharedDutySkip` 14119 | A_cur has 3 gateways 1.9-3.9 km from the subjects, so a gateway-only fix needs all three at once, which needs a reach of about 5-6 km; each SF step doubles airtime and the 2.5% duty cap (about 62 ms of airtime per 2.5 s cycle, averaged) allows roughly one SF10 poll (about 0.4 s) every 6 cycles and one SF12 poll every 20 or more cycles (my arithmetic, not measured). And RSSI ranging gives 50% distance error: even three 868 ranges give a km-off fix (the 53.6 lost cycles above), so more 868 reach adds fixes but not 25 m cycles. dA5 about 0 | not tested | medium (new SF knob plus duty accounting) | Refuted for a 25 m metric, though it would change coverage |
| S6 | Tag 0: close the last 10.8 lost cycles | - | +0.003 at most | - | - | Negligible |
| S7 | Finder contact: use the finders (the only mobile ToF anchors in A_cur) better, e.g. escalate or hold 2.4 GHz / UWB only while a finder is in ToF reach, and spend nothing elsewhere | finder pseudo-anchor paths 14420-14470 and 13xxx, digests (`N.21`), tasking MS-1 | The only mechanism in the data that makes a subject lock is a finder passing within ToF reach (25 m cycles on subjects are 12%). A CA rule tied to finder proximity could raise lock time and save energy elsewhere, but I cannot size it from existing data: the traces do not log finder-to-subject distance or whether a finder range existed on lost cycles. A bounded estimate needs one shadow measurement (see below). Because it changes polls it re-rolls the lottery, so it would need a gain of +0.04 (about +36 locked cycles per subject, +75% of the subject lock time) to show per seed at K = 50 | unknown | medium | Only candidate with a physical story, unsized |

Ranking (by plausibility of reaching +0.04 or exact parity, then cost):
1. TP-2 alone (L=3, R=6, D=10) as a parity design: bit-identical to FT on A_cur (6 of 6 checked keys equal to 9 digits; all 100 pilot-Q keys with zero tag-0 exits would also be bit-identical to FT by construction when DV-1 is off) with B_cur still cheaper on every seed (-1.34 J, R1 10 of 10 on the dev seeds). This gives dA5 = 0 exactly and dE = 0 on A_cur: it satisfies "never worse" but NOT dE < 0 strictly on A_cur.
2. S7 (finder-contact reallocation), only after the shadow measurement.
3. S1 (channel-state decoupling) as an infrastructure fix.
4. S2, S5, S4, S3, S6 are refuted or negligible by the numbers above.

Recommendation (at most two to build): (1) Do not build another A_cur energy mechanism blind. Build one measurement flag first, default off and log-only, like `--shadowFloorVeto`: per subject-cycle, the distance to the nearest finder and to each gateway, the number of finders within ToF reach (156 m on 2.4 GHz), and whether a finder range reached the filter; this sizes S7 (how many lost subject cycles had a finder in reach, how many 25 m cycles are finder-driven) at zero risk to the trajectories. (2) Only if that measurement shows that most lost cycles have no finder in reach (my expectation, from the geometry) conclude that A_cur parity is the achievable claim: TP-2 gives dA5 = 0 exactly and dE = 0 on A_cur, dE < 0 on B_cur on every seed; the owner's strict "every seed, both configs, dE < 0" cannot be met on A_cur by any radio-neutral route, and a radio route costs a lottery that brute force can only beat at about 16 days of compute at true effect 0. If the owner nevertheless needs dE < 0 strictly on A_cur, the only honest source I found is S1 (fidelity fix) plus DV-1 W12, which still loses -0.014 dA5 on average; I do not recommend building it.

The estimates in this section are mine: the geometry, the 25 m counts, the >= 3-range counts and their error quantiles are measured on the pilot-Q FT A_cur traces (100 runs) and the deployment files; the effects attributed to S1, S2, S5 and S7 are not measured.
