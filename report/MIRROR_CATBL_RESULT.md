# MIRROR-CATBL result: the camp-line mirror test (`--acquireMirrorTest`, DD 79) on every cell, CA-TBL against the flat threshold

Registration: `report/PREREG_MIRROR_CATBL.md` (commit d5bc7e45f, runner and analyser `scripts/mirror_catbl_run.sh`, `scripts/mirror_catbl_analyse.py`, toy generator `scripts/mirror_catbl_toy.py`). Seeds 3241-3260, 20 per configuration, A_cur and B_cur, `--lostModeInflate` off (primary) and on (secondary), paired by seed, bootstrap B = 10000, rng 20261004. Campaign `campaigns/mirror_catbl_2026-12-11`; registered binary sha256 5f4fec75... (the LOST binary). Analysis output (not in the repo): `report/records/catbl_two_phase/mirror_analysis.txt` (original `/home/kushal/catbl_work/mirror_analysis.txt`).

**Verdict: DOES NOT BEAT** (energy is not lower with a CI upper bound below 0 in A_cur). Primary cells (`--lostModeInflate=false`), `ca_tbl_full` minus `fixed_threshold`:

| Config | dE (J) [95% CI] | energy rule | dA5 [95% CI] | accuracy margin |
|---|---|---|---|---|
| A_cur | +0.24 [+0.03, +0.47] | not met | -0.015 [-0.049, +0.020] | not met |
| B_cur | -3.15 [-3.27, -3.04] | met | +0.001 [-0.001, +0.003] | met |

Secondary (lostModeInflate on, not the verdict): A_cur dE +0.11 [-0.08, +0.30], dA5 -0.006; B_cur dE -2.87, dA5 +0.004.

- The mirror test is part of the preset since DD 79/80 and runs in every later campaign and pilot (`--acquireMirrorTest=true`).
- A_cur still spends more than FT: the cause is the 868 MHz occupancy found in ZEROGAIN-CATBL.
- Led to: ZEROGAIN-CATBL.

Provenance caveat: LOST and MIRROR share binary 5f4fec75 although their registered commits differ.
