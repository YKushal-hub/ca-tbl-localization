# LOST-CATBL result: the lost-mode detector (`--lostModeInflate`) on CA-TBL against the flat threshold

Registration: `report/PREREG_LOST_CATBL.md` (commit b6ab531a8; runner and analyser e2cc76315, `scripts/lost_catbl_run.sh`, `scripts/lost_catbl_analyse.py`, toy generator `scripts/lost_catbl_toy.py`). Seeds 3221-3240, 20 per configuration, A_cur and B_cur, flag off and on, paired by seed, bootstrap B = 10000, rng 20261004. Campaign `campaigns/lost_catbl_2026-12-11`; registered binary sha256 5f4fec75d1d27f9ecf914f1afe82232c68c602dca893959cecc9db20fdc85ddf (shared with MIRROR-CATBL although the registered commits differ). Analysis output (not in the repo): `report/records/catbl_two_phase/lost_analysis.txt` (original `/home/kushal/catbl_work/lost_analysis.txt`), 0 validity problems.

**Verdict: DOES NOT BEAT** (energy is not lower with a CI upper bound below 0 in A_cur). Primary cells are the flag-on cells, `ca_tbl_full` minus `fixed_threshold`:

| Config | dE (J) [95% CI] | energy rule | dA5 [95% CI] | accuracy margin (lower bound > -0.010) |
|---|---|---|---|---|
| A_cur | +0.39 [+0.12, +0.66] | not met | +0.005 [-0.046, +0.057] | not met |
| B_cur | -2.97 [-3.17, -2.76] | met | +0.011 [+0.005, +0.020] | met |

- Detector (flag on, A_cur): firings per run 7.8 on ca_tbl_full (6.5 on tag 0), 11.2 on fixed_threshold; the detector helps the tag-0 tail on CA (fraction of errM > 100 m 0.247 off, 0.069 on) but not energy.
- B_cur saves 2.97 J with accuracy up by 0.011; the TII-1 skip rule skips 99.5% of the 868 MHz slots it considers.
- Not adopted as a result of this campaign. The flag stays in the tree, default off (DD 86).
- Led to: MIRROR-CATBL, then ZEROGAIN-CATBL.

Provenance caveats: LOST and MIRROR share binary 5f4fec75. The `lostwFTdn2` development run used BEN's registered seeds 3201-3214 as Phase A development material, before this registration.
