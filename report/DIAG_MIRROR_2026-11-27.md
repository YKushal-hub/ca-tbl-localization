# Diagnosis: the camp-line mirror lock (2026-11-27)

Cause of REALISTIC-14 T1 (ROAD3, ours − flat threshold +145 s [2, 416]), and a large share of the arrival-time variance at
the ROAD-type sites in REALISTIC-11 and REALISTIC-14, for every design.

## What is negative and what is positive (REALISTIC-14 ROAD3, ours − flat threshold, time to reach, 20 seeds)
- Mean +145 s. One seed, 2313, contributes +2638 s: ours never reaches the worker; the threshold design reaches it in 1562 s.
- The other 19 seeds: 11 slightly later (+2 to +128 s), 3 sooner (−2 to −55 s), 6 equal. Mean without 2313: about +14 s.
- t25 (first within 25 m after the alarm): 18 of 20 equal at 0 s; seed 2313 +4200 s (never); seed 2320 −2 s.

## Mechanism (seed 2313, traced rerun on the frozen REALISTIC-14 binary; it reproduces the campaign trace byte for byte)
1. Geometry. At t = 20 s both searchers (501, 502) stand at the base camp (−4000, 2350), directly below gateway 101 (−4000, 2750). The
   other gateways are 4 and 8 km away and reach the worker only on noisy 868 MHz RSSI. Every precise anchor lies on the line x = −4000.
2. The worker starts at (−3976, 2352): 24 m from that line. The reflection across the line fits every range from those anchors exactly.
   The two roots are about 48 m apart.
3. The particle acquisition hands over after 8 cycles (t ≈ 20 s) at (−4012, 2305), with a spread of 5.75 m. That is the mirror side,
   about 60 m from the worker, roughly 10 standard deviations off (`PFACQ_HANDOVER cycles=8 ... sd=5.75` in run.log).
4. From then on, the worker walks east along the road and the estimate walks west at the same speed. At t = 100-600 s the estimate is
   7-73 m from the exact reflection of the truth across x = −4000, while the error grows to 1.4 km. The filter's traceSigma stays at
   5-60 m², so it is confident.
5. Signature: on the mirror track the searchers' 2.4 GHz ranges have persistent one-sided normalised residuals (z = +5 to +12 at
   t = 250-375 s). The magnetometer-referenced IMU moves the estimate east each cycle, and the ranges pull it back west.
6. The threshold design's filter happened to inflate (traceSigma 3335 m² at 1650 s) and crossed DD 34's 500 m re-acquisition
   threshold: 6 tag-0 re-entries, so it recovered. Ours stayed confident: 0 re-entries. DD 29 (`--acquireSideOfRoad`) resolves only
   the mirror across the gateway line y = 2750, not this one.

## How common (estimate within 100 m of the reflection across x = −4000 and error > 200 m, at t = 300 s)

| cell | REALISTIC-11 ours / threshold / 2.4 only | REALISTIC-14 ours / threshold / 2.4 only |
|---|---|---|
| ROAD3 | 2 / 3 / 6 of 20 | 4 / 4 / 2 of 20 |
| ROAD3F4 | 4 / 4 / 4 | 3 / 3 / 1 |
| CREW10 | 3 / 3 / 4 | 3 / 3 / 1 |
| CREW15 | 4 / 4 / 5 | 2 / 2 / 0 |

Confidently wrong at the alarm (error > 200 m, sqrt(traceSigma) < 30 m, t = 3000 s), REALISTIC-14: 17 design-runs over all cells. 14 are
this mirror; 3 are not (RAND3 static_2p4 s2303 and s2306, ROAD3MUL s2310).

## Reading
- It is a shared defect of the filter and acquisition stack (every design uses it), not of our escalation rule. Which design locks on a
  given seed is close to a coin flip at hand-over, so it moves the paired arrival differences by thousands of seconds in a few seeds.
  That is why the ROAD-site intervals are wide (REALISTIC-14 H1/H2 "intervals too wide") and why the T1 sign changed between REALISTIC-11
  (ours sooner, −279 s) and REALISTIC-14 (ours later, +145 s).
- System-side information that separates the roots exists: the known anchor positions (collinearity is computable), the IMU with its
  magnetometer heading (the mirror track moves against it), and the persistent one-sided residuals.

## Next (fix, to be registered)
A default-off switch that tests the reflected root whenever the anchors in use are collinear, and switches only on a sourced
likelihood-ratio test. Development seeds from 900; then a fresh-seed registered campaign over the ROAD-type cells, all designs.
