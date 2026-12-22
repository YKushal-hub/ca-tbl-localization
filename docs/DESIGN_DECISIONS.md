# Design decisions not specified by the project brief

**2026-09-07.** The owner's instruction: *every node carries all three bands; there is a
lost node, fixed gateways, and finder nodes; only gateways are immobile; everything else
follows from that — and **any design decision not in that brief has to be documented**.*

This file is that record. Each entry states the choice, what it was chosen over, and why
— so a reader can disagree with a specific decision instead of with the whole model.

---

## 0. The error this corrects, first

The simulator modelled **three disjoint anchor populations**, one per tier, in different
places: tier-1 gateways on a `gwGrid × gwGrid` array, tier-2 anchors ringed at 150 m
around four facility sites, tier-3 anchors ringed at 10 m around the same sites.
`Architecture.md` §140–143 specified it that way too, so this was not code drifting from
a spec — **the spec had it wrong as well.**

The system has **one population of tri-band nodes**. A tier is a choice of *which radio
to use*, not of *whom to talk to*.

**Why it mattered, concretely.** Under the old model the lost node reached UWB by
wandering near a facility. Under the corrected one, UWB (tens of metres) barely reaches
from a fixed gateway at all — measured mean UWB neighbours **0.01** with no finders. The
old topology manufactured tier-3 coverage that the architecture is supposed to *earn*,
and in doing so it hid the mechanism the whole design rests on: a finder carries tier 3
to the casualty.

**Blast radius, stated plainly.** This changes the deployment, so it changes every
result. `baseline_v7` does not reproduce under the corrected topology and is not
supposed to. The legacy model is retained behind `--topology=1` **only** so results
published before this date remain reproducible for the record; it does not describe the
system and is not a configuration anyone should run for new work.

---

## 1. Finder mobility — converge on the estimate

**Decision.** `--finderMode=1` (default): finders move toward the system's **current
position estimate** of the lost node at walking speed, standing off 8 m once inside it.

**Over:** touring the facility sites like any other field node (`--finderMode=0`), which
is what the code did when finders were first added and which produced almost no tier-3
contact (mean UWB neighbours 0.15 against 0.78 converging).

**Why.** The purpose of localising a casualty is to send someone there. A finder that
wanders is not a searcher. Critically it converges on the **estimate**, not the true
position — nobody knows the true position — so a bad fix sends searchers to the wrong
place and the cost of poor localisation appears as distance walked rather than only as a
number in a table.

**Not in the brief.** The brief says finders move; it does not say how. This is the
strongest modelling assumption in the corrected system and the one most worth arguing
with.

**Known limitation.** All finders converge on the same point. Real search teams spread
to cover an uncertainty region, so this is optimistic about contact and pessimistic about
area coverage. A dispersal model keyed to the covariance is the obvious next step.

## 2. The 8 m stand-off

**Decision.** A converging finder stops 8 m from the estimate.

**Why.** Without it the finder oscillates across the estimate every cycle, which both
looks wrong and repeatedly breaks the short-range link the approach exists to establish.

**Not in the brief. The constant is ours** and is not calibrated against anything.

## 3. Finders take the 2.5 % duty cap, not 10 %

**Decision.** `isAccessPoint = false` for finders.

**Why.** The context document is explicit that under G.S.R. 853(E) *"gateways/anchors
(your network access points) get a 10 % duty cycle budget, field nodes get 2.5 %."* A
finder is a person carrying a radio, not installed infrastructure. Getting this backwards
would hand searchers four times the airtime they are entitled to.

**Derived from the brief rather than chosen**, but recorded because it is a judgement
about which category a finder falls into.

## 4. Finders are modelled as mobile gateways

**Decision.** A finder is registered on all three tiers exactly like a gateway, beacons
on all three, and is discovered and ranged through the ordinary neighbour table. The only
difference from a gateway is that its position changes.

**Why.** It requires no special case in the ranging, energy or MAC paths, so a finder
cannot accidentally get accounting a gateway would not. It also matches the brief: the
only stated difference between the node classes is mobility.

**Consequence not in the brief.** The lost node ranges *to* finders. Finder-initiated
ranging, and finders relaying to gateways, are not modelled.

## 5. Gateway placement and count

**Decision (2026-10-03).** The default deployment is unchanged: the `gwGrid × gwGrid`
array, 3×3 over a 2 km box. Every result in `results/` that does not say otherwise used it.
The **spec configuration** (`--specProfile`) uses **eight gateways on a ring** at 0.6 of the
half-width of a 10 km square (`--nGateways=8`, `--boxHalf=5000`). That is GEO-01 stage 2's
registered **fallback**: no candidate geometry met the SAR criterion.

**The brief says 3 gateways, 5 field nodes, 5 km radius.** Three gateways at 5 km cannot
carry a SAR fix on tier 1 in this model. That is a finding, below, not a placement choice.

**Anyone quoting a gateway count should read it off `deployment.json`, not off the brief.**

### How the shape was chosen: GEO-01 (`docs/SPEC_CONFORMANCE_PLAN.md` §3.4)

The owner's decision 5 (2026-09-30): the least infrastructure that meets a registered SAR
criterion, with gateways only where a vehicle can reach.
- **The shapes** exist since 2026-10-02 (MS-2, gate G38): `--gwLayout=perimeter|cluster|
  star|lshape|file`, beside the ring (`--nGateways --gwRingFrac`), the arc (`--gwArcDeg
  --gwArcCentreDeg`), the ridge (`--gwRidge`) and the grid.
- **Stage 1** (`report/GEO01_STAGE1_RESULTS.md`): a geometric screen of every shape at 3-8
  gateways. Tier 1 alone covers a mean P(≥3) of at most 0.71 of the 10 km square at N ≤ 8.
  It pruned ten candidates for simulation.
- **Stage 2** (`report/PREREG_GEO01.md`, registered before any cell;
  `report/GEO01_RESULTS.md`): ten candidates × 10 seeds × 1 800 s, the preset minus its
  geometry. The criterion was availability ≥ 0.95 and median time to a 100 m fix ≤ 600 s.
  - No candidate met it. Availability was at most 0.329, on `ca_tbl_full`.
  - The registered fallback, the highest mean availability, is N8_ring; the runner-up is
    N8_arc240.
  - Three gateways gave 0.22-0.25.
- **Stage 3** (inside CAMP-SPEC, `report/CAMP_SPEC_RESULTS.md` §2): the two re-run under
  the full preset. The order held: 0.333 against 0.322.

What closing the gap would take is an owner decision (`HANDOFF_2026_10_03.md` §3 item 6):
more infrastructure, or the subjects' own mesh carrying fixes.

### The earlier comparison, filed here (`HANDOFF_2026_09_09.md` §4, seed 7)

At `boxHalf=2000`, before the spec scale was tested:
- **The interior grid** gave CEP50 28 m. The owner rejected it on 2026-09-09 as unrealistic
  for SAR: "no SAR team carries a repeater into the middle".
- **The ridge** gave CEP50 1 932 m: a line of gateways is degenerate for multilateration.
- **The arc** was then built as the access-route deployment. NC2 uses five gateways on a
  140° arc centred west.

These are single-seed figures from the legacy runs, kept as the record of why the grid and
the ridge were ruled out, not as results.

**2026-10-04: the preset takes the spec's three gateways** (owner call delegated, §9):
`--nGateways=3 --gwLayout=star`, GEO-01 stage 2's best N = 3 layout (availability 0.245,
against N8_ring's 0.329). N8_ring was a fallback for a criterion of ours that no geometry
met; the spec's deployment is three gateways at 5 km. N8_ring stays reachable as a
sensitivity geometry.

## 6. Facilities remain, as places rather than infrastructure

**Decision.** The four facility sites still exist and the lost node still dwells at them,
but they no longer host anchors.

**Why.** They were doing two jobs: mobility targets and anchor sites. The second was part
of the error. The first is a reasonable model of a search area with huts, gates and
checkpoints, and removing it would change the mobility as well as the topology, confounding
two changes in one step.

## 7. Node id ranges

Gateways `101+`, lost node `1`, peer/relay tags `2+`, finders `501+`. Arbitrary, but
fixed, so a reader can identify a node class from its id alone in the traces and in the
packet log.

---

## Still unmodelled, and named so the gap is visible

- **Gateways as edge servers — modelled, and the default since 2026-09-29.** The brief has
  gateways performing EKF fusion and NLOS/hop computation rather than the
  battery-constrained field node. `--gatewayEdgeServer` (default true) bills the field node
  one tier-1 broadcast and one downlink per fix instead of a reply per gateway; the filter
  is the same, so at defaults only energy moves (`docs/TECH_DEBT.md` L.2.3). The uplink of
  a tier-2 or tier-3 range to the gateway is billed since 2026-10-02 under
  `--edgeUplinkRanges` (SY-1, in the preset); by default it is still not.
- **Finder-to-gateway relaying.** By default finders are ranging targets only. Under
  `--meshLinks=all` (NW-0, 2026-10-03) every radio pair can exchange frames, finders
  included, and a RESPONSE travels back hop by hop (`--reversePath --reversePathHop`, NW-8);
  both are in the preset.
- **A still lost node.** Supported via `--speed=0`, not yet exercised as a scenario.
- **5 km radius.** Tested since 2026-10-03: GEO-01 stage 2 and CAMP-SPEC ran the preset at
  `boxHalf=5000` (section 5). Earlier, K1c ran at `boxHalf=2500`, K10 at 6000, and the L.2
  coverage probe at 3000 and 5000.

---

## 8. The SHS inertial witness is ported but NOT usable, and is off by default

**2026-09-07.** The step-and-heading system from `IMU_SHS_V1.1` is now on main: 17 files,
builds, runs, and is wired as the inertial witness behind `--imuCrossCheck` (default
**false**). It replaced a stub that modelled dead reckoning as a scale error on distance
— a strapdown error model, which the SHS header explicitly says does not apply to it.

The consistency test was rebuilt on the right error model at the same time: an SHS
produces an absolute position whose drift is bounded by **time since the last trusted
fix**, not by distance walked, so the tolerance grows with unaided running time. The
engine also takes the CLEAN/SUSPECT verdict back through `OnTrustedFix`, so a fix the
check calls suspect cannot launder itself into the one estimate that was independent
of it.

### It does not track well enough to be used, and the fault is the driver

Measured, seed 7, 600 s: the engine ends **330 m** from truth.

Two bugs of mine were found and fixed on the way:

- **Cadence was fixed at 1.8 Hz**, so the distance the engine accumulated was
  proportional to elapsed time rather than to speed — and the node dwells for long
  stretches. Cadence now derives from speed through the Weinberg step length.
- **`SetInitialState` was seeded with heading zero**, asserting the node faced +x.
  That alone was the difference between 1023 m and 330 m of final error. The seed is
  now deferred to the first cycle in which the node actually moves, which is the first
  moment its heading is defined at all.

### What remains is a model mismatch, not a bug

The scenario's walker turns **instantaneously** at waypoints and reports position once
per 2.5 s cycle. A step-and-heading system estimates heading by integrating yaw rate,
and a step-function turn smeared into a 2.5 s average is not something it can follow.
The engine's own documentation notes that heading is only re-derived when two fixes
bracket a stretch walked approximately straight, which such a route rarely provides.

Fixing it properly means one of: a mobility model with finite turn rates, a higher
position-report rate into the driver, or driving the engine from a continuous
trajectory rather than from waypoint samples. None is a small change and none was
attempted.

### Consequence for the integrity check

The result in `report/INTEGRITY_CHECK_RESULTS.md` — 8/8 seeds on energy, 7/8 on
accuracy — was produced with **corroboration alone**, and re-measuring after this port
gives identical numbers. The inertial witness contributes nothing at present and is off.

**Any claim that this system currently performs IMU cross-validation would be false.**
That is written here rather than left for a reader to infer from the existence of a flag.

## 9. The owner's open calls, decided against the spec (2026-10-04, delegated)

On 2026-10-04 the owner handed every open call in `HANDOFF_2026_10_04.md` §3 to whatever
fits the spec, `finalyearprojectcontext.docx`, better. Each is decided here against the
section it answers. Line numbers are of the text extracted from the docx. A call that
moves results goes through its own commit, gate and, where a registered rule exists, its
own registered campaign. None of these decisions overrides a registered adoption rule.

| call | decision | spec basis | how it is carried out |
|---|---|---|---|
| N.14, the fuse | **Neither "adopt anyway" nor nothing: build the narrower variant, fuse only when the floor is short, and let a registered campaign (FUSE-02) decide it by FUSE-01's rule.** | Physical §2.3: one EKF corrected by a fix from any tier, with a tier-specific R, so "higher tiers tighten the estimate more per fix". A UWB range thrown away is against that. §5 Evaluation reports CEP50/95, so a 13.7 % CEP95 cost cannot be waved through. Adopting against FUSE-01b's registered rule would break rule 13. | A flag value, its gate, PREREG FUSE-02 on the finished preset, the campaign, adoption by rule. |
| Pre-N.21 preset campaigns (GEO-01 stage 2, CAL-02, CAMP-SPEC, FUSE-01, FUSE-01b) | **Not re-registered one by one. One final registered campaign on the finished preset supersedes their preset numbers; they stay as dated history.** | Phase 5 asks for one comparison table: this system against fixed-threshold switching, Poucet-style fusion and single-hop confidence, on error against hop count, PCS-error correlation, and switch-decision accuracy under induced degradation. | The final campaign, registered once the preset stops moving. |
| `--halfDuplex`, N.22, `--halfDuplexChip` | **All three into the preset: `--halfDuplex=2`, `--halfDuplexChip=true`, `--collisionBothLost=true`.** | §1.1-1.2 put 868 MHz and 2.4 GHz on one LR1121 die, and the final plan says "one board, two radio ICs". A LoRa transceiver cannot transmit and receive at once, and the capture rule (MAC §3, §6) applies to both frames of a collision. These are fidelity to the named hardware, like N.21's oracle closure, not tuning. | One P6 commit, G24 re-run. Every earlier preset number is superseded by the final campaign. |
| N.4, a finder that never hears its subject | **Neither fallback. Closed: the spec's own path already resolves it.** | Transport §2 and §4: the rescuer's handheld opens a session and issues an identity-scoped QUERY; Network §4: any node holding a fresh entry answers by proxy. The finder steers on what its own query returns. | Measured under the preset (seed 7, 900 s): finders blind 1-10 of 360 cycles. With the finders' sessions off, finders 503 and 504 are blind for all 360 cycles; with digest gossip off, 1-38. Recorded in TECH_DEBT N.4. |
| Row 56, the gateway count | **The preset takes the spec's deployment, 3 gateways, in GEO-01's best N = 3 layout (`N3_star`). `N8_ring` stays as a named sensitivity geometry.** | The final audit (lines 852-856): "3 gateways, 5 field nodes, 5 km radius", and "most fixes will fall into Case B or Case C ... the framework was built for your real deployment". The availability ≥ 0.95 criterion that made `N8_ring` the fallback was ours, and no geometry met it. | One P6 commit, G24 re-run. The PCS calibration is re-fitted on it (below). |
| Row 6, the UWB CIR NLOS score | **Stays PARTIAL in simulation. No obstruction model of our own is built to fill the matrix.** | §1.3 takes the score from the DW3000's CIR, "cited from UWB ranging literature rather than invented", and validates it on the bench (Phase 0, Phase 2). The cited 802.15.4a model does not fill the matrix (UWB_NLOS_RESULTS). An uncited model built until it does would manufacture the result, the failure the topology correction was about. | No code. The CIR score is a hardware-validation item. |
| Row 17, PCS term 1 | **Kept DIVERGENT, as decided.** | §2.5 writes 1/trace(Σ); the bounded monotone transform keeps its order and keeps the byte. | No change. |
| The PCS calibration | **Re-fitted on the finished preset by CAL-02's registered procedure (CAL-03), because the geometry it was fitted on is no longer the preset's.** | Final audit, Gap B: weights by leave-one-out on the deployment's own data. | PREREG CAL-03 after FUSE-02, then the campaign. |
| J.2, tier-1 TDoA as the binary default | **Stays off by default; stays on in the preset.** | §1.1 uses TDOA "where three or more anchors receive the same transmission", with GPS-PPS anchor sync (line 854). The preset is the spec configuration; the binary default is the null-control baseline (`RULES.md` §4). TDOA-01's overconfident tail is reported, not hidden. | No change. |
| SAR availability at 5 km | **No availability criterion is applied; availability is reported as measured.** | The spec sets none. The 0.95 was ours. | The final campaign reports it. |
| How the novelty claims are worded | **Not this repository's to write.** | The spec's own wording (line 272) is the assembly-level claim `RULES.md` §9 already holds. | Thesis-side. |
| N.16, I.1, I.6 | **Carried into the final campaign:** N.16 as a reported finding, I.6 by the campaign itself, I.1 as its integrity-check precision and recall. | Phase 5 metrics. | The final campaign. |

**2026-10-08, the owner's calls (direct, not delegated).**

| call | decision | how it is carried out |
|---|---|---|
| FIXES-N26 | **Adopted into the preset by owner override of the registered rule.** FIXES-N26's rule said DO NOT ADOPT on one term: subject energy at 5 km rose from 12.37 to 16.69 J. The owner took the fixes for what the same registered campaign measured: availability +0.111 / +0.139 / +0.133 (5 km, endgame, N8_ring), 5 km tag 0 CEP95 −151.8 m, and UWB-delivered fixes on 20 of 20 endgame seeds. | `--specProfile` gains `--loraDualBase`, `--uwbCrossTierPoll`, `--tdoaInnovationGate`, `--mahalUseR` and `--integrityChi2=1992.9`. The preset alone reproduces FIXES-N26's registered ALL cell byte for byte. G24 re-run. **This is the one place a registered adoption rule is overridden, and it is the owner's.** |
| Row 17, PCS term 1 | **The literal 1/trace(Σ) is built behind `--pcsTerm1Inverse` (G90); the preset keeps the bounded form.** | Switching the preset would need the PCS re-calibrated on the literal term, which this call did not ask for. |
| Row 6 | **Unchanged: stays PARTIAL, as decided on 2026-10-04.** | No code. |

## 10. The preset adopts the master-plan-v3 fixes (owner decision, 2026-10-17)

`--specProfile` now also sets `--rngKeyed --rangeErrorNoLinkLeak --rssiRangeFromShadowing --nlosRangeBias
--rangeReplyPosition --acquireParticles --foliageDepthClamp`. This is the set V8-REGEN measured
(report/V8_REGEN_RESULTS.md), plus the B3f clamp every V-stage run already used.

**Chosen over** keeping them opt-in. The owner took them after V8: the endgame `ca_tbl_full` CEP95 went 12.6 → 5.3 m,
the static lost node 48.4 → 20.2 m, and at 5 km the reply positions were worth 289 m. Three of the seven are
physics-correctness fixes rather than improvements: the leak (N.55), the realistic 868 MHz error (S1) and NLOS range
bias.

**Not adopted:**
- `--rangeBiasStates` (V3: accuracy cost);
- `--c2bEscalation` (V5: NOT SUPPORTED);
- `--dualBaseOnDemand` / `--onDemandCalibrate` (V6: nothing to save);
- `--nlos3gppRMa` (V2a-2: being measured; adoption is the owner's call after its read-out).

**Reproducing earlier results:** every result before this decision reproduces under `--specProfile` with the seven
flags given explicitly as false. Verified: a 600 s, 4-arm preset run is byte-identical to the B4 binary's in all 224
simulation outputs; only `spec_profile.txt` differs, because it lists the preset. Known consequence: the 8-gateway ring
reads worse under the realistic 868 MHz error (V8 R8: 72 → 215 m). That is the physics being truer, not a regression.
(2026-10-17 correction: an earlier note here and at TECH_DEBT 3.2 said `relayChain` was inert. It is active on the
preset's subject path; see TECH_DEBT O.1.)


## 11. Tier 2 is the SX1280, as two separate chips (owner decision 2026-10-16, applied 2026-10-17)

The preset's `--radioBasis` moves from `lr1121` (tiers 1 and 2 on one LR1121 die) to `sx`: an SX1262 at 868 MHz and an
SX1280 at 2.4 GHz, the documented ranging chip (POUCET p. 4, Wolf p. 2). `--halfDuplexChip` moves to false: the two
bands no longer share a die. Each transceiver's own half-duplex limit (`--halfDuplex=2`) is unchanged. Earlier
results reproduce with `--radioBasis=lr1121 --halfDuplexChip=true`; NC10 pins both.

## 12. What counts as a fix (owner decision 2026-10-17)

A cycle is a fix cycle only when the tracking filter (EKF) took a range update that cycle (`hadFix`). Cycles in which
`--acquireParticles`' particle cloud carries the estimate are not fix cycles, although they have an estimate with an
honest covariance. Availability under `--acquireParticles` therefore reads lower than its estimate coverage; V4 §2
gives the size (`static_2p4` 5 km: 0.064 → 0.034).

## 13. The preset adopts B7 `--fadingPerBand` and B1 `--relayNisInflate` (2026-10-17, UPG-SCOPE)
Evidence: `report/UPG_SCOPE_RESULTS.md` (exploratory; 20 paired seeds, configs A and B).

**Adopted:**
- **B7 `--fadingPerBand`** removes a modelling defect: 868 MHz and 2.4 GHz links between the same node ids shared one
  fading process. It does not move accuracy: B −0.4 [−0.9, +0.1] m on 5.6 m; A −4.6 m on 333 m (interval spans 0).
  Energy is 2–3 % lower.
- **B1 `--relayNisInflate`** inflates a relayed range's covariance by the relay's own NIS mean, the dominant
  overconfident class (B1, E[z²] 12–37). Coverage rises (A 0.577 → 0.587, B 0.858 → 0.873) at no accuracy cost.
  Endgame energy is 5 % lower.

**Not adopted:**
- C1 `--acquireNegInfo` and C2 `--tofRecal`: no supported gain, and lower 5 km coverage.
- C3 `--hold24AfterK`: −10 % endgame energy with post-acquisition accuracy unchanged, but its registered prediction
  (per-run CEP95 within +20 %) missed at +21 %. It is available as an energy mode.

**C5 `--tofCalibrate`** belongs with `--tofErrorModel=wolf` (calibrated hardware), not with the preset.

**Reproducing earlier preset results:** add `--fadingPerBand=false --relayNisInflate=false`. NC10, G63, G87, G89 and
G147's base run pin both.

## 14. The preset adopts `--rssiSigmaLogNormal` (2026-10-17, SIG868)
The 868 MHz range σ given to the filter becomes the exact SD of the log-normal RSSI range error, not the first-order
one. The registered adoption rule fired (S1, S3 and S4 held; `report/SIG868_RESULTS.md`):
- calibrated-Wolf endgame hybrid CEP95 53.4 → 34.7 m (−18.6 [−25.8, −11.6]);
- engine-ToF endgame unchanged (+0.4 [−0.2, +1.1] m);
- 5 km +20 m on 324 m, interval spanning 0;
- 868 MHz alone improves: 52.4 → 25.1 m in the endgame.

It is the B2 consistency fix on the 868 MHz class, and it explains most of TECH_DEBT O.7.

**Reproducing earlier preset results:** add `--rssiSigmaLogNormal=false`. NC10, G63, G87, G89, G141 and G147 pin it.

**Headline tables:** CAMP-FINAL2 was measured before this adoption. Its `ca_tbl_full` endgame and 5 km figures are
within the SIG868 intervals above. Its `static_868` figures are superseded by SIG868's SIG rows.

## 15. The preset sets `--imuQuScale=30` (2026-10-17, B2CONS)
The IMU increment covariance handed to every filter is scaled by 30. Before this, the preset left it at the code
default of 1, and every campaign since S2 passed 10. The dead-reckoner's error is coherent, so its variance per cycle
is measured 3–54× too small. The registered adoption rule fired (`report/B2CONS_RESULTS.md`):
- `ca_tbl_full` coverage 0.647 → 0.692 (5 km) and 0.901 → 0.959 (endgame);
- CEP95 within +10 % (+20.9 m on 344 m; −0.1 m on 5.0 m).

**Campaigns** stop passing `--imuQuScale` (an explicit value still wins).

**Reproducing earlier results:**
- add `--imuQuScale=1` for pre-S2 preset runs;
- add `--imuQuScale=10` for 2026-10 campaigns.

NC10, G63, G87, G89, G100 and G130 pin it.

**`--rssiCorrInflate` (B2's other candidate) is not adopted.** It is right for 868 MHz alone (NEES 36 → 8), but its
rule failed on the hybrid's endgame coverage.

## 16. The code-default deployment shrinks to `--boxHalf=340` (owner decision 2026-10-18; TECH_DEBT K.6)
**Why.** At 1000 m the default 3×3 gateway grid had a 900 m pitch. The corrected probe puts the 2.4 GHz r80 at 156 m,
so tier 2 could not cover the deployment: `static_2p4` fixed on 41 of 1440 cycles, and G4/G5 had been red since the
environment split. At 340 m the pitch is 306 m, under 2 × r80.

**Measured** (seed 7, 3600 s, G3's configuration): `static_2p4` fix share 0.80 and the G4 verifier passes. The run took
113 s, so K.6's feared 5× suite slowdown (measured at 400 m under an older engine) does not materialise.

**Scope.** This is the code default only. The preset (`--specProfile`) sets its own `--boxHalf=5000`, so no preset
campaign moves.

**Reproducing earlier default-config results:** add `--boxHalf=1000`. NC1, NC6, NC7 and NC8 pin it.

## 17. PRESET-2: the candidate set is NOT adopted by its rule; arbitration V2 stays (2026-10-20)
**Registered:** `report/PREREG_PRESET2.md` and its Amendment 1. **Result:** `report/PRESET2_RESULTS.md`, seeds
101–120, 180 cells.

**The rule failed on one interval.** The endgame's five-node A(25 m) contrast was +0.035 [−0.044, 0.103]. That interval
failed both P1 (raise) and P3 (lower bound > −0.02). P2 (5 km tag 0, +0.443) and P4 (energy ratio 0.83–0.96) held.

So `--ekf5Window=60 --t2SensitivityRowKHz=812.5 --publishAfterStep=true --nlosRSource=detector
--foliageScaleBounds=true --interferenceDistance=true --rssiRangeFromRxPower=true --pcsByteScale=4` does not enter
`kSpecProfile`. Campaigns keep passing their stack explicitly.

**Arbitration V2, requester escalation and queue gossip stay** (P5 failed). With the requester rule able to refuse
(`--pcsByteScale=4`), turning them off costs +2.06 J [0.56, 3.68] in the endgame. This reverses DEBT-A's −18 %, which
was measured while the rule could never refuse (N.7).

**Open for the owner.** Every measured effect of the set on the requirement is upward:
- 5 km tag 0 0.39 → 0.83, five-node 0.27 → 0.50;
- 8-gateway ring tag 0 0.79 → 0.96;
- energy falls 4–17 %.

Adopting it would be an owner override, as §9 was. That is recommended in the result file and not applied.

## 18. The preset adopts the two receiver corrections (2026-10-20, FIDELITY-1's registered rule)
**What.** `--uwbSensitivityDbm=-99.3` (DW3000 data sheet, against our −104 dBm) and `--iqOverloadOnly=true` join
`kSpecProfile`.

`--iqOverloadOnly` stops the engines subtracting `20 log10(1 + EVM)` from rx power before comparing with a data-sheet
sensitivity, except under ADC overload. The subtraction is outside every census and saturates at 6 dB on UWB. It
double-counts impairments a data-sheet figure already contains (TECH_DEBT R.2).

**Why by rule, not by result.** The registration decided adoption on G161 green and the null control alone, before
any cell. Physics chosen by its effect on A(25 m) would be selecting the world. Both conditions held.

**FIDELITY-1 itself fired a registered abort:** three single window-solver failures, all in `static_2p4`. Its
numbers are not citable. The size of the change is owed to a re-run (FIDELITY-1b).

**Reproducing earlier preset results:** add `--uwbSensitivityDbm=-104 --iqOverloadOnly=false`.

## 20. The preset is the realistic world: the S stack enters `--specProfile` (owner decision 2026-10-21)
**What.**
- The filter: `--imuFilter=ekf5 --imuMagSigmaDeg=3 --ekf5FinderConsider --ekf5RelayGate`.
- The world: `--unknownStart --imuGyroBiasSigmaDps=0.15 --imuStrideSigmaPct=5 --finderPosSigma=2`.
- The comparator's threshold: `--fixedVarThreshold=12`.

**Why.** Every campaign since REAL-BEST (2026-10-18) passed these by hand. `--specProfile` alone still ran the
constant-velocity filter with a near-perfect gyro, seeded at the truth, so a forgotten flag silently ran the
optimistic world. This also closes T14 (the near-perfect gyro) and T38 (SHS is superseded by the 5-state filter).

**Code defaults are unchanged**, and they anchor the null controls (NC1–9).

**Reproducing earlier preset results:** give `--imuFilter=cv --imuMagSigmaDeg=0 --ekf5FinderConsider=false
--ekf5RelayGate=false --unknownStart=false --imuGyroBiasSigmaDps=0 --imuStrideSigmaPct=0 --finderPosSigma=0
--fixedVarThreshold=-1`.

## 21. PRESET-2's candidate set enters the preset by owner override (owner decision O10, option A, 2026-10-21)
**What.** `--t2SensitivityRowKHz=812.5 --publishAfterStep --nlosRSource=detector --foliageScaleBounds
--interferenceDistance --rssiRangeFromRxPower --pcsByteScale=4`, and `--ekf5Window=60` in its own commit.

**The registered rule failed, and the override is recorded as such.** PRESET-2 (`report/PRESET2_RESULTS.md`) failed
P1 and P3 on one interval: the endgame five-node contrast +0.035 [−0.044, 0.103] (DESIGN_DECISIONS 17). Every
measured effect was upward:
- 5 km tag 0 A(25 m): 0.386 → 0.829;
- 5 km five-node: 0.268 → 0.503;
- 8-gateway ring tag 0: 0.790 → 0.959;
- subject energy: −4 to −17 %.

Four of the settings are corrections that remove known wrong numbers or an oracle (D-8, the NLOS truth leak, the
foliage bounds, interference distance). The owner adopted the set as DESIGN_DECISIONS 9 adopted FIXES-N26.

**Consequences:**
- G93 stays red: the code default keeps the old row (O12, option B).
- Arbitration V2 stays, as PRESET-2's P5 found.
- Every claim drawn from the preset after this commit uses the set. The size of the whole preset change is measured
  by PRESET-3.

**Reproducing earlier preset results:** give `--t2SensitivityRowKHz=0 --publishAfterStep=false
--nlosRSource=operative --foliageScaleBounds=false --interferenceDistance=false --rssiRangeFromRxPower=false
--pcsByteScale=1 --ekf5Window=0`.

## 19. The Switching-Point Integrity Check leaves the preset (owner decision O13, 2026-10-21)
**What.** `--integrityCheck=false` in `kSpecProfile`. `ca_tbl_full` then runs exactly as the `ca_tbl_no_integrity` arm
does (G163 asserts it, byte for byte). The check's code, its flags and the `ca_tbl_no_integrity` arm all stay.

**Why.** Two registered results:
- **INTEG2** (fault-injected): at the preset's χ² 1992.9 the check catches 0.03–0.10 of injected faults, and no
  re-fit helps, because the fault-free distance tail (p99 21 322 at 5 km) blinds any threshold.
- **INTEG3:** it is not the cause of any 5 km deficit, and it costs +0.036 [0.004, 0.070] five-node A(25 m) on the
  8-gateway ring with no fault present.

The integrity claim was already withdrawn in the shipped default (Technical Report CR-9).

**What could bring it back:** a measurement covariance that carries NLOS and acquisition-state error (N.15), then a
registered INTEG4.

**Consequences:**
- G24's integrity populations become structurally zero under the preset, with this decision as the reason.
- **Reproducing earlier preset results:** give `--integrityCheck=true`.

*(Numbered 19 because O13 was decided first; recorded after 20 and 21 in this file.)*

## 22. Eight finders, tasked in pairs (owner decision O11, 2026-10-21)
**What.** `--nFinders=8` (was 4, decision 6) and `--finderTasking=pairs` (was roundrobin) in `kSpecProfile`.

**Why** (ANCHOR-SUPPLY, `report/PREREG_ANCHOR_SUPPLY.md`, seeds 121–140):
- **Eight finders** take the endgame five-node A(25 m) from 0.873 (four) to **0.970** (R8), and to 0.962 under
  pairs (P8). That is the first configuration in the project to meet the requirement for all five nodes.
- **Why four fall short:** with four finders, 6–12 % of endgame subject-runs lock onto a position 130–300 m wrong
  (TECH_DEBT R.13), and negative information cannot find them (NEGINFO). With eight there were none.
- **Pairs** cuts endgame subject energy by 24 % at eight finders (P8 against R8: 17.8 against 23.5 J), with
  five-node availability level (−0.008 [−0.048, 0.018]).

**The brief's deployment changes:** four finders become eight. The requirement-level statement is "eight finders in
the endgame" (open-decisions §10.1, option a).

**At 5 km no finder count meets the requirement** (best five-node 0.58). The 8-gateway ring is the infrastructure
that meets it for tag 0.

**Reproducing earlier preset results:** give `--nFinders=4 --finderTasking=roundrobin`.

## 23. Tier 3 runs one DW3000 mode: 850 kb/s, 1024-symbol preamble (UWB-MODE, registered rule, 2026-10-21)
**What.** `--uwbMode=850k` replaces `--uwbSensitivityDbm=-99.3` in `kSpecProfile`.

**Why a change was owed.** Tier 3 mixed three DW3000 modes (TECH_DEBT 2.4). Frames were billed at 6.81 Mb/s with a
128-symbol preamble. Ranging integrated 1024 symbols. The sensitivity, from DD 18, was the 850 kb/s row (−99.3 dBm).
The model billed a frame the receiver it described could not decode at that sensitivity. `--uwbMode` (G164) puts all
three on one row of DW3000 Data Sheet v1.1 Table 9, and G93 now checks that row against the data sheet.

**Why 850k** (`report/PREREG_UWB_MODE.md`, seeds 261–280, 180 cells). The owner asked to run both consistent modes
and adopt the better one. The rule was registered before any cell. Steps 1–3 (availability) did not separate the
modes. Step 4 did: **850k's subject energy is lower than 6m8's by 0.65 J [0.30, 1.03] in the endgame.** The extra
6.1 dB of sensitivity and 12 dB of ranging gain save more than 850k's 10.4× frame airtime costs, because tier-3
frames are a negligible share of the bill.

**The size of the correction against the old preset (L):** none measurable. CA-TBL endgame five-node
+0.014 [−0.002, 0.038], 5 km and ring within ±0.001, subject J −0.19 J [−0.69, 0.32].

**Choosing by performance is legitimate here, unlike DD 18.** The DW3000's mode is configured by the engineer
deploying it, not given by the world. Legacy was not a candidate: it was inconsistent.

**Reproducing earlier preset results:** give `--uwbMode=legacy --uwbSensitivityDbm=-99.3`
(`scripts/preset_pins.sh` carries it).

**An explicit sensitivity wins over the preset's mode.** Under `--specProfile`, a hand-set `--uwbSensitivityDbm` makes
the preset's `--uwbMode` yield to legacy, with a NOTE. A hand-set sensitivity has no Table 9 row, so half-applying the
mode would rebuild the mixed model. Typing `--uwbMode=6m8|850k` together with `--uwbSensitivityDbm` stays refused
(G164 YIELD and REFUSE). The full suite found this: G89's pin sets −104 dBm by hand.

## 24. Two fault-path corrections enter the preset (plan item 10, 2026-10-21)
**What.** `--silenceStopsRelay=true` (TECH_DEBT N.1) and `--deadBatteryNoDraw=true` (N.20) in `kSpecProfile`.

**Why.** Both are corrections to what a dead node does, not choices:
- **N.1:** a radio silenced by a spent battery or by `--injectSilentId` stopped its own frames but went on relaying
  other nodes' floods, so every fault run overstated how much of the mesh the fault removes.
- **N.20:** a node whose battery ran out went on being billed for listening, the neighbour-search window and sleep.

**Where they act.** Only on a node that is silenced or out of battery. Neither condition occurs in a fault-free
preset run, so such runs are byte-identical with or without them (the null control in the commit). Fault runs move,
by the size G70 and G71 measure.

**Not G157's defect class.** G157 asks whether an adopted mechanism fires into a zero in the fault-free endgame.
These two have no population there by construction, so they are not listed in G157. Their reachability is G70's and
G71's, on fault runs.

**Unused, not refused.** Each flag used to refuse to run without a fault. G24 runs the preset's settings as plain
flags, so a preset entry cannot be refused when typed by hand. Without a fault, each flag now prints a NOTE that it is
unused and the run proceeds; G70 and G71 check for the NOTE, with a fixture where it is missing.
`--deadBatteryNoDraw` without `--silenceStopsRelay` is a contradiction and stays refused.

**Reproducing earlier fault-run preset results:** give `--silenceStopsRelay=false --deadBatteryNoDraw=false`.

## 25. Eight gateways and twelve finders: the deployment that meets the requirement at 5 km (owner decision, 2026-10-22)
**What.** In `kSpecProfile`:
- `--nGateways=8 --gwLayout=legacy`, an 8-gateway ring (was 3, star layout; DD 9);
- `--nFinders=12` (was 8; DD 22). Pairs tasking stays.

**Why** (DEPLOY-REQ, `report/PREREG_DEPLOY_REQ.md`, registered, 240 cells, seeds 301–320):
- **The brief's 3 gateways do not meet A ≥ 0.95 for the five-node pool at 5 km at any finder count up to 24** (best
  0.936). No node is within 1.5 km of a gateway (DISSEM's addendum), and finders alone cannot replace that
  infrastructure.
- **8 gateways and 12 finders is the smallest deployment that meets it:** tag 0 0.987, five-node 0.955, 95 % of runs.
- 12 gateways meet it with more margin (0.970–0.975). The owner chose the smaller deployment.

**Known margin.** With 8 gateways, 16 finders gave 0.941: a single 20-seed mean is not monotone in finders, and the
8-gateway result meets the requirement on the mean, not with room. PRESET-4 (`report/PREREG_PRESET4.md`) measures the
adopted preset against the old on fresh seeds, at 5 km and in the endgame, which DEPLOY-REQ did not run.

**This departs from the brief's deployment** (3 gateways, DD 9) by owner decision. The brief's deployment stays
measurable by pinning back.

**Reproducing earlier preset results:** give `--nGateways=3 --gwLayout=star --nFinders=8`. `scripts/preset_pins.sh`
carries it for gates written against the earlier preset.

## 26. Twelve gateways: the requirement at 5 km with a margin (owner decision, 2026-10-22, after PRESET-4)
**What.** `--nGateways=12` in `kSpecProfile` (was 8, DD 25). The ring layout and 12 finders stay.

**Why.** PRESET-4 (`report/PREREG_PRESET4.md`) measured DD 25 on fresh seeds. The 5 km five-node pool came to 0.947,
against 0.955 on DEPLOY-REQ's seeds. At 8 gateways the requirement sits on the line. DEPLOY-REQ's 12-gateway ring
met it at every finder count from 12 (0.970–0.975; 100 % of runs at 12 finders), so the margin comes from gateways,
not from doubling finders (8 + 24: 0.982, at a large energy cost). PRESET-5 (`report/PREREG_PRESET5.md`) measures
the adopted preset against the brief's deployment on fresh seeds.

**Reproducing earlier preset results:** give `--nGateways=8` for DD 25's preset, and `--nGateways=3 --gwLayout=star
--nFinders=8` for the brief's. `scripts/preset_pins.sh` pins the latter.

## 27. A realistic deployment: three gateways on a line, searchers dispatched from one camp (owner decision, 2026-11-20)
**What.** In `kSpecProfile`: `--nGateways=3 --gwRidge=true --baseCampFrac=0.9 --nFinders=2 --searchLaunchOnLoss=300`
(`--gwLayout` stays `legacy`, the builder that places ridge lines). Replaces DD 25–26 (12 gateways on a ring, 12 finders
in the field from t = 0).

**Why.** An industrial site does not ring its work area with twelve powered, GPS-timed masts, and its responders do not
stand beside every worker from the first second. Gateways follow a line (an access road, a pipeline, a ridge) or a few
convenient spots, and a small team sets out from one place after an alarm. The ring and the finders in the field
manufactured the coverage: PARETO-2 found the 2.4 GHz-only arm meeting A(25 m) there only because a searcher was always
in reach. On one exploratory seed (7, 1800 s, not citable) the line deployment gave the lost node A(25 m) 0.989 for
ca_tbl_full against 0.519 for static_2p4 and 0.010 for static_868, and every arm's five-node pool fell below 0.2, which
is why the realistic study (`~/catbl_work/tii_paper/PLAN_REALISTIC.md`) measures time to find rather than A(25 m) alone.

**Reproducing earlier preset results:** `PIN_PRE_DD27` in `scripts/preset_pins.sh` restores DD 26's deployment (verified
2026-11-20: preset + pin against the pre-change build, seed 7, 600 s, six arms, 5 km and endgame: every output file
byte-identical except `spec_profile.txt`, the preset's own description). `PIN_PRE_DD19` gains `--gwRidge=false
--baseCampFrac=0 --searchLaunchOnLoss=0` and reproduces exactly as before (same check).

## 28. Estimation on the worker's device, and mast-height correction of ranges (owner decision, 2026-11-20)

**Where the filter runs.** For the realistic study (REALISTIC-1) and the paper, every worker's device runs its own filter
(`--gatewayEdgeServer=false --edgeUplinkRanges=false --subjectEdgeUplink=false`); stations measure the 868 MHz broadcast
and reply, and each reply is billed to the device (`--tier1ChargeReplies`, default true). Reason: with station-side
estimation a worker no station hears gets no update, yet the simulator runs every node's filter each cycle, so
station-side results described a system that would not behave that way out of station contact. On the device the
filter keeps going on the motion sensor and on searcher/peer ranges. Exploratory check (seed 7, one station): positions
byte-identical to station-side estimation, battery +7 % (ca_tbl_full) and +20 % (static_868). Processor energy is not
modelled (stated limitation). The preset is unchanged (station-side), so earlier results and gates replay as they are;
the study passes the three flags on every run.

**Height (`--rangeHeightCorrect`, default off).** Ground is flat; gateways are on 15 m masts and devices are carried at
1.5 m. The engines measure slant ranges, while the filter is 2-D and read every range as horizontal: about 0.9 m long at
100 m and 4 m at 20 m. With the flag the device projects each mast range onto the ground, sqrt(max(r^2 - dh^2, 0)),
using the surveyed mast height and its own carried height; peer and searcher ranges (dh = 0) are untouched. Terrain
elevation still enters only as signal loss; slopes, multi-level sites and estimating height are out of scope.
Off: byte-identical to the build before the flag (seed 7, 7200 s, one station, three arms: every output except
`run_id.txt`). Gate G172 (+ selftest, five negative fixtures).

## 29. The work area's side of a gateway line (`--acquireSideOfRoad`, default off; 2026-11-20)

Found in REALISTIC-1 (ROAD3 with no searchers, before its result): with every gateway on one line, a range-only position
and its mirror image across the line are equally likely, and filters locked onto the mirror (estimates at y ~ 3150 m for
a worker at 2350 m, the ridge at 2750 m; ~800 m off for every design). A real deployment knows which side of its access
road the work area lies on. With the flag (needs `--gwRidge` and `--acquireParticles`) the acquisition particles are
drawn only on the work sites' side (y <= gwRidgeY x boxHalf) and particles that drift across carry no weight; after
hand-over, a Kalman estimate that crosses the line is reflected back (ranges to anchors on the line are unchanged by the
reflection; position rows of P mapped by the reflection). Pilot (not citable; seeds 501 and 504, 3600 s, no searchers):
lost-worker error at 10-50 min from 300-6600 m to 1-75 m for ca_tbl_full and static_2p4; no reflections were needed
(the acquisition constraint was enough). Off: byte-identical to the build before (seed 503, 900 s, two arms, against
REALISTIC-1's frozen binary; every output except run_id.txt and paths in run.log). Gate G173 (+ selftest, five negative
fixtures). Tested in REALISTIC-3; REALISTIC-1 and -2 stand as registered (flag off).

## 30-32. The search party under a 2.4 GHz-only design (three defects; flags default off; 2026-11-21)

Found while checking REALISTIC-1's H2 (2.4 GHz-only searchers reached the casualty in 0 of 60 runs, even at the
cluster site where the casualty is 0.8 km from the camp with five anchors in reach). Three defects, each confined to
the searchers, each found on traces:
- **DD 30 `--finderDigestOnArmTier`.** The searchers' entry poll (DIGEST) and the table they steer on were hard-wired
  to their 868 MHz radio for every arm. Under static_2p4 the casualty's 868 MHz radio is off, so its entries reached
  the searchers' 2.4 GHz table, which nothing read. With the flag, under static_2p4 the party polls and steers on 2.4 GHz.
- **DD 31 `--finderSweepFromDispatch` (bug).** The no-entry sweep's radius was 0.9 x speed x t from the start of the
  run, so a party held at the camp until an alarm at 50 min appeared on a 3.2 km spiral at dispatch (every
  static_2p4 run of REALISTIC-1/3: a 3.24 km one-step jump; every other arm: 3 m). With the flag the clock starts at
  the dispatch.
- **DD 32 `--finderLkpFirst`.** The party swept round the camp whenever the entry it held was coarser than the sweep
  so far, ignoring a good last known position. With the flag it sweeps only while the entry is uninformative (sigma
  above half the box half-width, like the start-up prior) and otherwise heads for the last known position; with
  `--finderStaleSearch` it then orbits a stale one. Standard search doctrine.
Pilot (not citable; seeds 501-502, cluster and ROAD3): with all four on, 2.4 GHz-only searchers reached the casualty
at the cluster site as fast as ca_tbl_full (692 vs 720-748 s) and on ROAD3 later or not at all (2543 s vs 2075 s;
never vs 2208 s). Off: byte-identical (seed 501, CLUS3, 7200 s and seed 503, ROAD3, 3300 s, against REALISTIC-3's
frozen binary). Gate G174 (+ selftest, five negative fixtures). REALISTIC-1/2/3's searcher results were measured
without these fixes and are reported as such; REALISTIC-4 repeats the searcher cells with them.

## 33-34. Crew filters that are lost and confident (flags default off; 2026-11-21)

Found while asking why REALISTIC-2's 8 h quiet shift at the cluster site (Q1 failed: ours 0.22 against 2.4 GHz only's
0.55 rough-position availability) went wrong. On traces (seed 541, subject 2) the crew's filters, lost after start-up
(sqrt(tr P) of kilometres), were pulled onto a wrong root by the first long 2.4 GHz range (6.8 km in open terrain) or a
two-gateway intersection, then claimed +/-20-30 m while 0.4-5 km off; one learned a stride scale of -50 and a gyro bias
of -0.37 rad/s and circled in place. Over 7200 s, 8124 of 14400 tracked-node cycles were "confidently wrong" (error >
500 m at sqrt(tr P) < 50 m).
- **DD 33 `--ekf5CoarsePosOnly`.** An 868 MHz range corrects position only (heading, bias, scale are Schmidt consider
  states for it; kept out of the window smoother). Pilot (8 h, seeds 541-543, not citable): ours' A250 0.09/0.29/0.42
  against 0.09/0.39/0.24 off. **Not adopted** (no consistent gain); kept, documented, default off.
- **DD 34 `--reacquireSigmaM`.** A filter whose sqrt(tr P) exceeds the threshold (after a hand-over has armed it)
  re-enters the particle acquisition round its estimate, the cloud as wide as its uncertainty and never wider than the
  start-up prior, and hands over again when the cloud is one mode. Pilot (8 h, seeds 541-543, threshold 500 m, not
  citable): ours' A250 0.54/0.61/0.69 (from 0.09/0.39/0.24) at 32-40 J/h (from ~45); 2.4 GHz only 0.56/0.53/0.37 (from
  0.63/0.65/0.67). Confidently wrong cycles 8124 -> 13 (G175). `--acquireHandoverCurvature` was tried alongside and
  lowered both designs (ours 0.09/0.09/0.24, 2.4 GHz only 0.37/0.23/0.37); not used.
Off: byte-identical (seed 505, ROAD3 with every REALISTIC-4 flag, 3300 s, two arms, against REALISTIC-4's frozen binary).
Gate G175 (+ selftest, five negative fixtures). Tested in REALISTIC-5 on new seeds.

## 35. A different incident on every seed (`--incidentRandom`, default off; 2026-11-21)

Found in a full-system audit after REALISTIC-5: the casualty stood at the identical point at the alarm on every seed of
every realistic campaign (RMS spread 0 m; ROAD at (-1591, 1673), CLUS and RAND at (5000, 3823)), so each cell's 20 seeds
were one incident under 20 noise draws. From the corner camp of the CLUS and RAND sites the fixed due-east trail also
pinned the casualty to the box edge. With the flag the incident is drawn per seed from its own random stream: a trail
from the start toward the site centre +/- 45 deg, leaving it at 15-35 min, a 45-135 deg turn either way, a stop 5-15 min
later (still by the 50 min alarm); the box edge reflects. The same seed gives the same incident in every arm.
Off: byte-identical (seed 566, CLUS3 with every REALISTIC-5 flag, 3300 s, two arms, against REALISTIC-5's frozen
binary). Gate G176 (+ selftest, five negative fixtures). Tested in REALISTIC-6.

Also found in the audit, not changed in code: (i) the relay schedule (`--relaySlots=auto`) needs ~N^2 50 ms slots and
refuses crews above ~7 in a 2.5 s cycle; larger crews run with `--relaySlots=false` (REALISTIC-6 crew cells). (ii) The
gateways' 868 MHz replies under device-side estimation are billed to the node but not simulated as gateway frames
against the 10 % access-point duty cycle; one batched broadcast per gateway per cycle (~3 % duty for 7 nodes) is the
protocol the bill corresponds to.

## 36. Collapse extension, World side: the rubble model (no flag yet; nothing sets it; 2026-11-21)

First module of the collapse extension (plan: ~/catbl_work/tii_paper/PLAN_COLLAPSE.md; numbers: docs/SOURCES_COLLAPSE.md).
`CaTblRubbleWorld` (ca-tbl-rubble-world.{h,cc}) holds the ground truth of a collapsed structure: non-overlapping rubble
boxes and survivable voids inside them, plus one bracket (low / central / high). For a link it gives the metres of pile
on the straight path (slab method, voids subtracted), the loss in dB and the time-of-flight bias in m.
- **Loss.** Below 2.5 GHz: A(f) = A2·(f/2 GHz)^k, with A2 = 20 / 31 / 80 dB/m and k = log2(20/8) / log2(31/14) /
  log2(31/14) (Oestges 2013 layered and measured rubble). 868 MHz gives 6.63 / 11.90 / 30.71 dB/m, 2.44 GHz gives
  26.01 / 38.94 / 100.49. Above 3 GHz: η·A_solid(f). η = 0.3522 / 0.5459 / 0.7706 is derived as A_rubble(2 GHz) /
  A_solid(2 GHz) (no pile density measurement was found). A_solid is ITU-R P.2040-4 concrete (low, central) or
  NISTIR 6055 plain concrete (high). 7.99 GHz gives 59.09 / 91.59 / 219.45 dB/m.
- **Bias.** η·(√ε′ − 1) = 0.454 / 0.704 / 1.541 m per metre of pile, added to 2.4 GHz and UWB ranges after the
  engines' own error draw. 868 MHz RSSI-inversion ranging sees the loss as distance: d·10^(L/10n). Both are applied
  after the engines' link-leak handling, so the loss enters the budget once (tier 3).
- **Not modelled yet:** loss of the direct path under deep rubble (Alsindi 2009 tables pending). This is a stated
  limitation until sourced.
- **Engines.** Each engine has `SetRubbleWorld(const CaTblRubbleWorld*)`; nullptr is the default and every hook is
  inside `if (m_rubble)`. Nothing in the simulator calls it yet; `--collapse` (DD 39) does.
- **World/system split.** System-side files may not include the header; G177 fails if one does.
Off: byte-identical. The three reference runs were static_868 device-side at seed 7 for 600 s, preset ca_tbl_full at
seed 7 for 300 s, and ca_tbl_full at seed 11 for 900 s. They were run on the build before the hooks (ec656a27b
sources) and after the hooks, giving 178 files. All are identical except run_id.txt, which holds the build stamp.
Gate G177 (`scripts/rubble_gate.sh`): 50 checks covering code values against the log's rows, the A5 targets (the
868 MHz 2–5 m totals span NIST's 30 and 80 dB bounds; Oestges' detection range is 10.92 m against ~10 m), geometry,
refusals and the no-leak rule. Selftest: 12 doctored inputs, all caught.

## 37. Collapse extension, World: lowest-loss rubble path and the collapse generator (2026-11-22)

**Physics fix to DD 36.** DD 36 charged a link the rubble on its straight line. For a device 2 m deep and a rescuer
20 m away on the surface, that line grazes through about 19 m of rubble (230 dB at 868 MHz). A real wave leaves the
pile by a short route and travels the rest in air. `CaTblRubbleWorld::Path(f, a, b)` now takes the lowest-loss of
these routes:
- the straight line;
- for a buried end, rubble to an exit point on the top or a side face, then air (two-pass line search per face);
- for two buried ends, out of the top above one, through the air, back in above the other.

Cost = A(f)·(rubble metres) + 20 log10(path length / straight distance) + the Fresnel power loss of each surface
crossing. That loss is taken at the actual angle, TE/TM averaged (ITU-R P.2040-4 eqs. (30)–(35)). Rays beyond the
critical angle are totally reflected, and that route is not available. The pile's refractive index is the slowing
model's n = 1 + η(√ε′ − 1): 1.454 / 1.704 / 2.541, with critical angles 43.45° / 35.94° / 23.17°. So loss and delay
use one effective medium. Bias = (path length − straight distance) + (n − 1)·(rubble metres). The engines call
Path(); the straight-line LossDb/BiasM stay for the gate fixtures.

Fixtures (G177, now 58 checks):
- straight up 2 m: 2·A + 0.3047 dB;
- 20 m away: one exit, 2.0009 m of rubble, against 11.6 m on the straight line;
- two buried ends: out-and-in, 4.000 m of rubble;
- symmetric to 0.05 dB;
- a device near a side exits sideways (0.5 m);
- a clear path gets nothing.

**Collapse generator.** `scratch/ca_tbl_collapse_sim.cc`. The main simulator estimates one subject; workers beyond
it are protocol peers without estimation. Making it estimate 20–30 subjects would rework the code every earlier
result runs on. So the collapse study has its own program, reusing the same engines, PHY values (SF7/125 kHz/14 dBm,
SF7/800 kHz/12.5 dBm, UWB 499.2 MHz/−16.47 dBm) and rubble World. The main simulator is untouched.
- **Layout.** A box pile; N workers placed uniformly in the footprint at depths uniform in [depthMin, depthMax];
  optional voids. Candidate rescuer points on a surface grid at given hold heights; ground stations on a ring.
- **No defaults.** Every geometry, time and GPS value is a required argument and is refused if missing. The
  pre-registration supplies values from rows or sweeps.
- **Draws.** Each slot draws every (worker, point), (worker, station) and (worker, worker) link on each band through
  the engines in keyed-RNG mode. G178 shows a link's outcome does not depend on which other links were drawn. A
  rescuer policy choosing points from this field therefore sees what it would have measured there.
- **Interference.** The engines' interference registry and external-interferer field (one switch) are off. A link
  outcome means "scheduled alone"; contention is the MAC stage (B5).
- **Environment.** ENV_RURAL_OPEN, so all obstruction comes from the rubble model; ENV_INDUSTRIAL is a sensitivity
  case.
- **Outputs.** obs_links.csv (received, rx power, SNR, range if received); obs_anchors.csv (GPS fixes of points and
  stations, σ from rows GPS-SPS-*). Ground truth goes separately to truth_victims.csv, truth_anchors.csv and
  truth_links.csv. System-side scripts in scripts/collapse/ may not read truth_* (G178 leak check; only score_*.py
  may).

First look (seed 3; 30 × 30 m pile, 3.66 m high; 20 workers at 0.5–3.5 m; central bracket; not citable):
- 868 MHz: every worker-to-surface link received, but the RSSI range error has a median of 120 m (the extra loss
  reads as distance).
- 2.4 GHz: 38% received; range error median 1.1 m, 90th percentile 5.2 m.
- UWB at 7.99 GHz: nothing through rubble.
This is the cross-band picture B1 is built on.

Off: byte-identical (same three reference runs as DD 36; 178 files, only run_id.txt differs). Gates G177 and G178
(+ selftests: 14 and 5 fixtures).

## 38. Collapse extension, System: first estimators (tof / rss / joint) and the scorer (2026-11-22)

`scripts/collapse/estimate_collapse.py` is system side. It reads obs_*.csv and the operational plan (hold heights)
only; G178 fails if a system-side script mentions truth_ files. `score_collapse.py` is the only reader of truth.
- **Sweep.** Rescuers walk the surface spots in serpentine order, split among --rescuers, one spot per slot,
  measuring at every hold height.
- **Air law.** Fitted per band from the system's own point-to-station links (no rubble): loss = L0 + 10 n log10 d.
- **Estimators.** Per worker after each slot, 3-D:
  - **tof:** 2.4 GHz / UWB multilateration, σ 3.0 m / 0.10 m (the earlier work's cited floors);
  - **rss:** received power at every band with one unknown rubble excess C_b per band (calibration-free);
  - **joint (B1):** both, with the ToF bias tied to that excess, r = |x − a| + C_b/ρ_b. ρ_b is the rubble's
    loss-to-delay ratio, A_b/(n − 1). It varies little across the published brackets (2.44 GHz: 55.33–65.21 dB/m;
    7.99 GHz: 130.2–142.4; 868 MHz: 14.6–19.9), so the system uses the midpoint with the range as uncertainty and
    never knows the World's bracket.
- **Depth prior.** A buried device lies below the surface (rescuer points minus hold height). It is generic, not
  site knowledge.
- **Frames.** Positions are in the rescuers' local frame (σ 0.10 m per axis, the UWB line-of-sight floor) or in
  GPS (rows GPS-SPS-*).

First look (seed 3; the DD 37 layout; 2 rescuers; 18 slots; local frame; not citable). Located / horizontal median /
p90 / ≤ 2 m:
- joint: 1.00 / 1.43 / 5.55 / 0.60;
- rss: 1.00 / 1.50 / 5.55 / 0.55;
- tof: 0.45 / 1.33 / 1.83 / 0.40.
Vertical error medians are 1.4–3.1 m: depth is the weak axis, as planned (B2, Cramér–Rao bound next).

## 39. Collapse World in the main simulator: 20 buried workers through the full pipeline (`--collapse`, default off; 2026-11-22)

The main simulator already localises several workers (`--measuredSubjects=N`, MS-1: each subject runs ranging, the
tier-1 floor, fix selection, `Step()` with its own escalation, the handshake, battery and IMU). So the collapse study
runs there, with the preset's engine physics, MAC, relays, finders and energy unchanged, instead of in a separate
program. `scratch/ca_tbl_collapse_sim.cc` stays a link-level tool for the rubble physics.

**Mechanism.**
- `--collapse` builds one `CaTblRubbleWorld` per arm: a box pile centred on the origin, `--collapseFootX/Y`,
  `--collapsePileH`, `--collapseBracket`. It sets it on the three engines.
- Every tag (the measured one and every peer) is buried and still from t = 0.
  - (x, y) is uniform in the footprint (0.5 m margin); depth is uniform in [`--collapseDepthMin`, `--collapseDepthMax`].
  - Each position comes from its own stream keyed by seed and worker index. So worker k lies at the same place
    whatever `--nTags` is: the 1-worker run is worker 1 of the 20-worker run.
- A walker or finder inside the footprint stands on the pile: its device is 1.5 m above the top. Elsewhere it stays
  1.5 m above the ground.
- No geometry value has a default: `--collapse` without all five is refused, as are out-of-range values and a bad
  bracket.
- `PIN_ONE_WORKER` in `scripts/preset_pins.sh` is the preset with one worker. The preset's relay, fix-routing,
  case-C and finder-tasking features need ≥ 3 tags or > 1 subject, and refuse otherwise.

**First runs** (seed 5, 600 s; 30 × 30 m pile 3.66 m high; depths 0.5–3.5 m; central bracket; placeholders, not
citable).
- **Station geometry decides everything.**
  - The preset's line of 3 gateways 55 m from the pile gave mirror-ambiguous tier-1 TDoA and median errors of
    250–320 m.
  - 4 gateways on a ring around the camp (90, 90) left the pile outside the ring, and no worker got a fix.
  - With `--gwRidge=false --baseCampFrac=0 --boxHalf=50 --nGateways=4` (a 30 m ring centred on the pile), tier-1
    TDoA solved in 211 of 236 cycles.
- **Worker 1, median error (CEP50):**

| Arm | 1 worker | 20 workers |
|---|---|---|
| ca_tbl_full | 5.4 m | 6.1 m |
| static_868 | 654 m | 7.3 m |
| static_2p4 | never fixes | never fixes |

- Open: the 1-worker static_868 result (the pin removes the relays it uses with 20). The 2.4 GHz-only arm never fixes
  because 2.4 GHz through rubble to the 30 m ring is rarely heard.
- `subject_summary.csv`'s `fixCycles` counts only precise-tier fixes. Use the traces for 868 MHz fixes.

**Off: byte-identical.**
- Three reference runs (178 files) match.
- `scripts/merge_identity_check.sh` against `main`'s binary still gives 614 identical files.

**Gate G179** (`scripts/collapse_main_gate.sh`):
- 20 subjects in every arm;
- every worker still and inside the footprint;
- worker 1 at the same spot alone and with 20;
- the 1-worker ca_tbl_full arm fixes;
- the stations form the ring;
- three refusals.
Selftest: 4 doctored outputs, all caught.

## 40. The collapse link field with the preset's engines (`--collapseField`, default off; 2026-11-22)

`--collapse --collapseField` draws the link field (obs_* / truth_* files) inside the main simulator
(`RunCollapseField`) instead of running arms.
- **Engines.** Built by `CA_TBL_MAKE_CONFIGS`, exactly as in an arm, so the preset's ~20 engine switches apply. The
  standalone `scratch/ca_tbl_collapse_sim.cc` did not apply them. That is why its VAL-1 failed: the 868 MHz
  range-error leak and the receiver's clipping stage were on there.
- **Positions.** Buried devices are where the full runs put them (`CollapseBuriedPos`).
- **Isolation.** Interference is off ("link scheduled alone").
- **Extra output.** `truth_draws.csv` carries each draw's engine total loss for VAL-1.

**Validation on it** (rows VAL-* in `docs/SOURCES_COLLAPSE.md`; sourced 8-storey IND2 geometry, 4 stations at
56.45 m; seed 21): 11 of 12 checks pass.
- VAL-1 is exact (≤ 0.0001 dB over 30,078 draws).
- VAL-2 spans NIST's bounds (1.7–103.6 dB).
- VAL-6 reproduces SLOW-BR exactly (0.454, 0.704).
- UWB line-of-sight spread is 0.107 m, inside Benouakta's 0.10–0.33 m.
- **Fails:** 2.4 GHz line-of-sight spread at Zhou's 28–57 m is 5.11 m against the measured 1.27–3.2 m. At SNR ≥ 30 dB
  it is 2.9–3.1 m; lower-SNR links widen it through the CRLB term. The model is conservative for 2.4 GHz. Reported,
  not tuned.

Off: byte-identical (178 reference files; 614 files against `main`'s binary).

## 41. Copies of one broadcast collided with each other (`--interferenceFrameKey`, default off; 2026-11-22)

**Defect found (earlier simulator, every run with more than one field node on the mesh).** The channel delivers a
frame to each receiver through `EnginePhyProvider::EvaluateFrame()`, one engine call per receiver. Each call enters
the engines' interference registry as a transmission of the field node in the engine's node slot. For a gateway
beacon that is the receiving subject, not the gateway. So the second and later receivers of one broadcast found the
earlier receivers' entries overlapping in time and lost the frame.

**Measured.**
- Buried subjects 2..20, 30 m from four stations, heard no anchor in 84% of cycles; subject 1 (evaluated first)
  heard 4–6 in every cycle.
- At link level (DD 40, interference off) every one of them is heard about 100% of the time.
- On the open-site preset with 5 subjects (`main`'s ENV-SWEEP E0 configuration, seed 361, 1800 s), the subjects'
  median CEP50 is **2126 m without the fix and 3.6 m with it** (ca_tbl_full).
- Tag 0 changes too: static_868 CEP50 291 → 382 m on that seed. Its receptions also shared the registry with other
  receivers' copies.

**Fix.** Each registry entry carries a frame key; 0, the default, means none. Under `--interferenceFrameKey` the
provider sets one key per (sender, tier, time) before evaluating the receivers and clears it afterwards. Copies of
one frame then never interfere with each other, while different frames still do.

**Status.** Default off: every earlier result is byte-identical (178 reference files; 614 files against `main`'s
binary). It is **on** in the collapse study and will be pre-registered there.

**Owner decision needed.** Adopt it into the preset and re-run the multi-subject campaigns? Every
`subject_summary.csv` row for subjects 2..N on `main` and on this branch is affected, and tag 0's rows are affected
where several field nodes share the mesh.

**Gate G180:**
- off: subjects 2..5 starve (≥ 30% of cycles with no anchor; 49.5% measured);
- on: ≤ 5% (1.0%);
- tag 0 keeps its anchors in both.
Selftest: 3 doctored outputs, all caught.

## 42. Worker-to-worker cooperation (B4) and the depth bound (B2 theory) (2026-11-22)

**B4 (`coop` in `scripts/collapse/estimate_collapse.py`).** All workers are solved together: joint's residuals plus
the 868 MHz worker-to-worker links.
- **Coupling.** A worker-to-worker path leaves the pile above one worker and re-enters above the other (DD 37), so
  its excess is the two workers' own: P_ij = Ptx − L(|x_i − x_j|) − C_i − C_j, with no new unknowns.
- **Checked against the World.** C_ij − (C_i + C_j) has median 0.78 dB, 10th–90th percentile 0.28–2.35 dB (190
  pairs; 8-storey IND2; central).
- **One residual per pair** (median power over the slots heard). Repeated slots of a link whose shadowing is fixed
  only overweight it. With every slot used, coop was worse than joint (median 3.36 m against 1.63 m).

**Result** (preset-physics field, seed 31, 20 workers; not citable):

| Rescuer coverage | Median error, coop | Median error, joint | Within 2 m, coop | Within 2 m, joint | p90, coop | p90, joint |
|---|---|---|---|---|---|---|
| Full | 1.45 m | 1.63 m | 0.40 | 0.35 | — | — |
| Half | 2.30 m | 2.65 m | 0.45 | 0.40 | 16.9 m | 12.2 m |
| Quarter | 8.09 m | 5.32 m | — | — | — | — |

So cooperation helps the typical worker when rescuers cover at least half the surface, but makes the worst cases
worse. A rigidity check (only lean on neighbours that are themselves anchored; Eren 2004 / Aspnes 2006) is the
next step.

**B2 bound (`scripts/collapse/crb_depth.py`).** Cramér–Rao bound for a worker 2 m deep, ranging from a grid
around it:
- 2.4 GHz (σ 3 m): 0.6–1.8 m.
- UWB (σ 0.10 m): 2–6 cm.
- Holding the device low and high (0.3 and 1.5 m) gives with 26 contacts within 5 m (0.88 m) about what one height
  gives with 49 contacts within 10 m (0.82 m).
- The estimators' depth errors (median 1.3–2.6 m) are 1.5–3× the bound.

## 43. Phase 0: the workers compute on their own nRF52840 (`--phase0Timing`, output only; 2026-11-22)

`--phase0Timing` times every worker's `CaTblPolicy::Step()` (filter, 60-step smoother, particle acquisition,
escalation) on the host clock and prints one PHASE0 line. The run's files are unchanged.
- **Measured** on core 0 (taskset; 20 workers; 8-storey collapse; 600 s): 1077 µs per step for ca_tbl_full, 1019 µs
  for static_868.
- **CoreMark** on the same core under the same load: 25,134 (CM-HOST).
- **Scaled** to the nRF52840 (212 CoreMark, NRF-CM): 128 / 121 ms per 2.5 s step, i.e. 5.1 / 4.8% of the cycle.
- **Energy** at 3.3 mA · 3.0 V (NRF-ICPU0): 1.26 mJ per step = 1.82 J/h. That is 2.0% of the full system's radio
  energy (89.4 J/h) and 6.1% of static_868's (28.2 J/h).

**Decision** (plan rule: compute ≤ 10% of radio energy and ≤ 20% of the cycle). On-worker estimation passes as
long as the double-precision penalty on the single-precision M4F (NRF-FPU) is ≤ 3.9× for ca_tbl_full (≤ 1.6× for
static_868). No sourced penalty was found, so the result is stated as that bound (`scripts/collapse/phase0.py`). A
single-precision port of the filter makes it k = 1. Device-side estimation (the REALISTIC studies'
`--gatewayEdgeServer=false`) therefore stays.

**COLLAPSE-3** (`report/PREREG_COLLAPSE3.md`, registered before COLLAPSE-1's energy is looked at): hours on one
CR123A (16,740 J, BATT-CR123A) per worker, from COLLAPSE-1's 1800 s energy plus this compute.

## 44. B3, the rescuers' frame from their own ranges (`--frame uwb`, field estimator; 2026-11-22)

`estimate_collapse.py --frame uwb` places each rescuer point from its time-of-flight ranges to the stations:
- UWB where heard (σ 0.10 m), 2.4 GHz otherwise (σ 3.0 m), median over slots;
- the stations placed by their GPS fixes;
- a point with fewer than 3 station ranges keeps its GPS fix.

The workers are then located against these points.

**Result** (seed 31 field: 8 storeys, central, 20 workers; not citable). Median horizontal error and fraction
within 2 m:

| Frame | Median | Within 2 m |
|---|---|---|
| Assumed local frame, `--collapseLocalSigma` 0.10 m | 1.63 m | 0.60 |
| GPS fixes | 2.82 m | 0.45 |
| B3 | 3.66 m | 0.30 |

At the sourced station standoff (NIOSH-CZ, 56.45 m), UWB reaches a station on only 75 of ~16,000 point-station
links, so the points are placed by 2.4 GHz ranges, which are worse than GPS here.

**Conclusion, stated in the paper.** The localisation results that use the local frame assume a rescuer frame of
UWB quality. Reaching that frame needs rescuer-to-rescuer UWB over a few metres (not modelled), or stations closer
than the collapse zone. In the main simulator the finders' own position error is the earlier work's GNSS model
(`--finderPosSigma=2` in the preset, DD 20).

**DD 44 update: rescuers ranging each other (2026-11-22).** The field gets `--collapsePointLinksM=10` (rescuer
points draw links with every point within 10 m), and `--frame uwb` now solves all 128 rescuer points jointly:
point-to-point ToF, point-to-station ToF, and each point's GPS fix as a weak prior. On the seed 31 field it used
1,800 range pairs, 1,273 of them point-to-point UWB. Median horizontal error and fraction within 2 m:

| Frame | Median | Within 2 m |
|---|---|---|
| B3 (joint frame solve) | 2.50 m | 0.40 |
| GPS | 2.82 m | 0.45 |
| Assumed local frame (σ 0.10 m) | 1.63 m | 0.60 |

The rescuers' own UWB therefore improves on raw GPS, but does not reach the assumed UWB-quality frame. The likely
reason is that the frame's absolute placement still rests on GPS and 2.4 GHz station ranges; the remaining error is
mostly a common offset. Results that use the local frame are stated as conditional on that frame quality. Scoring
relative to the rescuers' own frame (where they dig) rather than in absolute coordinates is the next refinement.
Exploratory, not citable.

**DD 44 correction (2026-11-22).** The explanation above ("mostly a common offset") is **refuted**. The scorer's
`--relative` mode removes the rescuer frame's mean horizontal offset, as rescuers digging in their own frame would.
Results:

| Frame | Offset removed | Median, absolute | Median, relative |
|---|---|---|---|
| B3 | (+0.49, −0.20) m | 2.50 m | 2.71 m |
| GPS | — | 2.82 m | 2.48 m |
| Local | — | 1.63 m | 1.62 m |

The B3 frame's error is distortion between points, not a shift. The 10 m UWB mesh is tied to the stations by
2.4 GHz ranges (σ 3 m) and to GPS (σ 3.27 m), and these bend it. A denser or longer-range rescuer UWB mesh, or
stations within UWB range, is what the frame needs. Exploratory, not citable.

## 45. COLLAPSE-1/2/3 results (2026-11-22)

Full tables are in `report/PREREG_COLLAPSE{1,2,3}.md` (Results sections) and under `results/collapse1/` and
`results/collapse2_field/`.
- **Localisation.** Through 0.9 m of rubble (2 storeys), 94–99% of 20 workers are within 2 m (median 0.6–0.7 m).
  At 5–8 storeys it is 66–81% (median 1.0–1.5 m); in the heaviest rubble 27–55%.
- **Scaling.** 1 → 20 → 30 workers costs nothing measurable (H2, H6).
- **Designs.** Ours equals static_2p4 through thin rubble and beats it by 0.27–0.49 L2 through thick rubble. It
  equals static_868 through thick rubble (H3 fails in 3 of 9 cells, by up to −0.13) and beats it by 0.68–0.74
  through thin rubble.
- **Digging order.** Uncertainty-aware ordering (`spt`) gains up to +6.3 expected survivors out of 20 and never
  loses (H5; H8: 108 of 108).
- **Battery** (H7 fails for ours). The median crew member lasts 170–243 h on one CR123A, but the 5th percentile
  lasts 39–127 h, and a lone worker 25–34 h.
  - The energy goes to UWB: the lone worker spent 319 of 336 J on 512 UWB cycles, and crew worker 1 spent 174 J.
  - Under rubble, the full design keeps escalating to a tier that cannot get through.
  - Proposed, not built: a UWB escalation gate that requires UWB reach evidence for the buried device. It is a new
    mechanism and would need its own registration.
- **Estimators** (field). joint ≥ tof everywhere and ≥ rss in 3 of 4 cases; coop helps at half coverage (H11).
  Depth stays at 3.0 m median error, above 3× the CRB (H12 fails).
- **Stations (COLLAPSE-2 b, H9 holds).** At 8 storeys (central), L2 is 0.52 with 3 stations, 0.66 with 4 and 0.80
  with 6, on the same 56.45 m ring.

## 46. UWB futility gate (`--uwbFutilityCycles`, default 0 = off; 2026-11-22)

COLLAPSE-3 found the full design spending most of its energy on UWB under rubble (DD 45). The existing evidence
gate predicts UWB reach from geometry (a finder ranged within the UWB radius). Under rubble that prediction fails:
the finder is close, but UWB does not get through.

The new gate uses only the device's own radio outcomes (`CaTblPolicy`, all workers):
- on UWB with no UWB range for K consecutive cycles, it steps down to the entry tier;
- it then vetoes UWB escalation for a backoff that starts at `--uwbFutilityBackoffS` (60 s), doubles after each
  futile stay, is capped at 960 s, and resets when UWB works again.

K and the backoff are modelling choices (OURS), stated as such.

Exploratory (seed 901, 8 storeys, central, 600 s):

| Case | Energy, gate off | Energy, gate on | Other effect |
|---|---|---|---|
| Lone worker | 98.1 J | 19.5 J | CEP50 2.12 → 1.22 m |
| 20 workers, hungriest worker | 52.3 J | 19.1 J | CR123A life 53 → 144 h; L2 unchanged at 0.65 |

Gate G181: the lone worker's UWB energy at least halves (93.5 → 15.0 J).

## 47. Depth inside the main simulator (plan B2; `--collapseDepthSolve`, output only; 2026-11-22)

After each `Step()`, every worker's 2.4 GHz and UWB ranges to finders are recorded with the filter's horizontal
estimate and the finder's published position. At the end of the run, depth below the rescuers' feet is solved
(`CollapseSolveDepth`).
- **Model:** r = √(dh² + (1.5 + d)²) + β·d. The 1.5 m carry height is the earlier work's. β = 0.998 m/m is the
  midpoint of SLOW-BR's published span, with the half-span 0.544 m/m in each range's σ.
- **Data used:** ranges taken within 5 m horizontally only. Depth is observable only from near-vertical rays (DD 42).
- **Reporting:** a depth is reported only when its own σ is ≤ 1 m; otherwise NaN, meaning not observable.
- **Outputs:** `collapse_depth_<arm>_seed<N>.csv`; the World's true depths go to `collapse_truth_*.csv`. Both are
  digested.

Exploratory (5 storeys, central, 20 workers, 3 seeds, 30 min): 10 of 60 workers resolved, median depth error
0.69 m, inside the CRB's 0.6–1.8 m.
- Without β the same geometry gave 1.85 m (time of flight through rubble reads long).
- A first version that dropped ranges shorter than dh gave 8.5 m (deep bias).

Depth is limited by coverage: two finders rarely stand within 5 m of most of 20 workers.

## 48. The finders' frame inside the main simulator (plan B3; `--finderFrameSolve`, default off; 2026-11-22)

Each finder publishes the position solved from its own time-of-flight ranges, instead of its GNSS fix alone:
- ranges to the surveyed gateways and to the other finders' published positions;
- UWB where received (σ 0.10 m), 2.4 GHz otherwise (3.0 m);
- its GNSS fix as the prior, with the GNSS variance;
- height from GNSS vertical noise (6.63 m, GPS-SPS-AVG);
- 8 Gauss-Newton steps.

The ranges are drawn on separate engine instances with the arm's configuration, so they never enter the arm
engines' interference registry or move any other link.

Off: byte-identical for DD 46–48 together (178 reference files; 614 files against `main`'s binary). Gate G181
(+ selftest, 3 fixtures). Evaluated in COLLAPSE-4.

**COLLAPSE-4 (2026-11-22; `report/PREREG_COLLAPSE4.md`).**
- **The UWB futility gate fixes the battery:** the 5th-percentile crew member goes from 36–46 h to 169–193 h, and a
  lone worker from 25–59 h to 275–291 h on one CR123A (H13, 8/8). Crew localisation does not change (H14, 4/4).
  A lone worker's L2 falls in 2 of 4 cells (5 seeds), which is reported.
- **Depth (B2):** resolved for 17–23% of 20 workers in 30 min, median error 0.74 m (H15 holds).
- **Finder frame (B3):** costs nothing in 3 of 4 cells, −0.13 at 5 storeys low (H16, 3/4).

## 49. Time-of-flight rubble correction in the main simulator (plan B1; `--tofRubbleCorrect`, default off; 2026-11-22)

B1's joint calibration ran only in the link-field estimator (`scripts/collapse/estimate_collapse.py`). This switch
puts it on the device:
- **Where:** every 2.4 GHz and UWB range a worker uses. That is 8 call sites: subject polls, subject ranges,
  tag 0, and both relay legs.
- **Step 1, excess loss:** the device computes the excess loss of the received power over free space at the
  measured range (`CaTblTofRssiExcess`, system side: its own Tx power and the arm's propagation law; no World value).
- **Step 2, rubble delay:** the excess is converted to a rubble delay b = max(0, excess)/ρ, with
  ρ = A/(n−1) at the SLOW-BR / OES-LAYER midpoints:
  - 2.44 GHz: 60.27 dB/m, relative half-span 0.0473;
  - UWB: 136.28 dB/m, relative half-span 0.0260.
- **Step 3, correction:** the range is shortened by b, with two fixed-point passes and a floor of 0.5 m. The
  half-span is added to σ in quadrature.

Exploratory (seed 921, 20 workers, central, 1800 s; one seed, not a test):

| Storeys | L2 off | L2 on | Median CEP50 off → on |
|---|---|---|---|
| 5 | 0.85 | 0.80 | 1.1 → 1.0 m |
| 8 | 0.60 | 0.60 | 1.1 → 1.3 m |

The correction does not reproduce the link-field gain inside the full pipeline. The likely cause is that the
received power at 2.4 GHz and UWB already includes the multipath and shadowing spread, which the field estimator
averages over 16 points. It is tested in COLLAPSE-5 (H17); no claim is made before then.

## 50. Many devices on air (plan B5; 2026-11-22)

**Still-device slow cycle (`--stillSlowCycle=K`, default 0 = off).**
- **When it applies:** a buried or stopped worker (the device's own IMU stillness, as in the existing stationary
  detector) whose current tier is 868 MHz.
- **What it does:** the worker exchanges only every K-th cycle, staggered by worker id.
- **On a skipped cycle:** the 868 MHz radio sleeps, the neighbour table is kept, and the policy vetoes escalation
  for that cycle (`CaTblPolicy::SetQuietCycle`).

Exploratory (5 storeys, central, 20 workers, seed 921, K = 4): 9436 exchanges skipped.

| Measure | Off | K = 4 |
|---|---|---|
| L2 | 0.85 | 0.80 |
| Median energy | 34.8 J | 47.3 J |
| Cycles with no anchor | 0 | 38% |

**Negative result.** With fewer 868 MHz fixes, the filter's uncertainty grows, and the device escalates on its
next awake cycle. That costs more than the skipped exchanges save. The switch stays off, and the result is
reported.

**K-nearest relaying (`--relayChainK=K`, default 0 = the existing full chain).**
- **What it does:** each holder of a fix relays only to its K nearest neighbours (by its own estimates), so the
  chain has (n−1)·min(K, n−2) slots instead of refusing crews above about 7.
- **Exploratory (8 storeys, central, 20 workers, seed 921, futility gate on):** with K = 1 the relay round takes
  50 ms × 38 = 1.9 s.

| Relaying | L2 | Median CEP50 | Median energy |
|---|---|---|---|
| None | 0.60 | 1.1 m | 43.7 J |
| K = 1 | 0.55 | 1.7 m | 45.5 J |

Relayed ranges add their composed error (RELAYED_RANGING_ERROR_MODEL) and do not beat the workers' own
868 MHz links at this depth. The schedule now runs for 20 workers; the gain is not shown.

**Station broadcasts against the 10% access-point cap (`scripts/collapse/station_duty.py`).**
- **Model:** one batched 868 MHz reply per 2.5 s cycle (SF7, 125 kHz, CR 4/5, AN1200.13 time on air), with a
  13-byte header plus E bytes per worker. E has no source and is swept over 4, 6 and 8 bytes.
- **Results:**
  - N = 20: 6.6% / 8.8% / 11.1% duty;
  - N = 30: 8.8% / 12.3% / 15.8% duty.
- **Conclusion:** the cap holds for 20 workers at up to 6 bytes each, and for 30 workers only at 4 bytes.

## 51. Estimator baselines, rigidity, planned moves, synthetic gate and the dig decision (plans B4, B6; 2026-11-22)

**`estimate_collapse.py`:**
- **New baselines:**
  - `rsstri`: LoRaAid-style 868 MHz RSS trilateration;
  - `spawn`: SPAWN-type cooperative estimator, Wymeersch 2009, Gaussian message passing on the same links.
- **Rigidity check in `coop`:** a worker whose links to anchored nodes give a rank-deficient Jacobian (fewer than
  3 non-collinear neighbours in 3-D with the depth prior) is reported unresolved (NaN), not placed (Eren 2004;
  Aspnes 2006).
- **`coop_via`:** marks a worker placed only through other workers.
- **`--moves dopt`:** the rescuer goes next to the unvisited survey spot, among the 8 nearest, that maximises
  log det of the information matrix (Joshi & Boyd 2009). This uses the system's current estimates and received
  links only.

**Gate G182** (`scripts/collapse/synthetic_gate.py`, selftest `scripts/collapse_synthetic_gate_selftest.sh`):
- noise-free synthetic links from the system's own model;
- joint B1 recovers position within 0.05 m and C within 0.5 dB; ToF alone is biased by ≥ 0.5 m;
- coop places a worker heard only through 4 others within 0.10 m;
- coplanar (2 neighbours) and disconnected workers are refused;
- the selftest's two faults (rho off by 20%, rank check removed) are both caught.

**Range or dig (`score_dig.py`, B6).** Each minute, the system compares the expected total dig time, from its own
σ, with its value 5 min earlier. It starts digging when the saving is below the team-time those 5 min cost.

On COLLAPSE-1 seed 801 (20 workers):
- digging starts at 5–9 min (2 and 5 storeys, and 8 storeys high), or at 30 min (8 storeys central);
- expected survivors are equal to digging at 30 min in every case.

The survival function (DEBRUY-T2) is a day-scale step, so a 20–25 min earlier start is free time for the teams
but changes no expected survivor. That is reported as the result.

**COLLAPSE-5 (2026-11-22; `report/PREREG_COLLAPSE5.md`).**
- **ToF rubble correction (DD 49):** helps once five seeds are pooled. L2 rises by 0.07 / 0.08 (H17 holds); the
  single exploratory seed above was misleading.
- **Always-on vs single radios:** always-on gains 0.04–0.05 L2 at 12–13× the energy. 868 MHz alone is within 0.04
  of ours; UWB alone locates no one.
- **Stations:** two stations (collinear through the pile) give L2 0.09–0.15. A zero-station run was mis-registered:
  `--nGateways=0` keeps the default grid.
- **Crew size:** a crew of 10 is 0.12 worse at 8 storeys.
- **Field 2.4 GHz error (Mueller):** costs ours 0.11–0.16.
- **Link-field baselines:** published-type baselines without a rubble term are 16–43 m off. D-optimal moves gain
  nothing, and height spread does not improve depth.
- **Range-or-dig rule:** fails (62 of 108); it stops ranging too early.

## 52. No-leak fix for heights under collapse (`--collapseNominalHeights`, default off; 2026-11-22)

**The leak.** An audit of every World access in `scratch/ca_tbl_causal_sim.cc` found one system-side use of World
truth: DD 28's `HorizontalRange`. Its three call sites (tag 0, subjects, passive tags) passed the nodes' true
heights.
- On the open site those are the known 1.5 m carry height and the surveyed mast, so nothing leaked.
- Under `--collapse`, a buried worker's z is pile height − depth, and a finder's z is its standing height on the
  pile. Both are World geometry.
- Every COLLAPSE pipeline campaign ran with `--rangeHeightCorrect=true`.
- The DD 47 depth solver also took those already-projected ranges.

**The fix.** With the flag, the system projects with the heights it can know: the surveyed mast for gateways
(ids 101–500), and 1.5 m for every carried device. Everything else in the World access list is World-side:
- mobility and burial;
- engine construction;
- refusals;
- the field generator;
- the truth files, written apart.

DD 48's frame solve uses the true position only to draw its measurements. It does still take other finders' heights
from the truth, which is a small leak, recorded here; the flag does not change it.

**Exploratory (seed 921):** L2 0.60 → 0.55. Re-evaluated in COLLAPSE-6 (`report/PREREG_COLLAPSE6.md`).

**Gate G183** (`scripts/collapse_sim_leak_check.py`): every system-side function the extension added must name no
World identifier:
- the functions: `CollapseSolveDepth`, `RelayChainKNearest`, `tofRubbleFix`, the 4-argument `HorizontalRange`;
- the identifiers: `g_collapse.`, `CollapseBuriedPos`, `CollapseStandZ`, `collapseWorld`, `CaTblRubbleWorld`.

Its selftest plants `g_collapse.pileH` in a copy and must fail.

**COLLAPSE-6 (DD 52 evaluation; `report/PREREG_COLLAPSE6.md`).**
- **The leak:** it moved L2 by at most ±0.04 in any cell. The COLLAPSE-1 to -5 conclusions stand qualitatively,
  and the paper's pipeline numbers are now COLLAPSE-6's.
- **Verdicts that change with the fix:**
  - the ToF rubble correction's gain falls to +0.04, short of the registered +0.05;
  - at 5 storeys, always-on is 0.08 better, at 13× the energy;
  - the lone worker is 0.20 worse than 868 MHz alone (H31 fails), so its UWB gate setting is a trade-off to
    report, not a free fix.

**DD 48 residual (2026-11-22).** Under `--collapseNominalHeights`, the frame solve now takes a neighbouring finder's
height from that finder's GNSS height, not its true height. Off, it is unchanged. Re-tested in COLLAPSE-7.

**DD 41 adopted as the global default (owner decision, 2026-11-22).**
- `--interferenceFrameKey` is now on by default everywhere.
- Every result recorded before that date ran with it off and reproduces with `PIN_PRE_DD41`
  (`--interferenceFrameKey=false`, `scripts/preset_pins.sh`).
- `scripts/merge_identity_check.sh` appends the pin.
- G180 compares pin-off with the default.
- Verified: 178 reference files and 614 files against `main`'s binary are byte-identical with the pin.
- The full suite was re-run under the new default (`~/catbl_work/gates_dd41.log`); gates that reproduce recorded
  digests and changed are pinned, listed in the handoff.

**Phase 4 (own SX1262/SX1280 through-concrete measurements): out of scope for this paper (owner decision,
2026-11-22).** It is stated as a limitation and future work.

**Suite under the new DD 41 default (2026-11-22, `~/catbl_work/gates_dd41.log`).**
- Results: 134 pass; the recorded reds G11, G24 and G93 stay red. **The suite was not re-run after the pins**
  (correction 2026-11-23); the pinned gates were re-run one by one, and G17b was not.
- 18 behaviour gates written against the old default failed, because their scenarios relied on subjects that no
  longer starve:
  - G17/G17b, G46, G49, G51, G52, G57, G59, G60, G63, G67, G68, G99, G102, G110, G130, G167 (both).
  - Each is pinned with `--interferenceFrameKey=false` (PIN_PRE_DD41, a comment in each runner), like the DD 19/27
    pins.
  - Re-run pinned, all pass, runners and selftests.
- Two failures were not caused by DD 41, and both are fixed:
  - G92: the COLLAPSE-5/6/7 run sidecars were added under `results/collapse5/runs_*`;
  - G158: the estimator options `--frame/--moves/--relative/--rescuers` are now registered as tool options, and the
    stale scenario-flag prose is corrected.

## 53. Lone-worker rules (`--uwbFutilityLoneMaxBackoffS` DD 53, `--loneStay868` DD 53b; both default off; 2026-11-22)

Follow-up to COLLAPSE-6 H31 (owner decision: design a follow-up). A device is "lone" when its own 868 MHz
neighbour table holds no other worker's id; this is radio only.
- **DD 53:** caps the UWB veto backoff while lone. The pilot showed no gain and more energy. It is kept as a flag
  and is not registered.
- **DD 53b:** while lone and on 868 MHz, no 2.4 GHz dual-base fusion, and no escalation while 868 MHz gives ≥ 3
  ranges. Pilot (seeds 931–935): L2 0.60 → 0.80 / 1.00, energy 31 → 18 J and 45 → 20 J. Tested in COLLAPSE-8.
- **Off:** byte-identical (178 reference files with PIN_PRE_DD41; 614 against `main`).

**COLLAPSE-8 (DD 53b).**
- H33 4/4, but not discriminating: the configuration without the rule also meets the bound in 4/4 (correction
  2026-11-23). The L2 effect is mixed (-0.10 to +0.20, steps of 0.10); the battery gain is the measured benefit.
- H34 3/4: the rule is 0.10 below without it at 5 storeys, low bracket.
- H35 4/4: the crew is unchanged.
- H36 4/4: the lone worker lasts 261–510 h.
- `--loneStay868` is not adopted: a battery option. Its default stays off, so earlier results are unchanged.

## 54. A two-range fix keeps its geometry (`--sparseRangeGeometry`, default off; 2026-11-24)

Case A/B fused the crossing of two range circles as an isotropic position of variance 2(s0^2 + s1^2). With clustered gateways the
two lines of sight are nearly parallel, so the crossing is loose by an order of magnitude across them, and the round covariance hid it
(trace events on development seeds 701-703: 100-360 m jumps at a claimed 10 m; peer ranges anchored on such filters had mean z2 up to 550).
With the flag on the two ranges enter as ranges. Off is byte-identical (the new code is out of line so the code round it compiles as before).
Gate G184 (off and on runs, ten failing fixtures). Tested in REALISTIC-7 on new seeds.

## 55. No trigger beats the flat threshold (development study; nothing adopted; 2026-11-24)

Development seeds 711-716 (6, not evidence), DD 54 on, three sites, six-seed means: fixed_threshold with `--benefitSkip868` (and with
`--benefitSkip868Min3`, `--benefitHeartbeat868N=12`, `--benefitSkipNisMax=6.63`, each with `--benefitLambda=1000`) against ca_tbl_full and the flat threshold.
- The 868 MHz slot is about half of the hybrid's energy (18-19 of 30-39 J/h), so it is the only lever on energy.
- Skipping it saves 2.8-3.3 J/h (7-10 %) but costs crew availability at the office (A250 0.85 to 0.57-0.58) and at random gateways (0.65 to
  0.59-0.64, flat threshold); on the road it does not lose (A250 0.48 to 0.52, A25 0.43 to 0.48). Min3 does not lose but saves nothing (34.8 against 32.0 J/h at the office).
- None arrives sooner than the flat threshold by a margin that six seeds can separate.
So no trigger is proposed. The paper states that the flat threshold performs as well.

DD 54 stays default off (standing rule: extension switches default off); campaigns that use it pass the flag.

## 56. One 868 MHz duty-cycle ledger per device (`--sharedDuty868`, `--dutyRangeShare`, `--dutyReport868`; all default off; 2026-11-24)

The ranging side (energy model, off-time rule) and the MAC (trailing hour) each allowed the full 2.5 %, and neither counted the other. Counting
true on-air time (ranging plus every sent MAC frame), the development runs put every worker device at 2.59-4.77 % (80 device-runs, all above 2.5 %; `--dutyReport868`; an earlier
version said 3.6-4.8 %, read from one run); the
`duty_868` column and the "27 of 100 runs" quoted from it leave out most MAC frames and count some refused ones. With the flag, each side counts the
other's airtime over the trailing hour with a 0.5 % margin, and the ranging broadcast is paced at `--dutyRangeShare` (0.5, OURS) of the cap so
messages keep the rest; 868 MHz relative ranging past the cap is refused. Development seeds 721-724: no device above 2.5 %, at a price in crew accuracy
and arrival time. Gate G185. Searchers' devices are not covered.

**Correction, 2026-11-24, after REALISTIC-8.** Two omissions. (a) The reported peak was sampled after ranging exchanges only. (b) The bytes of relative
ranges carried on an entry (3 per range) were billed for energy but were in neither airtime total. A measure-only audit (sampled after every exchange,
carried byte and MAC frame) replayed all 220 of our REALISTIC-8 cells, CSVs byte-identical: 218 of 1200 emergency and 69 of 200 quiet-shift
devices peaked above 2.5 %, largest 2.64 %. `--dutyCountCarry` (default true) puts the carried bytes in the ledger; false reproduces REALISTIC-8.
Development seeds 721-722 with the fix: largest audited peak 2.488 % (crews of 5, 10, 15 and the quiet shift). G185 gains AUDIT and fixtures N12, N13.

## 57. Peer ranges fused by split covariance intersection (`--peerSplitCi`, default off; 2026-11-24)

A peer's position error was added to a range's variance as if independent of this filter's. Two devices that ranged the same peers, or each other,
share error, so the filter counted it twice. Split covariance intersection (Julier and Uhlmann) fuses the peer part consistently whatever the correlation;
omega minimises the posterior position trace over a grid. Development seeds 721-724: office coverage 0.77 to 0.89, no loss elsewhere. Gate G186. Needs
the ekf5 filter with `--ekf5FinderConsider`.

## 59. The smoother's heading random walk (`--ekf5WindowThetaWalk`, default off; 2026-11-25)

The sliding-window smoother (DD 21) kept heading as theta0 + b t over the window and over the prior it marginalises into, with no process
noise, while the filter and DC-1 both have an angle random walk (the filter's `ekf5NoiseDensity`). Over a shift the prior's confidence in heading and
bias grew without limit. With the switch, heading is one state per cycle and consecutive cycles are tied by theta_k = theta_{k-1} + b dt with variance
qTheta2, the value the filter already used; no new number. The old solver is untouched: the new one is `ca-tbl-imu-ekf-walk.cc`, because adding branches to the old functions
changed its compiled arithmetic in the last digit. Off state byte-identical (15 files, seed 731).

Development seeds (never evidence), quiet shift: coverage, old to new, CLUS3 731-734 .851/.966 .580/.909 .696/.908 .661/.951; RAND3 .804/.938 .898/.976 .957/.994
.713/.836; within 25 m not lower in any. ROAD3F4 731-738: crew coverage .818 to .872, arrival ours minus 2.4 GHz only +805 to +499 s [102, 1020]. Cause test (a throwaway
binary with the world's heading walk set to zero, CLUS3): the OLD smoother's coverage is .958 (732) and .872 (734) against .580 and .661 with the walk. Two seeds.

Not fixed: RAND3 position loss (three of four seeds within 25 m 20-38 % of the time). In a filter-level walk with a gateway cluster 3 km off, over 1500 cycles,
both smoothers are over-confident (NEES about 8). Four other synthetic set-ups did not reproduce the over-confidence at all. Gate G187. `ca_tbl_imu_test` holds a sanity check only.

## 60. One 868 MHz duty-cycle ledger per searcher's device (`--sharedDuty868Finders`, `--dutyReport868Finders`; default off; 2026-11-25)

DD 56 covered workers' devices only. Counted the same way (ranging replies plus every sent MAC frame), every searcher of ours was above 2.5 % on the development
seeds: ROAD3F4 731-738, 32 searcher-runs, median audited peak 4.59 %, largest 5.94 %; collapse, one 20-worker run, about 13 %. With the switch a MAC frame is held back and a
ranging reply is not sent when the trailing hour would pass the cap (DD 56's 0.5 % margin; nothing reserved, since a searcher paces no broadcast). Largest audited peak then 2.488 %.
Cost on 731-738, ours: arrival -116 s [-569, 229], crew coverage .818 to .822, within 250 m .521 to .513; the 2.4 GHz-only design is unchanged (its searchers peak near 1 %). A reply
is charged as one exchange, B11's symmetric approximation. Off state byte-identical (15 files). Gateways are not covered. Earlier results with
searchers therefore ran those devices above the cap; they are not re-judged here. Gate G188.

## 61. A constant bias per time-of-flight link in collapse: tried and rejected (2026-11-25; no code kept)

Trapped devices keep constant offsets, so repeated ranges over one link were suspected of sharing a rubble bias that the filter counts as independent. The tried switch gave every
2.4 GHz and UWB link a constant offset state with zero-mean prior variance 4.877 m^2 (from SLOW-BR, HAZUS-STOREYS and PILE-ALPHA), on top of DD 59. Development seeds 731-733, 20 workers, second half of
the run, means over 60 crew devices (coverage, share within 2 m), without it (DD 59 only) and with it: 5 storeys .702/.820 to .653/.623; 8 storeys .856/.776 to .783/.648; two stations
.429/.297 to .579/.187. Adding DD 49's rubble correction: .694/.675, .770/.633, .619/.266. It lowers coverage and accuracy with four stations and raises coverage only with two. Not tuned; rejected. DD 59 alone does not change collapse
coverage (.702, .856, .429 against .702, .842, .405). The collapse over-confidence stands.

## 62. The mast height in the 868 MHz time-difference solve (`--tdoaHeightCorrect`, default off; 2026-11-25)

Arrival stamps hold the slant distance to a 15 m mast; the solver is 2-D and DD 28's correction never reached it (the code's note puts the error under a metre beyond 100 m). In
collapse the stations are 43 m from the centre, and the constant error was fused up to about 350 times per device as independent. With the switch each stamp is moved by the slant minus the
ground distance at the last solution (dh = 15 - 1.5 = 13.5 m, DD 28's heights) and the solve repeated to 0.01 m, at most ten passes. System side only: surveyed mast and
nominal carry heights. Development seeds 731-733, 20 workers, second half of the run (mean over 60 crew devices: coverage, share within 2 m; median error): 5 storeys .702, .821, 0.97 m to .781, .849,
0.79 m; 8 storeys .842, .784, 0.92 to .844, .751, 0.83. Two stations: no time-difference fix, unchanged (.405). Size of the effect: with noiseless stamps the
2-D solve is off by a median 0.79 m at 5 storeys' station distance (largest 1.44) and 0.45 m at 8 (independent Python solve, 400 positions); one fix's noise is about 6 m, and on the same devices the measured
offsets hardly separate (0.34 to 0.29 m). The first hand estimate, about 2 m, was wrong. Per seed, coverage change with the correction: 5 storeys +.152, +.074, +.022 (with DD 63 -.020, +.037,
+.114); 8 storeys -.017, -.002, +.010 (with DD 63 +.022, +.028, -.017). So the correction removes a real, sub-metre bias; a coverage gain is not established, and it does not explain the collapse
over-confidence (0.95 is not reached). Gate G189 first judged coverage on one seed and failed by 0.001; it now judges the solve with near-noiseless stamps, and COLLAPSE-10 judges coverage.

## 63. World: the rubble delay in the 868 MHz arrival stamps (`--tdoaRubbleDelay`, default off; 2026-11-25)

Under `--collapse` the ranges carry the rubble path's excess delay (DD 36-37) but the arrival stamps did not, so every earlier collapse result gives the 868 MHz time-difference fix an optimistic
world. The switch adds the same path's bias (SLOW-BR) to each stamp; no draw is made. Same seeds and measures: alone, 5 storeys .734, .870, 0.96; 8 storeys .858, .771, 0.84. With DD 62: 5 storeys .787,
.851, 0.67; 8 storeys .868, .805, 0.67. The delay did not hurt on these seeds, which was not expected; three seeds. Off state of DD 59, 60, 62, 63 together: 40 of 40 files byte-identical (an open,
an emergency and a collapse run, seed 731).

## 65. DD 54, 56, 57 and 59 enter the preset (owner decision 2026-11-25)

`--specProfile` now sets `--sparseRangeGeometry`, `--sharedDuty868`, `--peerSplitCi` and `--ekf5WindowThetaWalk` to true. The program's own defaults stay false. DD 59's condition was its registered test: REALISTIC-11 C1 and C3
hold. An explicit flag wins; a preset-set switch whose prerequisite the user turned off is unused, not refused. DD 60, 62, 63 and 49 are NOT in the preset: not decided.
Every result recorded before this date ran with these off unless its flags say otherwise: to reproduce one, append `PIN_PRE_DD65` (`scripts/preset_pins.sh`). Campaign runners are not edited; they
name their flags and run a frozen binary. Gates written against the earlier preset carry the pin (`spec_profile_gate.sh` and `preset_efficacy_gate.sh`, which test the preset itself, do not).
Checked (seed 731, 1200 s, 56 CSVs): the preset equals the four flags given explicitly on the previous build, and the preset with the pin equals the previous preset, byte for byte. The first version of the
prerequisite guards ran before the filter choice was resolved and silently left DD 57 and 59 off; this comparison caught it.

## 64, 66. The quiet-shift position loss: two repairs tried and rejected (2026-11-25/26; no code kept)

At RAND3 a worker is either located or lost for most of the shift. Two runs traced (732, 733) were identical with and without the smoother until acquisition handed over; then the smoother's empty window dropped the filter's prior,
uncertainty passed 500 m and acquisition restarted (62 times in one run). DD 64 seeded the window from the filter; DD 66 refused to hand over a cloud wider than `--reacquireSigmaM` (the guard's median range is set by noisy
868 MHz ranges, so clouds over a kilometre wide pass). On seeds 731-738 DD 64 was mixed, and DD 64 with `--acquireHandoverCurvature` also. The choice rule for new seeds 741-748 was written before any run
(RAND3 share within 25 m up by 0.05; ROAD3F4 and quiet coverage at least 0.85 and not down by more than 0.03). Means, DD 59 and 60 on in the emergency cells:
baseline RAND3 .901 coverage, .600 within 25 m, CLUS3 .942, .715, ROAD3F4 coverage .897; DD 66 .970, .597, .922, .635, .918; DD 64 .899, .602, .943, .724, .815; both .864, .635, .910, .674, .833.
None passes: DD 66 and DD 64 do not raise RAND3's share, and both together miss 0.05 and the ROAD3F4 coverage rule. DD 64 raises ROAD3F4's share within 250 m (.599 to .731) at a price in coverage. Off state byte-identical (15 files). The position loss
is reported as a limitation.

Two-station collapse: `--acquireHandoverCurvature` was tried on seeds 741-743 under a rule written beforehand and lowered coverage (.819 to .678 in the second half of the run, share within 2 m .432 to .366): rejected.

**Suite, 2026-11-26 (f90cb0699, with DD 65):** every registered gate ran; G11, G93 and G24 fail, the recorded reds. G24's content changed with the preset: "relayed ranges admitted" is now zero in the main run (it
was not before), and "Case C shapes at the base" and "fixes at hop depth 2" are no longer zero; its selftest fixture N14 fails as a consequence. Checked after the suite (main-run shape,
seeds 7, 8, 9, admitted relayed ranges): with DD 65 0+0+0, with the pin 0+0+1, DD 65 without DD 54 0+0+0, without DD 56 0+1+0, without DD 57 0+0+0, without DD 59 0+0+1. The population is
0 or 1 in 2700 s either way, so the zero is not attributed to any one switch; relayed ranges are practically unused in this run with or without DD 65.

## 67. DD 60, 62 and 63 enter the preset; DD 49 does not (owner decision 2026-11-26)

`--specProfile` now also sets `--sharedDuty868Finders`, `--tdoaHeightCorrect` and `--tdoaRubbleDelay` (the last acts only under `--collapse`). `--tofRubbleCorrect` (DD 49) stays off: COLLAPSE-12 H49, H51 and H52
failed and the development runs showed no help in the high bracket. `PIN_PRE_DD65` now pins all seven off, so every gate pinned by DD 65 still tests what it was written for; `PIN_PRE_DD67` pins only the three.
Checked: preset equals the three flags given on the previous build, and the preset with PIN_PRE_DD67 equals the previous preset, byte for byte (open site 56 CSVs, collapse 58 CSVs, seed 731).
## 68, 69. Two more collapse over-confidence repairs, tried and rejected (2026-11-26; no code kept)

DD 68 (`ekf5NisAdapt`, never built into the tree, covariance matching: range variances times the running NIS mean when above 1). Seeds 751-758 under a rule written before any run (four-station coverage up by 0.03 on average). Second half
of the run, B -> NA: central 5 / 8 storeys .839/.823, .865/.852; high .678/.664, .846/.815; two stations .484/.471. Fails. Single ranges are about consistent (scatter 1.06-1.14 times the claimed sigma), so the running NIS
does not see the over-confidence.
DD 69 (`ekf5LinkConsider`, never built into the tree, repeated ranges over one link share an error of variance 4.877 m^2, from SLOW-BR, HAZUS-STOREYS and PILE-ALPHA, considered not estimated). Seeds 761-763, same rule. B -> LC: central
.862/.888, .814/.813; high .517/.518, .706/.710 (mean +0.007); two stations .493/.583. Fails. Its off state was NOT byte-identical (24 of 133 files against the committed build), so it could not have been kept as
written anyway. With DD 49 added (reported only): central .952, .882; high .580, .706; two stations .677.

**Suite, 2026-11-26 14:11 (819e984f6, with DD 67):** every registered gate ran; 158 verdicts pass; G11, G93 and G24 fail, the recorded reds, with the same verdicts as the run on f90cb0699 and the same G24 content.

## 70. The particle count as a flag (`--acquireParticleCount`, default 2000; 2026-11-26)

V4's 2000 particles per node were OURS and fixed in code. The flag exposes them so the count can be swept (REALISTIC-12). Default 2000; off state byte-identical (56 files, seed 731), and an explicit 2000 too.

## 71. Two stations in collapse: a deployment limit, not a filter defect (2026-11-26; development seeds 761-763, not evidence)

With two stations the pile's centre lies on the line between them. Every filter repair tried left two-station coverage near 0.5 (DD 61, 64, 66, 68, 69 and `--acquireHandoverCurvature`). A sweep of what the site could deploy,
20 workers, 5 storeys, central bracket, second half of the run (coverage, share within 2 m, median error): two stations with 2 searchers (the preset) .493, .146, 7.3 m; with 4 .467, .219, 5.4 m; with 8 .531, .241,
4.1 m; with 12 .426, .238, 4.0 m; three stations with 2 searchers .740, .773, 1.05 m. More searchers improve accuracy but not coverage; a third station fixes most of both. The paper states it as a deployment rule:
at least three stations not on one line. Three seeds; registered evidence for the rule is COLLAPSE-12's four-station cells against its two-station cells.

## 72. High rubble and the four-station gap: more stations help little (2026-11-26; development seeds 761-763, not evidence)

8 storeys, 20 workers, second half of the run (coverage, share within 2 m, median error). High bracket: 4 stations .706, .250, 17.2 m; 6 stations .699, .233, 14.5 m; 8 stations .770, .283, 11.3 m; 4 stations with 8 searchers
.690, .212, 15.1 m. Central bracket: 4 stations .814, .738, 0.84 m; 6 .853, .816, 0.70 m; 8 .848, .846, 0.55 m. Unlike two stations (DD 71), neither limit is mainly geometric: in the high bracket the error stays above 10 m with
twice the stations, and with central rubble coverage stays near 0.85 while accuracy improves. Both are stated as limitations of the radio physics and of the filter's over-confidence.

## 73. Collapse over-confidence: depth-aware finder ranges and 868 MHz correlation, tried and rejected; the quiet-shift loss is coverage (2026-11-26)

Diagnosis (seed 761, traced, development): the four-station workers outside their bound are located precisely (scatter 0.2-0.5 m) with a constant offset of 1-8 m. Two sources: finder 2.4 GHz / UWB ranges are read
as horizontal while the worker lies 1.5 m plus its depth below the finder's device (ranges 2.6 and 4.7 m long at 15-22 m), and 868 MHz-only workers fuse about 700 RSSI ranges and 170 TDoA fixes per half-run as
independent although a still worker's link errors repeat. DD 73 (`collapseDepthProject`, not kept in the tree (patch ~/catbl_work/dd73_rejected.patch): finder ranges projected with the worker's running DD 47 depth and the rubble slowing over the ray's part inside the pile) and
the existing `--rssiCorrInflate` were tried on seeds 771-773 under the DD 68 rule written before the runs. Coverage B / DD 73 / RC / both: central 5 storeys .885/.862/.886/.903, 8 storeys .731/.758/.761/.798;
high .633/.606/.646/.670, .762/.769/.738/.748. Mean gain -0.004, +0.005, +0.027 against 0.03 required: none passes, nothing kept (DD 73 off state was byte-identical, 23 files). `--rangeBiasStates` is refused
under ekf5 and was not tested. The over-confidence stays a limitation, now with its cause stated.

Quiet shift: at RAND3 a crew device averages about one anchor per cycle and a fix in 4-29 % of cycles (REALISTIC-12 archives), so one anchor rarely fixes it. Five stations from the same generator (development
781-788: within 25 m .581 to .883) was registered as REALISTIC-13 (seeds 2001-2020): +0.282 [0.133, 0.432], coverage 0.948. Both predictions hold: a deployment rule, no code change.

## 74. TDoA fixes of still workers as correlated, tried and rejected (2026-11-26; no code kept)

`tdoaCorrInflate` (not kept; patch ~/catbl_work/dd74_rejected.patch) scaled each tier-1 TDoA fix's covariance by B2's AR(1) factor (same d_corr and cap; mean factor 96 on still workers), the one repeated-error path DD 61, 68, 69 and 73 left alone. Seeds 791-793,
the DD 73 rule written before the runs. Coverage / share within 2 m, B -> DD 74 + `--rssiCorrInflate` + DD 73: central 5 storeys .851/.903 -> .851/.730, 8 storeys .852/.806 -> .898/.491; high .650/.477 -> .810/.430,
.738/.313 -> .822/.228. Coverage rises (mean +0.073) but the share within 2 m falls by up to 0.32 (DD 74 alone up to 0.45): fails. Off state byte-identical (23 files). The repeated TDoA fixes carry most of the accuracy;
weighting them honestly for a still worker costs that accuracy. Collapse coverage near 0.85 with four stations is therefore an accuracy-versus-honesty trade-off of the radio data, stated as such.

## 75. `--sigmaShadow`: the published uncertainty from a correlated-error shadow (2026-11-26; default false)

DD 74 showed that weighting a still worker's repeated 868 MHz ranges and TDoA fixes as correlated inside the filter makes the bound honest but loses accuracy. DD 75 keeps the filter and its estimate unchanged and publishes
max(traceSigma of the filter, trace of a shadow): a 2-D information sum of the cycle's own measurements linearised at the filter's estimate, 868 MHz RSSI ranges and tier-1 TDoA fixes with variance times B2's AR(1) factor
(rho = exp(-moved / d_corr), moved by the ESTIMATE, B2's d_corr 30 m and cap 100 from CaTblPolicyConfig), 2.4 GHz / UWB ranges at their own sigma, forgetting by the estimate's displacement squared. System side only.
Off: not called; byte-identical (23 files against the committed build, seed 761). Development seeds 801-803 under a rule written beforehand: mean four-station coverage gain +0.238, every cell up, share within 2 m identical;
the bound is wider (central median 1.4-1.7 m -> 5.2-8.6 m against 0.8 m median error). Gate G190 with selftest (11 fixtures). Registered as COLLAPSE-13.
COLLAPSE-13 (seeds 2101-2110, 100/100 rc 0): H60-H63 all hold. Mean four-station coverage gain +0.207 [0.179, 0.235]; with DD 75 coverage K5 0.904, K8 0.942, H5 0.989, H8 0.982 (K2, two
stations, 0.697); share within 2 m unchanged in every cell. Price: the median published bound grows K5 1.45 -> 4.72 m, K8 1.75 -> 9.03 m, H5 3.09 -> 21.4 m (median errors 0.72, 1.01, 3.52 m).
Still default false; adopting it as the collapse preset's uncertainty is an owner decision. Open site untested.

## 76. Gate G191: Phase 0 and the digging order (2026-11-27; no simulator change)

Phase 0 (DD 43) and the B6 digging order (DD 41, 51) had no gate. G191 (`scripts/phase0_dig_gate.py`) checks: phase0.py's defaults
against NRF-CM and NRF-ICPU0; DD 43's numbers from its measured inputs (127.7 ms, printed 128 in DD 43; 5.1 %; 1.82 J/h; 2.0 %;
k_dp <= 3.9, static_868 <= 1.6); `--phase0Timing` output-only (56 CSVs identical, one PHASE0 line); survival() against DEBRUY-T2's
fractions; the dig-time formula; the four system policies unchanged when the truth moves (the oracle changes); range_or_dig's start
rule on synthetic sigmas. Five mutated copies (a policy reading the truth, a survival step, the dig-time formula, the CoreMark and
current defaults) each fail the check they break. score_dig.py's orderings moved into `policies()`, a pure refactor: output identical
on seven COLLAPSE-13 runs and option sets.

## 77. DD 75 enters the preset, collapse only (owner decision 2026-11-27, option (b))

COLLAPSE-13 (H60-H63 hold) made DD 75 the candidate for the collapse preset's published uncertainty. The owner approved it on the
condition of a digging-order re-run. DIG-75 (`report/PREREG_DIG75.md`) found that D1 and D2 hold but D3 fails: ranking by DD 75's wider bound loses 0.38
expected survivors on average (worst -2.92, K8). The owner chose option (b): adopt DD 75 for collapse, and register the study that ranks the dig order
by the filter's own covariance (DIG-77, `report/PREREG_DIG77.md`).
- `kSpecProfile` sets `--sigmaShadow=true`, and DD 75 acts only under `--collapse`, whether the preset or an explicit flag sets it, as DD 63's
  `--tdoaRubbleDelay` does. The open site is unchanged, and the preset equals its own settings given as flags (G24 EQUIV). A first version
  (83870b64b) let an explicit flag act off the pile. The full suite caught it: G24 EQUIV, 5 of 56 CSVs differing, because eq_flags passes every preset
  entry explicitly. It was corrected before any campaign used that binary off the pile. DD 75's open-site development check (seeds 811-813)
  ran on COLLAPSE-13's frozen binary and cannot be repeated on the current one.
- `PIN_PRE_DD65` and `PIN_PRE_DD67` now also carry `--sigmaShadow=false`, so every gate pinned to an earlier preset is unchanged. The new `PIN_PRE_DD77`
  pins only DD 75. G190 uses it: that gate tests DD 75 as a switch on DD 67's preset.
- `score_dig.py` gains the `sptf` policy (spt keyed by pxx + pyy). It is present only when the traces carry the covariance (`--traceCovariance`,
  `--traceSubjectConsistency`). G191's no-leak check covers it, with a sixth fixture (sptf reading the truth).
- Checked (seed 731, 600 s; the new build against d8c364a4c's): open-site preset 56 CSVs identical (no DD75 line). Collapse preset with
  `--sigmaShadow=false` against the old preset: 133 CSVs identical. Collapse preset against the old preset with `--sigmaShadow=true`: 133 CSVs identical (DD75
  line present). `spec_profile.txt` lists `sigmaShadow=true` in both, as DD 67's `tdoaRubbleDelay`. G191 passes (6 fixtures); score_dig.py's output on
  COLLAPSE-13's traces (no covariance columns) is unchanged.
- Re-checked after the correction (seed 731, 600 s, against d8c364a4c's build): open site 56/56, collapse pinned 133/133, collapse default against the old build with DD 75 on 133/133 identical. G24 EQUIV is 0 of 56 differing again; G24's remaining reds are the recorded population zeros (tier-1 TDoA solves, relayed ranges, subjects' TDoA solves). G190 passes. DIG-77's collapse runs are unaffected: under `--collapse` the corrected binary equals the one they used.

## 78. `--finderDigestBothLora`: a searcher with both LoRa radios asks on both (2026-11-27; default false)

REALISTIC-11 H1 failed at CLUS3 (ours +121 s against 2.4 GHz only) and ROAD3F4 (+542 s). Cause, from its run logs: DD 30 let a 2.4 GHz-only party poll
for position entries (DIGEST) and steer on its 2.4 GHz table; every other arm's searchers, though they carry a 2.4 GHz radio, still polled and steered on 868 MHz
only. At the end of CLUS3 s1501 the searchers' casualty entry was 2128.8 s old under ours and 27.5 s under 2.4 GHz only (polls on 2.4 GHz 0 against 720), and
over seeds 1501-1520 they circled a stale last known position 2019 finder-cycles against 586 (ROAD3F4 3981 against 1444; RAND3, where ours wins, 1201 against 1116).
The searchers' 868 MHz cap (DD 60) is not the cause: with it off (dev seeds 771-778; 771-773 were also DD 73's, collapse cells) the circling was unchanged
(1998 -> 2041, 4066 -> 4025). A cap on replies alone (half the budget) was dropped before any arrival run: replies never exceeded 1.21 %.
With the switch, under every arm with both LoRa radios (not static_868, static_2p4, static_uwb) each searcher also sends its DIGEST on 2.4 GHz and every read of
its table returns the fresher of its 868 MHz and 2.4 GHz entries. 2.4 GHz has no duty cap; the frames are charged as any other. System side only.
Off: byte-identical (218 CSVs against 7c2700c3d's simulator, seed 779); with it on, static_2p4 and static_868 are byte-identical too.
Dev seeds 794-799 (ours - 2.4 GHz only, arrival): CLUS3 +150 [-3, 405] -> -4 [-13, 3]; ROAD3F4 +449 [-10, 1275] -> +375 [-77, 1224] (one scenario, 796, where
the worker's own estimate is 58 m off, carries it); ROAD1 and RAND3 not clearly changed (+90 [-217, 542], +30 [-25, 97]). Casualty-entry age 2047 -> 15 s at CLUS3.
Gate G192 with selftest (8 fixtures). Registered as REALISTIC-14. Evidence: ~/catbl_work/diag_h1/keep/DEV_DD78.md.

## 79. `--acquireMirrorTest`: the window smoother tests its track against the camp-line mirror (2026-11-27 to 11-29; default false)

REALISTIC-14 T1 (report/DIAG_MIRROR_2026-11-27.md): on ROAD-type sites both searchers stand at the camp directly below gateway 101, so every precise
anchor lies on the line x = −4000 and the ranges cannot tell the worker's side of it. In 10-30 % of ROAD-type runs every design locks on the mirror
image (0.5-2.7 km off, small reported spread). Development record of v1-v10, each with a rule written before its run:
`~/catbl_work/campaigns/DEV_PLAN_741.md`. v1-v7 were rejected; v8 fixed the locks but flipped correct tracks; v9 failed on an identity bug.

Design (v10, 63e562c81). Every 20th full-window solve (`WinSolve`, and `WinSolveWalk` of DD 59), two window solves without the history prior:
from the trajectory (va) and from its joint mirror (vb). The joint mirror reflects the worker's positions and the searchers' effective positions
(mean reported position plus offset) together, across the line through two window points that fits the ranges best. The reflection is
applied only when all of these hold:
- C2': the ranges do not already reject the mirror (cost(mirror) ≤ cost + 10.83).
- C3: vb converged to the mirror root, i.e. it is nearer reflect(va) than va.
- The window cost drops by more than the k-th threshold, α_k = 0.001 · 6/(π² k²) (a run's chance of any false flip ≤ 0.001).
- C4: the motion terms alone (odometry with dwell, heading walk, magnetometer) also drop by more than that threshold. The joint mirror is a
  symmetry of the ranges; only motion chirality separates the sides.

Constants: docs/SOURCES_COLLAPSE.md §11 (rows CHI2-1-999, MIR-ALPHA, MIR-SPEND, CHI2-SF, MIR-*), checked by `scripts/check_dd79_sources.py`.
Off (flag absent or false): byte-identical to 807f55b26 (274 files, seed 1045; seed 1069 in v10). System side only: radio, IMU and reported
positions; the camp line is not given to the filter.

Development result, v10 (seeds 1069-1092, ROAD3 / ROAD3F4 / CREW10, PASS WITH BENEFIT under the v6 rule): runs locked at 300 s, off → on:
ours 8 → 1, flat threshold 8 → 2, 2.4 GHz only 13 → 0. No correct track was reflected in v9 + v10 (74 reflections). One seed worse by
> 120 s (2.4 GHz only ROAD3 s1082: a correct reflection, but no searcher arrived). Pooled over v9 + v10 (same design), ours ROAD3F4 +0.4 s.
Registered as MIRROR-1 (report/PREREG_MIRROR1.md). DD 79 enters the preset only on the owner's decision after MIRROR-1.

## 80. DD 78 enters the preset, open site only (owner decision 2026-11-27)

REALISTIC-14 (`report/PREREG_REALISTIC14.md`) ran DD 78 on for every design with both LoRa radios: no site is clearly later than 2.4 GHz only any more
(REALISTIC-11: CLUS3 +121 s, ROAD3F4 +542 s; REALISTIC-14: CLUS3 -1 s [-5, 3], ROAD3F4 -110 s [-505, 252]); H1 and H2 still fail on wide intervals at ROAD3
and ROAD3F4. The owner made DD 78 a default.
- `kSpecProfile` sets `--finderDigestBothLora=true`. DD 78 acts only without `--collapse`, preset or explicit (DD 77's scope rule, so G24 EQUIV holds):
  REALISTIC-14 tested the open site only, and every collapse result stays as registered. Extending it to the pile would need its own registered check.
- `PIN_PRE_DD65`, `PIN_PRE_DD67` and `PIN_PRE_DD77` now also carry `--finderDigestBothLora=false`, so every gate pinned to an earlier preset is unchanged.
  The new `PIN_PRE_DD80` pins only DD 78. G192 uses it: that gate tests DD 78 as a switch on DD 77's preset.
- Checked (the new build against 807f55b26's, seed 779 open site at CLUS3 with four designs, 1200 s; seed 731 collapse, 600 s): open-site preset with
  `PIN_PRE_DD80` against the old preset: 218 CSVs identical. Open-site preset against the old preset with `--finderDigestBothLora=true`: 218 identical (four
  DD78 lines). Collapse preset against the old preset: 133 identical, and with an explicit `--finderDigestBothLora=true` also 133 identical (no DD78 line).
  `spec_profile.txt` lists `finderDigestBothLora=true` in both, as DD 77's `sigmaShadow`. G158 passes.

## 81. The collapse World in `deployment.json`, and a 3-D view in the console (output only; 2026-12-08)

The console showed every run on a flat x-y map. A collapse run (`--collapse`, DD 39) is not flat: workers lie 0.5 to 3.5 m under a pile 3.66 m high, searchers
walk on its top, the stations stand on 15 m masts, and the rubble the signal crosses depends on depth (DD 36-37). The console had no way to see that: `nodes_*.csv` carries
only x and y, and nothing written to the run directory said where the pile was.
- **What the simulator writes.** With `--collapse --vizEvents`, `deployment.json` gains one `"collapse"` object: the footprint, the pile height, the depth range, the
  bracket, the seed, the surveyed mast height (15 m, `HorizontalRange`), the carried-device height (1.5 m), and for each worker its id, x, y, z and depth, taken from
  `CollapseBuriedPos(seed, k)` (the same call the run places the worker with: the measured tag is node 1, peer k is node 1 + k). It draws no random number and
  changes nothing else. Without `--collapse` the file is what it was.
- **Checked (this build against the one before it; seed 7, `--specProfile`, `ca_tbl_full`, 150 s, `--trace --vizEvents`, no collapse):** 61 files in each
  directory, all byte-identical but `run_id.txt` (the build stamp). A collapse run's block was read back: worker 1 is at (12.5956, 11.8802), the place its trace's
  `trueX, trueY` give.
- **The console** (`ui/`): two scenario buttons, **Collapse - 20 workers** and **Collapse - 1 worker** (the 1-worker run uses `PIN_ONE_WORKER` from
  `scripts/preset_pins.sh`, read at run time); `GET /api/collapse` returns the geometry; the 2-D map draws the pile's footprint; and a 2D / 3D switch (default 3D for a collapse run)
  shows the pile in layers, coloured by the rubble loss accumulated from the top at a chosen band (868 MHz, 2.44 GHz, UWB), with the buried workers at their true depth, each
  worker's filter estimate (a ring on the surface, joined to the true place by a line: the filters are 2-D, so depth is not estimated), the searchers on top with their trails,
  the stations on their masts, and the packets of the current cycle. A side view (x against depth, depth to scale and stretched vertically, said so on its face) is beside it.
  The rubble loss per metre is the World's own number, computed in `ui/static/view3d.js` from the constants and formulas of `ca-tbl-rubble-world.cc` (rows OES-LAYER-*,
  OES-MEAS-80, ITU2040-T3-CONC, ETA-*, UWB8-HIGH); a change there needs the same change in that file.
- **What it is not.** Ground truth (solid markers, layer colours) and belief (rings) are drawn apart on purpose. The pile's footprint, height and depth range are
  DD 39's placeholders, not sourced scenario choices, and the console says so in the button's tooltip. Heights are drawn x3 by default (x1 is true scale; the pile then looks flat),
  and the page says which. No result changes, and no preset.

## 82. `--benefitArm` (default `fixed_threshold`; 2026-12-11)

TII-1's predicted-benefit rule (`--benefitLambda`, with `--benefitSkip868` for the 868 MHz slot) could only drive the `fixed_threshold` arm. The question it was built to answer, whether CA-TBL's own arm
profits from the same sensor-selection criterion, could not be asked. `--benefitArm` picks the arm(s): `fixed_threshold` (the default), `ca_tbl` (`ca_tbl_full` and `ca_tbl_no_integrity`) or `both`. Any other value
exits 1 with `FATAL: --benefitArm=... must be one of: fixed_threshold, ca_tbl, both`.
- **What it does.** The simulator hands `--benefitLambda` to the policy only for the selected arm(s), and `--benefitSkip868` acts only on them (`BenefitArmSelects`, `scratch/ca_tbl_causal_sim.cc`). The policy's
  `benefitRule` now holds for `FIXED_THRESHOLD`, `FULL` and `NO_INTEGRITY` whenever lambda is non-zero (`ca-tbl-policy.cc`). It is tested before the PCS branch, so on a `ca_tbl` arm the rule replaces the PCS
  escalation trigger and, through the same bool, the PCS de-escalation test. The integrity and suspect logic is untouched. With `ca_tbl`, `fixed_threshold` goes back to the plain flat variance threshold.
- **Default off, byte-identical.** Nothing else in the policy reads `benefitLambda`, and under the default `--benefitArm` every arm gets the lambda it got before (`fixed_threshold` the flag's value, the others 0).
  Checked (`scripts/benefit_arm_gate.sh`, G198; seed 7, `--specProfile`, 300 s, `--trace=false`, `ca_tbl_full` + `fixed_threshold`; the binary built at `fc851a0b3`'s simulator sources against this one):
  110 files byte-identical with no benefit flag (V0), and 110 with `--benefitLambda=1000 --benefitSkip868=true` (V1); `run_id.txt` is excluded (it carries the binary hash and the command line).
- **The switch moves only the arm it names.** With `--benefitArm=ca_tbl` (same flags as V1) the `fixed_threshold` row of `arm_summary.csv` equals V0's, and the `ca_tbl_full` row differs (totalJ 2.475 -> 2.066, escalations 7 -> 2,
  rmseM 36.99 -> 35.62, fixCycles 104 -> 89); 868 MHz slots skipped on the `ca_tbl_full` arm: 115 of 327. One run, one seed, 300 s: this shows the switch works, not that the rule helps CA-TBL.
- **Not in the preset.** No row in `kSpecProfile`, so no preset run changes. Any claim that the benefit rule helps or hurts `ca_tbl_full` needs a registered campaign (pre-registration, several seeds, the Pareto
  arms), as TII-1 itself had (PARETO-1/2).
- **Gate.** G198 runs V0-V3 and negative fixtures (`scripts/benefit_arm_gate_selftest.sh`). The byte-identity checks need a reference binary (`BENEFIT_ARM_REF`); without one the gate says NOT RUN for them.

## 83. `--benefitZeroGainCheapest` (ZG-1; default false; 2026-12-11)

**Status: not adopted as a stand-alone result (campaign verdict TRADES); registered as a component of W7, W8 and W14.**
BEN, LOST and MIRROR all found CA-TBL costing more energy than the flat threshold on A_cur (+0.16, +0.39, +0.24 J). The traced cause: CA's unreachable subjects were held on active 868 MHz
(63.6% of the time against FT's 20.0%), because the benefit rule's only 868 -> 2.4 GHz trigger needs three ranges within the 2.4 GHz radius. ZG-1 lets a node on 868 MHz escalate to 2.4 GHz when the
predicted gain of 2.4 GHz and of UWB is zero and its MEASURED mean per-cycle energy on active 2.4 GHz is below that on active 868 MHz (each from at least 10 cycles).
- **What it does.** One extra escalation reason inside the benefit-rule block of `ca-tbl-policy.cc`, on the arms `--benefitArm` selects, only with `--benefitLambda > 0`. Nothing else reads it.
- **Default off, byte-identical.** The campaign's own check Z4 compared `fixed_threshold` and `static_2p4` OFF against ON: 4560 comparisons, 0 differing. G199's N1r sets the flag off explicitly and compares 110
  files against the REG-B binary: identical.
- **Registered result (ZEROGAIN-CATBL, seeds 3261-3280, `report/ZEROGAIN_CATBL_RESULT.md`): TRADES.** A_cur dE -0.63 J [-0.83, -0.45], dA5 -0.027 [-0.063, +0.007] (margin not met); B_cur dE -3.21 J,
  dA5 -0.001. The flag moved subjects' 868 occupancy from 0.636 to 0.278 and saved 1.13 J on A_cur, at the price of switches per subject 39.4 -> 84.8.
- **Not in the preset.** It is on in every W7/W8/W14 command line (`scripts/reg_b/runone.py`, `scripts/reg_c/runone.py`), where the two-phase gate (DD 88) keeps it out of phase 1.
- **Gate.** G199 (off identity). The mechanism's own campaign checks are in `scripts/zerogain_catbl_analyse.py`.

## 84. `--benefitSkipKeepLift`, `--benefitReachSigma`, `--benefitReachSigmaEscOnly` (KL-1, RS-1, RS-1b; default false; 2026-12-11)

**Status: components of the registered W8 and W14 systems (REG-B, REG-C); no stand-alone claim.** With ZG-1 they make W7, the pilot-G system (dev seeds 9036-9055: A_cur dA5 -0.0097, dE -0.301 J; B_cur dA5 -0.0010, dE -1.521 J;
dev evidence, not registered).
- **KL-1 `--benefitSkipKeepLift`.** With `--benefitSkip868`, no 868 MHz slot skip on a cycle where the active tier gave under three ranges and the last 868 MHz anchor set would lift the distinct-anchor union to three.
- **RS-1 `--benefitReachSigma`.** Under the benefit rule the 868 -> 2.4 GHz reach test and the 2.4 GHz candidate test use the radius `t2PredictRadiusM + 2.45 sigma_pos`.
- **`--benefitReachSigmaEscOnly`.** Only the escalation anchor count uses the widened radius, so the zero-gain rule's gain <= 0 test is unaffected (RS-1 had widened both and vetoed ZG-1 for unreachable nodes). Its help text
  calls it "RS-2"; that label collides with `--caFilterReseed` (DD 90). In the repo's reports "RS-2" means the reseed.
- **Default off, byte-identical** (G199 N1r, explicit off, 110 files against the REG-B binary).
- **Result.** None of the three is claimed alone; REG-B and REG-C test the systems that include them.

## 85. `--worldJitterM`, `--worldJitterKey` (WJ-1; default 0; 2026-12-11)

**Status: measurement design, not a mechanism.** Every worker's start position is shifted by a uniform offset in +-J m per axis, keyed on (seed, key, worker) only (a `std::mt19937_64` seeded with
`seed*0x9E3779B97F4A7C15 + key*0xD1B54A32D192ED03 + 0x57A1`, plus a worker term), so both arms see the same shifted world. Dev jitter study D found CA and FT outcomes uncorrelated across keys,
so pairing by seed does not cancel the lottery; averaging over 10 keys (J = 3 m) is how REG-B (50 keys) and REG-C (10 keys) estimate a seed's mean. Default 0 is byte-identical (G199 N1r). A key is a distinct world:
keys 1, 11, 50, 51 gave four different traces (REG-B prereg).

## 86. `--lostModeInflate` (LOST-1; default false; 2026-12-11)

**Status: not adopted (campaign verdict DOES NOT BEAT); recorded as a negative result.** Every ekf5 filter counts, over its last 10 ungated range updates, those with NIS above chi^2_1(0.99) = 6.635; at three it re-opens
the position covariance to the acquisition prior, keeps the estimate, clears the window smoother and waits 10 updates. BEN-CATBL had found a filter lost for a whole run (traceSigma 5-50 m^2, errM above 1 km).
- **Default off, byte-identical** (G199 N1r).
- **Registered result (LOST-CATBL, seeds 3221-3240, `report/LOST_CATBL_RESULT.md`): DOES NOT BEAT.** Flag on: A_cur dE +0.39 J [+0.12, +0.66], dA5 +0.005 [-0.046, +0.057]; B_cur dE -2.97 J, dA5 +0.011. The detector helps tag 0's
  tail on CA (errM > 100 m: 0.247 -> 0.069) but not energy.
- Not in the preset; every later command line sets `--lostModeInflate=false`.

## 87. Diagnostic outputs: `--floorLog`, `--nisLog`, `--shadowFloorVeto`, `--shadowFinderContact` (default false; 2026-12-11 to 2026-12-14)

**Status: diagnostic only. They change no decision, draw or other output.**
- `--floorLog` writes `floorlog_<arm>_seed<N>.csv`: per measured node-cycle the 868 MHz floor slot's state, anchor counts and whether the cycle produced a fix.
- `--nisLog` writes `nis_<arm>_seed<N>.csv`: one row per tag-0 filter update with the innovation, its variance and the NIS (`--imuFilter=ekf5` only).
- `--shadowFloorVeto` writes `shadowveto_<arm>_seed<N>.csv`: per node-cycle the ranges the 868 floor and the active tier delivered, and whether a floor-first veto predicate would have held. It measured the regret of a veto that was
  then built as DV-1 (DD 91).
- `--shadowFinderContact` writes `shadowfinder_<arm>_seed<N>.csv`: per subject-cycle the distance to the nearest finder and gateway, finder counts within each tier's nominal reach, and per tier the polls, heard, blocked, unanswered
  and delivered finder and gateway ranges. S7 (`report/records/catbl_two_phase/reportS7.md`, non-repo): on A_cur the nearest finder is never closer than 1856 m (median 4647 m), no finder is ever within 900 m (2.4 GHz) or 30 m (UWB), 72% of missed
  in-reach contacts are 868 duty-cap skips; realistic dA5 of a finder-contact rule about +0.001, hard ceiling +0.022. No rule was built.
- **Byte-identity.** G199 N1r (flags off explicit, 110 files against the REG-B binary) and N4 (shadow flags on: every non-shadow file identical, four non-empty shadow files present). For `--shadowFinderContact` also 60 s
  A_cur and B_cur, FT and W8, flag on against off, on 2026-12-14.
- **Gate.** G199.

## 88. `--twoPhaseFlatUntilLock` (TP-1; default false; 2026-12-13)

**Status: REGISTERED POSITIVE (REG-B, B_cur).** CA-TBL behaves exactly like `fixed_threshold` until a node's filter has locked, and only then runs its own rules.
- **Why.** Pilot G/H/I showed CA's early decisions in an unlocked state (before the filter locks, tr(P) is large, ranges are few) change the trajectory and re-roll the lock lottery: CA lost cycles to FT on A_cur (class (i): CA on a
  lower tier just before FT locks, -39.8 of -34.8 cycles per run) and lagged at start-up on B_cur. Most of the saving lives after lock (64% of B_cur's saving is staying on 2.4 GHz after lock, not the skip).
- **What it does.** A per-node uncertainty flag U, true at start. While U is true the CA arm takes `fixed_threshold`'s branch (same escalation, same sustained-health demotion) and the driver keeps the 868 MHz floor slot; the benefit rule,
  ZG-1 and ReachSigma are not run. U goes false when tr(P) <= L = 0.5 x the FT threshold (6 m^2) and true again when tr(P) > R = the FT threshold (12 m^2): FT's own hysteresis, on the same quantity. The test runs only on COUNTED
  cycles, those that reach the tier decision (`nAnchors >= 3` or `nAnchors == 1`); coast cycles and two-range cycles are not counted (`ca-tbl-policy.cc`, the block after the coast return).
- **Default off, byte-identical.** The flag-off binary equals the pre-change build on 60 s runs (seed 3199, three arms; REG-B prereg), and G199 N1r/N2 show it again.
- **Registered result (REG-B, `report/REG_B_RESULT.md`; seeds 3281-3300, keys 1-50, B_cur, W8 = W7 + TP-1; prereg 3a1d65292, result 14faf1f1c).** Headline as fixed in advance: R1 (mdA_s >= -0.0025) passes on all 20 seeds with the energy
  rule on all 20; R2 20 of 20; strict R0 10 of 20. dE -1.453 J [-1.540, -1.365]; worst seed mdE_s -1.060 J; worst mdA_s -0.00089. Claim: cheaper on every seed and within 0.0025 of FT on every seed; NOT more accurate on every seed.
- **A_cur (dev evidence, pilot J seeds 9056-9075, not registered).** W8 is FT for 96% of node-cycles and saves -0.035 J, dA5 -0.0002; the whole spread comes from the 73% of keys in which tag 0 leaves phase 1 (C1, `report/records/catbl_two_phase/reportQ.md`).
  TP-2 (DD 89) removes it. Mechanism, diagrams and the A_cur/B_cur contrast: `Architecture.md` sections 2.3 and 9.2.
- **Gate.** G199 (the fixture suite `ca_tbl_zerogain_test` carries the TP-1 cases: phase 1 equals FT, exit, re-entry).

## 89. `--twoPhaseLockLevelM2`, `--twoPhaseReentryM2`, `--twoPhaseExitDwell` (TP-2; defaults 0, 0, 1 = TP-1 exactly; 2026-12-14)

**Status: REGISTERED POSITIVE (REG-C: B_cur cheaper on every seed within 0.0025 of FT, A_cur identical to FT).** The system W14 = W8 + `--twoPhaseLockLevelM2=3 --twoPhaseReentryM2=6 --twoPhaseExitDwell=10`.
- **Why.** REG-B's strict R0 held on only 10 of 20 seeds: a single tag-0 phase-1 exit re-rolls the run. On A_cur the exits are brief dips of tr(P) under L, and each re-rolls subjects, through a MAC mesh coupling inferred from the NW-0 mesh counters (the exact frame was not identified); on B_cur locks are sustained.
- **What it does.** U leaves phase 1 only after D consecutive counted cycles at tr(P) <= L (L = `twoPhaseLockLevelM2`, 0 = 0.5 x the FT threshold), and returns above R (`twoPhaseReentryM2`, 0 = the FT threshold). A counted cycle above L resets
  the dwell. With D = 1 and L, R at their defaults the rule is TP-1 exactly. Registered values: L = 3, R = 6, D = 10 (m^2). Needs `--twoPhaseFlatUntilLock=true`; without it the knobs change nothing (G199 N2).
- **Default off, byte-identical.** 60 s A_cur and B_cur, FT and W8 flags, flags off: every file identical to the REG-B binary (2026-12-14, `diag_A/sv`); G199 N1r/N2 now.
- **Registered result (REG-C, `report/REG_C_RESULT.md`; prereg fb8988642, result 4e3f2706d; seeds 3301-3320, keys 1-10).**
  - B_cur: R1 on all 20 seeds with the energy rule on all 20 (the pre-registered headline); R2 20 of 20; strict R0 16 of 20 (the four failures are 1-4 cycles of 36,000: seeds 3301, 3304, 3307, 3314). dE -1.301 J [-1.416, -1.191]; worst
    mdE_s -0.915 J (seed 3319); dA5 +0.00004; 186 of 200 keys exactly 0, key SD 0.00043 (REG-B W8: about 0.02).
  - Cost of the dwell: the saving is about 10% smaller than REG-B's -1.453 J (different seeds); on the same dev seeds -1.336 J (W10) against -1.300 J (W14). About 0.15 J per worker, in exchange for strict R0 on 16 of 20 seeds instead of 10 of 20.
  - A_cur: identical to FT on 200 of 200 runs: E, A5 and every trace column of all five nodes. No saving, by construction.
  - Dev evidence (seeds 9116-9125, K = 10, not registered): B_cur dE -1.300 J, R0 10/10, dA5 exactly 0 on 99 of 100 keys; A_cur 100/100 identical.
- **Why A_cur cannot do better.** Phase 1 is 96-100% of A_cur node-cycles. Any change to what tag 0 does (or what a subject polls) re-rolls the subjects through a coupling over `meshLinks=all` that is inferred from the NW-0 mesh counters and a listen-sized energy delta (the exact frame was not identified), and the subject lock lottery has a key SD of about 0.1 in dA5. Every attempt to save energy on top of the tie lost accuracy: DV-1 (DD 91), tag-0 UWB futility (below). Radio-neutral levers are 1-5% of energy and the large part would game
  the metric (`report/records/catbl_two_phase/reportR.md`); the brute-force K to settle a zero true effect at SD 0.10 is about 10,475 keys per seed (419,000 runs). `report/records/catbl_two_phase/ANALYSIS_REPORT.md` section 7e and `report/CATBL_TWO_PHASE_RESULTS.md`.
- **Negative result recorded: W13, `--uwbFutilityCycles=3` on tag 0 on top of TP-2** (existing DD 46 flag, 6 keys, seed 9116): tag 0 first differs at cycle 8 and all 24 subject traces diverge 13-27 cycles later through the mesh; per-key dE
  +0.2 to +0.5 J, dA5 -0.185 to +0.231. Not pursued.
- **Gate.** G199 T1/T2: at 300 s on A_cur W14 equals FT in all 58 csv/json files, and W8 does not (52 of 58 differ).

## 90. `--caFilterReseed` (RS-2; default false; 2026-12-13, corrected 2026-12-14)

**Status: NOT ADOPTED; negative result recorded.** CA arms only. On a cycle with at least three ranges from three distinct anchors, a weighted multilateration from the filter's estimate; accepted if it passes the chi^2 99% residual test and a mirror-ambiguity
test; if the filter disagrees with it (Mahalanobis^2 under P_filter + P_fix > 9.21), the position is reseeded to the fix, with a five-cycle refractory period. The motive: FT's lost cycles are largely filter-limited (reportM: B_cur 70% of lost cycles
have at least three ranges; a fresh multilateration is within 25 m on 94% of those).
- **As first built (W9, pilot M2, seeds 9076-9095, dev):** destructive: A_cur dA5 -0.0901, B_cur dA5 -0.2318 (0 of 20 strict wins in both). Cause (reportN): the fix used every range including 868 MHz RSSI ranges (median sigma about 1.3 km),
  45% of reseeds hit a filter already within 25 m and 81% of those were pushed off.
- **Corrected (86fc5dcc8):** only 2.4 GHz and UWB ToF ranges to static anchors, at least three distinct sites. Check (three seeds per config, K = 1): harmless but it fired once in 30 worker-runs, and that one hurt; the recoverable gain is under 1 cycle per
  worker-run against the 3.4 the strict rule needs. Most lost cycles have fewer than three static sites in range, so no fix exists to reseed from.
- **Default off, byte-identical** (G199 N1r). Not in any registered system.
- **Gate.** G199 (off identity; the fixture suite has the reseed cases).

## 91. `--subjDeadPollVeto`, `--subjDeadPollVetoAfterFix`, `--subjDeadPollVetoProbeEvery` (DV-1; defaults 0, false, 4; 2026-12-14)

**Status: NOT ADOPTED; negative result recorded.** A CA subject skips its 2.4 GHz / UWB poll (a real skip: the radio still listens for CAD, no exchange is made and none is billed) when its previous N polls on the active tier gave no
static-anchor range and its last floor poll gave none; every M-th eligible cycle is a probe. Tag 0 is excluded. Motive: on A_cur FT 57.2% of tag 0's energy (9.12 J of 15.95 J) is dead polls, an active tier >= 2.4 GHz that delivered no range (reportQ, Q1). The "ghost poll" variant (billing suppressed for an
exchange that still happens) was rejected as energy-accounting fraud: any skip must be a real skip.
- **Result (pilot Q, seeds 9116-9125, K = 10, A_cur, dev evidence not registered; `report/records/catbl_two_phase/reportQ2.md`).** On top of TP-2 (W10: N = 2) dE -0.131 J, dA5 -0.0261 [-0.0488, -0.0025], R0/R1/R2 on 3 of 10 seeds; dA5 exactly 0 on only 4 of 100 keys.
  Gentler variants: W11 (after first fix, M = 4) dE -0.119 J, dA5 -0.0307; W12 (N = 4, M = 2) dE -0.061 J, dA5 -0.0137. No variant preserves trajectories: the vetoed polls include the rare lock-enabling ranges.
  On B_cur DV-1 added nothing (W10 -1.336 J against W14 -1.300 J, key SD 0.0015 against 0.00008).
- **Default off, byte-identical.** 60 s A_cur and B_cur, FT and W8 flags: identical to the REG-B binary (2026-12-14); with N = 2 and the new knobs at default identical to the d02650250 build; G199 N1r and N3.
- **Gate.** G199 (off identity, N3 sub-knobs inert); fixtures in `ca_tbl_zerogain_test` (DV-1 N, first-fix hold, M).

## 92. DD 75's shadow starts empty in every arm: the collapse traceSigma leak (2026-11-29; defect fix, no flag)

Found in the DD 79 merge check (2026-11-29): in a collapse run with every arm (seed 731, 1800 s, the preset), the `traceSigma` column of the trace,
subjtrace and cased CSVs of ca_tbl_full and ca_tbl_no_integrity changed with every rebuild while every other column stayed identical. Tag 0's
first row (t = 2.5 s, no anchor heard yet) read 8.55e11 on 807f55b26's build, 1.99e12 on main's, 1.67e7 on 82eab7acb's; 1.67e7 is the filter's own value.
- Cause. DD 75 keeps each node's shadow in `g_sigmaShadowState` and `g_sigmaShadowAux`, keyed by the policy's address and never cleared. The
  policies live in the tags' deque, built anew by every `RunArm()`. When that deque lands where an earlier arm's freed one was, a new policy finds the
  old arm's entry and carries on from its information matrix, last estimate and per-anchor positions. An instrumented build (removed) showed it on the
  seed 731 run: arm 5 (ca_tbl_no_integrity) found all five of arm 4's (fixed_threshold) entries; arms 1-4 and 6 were fresh in that build, while on main's
  build ca_tbl_full collided too. Which arms collide follows the heap layout, so any code change moves it. It is not an uninitialised read: the entry is
  initialised, but it belongs to another arm (or, with `--seedCount` > 1, another seed). The first arm of a process always starts empty.
- Fix. `RunArm()` clears both maps next to `ResetNextStreamIndex()`, restoring the rule arm selection relies on: an arm's output depends only on the
  seed, not on the arms run before it. No new number and no flag: there is no behaviour to keep. `traceSigma` is published, not fed back; the one
  reader inside the simulator is `--searchLaunchSigmaM` (default 0, not in the preset), so only that flag could see the change in behaviour.
- Checked (A = main 2a1502cb0's build, B = this commit's; development seed 731 unless stated):
  - Collapse, every arm: 338 CSVs, 328 identical, 10 differ, and only in `traceSigma` (4400 cells: 2200 of 3614 rows for each of the two arms; tag 0's
    first row 1.67e7 under B for both). A repeat of each build gave the same bytes as its first run (A against A, B against B: 338/338).
  - Under B, every ca_tbl_full CSV of the all-arm run equals the run with `--arms=ca_tbl_full` (56/56), and the same for ca_tbl_no_integrity (56/56);
    seed 732 inside `--seedCount=2` equals a lone seed 732 run (56/56). Under A, 5 of 56 differ for each arm.
  - Unchanged, A against B, byte for byte: collapse `--arms=ca_tbl_full` (58/58), `--arms=ca_tbl_no_integrity` (58/58), `--seedCount=2` (114/114), seed 732
    (58/58); COLLAPSE-13's K5_on command at seed 2101 (133/133); the open-site preset, every arm, seed 779, 1200 s (326/326); the code default, seed 7, 600 s
    (7/7).
- Gate G200 (`scripts/shadow_arm_order_gate.{sh,py}`): ca_tbl_full alone against ca_tbl_full after the five other arms, collapse preset, seed 731,
  1800 s; checks RUNS, SHADOW (the DD75 line with raised > 0 in both, so the check is not vacuous), ARMORDER (every ca_tbl_full CSV identical) and
  TRACESIG. Selftest: 8 fixtures. Forced failure on the real defect: A's binary fails ARMORDER (5 of 56 CSVs differ) and TRACESIG (2186 of 3600 rows).
- What read the leaked values. Every registered collapse run with DD 75 active ran one arm and one seed per process, so none could leak: COLLAPSE-13's
  on cells (100 runs, `--arms=ca_tbl_full`), DIG-77 (50 runs, same), the DD 75 development runs (diag58 D75 and OS75, 21 runs, same). DIG-75 rescored
  COLLAPSE-13's traces. G190 runs ca_tbl_full alone; G179, G181, the frame-key and TDoA-height gates pin DD 65's preset (`--sigmaShadow=false`); G24 runs
  no collapse. The multi-arm collapse runners (COLLAPSE-1, 2, 5, 6, 8-12) ran binaries without DD 75. So no gate, analysis script output, registered
  result or paper number carries the leak; the cross-build collapse identity checks in DD 77 and DD 80 and the 2026-11-29 merge check compared
  leaked values, and the merge check is what exposed it.
- Not fixed here, recorded for the owner: with one arm and no leak the shadow's `traceSigma` can still be enormous. When the shadow's information
  matrix is close to rank one (ranges from one direction), `ixx*iyy - ixy^2` is a rounding residue and the trace it divides reaches 1e24 (seed 731,
  tag 0, t = 7.5 s, under B) and up to 1e51 in COLLAPSE-13. It is deterministic and does not change with the build, but its size has no meaning beyond
  "unbounded in one direction". Pooled over every trace and subjtrace row of COLLAPSE-13's on cells, the share of rows above 1e6 m^2 (a radial sigma
  above 1 km in a 142 m box) is H8 0.322, H5 0.287, K2 0.090, K8 0.016, K5 0.0005 (0 in every off cell). Those rows count as covered in
  `errM <= 1.73 sqrt(traceSigma)` and rank last in DIG-75's `spt`; pooled coverage without them is H8 0.978 (0.985 with), H5 0.983 (0.986), K2 0.709
  (0.735), K8 0.940 (0.941), K5 0.902 (0.902). This pooled measure is not the registered per-run aggregate. Whether to treat a near-singular shadow
  differently is a design choice with consequences for COLLAPSE-13, DIG-75 and the paper's 0.90-0.99; it is left to the owner.
- Numbering. Written on 2026-11-29 as DD 81 / G193 (commit c9cda2534); renumbered DD 92 / G200 on 2026-12-22 when merged with main, which had used both
  numbers. The checks above were made on the 2026-11-29 builds; the merged tree has not been built or gated yet.
