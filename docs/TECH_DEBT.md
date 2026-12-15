# Technical debt — to be addressed after 2026-09-07

**What this is.** Everything known to be wrong, unfinished, or unverified in this
repository, with the cost of fixing it and what it currently puts at risk. Written
2026-09-06.

**What this is not.** A wish list. Every item here is something a reader could find and
be misled by, or something that would block work later. Items that are *deliberate
design decisions* are recorded as such and are not debt — they are in §7 so nobody
"fixes" them by accident.

**Ordering is by risk to published results, not by effort.**

## Status ledger — 2026-10-20

**Read this first.** Every entry below, with where it stands at `cb829cbb` (main after the
2026-10-19 merges). The entries themselves are kept as written; this table is the index. Each
status was checked against the code, or against the preset's setting list
(`scratch/ca_tbl_causal_sim.cc`, the `--specProfile` table, 113 settings). Classes:

- **CLOSED** — fixed, or settled by a registered result.
- **PRESET** — fixed behind a flag the preset sets. Off-preset defaults are unchanged, so runs
  without the preset still carry the entry.
- **FLAG** — fixed behind a default-off flag that is not in the preset.
- **DECISION** — waits on the owner. The question is stated.
- **CAMPAIGN** — needs a registered campaign before anything changes.
- **RESEARCH** — the cause is not known.
- **OPEN** — engineering with no decision needed.
- **RECORDED** — a model limit or an OURS choice, stated so nobody mistakes it.

| entry | status | what is left |
|---|---|---|
| 1.1 sampler stream | PRESET (`--rngKeyed`, G138) | code default unkeyed; a default change regenerates everything (DECISION) |
| 1.2 rule 8 cross-binary | CLOSED | `RULES.md` rule 8 carries it |
| 1.3 cited results absent | RECORDED | G92 FAIL BY FINDING: 15 cited paths not held |
| 2.1 four loss terms zeroed | DECIDED (owner, 2026-10-21): keep, recorded (T10) | still zeroed (`lora-physics-engine.cc` antenna gain, multipath, Doppler, soil). Wire them in (every result moves) or delete the dead code |
| 2.2 terrain at 868 MHz | PRESET (`--terrainPerTierFreq`) | code default 868 MHz |
| 2.3 two residuals | SUPERSEDED (R.1, R.7) | measured against a pre-09-08 engine; against today's, UWB reconciles (2.12 dB) and 2.4 GHz's residual decomposes into foliage density, terrain and the IQ term |
| 2.4 sensitivity values | CLOSED (2026-10-21) | G93 checks every tier against its data sheet: tier 2 against SX1280 Table 6-1, tier 1 against SX1262 Table 3-8, tier 3 against DW3000 Table 9 in each `--uwbMode` (6m8 −93.2, 850k −99.3 dBm). The code default's −104 dBm and its mixed modes have no Table 9 row and stay the byte-reproduction default; the preset runs one row (UWB-MODE, DD 23) |
| 2.5 tier-1 CRLB | CLOSED | — |
| 3.1 C5 remaining | CLOSED in substance | relays are measured subjects (MS-1, N.3); the subject chain is in the preset |
| 3.2 hopWeight | RECORDED (deliberate, `RULES.md` 2) | — |
| 3.3 C2-full | CLOSED | merged at `abbe3de`; behaviour per N.3 |
| 3.4 A4/A5 | CLOSED in substance | consistency is measured by NEES/coverage (N.51, O.12) |
| 3.5 anchor-to-anchor links | RECORDED | beacon loss is an upper bound |
| 4.1 1-ulp divergence | DIAGNOSED (T8) | instruction-set codegen: one cause with 4.2; a portable build changes only last digits |
| 4.2 `-march=native` | CLOSED (diagnosed, T8) | native against portable: summaries identical at defaults, last-digit trace columns only; `./ns3 --build-profile=optimized` turns it on (`ns3:923`); dropping it changes every binary's bits |
| 4.3 G12 | CLOSED | trailer-anchored; history rewritten 2026-10-19 |
| 4.4 / J.1 G11 red | RECORDED (deliberate) | must not be closed by tuning |
| 5.1 author identity | CLOSED 2026-10-20 (owner) | — |
| 5.2 invocations in prose | RECORDED (practice) | sidecars for exploratory runs |
| 5.3 stale documents | RECORDED (practice) | this ledger is one remedy |
| 6 tooling | RECORDED | sidecars record the build profile |
| A–F (2026-09-07) | CLOSED / superseded | baseline_v8; gateway count; B3 regeneration |
| C.5 self-deployable mesh | RECORDED (not built, scope) | — |
| H.1 tier 3 reach | CLOSED (PRESET) | UWB-delivered fixes on 20/20 endgame seeds under FIXES-N26 |
| H.2 staleness | PRESET (`--rangeReplyPosition`) | — |
| H.3 / I.5 counter-vs-input gate | CLOSED in substance 2026-10-20 | G24's POP/EFF pairs and each mechanism gate's REACHED + EFFECT pair catch the class |
| H.4 constants OURS | RECORDED | — |
| I.1 Mahalanobis population | CLOSED by measurement | N.15, N.26, REAL-SPEC: 9.21 not proposed |
| I.2, I.3 | CLOSED | — |
| I.4 flags conditional on frames | CLOSED 2026-10-20 | help texts state the measured dependency |
| I.6 evidence tree | RECORDED | regenerated campaigns cited; G6 red by design |
| J.2 / L.2.1 tier-1 TDoA | PRESET (`--tier1Tdoa`) | code default RSSI |
| K.1, K.2, K.4, K.6, K.7 | CLOSED | — |
| K.3 `RULES.md` 6 | CLOSED 2026-10-20 | — |
| K.5 | RECORDED | — |
| K.8 PCS | CLOSED by result | A8, N.31: no further PCS form |
| K.9 SHS gait | RECORDED (owner) | superseded for the preset by DC-1 + `--imuFilter=ekf5` |
| L.1 | CLOSED | — |
| L.2.2 UWB CIR matrix | DECIDED (DESIGN_DECISIONS §9 row 6) | no obstruction model of our own; a hardware-validation item (T45) |
| L.2.4 hop count | PRESET | depth 2 in the preset's subject chain |
| L.3 claims | superseded | read `CA-TBL_Technical_Report_SelfContained.md` and the REAL-* reports |
| M.1 interferer distance; slot slice | CAMPAIGN | engine change (`lora-interference-submodule.cc`) |
| M.2 | DECIDED | as L.2.2 |
| M.3 | PRESET | both stamps in the preset (T39) |
| M.4–M.8, M.10, M.11 | CLOSED | — |
| M.9 RECEDING push count | CLOSED 2026-10-20 | the count sums every radio; subjects never classify mobility, which is N.3's |
| N.1 | PRESET (2026-10-21, DD 24) | fault runs only; fault-free runs byte-identical |
| N.2 | PRESET (`--sparseInStep`) | — |
| N.3 two copies of the core | DONE as a refactor (2026-10-21, R.14); the rest is behaviour, O9 | the two shared computations extracted byte-identically; one `RunSubjectCycle` would change subject behaviour, so it is a registered change, not a refactor |
| N.4, N.10, N.12, N.14, N.19, N.21, N.25, N.26 | CLOSED / PRESET | — |
| N.5, N.8, N.9, N.13, N.17, N.18, N.24 | RECORDED (OURS) | — |
| N.6, N.22 | PRESET | — |
| N.7 PCS byte | moot | PCS earns nothing over the trace (N.31) |
| N.11 | DECIDED (out of the preset) | ToF-tier form OURS |
| N.15 G24 zeros | RECORDED | four zeros under FIXES-N26 |
| N.16 | CLOSED (CAL-03) | an 8-gateway-ring property |
| N.20 | PRESET (2026-10-21, DD 24) | fault runs only; fault-free runs byte-identical |
| N.23 | measured (`--reportAirtime`) | — |
| N.27 D-8 sensitivity row | PRESET (2026-10-21, DD 21; O12 option B) | the 812.5 kHz row in the preset; the code default unchanged |
| N.28 gyro bias | PRESET (2026-10-21, DD 20) | `--imuFilter=ekf5` and the realistic world in the preset |
| N.29 | FIXED (`d6b6e122`) | harness artefact; frames spaced at 2× time on air |
| N.30 (main) G10 / G92 | CLOSED / RECORDED | G92 FAIL BY FINDING |
| N.31 (main) G63/G87/G89 | CLOSED (O.4) | — |
| N.30 (acc) covariance | PRESET in part (`--imuQuScale=30`); ekf5 off-preset | error-state filter = ekf5 |
| N.31 (acc), N.32 (acc) | CLOSED by result | — |
| N.32 (IMU) finder extrapolation | RECORDED | remedy is a MAC change, unbuilt |
| N.33 one-range heading | SUPERSEDED (2026-10-20, §Q) | consider form rejected; FEJ / iterated update not built, superseded by the window smoother (N.62), which solves heading, bias and scale jointly and is in the preset (DD 21) |
| N.35–N.37 | RESOLVED (2026-10-20) | the 5 km loss to static 2.4 GHz was the known-start artefact (N.50); under unknown start CA-TBL leads by +0.29..+0.33 five-node A(25 m) |
| N.40 ToF floor | RECORDED | accuracy figures conditional on 3.0 m |
| N.41 foliage clamp | CAMPAIGN | engine fix with null control |
| N.42 citations | CLOSED (2026-10-21) | CFO coefficient is dead code (unit test only); delay spread ×3 moves PDR ≤ 0.034; values stay OURS |
| N.50 unknown start | PRESET (2026-10-21, DD 20) | the code default unchanged (owner: preset only) |
| N.51 subject overconfidence | CLOSED (2026-10-21) | against the effective sigma every class is consistent but relayed 2.4 GHz; that tail is wrong-root subjects (6–12 % of endgame subject-runs, none with 8 finders): a deployment answer (O11) |
| N.52 NLOS keyed on truth | PRESET in part | `--nlosRangeBias` on; `--nlosRSource=operative` |
| N.53 two Part B branches | CLOSED (the merge chose acc-part-b) | `work/2026-10-09-acc-part-b` against `work/2026-10-09-acc-reruns` |
| N.54 acquisition | PRESET (`--acquireParticles`) | — |
| N.55 | PRESET | — |
| N.56 | CLOSED (O.2) | — |
| O.1–O.6, O.11, O.13, O.14 | CLOSED | — |
| O.7 / O.10 | CLOSED in accuracy (O.13) | energy under Wolf is a design property |
| O.8 P.833 foliage | CAMPAIGN | not in the preset |
| O.9 RSSI model vs foliage | DIAGNOSED (T24) | the hypothesis is refuted (no foliage term in the inversion); the follow-on, `--rssiRangeFromRxPower` (T46), was in PRESET-2's set, not adopted (R.8) |
| O.12 B2 5 km coverage | RECORDED (measured limit) | — |
| N.57 selection bias | CLOSED (2026-10-21, measured limit) | NEGINFO: negative information has precision ≤ 0.21 and recall ≤ 4 % (subject side), precision 0.07 (finder side); no mechanism is built |
| N.58 covariance collapse | MEASURED, not adopted (`--ekf5Iterate`, G151) | unit-consistent; the pilot worsens 5 km. The cause there is N.62 |
| N.59, N.60 | PRESET (2026-10-21, DD 20) | the realistic world is the preset |
| N.61 magnetometer state | RECORDED | kept as a patch |
| N.62 5 km tag 0: one precise anchor | PRESET (2026-10-21, DD 21; `--ekf5Window=60`, G152) | 5 km not supported; the endgame gain replicated (EKF5-WINDOW-END −0.8 [−1.4, −0.2]), its availability bound met only at the edge; the default is the owner's |
| S.1 shadowing per link only | RECORDED (2026-12-10) | two nodes 1 m apart get independent shadowing to one gateway; a cross-link field is an engine change (CAMPAIGN) |
| S.2 antenna gain half-applied | DECISION (2026-12-10) | the zeroed `antennaGainDb` still reaches capture/interference and the adaptive learner on all three tiers; wire it in or take it out of both (every result moves) |
| S.3 dead NLOS parameters | RECORDED (2026-12-10) | `buildingPenetrationDb`, `floorLossDbPerFloor`, `defaultNumberOfFloors` parsed, read by no engine code |
| S.4 `test-features-physical-validation.cc` | CLOSED (2026-12-10): retired | never compiled in recorded history; deleted, not ported |
| S.5 nothing ran the suite | CLOSED (2026-12-10): gate G193 | needs `--enable-tests`; without it G193 is ERROR, not silent |
| S.6 PLL slips on fade depth | RECORDED (2026-12-11) | `fadingLossDb > 18` slips with p 0.6 at any SNR (TEST 41, run 157: 55.8 dB SNR); an SNR-based rule is an engine change (CAMPAIGN) |

**What "finished" means here.** Every row is CLOSED, PRESET, RECORDED, or a DECISION with its
question stated. Open engineering is N.3. RESEARCH and CAMPAIGN rows
need measurement before code.

---

## 1. Measurement hygiene — highest risk

### 1.1 `LoRaDistributionSampler` draws from the global RNG stream
**`lora-distribution-sampler.cc:8-17` — five random variables created, zero `SetStream`
calls.**

Every submodule on the `ProcessTransmission` path draws from it: propagation, shadowing,
fading, PLL, hardware, mobility. So **any change in the number of transmissions displaces
the random stream for every link in the run.**

*Why it matters.* It makes magnitude comparisons across two binaries inadmissible unless
they perform the same number of engine evaluations. This session hit it directly: the
multi-node provider fix moved collisions by −8 000 and captures by +5 500 per arm, and
**none of that is interpretable** — it is indistinguishable from stream displacement.
Only control-flow claims (which paths execute) survived.

This is rule 8 generalised from arms to binaries, and the rule as written does not cover
it. **Anyone comparing magnitudes across a code change is currently able to publish a
stream artefact as a result.**

*2026-10-16, V1 (`--rngKeyed`, G138; master plan v3).* A fix exists, **off by default**:
- each engine draw is a hash of (seed, band, link, time, occurrence, index within the evaluation);
- every MAC object draws from its own stream.

Making it work needed three further repairs, each found by G138's perturbation run:
- **Sampler copies.** Five submodules (symbol sync, PLL, RF nonlinearity, DSP chain, IQ stream) hold a
  *copy* of the engine's sampler. About 32 M draws per run were outside any link context until the copy
  learned its source.
- **Weather.** The weather update was drawn inside whichever link came first. It is now keyed by epoch.
- **Interferer map.** The external-interferer map was drawn inside, and centred on, the first evaluated
  link. It is now keyed and centred on the origin. This is a model change inside keyed mode, registered
  in `report/PREREG_V1_RNGKEYED.md`.

With the flag on, one extra engine evaluation moves 0 outputs (90 unkeyed).

**Still coupled with the flag on:** physical coupling, which is correct:
- an extra transmission really interferes and occupies airtime;
- AGC state is engine-wide (one AGC for all receivers, `lora-radio-frontend-submodule.cc`), a modelling
  simplification, not an RNG one.

Cross-binary magnitude comparisons become admissible **for runs made with `--rngKeyed=true`**, subject to
those physical couplings.

*Fix.* Assign explicit streams. *Cost:* small change, but **it invalidates every existing
result** because the draws move. Must be a planned regeneration campaign, same class as
the PCS change. *Status:* RULES.md §5 records it as a decision not to fix, on the grounds
that determinism holds at defaults and six non-default settings. That reasoning covers
*reproducibility* and does not cover *cross-binary comparability*, which is the actual
exposure.

### 1.2 Rule 8 does not mention the cross-binary case
RULES.md rule 8 says a single-seed **cross-arm** difference is never a result. The same
hazard applies across binaries and is not written down. *Fix:* one sentence in RULES.md.
*Cost:* minutes. **Do this first — it is the cheapest item here and it guards the most
expensive mistake.**

### 1.3 The results tree is largely absent
28 sidecars exist; documents cite 53 results directories. `results/p10_grid` was cited for
two headline results and was **absent from the repository**, which is what withdrew §4.1
and §4.2. G10 now catches absent *documents*; the results-directory half is checked but
the underlying data is still not there.

*Fix.* Either regenerate the cited directories or mark them excluded. *Cost:* the
regeneration is uncosted and is the same blocker as A4 below.

---

## 2. Open defects in the physics engine

### 2.1 Four loss terms are computed and then discarded
`antennaGainDb` (`lora-physics-engine.cc:340` → zeroed `:341`), `dopplerPenaltyDb`
(`:536` → `:537`), `multipathPenaltyDb` (`:489` → `:596`), `soilAttenuationDb` (→ `:593`).
**In the `probe_v7` configuration 8 of 16 terms in the loss sum are structurally zero.**

*Why it matters.* Reading the submodule that computes a term is not enough to know it is
applied — the assignment that discards it is in the caller. This has already caused one
wrong attribution.

*Fix.* Either wire them in (changes every result) or delete the dead computation and say
so in the model description. *Cost:* the decision is the expensive part, not the edit.

### 2.2 Terrain hardcodes 868 MHz for every tier
`lora-terrain-submodule.cc:69-70` applies the 868 MHz wavelength to all three tiers,
**including UWB at 7.99 GHz** — a factor of ~9 in wavelength. Terrain does not scale with
frequency. *Related:* **G11b is permanently red**; terrain is transcription-only and was
never rescoped.

### 2.3 Two unattributed residuals
UWB ~3.7 dB and 868 MHz ~3.5 dB near-field. Conclusions are currently drawn by recomputing
under ±4 dB of margin offset chosen to bracket exactly these. That is a defensible
workaround and not a fix; the residuals remain unexplained.

*2026-10-18, explained (T19; the method of J.1's diagnosis).* The probe at probe_v7's configuration, compared term by
term with the analytic model on all three tiers, shows path loss agreeing within 0.1 dB everywhere. The residuals sit
in the engine's **effective sensitivity**, which is not a constant:
- the hysteresis bonus (1.5 dB at 868 MHz, 2 dB at 2.4 GHz/UWB) on links that were receiving;
- receiver hardware variation and the soft-degradation penalties (EVM, CFO; preamble/PLL/CRC on failures), applied
  to the threshold.

| tier | effective sensitivity, decoding → failing | model |
|---|---|---|
| UWB | −101.8 dBm at 2 m → −97.9 at 180 m | −104 |
| 868 MHz | −124.9 → −118.3 dBm | −123 |
| 2.4 GHz | −107.2 → −99.8 dBm | |

The UWB "near-field residual" is the 2–20 m rise of that threshold (+2.7 dB) plus a constant offset on decoded links.
The model's 2.3–3.8 dB higher foliage accounts for most of the rest. These residuals live in the threshold, which is
why every enumeration of the loss sum missed them (RULES.md rule 10). Conclusions bracketed by ±4 dB of margin offset
stand. Reproduce with `scripts/g11_term_diagnosis.py`, a 2.4 GHz table; the same loop runs per tier.

### 2.4 Sensitivity values are still unvalidated in absolute terms
G14 (added this session) verifies the SF-index arithmetic against each table's declared
base, and its six negative fixtures all fire. It does **not** check the absolute dBm
values against `kTB + NF + required SNR`, because the per-SF required-SNR table is not
carried in these headers. **A7 item 3 is therefore not implemented and the gate is
narrower than the work package asks.** The six-decibel defect that passed every check in
the project was of the *indexing* kind, which G14 now catches; a *transcription* error in
the values themselves would still pass.

**2026-10-21, closed against the data sheets.** G93 now holds an independent transcription
of each tier's data-sheet table and checks the engine's own accessor against it at the
configured operating point: SX1280 Table 6-1 (tier 2), SX1262 Table 3-8 (tier 1, ±2 dB) and
DW3000 Data Sheet v1.1 Table 9, channel 9 (tier 3). Tier 3 had mixed three DW3000 modes --
frames billed at 6.81 Mb/s with a 128-symbol preamble, ranging integrated over 1024 symbols,
and −99.3 dBm from the 850 kb/s row -- so it had no single row to check. `--uwbMode`
(G164) puts billing, ranging and sensitivity on one row (6m8: 64 symbols, 6.81 Mb/s,
−93.2 dBm; 850k: 1024 symbols, 850 kb/s, −99.3 dBm), the probe applies the same row
(`Dw3000Table9Row`), and G93 passes tier 3 in both modes. Its fixture has seven tier-3
directions, among them the code default's −104 dBm, the rows swapped, and the 6.8 Mb/s
no-data row (−98.0 dBm), each of which fails. The `kTB + NF + SNR` derivation the work
package asked for is not built; the data-sheet tables are the stronger reference.

### 2.5 Tier-1 CRLB — RESOLVED 2026-09-06, kept as a record
`report/NOT_DONE_2026_09_05.md` listed **D-3 as Done** while `RULES.md:177` called the
tier-1 CRLB gate an **open defect**, and no commit confirmed either.

**Verified from the code, not from either document.** `lora-ranging-submodule.cc:151`
takes the shadowing standard deviation for tier 1 and explicitly discards the ToA inputs
-- `bandwidthHz`, `snrDbInBand` and `spreadingFactor` are `(void)`-cast with the reason
stated in the comment. **D-3 is genuinely complete; RULES.md was stale.** Fixed there.

Kept here because the interesting part is not the answer but that the authoritative rules
file and the register disagreed for an unknown period and nothing detected it. See
sect 5.3.

---

## 3. Unfinished mechanisms

### 3.1 C5 — hop-provenance, remaining work
Built this session: the admission layer (A1–A5) and covariance inflation
`sigma_eff^2 = sigma_range^2 + u^T P_B u`, with G15 and five negative fixtures all
observed to fire. **Not built, deliberately:**

1. **Serialise `P_B`** so a relay can transmit its covariance. Three doubles, and
   **this one changes airtime and therefore energy.**
2. **Re-establish the §6 invariant at that point** — exactly one tier transmits per cycle
   and only that tier is charged. A relay exchange adds transmissions; if they fall
   outside the per-cycle loop the energy axis stops meaning anything. The error model
   names this as the first thing to check in review.
3. **Enable tag-to-tag links** in `EnginePhyProvider` behind `--relayedRanging`.
4. **Feed admitted measurements to the EKF**, honouring A5 (one per relay per update).

*Why it stopped here:* the admission layer is complete and testable without changing what
goes on the air. Continuing would have put the energy axis at risk to add an untested
consumer.

**And there is now a named structural blocker: C5 requires C2-full.** A relay is a
pseudo-anchor, so it must report its own position estimate `x̂_B` *and* its covariance
`P_B`. The peer has **no `CaTblPolicy`** — it is an addressing and contention peer, not a
measured subject — so `P_B` does not exist to be transmitted. **Until a second tag has a
filter, there is nothing to relay.**

Note the shape of this: C4 was *believed* to need C2-full and did not. C5 *does*, and for a
reason that is visible in the type system rather than inferred from a measurement. The EKF
side is already ready — `CaTblEkf::Update(meas, varM2)` takes a per-measurement variance and
`CaTblRangeMeasurement` is already an (anchor position, range) pair, which is exactly the
pseudo-anchor shape.

**C5_INSTANT, 2026-09-29 — every `--relayedRanging` number to date predates `--relaySlots`.**
Until `--relaySlots`, every exchange a cycle made by calling an engine directly — each relay's
anchor polls, each relay-to-relay exchange, the measured tag's own — carried the cycle's one
instant. The engines' interference registry decides overlap on time and transmitter id alone,
so they collided. With only `--relayedRanging` on (static_2p4, 300 s, `--boxHalf=200`, four
tags, seeds 7/11/13), the measured tag's 3+-anchor cycles fell from 107/112/106 of 120 to
2/0/11, and relays after the first never held a fix. With `--relaySlots` the same runs give
103/104/107. `--relaySlots` (default off) moves the relays' round into its own 50 ms slots
ending before the instant (`RelayRound`, `scratch/ca_tbl_causal_sim.cc`). Under it, G17b
(L.1.2's done-when) is green: 4 fuses, depth 2 on 40 decisions, A2 at depth 2 passing 19 and
refusing 21 on the budget. **Every relayed-ranging figure recorded before it was measured
under the collision and does not compare with a `--relaySlots` run.** That covers
`MASTER_PLAN.md`'s C5 row (78/31/11/11 admitted, σ 3.0 → 39–52 m, the 0.20 relayed-variance
share, 37 vs 40 escalations), `b390ed6`'s L.1.2 sweep and `5f3ad42`'s routing counts. Those
records stay as written. **Still open:** the registry never attenuates an interferer by
distance (`lora-interference-submodule.cc:126-129` computes `dist` and does not use it). So
overlapping exchanges interfere at their own link's power wherever they are, and separating
them in time is the only protection the model has. The round is also stamped inside the slice
the event layer has already run, so the relays in it meet no MAC frame and no MAC frame meets
them. With the flag off a direct exchange meets only frames straddling the instant, at most
one airtime of look-back. In G17b's regime (~50 MAC frames/s over three tiers) that bounds
the interference the relays give up at about 16% of exchanges on 2.4 GHz.

> **2026-09-30:** `--relaySlots` is now the default in every relayed run (M.1, decided). The
> paragraph above describes the state before that. A relayed figure recorded before
> 2026-09-30 without `--relaySlots=true` was measured under the collision, which
> `--relaySlots=false` restores.

### 3.2 `hopWeight` stays 0, and the PCS hop term is the wrong shape
`ca-tbl-policy.cc:672`, `:708`. The current term is **unbounded below**, penalises a
*count* rather than an *uncertainty the covariance already carries*, and does not encode
the shared-error property that is the whole reason provenance exists. A bounded
multiplicative replacement is specified in `docs/RELAYED_RANGING_ERROR_MODEL.md` §5 and
is registered as a **separate PCS campaign**, not part of C5.

Also: **A2 caps hop depth at 1, so `hopCount` is binary.** A term linear in it has two
reachable values. Worth knowing before anyone tunes a weight expecting a gradient.

> **2026-09-30, stale references, corrected here rather than in place.**
> - The hop term now sits at `ca-tbl-policy.cc:848-851` (v2 path) and `:890-893`; the
>   `hopWeight` default is at `:101`, not `:83`.
> - A2 is no longer a fixed depth-1 cap. It admits depth up to `--maxRelayDepth` under a
>   variance budget (`ca-tbl-relay-admission.cc:120-134`). The cap is still 1 **at the
>   default** `--maxRelayDepth=1`.

> **2026-10-16, preset vs default.** Under `--specProfile` (`relayedRanging=true`,
> `maxRelayDepth=2`, budget (156 m)²) `hopCount` is not binary-zero: B4 seed-1 logs show
> 80-1194 admitted relayed measurements per run and `ca_tbl_full` fixes at depth 1 and 2.
> The weight still stays 0 because the relay's covariance already widens the range
> (σ_eff² = σ² + uᵀP_B u); a hop term would double-count it. Because every P is
> overconfident (N.51), σ_eff is too small as well. `relayChain` made 0 relay-to-relay
> exchanges in every B4 run checked.

### 3.3 C2-full — the peer is not a measured subject
Rebased onto current main as `wip/c2-on-main` (`7cbfead`), builds, and the C4 conflict is
resolved with `pcsHist` / `pcsDegradation` / `batteryUsedFrac` made **per tag** — with two
measured targets both issue their own `ESC_REQUEST` and a shared deque would score both
off whichever tag wrote last.

**It now blocks C5** (§3.1), which is a change from the previous entry: the provider fix
removed its role as C4's blocker, but a relay with no filter has no `P_B` to report.

**Merge decision is open and is the owner's**, against a bar rather than a judgement:
RULES.md §4.2 requires byte-identical output — `arm_summary` **and every trace**. This is
result-exact and not bit-exact (§4.1), so it does not meet that bar as written.

> **2026-09-30, stale.** The merge happened at `abbe3de` (2026-09-06, "merge C2-full:
> per-tag state, so a second target can be a measured subject"). `wip/c2-on-main` and
> `wip/c2-full-refactor` have no commits ahead of `main`.
> - What exists is the **data structure**: `CaTblTagState`, `scratch/ca_tbl_causal_sim.cc:2627-2701`.
> - The **behaviour** is still tag 0's alone. The cycle body is not looped over tags. Peers
>   have no policy, and relays under `--relayedRanging` have a policy but never escalate.
>   Their energy accounts are incompletely configured.
> - Finishing it is `docs/SPEC_CONFORMANCE_PLAN.md` MS-1.

### 3.4 A4 / A5 — blocked on data that does not exist
A4 says to compare reported sigma against realised error *"from the existing traces"*.
**Those traces do not exist.** A5 is gated on A4 by an explicit ordering rule and
additionally needs a `BuildDeployment()` change — the four sites are hardcoded at
`±0.47 × boxHalf`. *Cost:* a density-sweep regeneration that is in no plan and is uncosted.

### 3.5 Anchor-to-anchor links do not exist
Every anchor is a hidden terminal to every other anchor: their CAD never detects each
other. **Beacon loss is therefore an upper bound, not an estimate.** Stated in the
provider's class comment; not a defect, but it bounds what contention results mean.

---

## 4. Verification gaps

### 4.1 The 1-ulp trace divergence has no known cause
The C3/C4 branches produce traces differing from the pre-change binary in **161 cells of
63 360, largest relative difference 3.3e-13**, on five columns printed to 13 significant
figures. `arm_summary.csv` is byte-identical and no reported quantity moves.

**The explanation previously given was withdrawn this session.** It held that *any*
addition to `RunArm` changes the stack frame and therefore the codegen under
`-march=native`. The provider fix grew a `RunArm` local by a `std::map` and left **all six
traces byte-identical**, which falsifies that as a general claim.

**Measured 2026-09-06, and it is TWO phenomena rather than one:**

| branch | differing cells | largest relative difference | affected |
|---|---:|---:|---|
| C3 / C4 | 161 / 63 360 | **3.3e-13** | 5 columns |
| C2-full | 2 379 / 380 160 | **5.35e-09** | `estXhp`, `estYhp`, `meanSigmaM`, `meanSigmaRawM`, `mahalanobis` |

**Four orders of magnitude apart, so they are not the same effect.** 3.3e-13 is last-digit
rounding at double precision. 5.35e-09 is a rounding difference **accumulated through an
iterative filter** over 3600 s: moving per-tag state from the stack into a heap vector
changes the codegen once, and the EKF then compounds it every cycle.

**`mahalanobis` is in the affected set, and that quantity is compared against a threshold**
(χ²₀.₉₉ = 9.21). A divergence in a *compared* quantity can flip a decision where a
divergence in a *reported* one cannot — rule 10's territory. So it was checked rather than
argued: `suspects`, `escalations`, `deescalations`, `noFixCycles` and `fixCycles` are
identical across all six arms, and `arm_summary.csv` is byte-identical. **No threshold
decision moved.**

*Why it still matters.* The byte-identity criterion is the project's main null-control
gate, and it currently fires on stack layout as well as on behaviour. *Suggested test:*
rebuild both binaries with `-march=x86-64` instead of `native`; if the C3/C4 divergence
disappears it is vectorisation/FMA contraction. The C2-full one probably will not, since
accumulation through the filter is not a codegen artefact once it has started.

### 4.2 `-march=native` makes byte-identity machine-dependent
Every null control compares against digests produced on a specific machine. Reproduction
on different hardware is not guaranteed by construction. *Mitigation observed:*
`baseline_v7` did reproduce byte-identically on a different machine and compiler, which is
evidence but not a guarantee.

*2026-10-18, diagnosed (T8): 4.1 and 4.2 are one cause, instruction-set codegen.* The merged tree was built twice at
the same commit: the optimized profile (`-march=native`) and ns-3's release profile, which is the same `-O3` without
native instructions. NC1–NC10 were run with the second against the native references.
- **At defaults (NC1–NC9) every `arm_summary.csv` is identical.** Differences sit only in the 13-significant-figure
  trace columns `estXhp`, `estYhp`, `meanSigmaM` and `meanSigmaRawM`, at most 1.7e-12 relative. That is 4.1's
  signature, so its cause is codegen (FMA contraction and vectorisation under `-march=native`), not program logic.
- **Under the preset (NC10)**, 22 of 224 files differ. Every filter arm's summary is identical. Only the MLAT
  comparator moves: its iterative solve accepts or refuses near a threshold, and last-bit differences flip it
  (`ca_tbl_full`'s MLAT solves 113 against 100; CEP95 of the MLAT baseline 5–20 % different).
- **Consequences:**
  - byte identity holds only between binaries built with the same flags on the same instruction set (4.2,
    confirmed);
  - CA-TBL's own figures are unaffected at summary level;
  - MLAT-baseline magnitudes are machine-dependent at the 5–20 % level. K10's "beats published estimators" margin is
    about 10×, so it stands.
- **Not changed:** switching the project to a portable build would make every reference and campaign binary
  differ in last digits. Null controls already compare binaries built on one machine with one profile.

### 4.3 G12 fires on its own documentation
The gate is red on exactly **one** commit — `3420073`, the commit that *documents the
gate's own pattern*, because its body lists vendor handles as fixture text.
Those two alternatives are **unanchored**, unlike the trailer alternatives, so they match a
subject anywhere in prose — which is precisely what the gate's own comment says
attribution is *not* ("attribution is a FORM, not a subject").

**Identity fields are clean across all commits.** Two remedies, both owner-authorised:
anchor the vendor-handle alternatives to a trailer form, or rewrite that one commit. This
gate has now fired on a commit describing it three times.

### 4.4 G11 permanently red
Closing it means deciding which of the analytic model and the engines is wrong. That is
research, not a work item.

---

## 5. Provenance and history

### 5.1 137 commits on GitHub carry the wrong author — CLOSED 2026-10-20, owner decision
**Recounted 2026-09-09. The heading said 106; it is now 137**, because commits kept
being pushed from the Windows clone while the entry sat unrecounted. That is section 5.3
happening inside the register that tracks 5.3, and the count is now given with the
command that produces it so the next reader can recheck rather than trust:

```bash
git log --format='%ae' | sort | uniq -c | sort -rn
git log --format='%ae' origin/main | sort | uniq -c | sort -rn
```

Current census of 318 commits: **178** `nethi.kushaal@gmail.com` (the owner), **137**
`kushalyalamanchi@gmail.com` (not the owner), **3** GitHub merge commits. Of these, 225
are on `origin/main` and **93 are unpushed** — all of the unpushed set carries the correct
identity.

*Cause.* The WSL clone held a repo-local `user.email` in `.git/config` overriding the
correct global one. The Windows clone was right throughout, which is why this stayed
invisible until the contribution graph was looked at.

*Fixed already.* The 57 then-unpushed commits were rewritten on 2026-09-06 (`SHA_MAP.md`,
second section), verified metadata-only — trees identical on every branch — and checked
against every sidecar BEFORE rewriting, since a moved SHA breaks the link between a
result and the code that produced it. The config is corrected in all three worktrees, so
nothing further goes in wrong.

*What remains.* The 137 already published. Correcting them is a **force-push to a
protected branch**. The rewrite is minutes; the risk is the sidecar citations, and the
sidecar check must be redone against the PUBLISHED set — the earlier audit covered only
the unpushed one. `SHA_MAP.md` and gate G13 exist for exactly this and the procedure is
proven.

**Nothing reaches the owner's contribution graph until commits are on the default branch**,
so the 93 unpushed ones are invisible too, correct identity notwithstanding.

*2026-10-20, CLOSED by owner decision.* `kushalyalamanchi@gmail.com` is the identity the owner
commits with, and it stays. On `origin/main` at `cb829cbb`: 510 commits `nethi.kushaal@gmail.com`,
216 `kushalyalamanchi@gmail.com`, 14 GitHub merges. No further identity rewrite is planned. The
2026-09-06 rewrite (`SHA_MAP.md`) stands as history; its premise that this address was not the
owner's is superseded by this decision.

### 5.2 Measurement invocations recorded only in prose
The original C3 measurement's duration exists in **no sidecar and no results directory** —
only in a commit message. It reproduced, so it cost nothing; had it not, the result would
have been unrecoverable. Same class as the §4.1 withdrawal. *Fix:* every measurement
writes a sidecar, including exploratory ones.

### 5.3 Documents go stale, and it has caused real errors
Found this session: the conformance matrix still said *"Chapter 12 has no implemented
mechanism at all"* with three built capabilities listed ABSENT. Previously:
`PCS_REDESIGN_RESULTS.md` §7.10 said S7 fault injection was unimplemented when 162 results
directories used it. *Fix:* a periodic re-audit, or a gate that flags matrix rows whose
cited code path exists.

*2026-10-18 (T41), the part a gate can hold:* G158 refuses a `--flag` named in RULES.md, DESIGN_DECISIONS or
TECH_DEBT_STATUS that no scratch program registers, and a RULES.md preset-list flag that `kSpecProfile[]` does not
set. It has a fake-flag fixture. Stale numbers in prose stay a review matter.

---

## 6. Build and tooling

- **`src/lorawan` link fix** (`${liblora-physics-engine}`) — carried but never upstreamed.
- **`--build-profile=optimized` is mandatory**, not a preference: the default profile
  enables logging and runs ~10× slower. Not enforced by anything.
- *2026-10-18 (T9):* G1 now refuses a tree not configured with the optimized profile
  (`scripts/build_profile_check.sh`, with a debug-cache fixture). The `src/lorawan` link fix stays carried in-tree;
  offering it to ns-3 upstream is an outside contribution, not debt in this repository.
- **Gate suite runtime** is ~35 minutes, dominated by two 3600 s determinism runs. It
  discourages running the full suite, which is how three gates once went unobserved.

---

## 7. Deliberate — do NOT "fix" these

Recorded so nobody mistakes them for debt:

- **The PCS saturation defect** is recorded, not corrected, on purpose. A fix changes the
  engine and **invalidates every result in the tree**. It is a planned campaign
  (`MASTER_PLAN.md` A8), not a bug fix.
- **`report/REPORT_DATA_PACK.md` cites superseded campaigns on purpose** — it documents
  what those runs produced. It has a registered dirty-citation exemption in `EXCLUDED.md`.
- **`run_id.txt` sidecars are evidence.** Editing them is falsification; they resolve
  through `SHA_MAP.md`.
- **Tag-to-tag links are off by choice**, not by inability. The link budget would
  evaluate; a relayed range is inadmissible until the model that weights it is wired in.
- **A8 is closed by result** — three PCS forms failed the same monotone-of-filter-statistic
  control. Do not run a fourth.

---

## Suggested order

| # | item | why first | cost |
|---|---|---|---|
| 1 | §1.2 rule 8 cross-binary sentence | cheapest guard against the most expensive mistake | minutes |
| 2 | §2.5 reconcile D-3 / RULES.md | a live contradiction in the authoritative rules file | < 1 h |
| 3 | §4.3 G12 decision | keeps the suite red, hides future regressions | owner call |
| 4 | §5.1 push + identity decision | no contribution credit until then | owner call |
| 5 | §4.1 diagnose the 1-ulp divergence | the main null-control gate has unclear meaning | half a day |
| 6 | §3.1 C5 remaining, with the §6 invariant check | finishes Chapter 12 | 1–2 days |
| 7 | §1.1 sampler streams | correct, but forces full regeneration | campaign |

---

# Addendum — 2026-09-07, after the topology correction

The model changed shape today. Every item below is new or materially changed, and this
addendum takes precedence over anything above it that contradicts it.

## A. The blocker that outranks everything else

**There is no baseline for the corrected topology.** `baseline_v7` describes the old
three-population deployment and does not reproduce, correctly. Until a new baseline
exists and is pinned, **no null control can be run for any future change** — the
project's main safety mechanism is offline.

*Cost:* one clean run at fixed flags, its digests recorded, and a sidecar. Under an
hour. **Do this before any further code change**, because every change made without it
is unverifiable after the fact.

**Consequence:** every published number in the tree is now provisional. A4, A5, C1, C3,
C4, C5, A6, A1 and the PCS forms were all measured on the old deployment.

## B. Newly built, and what each still lacks

| built today | still missing |
|---|---|
| Tri-band gateways | gateway **count/placement** (brief: 3 over 5 km; built: 9 over 2 km, and 3 is not a square number so the grid cannot express it) |
| Finders as mobile tri-band nodes | dispersal — all finders converge on the **same point**; real teams spread over the uncertainty region |
| Table entries with contents | only the **self-entry** propagates. Digest carries no sequence summary, so the anti-entropy exchange is one-directional and cannot detect what a peer is missing |
| Position dissemination | staleness is unmanaged: finders act on a **39 s-old, 36 m-wrong** position and nothing bounds that |
| Corroboration witness | constants uncalibrated — `k = 3`, assumed range sigma 30 m, floor 0.5, minimum 2 witnesses. Sensitivity untested |
| SHS inertial engine | **driver does not work** — see `docs/DESIGN_DECISIONS.md` §8 |

## C. Still unbuilt from the brief

1. **Hop weight is zero.** `hopWeight = 0.0` with the comment "no mesh yet". The
   confidence score's hop term is inert, and per-hop RSSI/SNR variance and per-hop NLOS
   likelihood — both named in the brief — never reach it. C5 built the *measurement*
   side; the *confidence* side is untouched.
2. **Gateways are not edge servers.** The brief has them performing the EKF fusion and
   NLOS/hop computation instead of the battery-constrained field node. The field node
   runs its own filter. This matters for the energy claim specifically, since that claim
   is about the field node's budget.
3. **Tier-1 TDoA is billed but not estimated.** The energy model charges a TDoA-shaped
   exchange — one broadcast, anchors timestamp it — while the position comes from RSSI
   inversion alone, and the ranging code states outright that it is not a time-of-arrival
   estimator.
4. **Multi-hop localisation.** Flood forwarding exists; the poll set is strictly one-hop
   and relayed ranging is capped at depth 1, so "mesh" means single-hop to gateways and
   finders.
   *(2026-10-16: true for the code default only. The preset ranges through relays to depth 2;
   see the note under 3.2.)*
5. **Self-deployable mesh.** Deployment is a fixed grid plus mobile finders.

## D. A methodological failure worth keeping

The finder-convergence result reported earlier today — UWB reachable, energy 51 J — was
an **artefact**. The finders were steering on `policy.EstX()` read straight out of the
simulator, a number no packet ever carried. The honest figure, once the position had to
travel over the air, is **80.1 J**, and the 29 J difference is the cost of dissemination
latency the artefact hid.

It was caught only because instrumentation was added to ask whether any finder actually
held the entry — the answer was 0 of 4. **A result that depends on a channel should be
checked against whether that channel exists**, and nothing in the gate suite tests for
this class of error.

## E. Where the good result actually stands

`report/INTEGRITY_CHECK_RESULTS.md` — energy improved 8/8 seeds, accuracy 7/8, paired.
That result is **corroboration alone**; the inertial witness is off and contributes
nothing. It is one configuration, at one duration, with no confidence interval. It is the
strongest thing in the repository and it is still four qualifications short of a claim.

## F. Suggested order

| # | item | why first |
|---|---|---|
| 1 | New baseline on the corrected topology | nothing is verifiable without it |
| 2 | Hop weight + per-hop variance into the score | smallest step that makes the confidence score carry information the covariance does not |
| 3 | Gateway count/placement to the brief | cheap, and every number depends on the deployment |
| 4 | Gateways as edge servers | the energy claim is about the wrong node until this moves |
| 5 | Seed sweep + CI on the integrity result | turns the best finding into a claim |
| 6 | SHS driver | needs a mobility model with finite turn rates; largest and least certain |

---

# Addendum — 2026-09-08

Takes precedence over anything above it that it contradicts.

## G. Closed since the 2026-09-07 addendum

| item | where it stood | now |
|---|---|---|
| **A. No baseline for the corrected topology** | "outranks everything else" | **Closed.** `baseline_v8` (`ae1faf5`), `dirty 0`, reproduces 7/7. Null controls work again and five changes have since used it. |
| **B. Gateway count/placement to the brief** | 9 over 2 km vs the brief's 3 over 5 km | **Closed.** `--nGateways` / `--gwRingFrac` (`089a9f1`). |
| **C.1 Hop weight is zero / provenance inert** | "the confidence side is untouched" | **Partly closed.** The provenance term reaches the score (`57ebb41`) and now has a non-zero input (`edf73a5`): share 0.20 over 180 cycles, and `--hopProvenanceForm` 0 vs 1 finally differ. **Still open:** whether it carries information the covariance does not. *2026-10-03:* per-hop RSSI/SNR variance and per-hop NLOS reach σ_eff under `--hopVarianceTerms` (NW-1 step 3, G58), and on tag-to-tag legs they swamp it (N.11). |
| **B. Only the self-entry propagates / exchange is one-directional** | listed as missing | **Closed.** `cf25341`. The casualty asks as well as answers, and a node reads the union of its own three tables. |
| **E. The integrity result has no confidence interval** | "four qualifications short of a claim" | **One qualification closed.** All three intervals exclude zero (`cf09176`). The other three stand. |
| **B. Finder entries are stale by construction** | not previously recorded | **Closed.** A finder published its spawn position once and then walked for the whole run (`5262c59`). |

## H. New, and the first two are the important ones

### H.1 Tier 3 is reached rarely, and the metric could not see it at all
**CORRECTED 2026-09-08.** This entry originally read *"Tier 3 is unreachable in the
tested configuration"*. That was too strong, and part of the zero it rested on was a
defect in the measurement rather than in the deployment: `VisibleCount()` labels
ground-truth UWB coverage from the STATIC anchor list, which does not contain finders,
so `cyclesInUwbCoverage` was structurally 0 and every UWB escalation scored a false
positive (`2af5702`).

Measured with the label corrected and the full stack on: **three UWB neighbours on 12
of 480 cycles**, four cycles labelled in coverage, trigger recall 1.0 at precision 0.19.
So tier 3 **is** reached — on roughly 2.5% of cycles — and the policy escalates on every
cycle that genuinely had coverage while over-escalating about five to one. That is a
readable result about the trigger. The original text below still describes the size of
the problem correctly; only the word "unreachable" was wrong.

### H.1 (original text) Tier 3 is scarce in the tested configuration
`--uwbEvidenceFromNeighbours` takes UWB cycles from 176.5 to **0.0** and energy from
72.03 J to 5.69 J. The saving is real and it is 92% of the budget, but the mechanism is
*not using tier 3 at all* — the node had been escalating to UWB for 176 of 240 cycles
and getting **zero UWB fixes** against 0.01–0.22 mean UWB neighbours.

**This is the architecture's central open question, not a defect to fix.** The premise is
that a finder carries UWB to the casualty. In 600 s at a 1 km box with four converging
finders, it does not get there. Until it does, the tiered arm's third tier is dead
weight and the honest headline is "the policy was wasting almost all of its energy",
not "tiering works". *Fix:* not a code change — a configuration in which tier 3 is
reachable (longer runs, closer convergence, more finders), measured. Uncosted.

### H.2 Dissemination latency is bounded at the consumer, not at the source
The pseudo-anchor now prices an entry's age into its variance (`f88e224`), so a stale
entry degrades gracefully instead of poisoning the filter. **Nothing bounds the age
itself.** Finders act on a casualty position 79–240 s old, and the casualty on finder
entries of similar age, with no maximum and no re-request when an entry goes stale. The
digest period is a fixed 30 s regardless of how fast anything is moving. *Fix:* an
age-triggered digest, or a staleness ceiling above which an entry is dropped rather than
inflated. *Cost:* small; the question of what the ceiling should be is the expensive part.


*2026-10-16, V7 (`--rangeReplyPosition`, G144; master plan v3).* The source-side gap is closed for ranging
partners, which are the case that matters for position: a finder's ranging reply carries its current GNSS
position at age 0, and stale table entries become only the fallback. Nothing is dropped.
- **Gate:** tag 0's finder-range median sigma 134 → 53 m.
- **Dev (indicative; that build had a subject-entry defect, fixed before commit):** 5 km CEP95 roughly halves
  (`ca_tbl_full`, `static_2p4`); `static_868` improves several-fold. Energy rises through behaviour, not billing:
  more UWB exchanges once finders are placed accurately.
- **Billing:** the ~10-byte position rides on the existing return path, so nothing extra is billed. On 868 MHz that
  return path is unbilled in both variants unless `--tier1ChargeReplies` is set.
- **Found while doing this:** NC1–NC9 do not exercise the subject finder-entry path under the preset; only the
  225-file preset comparison caught a regression there.

### H.3 The gate suite cannot see a mechanism that fires into a zero
`edf73a5` fixed an accumulator cleared between its two contributors. For the whole life
of `937a55a` the substitution counter reported 1513 firings while the term it fed read
0.00, and `--hopProvenanceForm` 0 and 1 produced byte-identical output. **Two counters
each looked right and disagreed about the same cycle.** No gate tests for it, and it is
the same family as the 51 J artefact: a mechanism whose stated effect depends on a
quantity nobody checked was non-zero. *Fix:* a gate asserting that a mechanism's input
is non-zero whenever its firing counter is, on at least one configuration.

*2026-10-20, CLOSED in substance (with I.5).* No single generic gate was built. The failure has a
signature on disk: a counter above zero, and output byte-identical to the flag off. Two existing
checks read exactly that:
- G24 runs every preset mechanism two ways: POP, a population above zero with the flag on; and
  EFF, zero with it off.
- Every per-mechanism gate since G60 pairs REACHED, a firing count above zero, with EFFECT or an
  equivalent, the run differing from the run without the flag. Examples: G150 RSPLIT, G101's
  differing run, G151 EFFECT.
`edf73a5`'s case, 1 513 firings into byte-identical output, fails EFFECT. `scripts/flag_efficacy.sh`
remains the sweep to run after adding a flag. A new mechanism gate must carry both halves.

### H.4 Constants introduced this session, ours and uncited
- `--finderPosSigma` default 0.0; 2.0 m is argued from the variance the entry already
  claimed, not from a receiver datasheet.
- The staleness bound uses `walkSpeedMps` as the searcher-speed bound. Defensible — it is
  the speed the deployment already assumes — but it is an assumption the consumer makes
  about the reporter, and a reporter that ran would break it.
- The casualty's digest period reuses `finderDigestPeriodS`. Not swept.

### H.5 Knowledge is unioned across tiers; the poll set deliberately is not
`cf25341` has a node read the union of its three per-tier tables. That is correct — one
node, three interfaces — but it means an entry heard on 868 can now be used to
substitute an anchor position for a UWB measurement. Physically sound (the report is
about position, not about the radio), and worth knowing before anyone reasons about
per-tier isolation. The one-hop neighbour table is **not** unioned, deliberately, because
it drives the poll set.

## I. What a flag-efficacy sweep found, 2026-09-08

`scripts/flag_efficacy.sh` runs every boolean flag both ways and compares output byte
for byte. It exists because two defects this session were invisible to the gate suite,
to the null controls and to reading the code, and both were found by one question:
**can this flag change its own output?**

### I.1 The Mahalanobis integrity check has an empty eligible population
`--mahalUseR` and `--suspectForcesEscalation` produce byte-identical output because
`suspects == 0` in every run tested. The verifier says the same thing from the other
side: *"all-LOS on 0/1431 fix cycles (0.00%). The all-LOS rate is the integrity gate's
eligible population."*

The check is specified to run on all-LOS cycles, and under the corrected topology there
are none. So the mechanism the thesis register calls the central contribution **cannot
fire at all** in the configuration everything else is measured in, and two flags that
configure it are consequently untestable.

**Distinguish it from the new one.** The *switching-point integrity check* built on
2026-09-07 — IMU and neighbour corroboration — does fire, and is the 8/8 result in
`report/INTEGRITY_CHECK_RESULTS.md`. It is the older Mahalanobis test that is dead here.
*Fix:* a configuration with a non-empty all-LOS population, or an explicit statement
that the Mahalanobis form is not exercised under this topology. Uncosted, and it needs
deciding before either is written up as a contribution.

**2026-09-30 / 10-01, DC-8: the spec's eligibility is built, and it gives the check a
population.**
- What it is: the docx's condition is "NLOS_score is LOW", not "every link tagged LOS".
  `--integrityNlosFromScore` (with `--nlosClassifier`) reads the mean score of the fix
  set's scored links instead (gate G30).
- What it does, at seed 7, 900 s, `ca_tbl_full`, defaults:
  - the tag-based control evaluates 305 fixes and finds **0** all-LOS, so this entry's
    zero reproduces;
  - read from the score, **296 of 297** scored fixes are eligible, and the check calls
    **152** of them suspect.
- **That is a new problem, not a solution.** Under the default response, which is
  reject-and-coast, half of the fix cycles are now rejected. The check's reference is the
  prior, and a tier-1 RSSI fix sits many sigma from it on most cycles (median Mahalanobis
  in the tens). So the check now fires constantly for the reason this entry's lock-out
  paragraph (`CaTblSuspectRecovery`) describes.
- Single seed: a population, not a rate (rule 8).
- The spec pairs this condition with DC-7's downweight (`--suspectRecovery=downweight`),
  and the preset turns on both. Whether that pair behaves is CAMP-SPEC's to measure.

### I.2 `--uwbEvidenceFromNeighbours` was broken on arrival, and is fixed
Recorded in full at `c236834`. It read a neighbour table belonging to a radio that is
put in deep sleep and cleared every cycle, so it was a permanent veto on tier 3 and
produced byte-identical output to the static map on all 8 seeds. **Two mechanisms
agreeing exactly is not agreement.** Now predicts from measured range on the awake tier;
tier 3 goes from 0.0 to 5.4 cycles.

### I.3 The 66 J was attributed to the wrong flag
`report/EVIDENCE_GATE_AND_EXCHANGE.md` originally credited the saving to
`--uwbEvidenceFromNeighbours`. The campaign compared *neither* against *both* and could
not separate them. The third arm shows the saving belongs to
`--escalationRequiresEvidence`. Corrected in `88a3f91`. **Rule 5, and it is now the
second time a claim in this project has needed the untested arm checked.**

### I.4 Four flags are silently conditional on `--sendHandshakeFrames`
`--bidirectionalDigest`, `--finderPseudoAnchor` and `--corroborationCheck` do nothing
without it and say so nowhere except in one flag's help text. Not a defect; a
documentation gap that costs an afternoon to anyone sweeping them. *Fix:* say it in each
flag's help, which is the house style for explaining a default.

*2026-10-20, CLOSED; the dependency measured, and narrower than stated.* Seed 7, 600 s, four finders
(`--nFinders=4 --finderMode=1`); each flag on against off, frames off and on:
- `--bidirectionalDigest`: byte-identical without frames, 7 files differ with them.
- `--finderPseudoAnchor`: byte-identical without frames AND with frames alone. It needs a finder
  entry: `--bidirectionalDigest` (6 files differ) or `--rangeReplyPosition`, which works without
  frames (6 files differ).
- `--corroborationCheck`: byte-identical without frames and with frames alone; with frames and the
  digest, 11 and 23 escalations refused in two arms.
Each help text now says so. The preset sets all of them, so it is unaffected.

### I.5 Suggested gate
A gate asserting that a mechanism's *input* is non-zero whenever its *firing counter*
is. Both defects above had a counter reporting healthy activity while the quantity it
fed read zero. Nothing in the suite compares the two.

*2026-10-18, built for the preset (T6, G157).* Each adopted preset setting (DD 10, 11, 13, 14, 15; twelve) is turned
back to its default in turn on the preset's endgame, and each run must differ from the preset's. All twelve do. The
negative fixture is `--agcPerReceiver=true`, inert in this scenario, which the same comparison calls INERT. This
checks the class (switched on, changes nothing) for every adopted mechanism. A default-off flag is still checked only
by its own gate's FIRES line.

### I.6 The evidence tree predates the deployment it describes — THE LARGEST ITEM
**Most of the results tree was measured on the pre-2026-09-07 topology and is
provisional.** Of the 98 directories under `results/`, only a handful carry a sidecar
whose commit post-dates the correction; the rest were produced when the model built
three disjoint anchor populations at facility sites instead of one population of
tri-band nodes.

That is not a small annotation. It means A4, A5, C1, C3, C4, C5, A6, A1, the PCS forms
and the p10 surfaces were all measured against a geometry the scenario no longer builds
— and the topology commit (`99fdf1a`) says so in its own message. Every figure derived
from them inherits the same status.

**This is compute, not design.** The campaigns are scripted, the flags are in the
sidecars, and `baseline_v8` plus `causal_v8`/`det_a_v8` establish that the current
engine reproduces byte-for-byte. Nothing has to be re-decided; it has to be re-run, and
then every document citing the old numbers has to be repointed.

*Sequence, and the order is load-bearing:*
1. Settle §H.1 first — whether tier 3 is reachable at the scale being measured, or
   whether the runs should state that it is not. Re-running 20 hours of campaigns
   against an unresolved tier-3 question produces numbers that need throwing away a
   second time.
2. Re-run to **new paths**. Never regenerate a tracked directory in place (rule 7); the
   old directories stay as the record of what those runs produced.
3. Repoint citations, and add a corrections register entry for every number this makes
   wrong. G10 will catch a citation that no longer resolves; nothing will catch a
   citation that still resolves but now points at a superseded number, so that half is
   manual.

*Cost:* uncosted, and it is the single largest remaining item in this register. The
figure most worth re-establishing first is the §7 reliability result — 82% more
deployments for 27% more energy — because it is the project's one headline number that
is not a negative, and it currently rests on the old geometry.

*2026-10-18 (T16): G6's comparison is green again.* DESIGN_DECISIONS 16 moved the default box, so G6's tracked pair
(`causal_v11`, `det_a_v11`) described a deployment the default no longer builds. Per G6's own remedy,
`results/causal_v12` and `det_a_v12` were generated as new paths: one run at G6's exact arguments on a clean tree,
`source e93f35c0 dirty 0`. G6 now compares against them; v11 stays tracked. The wider I.6 (campaigns measured on the
legacy topology) is covered by the B3 regeneration, CAMP-FINAL2 and RESULTS_NONREGENERABLE.tsv.

## J. Moved here by owner decision, 2026-09-08

### J.1 G11 — which of the analytic model and the engines is wrong
**Registered as debt rather than as a work item, and it must not be closed by tuning.**

Two independent implementations of the same physics disagree: the ns-3 engines (~35
submodules per tier) and a closed-form link budget (`linkbudget.py`, which imports only
`math` and cannot read the probe). G11 assertion 2 asks them to reconcile at a criterion
registered before the comparison — `r80` within 15%, margin within 3 dB. Measured:

| tier | disagreement |
|---|---|
| 868 MHz | model `r80` 1811.7 m vs engine 1515.3 m → **19.6%**; worst margin gap **4.95 dB** |
| 2.4 GHz | margin gap **grows monotonically with distance**: −0.51 dB at 10 m → **+11.69 dB** at 6 km |

**The growth pattern is the diagnostic and it is worth writing down.** A calibration
constant that was simply wrong would show a flat offset at every distance. A gap that
scales with range points at a **distance-dependent term** — a path-loss exponent, or
something multiplying `log10(d)` — and the two tiers disagree in opposite directions,
which a single shared constant cannot produce. That narrows the search considerably and
nobody has run it down.

**Why this must not be made green.** The gate prints its own instruction: *"Do NOT tune
the analytic model to match. Report which term differs and which of the two is more
likely wrong."* `RULES.md` repeats it as a standing rule. The reason is on the record:
the six-decibel receiver-sensitivity error — which sat on the tier carrying ~95% of
active cycles and **passed every gate, verifier check and validation in the project** —
was found by this model refusing to reconcile, not by any gate. Adjusting the analytic
model to agree would destroy the only instrument that has ever caught a defect of that
class, in exchange for a green line.

*Fix:* research. Instrument both implementations term by term at two distances on
2.4 GHz, difference the loss sums, and identify which term carries the growth. *Cost:*
days, and the answer may be that the engines are wrong, which would invalidate results.
*Status:* **stays red, deliberately. 14/15 is the ceiling and that is correct.**

*2026-10-18, diagnosed (T18; `scripts/g11_term_diagnosis.py`).* The engine probe was re-run at probe_v7's configuration
(`--probe --probeTerms --envFacility=0 --vegFacility=1`), which reproduces probe_v7's margins exactly. Each 2.4 GHz
term was then compared with the analytic model's mean over its corpus.

**Path loss agrees** to 0.04 dB at every distance. Both apply two-ray to LOS links (89 % at 6 km), and their NLOS
fractions agree.

**The distance-growing gap (model above engine by −3.0 dB at 100 m and +10.0 dB at 6 km) has two sources:**
1. **The engine's effective sensitivity is outcome-dependent.** Rebuilt receive power minus the reported margin
   gives −107.2 dBm on links that decode (the 1.5 dB hysteresis of RULES.md §5), rising to −99.8 dBm as they fail.
   That rise is the SDR-grade soft-degradation penalty: preamble unlock, PLL unlock and CRC failure, added to the
   threshold after the decode failed. So the probe's margin of a failing link is not a link-budget margin. This is
   rule 10's case, a term living in the threshold. It contributes −1.2 dB near the anchor and +6.2 dB at 6 km.
2. **Terrain loss exists in the engine and not in the model:** 0 dB below 430 m, 4.8 dB at 6 km.

Smaller: the model's 2.4 GHz foliage is 2.3 dB higher (5.5 against 3.2 dB); NLOS and fading differ by under 0.4 dB.

**Which side is wrong.** Neither, for path loss. The comparison is between unlike quantities: an outcome-dependent
engine margin, against a model that has no terrain term.

A fair G11 would compare against the engine's margin before the soft-degradation penalty, and would give the model the
engine's terrain mean. That changes G11's registered criterion, so it is not done here. G11 stays red by design, now
for a known reason.

### J.2 Tier-1 TDoA: build the timing layer, or keep re-billing
`2a61fd2` took the cheap half of this — `--tier1ChargeReplies` now measures what the
downlink costs, and it nearly doubles tier-1 energy (13.586 → 25.860 J at seed 7). What
it does **not** do is make tier 1 a time-of-arrival estimator, which is what the
blueprint specifies (`ch09 §9.3`, TDoA multilateration by Chan/Foy) and what the energy
model's frame shape has always implied.

*What building it needs, in order:*
1. **A timing layer.** Anchors must timestamp a received frame with sub-microsecond
   resolution; 1 µs of timing error is ~300 m of ranging error, so this is the whole
   difficulty.
2. **Clock synchronisation, which this project does not have.** The GPS-PPS row in
   `MASTER_PLAN.md` §2.1 is ABSENT and marked *"not needed, because there is no TDoA"* —
   circular with this item, and the circularity is why both have sat still.
3. **A hyperbolic solver.** Chan's closed form or Foy's Taylor-series least squares over
   ≥3 anchors. The smallest piece.
4. **Re-deriving tier-1 sigma.** `A4` measured tier-1 uncertainty as over-stated ~1.7×
   against an RSSI-inversion model. That number does not survive a change of observable.

*Cost:* multi-day, and it invalidates every tier-1 result. *Recommendation on the
record:* do **not** build it unless TDoA is a claim the thesis needs to make. If it is
not, the honest resolution is to say tier 1 localises by RSSI inversion, bill it that
way, and correct `ch09 §9.3` — which is a documentation change, not an engineering one.
The DIVERGENT row already says the code and the spec disagree here; this decides which
one moves.

*2026-10-04, item 4 measured (TDOA-01, report/TDOA01_RESULTS.md; registered `5b839d0`).*
Over 22 880 TDoA solves for tag 0 under the preset, the CRLB-based covariance holds the
error in its bulk:
- 95 %-ellipse coverage 0.941 at 5 km with eight gateways, 0.930 with three, and 0.915 in
  the endgame;
- median NEES 1.35-1.46, against χ²₂'s 1.39.

It is overconfident in the tail: mean NEES 2-4, and up to 2.5 % of solves beyond χ²₂'s
0.999 point. That is the missing threshold effect this item named.

With three gateways the exactly-3 closed form never refused (0 of 370). The limit there is
that all three rarely stamp at once: 15 344 attempts were TOO_FEW.

The default and the J.2 decision stay the owner's. An outlier treatment for the tail would
be its own flag.

---

# Addendum — 2026-09-08 (second), the propagation session

Takes precedence over anything above it that it contradicts.

## K. The environment split, and what it does to everything above

### K.1 Tiers 2 and 3 are simulated in a different environment from tier 1 — DEFECT

Full write-up: `report/ENV_SPLIT_DEFECT.md`. In one paragraph: `envFacility` /
`vegFacility` put 2.4 GHz and UWB in `ENV_RURAL_OPEN` + `VEG_SPARSE_SHRUBS` while tier 1
sits in `ENV_RURAL_FORESTED` + `VEG_DENSE_FOREST`. The code says why at
`ca_tbl_causal_sim.cc:1271-1274` — tiers 2/3 "range against anchors AT a facility site" —
which was true of the three-population model and false since the tri-band correction put
all three radios on the same nodes.

**Effect, `boxHalf=2000` seed 7:** `static_2p4` mean neighbours 10.463 → 4.088, fix
cycles 1437 → 863, rmse 2.28 m → 271.96 m; `static_868` moves 0.2%. At the default,
**2.4 GHz out-ranges 868 MHz** against ~27 dB of link budget in tier 1's favour
(17 dB sensitivity + 8.8 dB path loss + 1.5 dB transmit power).

**Why it outranks I.6.** I.6 says the tree is provisional because the *geometry* moved.
This says the *link budget* moved, by tens of decibels, on two of the three tiers. A
geometry change moves which anchors are in range; this changes what "in range" means.

*Status:* measured over 20 paired seeds in cell `k1e_split1000`. Default change written
and null-controlled — see K.2.

### K.2 The default is changed; the old configuration stays reachable

`envFacility` and `vegFacility` now default to a sentinel meaning **follow the wide-area
setting**, and an explicit value still wins. `--envFacility=0 --vegFacility=1` reproduces
a pre-2026-09-08 run byte-for-byte, which is the null control.

**This changes the physics default, so no result in the tree reproduces under it.** They
were already provisional under I.6; this is the second and larger reason, and the two
compound rather than overlap.

*Order of re-running, and it is not the order of the register:*
1. The **integrity-check result** (`report/INTEGRITY_CHECK_RESULTS.md`) — 8/8 seeds on
   energy, 7/8 on accuracy, the strongest finding in the repository. It is a comparison
   *within* tier-2 behaviour and its sign could move.
2. The **PCS forms** campaign, because `gated` was adopted on its evidence.
3. Everything else, per I.6.

### K.3 `RULES.md` §6 states an invariant the code does not hold

§6 says "exactly one tier transmits per cycle, and only that tier is charged". The
**tier-1 floor** breaks the literal statement: when the active tier is 2.4 GHz or UWB and
`FloorRangingWanted()` says yes, `rangeTier(CA_TBL_TIER_868)` runs in the *same* cycle and
`AccountRangingExchange` charges it. Two tiers transmit; both are charged.

The invariant's **purpose** survives — an arm that never escalates still accrues zero on
the tiers it never used, because `runFloor` is false when the active tier is 868 — and
that is the part the energy axis actually needs. But the statement as written misleads in
a specific, checkable way: a reader concludes tier-1 energy is proportional to
`cycles_868`. It is not, and the arithmetic is exact rather than approximate.

`baseline_v8`, one 868 MHz exchange costs `12.098212 / 1440 = 8.4015 mJ` from
`static_868`, where every cycle is an 868 cycle. Dividing each arm's `tx_868` by that
gives the number of 868 transmissions, against `cycles_868`, the cycles where 868 was the
**active** tier:

| arm | `cycles_868` | 868 transmissions | floor cycles | of non-868 cycles |
|---|---|---|---|---|
| `static_868` | 1440 | 1440 | 0 | — |
| `ca_tbl_no_integrity` | 1355 | 1435 | 80 | 80/85 = 94.1% |
| `fixed_threshold` | 541 | 1391 | 850 | 850/899 = 94.6% |
| `ca_tbl_full` | 334 | 1380 | 1046 | 1046/1106 = 94.6% |

**868 MHz transmits on ~96% of every arm's cycles no matter which tier is active.** So
tier-1 energy is very nearly a constant across arms — 13.19 J of `ca_tbl_full`'s 26.66 J,
49.5% — and escalation *adds* tier-2/3 energy on top rather than substituting for tier 1.
The code says as much at `:3614` ("runFloor is true on 99.9% of cycles"); §6 does not, and
§6 is the document a reviewer is told to check first.

This is also why `--floorOnDemand` is the single largest energy lever in the codebase, and
why K1's P3 is worth measuring: it turns that ~96% into "only when the active tier failed
to solve".

*Fix:* restate §6 to separate the invariant that holds — the per-cycle loop owns every
transmission, and a tier that did not transmit is not charged — from the sentence that
does not. *Cost:* a documentation change. *Risk of leaving it:* a reader reasons about
the energy axis from a false premise, which is the exact failure mode §6 exists to prevent.

*2026-10-20, CLOSED.* `RULES.md` §6 now states the invariant that holds: every transmission is made
in the per-cycle loop by an awake radio and charged to its own tier, and an unused tier accrues
sleep current only. It also lists the three deliberate exceptions: the floor, the dual base and
`poucet_fusion`. "Exactly zero on unused tiers" was also false, by the sleep current: `static_868`,
seed 7, 600 s, bills 0.002376 J on 2.4 GHz and 0.001386 J on UWB, all sleep, with zero transmit,
receive, CAD and idle.

### K.4 Gateways as edge servers — built, and it can only cost energy

> **2026-09-29: the default since L.2.3.** "It can only cost energy" held under the
> no-reply billing this was written against, and it still holds on tier 2. Under the reply
> billing that became the default on 2026-09-08 it saves 32.9–42.5% on every tier-1-using
> arm (`report/B3_REGEN_RESULTS.md` C6). The text below is kept as written.

The brief puts the EKF fusion on the gateway. `--gatewayEdgeServer` (default off) now
charges the field node for the downlink that returns the answer, which is what the
previous "changes where computation happens, not what is computed" note left out.

**It does not make the ranging network-side, and that is physics rather than scope.**
Tiers 2 and 3 range by two-way time-of-flight *precisely because* the endpoints share no
clock. One-way anchor-side timestamping — where the saving would be, since UWB is 99.7%
receive energy — needs the synchronisation J.2 records as ABSENT, and J.2 records that
the sync row is marked "not needed, because there is no TDoA", which is circular with the
TDoA row. Building it here would be assuming that layer into existence.

So the honest shape of the brief's split under this model is **a cost, not a saving**.
That is a finding about what this simulation can price, not a criticism of the brief: the
split buys things this simulation does not measure — a gateway that fuses across
subjects, and a field node carrying no filter state at all.

### K.5 What the K1 campaign does not settle

- **P3 is a joint effect.** `gated` PCS and floor-on-demand move together; the cell that
  would separate them was dropped for compute. Recorded in Amendment 1 §A1.4.
- **Tier 3 is barely exercised.** Even with four converging finders the smoke run showed
  `meanNbr_uwb` at 0.03 and no UWB fix cycles. H.1 says tier 3 is reached on ~2.5% of
  cycles; under the corrected propagation it may be less. **A three-tier claim resting on
  a tier that fires this rarely is not yet a three-tier claim.**
- **One duration, one mobility model, one fault model.** Every cell is 3600 s of the same
  waypoint walk.
- **The environment is now uniformly `RURAL_FORESTED`.** That is one scenario. The
  correction makes the tiers consistent with each other; it does not make the forest the
  right forest.

### K.6 G4 and G5 are red because the default deployment no longer exercises tier 2

Full write-up: `report/GATE_STATE_2026_09_08.md`. In short: with 2.4 GHz r80 corrected
from 1149.5 m to 156.0 m, the default `boxHalf=1000` with 900 m gateway spacing leaves
`static_2p4` with **41/1440 fix cycles (2.8%)**, and the verifier correctly refuses to
certify an RMSE that is dead reckoning. G5 fails only because its "healthy input" fixture
is that same run; its six negative fixtures all still fire.

Four derived defaults are now contradicted by their own comments, all of them taken from
the split-environment probe: `boxHalfM = 1000` ("868 r80 = 1000 m", measured 1515.3 m),
`t2TriadRadiusM = 150` ("2p4 r80 >= 900 m, siting-limited", measured 156.0 m and
range-limited), and the `uwbTriadRadiusM` / `gwGrid` pair alongside them.

*Fix, in order:* resize the default deployment from a fresh probe — tier 2 needs spacing
below ~312 m, which is `boxHalf` below ~350 — and then generalise the verifier's
single-band coverage exemption from "UWB is exempt" to "an arm whose measured r80 cannot
cover this deployment is a documented finding", with its negative fixture per rule 6.

*Why it is not done here:* K1 measured 924 s/seed at `boxHalf=400` against 157 s at 2500,
so a default of 350 makes the gate suite roughly five times slower on every future run.
That is a decision about the project's tooling budget, not a bug fix to be made at the end
of a session.

### K.7 `--escalationRequiresEvidence` should default true, and does not yet

K3 measured it worth **323.75 J of a 339 J arm**, 20 of 20 seeds, p < 0.0001, zero noise
floor, with no significant accuracy change (`report/K2_K3_RESULTS.md`). It is still
`false`.

*Why not landed:* it is a second physics/policy default change requiring its own
reference regeneration, stacked on a suite already red from the first. Two default changes
in flight before the first is settled is how a tree stops being verifiable. The patch is
written and its help text carries the caveat — the gate is suppress-only and was measured
where tier 3 never delivers, so where tier 3 works suppression could cost.

### K.8 PCS is uncalibrated, and measurement says it re-encodes a number we get free

**Owner decision 2026-09-08: registered as debt, not fixed.** The evidence says fixing it
is probably not the right call either.

*Uncalibrated.* `pcsW1 = 2.0`, `pcsW2 = 0.5`, `pcsW3 = 0.5` are HAND-SET — the header says
so — chosen for one structural property, that `pcsW2 + pcsW3` stays below the lowest
escalation threshold so term 1 keeps a veto. `pcsGateFloor = 0.10` is marked "OURS, not
physical". **CAL-01, the LOOCV weight calibration the blueprint specified, has never been
run**, and it is the direct cause of the saturation defect A8 closed by result.

*And measured to add nothing.* `report/PCS_FORMS_RESULTS.md` §2 ran the decisive control —
does PCS predict realised error better than the EKF covariance trace it is computed from?
**Every form loses, in every cell, with the whole 95% CI below zero.** Legacy loses by
0.283 on `no_integrity`; repairing the saturation closes the gap to −0.0095 (weighted) and
−0.0186 (gated). The best it achieves is coming back up to the control and stopping.

> "It is a re-encoding of the filter's own covariance trace, and a good one once the
> saturation is removed — but it never adds anything the trace did not already carry."

*Worse in the regime that now matters.* `ROOTCAUSE_ENVELOPE` Q2: across densities the
median falls 1.543 → 1.024 against thresholds of 1.55–2.30, so the fraction of cycles
wanting to escalate rises 67% → 98%, and above spacing/r80 = 1.29 ρ(PCS, error) turns
**positive** — higher reported confidence, higher realised error. That is the sparse
regime, which is the search scenario.

*Two of three terms are structurally dead.* The hop term has `hopWeight = 0` and an inert
provenance input; the NLOS term is pinned by an operative tag firing on 75–78% of links
against a propagation determination of 0.3–12.8%. In practice PCS ≈ term 1 ≈ a rescaling
of the covariance trace, with two dead terms attached.

*This is consistent with the campaign results rather than separate from them.*
`fixed_threshold` thresholds the covariance trace directly and beat `ca_tbl_full` on
accuracy in most cells, including 296 m against 764 m in the 4-hour probe. The simple thing
PCS is a re-encoding of works better than the re-encoding.

*Order, if it is ever picked up:* run the monotone control FIRST as an acceptance test,
then CAL-01, then give the hop and NLOS terms real inputs. Not the other way round — there
is no point calibrating a score that has already been measured not to carry information.

### K.9 The SHS gait calibration diverges where fixes are sparse — DEBT, by owner decision

`--imuFusion` gives the filter the dead-reckoned position on no-fix cycles, which is the
interval the inertial engine exists to cover. The fusion path itself is correct and
null-controlled. **What is not usable is the thing being fused.**

MEASURED, seed 7, 3600 s, `--shsTrustedFixK=5.0 --maxTurnRate=0.5`:

| arm | radio fixes | SHS position error | cep95 no fusion → fusion |
|---|---|---|---|
| `static_uwb` | 0 (never calibrates) | **13.0 m** | 749.0 → 52.6 |
| `static_868` | 1433 | 45.4 m | 334.9 → 291.1 |
| `fixed_threshold` | ~220 | 709 610 m | 269.7 → 30 694 |
| `static_2p4` | 7 | 1 897 933 m | 5 172.8 → 2 350 560 |
| `ca_tbl_full` | ~50 | 4 004 307 m | 276.6 → 317 444 |

**The arm that never calibrates is the most accurate one.** A free-running engine on its
0.7 m fallback step is merely imprecise; a mis-calibrated one is confidently, catastrophically
wrong.

WHY. Step length and heading are calibrated from the displacement between consecutive
trusted fixes. The node truly moves ~3 m per cycle and the fixes carry ~167 m of error, so
the measured displacement is roughly 1 part signal to 56 parts noise: the implied step
length is wrong by a large factor and the implied heading — the *direction* of that same
noisy vector — is close to uniformly random. Scale error and heading error then compound
multiplicatively under integration. `lora-step-length-submodule.cc:101` adopts the FIRST
calibration whole, with no EMA history, so on a sparse arm the first bad estimate *is* the
gait model permanently.

`--shsTrustedFixK` (calibrate only on informative displacement) fixed the high-availability
arms — 5–14 km → 20–206 m — but cannot fix the sparse ones, where "sparse and informative"
becomes three samples.

TWO GUARDS ARE BUILT, both default off, both positive-controlled:

- `--shsStepBounds` refuses a calibration implying a step outside 0.25–1.10 m. `chord /
  steps` is an implied step length and a 167 m chord over 3 steps implies 55 m per step. The
  bound is on step length rather than on k_w because step length is the quantity with a
  physiological range; k_w = chord / |Σ q u| has no upper bound at all. This removes the
  divergence: 1.9e6 → 301 m, 4.0e6 → 459 m.
- `--shsSnapPosition` anchors the SHS position at each clean fix. Required by `--imuFusion`
  and only correct together with it: the fusion variance is
  `imuSigmaFloor + imuDrift·(t − lastTrustedFix)`, which asserts the position error is as old
  as the last trusted fix — but a trusted fix calibrates GAIT and does not touch position, so
  unsnapped that error accumulates from seeding and is never reset. Measured 459 m of SHS
  error while the variance claimed 5.4 m, and the filter duly followed it.

**Bounded, fusion is still net-negative on the high-availability arms** (`ca_tbl_full` cep95
276.6 → 1 499.8): a 459 m measurement labelled 5.4 m degrades a filter already at 141 m RMS.
So the guards make the SHS survivable, not yet useful.

DECISION (owner, 2026-09-08): do not fix the gait calibration now. Measure the architecture
against `--imuIdeal`, a PERFECT dead reckoner anchored at the last clean fix and advanced by
true displacement. That is a **CEILING, not a system result** — every figure produced under
it is an upper bound on what a flawless IMU could contribute here, and must be reported as a
bound. It is not error-free: the anchor is the filter's estimate and carries that fix's
error, held constant rather than compounded, which is what separates a perfect inertial
system from an oracle.

WHAT CLOSING THIS WOULD TAKE: an error model for the SHS that is actually measured rather
than asserted, so the fusion variance describes the engine's real accuracy; and a
calibration that is robust to a first bad sample — at minimum, refusing to adopt a first
estimate whole, and preferring a running median over an EMA seeded by one point.

---

# L. Definition of done — 2026-09-09

**Why this section exists.** Everything above records what is wrong. Nothing above says
what "finished" would look like, so every status conversation restarts the argument about
whether the project is 32% or 60% or done. This fixes the bar.

**Read the three bars separately. They are not stages of one thing.** A system can clear
1 and fail 3 permanently, and that is an acceptable outcome — it is what a negative result
IS.

| bar | question it answers | current |
|---|---|---|
| **B1 Engine complete** | does every specified mechanism exist and execute? | **near** |
| **B2 Spec-conformant** | does the running simulator do what `finalyearprojectcontext.docx` describes? | **partial** |
| **B3 Claim-supported** | is there evidence for the claims the thesis makes? | **no, and partly by measurement** |

**2026-09-29.**

- **B1 met.** The one qualification: L.1.2 is met only with `--relaySlots`, which is
  default off.
- **B2 partial.** L.2.3 and L.2.5 are closed; L.2.1, L.2.2 and L.2.4 are partial. An
  exploratory probe corrected the coverage diagnosis for the four starved mechanisms
  (L.2).
- **B3.** The seven claim-bearing campaigns were regenerated (B3), and C1 with the evidence
  gate off and CAL-01 were run after them. Four claims are supported, PCS and tiering are
  not, and the witness cross-check is withdrawn in the shipped default (L.3).

---

## L.1 Bar 1 — engine complete

**Done when:** every mechanism the docx names has code, that code is reachable from a
running configuration, and a negative fixture has been observed to fire for each gate
guarding it.

**Where it stands:** essentially met. 152 checks across eight suites; every docx-named
mechanism greps to code; §51 (the demo scenario) is the only fully-absent item and is not
an engine feature.

**What is left for B1**

| # | item | what is wrong | what closes it | done when |
|---|---|---|---|---|
| L.1.1 | Routing unwired | `CaTblRoutingTable` + ETX + 21 checks exist; **0 scenario call sites**. The poll set is one-hop, so there is no route to choose | Multi-hop forwarding of position-fix traffic: a node that cannot reach a gateway directly relays through one that can | A run reports a next-hop that is not the destination, and `Divergences()` is non-zero between ETX and the confidence metric. **2026-09-29: MET at `5f3ad42`**, behind `--fixRouting` (default off) — see *L.1 status* below |
| L.1.2 | Net §5 depth 2 unreachable | `CaTblComposeRelayChain` and `--maxRelayDepth` exist; **finders never relay through each other**, so `hopDepth` is always 1 | Let a finder with <3 anchor ranges range against a finder that already holds a fix this cycle, inheriting depth+1 and the relay's covariance | `hopDepth == 2` appears in a run and A2 is observed both admitting and rejecting on the budget. **2026-09-29: MET only with `--relaySlots` (`d24690c`, default off); NOT met by `b390ed6` alone** — see below |
| L.1.3 | Case B / Case C unwired | library only | Call Case B where one anchor + one peer is the geometry | Case B appears in a run's verdict counts. **2026-09-29: already met at `084a7ff` (wired at `ac5766f`); this row was stale** — see below |
| L.1.4 | Anchor tie-break unwired | `CaTblGrantCoordinator` + suite; anchors do not gossip grants | Anchor-to-anchor grant gossip on the existing low-priority class | Two anchors are observed reaching opposite verdicts on one target in a run. **2026-09-29: MET at `17ab7dd`; its evidence file is digested since `ff4f8bb`** — see below |
| L.1.5 | `CA_TBL_MOB_RECEDING` never set | the receding → eager-push branch is dead code in the scenario | Drive mobility state from the walker's range trend | The branch executes and `TRIGGERED_UPDATE` count is non-zero. **2026-09-29: already met at `084a7ff` (wired at `50a229a`); this row was stale** — see below |

**B1 is worth finishing and is cheap.** None of it requires a campaign or a decision.

### L.1 status, 2026-09-29

Work on branch `work/2026-09-27-spec-b1`, local only. Every mechanism below sits behind a
default-off flag whose off state was null-controlled against the frozen `084a7ff` reference
(`~/catbl_ref/nc.sh`: NC1 7/7 and NC2 2/2 output files byte-identical). The branch review
(2026-09-29, working files `~/catbl_review/`) re-ran every done-when invocation at the branch
head with `--gatewayEdgeServer=false` and got the implementers' outputs back byte-for-byte, 8
of 8.

- **L.1.1 — CLOSED, `5f3ad42`.** `--fixRouting` and `--fixRoutingConfidence`. The routers
  are the filtered relays (ids 2+, `--relayedRanging`); the measured tag does not route,
  because its tier changes between cycles. Done-when run: `static_2p4`, seed 7, 600 s,
  `--relayedRanging --nTags=6`, default box (`~/catbl_probe/v3/L.1.1/donewhen_etx`).
  `fix_routing_static_2p4_seed7.csv`, 1981 rows: the next hop was a relay on 1116 hops, and
  781 of those were forwarded. Divergences were 576 of 1958 selections, equal to
  `CaTblRoutingTable::Divergences()` summed over the tables, and an awk recount gives the
  same numbers. Gates G18/G18b, 12 negatives observed to fail. **Caveat, from `d24690c`:**
  these counts were measured while the relays' ranging still shared the cycle instant (M.1
  below), so they do not compare with a `--relaySlots` run. The weights α, β, γ and the slack
  are ours and uncalibrated.
- **L.1.2 — MET only under `--relaySlots` (`d24690c`), which is default off. The owner has
  not yet decided its default.** `b390ed6` wired `--relayChain` and measured the done-when
  as NOT met. In G17's regime it got 112 rows, all at depth 1, A2 pass 49 / budget 63, and
  0 fuses. The cause is the simultaneous-instant defect (M.1). With `--relaySlots`, same
  flags (static_2p4, seed 7, 600 s, `--boxHalf=200 --nTags=4 --relayedRanging --relayChain
  --maxRelayDepth=2 --relayVarBudget=24336`), `relay_chain_static_2p4_seed7.csv` has 541
  rows: 4 fuse rows, 40 tag-leg rows at `hopDepth` 2, and A2 at depth 2 passing 19 and
  refusing 21 on the budget. Seeds 11 and 13 pass G17b too, with 57 and 2 fuses. G17b has
  been green since `d24690c`. `hopWeight` stays 0. The earlier probe outputs
  `~/catbl_probe/v3/L.1.2/{on_*,sw_*,sx_*,sy_*,sz_*}` came from a defective draft that set
  depth on admission rather than on a fused step, and **must not be cited**.
  *2026-09-30:* `--relaySlots` became the default in relayed runs (M.1). G17's flags as
  written now give the 541 rows above, and G17b reads G17's run.
- **L.1.3 — CLOSED before this week; the row was stale.** Case A reached the fix path at
  `c94507b`, Case B at `ac5766f`, and the census became a partition at `0031a5b` (A.7).
  Probe of 2026-09-28, EXPLORATORY (unregistered, frozen `084a7ff` binary). Invocation
  `--arms=ca_tbl_full --seed=7 --duration=1200 --sparseCaseA=true`; field: stdout
  `sect 7 CASES`; census complete, 480 of 480 cycles:
  - `--nGateways=3 --boxHalf=3000 --nFinders=4`: D 65, A 7, **B 16**, C 199.
  - `--gwGrid=2 --boxHalf=5000 --nFinders=4`: D 54, A 1, **B 11**, C 268.
  - `--nGateways=3 --boxHalf=2000 --nFinders=0`: D 39, **A 64**, B 0, C 318.

  `ac5766f`'s message gave B = 8 and 13; those were counted before the census fix. B is also
  18, 29 and 26 at seeds 7, 11 and 13 in the grid-2 5 km regime with four finders (1800 s).
  Output directories `~/catbl_probe/v3/a_case*`.
- **L.1.4 — CLOSED, `17ab7dd`; evidence digested since `ff4f8bb`.** `--anchorGrantGossipS`
  (default 0). Done-when run: NC2's flags plus `--anchorGrantGossipS=5 --vizEvents=true`,
  `ca_tbl_full`, seed 7, 1800 s. `grant_verdicts_ca_tbl_full_seed7.csv` has 22 rows: request
  OK 13, SELF_REPEAT 2, gossip WIN 4, DEFER 3. There are two mutual opposite-verdict pairs on
  target 1: 104 WIN / 103 DEFER, and 105 WIN / 104 DEFER. An awk recount equals the stdout
  counters. It reproduces byte-identically from a clean clone (`source 17ab7dd dirty 0`,
  `~/catbl_probe/v3/L.1.4/verify_clean`). Gate G16 has 7 negatives. `ff4f8bb` adds
  `grant_verdicts_*.csv` to the `run_id.txt` digest; before it, a tampered verdict passed
  `sha256sum -c`. Limits:
  - gateway 101 received no gossip;
  - one double grant stood (105 from 485 s, 102 from 490 s);
  - there is no revoke frame;
  - one seed, one deployment.
- **L.1.5 — CLOSED before this week; the row was stale.** `--mobilityFromRange`
  (`50a229a`). Probe on `084a7ff`, EXPLORATORY. Invocation `--arms=ca_tbl_full --seed=7
  --duration=1200 --mobilityFromRange=true --nTags=3 --vizEvents=true`. Stdout reads
  `sect 11.11 MOBILITY: stationary 100, approaching 177, receding 168`: 445 of 480 cycles,
  and the 35 cycles with no range are unclassified. `events_ca_tbl_full_seed7.csv` has 44
  `TRIGGERED_UPDATE` frames originated by node 1 (748 rows, including 174 relayed copies).
  The only sender of that message is the RECEDING branch of `ca-tbl-mac.cc`. The same run
  with `--mobilityFromRange=false` gives 0. With `--nTags=1` it gives 49, so `50a229a`'s
  statement that peer tags are needed no longer holds at `084a7ff`. No counter reports this
  message, and the scenario comment saying the receding branch never runs is now false (M.9).

**B1, 2026-09-29: met.** One qualification: L.1.2's done-when needs `--relaySlots`, which is
off by default until the owner decides.

> **2026-09-30:** the owner decided (M.1). `--relaySlots` is on by default in relayed runs,
> so L.1.2's done-when holds with G17's flags as written. `--relayChain` and
> `--maxRelayDepth=2` are still opt-in.

---

## L.2 Bar 2 — spec-conformant

**Done when:** for each docx section, the *running simulator* does what the section
describes, or the divergence is recorded in `MASTER_PLAN.md` §2.1 with a reason.

**The honest obstacle, and it is one fact rather than five.** Four mechanisms are correct,
reachable and have **nothing to act on**:

| mechanism | population | why |
|---|---|---|
| Covariance Intersection | 0 firings | equal-sequence entries never arrive; dedup drops the duplicate |
| Case A | ~8 attempts / 480 cycles | the tier-1 floor solves first |
| Mahalanobis integrity check | 0 eligible cycles | it runs on all-LOS cycles; there are none |
| Routing | no route to select | poll set is one-hop |

**All four are the same fact: tier 1 blankets the box.** `runFloor` is true on 99.9% of
cycles, `static_868` records zero no-fix cycles, and every mechanism built to handle
scarcity never encounters any.

**This is the single highest-value thing left in the project**, because it is what stands
between "the mechanism exists" and "the mechanism does something". It is also cheap to
test and expensive to ignore.

*What closes it:* a deployment where tier 1 does **not** cover — a larger box, a lower
tier-1 power, or an arm with `--floorOnDemand`. `TECH_DEBT` K.3 records that the floor is
the single largest energy lever in the codebase and that ~96% of every arm's cycles carry
an 868 transmission regardless of active tier. A sweep over that is one afternoon.

*Done when:* each of the four reports a non-trivial population in at least one registered
configuration, **or** the register states that it cannot and why.

**2026-09-29: the coverage probe (EXPLORATORY) corrects this diagnosis.** It was about 40
runs, unregistered, all on the frozen `084a7ff` binary (`~/catbl_ref`). Invocation
`--arms=ca_tbl_full,static_868 --sparseCaseA=true --tableFuseCI=true`, 1800 s (720 cycles),
mostly seed 7, a few at seeds 11 and 13. Outputs are in `~/catbl_probe/v3/{s_*,f_*}` and the
per-run populations in `~/catbl_probe/v3/*_pops.jsonl`. The sidecars read `source unknown`,
because the frozen binary runs outside a git tree and `run_id.txt` records the working
directory's HEAD (M.3); the runs are identified by the binary. This re-diagnoses the four
mechanisms. It does not measure an effect, and no result may be quoted from it.

**"All four are the same fact" is wrong for two of the four.** Counts are for `ca_tbl_full`,
per 720-cycle run:

| mechanism | what the probe shows | diagnosis |
|---|---|---|
| Case A / B | Default box: A 7 (9 attempts), B 0. Where tier 1 does not cover, A rises to 103 (`--nGateways=3 --boxHalf=2000`), 60 (`=3000`) and 48 (`--boxHalf=3000`). B is 10–29 with four finders in the `--nGateways=3 --boxHalf=3000` and grid-2 5 km boxes, and 0–1 elsewhere | **Coverage.** Tier-1 blanketing explains Case A and Case B, and a sparse regime produces both |
| Mahalanobis integrity check | Eligible cycles (`mahalanobis != 0 && nNlos == 0`): 0–9 in every regime under the default `--nlosSource=legacy`, sparse or dense, with or without finders. In the six runs with `--nlosSource=propagation`: 182–420 eligible, 102–288 suspects | **Structural, not coverage.** The legacy tag marks ~75 % of links NLOS, so an all-LOS fix cycle almost never occurs. The propagation source changes that |
| Covariance Intersection | With four finders, every regime from the default box to grid-2 at 5 km has 107–318 table-entry arrivals per run, each merged. Equal-sequence (CI-eligible) arrivals: 0 in 11 of 13 finder runs, 8 and 1 in the other two. With no finders: 0 arrivals | **Not coverage.** Entries arrive whatever tier 1 does. A second copy of the same sequence number almost never does. *Inferred, not counted:* an entry reaches a holder only as its subject's unicast answer to that holder's own digest (`f017da4`), so a second route rarely carries it |
| Routing | Wired since `5f3ad42` (L.1.1): 1116 relay next hops in its done-when run | A population exists under `--fixRouting` |

`runFloor` (a hybrid arm whose active tier is not 868) is true on 600 of 720 cycles at
defaults, 718 of 720 with four finders, and 25 of 720 in grid-2 at 5 km. The 99.9 % quoted
above is the finder regime, not the default. What remains for the done-when is a
*registered* configuration for each mechanism. CAL-01's `arc` regime (44 % of cycles
without a fix, `results/cal01_loocv_20260928`) is the first registered campaign in which
tier 1 does not blanket.

**Remaining B2 divergences**

| # | item | what is wrong | what closes it | done when |
|---|---|---|---|---|
| L.2.1 | Tier-1 observable | Spec says TDoA (Chan/Foy). Code does RSSI inversion. The energy model bills the **TDoA shape** — one broadcast, anchors timestamp — so the system pays for TDoA and localises with RSSI | Either build the timing layer + hyperbolic solver (needs GPS-PPS sync, absent, and circularly justified as "not needed, because there is no TDoA"), **or** re-bill as RSSI and amend ch09 §9.3 | Billing and observable agree, and the DIVERGENT row names which one moved. `--tier1ChargeReplies` already measures the gap: tier-1 energy 13.59 → 25.86 J. **2026-09-29: the observable moved, behind `--tier1Tdoa` (default off), `7377ed0`; the default is still RSSI** — see *L.2 status* below |
| L.2.2 | NLOS determination | Spec gives a CIR leading-edge/peak ratio. Code uses a probabilistic propagation state. **No CIR exists, so no classifier can** | Synthesise a CIR from the channel state and run the leading-edge test on it | The classifier produces a confusion matrix against the modelled truth. **State the circularity**: it cannot discover NLOS the channel model did not create. **2026-09-29: PARTIAL at `86e43f2`. The 868 MHz and 2.4 GHz matrices fill; the UWB CIR matrix cannot, under the channel model** — see below |
| L.2.3 | Estimator location | Spec puts the EKF on the gateway; code ran it on the tag. `--gatewayEdgeServer` exists (32–42% energy saving, accuracy byte-identical) and was **off by default** until 2026-09-29 | Default it true after its own reference regeneration | **CLOSED 2026-09-29 (`db2ac2e`) — the default is now true**, and MASTER_PLAN §2.1's CONTRADICTION row is PARTIAL, with the reason stated in the row. Evidence at the flipping commit, all on one binary: defaults against `--gatewayEdgeServer=false` differ ONLY in totalJ, accuracyPerJoule, the 868 and 2.4 GHz `j_`, `rx_`, `idle_` columns and the trace's `cumJ`, in four configurations (seed 7 × 3600 s all arms traced; the NC2 searcher regime; seeds 11–13 × 900 s; NC2 with `--uwbArbitration`); `static_uwb` is byte-identical, since it never fixes. `=false` reproduces the 084a7ff frozen reference byte-for-byte (NC1 7/7, NC2 2/2). A new frozen reference at the flipping commit, ~/catbl_ref_edge, serves later null controls. Gates that replay the pre-change configuration now pin `=false` (G6's comparison run, G19's replies-billed run), and G21 (`scripts/edge_default_gate.py`) re-asks the energy-only question on every suite run, with negative fixtures in `scripts/edge_default_gate_selftest.sh`. **Recorded, not fixed:** getting a tier-2 or tier-3 range from the exchange that measured it to the gateway's estimator is not billed. On 2.4 GHz the node closes the two-way arithmetic, so the range would have to be sent up; on UWB the final message leaves it with the responder, which may be a finder. This flatters the edge setting on tiers 2 and 3 only, where it already costs 0.2% more |
| L.2.4 | Multi-hop localisation | Flood forwarding exists; the poll set is strictly one-hop and relayed ranging is capped at depth 1 | L.1.2, then raise the cap | `hopCount` takes more than two values. **2026-09-29: PARTIAL. Met in the relay-chain log under `--relaySlots` (`d24690c`); not met where PCS reads it; the cap still defaults to 1** — see below |
| L.2.5 | Proxy staleness | *As recorded 2026-09-09:* "the proxy answers only inside 120 s and at this deployment entries are normally older, so it refuses (7 refusals / 0 answers at the spec bound)" — from an unrecorded invocation that queried a **peer**. **Measured 2026-09-29, and true of a peer, false of the casualty** (registered `report/PREREG_L25_PROXY_AGE.md`, runs at `b16531f` dirty 0, `results/l25_proxy_age_20260929`, seeds 7/11/13, the age of every entry a proxy held when a query arrived). Casualty, arc searcher regime: 458 checks of 82 queries, 265 held, age p50 11.5 s, p90 28.6 s, max 68.1 s, **265/265 inside 120 s**. Casualty, grid-2 5 km sparse regime: 42 checks of 15 queries, 39 held, p50 17.2 s, p90 49.6 s, **37/39 inside**. A peer: p50 493 s (21/130 inside) and 385 s (5/20) — an entry reaches a holder only as its subject's answer to that holder's own digest, and in the seed-7 searcher run the peer heard 13 finder digests to the casualty's 305 | Nothing, for the casualty. For a node nobody polls the lever is dissemination, not the bound; `--digestSummary`'s third-party pushes are the existing candidate and were **not** measured here | **CLOSED 2026-09-29 (`b16531f` registered, `f017da4` measured) — justified by measurement.** The spec's 120 s stays the default of `--queryStalenessBoundS`, whose help text now carries these numbers: it refuses none of the casualty's held entries in the searcher regime and 2 of 39 in the sparse one, and what it refuses is worth refusing — an estimate held 120 s is 143 m from a casualty walking 1.2 m/s, against 4.5 m fresh |

**Found while closing L.2.5, recorded and not fixed.** Fixing either changes what runs
produce, so each is a change of its own, with its own null control:

- **The C3 QueryDriver asks only 868 radios.** Its loop (`scratch/ca_tbl_causal_sim.cc`,
  the `identityQueryPeriodS > 0` block) binds every tier's driver to the *first* ANCHOR MAC
  in `macs`, with no tier test. Under the tri-band topology that is gateway 101's 868 MAC,
  so all three drivers transmit on the 868 channel and only 868 radios hear a query; a
  "tier 1" or "tier 2" query is an 868 frame evaluated with the 2.4 GHz or UWB link model,
  and a UWB-labelled one is timed as a UWB frame. Every identity-query and proxy count to
  date carries this. It does not move L.2.5: the only
  tables holding a casualty entry are the finders' 868 tables, which are the ones asked.
  - *2026-10-01, NW-3:* `--queryTierBinding=per-tier` binds each driver to its tier's
    radio (gate G32).
  - More precisely, what the old binding did: G32 decomposes the bound MAC's QUERY
    airtime exactly. The "2.4 GHz" queries were billed at 868 MHz's time on air, and the
    UWB-labelled ones at the UWB frame time, all on the 868 MHz radio.
  - The default is unchanged, so this entry stands for every result so far.
- **The casualty's entry is one cycle older than its stamp.** `PublishSelfEntry(policy.EstX
  ...)` runs before `policy.Step` in the per-cycle loop, so the entry stamped `t` carries
  the estimate of `t − dt`: 264 of 265 held entries in `searcher_t1` and 39 of 39 in
  `sparse_t1` equal the trace estimate of the cycle before their timestamp. Every entry age
  in the project is understated by 2.5 s.
  - *2026-10-18, `--publishAfterStep` (G156), default off:* the entry is re-published after `Step` at the same
    stamp. G150: flag off, 927/927 held entries carry the previous cycle's estimate; on, 927/927 the same cycle's.
    Default unchanged; whether the preset takes it is the owner's.

### L.2 status, 2026-09-29

- **L.2.1 — PARTIAL, `7377ed0`.** Flags: `--tier1Tdoa` (default false) and
  `--tdoaPpsSigmaNs` (default 20 ns, from the u-blox M8T timing data sheet). Surveyed
  gateways stamp the node's tier-1 broadcast. Four or more gateways are solved by Chan–Ho
  seeding Foy; exactly three by a closed form that keeps every root.
  - *Done-when run:* defaults plus `--tier1Tdoa`, all arms, seed 7, 3600 s
    (`~/catbl_probe/v3/TDOA/dw2_on`). `static_868` gives 1433 rows, OK on 1428 (99.7 %),
    all fused, equal to the policy's own count; `ca_tbl_full` gives 1172 rows, 1166 fused.
    An awk recount is equal on every arm.
  - *Billing and observable agree with the flag on:* 8880 stamps on 8880 billed replies, and
    0 stamps beyond a billed reply. Under the gateway-estimator default (`db2ac2e`) the
    stamps ride the backhaul: 355 downlinks on 355 OK solves.
  - *Why not closed.* The default observable is still RSSI inversion. Making TDoA the default
    changes the tier-1 observable and, per J.2, invalidates every tier-1 result. That is a
    planned campaign (owner decision pending), not a flag flip. The accuracy the model gives
    (`static_868` rmse 167 → 11 m, seed 7) rests on a Cramér–Rao bound with no threshold
    effect and is not a result. J.2 item 4, re-deriving tier-1 σ, is not done.
- **L.2.2 — PARTIAL, `86e43f2`.** Flags: `--nlosClassifier`, `--pcsNlosClassifier` and
  `--nlosScoreThreshold` (0.5, ours).
  - *Every cell non-trivial on 868 MHz.* Searcher regime (NC2's flags, 1800 s),
    `ca_tbl_full`: tp 19, fp 358, fn 177, tn 4474. Defaults at 900 s: 9 / 91 / 147 / 1848.
    On 2.4 GHz (`static_2p4`, searcher regime): 3 / 67 / 6 / 2470. An awk recount from the
    raw rows is equal.
  - **The UWB CIR half cannot fill its TP and FN cells in any regime tried (M.2).** The
    circularity is stated in the source: the classifier can only rediscover the NLOS the
    channel model created.
    *2026-09-30:* still true with the registered IEEE 802.15.4a model (`--uwbNlosModel`,
    `57225b8`). Its NLOS frames are almost all lost, and the few decoded ones are too weak
    to score (`report/UWB_NLOS_RESULTS.md`).
  - The 868 detector barely separates LOS from NLOS (mean score 0.089 against 0.109). CAL-01
    then measured the live PCS term at |ρ| ≤ 0.06.
- **L.2.3 — CLOSED, `db2ac2e`** (row above). The branch review re-ran the null control at
  `db2ac2e` with `--gatewayEdgeServer=false`, plus 11 further configurations against the
  frozen `084a7ff` binary, and every one was byte-identical. `ff4f8bb` is null-controlled at
  defaults against the new frozen reference `~/catbl_ref_edge`. Every results directory in
  the tree, `results/regen27_*` included, was produced with the estimator on the node; to
  replay one, add `--gatewayEdgeServer=false`. An open question the review raised about
  which radio the downlink is billed on is M.10 (a DECISION since 2026-09-30).
  - *2026-10-02, SY-1:* `--edgeUplinkRanges` bills the uplink the row above records as
    unbilled: one frame on the tier that ranged, 9 header bytes plus 6 per answered anchor
    (OURS). Gate G35: only energy moves, only on tiers 2 and 3, at one TX power per radio
    (2.4 GHz: 0.0792 J per second of airtime on every arm that moved). On UWB the frame
    goes from the node too. The spec's TWR is Poucet's START/ACK/DATA_REPLY, which leaves
    the range at the initiator, so "the final message leaves it with the responder" above
    describes a different exchange. The UWB branch is not exercised today, because no
    regime returns a UWB range to the node (DC-6). The default is unchanged, so the edge
    figures above still describe an unbilled uplink.
  *Decided 2026-09-30:* the downlink is billed on the fix's tier by default
  (`--edgeDownlinkTier`). To replay an edge-server run from before that date, add
  `--edgeDownlinkTier=active`.
- **L.2.4 — PARTIAL.** `hopDepth` takes 1 and 2 on relayed legs, beside the direct anchors'
  0, in `relay_chain_*.csv` under `--relayChain --relaySlots --maxRelayDepth=2` (`d24690c`).
  So the done-when holds in the relay-chain log. It does not hold where PCS reads a hop
  count: the measured tag's `Step()` receives `hopCount` as the literal 0
  (`scratch/ca_tbl_causal_sim.cc:8009` at `ff4f8bb`; CAL-01 cites `:7874` at `c019c0a`).
  `hopWeight` stays 0, and `--maxRelayDepth` still defaults to 1, so "raise the cap" is not
  done at defaults.
- **L.2.5 — CLOSED, `b16531f` (registration and the age record) and `f017da4` (result)**
  (row above).

---

## L.3 Bar 3 — claim-supported

**Done when:** every claim in the thesis has evidence that survives its own registered
control, or is withdrawn.

**This bar is partly unreachable, and that is a finding rather than a failure.**

| claim | status | what would change it |
|---|---|---|
| Confidence-awareness (PCS) earns its place | **measured negative.** Every form loses the monotone control, whole 95% CI below zero. In the sparse regime ρ turns **positive**. **→ 2026-09-29: NOT SUPPORTED on the regenerated tree (B3 C2), and CAL-01 finds that no calibration rescues it** — see *L.3 status* | Give the hop and NLOS terms real inputs (both currently dead), then re-run the control. K.8 gives the order and warns a refit alone cannot fix it |
| Tiering beats single-band | **not supported.** Statistically indistinguishable from `static_868`; `fixed_threshold` ties or wins. **→ 2026-09-29: still NOT SUPPORTED (B3 C4). The three small-box DOMINATES verdicts are a billing effect** — see below | A regime where tier 1 does not cover — the same fix as L.2 |
| The architecture beats published estimators | **supported.** K10: 2 016 m vs MLAT 20 831 m, 20+/0−, p ≤ 0.0004. **→ 2026-09-29: REPRODUCES on the corrected environment (B3 C3)** | Re-run on the corrected environment (K.2) before quoting. *Done, B3 C3* |
| The integrity check earns its place | **supported, narrowly.** 8/8 energy, 7/8 accuracy, both CIs excluding zero — but corroboration alone; the IMU witness contributes ~nothing. **→ 2026-09-29: WITHDRAWN in the shipped default (B3 C1, no population). With the evidence gate off, the witness lowers energy on 20/20 seeds, but it acts as a near-blanket veto and no detection claim follows (C1_NOGATE)** — see below | Re-run post-K.2; calibrate the corroboration constants (k=3, σ=30 m, floor 0.5 — all ours, uncited) |
| Hop-aware provenance | **no population.** `hopWeight = 0`, depth capped at 1. **→ 2026-09-29: still no population for the claim. Depth 2 is now reachable in the relay chain, but PCS's hop input is a literal 0** — see below | L.1.2 then a registered PCS campaign |
| *(row added 2026-09-29)* The mesh carries availability | **supported (B3 C5).** `fixCycles / steps` 0.041 < 0.319 < 0.647 (WAN only < sparse < WAN + mesh); WAN + mesh minus WAN only is positive on 20/20 seeds, p = 1.9×10⁻⁶. The availability belongs to the mesh, not to tiering | — |
| *(row added 2026-09-29)* Estimation at the gateway saves node energy | **supported (B3 C6); the default since `db2ac2e`.** totalJ is 42.5 %, 32.9 % and 32.9 % lower on `static_868`, `fixed_threshold` and `ca_tbl_full`, 20/20 seeds each, with accuracy byte-identical on 20/20. It is a tier-1 mechanism: `static_2p4` costs 0.2 % more on 20/20 | Bill the delivery of a tier-2 or tier-3 range to the gateway (L.2.3). *2026-09-30:* the downlink-tier DECISION (M.10) would move the two hybrid figures, not `static_868`'s. *Decided the same day:* the downlink is billed on the fix's tier by default. The two hybrid figures describe `--edgeDownlinkTier=active` and have not been re-measured |
| *(row added 2026-09-29)* An ideal IMU collapses the error tail | **supported as a CEILING, never as a system result (B3 C7).** cep95 median: `static_uwb` 8 413 → 17 m, `static_2p4` 27 151 → 537 m, both 20+/0−. `ca_tbl_full` 11+/9−, not significant | A measured SHS error model (K.9) |

**Before any of these can be re-stated, two things must happen and they are not optional:**

1. **I.6 + K.2 — regenerate the evidence tree.** Most of the 98 results directories
   predate the topology correction, and *all* of them predate the environment-split
   default change. `TECH_DEBT` K.2: *"no result in the tree reproduces under it."*
   Order: the integrity result first (its sign could move), then the PCS forms, then the
   rest. **Compute, not design.**
2. **1.1 — the unseeded sampler.** Any change in transmission count displaces every
   link's draws, so cross-binary magnitude comparisons are inadmissible. Either assign
   streams and regenerate everything, or state the limit on every cross-binary number.

### L.3 status, 2026-09-29

**The two prerequisites.**

1. *Regenerated for the seven claim-bearing campaigns.* B3 (`report/PREREG_B3_REGEN.md`,
   registered at `7b17bd6` before any cell ran) produced 125 cells, all
   `source 7b17bd6 dirty 0`. The engine is `084a7ff`'s, byte-identical, and the cells are in
   `results/regen27_*`. Read-out: `report/B3_REGEN_RESULTS.md`. The rest of the results tree
   still predates the correction.
2. *The sampler decision is taken, for B3 and after it.* `LoRaDistributionSampler` stays
   unseeded (`report/PREREG_B3_REGEN.md` §1). Every regenerated number stands on its own
   paired control inside one binary. Cross-binary magnitudes are inadmissible; byte
   identity is admissible, because it is a control-flow fact.

**Scope of every verdict below.** B3's engine is `084a7ff`'s, and C1_NOGATE ran on the same
binary. This branch has since added the NLOS term, tier-1 TDoA and the relay changes, all
default off and null-controlled. It has also moved the estimator to the gateways by default
(`db2ac2e`), and at defaults that move changes energy columns only. So the accuracy verdicts
carry over to the current default, and every **energy** figure describes
`--gatewayEdgeServer=false`.

- **PCS — NOT SUPPORTED.**
  - *B3 C2* (`results/regen27_pcs_forms`, 20 seeds × 3600 s):
    - The monotone-control negative reproduces in 6 of 8 form × arm cells, each CI wholly
      below zero (legacy/`ca_tbl_full` −0.2349 [−0.2819, −0.1846]; weighted/`no_integrity`
      −0.0984).
    - It is undefined for `gated`, whose PCS is 0.0 on 20 752 of 20 755 and 20 765 of 20 768
      fix cycles. The analyser prints "indistinguishable" for that NaN (M.8).
    - The D-1 repair reverses (SIGN FLIPS): `gated` is worse than `legacy` on cep50 by
      +12.96 m, 15+/5−, p = 0.041.
    - "`gated` is cheaper" is withdrawn: 18 of 20 seeds are byte-identical.
    - The repaired forms saturate *low*. With `traceSigma` at 7.8×10⁴–1.2×10⁵ m², term 1 is
      about 10⁻⁴, so under each of them `ca_tbl_no_integrity` is byte-identical to
      `fixed_threshold` on 19 of 20 seeds.
    - The sparse-regime positive ρ did not appear at `boxHalf=2000`.
  - *CAL-01* (`report/CAL01_LOOCV_RESULTS.md`, `results/cal01_loocv_20260928`, registered at
    `c019c0a` before any cell ran, 60 runs `dirty 0`): **CALIBRATION DOES NOT RESCUE PCS**,
    the outcome prediction P1 named.
    - Leave-one-seed-out against ρ(−traceSigma, error), 98.33 % intervals: A =
      −0.0016 [−0.0066, +0.0030] (default), +0.0045 [−0.0129, +0.0217] (arc, 44 % of cycles
      without a fix) and −0.0011 [−0.0044, +0.0001] (searcher). All three are
      indistinguishable.
    - The calibrated weights are (3, 0, 0) to rounding, and rank agreement with the trace is
      0.984, 0.963 and 0.9997.
    - The live NLOS term ranks error at |ρ| ≤ 0.06.
    - The hand-set (2, 0.5, 0.5) loses by −0.47, −0.30 and −0.21.
    - All five predictions held, and the default weights in code are unchanged.

  The contribution claim, that PCS carries information about error beyond the trace it is
  computed from, is not supported by any linear calibration of its terms. Withdrawing the
  novelty claim is the owner's decision (`report/CAL01_LOOCV_RESULTS.md` §5). What could
  still change the conclusion: a nonlinear form; a hop count that actually reaches the
  measured tag's PCS; or an NLOS detector whose score carries information the channel
  model's own state does not hand it.
- **Tiering beats single-band — NOT SUPPORTED.** *B3 C4* (`results/regen27_k1`, 11 cells ×
  20 seeds).
  - P4.1 ("`ca_tbl_full` dominates `static_868` in no cell") is **FALSIFIED in 3 of 11**:
    `k1a_box750`, `_box1000` and `_box1500` give DOMINATES (energy 20+/0− in each; rmse
    18+/2−, 11+/9−, 13+/7−). P4.2 (`static_2p4` dominates `ca_tbl_full`) reproduces in
    11/11.
  - **The three DOMINATES verdicts are a billing effect, not evidence that escalating to a
    precision tier pays.** Tier-1 replies are billed, so a tier-1 cycle costs 18.5–24.0 mJ
    against 5.5–8.6 mJ for a tier-2 cycle. With floor-on-demand, the 78–88 % of cycles
    spent on 2.4 GHz replace tier-1 time: escalating *leaves* the dearer tier.
  - Against `fixed_threshold`, `ca_tbl_full` dominates at `k1a_box750` and `k1a_box1000`,
    is incomparable at `k1a_box1500`, and is dominated in the other eight cells.
  - C3's P3.2 agrees: `ca_tbl_full` is indistinguishable from `static_868` in every moving
    cell.
  - The billing that produces the three cells is the node-side reply bill, which the
    gateway-estimator default removes. Those cells have not been re-run under it.
- **Beats published estimators — SUPPORTED.** *B3 C3* (`results/regen27_k10`): P3.1
  reproduces in all three moving cells. cep95 medians: 6 665 vs MLAT 13 762 m (19+/1−),
  6 759 vs 38 599 m (18+/2−), and **2 016 vs 20 831 m (20+/0−, p = 1.9×10⁻⁶)**. It is a
  filter beating a memoryless solver, and not tiering: `ca_tbl_full` escalates 0 times on
  20/20 seeds in `wanonly_move`, and P3.2 holds.
- **The integrity check — WITHDRAWN in the shipped default.** Three mechanisms are kept
  distinct (`RULES.md` §2):
  - *The witness cross-check* (`--imuCrossCheck`, `--corroborationCheck`; the policy block
    commented SWITCHING-POINT INTEGRITY), which is what this row's original 8/8 measured.
    - B3 C1 (`results/regen27_integrity`): **NO POPULATION → withdrawn.** Off and on rows
      are byte-identical on 8/8 seeds, although the IMU witness refused 203–232 escalations
      per seed. The inferred cause is that the evidence gate, default true since `7ec0d91`,
      absorbs every refusal.
    - C1 with the evidence gate off (`report/C1_NOGATE_RESULTS.md`,
      `results/regen27_integrity_nogate`, registered at `ddae10f`, 20 seeds × 600 s):
      energy **REPRODUCES**, ΔtotalJ −104.86 J, CI [−107.97, −101.12], 20−/0+,
      p = 1.9×10⁻⁶. Accuracy is **NOT SHOWN WORSE**, ΔrmseM −0.66 m, CI [−9.62, +11.24];
      four seeds are worse by 10–89 m.
    - The IMU witness refused on 204–235 of 240 cycles (85–98 %), against a step-and-heading
      engine 287–4 070 m from truth. It is a near-blanket veto on escalating into UWB, where
      the neighbour table held under 0.1 entries per cycle. **No integrity, trust or
      detection claim follows.**
    - The corroboration witness has never refused, in 28 runs: its effect is unmeasured, not
      zero.
  - *The Mahalanobis Switching-Point Integrity Check*: not re-tested by B3. Claim 9 remains as
    recorded, pre-correction and provisional. Its eligible population under the default
    NLOS source is structurally near-empty (L.2, exploratory probe).
  - *The evidence gate*: its K3 result was not in B3's scope.
- **Hop-aware provenance — still no population for the claim.** Depth 2 is reachable in the
  relay chain only under `--relayChain --relaySlots --maxRelayDepth=2` (L.1.2). The measured
  tag's `Step()` receives `hopCount` as a literal 0, and `hopWeight` stays 0 (`RULES.md` §2).
- **Mesh availability, gateway estimation, IMU ceiling — SUPPORTED**, as in the three added
  rows (B3 C5 over C3's cells; C6 in `results/regen27_edge`; C7 in `results/regen27_imu` and
  C3's `wanmesh_move`). The IMU figure is a ceiling and is never quoted as a system result.

---

## L.4 When the system is truly done

**B1 done:** L.1.1–L.1.5 wired, each observed to execute. *Estimate: 1–2 days.*

**B2 done:** the coverage question settled (a regime where tier 1 does not blanket), plus
L.2.1–L.2.5 resolved or recorded. *Estimate: 3–5 days, one of which is compute.*

**B3 done:** the tree regenerated on the corrected environment, the sampler decision made,
and every claim either re-established or withdrawn in the corrections register.
*Estimate: 1–2 weeks, mostly compute and writing.*

**And the honest end state.** B3 will most likely conclude with **PCS and tiering
withdrawn** and the architecture's value resting on the mesh, the filter, the integrity
check and the measurement apparatus. That is a complete and defensible project. It is not
the project the novelty claims describe, and the gap between those two is the thing to
decide deliberately rather than discover at a viva.

> **2026-09-29.** B3 and CAL-01 ended where this paragraph predicted for PCS and tiering:
> neither is supported on the regenerated tree (L.3 status). Four things survive
> regeneration:
>
> - the mesh (C5);
> - the filter against snapshot estimators (C3);
> - the gateway estimator's tier-1 energy saving (C6);
> - the IMU ceiling, as a bound (C7).
>
> The integrity check **did not** survive in the shipped configuration. The witness
> cross-check adds nothing with the evidence gate on, and the Mahalanobis check has almost
> no eligible population under the default NLOS source. Whether to withdraw the PCS and
> tiering novelty claims is the owner's decision. The claim-by-claim evidence for it is in
> `CA-TBL_Technical_Report_SelfContained.md` §0.

**The system is done when the register is empty or every remaining entry is a stated
decision.** Not when the gates are green — G11 is red on purpose and closing it by tuning
would destroy the only instrument that has ever caught a defect of its class.

---

# M. Found 2026-09-27 – 2026-09-29, recorded

Found while building Bar 1 and Bar 2 and regenerating Bar 3 on
`work/2026-09-27-spec-b1`. Each item says whether it is fixed, and where. Items that need
an owner decision are marked **DECISION**.

### M.1 Relays ranged at the cycle's one instant, and collided — fixed behind a flag; DECIDED 2026-09-30: on by default in relayed runs

Every exchange a cycle made by calling an engine directly carried the cycle's one `now`:
each relay's anchor polls, every relay-to-relay exchange, and the measured tag's own
exchange. The engines' interference registry decides overlap on time and transmitter id
alone, at the interferer's own link power, so those exchanges collided with each other.
Measured at `86e43f2`, with only `--relayedRanging` on (`static_2p4`, 300 s,
`--boxHalf=200`, four tags, seeds 7/11/13): the measured tag's 3+-anchor cycles fell from
107/112/106 of 120 to 2/0/11, and under `--relayChain` no relay-to-relay exchange ever
delivered. That is why `b390ed6` could not meet L.1.2.

**Fixed behind `--relaySlots` (`d24690c`), default off.** With it, the same runs give
103/104/107 and G17b is green. **Every `--relayedRanging` figure recorded before it was
measured under the collision:** `MASTER_PLAN.md`'s C5 row, `b390ed6`'s sweep and
`5f3ad42`'s routing counts. They do not compare with a `--relaySlots` run (§3.1). No
`results/` sidecar uses `--relayedRanging=true`, so no tracked result moves.

**DECISION:** whether `--relaySlots` becomes the default for `--relayedRanging` runs. It
moves every relayed result.

**DECIDED 2026-09-30 (owner: "fix them all"): the relays' round is the default in every
relayed run.** The flag is now `--relaySlots=auto|true|false`, default `auto`. `auto` is on
exactly when `--relayedRanging=true` and `--nTags >= 2`, and off in every other run, where
nothing is constructed. `true` without a relay is still refused. A round that does not fit
inside `--dt` is refused under `auto` as under `true`: at the 2.5 s default that is
`--nTags >= 9` under `--relayChain`, or `>= 51` without it. `--relaySlots=false` keeps the
old behaviour. Checked at the change against `7a36b63` (the commit before it), frozen at
`~/catbl_prev_relayslots`:

- *Plain defaults move nothing.* NC1 and NC2 against `~/catbl_ref_edge` (`db2ac2e`) are
  byte-identical: 7/7 and 2/2 files, stderr identical, stdout identical but for the outdir.
  The same holds with `--relaySlots=false` and with `--relaySlots=auto` appended.
- *The old value reproduces the old commit.* `--relaySlots=false` against `7a36b63` with no
  flag is byte-identical in 13 configurations: every output file, stdout and stderr. The
  configurations are the regime above at seeds 7/11/13 with and without `--relayedRanging`;
  868 MHz relays (`--relayTier=0`); G17's, G18's and G18b's flags; a UWB-relay chain with
  finders; and NC1's and NC2's flags with `--relayedRanging --nTags=3`.
- *The default is the round.* The default and `--relaySlots=true` write identical files in
  every relayed configuration. They differ only in a stderr NOTE that the default engaged.
- *What moves at the default in a relayed run* is everything downstream of the relays'
  exchanges, in every relayed file. These are populations, one seed each, and not effects.
  Engine evaluations differ between the two settings (`directCalls`), so no magnitude
  compares across them (rule 8).
  - The regime above: the measured tag's 3+-anchor cycles go from 2/0/11 to 103/104/107 of
    120 (107/112/106 without relayed ranging). Relay 3 now holds a fix at seeds 7 and 11.
  - G17's flags: relay-to-relay exchanges go from 0 to 7, fuses from 0 to 4, and depth-2
    decisions from 0 to 40. `relay_chain_*.csv` goes from 112 rows to 541.
  - NC2's flags with relays: `fixCycles` go from 665 to 713 of 720.
  - NC1's flags with relays: `ca_tbl_full`'s `fixCycles` go from 291 to 303 of 360.
  - G18's flags: the measured tag's fix cycles go from 0 to 6 of 240.
- *Gates.* G17 and G17b no longer name the flag, so they run at the default, and G17b reads
  G17's run. G18 and G18b pass a new `--require-round`, so that the log must show the round.
  Their self-tests hold the old value red: N14 in each is the gate's own run with
  `--relaySlots=false`. No other gate runs relayed ranging.
- *Results before it.* No `results/` sidecar uses `--relayedRanging=true`, so no tracked
  result moves. Every relayed figure recorded before 2026-09-30 without `--relaySlots=true`
  describes the old default. `--relaySlots=false` restores it. Any other default that moved
  since that figure was recorded is a separate flag, for example `--gatewayEdgeServer=false`
  before `db2ac2e`.

Still open:

- The registry never attenuates an interferer by distance
  (`lora-interference-submodule.cc:126-129` computes `dist` and does not use it). That is
  an engine change with broad impact.
- The round sits in the event slice the MAC layer has already run, so its exchanges meet no
  MAC frame. That gives up at most about 16 % of exchanges' interference on 2.4 GHz in
  G17b's regime.
- Relay 4 held no fix in any 300 s run. Not investigated.

### M.2 The UWB CIR confusion matrix cannot fill under the channel model — DECISION

`86e43f2` synthesises a CIR for every decoded UWB link and scores the spec's leading-edge
ratio. Its TP and FN cells are empty in every regime tried:

- Legacy topology, `static_uwb`, 3600 s: tp 0, fp 0, fn 0, tn 104.
- Default topology: no UWB link is polled at all.
- Outdoors, the engine's NLOS probability at UWB range is about 0.1 % (1 − exp(−d / 8000 m)).
- Where NLOS is not rare (`--envFacility` 5/6/7), every NLOS UWB link polled was lost,
  6 of 6. Both NLOS terms add +9.64 dB at 7.99 GHz, which is beyond UWB's margin.

The classifier is not what is missing: the unit suite exercises both classes on
engine-like states (outdoor tp 157, fp 0, fn 277, tn 495). **DECISION:** filling the matrix
needs a channel-model or regime change, for example a smaller UWB NLOS penalty or an NLOS
scale at UWB distances. That changes the UWB physics every UWB result rests on.

**2026-09-30: decided and registered, then built.** Owner decision "fix them all". The
model is registered in `report/PREREG_UWB_NLOS.md` (`166d431`). It is built exactly as that
registration's §2 specifies, behind `--uwbNlosModel=legacy|ieee802154a`, **default
`legacy`**:
- The state comes from the 3GPP TR 38.901 InF-SL law.
- On an NLOS draw, the excess is the IEEE 802.15.4a NLOS-minus-LOS path loss.
- It makes one sampler draw per evaluation, in the UWB engine only.

Evidence at the change:
- *The default reproduces the build before it.* The default and `=legacy` are byte-identical
  to the frozen `53e5c38` binary (`~/catbl_prev_uwbnlos`) in 7 configurations, in every
  output file, stdout and stderr. They are NC1, NC2, seed 11 with all arms, both
  legacy-topology UWB cells at seed 101, the office class, and a UWB-active finder regime.
- *The formula, on every evaluation.* The unit suite drives the engine directly, 4 000
  evaluations at each of 2, 10 and 20 m. Every NLOS evaluation carries ΔPL(d_3D) to 1e-9 dB,
  every LOS one 0. The NLOS fraction matches P_NLOS(d_2D) to 4σ, and `nlosProbability`
  reports it. Legacy stays below 1 % as the negative control.
- *In the scenario.* Gate G20b asserts the model's NLOS share of polled UWB links (≥ 0.10),
  and the formula on decoded NLOS rows (the registration's P4). A legacy run's share was
  1/110. Its self-test has 9 fixtures.

**A finding against the registration's own expectation.** §2 "Randomness" expected the
868 MHz and 2.4 GHz engines, the MAC, and every non-UWB static arm to be byte-identical
between the two models, and asked the code commit to check it. **They are not.** Under
`ieee802154a` at NC1's flags, `static_868` moves in 28 `arm_summary` columns, and its trace
diverges at t = 10 s.
- The network-wide MAC counters move: `mac_tx` 11 353 → 12 143, and `mac_deliveries`
  5 227 → 6 381.
- The mechanism: the UWB model changes which UWB-channel MAC frames are delivered. The one
  shared MAC random stream is then consumed differently, and every tier's frame timing,
  and so every engine's draw sequence, shifts. This is rule 8 in its MAC form.
- It is not a defect in the model: the physics change is confined to the UWB engine.
- It does not touch the registered design. Its predictions are populations inside each cell,
  and its §8 already forbids cross-model magnitudes.

The results file records it as a finding. The registered cells run next, at the code
commit.

**2026-09-30, measured: the cited model does not fill the matrix.** The 40 registered cells
(`results/uwb_nlos_20260930`, all `57225b8 dirty 0`) were read in `report/UWB_NLOS_RESULTS.md`.
- **P1 is FALSIFIED.** In open ground at 1–4 m, `A_802` decodes 30 NLOS UWB frames of 1 475
  NLOS draws. 28 of them are unscored, because the CIR peak is under the noise floor at
  accumulated SNRs of about +11 to −6 dB. The 2 scored ones score 0, so they read as LOS:
  tp 0, fn 2.
- **P4 HOLDS**: the model is as registered.
- **P2's count clause failed** because the registration assumed polls at 2 m. The legacy
  poll set reaches tens of metres. Legacy's per-poll NLOS rate, 0.084 % and 0.13 %, confirms
  this entry's "about 0.1 %".
- **P3 failed on one frame at 4.38 m.**

By the registration's §6, M.2 stands for every cited NLOS excess. Filling the matrix needs
an obstruction model of our own (a blocked direct path with the scattered energy intact),
and that is a separate owner decision. The read-out adds one design constraint: the SNR
headroom that model would have to leave. The default stays `legacy`.

### M.3 `run_id.txt` records the working directory's commit, not the binary's

The simulator writes `source` from `git rev-parse --short HEAD` run in the **working
directory** (`scratch/ca_tbl_causal_sim.cc:10973` at `ff4f8bb`). If a run is launched from
one clone with another clone's binary, its sidecar gets a clean, wrong SHA.

- It has happened. The C1 original's sidecars read `source deb52da dirty 0`, and `deb52da`
  does not define the flags that run used (`report/B3_REGEN_RESULTS.md` §C1).
- The coverage probe's sidecars read `source unknown`, because the frozen reference runs
  outside any git tree.

B3 is not exposed: every cell ran from the worktree that built the binary, and the driver
hashed the binary before every launch. *Mitigation until fixed:* launch only from the tree
that built the binary. *Fix:* stamp the build's commit into the binary at build time. That
is its own change, with its own null control, because it changes `run_id.txt`.

*2026-10-04, `--stampBinaryHash` (G76), the cheap half.* `run_id.txt` gains one line after
`source`: `binary sha256 <hash> <path>`, read from `/proc/self/exe`. It names the binary
itself, whatever the working directory, so a run from another clone (or from outside any
tree, where `source` reads `unknown`) can be matched to a built binary by its hash.
- G76 launches from outside the repository. With the flag, the line carries the binary's
  hash and path; a byte copy elsewhere gets the same hash at its own path. Outputs are
  identical with and without the flag.
- Not done: the build-time commit stamp. The hash identifies a binary; it does not say
  which commit built it. That needs the build to record HEAD (ns-3's
  `--enable-build-version`, or a generated header), which is a build-system change.

*2026-10-18 (T39): both stamps are in the preset.* Under `--specProfile`, `run_id.txt` names the binary's SHA-256 and the
commit and dirty count that built it. Only the sidecar changes (NC10: 224 files identical).

*2026-10-04, `--stampBuildCommit` (G82), the other half.* `run_id.txt` gains one more line:
`build source <commit> dirty <n>`. It names the tree that COMPILED the binary.
- `scratch/catbl_build_stamp.cmake` runs as a custom target before every build of
  `scratch_ca_tbl_causal_sim` (`scratch/CMakeLists.txt`). It writes
  `cmake-cache/scratch/catbl_build_stamp.cc` with the short HEAD and the tracked
  modifications under `src/` and `scratch/`: the `source` line's own rule, applied at build
  time. The file is rewritten only when its contents change, so a build of an unchanged
  tree recompiles nothing: the binary's hash is the same.
- ns-3's `--enable-build-version` was not used. It is a configure-time option that stamps
  the libraries, and it reads `git describe` against `ns-3*` tags, which this fork's
  commits do not carry.
- G82 launches from outside the repository, where the `source` line reads `unknown`. The
  build line agrees with the generated stamp, and with the repository's HEAD and dirty
  count at the time. Outputs are identical with and without the flag.
- G82's FRESH check fails on a binary not rebuilt since the last commit or source edit.
  That is the M.3 hazard in the gate's own run, and `./ns3 build` is the fix. In the suite,
  G1 builds first.
- A stamp records the tree at the start of the build. An edit made during a build is not
  seen.
- Default unchanged. With both flags, a sidecar names the commit that built the binary and
  the binary's bytes. Neither is in the preset.

### M.4 Output files the sidecar does not digest

`RULES.md` §4.5 asks for a SHA-256 per output file. `grant_verdicts_*.csv` (L.1.4's evidence)
was the gap on this branch, and it has been digested since `ff4f8bb`. **Still written and
not digested:** the viz outputs `events_*`, `nodes_*`, `nbrtable_*`, `loctable_*` and
`deployment.json`. L.1.5's only on-disk evidence lives in `events_*` (M.9). The fix is to
add the patterns at the digest call site, as every mechanism on this branch did for its own
file.

*2026-10-04, `--digestVizOutputs` (G73).* The five patterns go into the digest under the flag,
and nothing else changes. It is a flag rather than a default because it changes what every
`--vizEvents` run's sidecar holds. It needs `--vizEvents`.
- **The preset was affected.** `--specProfile` sets `--vizEvents=true`, and its row read
  "rule 13: events_ written and digested". It was written and not digested: a G24 preset
  run wrote `events_`, `nodes_` and `deployment.json`, and its sidecar had no line for them.
- G73 (seed 7, 300 s, every visualiser output):
  - with the flag, all five kinds carry a digest line and every line verifies;
  - with it or without it, every output but `run_id.txt` is byte-identical.
- *In the preset* (2026-10-04, 88 settings), which makes its row's claim true. G24's
  populations are identical with it and without it, line for line.

### M.5 `--tier1ChargeReplies` help text said "FALSE by default" — CLOSED at `db2ac2e`

It was stale from `4779bf7` (2026-09-08), when the default became true, until `db2ac2e`.
The B3 registration recorded it and could not correct it without touching `scratch/`. It
now says the flag is read only with `--gatewayEdgeServer=false`.

### M.6 The evidence-gate default was missing from the B3 registration's list of moved defaults

`report/PREREG_B3_REGEN.md` §2 lists the defaults that moved between the originals and the
B3 binary: the environment and the tier-1 reply billing. It omits
`--escalationRequiresEvidence`, which went from false to true at `7ec0d91` (2026-09-08). So
C1, C2 and the five `k1b` cells ran with the evidence gate on, where their originals ran
with it off. No verdict changes, because the verbatim invocation binds. What changes is what
C1's verdict is about, and that is why C1_NOGATE was registered (`ddae10f`). The
registration is not amended after the fact; `report/B3_REGEN_RESULTS.md` is its erratum.

### M.7 The CAL-01 machinery's acceptance test is not a fair control

`CaTblCalibrateLoocv` (`ca-tbl-loocv.cc`) returned OK in all six CAL-01 cells, and the OK
is an artefact. It fits the term-1-only control without an intercept, while
t3 ≈ 0.92 gives the three-term model one for free. With an intercept on both sides the gain
vanishes: 77.47 against 77.50 m on `default`, and 80.17 against 80.18 m on `searcher`
(`report/CAL01_LOOCV_RESULTS.md` §4). *Fix:* fit the control with the same intercept, or
accept on rank. That is a `src/` change with its own test. Until then, `CA_TBL_CAL_OK` is
not evidence.

*Fixed 2026-10-03:* the control is now fitted as c0 + c1 · term1. A new unit case reads
NO_IMPROVEMENT where the old code read OK: an error of 4 · term1 + 5, with term 3 near
0.92. On the old code that case fails (8 passed, 1 failed); on the new it passes (9 of 9).
CAL-01's verdicts are untouched: its registered analysis is `scripts/cal01_loocv.py`,
which never called this function.

### M.8 `analyse_pcs_forms.py` reads an undefined statistic as "indistinguishable"

Under `gated`, PCS is constant on 99.98 % of fix cycles, so the Spearman correlation is NaN.
The NaN interval satisfies neither sign test, and the script prints `indistinguishable` and
reads that as "carries nothing the covariance trace does not"
(`report/B3_REGEN_RESULTS.md` §C2). It should print *undefined*. Its docstring also promises
a per-cell hadFix count that it does not print.

*2026-10-04, `--strict-undefined` (G72).* The script is the registered analysis of two
campaigns (PREREG_PCS_FORMS, PREREG_B3_REGEN), so its default output is left exactly as
they applied it.
- `--strict-undefined`: a cell whose correlation is undefined on any seed reads
  "undefined (rho undefined on k of n seeds)", and every cell prints its fix-cycle count.
- `--root DIR`: read another campaign's tree, where B3 edited the script's ROOT by hand.
- G72 runs the script on a synthetic tree, since the campaign's traces are not tracked: a
  gated form constant on every fix cycle, three forms with a defined rho.
  - With no option, the output is byte-identical to the registered version (`d82b865`),
    and gated reads "indistinguishable".
  - With the option, gated reads "undefined (rho undefined on 20 of 20 seeds)", the other
    forms keep their verdicts, and the cycle counts print.
- B3's §C2 reading stands as registered. A re-read with the option is not a correction of
  it.

### M.9 `TRIGGERED_UPDATE` has no counter, and a scenario comment says its branch never runs

L.1.5's eager push is visible on disk only as rows of `events_*` (M.4). No stdout or CSV
counter reports that message type. The comment at `scratch/ca_tbl_causal_sim.cc:8361-8362`
(at `ff4f8bb`) still says "Nothing here sets mobility state … the receding branch never
runs". It has been false since `50a229a`.

- *2026-09-30:* the comment was corrected (P1, `af492ca`).
- *2026-10-02, MC-2:* under `--triggeredUpdates` the scenario's own triggers (large
  correction, last gasp) are counted on stdout and in `triggered_<arm>_seed<N>.csv`
  (gate G34). The RECEDING push is still uncounted; it moves into `subject_summary.csv`
  with MS-1.
- *2026-10-03, MS-1:* `subject_summary.csv` exists under `--measuredSubjects > 1`, but
  triggered updates still run for tag 0 only (a start-up WARNING says so, N.3), so the
  RECEDING push has nowhere per-subject to be counted yet. Open.
- *2026-10-04, `--reportRecedingPushes` (G75):* one M.9 line, summed over every radio:
  - the handshakes that took the RECEDING branch;
  - the push frames transmitted. TRIGGERED_UPDATE is the redundant class, so a push is a
    first frame and up to two repeats under one packet id.
  A report only; it needs `--mobilityFromRange`.
  - In G75 (seed 7, 900 s, triggered updates off): 36 handshakes, 64 frames. All 36 pushes
    were heard (36 distinct packet ids from node 1 at the originator's hop limit).
  - Subjects run no handshake, so the count is tag 0's. The per-subject half waits on N.3.
- *2026-10-18, closed (T3):* there is no per-subject half to count. `StartHandshake()` and `SetMobilityState()` are
  called only on tag 0's MACs (`scratch/ca_tbl_causal_sim.cc`, one call site each), and the RECEDING push exists only
  inside `StartHandshake()`. So no subject can send one, and G75's count, summed over every radio, is complete. If
  N.3's refactor ever gives subjects the handshake, the count must follow it.

*2026-10-20, CLOSED, and the open half moved to N.3.* `--reportRecedingPushes` already sums every radio of every
node (`macs`), so a subject's push would be counted. None happens, because `SetMobilityState` is called only on tag
0's radios (`scratch/ca_tbl_causal_sim.cc`, the `--mobilityFromRange` block, `nodeMac[ti]->SetMobilityState`). No
subject classifies its mobility or takes the RECEDING branch, including under the preset, which sets
`--mobilityFromRange`. That is a component tag 0 has and the subjects do not (N.3).

### M.10 Which radio the gateway-estimator downlink is billed on — DECISION; DECIDED 2026-09-30: on the fix's tier

*Filed on 2026-09-29 as "an open question, not an established defect"; the review's
finding is filed below, 2026-09-30.*

The branch review reported a defect in the flipped `--gatewayEdgeServer` default that it did
not fix. That report is not in the tree. The review's working files (`~/catbl_review/`)
examine this question.
The downlink is charged to the **active** tier (`AccountEdgeServerDownlink(active)`,
`scratch/ca_tbl_causal_sim.cc:8076`), including on floor-solved cycles where the fix came
from tier-1 measurements. At NC1 (defaults, seed 7, 900 s), 230 of `ca_tbl_full`'s 305 fix
cycles are active 2.4 GHz, fix tier 868, `usedFloor` 1 (`~/catbl_review/nc_on`).

The §6 invariant holds either way, because the 2.4 GHz radio is awake on those cycles and
is the tier in use. What is not established is whether a 2.4 GHz downlink is the right
charge on a cycle where 2.4 GHz could not reach three anchors. Recorded so that the review's
finding is not lost. Its exact wording should be filed here from the review's report.

**The review's finding, filed 2026-09-30.** The review called it a DEFECT: with the
estimator on the gateways (the default since `db2ac2e`), a fix that came from the 868 floor
is billed as a 2.4 GHz downlink.

- *Per downlink:* 0.2005 mJ on 2.4 GHz against 0.9042 mJ on 868 MHz, so each floor-solved
  cycle is billed 0.7037 mJ less than a fix-tier bill would charge.
  - Both figures are recomputed here from the energy model's constants
    (`ca-tbl-energy-model.cc:36-63`, `:150-156` and `:346-363`): a 12-byte payload at SF7,
    3.3 V, and wake-up and turnaround at the idle current. On 868 MHz that is 125 kHz,
    41.2 ms on air plus a 10 ms guard at 5.3 mA. On 2.4 GHz it is 800 kHz, 6.4 ms plus 2 ms
    at 7.0 mA.
  - The 2.4 GHz figure is also recounted on disk, from NC1 with the edge setting on minus
    NC1 with it off (`~/catbl_review/nc_on`, `nc_off`, `arm_summary.csv` column `j_2p4`).
    `ca_tbl_full` gains 0.049726 J over its 248 fix cycles with 2.4 GHz active (230
    floor-solved and 18 with a 2.4 GHz fix), and `static_2p4` gains 0.002206 J over its 11
    fixes. Both work out to 0.2005 mJ per fix.
- *What it biases:* B3 C6's hybrid figures. C6 ran with the downlink on the active tier
  (`report/B3_REGEN_RESULTS.md` §C6: "one downlink per fix on the active tier"; Δ `j_2p4`
  −0.20 J on each policy arm). Billed on the fix's tier, the −32.9 % on `fixed_threshold`
  and `ca_tbl_full` would be a smaller saving. By how much is not computed here: that needs
  a run with the billing changed, not arithmetic on this one. `static_868`'s −42.5 % is
  unaffected, because its active tier is always 868 MHz.
- *Why it is a decision and not a fix:* either bill charges a radio that is awake on the
  cycle. 2.4 GHz is the active tier, and 868 MHz ranged for the floor. Moving the bill
  changes energy on every hybrid arm under the default.

**DECISION:** bill the downlink on the tier the fix came from, or on the active tier as
now. Until it is taken, every hybrid-arm energy figure under the edge setting carries this
caveat. The accuracy figures do not.

**DECIDED 2026-09-30 (owner: "fix them all"): the downlink is billed on the tier the fix
came from.** The new flag `--edgeDownlinkTier=fix|active` defaults to `fix`. It is read only
with `--gatewayEdgeServer=true`. `active` keeps the old bill, and any other value is FATAL.
The two differ only on a hybrid arm's floor-solved fix cycle. On one of those, the downlink
moves off the active tier and onto 868 MHz. Checked at the change against `fab313c` (the
commit before it), frozen at `~/catbl_prev_m10`:

- *The old value reproduces the old commit.* `--edgeDownlinkTier=active` against `fab313c`
  with no flag is byte-identical in 11 configurations, in every output file, stdout and
  stderr:
  - NC1's and NC2's flags, and seed 11 × 900 s with all arms;
  - NC2's flags with `--uwbArbitration`;
  - NC1's flags with `--tier1Tdoa`, with `--relayedRanging --nTags=3`, and with
    `--batteryDepleteJ=4.5`;
  - two finder regimes, and a third with the evidence gate off, where the hybrid arms are
    UWB-active;
  - C6's edge cell at seed 7 × 3600 s. This run also reproduces the seed-7 rows of
    `results/regen27_edge/edge/arm_summary.csv` byte-for-byte.

  `~/catbl_ref_edge/nc.sh` passes with `--edgeDownlinkTier=active` (NC1 7/7, NC2 2/2).
- *The node-side setting does not move.* `--gatewayEdgeServer=false` passes
  `~/catbl_ref/nc.sh` against `084a7ff`, with and without `--edgeDownlinkTier=active`.
- *What moves at the default.* Only energy, only on hybrid arms, and only on floor-solved
  fix cycles:
  - `arm_summary.csv`: `totalJ`, `accuracyPerJoule`, and the `j_`, `rx_` and `idle_`
    columns on 868 MHz and on the active tier (2.4 GHz, or UWB where it was active);
  - the traces: `cumJ`;
  - stdout: the arm table's energy and acc/J columns, and the tier-1 rx count under
    `--tier1Tdoa`.

  `static_868`, `static_2p4` and `static_uwb` are byte-identical in every configuration,
  which control flow requires. `fixTier` differs from `active` only when `usedFloor` is
  set, and `runFloor` is false on a static arm. The bill is accounting only, so both
  settings make the same engine evaluations and their magnitudes compare (rule 8 does not
  bite).
- *Recounted from the traces (rule 3).* In every traced configuration, `cumJ` at `fix` minus
  `cumJ` at `active` steps on exactly the rows with `usedFloor=1` and `hadFix=1`, and on no
  other row.
  - The step is 0.703675 mJ where 2.4 GHz was active and 0.581780 mJ where UWB was.
  - Per moved downlink, `arm_summary.csv` gives +0.904183 mJ on 868 MHz, −0.200508 mJ on
    2.4 GHz and −0.322403 mJ on UWB.
  - At NC1, 230 downlinks move on `ca_tbl_full` (the review's figure) and 234 on
    `fixed_threshold`.
- *The §6 invariant on those cycles.* Every row whose bill moved has `floorRanged=1`, which
  means 868 MHz had transmitted its broadcast that cycle. That is 3 568 of 3 568 rows over
  the nine traced configurations. The downlink now lands on the radio whose ranges made the
  fix, and never on a radio that stayed silent.
- *Where energy is an input, more moves.* With `--batteryDepleteJ=4.5` on NC1's flags, the
  hybrid arms' batteries run out earlier:
  - `fixed_threshold` at 780.0 s instead of 812.5 s;
  - `ca_tbl_full` at 657.5 s instead of 672.5 s.

  Their accuracy, tier and MAC columns then move too. With `--uwbArbitration` and one
  requester, nothing but energy moved.
- *C6: one seed, an illustration only.* At seed 7 × 3600 s, C6's edge cell moves 943
  downlinks on `fixed_threshold` and 946 on `ca_tbl_full`. Against node-side estimation,
  their totalJ saving goes from −32.30 % to −30.13 % and from −31.64 % to −29.53 %.
  `static_868` (−42.15 %) and `static_2p4` (+0.13 %) do not move. The registered 20-seed
  figures (−32.9 %) describe the old bill. Re-measuring them under the new default needs a
  registered C6 re-run, which has not been done.
- *Gates.* G21 gains a third input: G3's seed and duration at `--edgeDownlinkTier=active`.
  Against G3's run, only energy may move, only as a transfer onto 868 MHz from the active
  tier, and only on rows where 868 MHz transmitted. At least one row must move, so a
  reverted default goes red. The self-test gains P1 and N8–N14. N8 is the active-tier run
  offered as the defaults. All 17 fixtures behave as expected. No other gate bills the
  downlink on a floor-solved fix:
  - G6 pins `--gatewayEdgeServer=false`;
  - G19's edge run uses `static_868` only;
  - G2–G5 compare runs of one binary, never a tracked edge-server result.
- *Results before it.* No `results/` directory moves. The only tracked edge-server cells,
  `results/regen27_edge/edge`, describe `--edgeDownlinkTier=active`, which reproduces them.
  Every hybrid-arm energy figure with the edge setting recorded before 2026-09-30
  describes the old bill.

### M.11 Stale numbers in the rules and setup documents

- `RULES.md` §4 and §8 place the `cmd.AddValue` block at
  `scratch/ca_tbl_causal_sim.cc:3178-3450`. At `ff4f8bb` it is `:9316-10762` (142 flags),
  with `RunArm` at `:4905` and its call at `:11365`.
- `RULES.md` §3 says G1-G11, and the header of `scripts/catbl_gates.sh` says G1-G13. The
  suite runs 23 gates (G1–G21 with G17b and G18b). At `ff4f8bb` it gives 19 PASS and
  4 FAIL, the four documented reds G4, G5, G6 and G11.
- `SETUP_NEW_MACHINE.md` expects 11/15 gates and eight suites of 152 checks. There are now
  ten suites and 235 checks: packet_validator 38, session 29, routing 27, lifecycle 16,
  netlayer 23, relay_admission 22, sparse_anchor 11, loocv 8, tdoa 33 and nlos 28.

Documentation only. It is recorded here rather than edited in the rules file, because
`RULES.md` changes are the owner's.

*2026-10-03 (P7):* the numbers have moved again, and `RULES.md` still waits for the
owner.
- **The gate suite:** 58 gates, from G1 to G60 with G17b, G18b and G20b; G22-G23 and
  G25-G27 were never built. At `cef0fc6` it gives 53 PASS and 5 FAIL: the documented G4,
  G5, G6 and G11, and G24 FAIL BY FINDING (N.15).
- **The unit suites:** twelve, 356 checks:
  - packet_validator 62, nlos 41, integrity 38;
  - sparse_anchor 33, tdoa 33, session 32, netlayer 30;
  - routing 27, relay_admission 22, lifecycle 16, imu 13, loocv 9.

*2026-10-03, CLOSED (the owner approved the edit):* `RULES.md`, `SETUP_NEW_MACHINE.md` and
the header of `scripts/catbl_gates.sh` now carry these numbers, each dated with the commit it
was counted at. Where a line number is cited, the grep that finds it is given as well, so
the next drift can be re-read rather than trusted. Corrected with them:
- G3 passes now (it separates RNG contamination from the treatment effect on causal order);
- "G11b" is G11;
- the reds are G4, G5, G6, G11 and G24.
Line numbers will drift again with the next code change. That is expected and is not
reopened as debt.

# N. Found 2026-10-02 to 2026-10-03, while building the spec-conformance programme

Index (P7 of `docs/SPEC_CONFORMANCE_PLAN.md`). Every entry is open unless it says otherwise:

| entry | in one line | status |
|---|---|---|
| N.1 | a silenced radio still forwards other nodes' floods | flag (G70); default unchanged |
| N.2 | Case A with relays counts one pair twice | fixed under `--sparseInStep` only |
| N.3 | subjects 2..N run a core of tag 0's cycle, not the whole cycle | components ported and in the preset (2026-10-04, G77-G79); the two copies remain |
| N.4 | a finder tasked to a subject it never hears stands still | CLOSED 2026-10-04: resolved under the preset by the finder's own session (DESIGN_DECISIONS §9) |
| N.5 | what `--grantGatedUwb` decides that the spec does not | recorded (OURS) |
| N.6 | a radio can put two frames on the air at once | flag (G74); per chip, flag (G84); default unchanged |
| N.7 | PCS does not fit the byte an entry gives it | open (with CAL-02 and N.16) |
| N.8 | what `--arbitrationV2` costs and decides | recorded (OURS) |
| N.9 | queue gossip is built and rarely needed | recorded |
| N.10 | what `--requesterEscalation` decides that the spec does not | recorded (OURS); the instant delivery: flag (G81), in the preset since 2026-10-04 |
| N.11 | per-hop variance swamps a relayed leg's sigma | DECIDED 2026-10-03: out of the preset (owner); the term itself open |
| N.12 | `--fixRouting` with subjects breaches sect 6; `--fixRoutingSubjects` replaces it | CLOSED 2026-10-03: refused (owner decision) |
| N.13 | Case C shapes are coarse on 868 MHz | recorded |
| N.14 | a UWB range never improves a fix the floor can make | CLOSED 2026-10-04 without a fuse: FUSE-01b and FUSE-02 both fail the registered accuracy bound; the flags stay (G63, G85) |
| N.15 | the preset's differences from the plan, and G24's zero populations | open (G24 FAIL BY FINDING) |
| N.16 | at 5 km the covariance trace ranks error backwards | open, cause not established |
| N.17 | what `--radioBasis=lr1121` decides that the datasheet does not | recorded (OURS) |
| N.18 | what `--subjectRelayChain` decides that the plan does not | recorded (OURS) |
| N.19 | G24 reads one seed, and several of its populations are one or two events | FIXED 2026-10-04: G24 reads three seeds |
| N.20 | a node whose battery has run out is still billed for listening and sleeping | flag (G71); default unchanged |
| N.21 | subjects ranged finders against their true positions; tag 0 does when it holds no entry | subjects: flag (G68); tag 0: flag (G69) |
| N.22 | of two colliding frames only the earlier-ending is lost | flag (G83); default unchanged; adopting it is a campaign decision |
| N.23 | the digest exchange may cost more airtime than the full pushes it replaces | measured by the final campaign (`--reportAirtime`, G86) |
| N.24 | what the `poucet_fusion` comparator decides that the spec does not | recorded (OURS) |
| N.25 | at 5 km with three gateways, gateway TDoA makes tier-1 accuracy worse | open; measured (LORA-CMP), not changed |
| N.26 | CA-TBL spends 65 % of its endgame energy on UWB that delivers no fix, and discards 1-2-range active sets that the fusion comparators use | four fixes built (G89) and measured (FIXES-N26): they beat Poucet and LoRa fusion on availability and accuracy; NOT adopted by the registered rule, on 5 km energy (+4.32 J) |

### N.1 A silenced radio still forwards other nodes' floods

`CaTblMac::SetSilent(true)` gates `Send()` and nothing else. Flood forwarding goes through
`MaybeRebroadcast()` → `AttemptCad()`, which never consults it, and so does a frame already
queued when the radio was silenced (its CAD, its repeats). So a node whose battery is
spent (`--batteryDepleteJ`), or one silenced by `--injectSilentId`, goes on relaying
DISCOVERY and every other flooded type.

- *Measured,* G34's default run (seed 7, 900 s, `--batteryDepleteJ=3`): after the battery
  died at 505 s, node 1's radios rebroadcast 322 distinct DISCOVERY frames that other
  nodes had originated (1 277 receptions of them), and originated none.
- *Effect.* A dead node still extends the flood, so every `--batteryDepleteJ` and
  `--injectSilentId` result overstates how much of the mesh the fault removes. Its own
  traffic does stop, which is what the fault counters measure.
- *Why not fixed here.* Fixing it changes every run under those two flags. It needs its
  own flag value and null control, like any behaviour replaced under an existing flag
  (plan §0 rule 12).
- MC-2's last gasp RELIES on the second half: the gasp is queued, then the radio is
  silenced, and the queued frame still leaves. A fix must keep that, by gating forwarding
  only, or by checking silence at the moment of queueing.

*2026-10-04, `--silenceStopsRelay` (G70).* `CaTblMacConfig::silenceStopsRelay`: while the
radio is silenced, `AttemptCad()` refuses every frame another node originated and counts it.
AttemptCad is where a new relay, a relay's CAD retry, its repeats and its retransmissions all
pass, so a relay queued before the silence is caught as well. The node's own frames are
untouched, so the last gasp still leaves. The flag covers both faults.
- *Measured,* G70 (seed 7, 900 s, `--batteryDepleteJ=3`, triggered updates):
  - by default, after the battery died at 545 s, 1 200 receptions of frames from node 1,
    every one a DISCOVERY relay (hop limit 2, where an originator sets 3);
  - with the flag: none, 389 relays refused, and the last gasp heard;
  - under `--injectSilentId=1` from 300 to 600 s: none inside the window, 280 refused, and
    node 1 transmitting again after it.
- A unit case (packet_validator [13], two checks) shows both behaviours on a three-node line.
- Not covered: a frame the node itself queued before the silence, besides the gasp (a
  repeat, a retransmission), still leaves. Those are its own frames, not relays.
- Default unchanged. Every `--batteryDepleteJ` and `--injectSilentId` result measured without
  the flag still carries the effect this entry describes.


### N.2 Case A with relays counts one pair of ranges twice — fixed only under `--sparseInStep`

With `--sparseCaseA --relayedRanging`, the scenario solves Case A from the active tier's two
ranges and fuses that position. C5 then appends the relays, and `Step()` range-updates on the
same two ranges plus the relays, so one measurement goes in twice (plan §1.H item 9). The
same path records every Case A cycle as a no-fix and counts it toward demotion: 64 of 64 at
NC3's seed 7 (G39, OLD).

- *2026-10-02, DC-11:* `--sparseInStep` solves inside `Step()`, on the final set after C5.
  Two ranges are fused once, as a position. Two plus relays take the full path, and no
  sparse point is fused. G39 recounts 0 cycles that do both.
- The default is unchanged, so every `--sparseCaseA` result so far carries both effects.

### N.3 Subjects 2..N run a core of tag 0's cycle, not the cycle itself

The plan (MS-1 step 1) was to move the per-tag body of the loop into one `RunSubjectCycle`
and call it for every subject, in a commit of its own with no behaviour change. That was not
done. `--measuredSubjects` (2026-10-03, G46) instead grows C5's relay mini-pipeline into a
subject pipeline for tags 2..N and leaves tag 0's code untouched, so the null control holds
by construction rather than by a byte-identical move. The cost is two copies of the core:
ranging on the active tier, the tier-1 floor, fix selection, the IMU control, `Step()`, the
handshake and its duty-budget pre-emption, the downlink, the C4 terms, listen/sleep, and mesh
relay billing. A change to one copy that is not made to the other drifts silently. G46's
subject-1 = arm_summary check pins tag 0's row only, not the equivalence of the two copies.

What tag 0 has and subjects 2..N do not, each named in a start-up WARNING when on:
*(2026-10-20: one more, not in the WARNING: MAC 11.11's mobility state, `--mobilityFromRange`. Only tag 0's
radios are ever given one, so no subject makes the RECEDING eager push; M.9.)*
SHS and the SHS witness (`--imuCrossCheck`/`--imuFusion`), `--imuWitnessSource=model`,
`--tier1Tdoa`, `--nlosClassifier`, `--sessionLayer`, `--batteryDepleteJ`,
`--triggeredUpdates`, `--edgeUplinkRanges` and `--entryVelocity`/`--entryPrediction`.
Finder tasking (MS-1's `--finderTasking`) is not built: finders still steer to tag 0.
- *2026-10-03:* built, `--finderTasking=roundrobin` (G47). See N.4.

Two measured facts from building it (five subjects, NC9's regime with frames and
arbitration, seed 7, 600 s):
- Ranged at tag 0's instant, the subjects collided with it in the engines' interference
  model, and tag 0's static_868 fixes fell from 212 to 2. Each subject now ranges in its own
  50 ms slot before the instant (the relay round under `--relaySlots`, else a round of its
  own). The slots sit in the slice the MAC has already run, M.1's known limit.
- With a refused duty budget aborting the escalation, as relays never needed, subjects did
  not escalate at all (subject 2 deferred 137 times). They now commit it and pre-empt the
  next cycle's ranging with the handshake, as tag 0 does under `arbitrateDutyBudget`.

Turning subjects on changes the number of engine evaluations, so every tag-0 magnitude moves
with it (rule 8): at five subjects tag 0's static_868 fixes are 225, not 212. Only
control-flow claims compare across N.

*2026-10-04:* the relay chain is open to subjects behind `--subjectRelayChain` (G62, N.18).

*2026-10-04:* `--subjectEdgeUplink` (G65) bills the subjects' tier-2/3 range uplink as
`--edgeUplinkRanges` bills tag 0's. With it on, the start-up WARNING no longer lists
`--edgeUplinkRanges`.

*2026-10-04:* `--subjectTriggeredUpdates` (G66) sends the subjects' MC-2 large corrections.
There is no last gasp, because subjects have no battery depletion; that stays on the list.
- A measured fact: at the default k = 1 no subject's correction exceeded one prior sigma at
  seeds 1, 2, 3 or 7 (900 s, five subjects). The largest was 0.88 sigma, while tag 0 fired
  0-11 times. G66 exercises the path at k = 0.5, where subjects fired 8 times.
- Why subjects correct by less than tag 0 is not established. They range only on their
  active tier and floor, and have no TDoA or SHS.

*2026-10-04:* `--subjectBatteryDeplete` (G67) runs the battery fault for subjects, with
the last gasp under `--subjectTriggeredUpdates`. In G67's regime (3 J, 900 s) four subjects
died, each with one last gasp heard, and none fixed or transmitted after. It inherits N.1
(a silent radio still forwards floods) and N.20.

*2026-10-04:* `--subjectTier1Tdoa` (G77) gives each subject its own instance of tag 0's
tier-1 TDoA (MS-1 step 2), on tag 0's stream constants + 97 x the subject index, as its
IMU's. The exchange time is the subject's own burst instant, and the billed reply count
includes the N.21 drops.
- Under the preset (seed 7, 900 s, 5 km), subject 2 had 99 tier-1 fix cycles and 11 OK
  solves. Subjects 3-5 had 0-3 tier-1 fix cycles, since they are rarely on the floor with
  three gateways.

*2026-10-04:* `--subjectNlosClassifier` (G78) gives each subject its own instance of tag 0's
classifier: its own 868 MHz variability windows, 2.4 GHz reference pool, and UWB CIR stream
(+97 x the subject index). It scores exactly the links the subject's ranging decodes. Its
policy then reads the scores for PCS term 3 and integrity eligibility, as tag 0's does.
- Under the preset (seed 7, 900 s), the subjects scored 1 469 links, and their own Step()
  fed the score to PCS on 135 cycles: subject 2 on 133 of its 145 fix cycles, subjects 3-5
  on 0-1 of their 3-4.

*2026-10-04:* `--subjectIntegrityWitness` (G79) closes a gap that did not announce itself.
Subjects' policies are configured with `--imuCrossCheck` and `--corroborationCheck` like tag
0's, but only tag 0 handed its policy a cross-check each cycle. The policy vets an escalation
only on a fresh cross-check (`m_crossCheckFresh`), so **no subject's escalation was ever vetted
by Physical 2.6's witnesses.** The start-up WARNING named the SHS flags, but not corroboration.
- With the flag, each subject computes tag 0's two witnesses for itself before its Step(),
  and hands them to its own policy:
  - DC-9's model witness: its own IMU track, anchored at its last fused fix, against this
    cycle's raw fix;
  - the neighbours' corroboration: its last exchange's ranges against its active radio's
    table.
- Under the preset (seed 7, 900 s): 64 IMU-witness evaluations and 315 corroboration
  witnesses over the subjects. Subject 2's policy refused 19 escalations on corroboration.
- A per-subject SHS engine (`--imuWitnessSource` "" or `shs`) is not built. The flag refuses
  that combination.

*2026-10-04, in the preset (92 settings):* `--subjectTier1Tdoa`, `--subjectNlosClassifier`,
`--subjectIntegrityWitness` and `--subjectTriggeredUpdates`. Under `--specProfile` the
start-up WARNING now lists nothing. Two stale items were dropped from it:
- sessions: under `--sessionOverMesh` every target's RESPONSEs feed the session;
- `--entryVelocity`: subjects publish their velocity, and carry the finder entries they use
  forward under `--subjectFinderPseudoAnchor`.
Each preset-applied value is unused, not refused, when its prerequisite is turned off
explicitly. Register row 55 is OPT-IN. Still tag 0 only, off the preset: a per-subject SHS
engine, and the legacy `--sessionLayer` self-feed. The plan's single `RunSubjectCycle` was
not built, so the two copies of the core this entry opens with remain.
That was G24's hop-depth-2 zero. The rest of this entry stands: the two copies of the core
remain, and so does the list of what tag 0 has and subjects do not.

### N.4 A finder tasked to a subject it never hears stands still

Under `--finderTasking=roundrobin` (2026-10-03, G47) finder k steers on subject
(k mod N) + 1's table entry. A finder learns entries only by anti-entropy with nodes in range,
and a finder with no entry for its subject holds position in mode 1 (the honest behaviour the
converge branch has always had) or keeps sweeping in mode 2. In G47's regime (G43's
converging finders, five tags, seed 7, 600 s), with one finder per subject:
- finder 501 (tag 0) converged for 216 cycles;
- finders 502-504 (subjects 2-4) were blind for all 240 cycles and never left base camp.
With two subjects, the finders on subject 2 learned its entry from the pair converging on tag
0 and converged for 206 and 188 cycles.

So round-robin tasking can leave a subject with a searcher that never moves, where the
default would have sent every finder toward tag 0. That is a property of the assignment rule
(OURS) and the dissemination it rides on, not a defect in the code. Whether a blind finder
should fall back to its neighbours' targets, or the base station should task finders
(TA-1), is an open design choice. No result depends on it yet.

*2026-10-04, CLOSED (owner call delegated; docs/DESIGN_DECISIONS.md §9).* Neither fallback.
The spec's own path resolves it: a finder's session (TA-1b) issues an identity-scoped query,
and the answer, by proxy from any node holding the entry, merges into the finder's table,
which is what it steers on. Measured under the preset (seed 7, 900 s, unregistered probe),
cycles blind per finder 501-504:
- the preset: 8, 8, 1, 10 of 360;
- `--finderSessions=false`: 8, 27, **360, 360**, the defect this entry describes;
- `--finderDigestPeriodS=0`: 10, 19, 1, 38.
So the finders' own queries carry the steering; digest gossip helps at the margin. A
subject with no finder (four finders, five subjects) is a deployment property, not this
defect.

### N.5 What `--grantGatedUwb` decides that the spec does not

NW-7 (2026-10-03, G49) gates the escalation into UWB on a delivered grant. Three choices in
it are OURS, and each changes something a reader could otherwise assume:
- **A denial ends the request.** MC-1 leaves a denied request pending, so its ACK timeout
  retransmits and the arbiter scores the retry afresh. The plan says a denial clears the
  pending state, and a retry the policy no longer waits for would earn a grant nobody uses.
  So under the flag a denial also cancels the MAC's retries (`CancelPendingRequests`), and
  the policy asks again, with fresh terms, the next cycle it wants UWB. In G49's regime tag
  0 drew 24 denials against 29 grants.
- **The first verdict settles a broadcast request.** Several anchors can hear one
  ESC_REQUEST, and each answers. Whichever verdict arrives first decides; a grant arriving
  after an earlier denial finds no outstanding request and is ignored, though its anchor has
  reserved a slot. Multi-anchor reconciliation is NW-5 and NW-6.
- **The trace's `escalated` flag changes meaning on 2.4 GHz.** It marks the request (with
  `nextTier` still 2.4 GHz), while `escalations` in arm_summary counts the grant. Any
  analysis that equates the two needs the flag's state.

A process note from the same day: `~/catbl_tmp_gates/run_suites.sh` ran the unit-suite
binaries without rebuilding them. After NW-7's policy-header change,
`ca_tbl_sparse_anchor_test` segfaulted on its stale binary, and the 311 checks reported at
NW-8 (`184d688`) included binaries built before that commit's MAC-header change. Rebuilt
and re-run on the NW-7 tree, which contains NW-8, all 321 pass. The helper now rebuilds
first.

### N.6 A radio can put two frames on the air at once

`CaTblChannel::IsBusy()` skips the observer's own transmissions
(`f.txId == observerId`), so a node's CAD never sees its own frame in flight. A MAC with two
queued frames can start the second while the first is still on air. A third receiver then
counts the two as a collision, since the interference loop skips only the receiver itself.
A half-duplex radio cannot do this.

It surfaced building NW-9 (2026-10-03). In a four-node line, node 2 answered part of a batch
query and relayed the rest within the default jitter; the two frames destroyed each other at
node 3, and the query never reached node 4. The unit case widens the relay jitter to step
around it.

It is not new to NW-9. Any node that answers and rebroadcasts at once has always done it (a
target answering a legacy QUERY still rebroadcast it), as has any node whose ACK, beacon or
relay overlaps its own frame. How often it happens in the scenario is not measured. A fix
changes every run's channel and so every result (rule 8): it would be a default-off flag
with its own null control, not a bug fix. Open.

*2026-10-04, `--halfDuplex` (G74).* A per-radio mode, 0 by default.
- **1, count only.** Every place a half-duplex radio would have waited, or been deaf, is
  counted, and nothing else moves: every output is byte-identical to 0.
- **2, enforce.** A frame whose turn comes while the radio's own frame is on air goes back
  to CAD when that frame ends (a fresh CAD, billed). A frame that overlaps any of the
  receiving radio's own transmission is not received; it is written to events_ with
  outcome halfduplex.
- Deafness is read from the radio's own recent transmissions, not from the channel's
  in-flight list, which misses a frame that already completed (N.22).
- *Measured,* G74 (seed 7, 900 s, defaults):
  - count only: 56 frames came due over the radio's own frame, and 75 receptions happened
    while the receiver was transmitting;
  - enforced: 79 frames sent back to CAD, and 93 receptions lost.
  So the defect is present at defaults, at tens of events a run.
- A unit case (packet_validator [14], three checks) shows all three modes.
- Per radio. The LR1121 serves tiers 1 and 2 from one chip, which is not modelled.
- Default unchanged.

*2026-10-04, `--halfDuplexChip` (G84).* Under `--halfDuplex` 1 or 2 and `--radioBasis=lr1121`,
each node's 868 MHz and 2.4 GHz MACs are paired as one chip (`CaTblMac::SetChipSibling`).
The half-duplex rules then read both bands:
- a frame due while the other band's frame is on air is counted (1), or sent back to CAD
  until that frame ends (2);
- a reception that overlaps the other band's transmission is counted (1), or lost (2).
The UWB radio is a separate chip (DW3000) and is not paired. FATAL on the SX basis, which is
two chips, and without `--halfDuplex`.
- *Measured,* G84 (seed 7, 900 s, defaults, the LR1121 basis, 10 chips):
  - count only: 115 frames came due while the other band was transmitting, against 56 over
    the radio's own frame. 193 receptions overlapped the other band's transmission alone,
    against 75 that overlapped the radio's own. Every output is byte-identical to
    `--halfDuplex=1` without the flag.
  - enforced: 98 frames waited for the other band and 82 for their own (180 sent back to
    CAD), and 224 receptions were lost.
  **On one chip, the other band causes more half-duplex conflicts than the radio's own.**
- A unit case (packet_validator [17], three checks) shows the per-radio behaviour and both
  modes per chip.
- Not modelled: one LR1121 listens on one band at a time. A per-chip receive schedule would
  decide which band a node can hear in each instant. That is a larger change to every
  node's reception, and is not built.
- Default unchanged. Not in the preset: `--halfDuplex` is not either (owner decision 3).

### N.7 PCS does not fit the byte a table entry and a beacon give it

NW-9 carries the producer's PCS in its entry, quantised 0..255 over [0, 1], the same mapping
as the C4 request terms and the 1-byte pcs_q DISCOVERY already bills. Under the default PCS
form PCS is not bounded by 1: values of 1.96 appear in G50's regime, and 22 of 53 answers
carried 255. A requester can therefore tell "high" from "low" but not grade within the
saturated range. This is K.8 (PCS uncalibrated) seen from the wire. `--pcsForm=calibrated`
(DC-6) is where a bounded score comes from. Open, with CAL-02.

### N.8 What `--arbitrationV2` costs and decides

NW-5 (2026-10-03, G51) implements Network sect 5's arbiter. Measured in G51's regime (five
subjects, four finders converging, URGENT queries every 30 s, `--grantGatedUwb`, seed 7,
1 200 s):
- **Every anchor that hears a UWB request it has no reach evidence for answers DENY.**
  That is 2 872 out-of-range refusals in 1 200 s, all from gateways too far away for UWB,
  as the plan specifies ("answers DENY with reason out-of-range"). Each is a frame on 2.4
  GHz. Silence would cost nothing on the air; the plan chose an explicit answer. Open.
- **An out-of-range refusal does not settle the request at the node.** It was first built
  as final, and under NW-7's first-verdict rule a far gateway's DENY then cancelled
  requests a nearby finder would have granted. Tag 0 confirmed 5 against 29 under C4
  before this was changed. It is now non-final: MC-1's timeout retries the request, and
  only exhausted retries end it.
- **A request queued by two anchors.** A broadcast request can sit in several queues.
  The first build read the second anchor's queued verdict as a drop: the subject cleared
  its pending state, re-requested every cycle, and missed both grants from the queue.
  Queued requests are now tracked per anchor, and dropped only when every anchor holding
  one drops it. Two anchors can still grant the same request from their queues; the second
  grant is ignored, its slot is held until it expires, and NW-6's gossip of the queue is
  what would reconcile it.
- **Most requests time out.** Tag 0: 138 requests, 8 confirmed, 129 timed out. The NW-4
  hook escalates whenever an URGENT query arrives, and with no anchor in UWB reach no
  arbiter with evidence answers. Under C4 every gateway granted, so the node believed it
  held a slot nothing could serve. The evidence gate (off in G51's regime, on in the
  preset) is what keeps the hook out of places without UWB.
- OURS, stated in code and help: T_batt's normalisation (e = 0.05), the 10 s evidence
  window, the 30 s queue lifetime, the 29.5 m 2.4 GHz proxy for UWB reach (this channel
  model's UWB r50), URGENT = priority byte 1, and finders as arbiters.

### N.9 Queue gossip is built and rarely needed in the five-subject regimes

NW-6 (2026-10-03, G52) gossips the --arbitrationV2 queue and extends the lower-id
tie-break to it. Two arbiters holding the same request is what it settles, and in this
scenario that is rare. Fourteen probe runs varied seeds, slot holds (10, 30, 60 s), finder
counts (4, 6, 8) and converging finders; queue items reached another arbiter in three of
them, and one (seed 1, 1 800 s) yielded. Two reasons, both measured:
- Without digests, finders never learn tag 0's entry and stand at their spawn points, so
  no arbiter is in range of another. G52's own gossip log shows queue items reaching only
  field nodes in such runs.
- Five subjects walk apart. Two arbiters both have UWB-reach evidence for the same subject
  and both hold slots only when subjects and finders cluster.

So the mechanism's reachability is shown in the packet validator ([12]: a double grant
and a double queue between two arbiters, settled by gossip frames). G52 shows the
scenario wiring, and one justified yield. A clustered team -- the spec's "five-person
search" -- would exercise it; no flag places the subjects together today.

Also OURS, or a consequence of the rules:
- The queue item layout (4 bytes: target, U byte as U/4 over 0..255, queued-for byte).
- Finders gossip only over --meshLinks=all, because the gateway pair class places the
  transmitter at a 15 m surveyed mast. They are unbilled like everything a finder does.
- Finder ids (501+) are above every gateway's (101+), so under "the lower id defers" a
  finder always keeps a contested request against a gateway. The rule is the spec's; the
  id assignment makes the outcome systematic.

### N.10 What `--requesterEscalation` decides that the spec does not

TA-2 (2026-10-03, G57). Transport sect 4: a requester that sees a low-precision result
drives escalation for its target, routing the request to an anchor in the target's fresh
neighbour set. Measured in G57's regime (G47's converging finders, five subjects, seed 7,
1 200 s): 54 requests, 5 sent, 4 granted, 4 accepted.
- **The request reaches the arbiter instantly and unbilled.** The base station hands it to
  the arbiter's MAC directly. No frame carries it across the mesh: routing a frame to a
  named anchor is NW-2's (routing per subject). Only the arbiter's on-behalf GRANT is a
  frame, billed like any GRANT.
- **The neighbour set is one arbiter, named by the target.** The target's entry carries the
  id of the arbiter it last had UWB-reach evidence with: a UWB exchange, or a 2.4 GHz range
  under 29.5 m, within 10 s. That is the NW-5 evidence rule (N.8), and the 10 s window is
  OURS. The id travels in memory with the entry and is not serialised or billed (2 bytes
  if it were). A list would serve the spec's wording, but a requester routes to one anchor,
  and it cannot check the list either way.
- **Most requests are unroutable.** 49 of 54 found no arbiter named, because the target had
  no fresh reach when it published. Those requests are not sent. The plan's review ruled
  out the nearest gateway, and G57's fixture N3 fails a request routed there.
- **Every clean answer from a node not on UWB asks.** The rule compares the PCS in the
  delivered entry with the 2.4 GHz up-threshold. That PCS is a byte over [0, 1] (N.7), and
  under the default PCS form the thresholds (1.55 to 2.30) lie above anything the byte can
  hold. So the test always passes, and only the per-target rate limit (one request per
  `--arbSlotHoldS`, OURS) spaces the requests. `--pcsForm=calibrated` (DC-6, CAL-02) is
  what would make the comparison mean something.
- **Only the base station asks.** TA-1b's finder sessions do not submit requests; that is
  not built. Open.
  - *2026-10-04:* built, `--finderRequesterEscalation` (G64). A finder's session asks on the
    base station's rule. A finder is itself a UWB arbiter (NW-5), so when it holds reach
    evidence of the target it scores the request in its own queue, and no frame is needed.
    Otherwise it asks at the arbiter the target's entry names, as TA-2 does, and with none
    the request is unroutable. In G64's regime: 113 requests, 2 own, 3 named, 108
    unroutable; all 5 sent were granted.
  - The OURS choice: the "own queue first" route. The plan said "its own arbiter when it
    holds UWB, else the nearest gateway's via the mesh", and the plan's review had already
    ruled out the nearest gateway for TA-2.
  - The named route stays instant and unbilled, as below. The TA-2 line's "at the targets
    accepted" counts every on-behalf grant a target took, finders' included.
- At the target, an on-behalf grant confirms a pending request of the node's own.
  Otherwise it is the node's escalation 2.4 GHz -> UWB on a hybrid arm, effective the next
  cycle. It is refused on 868 MHz (never a jump to UWB) and on a static arm. Both outcomes
  are counted. In G57 none were refused.

*2026-10-04, `--requestOverMesh` (G81; register row 52).* The request no longer reaches a
finder arbiter instantly and unbilled. It travels as an on-behalf ESC_REQUEST on 2.4 GHz, the
radio arbiters take requests on.
- **The base station's request.** A gateway arbiter is still reached over backhaul, as before:
  the base station and the gateways are wired. A finder arbiter is reached over the air, from
  the gateway that heard that finder most recently in its one-hop neighbour table (ties: the
  lower id). With no gateway that hears it, the request is `unheard` and not sent.
- **A finder's named request** leaves the finder's own 2.4 GHz radio, to an arbiter it hears.
  The own-queue route needs no frame and is unchanged.
- **The frame.** It is billed to its sender. It can be lost on the channel or collide. Its
  carried `ReqSubject` names the subject, which the request's billed `requester_id(2)` already
  sizes, so the airtime is that of any ESC_REQUEST. The arbiter acts on it only on reception,
  where it is scored exactly as `SubmitRequestOnBehalf` scores a request handed to it, and the
  GRANT goes to the subject marked on-behalf. The arbiter answers the carrier with a bare ACK.
  A lost ACK makes the carrier retry, and the arbiter re-scores the retry. A carrier whose
  retries run out does not report it to its own grant callback, because the request was not
  its own.
- One hop, never relayed. OURS: the spec's `submit_to_nearest_anchor` does not say how the
  request crosses the network, and routing a frame to a named node is NW-2's.
- *Measured,* G81 (G64's regime, seed 7, 1 200 s):
  - by default: 6 requests reached the carriage step. 1 was carried (finder 503 to arbiter
    504), and 5 were unheard. The carried request was delivered 3 times, and each delivery
    was granted. After the first and the third, the arbiter's ACK collided at the carrier
    with the arbiter's own GRANT, which left the same radio at the same instant (N.6). After
    the second, no ACK reached the carrier, and events_ records none; why is not established.
    The carrier retried twice, and the arbiter re-scored each retry.
  - with `--halfDuplex=2`: 4 requests, 1 carried (gateway 105 to finder 501, for the base
    station), 1 delivery, 1 grant, and no retry.
  - Across seeds 1, 2, 3, 8 and 9 (unregistered probe), 0 to 2 requests a run were carried,
    and 2 to 6 were unheard. **Most requests to a named arbiter find no carrier that hears it.**
    The instant delivery hid that.
- A unit case (packet_validator [15], four checks) shows: the frame is billed, scored on
  reception and granted on-behalf; with half-duplex enforced, nothing is retried; by default,
  the N.6 retry; and a request to an arbiter out of reach is never scored.
- Default unchanged. In `--specProfile` since its own P6 step (N.15's 2026-10-04 row 52
  entry).

### N.11 Per-hop variance swamps a relayed leg's sigma

NW-1 step 3 (2026-10-03, G58). `--hopVarianceTerms` adds a leg's RSSI/SNR variability to its
sigma. The variability is the von Neumann sigma of its readings, converted to range by the
tier's nominal path-loss slope. Measured in G53's regime (four tags in a 400 m box, relays
chained to depth 2, seed 7, 600 s; 2.4 GHz, path-loss exponent 2.3, so slope x range =
9.99 dB):
- **The term is large.** The median leg variability is 5.5 dB (static 2.4 GHz arm) and
  6.2 dB (full arm), at a median range of 137 m. Converted, that is a median sigma_var of
  64 and 83 m (90th percentile 127 and 159 m), against the engine's raw sigma of 3.5 m. The
  relayed share of the measured tag's variance rises from 0.62 to 0.98.
- **So a relayed leg carries almost no weight.** The measured tag's RMSE barely moves
  (3.528 -> 3.494 m and 9.898 -> 9.884 m, same binary and seed). A short relay that fuses
  through the chain coasts: relay 3's error on the static arm went from 65 to 122 m.
- **Why.** The engine draws fading and NLOS independently for each transmission, so
  successive readings on a link differ by several dB even when nothing moves, and the
  statistic measures exactly that. Tiers 2 and 3 range by time of flight, so RSSI
  variability is not a term of their range error at all. The conversion is OURS: the spec
  names the term, not how to put it in metres.
- **The NLOS half rarely fires.** 16 of 1 040 scored legs were at or above 0.5, and two of
  those were admitted. The 2.4 GHz leg score is the ToF/RSSI excess against the legs' own
  pool, and per-transmission fading moves that pool as much as NLOS does.

The preset turns the flag on (plan sect 3.1). Whether it should is for CAL-02 and the
comparator arms to say; the "LoRaWAPS-style" baseline runs with it off. It is not a defect
to tune away here. Open.

*2026-10-03, DECIDED by the owner:* `--hopVarianceTerms` leaves `--specProfile`. The flag
stays, default off, unchanged. What the preset loses is a term that, where it fired, gave a
relayed leg almost no weight. At 5 km it had no population at all (N.15: no relay leg had
the three readings a variance term needs). The conversion of RSSI variability into a range
sigma for time-of-flight tiers is still OURS and still open. A tier-aware form, or none on
ToF tiers, would be its own flag.

### N.12 Routing subjects: what `--fixRoutingSubjects` decides, and the breach it replaces

NW-2 (2026-10-03, G59). Measured in G59's regime: full arm, five measured subjects and one
plain relay, the confidence selector, seed 7, 600 s.
- **The breach.** `--fixRouting` with `--measuredSubjects` > 1 routes subjects 2..N on
  `--relayTier` whatever tier they ranged on. In G59's control, 671 of 1 204 frames on the
  air came from a subject that ranged on another tier that cycle: a second tier
  transmitting in one cycle, which sect 6 forbids. No gate ran that combination before.
  The breach still runs, warned on stderr. It is not refused, because refusing would
  change what an existing flag combination does.
- **The fix.** Under `--fixRoutingSubjects` there is one router per tier. Each cycle a node
  takes part only in the router of the tier it ranged on. Routes learned on a tier persist
  for their three-cycle lifetime while the node is elsewhere. A hop whose next hop has
  since moved tier is refused: 46 of them in G59.
- **868 MHz routes almost nothing.** A subject on 868 MHz has spent its 2.5 % duty budget
  on ranging, so its routed frames are refused by the governor (1 053 refusals, 24
  forwards, nothing delivered). No subject reached UWB in this regime, so that router had
  no participants. Neither outcome is wrong, but the per-tier routing that works is
  2.4 GHz.
- **Links are learned passively on every tier.** A node notes gateway beacons on all three
  radios whether or not it is on that tier, as the MAC's neighbour tables already do. Only
  transmission and the receive charge are tied to the cycle's tier. Whether a node on
  868 MHz can hear 2.4 GHz beacons at all is the model's existing assumption, not NW-2's.
- The row's pcs field stays 0, as neither metric reads it. The weights are exposed and
  untuned (OURS); the sweep is CAMP-SPEC's.

*2026-10-03, CLOSED by owner decision:* the breach is now refused. `--fixRouting` with
`--measuredSubjects` > 1 and without `--fixRoutingSubjects` exits 1 with the reason, where it
warned. Nothing at defaults moves (the combination needs two non-default flags), the null
control passes, and no `run_id.txt` under `results/` used it. Two gates read it:
- G59's control is now `--measuredSubjects=1` (the relays on `--relayTier`), and the old
  combination is its third refusal, with a fixture that accepts it.
- G24 can no longer turn `--fixRoutingSubjects` off under the preset, which has subjects
  and `--fixRouting`. Its efficacy run became a refusal check (R12), with a fixture.

### N.13 Case C shapes: what `--caseCRelative` decides, and how coarse they are

DC-3 (2026-10-03, G60). Measured in G54's regime: five subjects in a 4 km box, five gateways
on a 140-degree arc, finders, mesh links, the base station's batch queries every 30 s,
seed 7, 900 s.
- **0-anchor cycles are common and mostly on 868 MHz.** There were 736 node-cycles with no
  anchor range, and a peer was heard on all but 11 of them. Peer exchanges numbered 2 159,
  of which 1 759 returned a range. A node with no anchor has usually been demoted to
  868 MHz, where ranging is RSSI inversion. Peer ranges there err by about 190 m (median;
  90th percentile about 730 m) at separations of a few hundred metres.
- **So the shapes are coarse.** The 13 shapes of three or more miss the true
  configuration by about 360 m (median, after the best rotation and reflection), at a
  median cohesion of about 1.4 km. MDS reproduces its input; the input is the problem.
  G60 checks the reconstruction, not its accuracy, as the plan's verification asks.
- **Most sets never reach the base station.** Gateway tables in this model never merge a
  field node's entry; a gateway holds only its own. So a node's entry, and the peer
  ranges riding it, reach the base station only in an answer to its query (TA-1a). With
  answers every 30 s and a 10 s window (OURS), 14 sets arrived and 677 did not. A first
  build looked in gateway tables and delivered nothing. A shorter query period, or a
  window as long as the query period, would deliver more; both are choices, so they were
  not made here.
- **Missing pairs are completed by shortest path (OURS):** 34 completions over 13 shapes.
  A completion overstates its distance whenever the path bends. Three members with one
  completed pair come out collinear (lambda2 = 0).
- **The carry is billed, not modelled.** "3 bytes a range" is billed as extra airtime on
  the node's active tier when the ranges are taken, as if they rode an entry sent that
  cycle. No frame grows.

### N.14 A UWB range never improves a fix the floor can make

The MS-3 checkpoint (report/MS3_UWB_CHECKPOINT.md, 2026-10-03) failed: no UWB-delivered
fix on any seed of the preset. Two structural reasons.
- **One finder per subject at most.** `--finderTasking=roundrobin` gives each subject one
  finder; with 4 finders and 5 subjects, one subject has none. A UWB multilateration
  needs three anchors in UWB reach, and gateways are never that close. In a 750 m box
  tag 0 had two UWB neighbours on 16 of 2 160 cycles and three on none.
- **Floor-first fix selection.** When the active tier returns fewer than three ranges and
  the 868 MHz floor solves, the cycle uses the floor's set, and the active tier's ranges
  are not fused at all (`nRangesEkf` = `nAnchors` on every such UWB cycle). Case A and
  Case D on the active tier run only when the floor fails. The rule was measured as right
  for 2.4 GHz Case A against the floor (the census comment in the scenario). For UWB it
  throws away a range three orders of magnitude better than the RSSI ranges it keeps.

The remedy, not built and waiting on the owner: fuse the active tier's 1-2 ranges with the
floor's set (a flag, its own null control and gate). Open.

*2026-10-03, GEO-01 stage 2 (report/GEO01_RESULTS.md §2, P4):* the same rule costs the
subjects availability at sparse geometry. The sparse cases (Case A, two ranges) run on the
active tier only. A subject that escalates to 2.4 GHz and finds 0-1 anchors there gets no
fix, because the 868 MHz floor needs three ranges. On `static_868` the same subject stays
on 868 MHz and fixes from two ranges (75 cycles against 0 for subject 3, N8_ring seed 1).
So `static_868` beat `ca_tbl_full` on availability in every GEO-01 cell, by 0.03-0.06. Applying
the sparse cases to the floor's set as well would be part of the same remedy.


*2026-10-04, the remedy built (owner decision: a flag, then a registered campaign):*
`--fuseFloorActive` (G63). When the active tier has fewer than three ranges and the floor
ranged, the fix set is the union: the active tier's ranges, relays included, then the
floor's. Step()'s sparse cases act on it below three. The floor alone at three or more keeps
the old path. Tag 0 and every measured subject. What it decides, each OURS:
- **A union holding active ranges is labelled with the active tier** in the traces. The
  cycle used them, and they are the precise ones. This overrides the rule written above the
  fix selection, that each cycle's fix comes from one tier, which is the point of the
  remedy. So a "UWB fix" under the flag can hold 868 MHz ranges. `fusefloor_*.csv` says
  which, and how many of each.
- **Under `--subjectRelayChain`, a union of three is a fix on direct ranges** (the subject
  holds), and relays may complete a shorter union.
- **TDoA still runs only on a pure floor set** of three or more.

In G63's preset runs (seed 7, 900 s):
- the endgame formed 666 unions, 91 of them on UWB, with 19 UWB-delivered fixes against 0
  without the flag;
- at 5 km it formed 872, of which 644 had no active range and a short floor, the case
  GEO-01 found.

Whether the preset takes it is FUSE-01's registered rule, not this entry.

*2026-10-04, FUSE-01 (report/FUSE01_RESULTS.md):* it does.
- **Availability:** +0.118 at 5 km and +0.127 in the endgame. `ca_tbl_full` is now above
  `static_868` at 5 km.
- **UWB-delivered fixes:** on 20 of 20 endgame seeds, 552 of them. 538 are fused sets,
  labelled UWB by this flag's rule.
- **The cost:** tag 0's endgame CEP95 is 8 % worse on average (interval to +18 %, P4 failed),
  and subjects spend more energy on UWB.
- The registered rule adopted it, and the preset sets it since then. CLOSED.

*2026-10-04, REOPENED by FUSE-01b (report/FUSE01B_RESULTS.md).* FUSE-01 ran on a preset in
which subjects ranged finders at their true positions (N.21). Re-measured with that closed:
- availability still rises (+0.116 at 5 km, +0.120 in the endgame);
- `ca_tbl_full` with the fuse is still above `static_868` at 5 km (+0.036);
- UWB-delivered fixes come on all 20 endgame seeds;
- but tag 0's endgame CEP95 is 13.7 % worse on average, over the registered +10 % bound.

So the registered rule does not adopt it, and the preset drops it. The remedy works on
availability and fails on endgame accuracy. Two calls are open, both for the owner:
- adopt it anyway;
- try a narrower variant: fuse only when the floor is short. That is the 5 km gain, and
  the 5 km CEP change was +2.6 %.

*2026-10-04, the call (owner call delegated, DESIGN_DECISIONS §9):* the narrower variant,
decided by a registered campaign (FUSE-02) with FUSE-01's metrics and adoption rule.
`--fuseFloorShort` (G85) narrows `--fuseFloorActive`: the union is formed only when the
floor has fewer than three ranges. A floor of three or more is the old floor-first path.
- G85 (the 3-gateway preset, seed 7, 900 s): the narrowed fuse formed 414 unions in the
  endgame and 506 at 5 km, none with a floor of three or more. The full fuse formed 729 in
  the endgame, 302 of them with a floor of three or more.
- Its cost, read from the same lines: the endgame's 1-2 range UWB sets are fused only when
  the floor is short (38 UWB unions against 63), so fewer UWB ranges reach a fix (1 against
  2 fixes using UWB ranges, single seed).

*2026-10-04, FUSE-02 (report/FUSE02_RESULTS.md): CLOSED without a fuse.* On the finished
preset the narrowed fuse raises availability (+0.105 at 5 km, +0.127 in the endgame) and
brings UWB-delivered fixes to 15 of 20 endgame seeds, but tag 0's 5 km CEP95 is worse by a
mean +113.9 % per seed, over the registered +10 %. The preset sets no fuse. Both variants
were measured by registered campaigns and both fail the accuracy bound: FUSE-01b on the
endgame, FUSE-02 at 5 km.

### N.15 The preset: what `--specProfile` sets that the plan's table did not say, and its zero populations

P6 (2026-10-03, G24). `--specProfile` sets 68 flags. It differs from the plan's §3.1 table
in these ways, each forced by the build:
- `--sparseCaseA` is left out. It is FATAL together with `--sparseInStep`, which replaces
  it.
- `--relayVarBudget=24336` ((156 m)^2, G17's value, OURS) is added. With A2's budget at 0
  the chain is inert ("budget 0.0 m^2" in the first probe).
- `--identityQueryPeriodS=30` (OURS) is added. `--queryV2` is FATAL without a query
  period.
- `--fixRoutingSubjects`, `--hopProvenance`, `--reversePathHop`, `--requesterEscalation`
  and `--sessionPreciseOnGrant` were built after the table was written, and are in it.
- **Not yet in it:**
  - `--radioBasis=lr1121` (SY-2: the LR1121 datasheet, which needs poppler-utils or the
    owner's tables);
  - ~~the calibrated PCS~~: in it since CAL-02 (`--pcsForm=calibrated`, weights
    (0, 1.92, 1.08) and five thresholds; report/CAL02_RESULTS.md, N.16).
- *2026-10-03:* the geometry is now in it: `--nGateways=8`, a ring, GEO-01 stage 2's
  registered fallback. No candidate met the criterion (report/GEO01_RESULTS.md). The
  preset with it reproduces the GEO-01 N8_ring seed-1 cell byte for byte.

G24 runs the preset (5 km), its endgame variant (750 m box, finders converging; the
owner's decision after MS-3), the last-gasp run, and the preset with one flag off per
mechanism. Every efficacy run reads 0, the preset reproduces its own flags byte for byte,
and the refusal fires. But **six mechanisms have a zero population**, and G24 lists each
as FAIL:
- **Case A and Case B fixes.** Floor-first selection (N.14): the 868 MHz floor solves
  whenever the active tier has fewer than three ranges, so the sparse cases are tried only
  when it does not. That was once or twice a run, refused as degenerate each time.
- **UWB-delivered fixes and sessions reaching LOCATED_PRECISE.** N.14 again: at most one
  finder is in a subject's UWB reach, and a single UWB range loses to the floor. In the
  endgame, 6 grants were confirmed and no UWB fix formed. PRECISE needs the delivered
  entry to name a grant the node still holds, and its tier has already fallen back by
  then.
- **Fixes at hop depth 2.** The relay chain (L.1.2) runs for plain C5 relays. Under the
  preset all five field nodes are measured subjects, which step through the MS-1 pipeline
  (N.3), so the chain never steps a short relay ("short relays stepped 0" in every run).
  Depth 1 appears in the endgame: 243 fixes.
- **Grant tie-break verdicts.** Grant gossip runs among the gateways on tier 1, while
  finders make 27 of the 31 grants. No two anchors granted the same request, so there was
  never a WIN or DEFER.

Each needs a change to the estimator or the network, not a setting: the N.14 fusion, the
relay chain for subjects, and finders taking part in grant gossip. They wait on the owner,
and G24 stays FAIL until they are made or the owner accepts the zeros. Open.

*2026-10-03, with GEO-01's ring (8 gateways):* the zero set moved. It is still six, and
they are populations of a sparse geometry, not defects of a mechanism:
- **Back:** Case B fixes (2 in the main run) and sessions reaching LOCATED_PRECISE (4 in
  the endgame, where the ring's gateways now sit 450 m from the centre and 10 grants were
  confirmed).
- **Still zero:** Case A, hop depth 2, grant tie-break verdicts, UWB-delivered fixes.
- **Newly zero at 5 km:**
  - triggered updates: no large correction fired;
  - per-hop variance terms: 3 relay legs reached admission, and none had the three
    readings a variance term needs. With the old default grid the subjects met often
    enough for both.

*2026-10-03, with CAL-02's calibrated PCS:* five zeros. Grant tie-break verdicts appear:
the calibrated thresholds move when subjects ask for UWB, and two anchors now granted one
request. The other five stand: Case A, triggered updates, hop depth 2, per-hop variance
terms, UWB-delivered fixes.

*2026-10-03, the routing weights (owner decision):* the preset sets CAMP-SPEC's registered
sweep pick, `--routeAlpha=0 --routeBeta=0 --routeGamma=1 --routeSlack=1` (82 settings). It
reproduces the sweep's `D_route_a0_b0_g1_s1` seed-1 cell byte for byte (37 files).
- **One choice is OURS.** The weights need `--fixRouting`, and a weight given without it is
  refused. A weight the preset applied is exempt: with `--fixRouting=false` given
  explicitly, as CAMP-SPEC's single-hop cells do, the preset's weights are unused, not
  refused. G24 runs that shape (x_froff) and requires exit 0.
- **The zero set moved, still five.** The routes changed, so the channel did, and every
  magnitude moved with it (rule 8).
  - Case A fixes are back: 1 in main.
  - Grant tie-break verdicts are zero again in the endgame: 0, where CAL-02's preset gave 2.
  - Both populations are one or two events in G24's single seed.
  - The five zeros: triggered updates, hop depth 2, per-hop variance terms, grant tie-break
    verdicts, UWB-delivered fixes.

*2026-10-03, `--hopVarianceTerms` out of the preset (owner decision, N.11):* 81 settings. G24
no longer asks for its population. It checks instead that the preset neither sets the flag
nor prints its NW-1 line (NOHV). Still four zeros, one of them new:
- triggered updates, hop depth 2 and UWB-delivered fixes, as before;
- requester escalations accepted in the endgame. No request was granted: 2 refused and 44
  unroutable, where the routing-weight preset had 1 accepted.
- Grant tie-break verdicts are back (1).

Like the moves before it, these are populations of a few events in one seed.

*2026-10-03, SY-2:* the preset sets `--radioBasis=lr1121` (82 settings). The same four zeros.

*2026-10-04, `--subjectRelayChain` (N.18; owner decision: preset entry if it shows a
population):* the preset sets it (83 settings).
- **Hop depth 2 has a population:** 137 of tag 0's fixes in the endgame, where subjects
  fused through the chain 39 times; with the flag off, 0.
- **A preset-applied `--subjectRelayChain` is unused, not refused,** when `--relayChain` is
  turned off explicitly, as the routing weights are with `--fixRouting`. Otherwise
  CAMP-SPEC's single-hop command line would be refused.
- **Case A and Case B fixes read 0 at 5 km,** where they were 1 and 3. The subjects' chain
  exchanges at 5 km are few, and none is admitted, but they are transmissions: the channel
  moved, and with it these one-event populations (rule 8).
- **The five zeros:** Case A, Case B, triggered updates, UWB-delivered fixes, requester
  escalations accepted.

*2026-10-04, `--fuseFloorActive` (FUSE-01's registered rule, N.14):* the preset sets it
(84 settings). It reproduces FUSE-01's `main_on` and `end_on` seed-1 cells byte for byte
(72 files each).
- **Three zeros are filled:** UWB-delivered fixes (19 in the endgame, 0 with the flag off;
  most are fused sets, N.14), requester escalations accepted, and Case B (1).
- **Two zeros remain, both tag 0's at 5 km:**
  - Case A fixes. Tag 0's census reads `d.fixKind`, and in G24's seed tag 0 never solved a
    two-gateway set.
  - Triggered updates. The large-correction trigger never fired for tag 0; subjects do not
    run it at all (N.3).

*2026-10-04, `--finderRequesterEscalation` (decision 8, both requesters; TA-1b):* the preset
sets it (85 settings). Probes at 900 s found granted finder requests in the endgame on every
seed tried (1-3 a run), and none at 5 km, where all were unroutable.
- In G24 the finders' requests have a population: 1 granted in the endgame, 0 with the flag
  off.
- **Requester escalations accepted is zero again.** The base station's 37 requests were all
  unroutable. The finder's one grant reached its target while the target was on 868 MHz,
  and the target refused it (`obo_refuse`, as the rule says). One event, one seed.
- **The three zeros:** Case A fixes, triggered updates, requester escalations accepted.
- A preset-applied `--finderRequesterEscalation` is unused, not refused, when
  `--finderSessions` or `--requesterEscalation` is turned off explicitly. G24's
  requesterEscalation efficacy run does exactly that.

*2026-10-04, `--subjectEdgeUplink` (SY-1 for every subject; decision 4):* the preset sets it
(86 settings). The subjects' uplink has a population at 5 km: 189 records in G24's main run,
0 with the flag off. A preset-applied value is unused, not refused, when
`--edgeUplinkRanges` is turned off explicitly. The same three zeros.

*2026-10-04, `--subjectFinderPseudoAnchor` (N.21; MS-1's "finders as pseudo-anchors" for the
subjects too):* the preset sets it (87 settings). No node in the spec configuration now
ranges a finder at its true position, except tag 0 when it holds no entry (N.21, open).
- In G24: subjects' finder ranges on reported positions 2 353 in the endgame, 0 with the
  flag off.
- Tag 0 holds 2.3 finder entries a cycle at 5 km, against 1.9 before (the subjects'
  staggered questions bring more answers).
- **Two zeros remain:** triggered updates, and grant tie-break verdicts (0 again; 1 before).
  Case A fixes (1) and requester escalations accepted (1) are back. These are the
  single-seed flips N.19 describes.
- Subject results measured before this (GEO-01, CAL-02, CAMP-SPEC, FUSE-01) carry the
  oracle. FUSE-01b re-measures FUSE-01 without it.

*2026-10-04, `--fuseFloorActive` out again (FUSE-01b's registered rule):* FUSE-01b
(report/FUSE01B_RESULTS.md) repeated FUSE-01 with the subjects' finder oracle closed. Tag 0's
endgame CEP95 was 13.7 % worse with the fuse, against the rule's +10 %, so the preset drops
the flag (86 settings). It stays a flag, and N.14 is reopened for the owner.
- **Two populations that came with the fuse are zero again** in G24's endgame run:
  - UWB-delivered fixes: 0, as FUSE-01b's off arm had on every endgame seed.
  - Sessions reaching PRECISE: 0. Under the preset a session is precise on a result whose
    entry carries a confirmed UWB grant (`--sessionPreciseOnGrant`, TA-3). Tag 0 (target
    m1) had 6 grants confirmed, but no result that reached a session carried one in this
    seed. Why this population depended on the fuse is not established: FUSE-01 found tag
    0's tier occupancy unmoved by it.
- **Finder requests granted is zero.** One request was routed to a named arbiter and
  refused; 50 were unroutable. It was 1 before, and is the kind of single-event flip N.19
  describes, as are Case A fixes (0, 1 before) and grant tie-break verdicts (1, 0 before).
- **The five zeros:** Case A fixes, triggered updates, UWB-delivered fixes, finder requests
  granted, and sessions reaching PRECISE.
- Removing the fuse changes what is transmitted, so G24's other counts moved too. Under rule
  8 only the control-flow claims above are drawn from them.

*2026-10-04, `--finderPseudoAnchorStrict` (N.21, tag 0's half):* the preset sets it (87
settings).
- In G24: tag 0's finder ranges dropped, 221 in the endgame, 0 with the flag off.
- **Two zeros remain:** triggered updates and UWB-delivered fixes.
- Case A fixes (4), finder requests granted (3) and sessions reaching PRECISE (4) are back,
  the single-seed flips N.19 describes. The channel moved with the flag, so these are not
  the flag's effect.
- A preset-applied value is unused, not refused, when `--finderPseudoAnchor` is turned off
  explicitly.

*2026-10-04, `--digestVizOutputs` (M.4):* the preset sets it (88 settings), so the sidecar
digests the visualiser files the preset writes. Every G24 POP and EFF line is identical to
the run before it (three seeds since N.19). The same two zeros remain.

*2026-10-04, row 55 (92 settings):* the preset gives every subject tag 0's TDoA, NLOS
classifier, integrity witnesses and large correction.
- **Tag 0's populations are now read from tag 0's own lines.** `num()` sums every match, so
  `solves OK` and `fed to PCS` would otherwise have absorbed the subjects' lines.
- **Four new populations,** each with an efficacy run, over seeds 7/8/9:
  - subjects' TDoA solves 14+9+22;
  - scores fed to PCS 99+133+83;
  - witness evaluations 437+1 105+730;
  - large corrections 0+1+1.
- **The two zeros changed with the channel.** Tag 0's triggered updates are now 0+0+1. Grant
  tie-break verdicts are 0+0+0 (1+1+0 before). The zeros: grant tie-break verdicts and
  UWB-delivered fixes.

*2026-10-04, row 52 (93 settings):* the preset sets `--requestOverMesh` (N.10, G81), so no
requester's request reaches a finder arbiter without a frame under `--specProfile`.
- **A new population,** with its efficacy run: carried requests heard at arbiters, endgame,
  5+0+4 over seeds 7/8/9. At 5 km none was carried in those three seeds: every request
  there was unroutable before the carriage step.
- Requester escalations accepted 4+6+1 (3+8+2 before), finder requests granted 2+7+0
  (2+8+1), sessions reaching PRECISE 4+1+4 (4+1+3). The channel moved with the flag, so
  these differences are not the flag's effect (rule 8).
- The same two zeros: grant tie-break verdicts and UWB-delivered fixes.
- A preset-applied value is unused, not refused, when `--requesterEscalation` is turned off
  explicitly.

*2026-10-04, channel fidelity (96 settings; owner call delegated, DESIGN_DECISIONS §9):* the
preset sets `--halfDuplex=2`, `--halfDuplexChip=true` and `--collisionBothLost=true`. The
spec puts 868 MHz and 2.4 GHz on one LR1121 die, a LoRa transceiver is half-duplex, and the
capture rule applies to both frames of a collision.
- **Three new populations** at 5 km, seeds 7/8/9, each with its efficacy run:
  - frames sent back to CAD 267+303+197;
  - receptions lost to the other band 246+257+176;
  - collisions against a completed frame 50+56+39.
- **The two zeros changed with the channel.** Grant tie-break verdicts are back (1+0+1).
  Carried requests heard at arbiters fell to 0+0+0 (5+0+4 before): every named request in
  the endgame found no carrier that hears its arbiter (3 and 5 unheard in seeds 7 and 8).
  The zeros: UWB-delivered fixes and carried requests heard at arbiters. Both populations
  are single digits, the case N.19 describes.
- Every preset number measured before this is superseded by the final campaign
  (DESIGN_DECISIONS §9).
- A preset-applied `--halfDuplexChip` is unused, not refused, when `--halfDuplex=0` or
  `--radioBasis=sx` is given explicitly.

*2026-10-04, the spec's geometry (97 settings; owner call delegated, DESIGN_DECISIONS §9):*
the preset takes `--nGateways=3 --gwLayout=star` (N3_star), in place of N8_ring. Register
row 56 is CONFORMANT.
- **The zeros changed with the geometry:** grant tie-break verdicts and UWB-delivered fixes
  again (0+0+0 each). Carried requests heard at arbiters are back (3+0+0).
- At 5 km, seeds 7/8/9: tier-1 TDoA solves 5+1+0, Case A fixes 0+0+2, frames sent back to
  CAD 277+252+184.
- **CAL-02's PCS weights and thresholds were fitted on N8_ring.** They are now applied off
  the geometry they were fitted on. CAL-03 re-fits them by CAL-02's procedure (DESIGN_DECISIONS
  §9).
- G24's self-test P1 zeroes TDoA in seeds 8 and 9 and keeps seed 7's, since seed 9 now has
  none.

*2026-10-04, `--pcsForm` given explicitly under the preset (CAL-03's prerequisite):* the
preset's calibrated weights and thresholds are now unused, not applied, when `--pcsForm` is
given with a form other than `calibrated`. Before, `--specProfile --pcsForm=legacy` compared
the legacy score with CAL-02's thresholds (`pcsThrUp868` 3.0 among them): neither form, and
the configuration CAL-03 must generate its data in. An explicit threshold or weight still
wins. G24 checks it (PCSL) on a 30 s run, with a negative fixture.

*2026-10-04, CAL-03 adopted (97 settings; report/CAL03_RESULTS.md):* the preset's eight PCS
values are CAL-03's, re-fitted on the finished preset by CAL-02's procedure: weights
(2.995, 0, 0.005), thresholds up 1.642 / 1.377 / 1.679 and down 1.542 / 1.880. G24: the same
two zeros; EQUIV, FILE and PCSL pass.

*2026-10-04, CAMP-FINAL (report/CAMP_FINAL_RESULTS.md §4; measured after the registered
analysis, not a registered prediction):* the integrity check still fires on most preset
fixes with no fault injected. `ca_tbl_full`, tag 0, SUSPECT over fix cycles, seeds 1-20:
- A_main (5 km): 5 131 / 6 624 (0.775; per seed 0.21-0.93).
- B_end (endgame): 13 666 / 14 106 (0.969; per seed 0.95-0.98).
- C_n8 (N8_ring): 10 233 / 10 974 (0.932; per seed 0.86-0.96).

So the fault matrix's integrity precision (0.12-0.31) is close to the share of fixes inside
the fault window: the check is not separating the faults. Not changed here: a different
threshold or eligibility rule is an engine change for its own registered campaign.

*2026-10-05, the cause found (N.26 fix 3; single seed, not a result):* under the preset the
check's distance is **not chi-square scaled**. `--mahalUseR=false` takes S = P_prior alone,
leaving out the measurement covariance, so a test point with tens of metres of error is
judged against an EKF that believes in about a metre. `ca_tbl_full`, seed 7, 900 s, fault-free,
tag 0's eligible fix cycles:

| run | distance p50 / p90 / p99 | flagged |
|---|---|---|
| endgame, preset | 37 244 / 375 938 / 6.4e7 | 329 of 351 |
| endgame, `--mahalUseR=true` | 2.85 / 12.3 / 27.1 | 56 of 345 |
| 5 km, preset | 173 363 / 5.8e6 / 5.2e11 | 103 of 126 |
| 5 km, `--mahalUseR=true` | 1.40 / 6.7 / 13.8 | 3 of 126 |

A chi-square 2 DOF distance has p50 1.39 and p99 9.21. The correctly specified form
(S = P_prior + (J'R^-1 J)^-1, which already exists as `--mahalUseR`) is close to that at 5 km
and about 2-3x inflated in the endgame. So the fix is `--mahalUseR=true` first. Then
`--integrityChi2` is fitted on fault-free calibration seeds for what remains: the
registered campaign PREREG_FIXES_N26 (HANDOFF_2026_10_05 sect 4).

*2026-10-05, FIXES-N26 (report/FIXES_N26_RESULTS.md sect 3; registered):* with
`--mahalUseR=true` the fault-free distance still has a heavy tail. Over 20 calibration seeds
the p99 is 6 521 at 5 km and 582 in the endgame, and the fitted threshold is 1 992.9. At that
threshold the false alarms are gone (SUSPECT 1.6 % and 0.5 % of fault-free fixes), but so is
detection: recall under the injected faults is 0.009-0.031. **Open:** the covariance the
check uses understates a minority of fixes' error. *Hypothesis, not established:* NLOS ranges
and finder pseudo-anchor positions whose error is not in R. No threshold fixes that.

### N.16 At 5 km the covariance trace ranks error backwards

CAL-02 (2026-10-03, report/CAL02_RESULTS.md). Under the preset at 5 km, ρ(−traceSigma,
error) over tag 0's fix cycles is +0.315 on the held-out seeds: a smaller trace goes with
a larger error. The facts behind it, read from the 40 seeds:
- 98 % of the fixes are 868 MHz floor fixes, and nearly all are SUSPECT, so DC-7 fuses
  almost every one at R × 4.
- Within the 868 MHz fixes the trace still ranks error backwards (+0.22).
- In the endgame (2.4 GHz fixes, a 750 m box) it ranks error correctly (−0.53 overall,
  −0.55 within 2.4 GHz).

**The consequence.** CAL-02 fitted the weights where the trace is least informative. FIT-R
wanted a negative trace weight, and the clamp to non-negative weights dropped it, leaving
(0, 1.92, 1.08). The calibrated score then "beats" the inverted control by the registered
test, while ranking error only weakly (ρ = −0.10).

**Not established:** why the RSSI-ranged, mostly-SUSPECT fixes invert the trace. Candidates
are:
- range-proportional σ near gateways;
- DC-7's inflation applied to almost every fix;
- the integrity check firing on nearly every preset fix (N.15's populations).

Each would need its own measurement. Open, for the owner, together with N.14.

*2026-10-04, CAL-03 (report/CAL03_RESULTS.md):* at the spec's three gateways the trace ranks
error the right way at 5 km (held-out ρ(−traceSigma, error) −0.281), and the re-fit keeps it
(weights (2.995, 0, 0.005)). So the inversion is a property of the eight-gateway ring CAL-02
was fitted on, not of the preset as it now stands. The causes listed above are not
established; the final campaign reports the correlation per configuration.

### N.17 What `--radioBasis=lr1121` decides that the datasheet does not

SY-2 (2026-10-03, G61). The currents come from Semtech's LR1121 datasheet, DS.LR1121.W.APP
Rev 2.0 (Dec 2023), sect 3.4.1, Tables 3-4, 3-5 and 3-6, read from the PDF. Two
distributors' copies (sha256 `ede17ac3...` and `f36bcf2d...`) carry the same tables; both are
kept outside the repository in `~/catbl_work/datasheets/`. The choices:
- **The revision.** Semtech's product page lists a datasheet dated 2025-04-26. Its download
  is a script-driven viewer that would not serve the file, and a Rev 2.1 mirror is behind a
  browser challenge. Rev 2.0 is the one read, so it is the one cited. A later revision
  could move a figure.
- **TX at 2.4 GHz:** 26 mA, the +13 dBm row. The scenario transmits 12.5 dBm; the table
  has +13 and +10 dBm. Taking the setting that delivers 12.5 dBm is OURS.
- **RX:** the RxBoosted figures, 7.8 mA (sub-GHz, 125 kHz) and 7.5 mA (2.4 GHz, 812 kHz,
  the LR1121 setting nearest the scenario's 800 kHz). The SX1262 profile was boosted too,
  and the sensitivity tables assume it.
- **CAD:** at the RX current. The datasheet gives no CAD figure; the SX1262 profile's
  "CAD draws RX-equivalent current" is kept. OURS.
- **Idle and sleep:** STBY_RC (1.25 mA) and SLEEP with the RC-based RTC, no RAM retained
  (1.6 µA), the counterparts of the SX profiles' choices.
- **Timing:** CAD duration, turnaround, wake-up, guards and timeouts are not tabulated. They
  are kept from the SX profiles, so a basis change moves currents only. That is what makes
  G61's ratio check exact; it is not a claim that the LR1121's timing equals the SX parts'.
- **What it changes beyond energy.** At defaults, nothing (G61: 6 arms and 6 traces, no
  non-energy value moved). Under `--specProfile` energy feeds the escalation request's
  battery term, and so arbitration. G24's populations at 82 settings: the same four zeros
  as before.
- **Seen while building G61:** `subject_summary.csv` carries only the tx and sleep buckets
  of each tier, not rx, CAD or idle. So a subject's energy can be checked only through
  those buckets and the tier totals. Recorded, not changed: adding columns would change the
  file every subject run writes.

### N.18 What `--subjectRelayChain` decides that the plan does not

2026-10-04, G62; the owner's decision of 2026-10-03 to build it behind a flag. Measured
subjects stepped through the MS-1 pipeline (N.3) and never ranged another node, so their
depth stayed 0. A range through a subject was then depth 1, and with every field node a
subject depth 2 could not arise (G24's zero). The flag runs L.1.2's short-relay exchange for
subjects. The choices, each OURS:
- **The tier is the subject's active tier,** not `--relayTier`. A subject escalates, and it
  transmits on one tier a cycle (sect 6), which pays for the exchange.
- **Never on 868 MHz.** A1 refuses every relayed range on tier 1, so a subject on 868 MHz
  makes no exchange. A first build did make them, and all 21 in G62's hybrid run were
  refused and billed.
- **A holder must be awake on that tier:** its active tier, or 868 MHz while a hybrid arm
  keeps the floor. A sleeping radio does not answer (NW-0's rule).
- **Holders are nodes stepped earlier in the cycle with a fix:** plain relays and lower-id
  subjects. Tag 0 steps after every subject, so it is never one.
- **Relayed ranges only complete a full set.** They join the active set only if it then
  has three or more. The sparse cases never take one, and the floor's 868 MHz ranges are
  never mixed with them (the fix selection's rule; N.14's flag changes that).
- **Depth is carried across cycles,** as L.1.2's is. A subject re-grounds only on three
  direct ranges.

**Measured.**
- G62's regime (static_2p4, 200 m box, four subjects, 600 s): 4 subject fuses at depth 1,
  and 16 of tag 0's fixes at depth 2.
- In the hybrid arm of the same regime, no exchange. On 2.4 GHz the floor solves, so the
  subject holds a fix; on 868 MHz A1 admits nothing (554 short subject-cycles).
- Under the preset (900 s, seeds 7, 1 and 2; the preset sets the flag since 2026-10-04):
  - at 5 km, no admitted exchange: subjects are kilometres apart;
  - in the endgame, subjects fused through the chain 39-67 times a run, and tag 0 had 50,
    137 and 183 fixes at depth 2.

### N.19 G24 reads one seed, and several of its populations are one or two events

G24 decides each spec mechanism's population from one 900 s run per configuration (seed 7).
Several of those populations are one or two events, so a preset change that moves the
channel flips them between zero and non-zero. That happened six times on 2026-10-03/04:
- Case A: 0 -> 1 -> 0;
- Case B: 1 -> 0 -> 1;
- grant tie-break verdicts: 2 -> 0 -> 1;
- requester escalations accepted: 1 -> 0 -> 1 -> 0.

Each flip was a single-seed fact about rare events, not a mechanism starting or stopping,
and each commit said so. But a reader of the suite summary sees "FAIL BY FINDING" with a
moving list, and a real regression in a rare mechanism would look the same as noise.

A remedy, not built: read populations over three seeds and call a mechanism zero only when
all three are. That is about three more preset runs per configuration, roughly two minutes
of suite time. It changes what G24 asserts, so it is its own commit with its own selftest.
Open (engineering, no owner decision).

*2026-10-04, FIXED (gate change only).* G24 runs main and end again at seeds 8 and 9. A
population is the sum over the three seeds, MISSING only when no seed prints its evidence
line. The efficacy runs stay at seed 7: with a flag off, its population is 0 by control
flow, not by chance. G24 went from about 2 to 2.6 minutes. On the first run:
- **The rare populations split across seeds:**
  - Case A fixes 4+0+1;
  - arbitration pre-emptions 2+0+2;
  - queue gossip items 2+0+4;
  - grant tie-break verdicts 1+1+0.
  Seed 8 alone would have called the first three zero, and seed 9 the fourth.
- **The two zeros are zero on all three seeds:** triggered updates (0+0+0 at 5 km) and
  UWB-delivered fixes (0+0+0 in the endgame). They are not this entry's noise.
- The self-test has two new fixtures: P1 (a population present on one seed is not a zero)
  and N12 (an extra seed's run failing). N3 and N4 now zero every seed.

### N.20 A node whose battery has run out is still billed for listening and sleeping

FAULT sect 49 (`--batteryDepleteJ`) stops a dead node's ranging and silences its radios. The
listen and sleep accounting does not read the battery state, though. So a dead node goes on
paying for:
- the neighbour-search listen window while it has no neighbours;
- the receive charge for frames delivered to its awake radio;
- sleep.

Measured while building G67 (seed 7, 900 s, a 3 J budget):
- tag 0 died at 395 s at 3.01 J and ended at 3.23 J;
- subject 5, with no neighbours, died at 230 s and ended at 12.3 J.

So every `--batteryDepleteJ` run overstates the energy a dead node draws. A dead radio draws
nothing. The fault's control-flow claims (no exchange, no fix, no frame) are unaffected.

A fix changes what every existing `--batteryDepleteJ` run bills. It would need its own flag
value and null control (plan §0 rule 12), like N.1's. Open (engineering).

*2026-10-04, `--deadBatteryNoDraw` (G71).* From the cycle its budget runs out, a dead node is
billed for no reception, no search window and no sleep: tag 0, and every subject under
`--subjectBatteryDeplete`. A frame it actually transmitted is still billed: the last gasp,
billed in the death cycle, and any relay already past CAD.
- The flag needs `--silenceStopsRelay` (N.1). A dead radio that relayed while drawing nothing
  would be billed for transmitting and not for the reception that fed it.
- **A fourth draw, found building it.** A dead tag 0's filter coasts, and it still escalates.
  Each escalation billed a handshake, though its frame was already suppressed. The flag
  stops that too. Dead subjects were already guarded there.
- *Measured,* G71 (G67's regime with `--silenceStopsRelay`: seed 7, 900 s, tag 0 and four
  subjects on 3 J, all five died):
  - by default cumJ rose after death by 0.21 J (tag 0) and 0.81-7.97 J (subjects);
  - with the flag, by 0 on all five;
  - 633 + 2 748 radio-cycles unbilled, and one escalation handshake.
- Default unchanged. Every `--batteryDepleteJ` result measured without the flag still
  overstates a dead node's energy, by the amounts above in this regime.

### N.21 Subjects ranged finders against their true positions; tag 0 does when it holds no entry

Found 2026-10-04 while porting tag 0's components to the subjects (row 55).
- **Tag 0.** Under `--finderPseudoAnchor` its range to a finder uses the position the finder
  REPORTED, the freshest entry it holds, with that entry's variance (age-inflated, and
  carried forward under `--entryPrediction`) projected into sigma. It learns those entries
  by asking the finders' digest question (`--bidirectionalDigest`).
- **The subjects did neither.** `anchorPosById[finderId]` holds the finder's TRUE position,
  updated every cycle. Subjects 2..N ranged finders against it with only the engine's
  sigma: knowledge no node has. And since only tag 0 asked the digest question, they never
  held a finder entry. In G68's regime (750 m, finders converging) 1 131 subject ranges to
  finders in 900 s all used the truth.

**What it touched.** Every result with measured subjects and finders: subject availability
in GEO-01 stage 2, CAL-02, CAMP-SPEC and FUSE-01, and the subjects' share of UWB-delivered
fixes. Tag 0's metrics (CEP and its trace) are tag 0's own and are not affected, beyond the
channel moving (rule 8). An unregistered probe of the preset (seeds 1-5, 1 800 s), with the
flag below against without it:
- 5 km: subject availability 0.450 -> 0.385; UWB-delivered fixes 2 -> 0;
- endgame: availability 0.756 -> 0.688; UWB-delivered fixes 164 -> 147.

These are probe numbers, not results. A registered re-measurement is the next step.

**The fix for subjects:** `--subjectFinderPseudoAnchor` (G68). It gives subjects tag 0's
treatment, and asks the digest question for them. With no entry held it DROPS the range
(received and billed, not used): the subject cannot know where the finder is. In G68's
regime, 180 questions gave 588 ranges on reported positions; 222 of those positions were
more than 1 m from the truth, and 863 ranges were dropped.

**Tag 0 keeps the truth when it holds no entry.** The `freshestEntry` branch at its
pseudo-anchor substitution falls through to `anchorPos`. That is the same leak, smaller
because tag 0 asks. Fixing it changes every `--finderPseudoAnchor` result, so it needs its
own flag value and null control. Open (engineering).

*2026-10-04, staggered:* the flag first had subjects ask at tag 0's instant, half a period
after the finders broadcast. Five questions at one instant drowned the answers: under the
preset at 5 km, tag 0 held 0.0 finder entries a cycle instead of 1.9, and so fell back on
the truth more often. Subject k of N now asks at (0.5 + k/(2N)) of the period (OURS). Tag 0
then held 2.3 a cycle, and the subjects used 884 reported positions and dropped 142 (seed
7, 900 s). G68 checks that tag 0's holdings do not fall (TAG0).

**Also seen:** the digest question, tag 0's and now the subjects', is unbilled: the MACs
carry no energy model (`SetEnergyModel` unset, the 2026-09-27 note), so no MAC-originated
frame is billed. Recorded, not changed.

*2026-10-04, tag 0's half: `--finderPseudoAnchorStrict` (G69).* Under `--finderPseudoAnchor`,
a range tag 0 holds no entry for is dropped (received and billed, not used), as the subjects'
are. Where the report's variance cannot be projected, the report is used uninflated, never
the truth; the same fallback applies to subjects.
- **How large the leak was.** In G69's regime (G68's, with 2 m of finder GNSS error), 487 of
  tag 0's 1 459 finder ranges in 900 s had no entry behind them. By default each of those
  used the truth.
- **The uninflated fallback is defensive.** uᵀPu is negative only for a covariance that is
  not positive semi-definite, and a finder entry's is diagonal (the GNSS variance plus the
  age term). The direction is undefined only when tag 0's estimate is within a micrometre
  of the report. It had no population in G69 (0 for tag 0, 0 for subjects), and none is
  expected.
- **A report can equal the truth.** At the default `--finderPosSigma=0` a finder reports
  its position exactly, so a report from a finder that has not moved since is the truth to
  the last digit. In G69's first run, 844 of 858 such rows came from a finder standing
  still. That is the flattering GNSS default the flag's help already names, not this leak.
  G69 therefore runs with `--finderPosSigma=2.0`, where a used position at the truth can
  only be the oracle.
- By default nothing moves (NC1-NC9). Every `--finderPseudoAnchor` result measured without
  the flag carries the leak for tag 0's finder ranges.

*2026-10-04, in the preset:* `--specProfile` sets `--finderPseudoAnchorStrict` (87
settings), so no node in the spec configuration ranges a finder at its true position. An
unregistered probe of the preset (seeds 1-5, 1 800 s, `ca_tbl_full`, tag 0's own trace),
with the flag against without it:
- 5 km: tag 0 dropped 321-1 131 finder ranges a run. Its availability fell by 0.055 on
  average (from 0.919-0.978 without the flag), and its CEP95 tightened by 9 % on average.
- Endgame: 127-603 dropped a run; availability unchanged (+0.000), CEP95 +3 %.
- Tag 0 held 2.0-3.9 finder entries a cycle either way. G24's single seed (seed 7, 900 s,
  5 km) read 0.8 against 2.5 and 232 fixes against 334. Seeds 1-5 do not repeat that, so
  it is one seed's channel (rule 8).

These are probe numbers, not results. Preset results measured before this (GEO-01 stage 2,
CAL-02, CAMP-SPEC, FUSE-01 and FUSE-01b) carry tag 0's half of the oracle.

### N.22 Of two colliding frames, only the one that ends first is lost

Found 2026-10-04 building N.6's unit case. `CaTblChannel::CompleteTransmission()` judges a
finishing frame against everything still in `m_inFlight` that overlapped it, then erases
the frame. So when two frames overlap at comparable power:
- the one that ends first sees the other, and is lost;
- the one that ends later no longer sees the first, and is delivered.

A real receiver loses both, unless one captures. In the unit case, node 1's two DISCOVERY
frames overlapped on air, and node 2 heard one of them. Every collision in the simulator is
therefore half as destructive as the capture rule says.
- `IsBusy()` and `PruneExpired()` are unaffected: they ask what is on air now.
- *Effect.* Every result's collision and delivery counts. The frames delivered here would
  have been lost. How many per run is not measured.
- *Fix,* not built: keep a completed frame until every frame that overlapped it has been
  judged. That changes every run's channel, so it needs a default-off flag and a null
  control (rule 8), and a campaign to say what moves. `--halfDuplex` already reads
  deafness from the radio's own history to step around it.

Open (engineering).

*2026-10-04, `--collisionBothLost` (G83).* `CaTblChannel::SetCollisionBothLost`: a completed
frame is kept in a second list until no frame still on air started before it ended. A
finishing frame is then judged against those completed frames too, by the same capture rule
and after the in-flight ones. A loss to a completed frame is an events_ row with outcome
`collision_late`, and its payload ends `;by=<sender>:<packet id>`.
- *Measured,* G83 (seed 7, 900 s, defaults): 1 340 collisions, 492 of them late. So 492
  receptions that the default channel delivers are lost under the capture rule applied to
  both frames. 54 of the 492 were lost to the same sender's earlier frame (N.6's
  self-overlap). 393 were lost to another sender's copy of the same packet: two relays of
  one flooded frame. The other 45 were lost to a different packet.
- No magnitude compares across the flag. It changes which frames reach every receiver,
  and so every later draw (rule 8). The 492 is a count within one flag-on run.
- A unit case (packet_validator [16], two checks): two equal-power frames overlap at a
  third node. By default one is heard; with the flag, neither is, and the later one is lost
  to the completed frame.
- Default unchanged. Whether every result is re-run with both frames judged is the
  campaign decision this entry already named.

### N.23 The digest exchange may cost more airtime than the full pushes it replaces

Found 2026-10-04 building `--reportAirtime` (G86). MAC sect 2 justifies the digest as the
airtime saver at high SF: a summary, then a targeted push, instead of the whole table. The
report adds, for every DIGEST transmitted, the airtime of pushing the sender's whole valid
table instead (a counterfactual from the MAC's own ToA function).
- In G86's run (the preset, seed 7, 900 s, single seed: an observation, not a result), at
  868 MHz the digests took 14.2 s and the entry pushes 42.9 s, against a full-push
  counterfactual of 33.0 s. At 2.4 GHz: 0.80 s and 1.05 s against 2.38 s.
- Not established: how much of the 42.9 s answers digests. ENTRY_PUSH also carries eager
  pushes, and a full push per digest is not the only counterfactual a protocol without
  digests would use.
- The final campaign reports it over 20 seeds. If it holds, the spec's airtime claim for the
  digest does not hold in this model at the preset's table sizes, and that is reported, not
  tuned away.

The same report reads reverse-path routing against flooding: the preset with
`--reversePath=false` floods its responses (a preset-applied `--reversePathHop` is unused
there, not refused). In G86's run: 254 responses unicast against 172 flooded, 59.5 s of
RESPONSE airtime against 40.9 s. Single seed, and the two runs answer different numbers of
queries; the final campaign pairs them over 20 seeds.

### N.24 What the `poucet_fusion` comparator decides that the spec does not

Built 2026-10-04 (G87). The spec's comparison table puts the system against "Poucet-style
fusion" (Vey et al., IPIN 2021: every radio on, a multi-input fusion). `--arms=poucet_fusion`
is that baseline. Its choices, each OURS:
- **All three tiers ranged every cycle, their ranges fused in one solve.** Each range keeps
  its own tier's sigma, which `rangeTier` sets. Poucet fuses positions from GPS, LoRa and UWB
  with its own filter; this arm uses ours, so it isolates "always on and fused" from "a
  different filter".
- **No switching:** the policy's tier stays 868 MHz, it never escalates, and there is no
  integrity check on a switch, because there is no switch.
- **Every radio awake and billed** (listen, CAD and ranging on all three). The arm breaks
  `RULES.md` §6's invariant on purpose: one tier per cycle is what the system claims to
  save, and this arm is the cost it is compared against.
- **The trace labels a fix with the most precise tier among its ranges** (UWB, else
  2.4 GHz, else 868 MHz), as `--fuseFloorActive` does.
- **By name only:** `--arms=all` is unchanged, so no default run moves.
- *Measured,* G87 (the preset's endgame, seed 7, 900 s; single seed, not a result): tag 0
  CEP50 / CEP95 2.98 / 7.47 m against `ca_tbl_full`'s 3.62 / 8.84 m, at 209.7 J against
  10.9 J, of which 203.5 J is UWB.

### N.25 At 5 km with three gateways, gateway TDoA makes tier-1 accuracy worse

Found 2026-10-05 by LORA-CMP (`report/LORA_CMP_RESULTS.md` sect 5). It was measured outside
that campaign's registration, from its registered cells. The comparison is `static_868`,
RSSI-only (`--tier1Tdoa=false`) against the preset's RSSI + TDoA, tag 0 CEP95, paired over
seeds 1-20:
- **5 km, N3_star:** RSSI-only is better by 438.9 m [119.4, 826.2], on 13 of 20 seeds. On
  seed 1, 7 solves were accepted out of 334 tier-1 fix cycles, and CEP95 went from 26.8 to
  2 455 m.
- **Endgame, N3_star:** TDoA is better by 85.4 m [54.2, 121.7], on every seed.
- **N8_ring:** TDoA is better by 73.4 m [56.6, 91.4], on every seed.

Availability and energy do not move (within 0.01 and 1.2 %).

**Not established:** the mechanism. A candidate is that the exact three-gateway solve has no
redundancy: a wrong root choice is fused into the EKF with its full covariance as R, and
nothing downstream rejects it. The candidate needs its own measurement: the per-solve error
from `tdoa_*.csv` against the root-choice path.

**Not changed.** The preset's tier 1 is RSSI + TDoA (Physical sect 1.1), and changing it is an
engine change to the preset that needs its own registered campaign. CA-TBL's 5 km tier 1
carries the same defect.

*2026-10-05, FIXES-N26 (registered):* `--tdoaInnovationGate` (fix 4) alone takes
`ca_tbl_full`'s 5 km tag 0 CEP95 down by 139.4 m [17.2, 284.7], paired over 20 seeds. Its
availability (−0.003) and energy (−0.06 J) are unchanged, and it is indistinguishable in the
endgame. The gate is the fix. It is not in the preset yet, because the combination it was
registered with was not adopted (N.26).

### N.26 CA-TBL's UWB escalation buys no fix, and its one-tier-per-cycle rule discards partial sets

Found 2026-10-05 (`report/LORA_CMP2_RESULTS.md` sect 3). Dual-band LoRa fusion
(`--arms=lora_fusion`) beats CA-TBL on availability in every configuration (+0.052, +0.079,
+0.110). Its tag 0 CEP95 cannot be distinguished from CA-TBL's, and in the endgame it uses
38 % of CA-TBL's subject energy. UWB adds nothing measurable to Poucet over that fusion. Two
measured causes in CA-TBL, from CAMP-FINAL's traces (`ca_tbl_full`, tag 0, seeds 1-20):
- **UWB.** In the endgame there are 900 UWB cycles:
  - UWB neighbours: 0 on 704, 1-2 on 196, never 3;
  - a finder is physically in UWB range on 823 of them (the radio sleeps until escalated);
  - 0 UWB-delivered fixes over 20 seeds;
  - UWB is 16.08 of 24.91 J of subject energy (64.6 %).
- **Preference.** At 5 km, 6 771 of 11 736 2.4 GHz cycles have 1-2 2.4 GHz neighbours; their
  ranges are discarded, while the fusion comparators use them.

**Candidates, not established:**
- fuse a short active set with the floor (FUSE-02; it failed at 5 km, partly through N.25);
- refuse escalation into UWB without a discovered UWB neighbour, or listen for finders first;
- task more than one finder per subject, so that three can be in UWB range.

**Not changed.** Each is an engine or preset change for its own registered campaign.

*2026-10-05, FIXES-N26 (report/FIXES_N26_RESULTS.md; registered).* All four fixes
together (`--loraDualBase --uwbCrossTierPoll --tdoaInnovationGate --mahalUseR
--integrityChi2=1992.9`), against the preset:
- **5 km:** availability +0.111, CEP95 −151.8 m, energy +4.32 J;
- **endgame:** availability +0.139, CEP95 −6.4 m, energy −1.93 J, and UWB-delivered fixes on
  20 of 20 seeds (371; the preset has 0);
- **N8_ring:** availability +0.133.

They beat Poucet on availability at 5 km and in the endgame (+0.047, +0.057), at 1/28 and
1/18 of its energy, and dual-band LoRa fusion on availability in all three configurations.
**Not adopted:** the registered rule needs subject J not above the preset's in both
configurations, and at 5 km it is 16.69 against 12.37. The dual base keeps 2.4 GHz ranging
where it rarely reaches; the dual base alone costs +5.35 J there. A follow-up variant
(2.4 GHz ranged on demand) needs its own registration.

*2026-10-08, FIXES-N26 in the preset (owner override; DESIGN_DECISIONS §9):* the preset takes
all four N.26 fixes. Its consequences, measured by G24 on seeds 7, 8 and 9:
- **N.26 closed in the preset:** UWB-delivered fixes in the endgame on all three seeds (9, 8, 4).
- **N.25 closed in the preset:** a TDoA position is fused only within chi-square 99 %.
- **N.15, the integrity check:** the preset now runs it at `--mahalUseR` with FIXES-N26's
  fitted 1992.9. It gives few false alarms and, as FIXES-N26 measured, almost no detection:
  recall at most 0.031. The covariance tail stays open.
- **G24's zeros move to four:** Case A fixes, arbitration pre-emptions, queue gossip items
  and grant tie-break verdicts.
  - Case A follows from the fused sets: two ranges are fused with the rest, never solved as
    two circles.
  - Pre-emptions and queue items follow from fewer escalations competing, once the
    integrity check stops flagging nearly every fix.
  - Grant tie-break verdicts were already zero.

### N.27 Tier 2's sensitivity table is the SX1280's 1625 kHz row, and SY-3 shifts it from the wrong origin (D-8)

Found on the local line (2026-10-14, its gate G19), carried here 2026-10-16
(`docs/LOCAL_LINE_INTEGRATION.md`). `lora-2p4-physics-parameters.cc` labels its table
"BW=800kHz baseline"; its values (SF7 −106 dBm) are, within 1 dB, the SX1280 data sheet's
**1625 kHz** row (Rev 3.2, Table 6-1, low power mode). At the scenario's 800 kHz the data sheet
gives −112 dBm: tier 2 is **~6 dB pessimistic**. SY-3's `--bw2p4` shifts the same table by
10·log10(BW / 800 kHz), so the error follows it to every bandwidth (~3 dB at 1625 kHz). G14 checks
the table's SF *index*, which is where D1 was; nothing checked the *values*. **G93** does, and is
FAIL BY FINDING at the default. `--t2SensitivityRowKHz` (default off) applies the data sheet's row
for the configured bandwidth and does not add SY-3's shift on top. On the local line (legacy
topology) the correction moved tier-2 r80 1149.5 → 1421.6 m and, at `boxHalf = 3000`, took
`static_2p4` from 0/20 to 16/20 deployments meeting the requirement. **Not corrected by default:**
every tier-2 number moves, so it is a planned campaign, registered before it runs.
**Measured on the preset, 2026-10-17** (`report/D8_MAIN_RESULTS.md`, D8-MAIN, 120 cells): the
correction raises CA-TBL's availability in A, B and C (+0.041, +0.022, +0.044) and widens its
lead over Poucet and over LoRa fusion in A and C; it **removes** CA-TBL's endgame CEP95 advantage
over both (significant before, not after), and at 5 km CA-TBL then costs +0.57 J per subject
more than LoRa fusion. Making the row the default remains the owner's decision.

### N.28 DC-1 draws its gyro bias at the MPU-6050's bias instability

`CaTblImuParams::gyroBiasSigmaRadS` is 8.816 °/h, the MPU-6050's **bias instability** — the floor
of a running gyro's Allan deviation. The bias a dead reckoner faces is the turn-on and temperature
residual (MPU-6050 data sheet: ±20 °/s initial zero-rate tolerance; a calibrated MEMS gyro holds
~0.05–0.5 °/s). At 8.816 °/h DC-1 accumulates ~2.4° of heading error in 1000 s; at 0.15 °/s, ~150°.
DC-1's filter has no bias state, so it cannot learn the error from fixes. Case B's heading (DC-2)
and the IMU witness (DC-9) are therefore measured with a near-perfect gyro. `--imuGyroBiasSigmaDps`
(default off; same stream and draw order) lets the magnitude be set. The local line's 5-state
filter, which estimates the bias (`ca-tbl-imu-ekf.h`, G91, G94), is ported but not wired in.
**Measured on the preset, 2026-10-17** (`report/DC1_BIAS_RESULTS.md`, DC1-BIAS, 180 cells): at a
realistic bias every arm's tag 0 CEP95 rises by hundreds of metres to kilometres (CA-TBL: 57.8 →
1976.4 m at 5 km, 12.0 → 283.0 m in the endgame, at 0.5 °/s), and it is a **plateau**: per seed the
loss does not track the drawn |bias| (r = −0.08), and 0.005 °/s already costs ~180 m. DC-1's heading
error is never corrected, so any bias that integrates to tens of degrees over the run makes the
dead-reckoned direction arbitrary. **Every preset accuracy figure is conditional on a near-perfect
gyro.** CA-TBL's availability lead survives in A and B and is lost on the ring at 0.5 °/s.
**Remedy built, 2026-10-17:** `--imuFilter=ekf5` (default `cv`) runs the 5-state `CaTblImuEkf` as
every node's policy filter on DC-1's own output, learning the heading offset, bias and stride
scale from fixes; its assumed model is DC-1's parameters. Gate G95. On the endgame at 0.5 °/s,
seed 7 (one seed, not a result) it recovered the bias to 95 % and the heading error to 0.02 rad.
**Measured on the preset, 2026-10-18** (`report/EKF5_PRESET_RESULTS.md`, 189 cells, every
registered prediction held): CA-TBL tag 0 CEP95 at 0.5 °/s, cv → ekf5: 1976.4 → 766.0 m (5 km),
283.0 → 43.9 m (endgame), 881.6 → 127.8 m (ring); and at the preset's own near-perfect gyro it is
better too (57.8 → 28.1, 12.0 → 5.1, 44.7 → 10.1 m). Two costs: at 5 km recovery is partial (fixes
are sparse), and in the endgame at 0.5 °/s CA-TBL becomes less accurate than LoRa fusion and Poucet
(+34 to +37 m), which ekf5 helps more. Making ekf5 the default is the owner's decision.

### N.29 M-01's SF12 inversion is the validation harness colliding with itself

`scratch/lora_empirical_validation.cc` metric 2 sends a frame every **0.1 s**; an SF12 frame lasts
over a second, so each collides with the harness's own previous frame. On the local line (seed 7,
current code) SF12 at 500 m: PDR 0.005–0.015 with 199/200 collisions at 0.1 s spacing, and
0.985–1.000 with 0–21 collisions at 3 s. `Simulation.md` §2.2 reads M-01 as "collision-dominated,
since SF12 airtime is ~30× SF7 and therefore overlaps far more interferers": right about collisions,
wrong about whose. It is not a property of the channel, and it is not a reason to exclude SF12.

*2026-10-18, fixed in the harness.* Metric 2 spaces frames at twice each SF's time on air (20-byte payload), never
closer than 0.1 s; `--metric2SpacingS=0.1` restores the old spacing. Seed 7, SF12: urban 500 m 0.015 → 1.000,
suburban 0.005 → 0.985, and delivery now falls with distance (urban 10 km 0.340). No gate runs the harness.

### N.30 Two gates had no negative fixture, and cited evidence was never checked as held

G10 had no negative fixture (working rule 6); `scripts/catbl_citation_fixture.sh` now runs first.
Nothing asked whether a cited `results/` directory is actually in the repository: **G92** does and is
FAIL BY FINDING — 15 cited paths are not held, `p10_env_v7`, `p10_env_v8` and `p10_plane_v7` among
them, which the Technical Report cites.

### N.31 G63, G87 and G89 have been red since the preset adopted FIXES-N26, and no suite run saw it

Found 2026-10-16 by the integration's full suite (`docs/LOCAL_LINE_INTEGRATION.md` §2.2), and
**not caused by it**: each fails identically on `main`'s own binary at `4ca0dff` (runners copied
with only the binary path changed). The last full suite (`1596cb41`, "80 PASS, five red") ran at
`d7ada989`; the one engine commit after it is `e308c14f` (2026-10-08, owner override), which
put `--loraDualBase`, `--uwbCrossTierPoll`, `--tdoaInnovationGate`, `--mahalUseR` and
`--integrityChi2=1992.9` into `--specProfile`. The three gates run the preset and were written
before those flags were in it:
- **G63** (N.14 fuse): UNION 52 bad, KIND 27, TRACE 4. With `--loraDualBase=false` added to its
  runs, **9 ok, 0 failed** — its union model predates the dual base.
- **G87** (Poucet arm): LABEL — 3 cycles labelled UWB with no UWB neighbour; consistent with the
  cross-tier poll, not isolated.
- **G89** (the N.26 fixes): OFF — its flags-off control runs print an N.26 line, because the
  preset now sets the flags; DUAL and CROSS then find no off/on contrast (213 / 213, 8 / 8).
Which is right — the gates or the preset — is the owner's call; nothing was changed here.

**Proposed repair (2026-10-17, its own pull request, for the owner to accept or not).** Each
gate's runner states the flags its checks were written for, and nothing else changes:
- **G89:** every run starts from all four fixes explicitly off at their pre-preset values
  (`integrityChi2 = 9.21`) and turns on only the one it tests. This restores what the gate was for
  — each fix off against on — and is the least discretionary of the three.
- **G63:** `--loraDualBase=false`, the context FUSE-01/02 registered the fuse in. The fuse with
  the dual base is a combination no registration covers.
- **G87:** `--uwbCrossTierPoll=false`. LABEL reads the UWB table (`nbrUwb`), which a cross-tier
  poll bypasses by design, and the trace carries no per-tier poll count to tell a legitimate
  cross-tier UWB fix from a mislabel. Adding that column (an engine change) would let G87 check
  the preset as it is; until then the gate checks the arm where its definition holds.
Measured against `main`'s binary: G89 7/7, G63 9/9, G87 6/6 on the runners exactly as committed,
and each self-test unchanged in verdict (9, 14 and 7 negative fixtures, all as expected).

> **Numbering note (merge of 2026-10-18).** N.30 and N.31 appear twice. The first pair, above, is the main line's
> (cited by RULES.md, `docs/LOCAL_LINE_INTEGRATION.md` and the G63/G87/G89 runners). The pair below is the accuracy
> line's (cited by `report/PREREG_ACC_A_FILTER.md` as N.30–N.32). Neither is renumbered, because committed
> registrations cite both. Read a citation of N.30/N.31 by its subject.

### N.30 The EKF's covariance is 20-50x too small, because persistent IMU errors enter as independent increments

*2026-10-09, S2 Part A (`report/ACC_A_RESULTS.md`; registered, `681e90c8`; exploratory).*
- **The problem.** Tag 0's median ANEES under the preset is 105 (5 km) and 46 (endgame).
  Consistent would be 2.
- **The stand-in fix.** `--imuQuScale=k` multiplies the IMU increment covariance. ANEES falls
  to 15.6 / 5.7 at k = 10 and 3.3 / 2.3 at k = 30.
- **What k = 10 buys `ca_tbl_full`:**
  - endgame CEP95 12.0 → 7.5 m (−4.5 [−6.5, −2.7]);
  - 5 km CEP50 24.4 → 16.6 m;
  - +0.013 endgame availability;
  - at +3.0 J per node in the endgame.
- **It is filter-wide.** Every arm's endgame improves except LoRa fusion's. At 5 km the pooled
  CEP95 tail worsens for `fixed_threshold`, LoRa fusion and Poucet.
- **Open:**
  - an error-state filter (S2's A2), the principled fix;
  - the PCS thresholds (CAL-03) were fitted at k = 1;
  - k is not tuned. The local machine's sweep on seeds 21-30 is the input.

### N.31 PCS adds nothing over P even with a corrected covariance: the stop rule is met

*2026-10-09, S2 Part A.* PCS − trace informativeness (−Spearman(pcs, err) − Spearman(trace,
err), paired by seed):
- k = 1: −0.082 [−0.189, 0.020] at 5 km and −0.004 in the endgame;
- k = 10: −0.165 [−0.258, −0.093] and −0.002.

PCS is no better, and at 5 km worse, than the covariance trace it is computed from. This is the
third test, after `PCS_FORMS_RESULTS`, to say so. Per Part A §11 and MASTER_PLAN A8: **no
further PCS form.**

### N.32 Forced escalation on SUSPECT is redundant in the preset; the integrity check has little effect at chi2 1992.9

*2026-10-09, S2 Part A.*
- **`--suspectForcesEscalation=true` changes no byte** of `ca_tbl_full`'s output: 80 of 80
  seed-cells, A and B, k = 1 and 10.
- **Why (control flow, proven on the data).** The preset's `downweight` recovery multiplies a
  SUSPECT fix's PCS by 0.5. On all 350 SUSPECT rows that already puts PCS below the tier's up
  threshold, so the fix escalates anyway.
- **The integrity check itself.** It fires on 1-8 fixes per run. Turning it off
  (`ca_tbl_no_integrity`) changes nothing at k = 1. At k = 10 the arm without it has +0.013
  availability at 5 km and 3 fewer endgame escalations.
- **Open:** whether a consistent covariance makes the check worth re-fitting (S2's appendix:
  re-fit `--integrityChi2` on seeds 21-40 and run the fault matrix).

### N.40 Tier 2's 3.0 m ToF floor carries every endgame accuracy figure; at measured outdoor error the endgame CEP95 triples

*2026-10-09, S3 (`report/TOF_FIELD_RESULTS.md`; registered, `17472fe7`).*

Mueller et al., ICL-GNSS 2021, measured outdoor SX1280 ranging at SD 83.6 m / bias +46.4 m
(rural) and 45 m / +39 m (suburban). The engine's tier-2 floor is 3.0 m, from ranges measured
within tens of metres. At the measured levels (`--tofFieldSigmaM`, `--tofFieldBiasM`), paired
over 20 seeds:
- **The preset's endgame tag 0 CEP95 is 12.0 m at the floor and 35-39 m at field error.** At
  5 km it is 57.8 m against 80-96 m. Every arm degrades.
- **Static 2.4 GHz degrades most.** It is not significantly more accurate than the preset even
  at the floor, and at rural field error it is 30.7 m [22.6, 39.2] worse in the endgame. The
  unmodelled bias does it: with the bias removed the difference is not significant.
- **The decision rule:** against `fixed_threshold` with the same measurements, it gains +0.01 to
  +0.02 availability at the floor and no accuracy anywhere. Under field error it costs +9 to
  +12 J per node in the endgame.

**Open.**
- The floor is still 3.0 m by default. Every tier-2 accuracy claim must be cited as conditional
  on it, or re-run at a field level.
- Static 2.4 GHz loses 0.031 availability at R1 in the endgame. Mechanism (post-hoc, from the
  cells' traces): its two-range solves stop solving because the circles no longer intersect.
  Tag 0's two-range no-fix cycles go from 36 to 469, and the subjects' from 67 to 1 440
  (`report/TOF_FIELD_RESULTS.md`, addendum).

### N.35 Under the dual base, tag 0 is offered ~6x fewer relay legs than static 2.4 GHz, and its subjects are refused on 868 MHz

*2026-10-09, S2 Part B, B2 (exploratory diagnosis; `work/2026-10-09-acc-part-b`).*

**Data.** TOF-FIELD's D0 cells, read only: the 102-setting preset, 1 800 s, this cloud machine,
seeds 1-15 (14 in B). The arms are `ca_tbl_full` and `static_2p4` from the same cells. The
counts are the run logs' C5 and L.1.2 lines, means per run.

| | `ca_tbl_full` B | `static_2p4` B | `ca_tbl_full` A | `static_2p4` A |
|---|---|---|---|---|
| tag 0 active tier 2.4 GHz, share of cycles | 0.364 | 1.000 | 0.691 | 1.000 |
| tag 0 relay legs offered (all depths) | 204 | 1 240 | 107 | 279 |
| ... admitted | 174 | 1 129 | 101 | 267 |
| ... refused by A1 / A2 / A3 | 0 / 11.0 / 18.6 | 0 / 6.1 / 105.2 | 0 / 0.1 / 6.0 | 0 / 0.5 / 11.8 |
| subject-cycles short of a fix | 1 768 | 2 742 | 2 469 | 2 880 |
| ... of which on 868 MHz, refused before any exchange | 904 | 0 | 999 | 0 |
| subject relay exchanges / admitted / fused | 558 / 192 / 130 | 13 / 7 / 7 | 188 / 30 / 26 | 0 / 0 / 0 |

**Cause, tag 0 (H1, confirmed in the code).**
- A relay leg forms only when the relay tier equals the active tier (the C5 block,
  `rt == active`, `ca_tbl_causal_sim.cc`).
- A1 never refused one: zero in every cell. The legs are never *formed*.
- Under the dual base the 2.4 GHz radio ranges every cycle (`otherLoraMeas`), but the active
  tier is 868 MHz on 64 % of endgame cycles. On those cycles no relay leg is attempted.
- The count is lower than the 36 % share alone predicts (204 against ~450), because the block
  also requires `!usedFloor`.

**Cause, subjects.** `RangeForSubject` returns before any exchange when the subject's active tier
is 868 MHz (A1 would refuse the range). That happens on 904 of 1 768 short subject-cycles in B.
Yet the dual-base subjects exchange far more than `static_2p4`'s, whose subjects are short on 2 731
cycles with "no exchange possible". So "a holder has a fix" is not the limit for `static_2p4`. The
hybrid's limit is the tier.

**The 5 km subjects (H2/H3), median error over all cycles (m), subjects 2-5.**
- `ca_tbl_full`: 16.1 / 15.9 / 18.1 / 22.2, fixing on 39 / 24 / 8 / 1.6 % of cycles.
- `static_2p4`: 12.5 / 15.8 / 12.9 / 17.7, fixing on under 1.1 %.
- The hybrid subjects' error is the same with the active tier on 868 MHz or 2.4 GHz (median
  18.4 against 18.2 m), so time off 2.4 GHz (H3) does not explain it.
- Fewer fixes with lower error is *consistent with* H2: the hybrid's extra tier-1 / TDoA fixes
  pull a dead-reckoned estimate off. **Not established.** Q5 needs a per-subject range log and a
  replay with and without those fixes, which this session did not build.

**Fix built:** F1, `--dualBaseRelayTier` (G110), for H1, tag 0 and subjects. Measured in
`report/PREREG_ACC_B_HYBRID.md`. F2 (H2) is not built.

### N.36 F1 (`--dualBaseRelayTier`) restores tag 0's relay supply; it buys endgame availability, not accuracy, and the 5 km within-25 m loss stays

*2026-10-09, S2 Part B (`report/ACC_B_RESULTS.md`; registered, `0f68d454`; exploratory).*
- **Relay supply:** with the flag on, tag 0's endgame relay legs go from 198 to 894 per run, and
  admitted from 170 to 765. Static 2.4 GHz has 1 202.
- **Availability and accuracy:** endgame availability +0.030 [0.019, 0.043]; endgame CEP
  unchanged; 5 km CEP50 −5.2 m [−10.0, −1.5].
- **Energy:** +0.82 J per node at 5 km.
- **The loss it was meant to close stays:** five-node within 25 m at 5 km against static
  2.4 GHz, −0.064 [−0.122, −0.012].

**Not done:**
- F2 / H2, the subjects' tier-1 and TDoA fixes (N.35);
- the fixed-threshold arm with F1;
- B1's range log.

**Not adopted:** S1 decides.

### N.37 F2 (`--subjectPreciseOnly`) falsifies H2 in its range form; the 5 km within-25 m loss to static 2.4 GHz is still unexplained

*2026-10-09, S2 Part B (`report/ACC_B2_RESULTS.md`; registered, `66338f26`; exploratory).*
- **What F2 does.** It leaves the dual-base subjects' 868 MHz ranges out of their fused set
  whenever there are >= 2 precise ranges.
- **At 5 km** it changes nothing: subjects' median error +0.74 m n.s., within 25 m −0.011 n.s.
- **In the endgame** it is worse: availability −0.042 [−0.051, −0.034], subjects' error
  +0.74 m [0.28, 1.25], +2.30 J per node.
- **The loss to static 2.4 GHz stays** (−0.082). H1 (N.35/N.36) and H2 in its range form are
  both ruled out as its cause.
- **Open:** H2 in its TDoA form (the subjects' TDoA fixes), and the per-subject range log (B1)
  needed to see what else differs.

*2026-10-20, resolved without the ablation (read from two registered campaigns, post hoc on their tracked
tables).* The loss being explained does not exist under unknown start. CA-TBL − static 2.4 GHz, five-node A(25 m),
5 km, paired:
- **ANCHOR-SUPPLY:** +0.330 [0.260, 0.398] (R4), +0.292 (P4), +0.287 (R8), +0.292 (P8), every interval above 0;
- **PRESET-2 under N:** +0.237 [0.169, 0.305].

N.50 found the cause after this entry was written. Known-start seeding put every subject at its truth, so a static
2.4 GHz subject that never fixed still sat within 25 m (69 % of the time at 5 km). The −0.082 was that seeding, not
H1, H2 or the TDoA form. The `--subjectTier1Tdoa=false` ablation is not run: it would explain a gap the realistic
start removes.

### N.41 UWB reach: the engine's foliage scaling is capped by a clamp, and the residual it was meant to explain is not it

*2026-10-09, S3 (`report/UWB_REACH.md`).*

**Engine defect, recorded and not fixed.**
- `lora-uwb-physics-parameters.cc:116` and `lora-2p4-physics-parameters.cc:77` scale only the
  mean of the foliage specific attenuation, by ×5.28 and ×2.17 (ITU-R P.833, f^0.75).
- The bounds stay at 0.2γ and 1.8γ of the unscaled value, and `SampleNormal` clamps
  (`lora-distribution-sampler.cc:76`).
- So the effective scaling is ×1.80 (UWB) and ×1.79 (2.4 GHz): +1.6 dB at the median depth on
  both tiers, not +4.15 / +2.06.
- A fix (scale the bounds, or the whole distribution) changes the engine and every result. It
  is a planned change with its own null control and campaign, not a bug fix.

**The independent model now carries the engine's behaviour** (`linkbudget.py`, `5018c7aa`).
- UWB residual (D-7): the plateau falls by 1.70 dB. The 2-20 m rise is unchanged (~4.3 dB), so
  this is NOT the open residual.
- 2.4 GHz: the near-field gap (10-430 m) widens from −0.5..−1.3 dB to −2.2..−3.0 dB. Some term
  on the engine's 2.4 GHz side is not what the model assumes. OPEN.

**OURS in tier 3's reach:** the −104 dBm sensitivity (DW3000 datasheet: −99.3 dBm), 0 dB antenna
gain, the f^0.75 extrapolation to 8 GHz.

### N.42 Physics-engine citations that do not support the values they are attached to

*2026-10-08, S3 (`WORKSTREAMS_2026_10_09.md`).* Comment and documentation only; no value moved.

| cited | finding | now |
|---|---|---|
| Petäjäjärvi 2015, for n = 2.2 (`RURAL_OPEN`) and 2.75 (`SUBURBAN`) | the paper reports an on-water exponent of 1.76; Rademacher 2021 quotes its Oulu fit as n = 2.65, PL(d0) = 132.25 dB | OURS (CONTEXT_PACK PROV-01) |
| Rademacher 2021, n = 1.58 | confirmed verbatim (§IV), with PL1km = 132.41 dB and σ = 9.9 dB; a single-slope urban fit; samples 112,372 (§III), 112,404 in Table I | ADAPTED as the far slope (PROV-02, Architecture R-18) |
| "Oliveira 2017, ~0.075 dB/°C" | the figure is not traced to Oliveira 2017; the measured LoRa temperature effect is Boano, Cattani & Römer 2018: 3-4 dB over 0-50 °C (RFM95), 5-6 dB (SX1272) | Boano 2018 (R-20); the term is 0 in code |
| "Meng et al. 2009 TAP", wind variation | Meng 2009 is near-ground foliage path loss, not wind dynamics; the wind fading source is Cheffena & Ekman 2009 | Cheffena & Ekman (R-19); values OURS |
| "Lim et al. 2018 (MDPI Sensors)", delay spread | not found | OURS |
| "Hofer 2015 IEEE VTC", NLOS loss | not found | OURS |
| "Robyns 2017 ACM WiSec", 1-2 Hz/°C CFO coefficient | a fingerprinting paper (closed access); no CFO-temperature coefficient visible | OURS |

**Not changed:** the values. Relabelling a value OURS does not make it wrong, and changing one is
an engine change with its own null control and campaign. The Lim, Hofer and Robyns values stay
open for a source.

*2026-10-18 (T36), checked against sources in hand:*
- **"Hofer 2015", NLOS loss.** The urban branch is 3GPP TR 38.901 v17.0.0 Table 7.4.1-1 UMa, verified on the PDF: PL1 LOS
  28.0 + 22 log d + 20 log fc and PL'NLOS 13.54 + 39.08 log d + 20 log fc. Two departures: a fixed 1000 m breakpoint for
  d'_BP, and h_UT 1.5 m. The comment now cites it. The other environments' Normal(μ, σ) losses stay OURS.
- **"Lim 2018", delay spread.** Still no source; OURS. For comparison, TR 38.901 Table 7.5-6 medians at 2.4 GHz:

  | scenario | LOS | NLOS | engine (LOS / NLOS) |
  |---|---|---|---|
  | RMa | 32 ns | 37 ns | rural open: 50 / 120 ns |
  | UMa | 102 ns | 439 ns | urban moderate: 150 / 480 ns |

  The urban values are close to 3GPP's; the rural NLOS one is about 3× high.
- **"Robyns 2017", CFO-temperature coefficient.** Still OURS. 1.5 Hz/°C at 868 MHz is 0.0017 ppm/°C, one to two orders
  of magnitude below the frequency-temperature slope of a crystal or TCXO (typically 0.01–0.5 ppm/°C). So
  temperature-driven CFO is probably understated. A vendor figure (Semtech AN1200.59) could not be retrieved
  (download blocked), so none is cited. Changing the value is an engine change for its own campaign.

*2026-10-20, searched again (plan Phase 8).* AN1200.59 v1.3 ("LoRa Reference Clock Selection") is indexed at
mouser.lt/pdfDocs/AN1200_59_LoRa_Reference_Clock_Selection_V1_3_rev.pdf. The fetch returned an HTML block page, not the
document. Secondary sources attribute a 0.5 ppm TCXO recommendation to it and list ±10–20 ppm crystals and ±1 ppm
TCXOs for SX1262 modules. Paraphrases are not citations, so **both values stay OURS**. The open action is to obtain the
PDF first-hand. Status unchanged: RESEARCH.

*2026-10-21, closed on influence, not on source.* Four more sources were tried: semtech.com, Semtech's file host,
mouser.com/.de, and Epson FA-128 crystal datasheet mirrors. All were blocked or unreachable from this machine. So the
question was turned around: can either value move a result?
- **CFO-temperature coefficient (`TemperatureCfoParams`):** `HardwareSubmodule::ComputeTemperatureCFO` is called only
  from `test/test-features-physical-validation.cc`, and no engine path calls it. **It cannot move any simulation
  output.** Its value is irrelevant to every result, whatever its source.
- **Rural delay spread (`DelaySpreadParams`, "Lim 2018"):** tested by tripling every `RURAL_OPEN` / `RURAL_FORESTED`
  mean, SD and bound, against a frozen copy of the unmodified binary. This was done in a scratch working tree, then
  reverted, with the rebuilt binary byte-identical to the frozen one.
  - **Probe:** PDR moves by at most 0.034, mean margin by at most 1.3 dB.
  - **Endgame preset, 300 s:** `ca_tbl_full`'s summary row is byte-identical; `static_868`'s RMSE moves 25.26 → 25.44 m.

  A 3× change has a bounded, small effect, and TR 38.901's RMa figures (32 / 37 ns) are within that factor of ours.

**Status: CLOSED.** Both values stay labelled OURS. One is dead code, and the other's influence is measured and small.
Run set: `~/ns/catbl-work/ds_inert/` (exploratory, not citable).


### N.50 Every filter was seeded at or next to its truth; the unknown-start case had never been simulated

*2026-10-09, S2-C (`report/S2C_RESULTS.md`; registered, `8d441fe4`).*
- **What the seeding was.** Tag 0 started at its base camp, which is where it starts
  (`ca_tbl_causal_sim.cc`, the `policy.Initialize` after the base-camp branch). Every subject and
  relay peer started at its own true position. The base-camp prior's sigma was also computed from
  the truth (`away`).
- **What that hid.** At 5 km, 42 of 80 static 2.4 GHz subject-runs never fix, yet stay within
  25 m 69 % of the time (`ACC_A_STATIC2P4_DIAGNOSIS`).
- **The fix, default off.** `--unknownStart` seeds every field-node filter at the search box's
  centre with sigma boxHalf/√3 and computes nothing from the node's position (G130).
- **Results:** `S2C_RESULTS.md` §1.
- **Open:**
  - TOF-FIELD's error levels under unknown start;
  - whether the default should change. That is a change of scenario, and every result in the
    tree is known-start.

### N.51 The subjects' covariance is overconfident after fixes, concentrated in three-anchor 2.4 GHz and mixed dual-base fixes; a uniform R multiplier is the wrong shape

*2026-10-09, S2-C (training seeds 21-30, `scripts/s2c_consistency_diag.py`; held-out in
`S2C_RESULTS.md` §2).*
- **What the subjects' NEES shows** at `--measVarScale` 1:
  - consistent or conservative while coasting (median 0.17);
  - overconfident on fix rows (mean 15.2, 45 % above 5.991).
- **Where the raw fix's 2-DOF NIS is inconsistent:**
  - 2.4 GHz three-anchor fixes: 53 % above 9.21, median 11.4;
  - 2.4 GHz-labelled fixes from the 868 MHz floor set, which under the dual base holds both
    bands: 69 % above 9.21 at 4 anchors, median 23.4;
  - 2.4 GHz fixes from 4 or more anchors are near consistent (12-15 %).
- **What `--measVarScale` does.** ×10 lowers the share only from 0.42 to 0.21.
- **Not the cause:** anchor-position error. Finder pseudo-anchors already carry their reported
  variance (N.21), and gateways are surveyed.
- **Open:**
  - the mechanism, between three-range geometry (no redundancy, a possible wrong root) and
    mixed-band sets;
  - B1's per-range log is the instrument;
  - A2 (an error-state filter) remains the principled fix for the coherent IMU error.

*2026-10-16, B4-SWITCHING (report/B4_SWITCHING_RESULTS.md; registered at e1c90578):* the overconfidence holds
under every ToF preset and both configs. No arm passes the NEES band. `ca_tbl_full` R95 coverage is 0.31–0.73
in the endgame and 0.21–0.29 at 5 km. It is worse with `--rssiRangeFromShadowing` on (muller B: 0.43 on against
0.55 off), consistent with R not being raised to the larger, correlated 868 error. Still open; next step is a
registered R-consistency change for the 868 measurement variance.

*2026-10-16, V3 (`--rangeBiasStates`, `--rssiSigmaLogNormal`, G141; master plan v3).* The per-range log
(B1) shows which measurements are dishonest:

| measurement | E[z^2] |
|---|---|
| 868 MHz gateway ranges | 2.3–2.5 (log-normal error against a first-order sigma) |
| finder ranges | about 1.1 |
| direct 2.4 GHz | about 0.9 |
| relayed 2.4 GHz | 12–37 (the relay's overconfident P_B and early wrong-root relays) |

On top of that, the filter averages the correlated 868 MHz shadowing as if independent.
- **`--rangeBiasStates`** adds per-anchor Schmidt consider biases for 868 MHz ranges.
  - Unit Monte Carlo: NEES 2.27 against 58.8 plain.
  - Dev, endgame: `ca_tbl_full` median NEES 3.2 → 1.9, coverage 0.69 → 0.75, CEP95 11.4 → 8.4 m.
- **`--rssiSigmaLogNormal`** (exact log-normal SD) is mixed: `static_868` coverage up, `ca_tbl_full` CEP95 worse,
  as fused arms lean on the overconfident relays. It stays off.

The early-run and relayed tails remain; they are V4's subject.

### N.52 The preset's NLOS handling keys R on the truth, and removing it changes nothing measurable

*2026-10-09, S2-C (`report/S2C_NLOS_AUDIT.md`; ablation registered, `ddc0173b`).*
- **The chain as built:**
  - `--nlosSource=propagation` hands the filter the engine's own `isNLOS`;
  - `Step()` triples that range's sigma;
  - the detectors feed only PCS term 3, whose weight is 0.0053, and the integrity check.
- **The engine biases NLOS ranges little:**
  - none at 868 MHz;
  - 2.4 GHz N(1.5, 0.8) m, measured +0.4 to +0.6 m;
  - UWB a median of 0.3 m.
- **NLOS links are mostly lost before they are scored:** 96-98 % at 2.4 GHz.
- **The detectors** have precision 0.02-0.08 and AUC 0.62-0.78. UWB never scores an NLOS link.
- **`--nlosRSource`** (default operative, G131) adds `detector` (no truth reaches R) and `none`.
  The ablation's results are in `S2C_RESULTS.md` §3.
- **Open:**
  - a configurable NLOS-bias physics model, calibrated, as a separate scenario;
  - an 868 MHz RSSI-residual detector, testable only once 868 MHz NLOS biases a range.


*2026-10-16, V2a (`--nlosRangeBias`, G139; master plan v3).* The bias half is now modelled, default off:
- **868 MHz:** the RSSI inversion includes the NLOS loss.
- **2.4 GHz:** an NLOS range gains an exponential excess of mean 69 m (Wolf 2019 Table II; Guvenc & Chong
  2009 eq. 2). The unit gate confirms the mechanism.
- **The population is still missing:** in the preset scenario only 9 of 3485 tag-0 2.4 GHz range rows were
  NLOS (200 m box, 1200 s). NLOS is rare at short range (P = 1 - exp(-d/8000) in the forest) and kills the
  link when it occurs.

Making NLOS links occur and survive at realistic rates is V2a-2. It needs the owner's copy of 3GPP TR 38.901
for the LOS-probability and NLOS-loss laws.

*2026-10-17, V2a-2 (`--nlos3gppRMa`, G146).* 3GPP TR 38.901 v17.0.0 (ETSI TR 138 901, read from the PDF, pp. 27 and 30)
is implemented, default off.
- **Scope:** for links with an end at >= 10 m (gateways), the RMa LOS probability (Table 7.4.2-1) and the RMa NLOS
  excess loss (Table 7.4.1-1, max(PL_LOS, PL'_NLOS) − PL_LOS, h = 5 m, W = 20 m).
- **Lower links** (finders, handheld) keep the old model; RMa is defined for base stations of 10–150 m only.
- **Unit gate:** the NLOS fraction at 1 km is 0.629 against 0.628; the excess loss matches an independent
  evaluation within 4e-7 dB.
- **Effect:** NLOS becomes far commoner (0.63 at 1 km against 0.12) and costs 22–35 dB against the old ~15 dB.
  In a dev run tag 0's 868 MHz gateway ranges fell from 241 to 15 in 600 s.
- **Caveat:** RMa's NLOS term assumes rural buildings (h, W), not forest canopy. It is the standard model, not a
  forest one.

### N.53 The two Part B branches collide

*2026-10-09, S2-C audit (`report/S2C_CROSS_BRANCH_AUDIT.md` §3).* `work/2026-10-09-acc-part-b` and
`work/2026-10-09-acc-reruns` both define `--dualBaseRelayTier`, both write
`report/PREREG_ACC_B_HYBRID.md` and `report/ACC_B_RESULTS.md`, and both use N.35-N.37, with
different content. Neither is merged into the S2-C branch. **Open:** the owner chooses, or
renumbers one.

### N.54 The filter has no acquisition procedure: seeded without a position, it fixes on two ranges and stays on the wrong root

*2026-10-09, S2-C (diagnosed on the registered campaign's U_A cells; the rule is tested in
`PREREG_S2C_ACQ`).*
- **What happens.** Under `--unknownStart` at 5 km, two-thirds of `ca_tbl_full`'s first fixes were
  two-range solves (Cases A/B in `Step()`) against a prior that cannot pick the root. The median
  error at first fix was 611 m.
- **Lock-in.** After such a start, even static 2.4 GHz's three- and four-anchor fixes stayed
  328-333 m off.
- **The rule, default off.** `--acquireMinAnchors=N` refuses two-range and one-range updates until
  the first cycle of at least N ranges (G132). Results: `S2C_RESULTS.md` §5.
- **Open:**
  - re-initialising at the first multilateration solution instead of an EKF update from the box
    centre;
  - the scenario's pre-Step Case A, used without `--sparseInStep`, is not gated.

*2026-10-16, R1-REINIT (report/R1_REINIT_RESULTS.md; registered at 2c402412):* N.54's linearisation
hypothesis is **not supported**. `--acquireReinit` (re-initialise at the first >= 3-range weighted
multilateration, residual-guarded) fires on about half the filters, does not raise w25 or lower median
error at 5 km, and slightly worsens endgame CEP95 (+21 m for `ca_tbl_full`). The accepted solutions show
km-scale three-range RSSI sets with sigma about 5 km per axis, so the lock-in is ambiguity/geometry of the
first sets (the N.25 family), not linearisation. The flag stays, default off, as a recorded negative.



*2026-10-16, V4 (`--acquireParticles`, G142; master plan v3).* N.54's mechanism is now addressed by a
particle-filter acquisition: 2000 particles over the prior box and robust range likelihoods.
- **Progressive correction** (likelihood variance + H C H') keeps both mirror roots: without it, 30 of 40
  two-anchor unit trials collapsed onto one.
- **Handover to the EKF** happens only for a unimodal cloud smaller than a quarter of the median range.
- **Unit gate:** two anchors hold 40/40; a third resolves 40/40 to the true root.
- **Dev, 4 seeds, 5 km:** `ca_tbl_full` CEP95 518 → 253 m, median error 59 → 15 m; `static_2p4` 623 → 300 m,
  coverage 0.46 → 0.93. In the endgame the effect is mixed.

Negative information (silent anchors) is not yet used.

*2026-10-16, V6 (`--traceOnDemand`, `--onDemandCalibrate`, G143; master plan v3).* B4-3's "on-demand almost never
sleeps" is mostly correct behaviour.
- **Endgame:** 97 % of tag-0 2.4 GHz attempts succeed, and the raw predictor is calibrated (0.98 predicted, 0.96
  observed).
- **5 km:** the predictor over-states success (0.66 predicted, 0.41 observed) and barely discriminates. The online
  Platt fit converges to a slope of about 0.13.
- **Little energy to save:** 2.4 GHz is 22–44 % of `ca_tbl_full`'s tag-0 energy. In the endgame UWB is 13.2 J of
  25.7 J and the dual-base 868 MHz slot 6.8 J. The energy levers are UWB and the 868 MHz slot, not the 2.4 GHz
  radio (V9).

### N.55 The 868 MHz range error leaks into 868 MHz reception

*2026-10-16, found by V1-RNGKEYED's follow-up (report/V1_RNGKEYED_RESULTS.md section 3).* The `RANGING_TIER_868`
branch of `ComputeRangingErrorM` writes `propagationLossBiasDb = 10 n log10(estimated / true)`, and Step 14 of
`lora-physics-engine.cc` adds that field to `additional_loss`. The 2.4 GHz and UWB engines zero it before Step
14, for exactly this reason (their comments say so); the 868 engine never did.
- **Effect:** the range error becomes a random loss on reception.
- **Under `--rssiRangeFromShadowing`** the range comes from the shadowing, so the shadowing is counted twice.
- **Probe, 3 seeds:** 868 r80 1492 m (default), 1194 m (S1 on), 1710 m with the leak removed (S1 on or off
  alike); the margin SD at 1500 m drops from 16.8 to 14.0 dB.
- **Consequences:**
  - every 868 MHz reach, availability and accuracy figure in the tree carries it;
  - B4-5's S1 effect is partly this;
  - S6's 868 MHz deviation from Phi(M/sigma) is partly this.
- **Fix, default off:** `--rangeErrorNoLinkLeak` (G140). Recommended on for every new campaign.

### N.56 The probe restarts time at every distance, freezing time-driven link processes

`RunProbe` evaluates trial k at t = k s for each distance, so time returns to 0 at every new distance. Per-link
processes that update only when time has advanced past their last update stop updating after the first distance:
- fading updates when dt >= 0.15 s;
- foliage dynamics update by coherence time.

Later distances reuse the first distance's final values per site. The probe's r80 therefore rests on fewer
independent fading draws than its 2000 trials suggest. Not fixed. A fix (monotone time across distances) changes
every probe output; it should come with V2b's curve work.


---
## O. Scope 2026-10-17 (prof_review/model/PENDING_SCOPE.md), closures and corrections

### O.1 Correction: the relay chain is not inert
The notes at 3.2 and in DESIGN_DECISIONS 10 said `relayChain` made 0 relay-to-relay exchanges. That read the
**peer-relay** line (L.1.2 relay chain), a path the preset does not run, because its relays are measured subjects. The
preset's path is the **subject chain** (L.1.2 subject chain).

| run | 600 s, seed 3 | subject chain |
|---|---|---|
| `ca_tbl_full` | 5 km | 284 exchanges, 63 fused (59 at depth 1, 4 at depth 2) |
| `ca_tbl_full` | endgame | 9 exchanges, 3 fused |
| `static_2p4` | 5 km | inert by necessity: no subject ever holds a fix to chain from |

### O.2 Closed in code (default off; gate G147 with unit parts; NC1–NC10 byte-identical with all of them off)
- **N.56 / B5 `--probeMonotoneTime`:** probe time runs on across distances and tiers, so fading is no longer frozen
  after the first distance.
- **B7 `--fadingPerBand`:** the file-scope fading I/Q state is keyed per band. Before, 868 MHz and 2.4 GHz links
  between the same two node ids shared one process.
- **B6 `--agcPerReceiver`:** the radio front end's AGC state is per receiver.
  - Unit test: by default a strong frame on receiver A desensitised an unrelated receiver B by 12 dB; per receiver,
    0 dB.
  - In the scenario no link exceeds the −40 dBm AGC knee, so it is inert there.
- **B11 `--finderEnergyReport`:** finders' energy was billed nowhere. This writes `finder_summary_*.csv`: each finder's
  side of every ranging exchange it answered, plus its MACs' transmit airtime. Dev, 600 s endgame: 6.2–7.6 J per
  finder, mostly 868 MHz.
  - **Correction:** the tag's own 868 MHz return path *is* billed by default (`--gatewayEdgeServer` with one downlink
    per fix). The V7 note calling it unbilled meant the finder-return case only.
- **C3 `--dualBase868OnNeed`, `--hold24AfterK`:** skip the 868 MHz slot when 2.4 GHz alone gave >= 3 ranges; hold on
  2.4 GHz (no UWB escalation) after K such cycles.
  - Dev, endgame, 6 seeds: K = 3 gives tag-0 energy 30.3 → 27.6 J at CEP95 4.7 → 5.0 m.
  - Also vetoing de-escalation was worse (UWB cycles 37 → 87, 43 J) and was not kept.
- **C2 `--tofRecal`:** every filter learns the systematic 868 MHz log-error against same-anchor 2.4 GHz ranges and
  divides it out. It addresses B4's short-range selection bias where both bands reach, but not at the 868 MHz edge.
- **C5 / B13 `--tofCalibrate`:** subtracts the mean LoS offset a static field calibration measures (wolf 75 m). Gate:
  wolf 2.4 GHz mean range error 53.8 → −2.1 m.
- **C1 `--acquireNegInfo`:** addressed gateways that stayed silent weight the acquisition particles by
  1 − P(link | d).
- **B1 / C6 `--relayNisInflate`:** every filter tracks its running NIS (no truth needed); a relay's P_B is scaled by
  max(1, NIS) before it widens a relayed range.

### O.3 Closed by reasoning (no code)
**B3 (IMM static/walking).** The preset already drives prediction from the synthetic IMU (`--imuPredict`): a static
node's displacement is about 0 with a small Qu, and a walking node's is its steps. The static/walking distinction is
therefore in the prediction already. The residual inconsistency is the IMU's coherent error, which the EKF treats as
white (`--imuQuScale` help); the principled fix is an error-state filter (MASTER_PLAN A2), not an IMM.

### O.4 Gates re-pointed
G63, G87 and G89 (red since 2026-10-08): their runners now pin the preset they were written against (`PIN`: the
FIXES-N26 additions and the 2026-10-17 additions off, the LR1121 basis). All three pass, and their selftests pass.

### O.5 B8 / S6 closed: the delivery curve is Φ(M/σ_margin), not Φ(M/σ_shadowing)
report/B8_DELIVERY_CURVE.md. The probe with `--probeTerms --probeMonotoneTime` under the preset shows delivery
equal to P(margin > 0), within 0.002 on 868 MHz and 0.03 on 2.4 GHz and UWB.
- The margin's SD is 9–17 dB, against a shadowing SD of 7–9 dB.
- The growth comes chiefly from NLOS excess: its SD rises to 9–13 dB beyond 1.5 km, and it is 24–47 % of the
  variance there.
- S6 compared against the shadowing σ alone.

Fitted outage constants (B4 on-demand; C1's 9.1 dB) absorb this. A Φ(M/σ_shadowing) rule would not. No engine change.

### O.6 B12: the remaining red gates, classified (suite at `8190ef1e`, `~/catbl_work/gates_final2/suite.log`)
The scope batch (`350fa493`) re-pointed G63, G87 and G89: their runners pin the pre-adoption preset. Five reds remain.
None is a broken build or a regression.

| gate | class | why | what turns it green |
|---|---|---|---|
| G4 | **finding** (K.6) | default deployment (code default, not the preset): `static_2p4` fixes on 41/1440 cycles | resize the default deployment (tier 2 needs spacing < ~312 m), see below |
| G5 | **follows G4** | its "healthy input" fixture is G4's run; all six negative fixtures still fire | as G4 |
| G6 | **by design** | pre-D1 evidence still cited; overwriting `results/{causal,det_a,det_b}` would reintroduce `e21666d`'s defect | regenerate to new paths and move the citations (baseline_v7) |
| G11 | **by design** (J.1) | the analytic propagation model and the engines disagree at the registered criterion; terrain is transcription-only | rescope terrain or re-register the criterion (owner) |
| G24 | **finding** (N.15) | mechanisms with no population under the preset | exercise them, or owner acceptance |

**G4, re-checked 2026-10-17** (default config, seed 7, 3600 s, the `be9b8f21` binary):
- `static_2p4` has 3 or more geometrically visible 2.4 GHz anchors (`vis2p4 ≥ 3`) on 1293 of 1440 cycles;
- it has 3 or more discovered neighbours (`nbr2p4 ≥ 3`) on 561;
- it holds a fix on 41.

So a coverage exemption on geometric visibility, like UWB's, is **not** justified: the arm has anchors in view and
fails to fix through link delivery, about 0.5 per link at the 300–450 m spacing. K.6's remedy stands. The
deployment-size change multiplies suite time about 5× (K1), which is an owner tooling decision.

### O.7 Calibrated Wolf ToF does not reach the hybrid (UPG-SCOPE, report/UPG_SCOPE_RESULTS.md 2.1)
In the endgame under `--tofErrorModel=wolf`:

| arm | CEP95 without `--tofCalibrate` | CEP95 with it | tag-0 energy |
|---|---|---|---|
| `static_2p4` | 130.3 m | 30.1 m | |
| `ca_tbl_full` | 58.8 m | 56.2 m | doubles, 42.7 → 85.0 J |

So, under Wolf errors, the hybrid's endgame accuracy is limited by something other than the 2.4 GHz bias. The energy
says the policy keeps escalating. Suspects:
- the integrity and NLOS checks keyed to the engine model's error scale;
- the UWB escalation rule reading Wolf's wider σ as degradation.

Not diagnosed. CAMP-FINAL2's W_end cell carries the measurement.

### O.8 C4 `--foliageP833` (gate G148), and what it leaves open
ITU-R P.833-10 (09/2021), section 2.1: γ from Table 1, Am from eq. (2). The PDF and its SHA-256 are in
`~/catbl_work/c4_p833` (not tracked).

On the probe:
- 868 MHz forest loss −1.5 dB;
- 2.4 GHz +4.5 dB, so 2.4 GHz r80 156 → 112 m (seed 1);
- UWB unchanged.

Open points:
1. **Depth is not path geometry.** The drawn depth is lognormal around 100 m (clamped to the link by B3f), not the
   length of the path inside the woodland. P.833's d is that length, so one-terminal-in-woodland geometry would need
   a canopy map.
2. **Table 1 is one forest** (St. Petersburg mixed forest, 16 m trees). The Recommendation calls its values "only
   typical".
3. **Not in the preset.** No campaign has measured it yet; it is registered for the next one.

### O.9 RSSI ranging's path-loss model does not follow the foliage model (C4-P833 F3)
With `--foliageP833`:
- 868 MHz links lose about 1.5 dB less to foliage;
- `static_868`'s 5 km CEP95 nevertheless rises, 494 → 537 m (+43.3 [−1.7, +98.2]);
- its fix share rises, 0.794 → 0.832.

A plausible cause: the RSSI inversion's path-loss model keeps the vegetation-type foliage constant, so a lower
realised loss biases ranges long. Not diagnosed.

Any change to the foliage model should carry the RSSI ranging model with it, or be measured as a model mismatch on
purpose (a real deployment's fitted model would be fitted on site; E1's calibration spots do exactly that).

*2026-10-18, diagnosed (T24); the hypothesis above is refuted.* The 868 MHz RSSI inversion
(`lora-ranging-submodule.cc`, `RANGING_TIER_868`) has no foliage term at all. Under `--rssiRangeFromShadowing` it
inverts path loss + this link's shadowing (+ NLOS under `--nlosRangeBias`), so neither foliage model enters the
range. Range traces, preset 5 km, `static_868`, seeds 1–3, gateway ranges:

| foliage model | gateway ranges | median \|err\| at 2–4 km | median err/d at 2–4 km | at 4–9 km |
|---|---|---|---|---|
| base | 1365 | 1523 m | −0.30 | 2042 m, −0.38 |
| P.833 | 1521 (+11 %) | 1522 m | −0.22 | 2028 m, −0.38 |

So per-range quality at a given distance is unchanged. P.833's 1.5 dB lower 868 MHz loss admits about 11 % more links,
slightly less biased toward short ranges (the reception selection of B4 weakens). C4-P833's F3 shift (+43 m,
interval [−1.7, +98.2]) was never significant, so there is no mismatch to fix.

**What the diagnosis exposes instead (new, T46):** the RSSI a real receiver measures includes foliage and fading.
The simulated RSSI range omits both, so its error is the shadowing alone (about 7 dB), against the 9–17 dB realised
margin spread B8 measured. Making the RSSI range read the full received power is an engine change for its own
registered campaign.

### O.10 O.7 mostly explained: overconfident 868 MHz σ (closed in part by DESIGN_DECISIONS 14)
SIG868: with the exact log-normal σ, the calibrated-Wolf endgame hybrid improves 53.4 → 34.7 m. 2.4 GHz alone is
28.3 m.

The rest of the gap, and the 10× energy, sit with:
- the dual-base 868 MHz slot (diagnostic: off → 33 m, 51 J);
- UWB escalations driven by Wolf's large 2.4 GHz σ (about 23 % UWB occupancy).

Open.

### O.11 Final suite on `fa39262a`: five stale gate expectations, fixed in the gate scripts
The full suite (`~/catbl_work/gates_final3/suite.log`, `fa39262a`) gave 97 PASS and ten reds. The five known reds
are G4, G5, G6, G11 and G24 (O.6). The other five held expectations about the preset that DESIGN_DECISIONS 10, 11,
13 and 14 changed:

| gate | stale expectation | fix |
|---|---|---|
| G61 | PRESET expected `radioBasis=lr1121` and the SY-2 line | expects `sx` and no SY-2 line (DD 11) |
| G134 | DEFAULT compared against explicit `--foliageDepthClamp=false` | the base pins it off |
| G139 | DEFAULT compared against explicit `--nlosRangeBias=false` | the base pins it off |
| G100 | REACH: a cycle population that the adopted fixes shrank (tag 0 at 10: 15 cycles, need 20) | pinned to the pre-adoption preset (the G63 PIN string) |
| G130 | UNK: unknown-start rows, which the particle-filter acquisition changes | pinned to the pre-adoption preset |

All five, and their self-tests, pass on re-run.
- **Reading note:** a self-test's negative fixtures print indented `FAIL` lines by design. The G61 "SAME …
  fixCycles" line in the suite log is fixture N1's output, not the real run.
- **Process note:** the `8190ef1e` suite (`gates_final2`) passed G134 and G139, although the preset had already
  adopted their flags. The binary in `~/catbl_v2` was probably not rebuilt after `11b4dce8`. Rebuild in the suite
  worktree before every suite run (done for `fa39262a`).

### O.12 B2: endgame consistency met; at 5 km the residual is 868 MHz-fix overconfidence (B2CONS)
Coverage of `ca_tbl_full`'s 95 % ellipse under DESIGN_DECISIONS 15:

| scale | coverage | against the target |
|---|---|---|
| endgame | 0.96 | met |
| 5 km | 0.69 | short |

**It is not acquisition-era.** By time window: 0.65, 0.65 and 0.72.

**Late-window classes** (t ≥ 900 s, tag 0 and subjects):

| class | coverage |
|---|---|
| 2.4 GHz fix | 0.80–0.83 |
| **868 MHz fix** | **0.59–0.64** |
| tag 0 coasting | 0.50 |
| subjects coasting | 0.76 |

**Principled 868 MHz fixes tried, and what each bought at 5 km:**

| fix | gain |
|---|---|
| exact log-normal σ (DD 14) | adopted |
| correlation inflation (`--rssiCorrInflate`) | +0.03 hybrid coverage, endgame cost |
| ToF-anchored recalibration (C2) | none (UPG-SCOPE) |
| consider bias states (V3) | backfired |

**What is left:**
- the RSSI range's conditional bias given that the link was received (B4's mean z of −0.4, selection by reception);
- the tag's coasting between sparse fixes.

Scaling the 868 MHz variance until coverage reads 0.95 would be tuning a finding away (RULES.md §9), so it is not
done. **This is the measured limit of B2 under the current model.** No Σ-based rule in the preset depends on it, since
PCS earns nothing (CAMP-FINAL2 Q2).

### O.13 O.10 closed in accuracy terms; the energy cost under Wolf is a design property (CORRW)
Calibrated-Wolf endgame hybrid CEP95:
- 53.4 m (CAMP-FINAL2);
- 34.4 m (DD 14 + 15);
- 23.8 m with `--rssiCorrInflate`, below 2.4 GHz alone (28.5 m).

The flag was not adopted: CORRW's rule missed at 5 km by 0.3 m (`report/CORRW_RESULTS.md`). Use it with
calibrated-hardware ToF errors or 868 MHz alone.

The hybrid's energy under Wolf (about 80 J against 8.8 J) comes from about 20 % UWB occupancy, which Wolf's wide
2.4 GHz σ triggers through the escalation rule. That is the rule doing its job, not a defect. Choosing whether that
UWB time is worth its accuracy is the accuracy/energy decision C3 (`--hold24AfterK`) exposes.

**O.11 addendum (2026-10-18).** The `fa39262a` summary was read through a 10-line cut, which hid two more reds:
**G142 and G144 failed there too.** Both are the same stale DEFAULT pattern, with flags the preset has set since DD 10.

The suite on `c967d56f` (`~/catbl_work/gates_final4`) gave 102 PASS, the five known reds, and G136, G142 and G144.
Fixed in the gate scripts:

| gate | fix | measured effect on the final preset |
|---|---|---|
| G142 | the base pins `--acquireParticles=false` | |
| G144 | the base pins `--rangeReplyPosition=false` and the pre-DD-11/13/14/15 values | reply positions cut finder-range σ 44–48 % (139 → 73 m), against ≥ 50 % before |
| G136 | the base pins `--imuQuScale=1` | `--dualBaseOnDemand` costs +0.38 J instead of saving (9.59 vs 9.21 J). It is default-off and unused |

All three, and G136's self-test, pass on re-run.

### O.14 K.6 closed: G4/G5 green under DESIGN_DECISIONS 16
The code-default `--boxHalf` is now 340 (owner decision 2026-10-18). `static_2p4` fixes on 80 % of G3's cycles, and
the verifier passes. Run time is 113 s per 3600 s run, not K.6's feared 5×.

Two gates had defined their populations at the old default box, and now pin `--boxHalf=1000`:
- **G28 TD2P4:** 2.4 GHz de-escalation is not reached in the small box.
- **G30 OFF:** the all-LOS structural zero no longer holds; the small box has 4 all-LOS fixes.

Both, and their self-tests, pass. The expected reds are now G6, G11 and G24.

> **Numbering note (merge of 2026-10-18, IMU line).** N.32 appears a third time below, from the IMU line
> (`work/2026-10-18-ekf5-consider`), whose commits and `report/PREREG_EKF5_CONSIDER.md` cite it with N.33.
> Not renumbered, for the same reason as above: read a citation of N.32 by its subject (finder entries
> under DC-13 here; forced escalation on SUSPECT in the accuracy line).

### N.32 A finder's entry, extrapolated by its last velocity, can be tens of metres off while DC-13 says it is not — measured, the proposed remedy rejected

Found 2026-10-18 diagnosing EKF5-PRESET's worst cell (`C_ekf5_L2/s4`, tag 0 CEP95 2537.6 m).
Finder 501, tasked to converge on tag 0, re-aims each time its goal updates (t = 200, 220, 235 s)
and stops in between. Tag 0 held its report from t = 190 s (seq 77) and carried it forward under
`--entryPrediction` at that report's velocity, (−1.04, −0.60) m/s, for 35 s. By t = 225 s the
substituted anchor was **46.6 m** from the finder (`pseudo_` and `nodes_` traces), against DC-13's
claimed σ = 0.5 m/s × 35 s = 17.5 m. Tag 0 was ranging that finder every cycle at 26–32 m on
2.4 GHz, accurately (ToF within 3 m), so an accurate range against a misplaced anchor rotated the
filter. Holding the report without extrapolating would have been 23.6 m off. The finder's
DISCOVERY beacons reach tag 0 every 2.5 s, but carry no position (5 bytes), so the subject heard
the finder every cycle and still used a 35-s-old position.

**Proposed remedy, rejected on measurement.** `--entryAgeVariance=travel` (the travel bound
(finder speed × age)² in place of DC-13's) was built in a working tree, not committed. Before
running it, every tag 0 substitution in the 60 L2 cells was audited against truth
(`entrypred_` ⋈ `nodes_`). By entry age, DC-13's extrapolation beats holding the report about
ten-fold — A, 40–80 s: 4.8 m mean against 67.0 m; B 13.9 against 51.6; C 4.4 against 67.0 — and
exceeds its own 3σ in under 1 % of entries below 160 s. The travel bound would have inflated
the variance of those accurate entries by about ten. C s4 is a minority mechanism (a converging
finder that turns), not a miscalibrated DC-13. Not built. A remedy that targets it — the finder
re-publishing when a receiver's extrapolation of it would be off by more than a threshold, the
dead-reckoning rule of IEEE 1278.1 DIS, or a position in the mobile anchor's beacon — is a MAC
change (wire sizes, airtime, energy), unbuilt.

### N.33 One-range updates teach the 5-state filter's heading from its own linearisation

Found 2026-10-18 from EKF5-PRESET at L2 (0.15 °/s). Every arm's catastrophic seeds end with
a heading offset error above 0.3 rad, and they dominate every mean; without them CA-TBL is close
to its comparators (endgame ≈ 6 m against 8 and 6; ring ≈ 21 against 21 and 14 — still behind
Poucet there). At 5 km seed 17, `static_2p4` — same tier, same filter, same IMU — fused 0.26 ranges
per cycle, learned the bias to 1 % and the heading offset to 0.05 rad, and ended at CEP95 49 m;
`ca_tbl_full` fused 1.9 per cycle, ended 1.97 rad wrong in heading and −0.084 in stride scale
(true +0.002), CEP95 1791.7 m, with its claimed σ 7–15 m against an error up to 1.9 km. Its
ranges were not bad (2.4 GHz ToF within 4 m, the finder's substituted position within 0.7 m);
101 were Case D single-range updates. One range observes position along one direction;
`CaTblImuEkf::Update` also moves θ, b and s through their covariance with position, which an
EKF whose linearisation point is wrong gets wrong.

**Built, default off (`--ekf5Robust`, a bit set).** `8` CONSIDER: an update of fewer than 3
ranges is a Schmidt update — gain on θ, b, s zeroed, Joseph covariance, which stays correct for
any gain — so θ, b, s and their variances are unchanged and position still moves.
`ca_tbl_imu_test` N.33 cases: 6 new, 19/19 (with the gain-zeroing removed: the two mode-8 sparse
cases fail, 17/19). Null control 14/14 byte-identical, traces included (NC1–9, X1–X3, and X4/X5
under ekf5, X5 the ring at 0.15 °/s). G96, 11 negative fixtures.

**Also built and rejected** (validator `--robustDiag`, synthetic walks with truth, 100 per row):
`1` GATE (drop a range with NIS > χ²₁ 0.999), `2` PROTECT (position-only when a fix's mean NIS >
χ²₁ 0.99), `4` RECOVER (reopen P after 3 majority-gated fixes). With outliers but a correct
start, no mode diverged in 100, mode 0 included — the synthetic regime did not reproduce the
scenario's failure. Started 1.5 rad wrong with 4 good ranges per cycle: mode 0 0/100 diverged,
GATE 89, PROTECT 80, both 74; with RECOVER 0. With 1–2 ToF and 6 wide RSSI ranges per cycle
(`--robustWeak`): mode 0 0/100, GATE+RECOVER **86/100** — wide RSSI ranges are never gated, so
RECOVER's majority never forms, and gating locks a weakly observed filter out of its only
informative ranges. CONSIDER+PROTECT (10) on the scenario: control 5 km seed 13 6.0 → 294.0 m,
seed 14 258.4 → 1019.6 m. Kept as diagnostic modes; not for use.

**What is not established.** On 16 hand-picked cells at L2 (12 chosen because they diverged),
mode 8 against mode 0: C s4 2537.8 → 23.4 m, 5 km s17 1791.7 → 549.4, s6 880.7 → 170.8, s12
795.5 → 330.5; worse at s9 250.7 → 342.5 and s19 1461.4 → 2131.1 — the two cells with the most
considered updates (279, 221) — and control s13 6.0 → 9.5. Several large changes follow few
considered updates (C s4 10, endgame s20 4), which a chaotic re-roll explains as well as a
cause. Selected cells regress to the mean under any perturbation; this is not a result. The
registered test is EKF5-CONSIDER.

**Measured (EKF5-CONSIDER, `report/EKF5_CONSIDER_RESULTS.md`): rejected.** R1 held; P1, P2 and P3
failed. Heading divergence 19 → 15 of 120 (discordant 11 against 7, short of the registered 2 : 1);
5 km CEP95 at the near-perfect gyro +105.7 % per seed; subjects worse almost everywhere; the ring's
`static_2p4` diverges 3 → 18 at L3. One-range updates teach θ, b, s correctly far more often than
they corrupt them; the pilot was regression to the mean. Open: an update that is consistent
rather than rank-limited (FEJ / observability-constrained EKF, iterated or unscented update).

### N.57 O.12's "conditional bias given reception" is selection; a censoring correction predicts its shape, not its size — not built

Exploratory, 2026-10-18, not citable (`~/ns/catbl-work/cens_pilot`: the preset at 5 km, `--unknownStart`,
`--traceRanges`, `static_868` and `ca_tbl_full`, seeds 1–6, 1800 s; the merged branch's binary at defaults).
Tag 0's 868 MHz ranges to surveyed gateways, z = ln(r̂/d)/s with s recovered exactly from the logged
σ/r̂ (DD 14's log-normal SD, mean s 0.743): mean z −0.30 at 2–3 km, −0.61 at 3–4 km, −0.69 at 4–6 km
(n 797, 1185, 651), sd ≈ 0.95; short pseudo-anchor links +0.05 to +0.09. Received far links read short:
O.12's first residual, reproduced.

**Why it happens.** Per cycle the complete likelihood is p(r̂ | d) P(rx | r̂) for each received link
and (1 − PDR(d)) for each missed one. The filter uses the first and ignores the misses, which is
exactly the combination that is biased at fixed d. Two consistent alternatives exist: keep the misses
(negative information, which `--acquireNegInfo` applies to the acquisition cloud only), or condition
each received range on its reception, p(r̂ | d, rx) = p(r̂ | d) P(rx | r̂) / PDR(d).

**The conditional form, tested against the data.** With PDR(d) = Φ((ln r50 − ln d)/s_m) from the
probe's own delivery curve (O.5's form; 868 MHz r80 1698.8 m, r50 3377.4 m, s_m 0.817), the predicted
selection bias at the TRUE distance, −(s/s_m) λ(u) with u = (ln r50 − ln d)/s_m, has the observed shape
but not its size: −0.53, −0.76, −0.92 against −0.30, −0.61, −0.69, and a predicted sd of 0.62–0.74
against 0.91–0.98. The probe's curve gives the ranging shadowing too large a share of reception's
variability; the field links differ from the probe's sites (body height, foliage, fading, and the
1.5 dB hysteresis that keeps a received link up), so their selection is weaker. A correction
calibrated on the probe would leave +0.15 to +0.23 in place of −0.30 to −0.69, and shrinking σ as
the model says would add overconfidence. Applied instead as a single-range posterior under a flat
prior in ln d to 60 km, the conditional likelihood over-corrects grossly (mean z +0.52 to +0.73,
mean error 1830 → 9155 m): the 1/PDR factor needs the filter's informative prior, not a flat one.

**Not built.** A correction calibrated on the field links' own delivery, or negative information
from missed gateways in the EKF (not only in the acquisition cloud), is the principled next step.
The per-range 95 % coverage is already 0.91–0.94, so this residual alone does not explain O.12's
fix-level 0.59–0.64; per-link temporal correlation of shadowing (CORRW) stays the other candidate.

### N.58 Under ekf5 at 5 km the position covariance collapses during acquisition, and the sensor states absorb the error

EKF5-MAIN (`report/EKF5_MAIN_RESULTS.md`): at 5 km with the preset's gyro, ekf5's median NEES is 789
against cv's 4.5, and CA-TBL's CEP95 rises 365.1 → 613.7 m; with a realistic gyro ekf5 wins everywhere.
Traced on A L0 seed 5 (exploratory): the claimed position σ collapses 178 → 8.3 m between t = 82 and
122 s, after the particle handover, while the error is 213 m. The state then converges over 150 s, but
the persistent innovations are absorbed as stride scale (0 → +0.53) and heading (→ −1.05 rad), and it
dead-reckons the wrong way afterwards. A single linearised update of precise ToF ranges taken about
200 m from the truth reduces P as if the update were linear.

Exploratory remedies tried on seeds 1–6 (single arm, 1800 s, not citable):
- `--rssiCorrInflate`: helps 4 of 6 (seed 1 55 → 9 m), not seeds 3 or 5 (NEES 374, 10 858).
- `--ekf5Robust=16` (RSSI ranges do not update θ, b, s; built in the working tree, uncommitted):
  seed 4 371 → 58 m, seed 1 55 → 22 m; seed 5's scale error stays +0.125 — RSSI is not its route.
- `--ekf5Robust=4` (RECOVER): never fires on seed 5 (recoveries 0) — the wide 868 MHz ranges in each
  fix are never outliers, so its majority test cannot trip.
The principled remedy for a covariance that collapses before a large-offset state converges is an
iterated update (IEKF: re-linearise around the improving estimate, Gauss-Newton). Not yet built.

*2026-10-20, built and piloted: `--ekf5Iterate` (`4a54a7ee`, G151, default off).*
- **Unit level, it does what N.58 asks.** From an honest 200 m prior with three σ = 3 m ranges at ~50 m, mean
  posterior NEES is 320 single against 2.07 iterated (χ²₂ mean 2), and mean error 36.5 against 3.2 m.
- **On the full stack it does not help.** EXPLORATORY pilot, not citable: REAL-BEST's S stack, seeds 1–6, 1800 s,
  five arms (`~/ns/catbl-work/iekf_pilot`).
  - CA-TBL 5 km tag 0 CEP95, mean 216 → 413 m, paired interval [+2, +456], driven by seeds 4 (126 → 910) and
    5 (852 → 1233).
  - Endgame: median NEES 3.14 → 2.39, coverage 0.82 → 0.87, availability +0.012 [0.000, 0.025], CEP95 unchanged.
  - `static_868` in the endgame: worse, +4.7 m [1.6, 7.8], coverage 0.33 → 0.22.
- **Why: the failing 5 km cycles are not mis-linearised.** They have 3–8 ranges and accurate ToF, and the
  measurement set is itself consistent with a wrong position (N.62). Iterating obeys it more completely.
- **Not proposed, and no registered campaign run.** The pilot contradicts the adoption prediction one would
  register. The flag stays, default off, for a regime with a consistent measurement set.

### N.59 With a realistic IMU the preset collapses under its own filter; ekf5 recovers most, and heading drift is the 5 km residual

REAL-IMU (`report/REAL_IMU_RESULTS.md`): a BMI270-class gyro (0.15 °/s) and 5 % per-step stride noise
(`--imuStrideSigmaPct`, `aa538bb8`). Under cv, CA-TBL's CEP95 is 1545 m at 5 km and 122 m in the endgame, against
365 m and 5.0 m with DC-1's defaults. ekf5 brings them to 865 m and 7.2 m. `--acquireHandoverCurvature` is not
supported on 20 seeds.

At 5 km the remaining failures are heading-driven: a seed with a −0.149 °/s bias drifts 268° in 1800 s, and
ekf5's bias estimate, learned 23 % high and with no random walk, cannot follow. A body-worn IMU carries a
magnetometer for exactly this; DC-1 models none (`--imuMagSigmaDeg`, in development on
`work/2026-10-18-magnetometer`).

Poucet's endgame lead (2.6 m against 5.3 m) is bought with UWB on every cycle, at 17× the energy.

**N.59 addendum (MAG, `report/MAG_RESULTS.md`).** `--imuMagSigmaDeg=3` halves CA-TBL's heading divergences (10 → 5
of 40) and cuts them for every arm; the endgame gain (7.2 → 4.3 m) is not significant; at 5 km CA-TBL then ties
Poucet at 1/24 of its energy, and its availability is not below any comparator. Five heading failures remain:
range innovations still drive theta against the reference.

**N.59 addendum (REAL-STACK, `report/REAL_STACK_RESULTS.md`).** With 2 m finder GNSS error (`--finderPosSigma=2`) the
realistic world's two remaining inconsistencies were repeated ranges to an offset finder fused as independent and
overconfident relayed ranges. `--ekf5FinderConsider` and `--ekf5RelayGate` fix the endgame (10.5 → 4.4 m), where
CA-TBL then ties Poucet's accuracy with higher availability at 1/17 the energy. Not proposed: 5 km availability
−0.011 [−0.028, +0.004] against a registered −0.01 bound.

**N.59 addendum (REAL-BEST, `report/REAL_BEST_RESULTS.md`, out of sample on seeds 21–40).** The realistic world
with the full stack (ekf5, magnetometer, finder consider, relay gate) holds out of sample. No comparator is
significantly more accurate than CA-TBL in either configuration. In the endgame CA-TBL ties Poucet's accuracy
with higher availability at ~1/20 the energy. One gap remains: endgame availability −0.010 [−0.017, −0.002]
against `fixed_threshold`. Put to the owner as the preset; state bounds alone not supported (P5).

### N.60 The last gap to `fixed_threshold` (endgame availability −0.010) is a trade within CA-TBL's design, not a defect

REAL-BEST (out of sample) leaves one significant deficit for CA-TBL under the realistic-world stack: endgame
availability −0.010 [−0.017, −0.002] against `fixed_threshold`, the same stack under a fixed-variance escalation
rule. Measured on REAL-BEST's endgame F cells (subjects): `fixed_threshold` spends more cycles on the upper tiers
(2.4 GHz 0.464 against 0.453, UWB 0.035 against 0.031) and escalates less often but stays longer (35.3 against 40.7
escalations), for a fix share of 0.589 against 0.579, at 20.18 against 18.78 J (+7 %).

**Why a recalibration was not run.** CAL-03 is the project's threshold fit. It fits to escalation labels by F1,
not to availability. Its held-out evaluation found the calibrated rule within 0.001–0.007 of the legacy rule's
availability, with `fixed_threshold` still higher (endgame 0.438 against 0.417). Its UWB-entry thresholds are
UNFITTED: there are no positive labels. Re-running it under the realistic stack cannot be expected to move
availability. The PCS weights (2.995, 0, 0.005) are essentially the trace, which `fixed_threshold` also
thresholds (CAMP-FINAL2 Q2: PCS earns nothing over the trace).

So closing this gap means choosing thresholds that buy availability with energy: an accuracy / availability /
energy weighting. That is the owner's decision (C3 `--hold24AfterK` exposes the same trade), not a correction.

### N.61 The magnetometer disturbance as an estimated state: consistent, not decisive — kept as a patch, not committed

An augmented 6th state for the magnetometer's Gauss-Markov disturbance d (z = theta + d + white; fused at the white
variance; d carried with its cross-covariance around the 5-state core) was built and tested.
- **Monte Carlo (unit level):** heading NEES 1.11, against 86.5 for the white variance without the state.
- **On the realistic stack, seeds 1–20, against REAL-STACK's S (exploratory, not citable):**
  - 5 km CA-TBL 620.8 → 488.2 m, −132.6 [−335.4, +22.3];
  - availability +0.010 [−0.001, +0.022];
  - heading divergences 4 → 5;
  - Poucet 684.3 → 990.9 m [−36.5, +900.6];
  - the endgame unchanged.

**Reading.** The 5 km heading failures persist under a consistent 3° reference, so they are not caused by a weak
heading reference. Their position goes wrong first (acquisition, or a bad fix), and the range innovations then pull
every state. Not worth a registered campaign on this evidence. The code is
`~/ns/catbl-work/wip_mag_gm_state.patch` (filter, policy, scenario, two unit cases, 33/33).

**The endgame floor.** With 2 m finder GNSS error (`--finderPosSigma=2`), CA-TBL, Poucet and `fixed_threshold` all
reach about 4 m CEP95 in the endgame (REAL-BEST: 4.0, 4.4, 4.1). No method localises more precisely than its
anchors' positions are known, so ties there are physics, not a shortfall of any arm.

**N.60 addendum (REAL-SPEC, out of sample on seeds 41–60).** The Switching-Point Integrity Check at its specified 9.21
on the consistent stack raises CA-TBL's endgame availability (+0.012) but costs endgame accuracy (+1.4 m; mean per-seed
ratio +41.5 %) and +30 % energy. `fixed_threshold` and Poucet are then significantly more accurate. Not proposed.
CA-TBL's integrity threshold, like its escalation thresholds, moves it along an accuracy / availability / energy
frontier.

### N.62 At 5 km the residual is single-anchor ring ambiguity: the particle cloud hands over a crescent whose mean it does not contain

Found 2026-10-20 diagnosing the IEKF pilot's worst cell. EXPLORATORY: REAL-BEST's S stack at 5 km, seed 5, `ca_tbl_full`,
re-run for 200 s with `--traceRanges` (`~/ns/catbl-work/diag_s5`).
- **What the filter sees.** Tag 0's precise 2.4 GHz ranges go to ONE finder (501, ~230 m away). Their error is
  2.5 m at σ 3 (E[z²] 5.2). The other finders are 560–1540 m away and not ranged on 2.4 GHz. The 868 MHz ranges
  carry σ 580 m (finders) to 3 km (gateways). One precise range fixes a circle around the finder, and the 868 MHz
  ranges cannot tell its sides apart.
- **What the particle acquisition does with it.** The cloud handed over at cycle 8 with mean (−679, 249) and
  sd 322 m. Finder 501 was at (−674, 220): the mean is the ring's centre, where no particle is.
  - The linearisation guard compares the cloud with a quarter of the MEDIAN range, and km-long 868 MHz
    ranges set the median.
  - The unimodality test (Ashman's D) runs on the projection onto one axis, and a crescent projects
    unimodal.
- **What follows.** At t = 22.5–25 s a 4–6-range update collapses σ from 192 to 10.7 m on the mirror side. The
  filter then holds 410–500 m of error at σ ≈ 10 m for the rest of the run. The estimate stays 236 m from finder
  501, against a true 221 m, so every precise range agrees with it.
- **What does not fix it.** `--ekf5Iterate` converges harder onto the mirror (N.58). `--acquireHandoverCurvature`
  keeps the cloud, but the EKF meanwhile carries the cloud's mean, the empty centre: REAL-IMU, ekf5 at 5 km,
  +95 m [−201, +433].
- **Candidate tried, and the diagnosis corrected (same day, same cell, single seed: populations, not
  results).** A mean-support handover test (`--acquireHandoverSupport`, weight within the mean's 1-sigma
  ellipse) never fired: 0 holds. The cycle-8 cloud was not a crescent. It was a blob around finder 501,
  built from 868 MHz ranges before any precise range arrived, and honestly unimodal. The ring appears one
  step later, inside the EKF: a Gaussian prior centred on the finder receives a precise range to it, and a
  Gaussian cannot represent the ring that results. The code is kept as a patch,
  `~/ns/catbl-work/wip_acquire_support.patch`, not committed.
- **Held longer, it still drifts.** With `--acquireHandoverCurvature` the cloud stays honest (229 m error at
  sigma 238), hands over, and converges to 35 m by t = 212 s. It then drifts to 541 m by t = 572 s at a claimed
  sigma of 3-7 m, on 4-8 ranges a cycle. Per-range log over 150-600 s:
  - the only precise range is to finder 501 (2.4 GHz, mean error +-0.3 m);
  - the 868 MHz ranges to all four finders run LONG by +100 to +205 m at stated sigma 136-660 m;
  - gateway ranges have sigma of 1.5-4 km;
  - no TDoA solve was fused (0 of 2 OK).
  The tangential direction around finder 501 is held only by biased 868 MHz ranges and the IMU, and the filter
  claims a few metres there.
- **Neither existing remedy holds it on this cell.** `--tofRecal` learns a log-bias of +0.18 from 178 pairs,
  and the drift continues (43 -> 309 m guarded, 32 -> 680 m unguarded). One bias for every 868 MHz link cannot
  fit finders running long and gateways running short (N.57). `--rssiCorrInflate` leaves the error swinging
  14-605 m at sigma 3-8 m.
- **Open.** Why the low-to-low finder 868 MHz links read 20 % long: a path-loss model fitted to masts and
  applied to handhelds is the candidate. Whether the finder converging on tag 0's own wrong estimate closes a
  feedback loop. A per-link-class bias, or modelling low-low 868 MHz links separately, is the next measurement.
  A multi-seed pilot must come before any remedy is called one.
- **The low-to-low path-loss hypothesis is falsified.** Seeds 1-6 at 5 km, 600 s, the same stack,
  `--traceRanges` (`~/ns/catbl-work/finder868`), tag 0's 868 MHz ranges, mean ln(r/d):
  - finders: −0.021 under 300 m (n 1 296), −0.034 at 300-1000 m (2 626), −0.181 at 1-3 km (872);
  - gateways: −0.110 at 1-3 km (304), −0.370 beyond 3 km (863).
  Finder links run slightly SHORT, like gateways: N.57's selection by reception. Seed 5's +100-200 m was one
  realisation of slowly varying, link-correlated shadowing on links whose geometry changes little, because the
  finder converges on the tag. What is left is the correlated-shadowing mechanism O.12 and N.57 already name, in
  the one-precise-anchor geometry. `--rssiCorrInflate`'s Gudmundson decorrelation runs on the node's own
  displacement, so it cannot see a link whose two ends move together.
- **Correction, same day: the 868 MHz error model is close to honest per link.** The engine decorrelates a
  link's shadowing on max(tx, rx) displacement (Gudmundson, `lora-shadowing-submodule.cc`), so ends that move
  together still decorrelate. Measured on the same six seeds, tag 0's 868 MHz log range errors:
  - autocorrelation 0.46 at 2.5 s, 0.27 at 10 s, 0.02 at 40 s for finders (0.36 / 0.19 / −0.10 for gateways);
  - per-link means spread 0.181 against 0.137 expected from averaging alone (finders): a persistent per-link
    part of ~0.12 against a stated log-normal SD of ~0.74.
  Neither holds four links biased for 450 s. Seed 5's long finder ranges were chance, and the
  correlated-shadowing explanation above is withdrawn.
- **Where the error actually lives: the filter's sensor states.** Seed 5, 600 s, with the guard, end of run
  (`~/ns/catbl-work/diag_s5_curv/run.log`):
  - heading offset estimated −2.30 rad against a true −1.65 (37° wrong), with the magnetometer fused 240 times at
    3° white plus a 3° / 120 s Gauss-Markov disturbance;
  - stride scale −0.25 against a true +0.006;
  - gyro bias 38 % high.
  With one precise anchor, the tangential direction is observable only through the dead-reckoned path. The range
  innovations then move θ, b and s through their cross-covariance with position, and a wrong heading rotates the
  estimate about the finder while every range still agrees. This is N.59's "range innovations still drive theta
  against the reference", located.
- **Already measured and rejected for it:** θ owned by the magnetometer (REAL-STACK disclosure, 20 seeds); state
  bounds alone (REAL-BEST P5); one-range consider updates (EKF5-CONSIDER); the iterated update (N.58).
  Each acts on a single update. The candidates left act on the whole trajectory: a sliding-window smoother
  (a batch / factor-graph solve over the last N cycles, re-linearised jointly), or a particle or
  multiple-hypothesis filter kept running while the geometry has one precise anchor. Either is a new estimator,
  not a flag on this one.
- **The window smoother tested offline, 2026-10-20.** EXPLORATORY, six seeds:
  `analysis/smoother_replay/`. Each solve uses only the information the EKF had: its fused ranges with their
  sigma, IMU odometry, a magnetometer synthesised with the run's own model, and the finder-offset prior.
  - **Full batch, using future data, an upper bound:** p95 error 4.8-14.2 m on every seed, against the EKF's
    74-500 m. The gyro bias is recovered within 10 % on every seed.
  - **Causal, a 150 s trailing window, the estimate at its last cycle:** the window gives medians 3.0 / 3.8 / 6.1
    / 5.5 / 7.7 / 11.0 m against the EKF's 8.4 / 9.8 / 29.2 / 19.5 / 215.5 / 4.1 m, and p95 7.7 / 6.5 / 15.9 /
    16.0 / 342 / 27.7 m against 44.6 / 35.7 / 154.6 / 49.5 / 508.5 / 17.0 m. Better on seeds 1-5. Seed 6 is
    worse (27.7 against 17.0). Seed 5's tail comes from the first window starting at the EKF's estimate, already
    about 200 m off.
  - **Why it works where the EKF does not:** heading, bias and scale are solved jointly with the path. One
    linearisation no longer decides them, and the magnetometer's absolute reference is weighed against the whole
    window's ranges.
  - **Next:** a sliding-window estimator inside the scenario, as `--imuFilter` option, default off, with its
    null control and gate. Then a registered campaign, which must include seed 6's kind of case.
- **Built and registered, 2026-10-20.** `--ekf5Window` (`762bad9c`, G152, null control 12/12), registered as
  EKF5-WINDOW (`61326646`). Read-out: `report/EKF5_WINDOW_RESULTS.md`, 80 cells, seeds 61-80.
  - **5 km: not supported.** CA-TBL −28.1 [−243.0, +138.1] m; coverage 0.39 -> 0.60.
  - **Endgame: sharper, though not a registered prediction.** CA-TBL 4.6 -> 3.1 m [−3.3, −0.2], coverage 0.89 ->
    0.96, every policy arm improved.
  - **The decision rule is not met;** the flag stays default off.
  - **What the out-of-sample seeds show instead.** Their 5 km error is dominated by runs that never acquire a
    usable geometry: five seeds over 1.5 km under both variants. That is an anchor-supply limit, not an estimator
    one. The pilot's seeds 1-6 overstated the 5 km effect about tenfold.
  - **Next, if the 5 km figure is to move:** more precise anchors reaching tag 0 (finder tasking, a relay supply).
    This is a scenario or design question for the owner, not the filter.
- **The endgame gain registered, 2026-10-20: EKF5-WINDOW-END** (`d3e9b581`; `report/EKF5_WINDOW_END_RESULTS.md`,
  40 cells, seeds 81-100).
  - **Accuracy: replicated.** CA-TBL 3.9 -> 3.1 m, −0.8 [−1.4, −0.2]; coverage 0.965. CA-TBL ties Poucet with
    +0.030 availability.
  - **Availability: P3 failed as written.** +0.000 [−0.010, +0.010] against a bound of "above −0.01".
  - **The decision rule is not met;** the flag stays off.
  - **For the owner:** a twice-replicated endgame accuracy gain, no detectable availability or energy effect, and
    no 5 km support.

### O.15 G24's zero set, 2026-10-18 (T17, the part that is not a decision)
The preset now runs `halfDuplexChip=false` (DD 11) and `rangeReplyPosition=true` (DD 10). Two of G24's populations are
therefore zero by construction:
- **receptions lost to the other band:** two chips cannot deafen each other;
- **tag 0's finder ranges dropped:** every finder reply carries a position.

G24 reports each as STRUCT while the preset's `spec_profile.txt` shows the deciding setting, and falls back to the
population rule otherwise. Queue gossip items have a population again. **The three zeros left:** Case A fixes,
arbitration pre-emptions and grant tie-break verdicts (N.26's fused sets and fewer competing escalations). Accepting
them is the owner's (TECH_DEBT_STATUS O2).

### O.16 DEBT-A: eight open items measured on the final preset (report/DEBT_A_RESULTS.md)
- **N.52 / T27:** `--nlosRSource=detector` costs nothing measurable; the oracle can leave the filter (owner, O4).
- **N.41 / T12:** `--foliageScaleBounds` (G154) improves accuracy (5 km 365 → 330 m; endgame 5.0 → 4.7 m). Owner, O5.
- **M.1 / T29:** `--interferenceDistance` (G153) improves the endgame (5.0 → 4.1 m, coverage 0.972) and 5 km after
  acquisition (260 → 210 m). Owner, O6.
- **O.9 / T46:** `--rssiRangeFromRxPower` (G155) makes 868 MHz alone worse (448 → 494 m), the hybrid unharmed. Owner, O7.
- **N.35–N.37 / T26:** H2 in its TDoA form is falsified: subjects' TDoA off changes nothing. The hybrid subjects'
  5 km loss to static 2.4 GHz has no identified cause (H1, H2-range, H2-TDoA all ruled out); recorded as a finding.
- **M.10 / T33:** C6 re-measured under the fix-tier bill. The edge estimator saves the node 26 % (`static_868`) and
  13–15 % (hybrid), accuracy byte-identical.
- **L.3 claim 3 / T42:** arbitration V2 costs 18 % of endgame tag-0 energy and half its UWB time, with no accuracy
  gain. Claim 3 is unsupported on accuracy and energy. Its fairness objective has no metric in the traces. Owner, O8:
  keep arbitration V2 in the preset?

### O.17 INTEG2 (T21): no integrity threshold is useful under the final preset (report/INTEG2_RESULTS.md)
FIXES-N26's fit procedure, re-run on the final preset, gives 9303.8, not a value below 1992.9. At it, recall falls to
0.012. The fault-free distance's bulk is consistent (endgame p50 1.8), but its tail reaches thousands (5 km p99
21 322): fixes whose error R does not carry. The check stays in the preset at 1992.9, a withdrawn claim. The tail's
cause (N.15) is the only lever left; recorded as a limit.

---
## P. State at the end of the 2026-10-18/19 pass (read this first)

**Where things stand.** Every entry above has been classified and tracked in `docs/TECH_DEBT_STATUS.md` (T1–T46).
- **Done or closed:** everything not needing the owner or hardware.
- **Fixed:** T1, T2, T4–T7, T9, T15, T16, T39, T41.
- **Measured:** T12, T21, T27, T29, T33, T42, T46 (DEBT-A, INTEG2).
- **Diagnosed:** T8, T18, T19, T24, T26, T36 (partly sourced).
- **Closed as moot or already done:** T3, T11.
- **Recorded limits:** T22, T25, T35, T37, T44.

**Open, waiting for the owner** (decisions O1–O9 in the status file, each with its evidence):
- **O1:** adopt `--publishAfterStep`.
- **O2:** accept G24's three zeros.
- **O3:** a fair G11 criterion.
- **O4:** adopt `--nlosRSource=detector`.
- **O5:** adopt `--foliageScaleBounds`.
- **O6:** adopt `--interferenceDistance`.
- **O7:** adopt `--rssiRangeFromRxPower`.
- **O8:** keep arbitration V2 in the preset.
- **O9:** refactor the two per-node cycle copies (T32).
- **Still open from earlier lists:** T10, T13 (D-8 / G93), T14 (gyro bias / EKF5), T17, T20, T23, T28, T30, T31,
  T34, T38, T40, T43.

**Open, needing hardware:** T45, the field test.

**Suite (2026-10-19, `0c8e638f`, plus the G10 fix):** 118 PASS. Reds:
- **G11:** by design, diagnosed in J.1.
- **G24:** three genuine zeros, O2.
- **G93:** D-8, owner.

**Branch:** `integrate/2026-10-18-kushaal-kn` (PR #14), awaiting the repository owner's review.

## Q. Decisions and exclusions of 2026-10-20 (the goal-driven plan)

Every item below was judged against the design requirement, `Architecture.md` §1.3: A ≥ 0.95 at R ≤ 25 m over all
cycles, measured by `scripts/goal_report.py` (`report/GOAL_STATUS.md`). What is adopted is decided by PRESET-2
(`report/PREREG_PRESET2.md`). What is not changed is listed here, each with its reason. A reason is the evidence or
the argument; "recorded" is not a reason on its own.

**Not changed, with the reason**

| entry | decision | reason |
|---|---|---|
| 2.1 four loss terms computed then zeroed | kept computed, not summed; not deleted | Wiring them in adds four terms with no cited values (unvalidated physics) and forces a full regeneration. Deleting is not free either: the Doppler term draws from the sampler (`ComputeDopplerPenaltyDb(..., m_sampler)`), so removing it shifts the unkeyed stream of every default run. Neither moves A(25 m) toward the requirement. |
| 3.2 the PCS hop term (weight 0) | kept | `hopWeight` stays 0 (RULES.md §2): σ_eff already carries the relay's covariance, so a hop term double-counts it. Deleting the multiply-by-zero changes no value. |
| N.3 subjects' mobility state | **built 2026-10-21: `--subjectMobilityFromRange` (G166)**, with its consumer | The consumer is built with it: on escalation a subject runs `StartHandshake`, whose RECEDING branch is the push (40 handshakes, 11 pushes, 5 km, seed 6). |
| N.17 subject rx/CAD/idle buckets | **built 2026-10-21: `--subjectEnergyBuckets` (G166)** | Output only, default off so every `subject_summary.csv` keeps its columns. G166 checks per subject and tier that tx + rx + cad + idle + sleep = j_tier (worst 2.2e-16 J). |
| N.61 the magnetometer disturbance as a state | not committed | Measured not decisive: the 5 km heading failures persist under a consistent 3° reference. The patch no longer applies to HEAD, and rebasing buys nothing toward the requirement. |
| N.58 `--ekf5Iterate` | stays off | Measured: worsens 5 km in the pilot; the failing cycles are not mis-linearised (N.62). |
| N.33 FEJ / observability-constrained update | not built | Superseded by the window smoother, which solves heading, bias and scale jointly over the trajectory (N.62). |
| K.9 SHS gait calibration | not changed | Superseded in the preset by DC-1 + ekf5; SHS feeds no claim. |
| C.5 self-deployable mesh | not built | Outside the brief's deployment (fixed gateways plus finders). |
| N.8 explicit DENY frames, N.9 clustered teams | not changed | The spec chose an explicit answer; a clustered team is a scenario choice, not a defect. |
| M.2 / L.2.2 a UWB obstruction model of our own | not built | It would manufacture the NLOS the classifier then detects (DESIGN_DECISIONS §9). The cited 802.15.4a model was measured and fails (UWB_NLOS_RESULTS). This is a hardware-validation item. |
| N.11 per-hop variance terms | stay out of the preset | They give relays no weight (σ 64–83 m against 3.5 m) and have no population at 5 km. |
| further PCS forms (A8, K.8) | none | Closed by three registered results: PCS equals the trace. |
| tuning G11 | forbidden | It is the only instrument that caught the six-decibel sensitivity defect. A decode-independent criterion has to be registered in advance (Phase 7). |
| O.12 scaling σ until coverage reads 0.95 | forbidden | RULES.md §9: that tunes a finding away. |
| 4.2 `-march=native` | kept | T8 measured a portable build of the same commit: every filter arm's summary is identical, with differences only in last digits. The reproducibility risk is measured and negligible. |
| N.50 `--unknownStart` as the code default | preset only | Claims are drawn from the preset, which every campaign runs with `--unknownStart`. The code default anchors the null controls and gates (G130, NC1–9). |

**Decided by PRESET-2** (registered; adopted only if its rule holds): the window smoother, the D-8 sensitivity row,
`--publishAfterStep`, `--nlosRSource=detector`, `--foliageScaleBounds`, `--interferenceDistance`,
`--rssiRangeFromRxPower`, `--silenceStopsRelay`, `--deadBatteryNoDraw`, `--pcsByteScale=4`, and whether arbitration V2
stays.

**Claims, against the requirement:**
- **PCS:** the novelty claim is withdrawn. PCS is the covariance trace by every test.
- **Tiering:** stated as acquisition, availability and energy against single-band arms. It is not claimed that the
  escalation rule beats `fixed_threshold`.
- **Where the requirement stands:** met for tag 0 in the endgame. Short for the five-node population in the endgame
  (0.84–0.91). Far at 5 km (0.27–0.54). The 5 km gap is anchor supply (N.62), which is next.

## R. Findings, flags and cuts of 2026-10-20, evening (the goal-driven plan, Phases 4–7)

### R.1 G11 has reconciled the model against a stale engine since 2026-09-08 — OPEN, the defect is G11's

**Found by IQ-TERM** (`src/catbl-propagation-study/experiments/IQ_TERM_REGISTRATION.md`, result `6ca7cc4b`).
`validate.py` and G11 compare `linkbudget.py` with `results/probe_v7` (built Aug 27, `fbf2153`).

`50fc8620` (2026-09-08) deliberately put the facility tiers in the wide-area vegetation:
- at today's defaults, tiers 2 and 3 carry about 15.6 dB of foliage (`--probeTerms`);
- their margins sit 15–20 dB below `probe_v7`'s;
- 868 MHz is identical.

Every G11 number since then, including G11a's ("UWB ~3.7 dB unattributed", RULES.md §5), describes an engine state
that no run uses. `linkbudget.py`'s `TIER_ENV` still puts tiers 2/3 in `RURAL_OPEN`.

This is rule 9's failure mode: a scan of present data cannot see that the data is stale.

**Fix:**
- regenerate the probe at today's defaults into a NEW directory (`results/probe_v8`, never over `probe_v7`);
- register a reconciliation whose model environment is read from the engine's configuration, not chosen;
- then re-point G11.

**Done the same evening (VAL-V8, `src/catbl-propagation-study/experiments/VAL_V8_REGISTRATION.md`):**
- `results/probe_v8` was generated at G11's invocation, and the model got an `env` override (validate.py's stdout
  byte-identical without it).
- G11 is re-pointed with tiers 2/3 at the engine's declared defaults.

Against the engine as it is:
- UWB's margin reconciles (worst 2.12 dB);
- 2.4 GHz's r80 passes (13.7 %);
- 868 MHz is unchanged;
- the open residual is 2.4 GHz's margin slope (−6.4 to +6.9 dB).

The registered expectation, that the gaps return to their probe_v7 values, FAILED: the forest move changed something
the model represents differently. **G11 stays red, now for reasons that describe the engine that runs.**

### R.2 The IQ-impairment degradation: outside every census, double-counted — FLAG `--iqOverloadOnly`, G161

Every engine subtracts `20 log10(1 + EVM)` (+15 dB under clipping) from rx power after the loss sum
(`lora-iq-impairment-submodule.cc:48`), then compares with a data-sheet sensitivity that already contains the
receiver's impairments.

IQ-TERM measured it at:
- 0.6–5.3 dB on 868 MHz;
- 0.6–6.0 dB on 2.4 GHz;
- a saturated 5.9–6.0 dB on UWB.

`--iqOverloadOnly` (default off, `635c0ab9`) keeps the penalty only under ADC overload.
- **Null control:** 13 of 13 byte-identical.
- **G161:** 7 ok, self-test 11 of 11.
- **Adoption:** decided by FIDELITY-1's registered rule (`report/PREREG_FIDELITY1.md`).

### R.3 TECH_DEBT 2.4, UWB sensitivity — FLAG `--uwbSensitivityDbm` (`e69f4c4b`), G161; FIDELITY-1

The DW3000 data sheet's −99.3 dBm against our −104 dBm. It runs together with R.2 in FIDELITY-1, because each alone
moves tier 3 by 5–6 dB and the two nearly cancel (net about +1.3 dB).

### R.4 G24's zero populations — re-examined, not relabelled

**Case A fixes.** Reachable in the preset, so not structural.
- Read post hoc from PRESET-2's and the pairs pilot's logs: **1 fix in 41 half-hour CA-TBL runs**, against 13–20 in
  the single-band arms.
- CA-TBL almost always has three or more anchors through the floor or relays, so a two-gateway cycle is rare there.
- G24's red on it is a true finding: Case A contributes nothing measurable to CA-TBL's availability.
- Marking it STRUCT would be false (rule 4), and choosing a run until it fires is rejected.

**Arbitration pre-emptions and grant tie-break verdicts.** These need two finders contending for one subject.
`--finderTasking=pairs` creates exactly that, and ANCHOR-SUPPLY's B_P4/B_P8 cells are the population to read. The
count is recorded in the ANCHOR-SUPPLY result. G24's registered runs are not changed.

**Measured (ANCHOR-SUPPLY result):**
- **Pre-emptions:** 17 in 80 CA-TBL endgame cells, 5 under R4. The mechanism works, and G24's zero is its sample size.
- **Tie-break verdicts:** 0 in 160 cells. They stay red in G24 as not shown reachable.

### R.5 N.62's lever: `--finderTasking=pairs` (`af741829`) — G160; ANCHOR-SUPPLY

G160: 6 ok, self-test 10 of 10. ANCHOR-SUPPLY (`report/PREREG_ANCHOR_SUPPLY.md`) measures pairs and finder count on
A(25 m), seeds 121–140.

### R.6 Cut tonight, with the reason

| plan item | decision | reason |
|---|---|---|
| M.1(b) relay round in the event slice | **built 2026-10-21: `--relayRoundInSlice` (G166)** | Each engine's interference registry journals its registrations, and at the start of each round the transmissions overlapping the round's window are put back (never duplicated): endgame, seed 6, 34 983 put back over 240 rounds, arm summary moves. Default off; null control 17/17. *First cut on 2026-10-20 as timing-only.* |
| 3.5 anchor-pair CAD | **built 2026-10-21: `--anchorPairCad` (G166)** | A gateway's CAD senses another gateway's frames on the anchor-pair link; reception stays closed. 8-gateway ring, seed 6, 300 s: 114 senses, 19 heard, 19 CAD decisions busy only because of them, and no outcome moved (arm summary and every delivered frame identical): the hidden-terminal loss between gateways is real and does not reach a result here. |
| item 23 GDOP-driven finder tasking | **built 2026-10-21: `--finderTasking=need`, `--finderStaleSearch` (G165); measured, not adopted** | Exploratory pilot (5 km, 6 seeds), five-node A(25 m) against pairs 0.828: chasing reported sigma 0.701 (a subject's sigma is small while a finder is near it, so the finder leaves and it degrades), coverage-first 0.781, static pairs over subjects 0.846, stale-entry search 0.742 (a moving finder biases the subjects that range it). The 5 km gap was dissemination, not tasking (item 24). |
| item 24 finder beacons carry position (N.32) | **built 2026-10-21: `--beaconCarriesEntry` (G165), widened to every node's beacon; registered campaign DISSEM** | The cut reason was about finder positions; the defect was the other direction. Finders steered on subject entries hundreds of seconds old because an entry travelled only in the digest round trip (a subject's beacon heard 181 times, the finder's digest heard 3). With beacons carrying the entry and only finders merging it, the steering entry's median age falls 115 → 10 s; pilot five-node 0.828 → 0.886. |
| item 25 subject-to-subject precise ranging | **exists: `--subjectRelayChain` (preset, owner decision 2026-10-03, N.18)** | This row was wrong. A subject one range short of three ranges every node holding a fix, other subjects included, with the relay covariance: under the preset at 5 km, seed 6, 229 exchanges, 84 fused (76 at depth 1, 8 at depth 2). |
| item 27 `--caseAPreFuse` | **built 2026-10-21 (G166)** | In a set of three or more with exactly two surveyed-gateway ranges, the pair is resolved as Case A against the propagated prior and fused once as a position; the rest take the full path without it. Endgame, seed 6, 900 s: 80 pre-fused node-cycles; the arm summary moves. Default off; null control 17/17. |
| item 28 finders in grant gossip | **exists: NW-6 (`GrantGossip::AttachFinder`), on under the preset** | This row said "not built" and then described it. Under the preset (5 km, seed 6, 900 s) every GRANT_GOSSIP frame on the air (16) came from a finder. |
| Phase 9 N.3 `RunSubjectCycle` refactor | done as a refactor (R.14); the behaviour half is owner decision O9 (option B, keep two pipelines) | Plan item 9, the narrow N.3 part (subjects' MAC 11.11 mobility state), **built 2026-10-21: `--subjectMobilityFromRange` (G166)**, with its consumer: on escalation a subject runs tag 0's MAC handshake, whose RECEDING branch is the eager push. 5 km, seed 6, 900 s: 40 handshakes, 11 RECEDING pushes. |
| N.1, N.20 dead nodes neither relay nor draw (plan item 10) | **in the preset since 2026-10-21 (DESIGN_DECISIONS 24)** | Their "needs a fault" refusals became an "unused" NOTE, so the preset can carry them (G24 runs the preset's settings as plain flags). Fault-free preset runs are byte-identical; fault runs are corrected. |
| N.51 subject overconfidence, N.57 selection bias (Phase 8) | **done 2026-10-21 (R.13)** | First measurement made (per-range E[z²] against the effective sigma), then NEGINFO registered and run: N.57 closes as a measured limit, and N.51's tail is a deployment answer (O11). This row first deferred them. |
| N.29 harness self-collision | **already fixed** (`d6b6e122`, 2026-10-18) | This row first said "not done": wrong. The ledger's own N.29 entry records the fix; the status table's RECORDED was stale and is corrected. |
| §6 build profile not enforced | **FIXED at citation, not at run time** | Every sidecar records the profile, and nothing checked it where a citation is accepted. G92 now fails a cited directory whose tracked sidecar records a profile other than `optimized` (`NOT_OPTIMIZED`, a fixture direction). A run-time FATAL would only stop runs that are never cited. 9 753 of 9 753 tracked sidecars are optimized. |

### R.7 G11's 2.4 GHz residual decomposed — three terms the model does not carry (re-census, not fitted)

`--probeTerms` at today's defaults against `linkbudget.py`'s own terms, 2.4 GHz, 10 m → 6 km (2026-10-20, post hoc on
`results/probe_v8`'s configuration):
- **path loss and NLOS agree** within 0.1–0.7 dB at every distance;
- **foliage:** engine 15.6–15.9 dB, model 21.0 dB, a **constant −5.2 dB** (model weaker).
  `corrState.foliageDensity` multiplies `A_max`'s mean on every tier (`lora-2p4-physics-engine.cc:516`, `:520` and
  `:542` in the other two). It is 0.8 in `RURAL_FORESTED` (`lora-correlation-engine.cc:121`, OURS, +0.2 × rain
  wetness). It is in no census. The same ratio, engine/model ≈ 0.77, holds on 868 MHz (12.2 against 16.0 dB);
- **terrain:** engine 0 → 4.8 dB with distance; the model excludes it by design (transcription-only);
- **IQ term (R.2):** engine 0.6 → 6.0 dB as SNR falls; not in the model.

Together these give −5.2 + 0.6 ≈ −4.6 dB near, measured −6.4, and −5.2 + 4.8 + 6.0 + 0.7 ≈ +6.3 dB far, measured
+6.9. The slope is terrain plus the IQ term, and the offset is the density factor.

**Per the G11a corollary, nothing is added to the model.** The census gains two entries: the density factor and the IQ
term. The ±4 dB bracket of RULES.md §5 was chosen for residuals that this decomposition replaces.

### R.8 PRESET-2 decided: not adopted by its rule (DESIGN_DECISIONS 17)

Section Q's "decided by PRESET-2" list resolves to **not adopted**: P1 and P3 failed on the endgame's five-node
interval. P5 failed, so arbitration V2, requester escalation and queue gossip stay. The candidates remain default-off
flags, and their gates stay as they are.

The set's measured effect on the requirement is in `report/PRESET2_RESULTS.md`: 5 km tag 0 +0.44, five-node +0.24,
energy down. Adopting it is an owner decision.

### R.9 ANCHOR-SUPPLY decided (report/PREREG_ANCHOR_SUPPLY.md, result)

- **Eight finders bring the endgame five-node pool to 0.970,** meeting the requirement on average; four give 0.873.
- **`--finderTasking=pairs`** cuts endgame subject energy by 35 % at unchanged availability, and does not help at 5 km.
- **No tested deployment meets the requirement at 5 km** (five-node ≤ 0.58).

**Both are deployment and tasking choices for the owner.** The preset is not changed by this campaign; its
registration made no adoption rule.

### R.10 T18's diagnosis named an inactive term; the residual it measured is the IQ degradation (rule 10 again)

**How T18 measured it.** `scripts/g11_term_diagnosis.py` (T18, J.1) rebuilt the engine's "effective sensitivity" as
tx − Σ(probed loss terms) − margin. It found −107.2 → −99.8 dBm with distance and attributed that to the
outcome-dependent effective sensitivity, naming the soft-degradation penalty.

**Two reasons that attribution cannot hold:**
- The penalty is added only inside `if (m_config.fidelityMode == FIDELITY_SDR_GRADE_REALISM)`
  (`lora-2p4-physics-engine.cc:917`). The scenario runs ULTRA_FAST (`ca_tbl_causal_sim.cc:544-555`), so the penalty
  never runs.
- A residual defined as "what the probed terms do not explain" absorbs every term outside the probed sum. The IQ
  degradation (R.2) is subtracted from rx power after that sum, and it grows 0.6 → 6 dB as SNR falls. Link
  hysteresis (1.5 dB × PDR) shrinks with distance. Together they move the rebuilt figure by about 7 dB, which is the
  7.4 dB T18 measured.

**This is RULES.md rule 10's failure mode for the third time:** an enumeration of a sum that did not contain the term.
The status rows T18 and T19 are corrected.

### R.11 FIDELITY-1b measured the adopted receiver corrections: they help every arm, and the comparators more at 5 km

Valid campaign (`report/PREREG_FIDELITY1B.md`; problems none); R1–R3 hold. Under the preset's corrected receiver:
- **at 5 km, CA-TBL's five-node A(25 m) is below `fixed_threshold`'s:** −0.056 [−0.106, −0.006];
- **in the endgame, CA-TBL still beats Poucet:** +0.053 [0.009, 0.095].

The Technical Report carries it as CR-22.

**Open.** Why the escalation rule loses ground at 5 km once tier 1 reaches further. A plausible reading, not measured:
a longer-reaching floor makes escalation less often useful, and CA-TBL pays for its escalations in availability. A
registered look at escalation counts and outcomes per arm under F1 is the next step.

### R.12 INTEG3: the integrity check is not the 5 km cause, and the 5 km deficit did not replicate

R.11's open question is answered by `report/PREREG_INTEG3.md` (seeds 181–200, problems none):
- **I1 failed.** At 5 km, no-integrity − full is −0.024 [−0.056, 0.005]: the check is not the cause.
- **The deficit itself does not replicate.** CA-TBL is level with `fixed_threshold` at 5 km (−0.001).
- **On the 8-gateway ring the check costs availability:** +0.036 [0.004, 0.070] five-node without it.

**Two lessons:**
- **The exploratory diagnostic was right not to be cited.** Ten seeds of the same 161–170 range reproduced the
  campaign's noise, not a mechanism.
- **The registered fresh-seed test is what separated them.**

**O13 has its evidence; no new campaign is needed.** INTEG2 (`report/INTEG2_RESULTS.md`, registered, fault-injected)
measured the check's recall at the preset's χ² 1992.9: 0.03–0.10 of injected faults, and no re-fit helps, because
the fault-free tail (p99 21 322 at 5 km) blinds any threshold. So the check detects almost none of the faults it
exists for (INTEG2), and costs ring availability with no fault (INTEG3). The recommendation to the owner is to take it
out of the preset; its flags stay. This line first said fault injection was still needed, which missed INTEG2.

### R.13 N.51 and N.57 closed: the overconfidence is wrong-root subjects, and negative information cannot find them

**N.51, first measurement.** Per-range E[z²] under today's preset (exploratory, `~/ns/catbl-work/n51_m1`, seeds
201–206), computed against the **effective** sigma. Finder ranges add the 4 m² GNSS consider variance, because the
range log's true range is measured to the reported anchor position.
- **Consistent (E[z²] 1.0–2.4):** 868 MHz gateway and finder, 2.4 GHz gateway and finder, UWB.
- **Inconsistent:** relayed 2.4 GHz only, E 5 (5 km) and 84 (endgame), p95 345, with `--relayNisInflate`; 395–1206
  without it.

The tail is one failure: subjects locked 130–300 m off while claiming about 4 m (seed 205: three subjects, the whole
run). It is common across tonight's registered endgame cells, read post hoc: 6–12 % of subject-runs with four
finders, **none** with eight (ANCHOR-SUPPLY R8). The relay gate never fires on it (432 seen, 0 gated), because the
wrong subjects agree with one another.

**N.57, registered (`report/PREREG_NEGINFO.md`).** Negative information is a finder that should be heard and is not.
Using only what nodes hold, it finds almost none of the failure and fires more on correct subjects. N1–N3 hold.

**Decision:** no re-acquisition mechanism. The wrong-root subjects are a deployment answer (O11). The instrument
stays: `--traceNegInfo`, G162, `scripts/neginfo_analyse.py`.

### R.14 N.3 / Phase 9: what a pure refactor of the two copies can be, and what it cannot

The plan's Phase 9 was "move tag 0's cycle into one function for every subject, as a pure refactor proven
byte-identical". Measured on the code first:
- **Verbatim duplication is nil.** There are 0 identical blocks of six or more lines between the subject pipeline and
  tag 0's cycle. With the systematic renames normalised (`sb.policy` ↔ `policy`, `measS` ↔ `meas`, …), there are two
  shared computations:
  - the finder pseudo-anchor's projected covariance, with its `--ekf5FinderConsider` GNSS term;
  - the witness's multilateration variances.
- **Both are extracted** into `CaTblFinderAnchorProj` and `CaTblRangeVariances`, so neither can drift between the
  copies. The null control is 14 of 14 byte-identical: NC1–9, the three ekf5 preset cases, the probe, and X5, a preset
  run with `--imuCrossCheck` and `--subjectIntegrityWitness` that reaches all four call sites (tag 0's DC-9 witness
  evaluated 45 times, the subjects' 16–58 each).
- **Everything else differs by design.** Subjects run a reduced core: no TDoA, SHS, sessions, battery depletion,
  mobility state (the start-up WARNING lists them). A single `RunSubjectCycle` called for every subject would give
  subjects tag 0's features, which changes their behaviour and every subject number. That is a registered change with
  a campaign, not a refactor, and it stays the owner's call (O9).

### R.15 The owner's decisions of 2026-10-21, carried out

Recorded in `docs/TECH_DEBT_STATUS.md` (the last table) and DESIGN_DECISIONS 19–22.

**The preset change.** The realistic world, PRESET-2's set, the integrity check off, and eight finders in pairs.
Verified:
- NC1–9 and the probe are byte-identical to the previous binary.
- The four preset cases, with the decisions pinned back, reproduce the old binary in 274 of 274 files.
- PRESET-3 (`report/PREREG_PRESET3.md`) measures the size of the decisions on fresh seeds.

**G24's tie-break verdicts (option C, reachability).**
- A subject's escalation request is broadcast (`Send(CA_TBL_MSG_ESC_REQUEST, tier, 0, 0)`: destination 0 reaches
  every radio in range).
- Under `--arbitrationV2` a finder answers it as a rescuer.
- Under `--gossipQueue` with `--meshLinks=all`, finders hold grant coordinators (`GrantGossip::AttachFinder`).
- So two finders near one subject can both grant overlapping windows. When each hears the other's gossip,
  `Reconcile()` settles it: WIN or DEFER.
- **The path is reachable by construction, and pairs tasking (DD 22) creates exactly that geometry.** It is not
  structural. Whether it fires is read from PRESET-3's endgame cells.

**G24's pre-emptions (option B).** Read from a registered contention population, not added seeds: PRESET-3's endgame
cells, eight finders in pairs.

## S. The `lora-physics-engine` unit suite (2026-12-10)

The ns-3 TestSuite `lora-physics-engine` (`src/lora-physics-engine/test/lora-physics-engine-test-suite.cc`) failed 133
assertions on main `63762e11a`: 127 at the per-transmission SNR ceiling of TEST 16, and one each for TEST 11, 11b, 14,
16 (mean SNR), 22 and 65. No gate ran it and no document mentioned it. **It failed with the same 133 assertions and
the same values at `fdc0e7977`**, the baseline that introduced both the test file and the engine lines involved
(module-only optimized build of that commit in a throwaway worktree, 2026-12-10). So none of it is a regression. Each
assertion was stale against an engine choice older than recorded history, and each is now rewritten to what the
engine states, with the commit and the reason in a comment beside it. No engine code changed. Three things the
rewrites exposed are engine findings, not test fixes: S.1 to S.3.

### S.1 Shadowing is correlated along one link's track, never across links — RECORDED
`ShadowingSubmodule` keys its Gudmundson state per (tx, rx) link and decorrelates it on that link's own max(tx, rx)
displacement (`lora-shadowing-submodule.cc`, unchanged since `fdc0e7977`). TESTs 11, 11b and 65 gave every point its
own tx node id and expected spatial correlation between them; per link those are independent draws (lag-one −0.014
and 0.052 against e⁻¹ = 0.368). Moved along one link, the recursion gives 0.371 (submodule) and 0.331 (engine).
**The limit:** a tag and a finder 1 m apart get independent shadowing to the same gateway, on every tier that uses
this submodule. `Architecture.md` §4's "Gudmundson spatially-correlated shadowing" is true of one link's track only.
Whether a result leans on co-located nodes sharing shadowing has not been checked. A cross-link field is an engine
change and so a registered campaign.

### S.2 The zeroed antenna gain is half-applied — DECISION
2.1 and `RULES.md` §5 say `antennaGainDb` is computed and then discarded. In all three engines
(`lora-physics-engine.cc`, `lora-2p4-physics-engine.cc`, `lora-uwb-physics-engine.cc`) the gain is added to
`effectiveTxPower`. `hwTxVariationDb = (txPower + antGain) − effectiveTxPower` then cancels it out of `rxPowerDbm`, so
**the link budget does not carry it**. But `preliminaryRxPowerDbm = effectiveTxPower − pathLossDb` does carry it, and
that value is the desired-signal power handed to `RegisterActiveTransmission` and `ComputeInterferencePenaltyDb`
(collision and capture), to the strongest-cluster power, and to `EvaluateAndAdapt`. With the default dipole that is
+2.15 dB on the capture path only. It is not fixed here: either direction moves every result. The owner's 2.1
decision (keep the zeroing, 987f5e03b) stands on 2.1's and `RULES.md` §5's description of the gain as discarded,
which this corrects, so the decision may need revisiting. TEST 22 now tests
directivity on `AntennaSubmodule` and pins the telemetry zero.

### S.3 Three NLOS parameters are read by no engine code — RECORDED
`NLOSParams::buildingPenetrationDb`, `floorLossDbPerFloor` and `defaultNumberOfFloors` are set in
`lora-physics-parameters.cc` and parsed from YAML (TEST 64 checks the parse). Nothing in `model/` reads them. The
outdoor NLOS penalty is min(nlosAttenuation + diffraction, μ + 3σ) (`lora-nlos-submodule.cc`), and indoor entry
losses are separate tier-2 state (`buildingEntryDb` and the rest). TEST 14 expected 12 + 8 dB from them and got 15,
which is 10 + 5. A reader who sets these in a YAML profile changes nothing.

### S.4 `test/test-features-physical-validation.cc` — retired, not built
The file (suite `physics-features-validation`, six cases) was never in `CMakeLists.txt` `TEST_SOURCES`, so it was never
compiled. Added to `TEST_SOURCES` in a scratch build of `63762e11a`, with its two pre-3.41 enum spellings ported
(`UNIT`, `TestCase::QUICK`), it still fails with five errors. `AtmosphericParams::Defaults()` and
`FoliageParams::Defaults()` do not exist (only `DefaultsFor(...)`). `DelaySpreadSubmodule::ComputeDelaySpreadDynamic`
takes a `LinkPhysicsState&` first, and it already did at `fdc0e7977`. **It has not matched the engine's API at any
recorded commit**, so none of its expectations were ever observed to hold. Building it would mean writing six new tests
against today's API, with bounds nobody has checked. That is new work, not a rescue. It is deleted (recoverable from
git history). Consequence: `HardwareSubmodule::ComputeTemperatureCFO`, already called by no engine path (the 2026-10-21
note in the CFO entry above), now has no caller at all.

### S.5 Nothing ran the suite — CLOSED by G193
133 failing assertions stood from the baseline to `63762e11a` because no gate ran the suite. `./test.py` would have
shown them, but nothing in the workflow called it. G193 (`scripts/physics_suite_gate.sh`, in `scripts/catbl_gates.sh`)
builds the tree's optimized test-runner and runs `--suite=lora-physics-engine`. It does not trust the exit code: it
needs one suite line, at least one case line, and zero `FAIL` and `test=` lines. Exit 2 is ERROR: tests not configured,
runner missing, or the suite name matched nothing (test-runner then prints "no tests match" and exits 1, which would
otherwise read as a FAIL). On the binary of `63762e11a` it reports FAIL with the 133 assertions by line. Its negative
fixtures (`scripts/physics_suite_gate_selftest.sh`, ten cases) are canned runner outputs plus the real runner with a
wrong suite name. It needs `--enable-tests`. The compile commands of all 1437 non-test sources are identical with and
without it (`compile_commands.json`, this tree against `catbl-gatefix`; the one difference is a precompiled-header stub,
`build-support/empty.cc`), so `RULES.md` §3's configure line now carries it.

**Seeds.** `LoRaDistributionSampler` draws from the global stream (1.1), so this suite's statistics move with `RngRun`.
G193 runs the default (`RngRun=1`), which is deterministic. Swept over `NS_GLOBAL_VALUE=RngRun=1..50` on 2026-12-10,
every rewritten assertion passes 50/50, after TEST 11 was changed from one 1 m step to the RMS of 200 (the single step
failed 2/50). One assertion that was already there fails 2/50: TEST 57's soft-threshold PDR window (0.45, 0.55) over
1000 draws, at runs 3 and 39 (0.550 and 0.553). It is left as it is, because it is not stale. Binomial noise about a PDR of 0.5 would put that window 3.2 standard
errors out on each side, about 0.2 % failures, not 4 %. So either the PDR at threshold is not centred on 0.5 or the
draws are not independent. The cause is not established (RESEARCH). A run that is not the default can turn G193 red.

**Seeds, 2026-12-11: resolved.** A serial sweep over RngRun 1..200 found five seed-fragile assertions. Each cause was
measured, and each fix is in the test, not the engine:
- **TEST 57** (9/200): the draws were not independent. Position uncertainty (Sub.21, on by default) puts its range bias
  into the link budget (`rangeErrorNoLinkLeak` false), and the probe's one draw set the threshold for all trials:
  expected-PDR SD 0.017 across seeds, residual exactly binomial. Fixed in `75489137d`.
- **TEST 50** (8/200): the same leak. At zero true range a ~5 m GPS error adds 20-35 dB, so total loss ran 32-67 dB
  and rx power fell under the -40 dBm AGC trigger. Sub.21 pinned off in the test.
- **TEST 11b** (1/200) and **TEST 65** (1/200): estimator noise; the windows were 3.3 and 3 standard errors. Pooled
  over six independent links at the same distances.
- **TEST 41** (1/200): see S.6. The test now runs the clean channel its message describes.
Parallel sweeps (`xargs -P`) give failures that do not reproduce serially; sweep this suite serially.

### S.6 A deep fade slips the PLL whatever the SNR — RECORDED (suspected engine defect)

`PllSubmodule::ProcessPllLoop` (`lora-pll-submodule.cc:44`) declares a cycle slip with probability 0.6 whenever
`fadingLossDb > 18`, and a slip forces the phase error to pi and unlocks the loop. The rule reads the fade depth,
not the post-fade SNR, so a strong link loses lock in a fade it would track: TEST 41 at RngRun 157 lost lock on a
20.2 dB Rayleigh fade at 55.8 dB SNR. A slip should depend on the SNR (or the loop's phase-error variance at that
SNR), not on a fixed fade depth. Changing it is an engine change and moves every result in which PLL lock
reaches a decision (CAMPAIGN). Whether any campaign's decisions read `pllLocked` (they run ULTRA_FAST) was not
checked.


## T. The two-phase line's flags (2026-12-15)

### T.1 `--twoPhase*`, `--subjDeadPoll*` and `--caFilterReseed` do not validate their values — RECORDED

`--twoPhaseExitDwell` is a `uint32_t` read with no range check: `0` is accepted (and behaves as 1, a single counted cycle), `-3` wraps to 4294967293 (the rule then
never lets U go false). `--twoPhaseLockLevelM2` and `--twoPhaseReentryM2` accept negative values and a lock level above the re-entry level (U then flips on
every cycle that lies between them); `--subjDeadPollVeto` and `--subjDeadPollVetoProbeEvery` likewise (probe-every 0 never probes, which `ca_tbl_zerogain_test` pins as
a defined behaviour). Probed on 2026-12-15 at seed 7, 20 s: every one of these runs exits 0 without a message. The registered runs (REG-B, REG-C) use only valid
values, so no result is affected. G199 (`scripts/two_phase_gate.sh`) therefore cannot check that a bogus value is refused, and says so in a NOTE line rather than
passing a check it did not make. Fixing it is a flag-validation change in `scratch/ca_tbl_causal_sim.cc`, out of scope for the merge that recorded it.
