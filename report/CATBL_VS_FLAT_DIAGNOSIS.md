# Why CA-TBL's covariance-based switching does not beat the flat threshold

**Post-hoc synthesis, not a registered result** (2026-12-11). It re-reads registered campaigns and the code; no cell
was run for it. Section 1 is arithmetic on the current preset (`kSpecProfile`, `scratch/ca_tbl_causal_sim.cc:18668-18676`,
`:18806`). Sections 2-4 cite registered campaigns, each dated: the older ones predate PRESET-5 and DD 27.

## Answer in one paragraph

CA-TBL does not lose to the flat threshold because its threshold is badly *adapted*. It loses because, in the adopted
preset, **it is the flat threshold**. The calibrated score uses only trace(P), and its fitted thresholds land on the
flat arm's own numbers (§1). Beyond that, the decision has almost no leverage. Giving the flat arm the *true* position
error instead of trace(P) gained nothing (§2), so no smarter reading of the covariance, adaptive or learned, can win.
The one adaptive rule that beats the flat threshold decides on something different: the **expected benefit of a tier
per joule**, not current uncertainty. That rule (TII-1, `--benefitLambda`) has beaten the flat threshold on energy, at
equal accuracy, in three registered campaigns (§4). It is wired only to the `fixed_threshold` arm, not to CA-TBL.

## 1. In the preset, CA-TBL's rule is a trace(P) threshold at the flat arm's values

The preset sets `pcsForm=calibrated` with CAL-03's fit: W1 = 2.994675 on term 1 = 10 / (10 + trace P), **W2 = 0 on
geometry (GDOP)**, and W3 = 0.005325 on the line-of-sight fraction (at most 0.0053). So

PCS = 29.94675 / (10 + trace P) + [0, 0.0053], and PCS < thr  ⇔  trace P > 29.94675 / thr − 10.

| decision | CA-TBL threshold (PCS) | as trace P (m²) | `fixed_threshold` (DD 20, T = 12) |
|---|---|---|---|
| escalate 2.4 GHz → UWB | `pcsThrUp2p4` 1.376873 | **11.75–11.83** | trace > **12** |
| demote UWB → 2.4 GHz | `pcsThrDownUwb` 1.880221 | **5.93–5.97** | trace < T/2 = **6** |
| escalate 868 → 2.4 GHz | `pcsThrUp868` 1.64235 | 8.23–8.29 | trace > 12 |
| demote 2.4 GHz → 868 | `pcsThrDown2p4` 1.542098 | 9.42–9.49 | trace < 6 |

On the UWB decision, the one that costs energy, the two rules differ by less than 0.3 m². They differ only on
868 ↔ 2.4 GHz. That decision barely changes what is measured: with the dual base (`--loraDualBase`), both LoRa tiers are
ranged every cycle at either tier (ACC-A diagnosis §3: 73 % against 69 % of fixes solved on 2.4 GHz ranges). **Level is
the expected outcome, not a surprise.** Every registered comparison since finds it: B4-4 (`fixed_threshold` matched
it in every cell, and beat it under gottschalk, sign test p = 0.031), PRESET-2, PRESET-3 and CAMP-FINAL2 ("PCS earns
nothing against the trace in any cell").

## 2. The decision is not where the leverage is: the oracle ceiling

ORACLE-ESC (registered 2026-10-21, `report/PREREG_ORACLE_ESC.md`; `report/paper_tables/nohw_section.md` §1) gave
`fixed_threshold` the **true** squared position error in place of trace(P), at T = 3, 12, 50 and 200 m², in the 5 km and
endgame configurations, over 20 seeds. 22 of 24 paired intervals include 0. Against the non-dominated trace settings, no
oracle setting improves accuracy or energy.

A covariance-based (or learned) confidence is an *estimate* of that error. If knowing the error exactly does not move
the curve, no better estimate can. "Make the threshold adapt better" is refuted at its ceiling for those
configurations. This predates DD 27 (2026-11-20); it was not re-run on the current preset.

## 3. Why the switching logic has so little leverage, and what is wrong in it

**Why leverage is low** (ACC-A diagnosis, 2026-10-09 build; shares not re-measured on the current preset):
- **The 868 ↔ 2.4 decision is neutralised** by the dual base (above).
- **Shared mechanisms make most tier moves.** In the endgame the NW-4 URGENT-query hook, which both hybrid arms run,
  made 85.4 % of `ca_tbl_full`'s escalations and 99.5 % of `fixed_threshold`'s. At 5 km no finder is in UWB reach, so
  UWB preconditions decide, not the rule.
- **There is little accuracy left to buy.** In the endgame 2.4 GHz alone gives CEP50 ≈ 3.5 m, and extra UWB cycles
  add energy, not accuracy (V5-C2B: always escalating when reachable, ×1.59 energy, CEP95 +0.5 m).

**What is wrong in the adaptive logic itself:**
1. **Geometry, the only scenario-varying input, was fitted out.** CAL-03's fit (`report/CAL03_RESULTS.md`) put W2 = 0
   on GDOP and 0.18 % on line-of-sight. What is left is a monotone function of trace(P), which is the flat rule.
2. **trace(P) does not rank error consistently across scenarios.** At three gateways it ranks error the right way, but
   weakly (held-out ρ = −0.28). At eight gateways on a ring it ranked error **backwards** (CAL-02, ρ = +0.315 held-out;
   TECH_DEBT N.16). The filter's covariance is also overconfident: R95 coverage 0.31–0.73 in B4 (B4-7). A threshold on a
   number that means different things in different deployments cannot adapt to them.
3. **The thresholds that would make it adaptive were never fitted.** `pcsThrUp2p4` and `pcsThrUpUwb` are UNFITTED in
   CAL-03: 0 positive cycles ("UWB would solve" was never true on a fit cycle), so they kept legacy firing rates. The
   fitted escalation threshold `pcsThrUp868` has held-out F1 0.153.
4. **The trace measures only size, not shape.** It cannot tell an elongated error ellipse from a round one. That is
   exactly the case DD 27 created: three gateways on one ridge give an error long across the line and short along it.
   Neither trigger sees this: both read only trace(P) (`ComputePcs` takes `traceSigma`).
5. **The operating point is dominated.** ACC-A-OPPOINT (2026-10-09): `fixed_threshold` at T = 25 m² matched
   `ca_tbl_full`'s availability and accuracy for 4.19 J less per node. CA-TBL's thresholds sat inside the
   single-threshold curve.

## 4. What does beat the flat threshold: deciding on expected benefit per joule

TII-1, the predicted-benefit rule (`--benefitLambda`; with the 868 MHz skip), chooses a tier by the expected reduction in
position variance per joule it buys, and skips the 868 MHz slot when that is low. Registered results:

| campaign (source) | at 5 km, subject J against FT12 | five-worker A(25 m) against FT12 | endgame J, FT12 → BEN |
|---|---|---|---|
| PARETO-1 (`0a794076`, 2026-11-20) | BEN1000 13.30 → 9.12 J, −4.18 [−4.63, −3.75] | −0.010 [−0.018, −0.004] | 26.4 → 18.3–18.9 at equal A(25 m) |
| PARETO-2 (`a74404c5`, TII-2) | −1.16 [−1.47, −0.85] | −0.000 [−0.011, 0.014] | 26.1 → 19.6–19.7 |
| PARETO-3 (`7e63e296b`, 2026-11-25) | BEN10 14.16 → 11.02 J, −3.14 [−3.42, −2.86] | −0.001 to −0.002 | — |

- **The saving comes from the skip, not the trigger.** Without the skip (BNS100), the trigger does not differ from FT12
  in A (PARETO-3 P3: −0.19 [−0.42, 0.04] J). The useful adaptive decision is *not using* a tier whose expected benefit
  is low. *When* to escalate on current uncertainty is not the useful decision.
- **Limits.** Every PARETO campaign is NO-GO on its primary rule. On those seeds the 2.4 GHz-only arm also met
  A(25 m) ≥ 0.95 (0.954–0.984) at 6.1–7.6 J, and every hybrid cost 1.5–2.1× that. DD 55 (development seeds 711-716, DD 54 on,
  six seeds, not evidence) saw the skip cost crew availability at the office and random-gateway sites. PARETO-1 saw
  lost-worker CEP95 at 5 km rise from about 4 m to 7–10 m under BEN.

## 5. How to correct it

None of these is tuning. Each is an engine or preset change, so each is a registered campaign with its rule stated before
the first cell (RULES rule 13). They are listed in the order the evidence supports.

1. **Give CA-TBL the decision that works: benefit per joule, not uncertainty above a threshold.** Wire TII-1 into
   `ca_tbl_full` (today it switches only the `fixed_threshold` arm), so that CA-TBL's claim rests on a rule that has beaten
   the flat threshold three times. The registered comparison is CA-TBL+BEN against FT12 *and* against 2.4 GHz only, at
   the office, random-gateway and road sites DD 55 flagged, with crew availability as a co-primary metric.
2. **Make the score carry information the trace lacks, and test it at its ceiling first.** Candidates: the covariance's
   largest eigenvalue, or the variance along the gateway line (the DD 27 ridge case); next-tier reachability (anchors in
   UWB range, already observed by the evidence gate); and the predicted variance reduction of each tier. Before any
   calibration, repeat ORACLE-ESC on the current preset, adding a "true error along the worst axis" oracle. If that
   ceiling is also null, stop: no score will move the curve.
3. **Fix the covariance before trusting a covariance trigger.** R95 coverage of 0.31–0.73 and a scenario-dependent
   error ranking (N.16) mean trace(P) is not a calibrated uncertainty. A NEES-consistency check per geometry (3
   gateways, ring, ridge) should precede any re-fit of thresholds.
4. **If none of that moves the curve, state the finding.** The paper already says the flat threshold performs as well
   (DD 55). The defensible claim is then the tiered architecture with an opportunistic LoRa tier and a need-gated UWB
   tier (V5-C2B §2), with the threshold form shown not to matter (ORACLE-ESC). "CA-TBL's adaptive threshold beats a
   flat threshold" is not supported by any registered campaign, and cannot be made true by choosing constants.

## Sources

`report/ACC_A_DECISION_DIAGNOSIS.md`, `report/ACC_A_OPPOINT_RESULTS.md`, `report/CAL03_RESULTS.md`,
`report/B4_SWITCHING_RESULTS.md`, `report/V5_C2B_RESULTS.md`, `report/A6_HYSTERESIS_RESULTS.md`,
`report/PREREG_ORACLE_ESC.md` and `report/paper_tables/nohw_section.md`, `report/PREREG_PARETO1.md`,
`report/PREREG_PARETO2.md`, `report/PREREG_PARETO34.md`, `report/CAMP_FINAL2_RESULTS.md`, `report/GOAL_STATUS.md`,
`docs/DESIGN_DECISIONS.md` §55, `src/lora-physics-engine/model/ca-tbl-policy.cc:1683-1772`.
