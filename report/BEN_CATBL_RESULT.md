# BEN-CATBL result: the predicted-benefit rule on CA-TBL (`--benefitArm=ca_tbl`) against the flat threshold

Registration: `report/PREREG_BEN_CATBL.md` (commits 18a25b298, amended 8677424fc before any cell). Runner `scripts/ben_catbl_run.sh`, analyser `scripts/ben_catbl_analyse.py`. Seeds 3201-3220, 20 per configuration, A_cur and B_cur (plus the PIN_PRE_DD27 pin cells), paired by seed, bootstrap B = 10000, rng 20261004. Campaign run 2026-12-11 (`campaigns/ben_catbl_2026-12-11`: frozen 07:03 UTC at source 18a25b298, resumed at 8677424fc, done 08:47 UTC, both "dirty 0"; binary sha256 aa4f5d27... in `build.sha256`). Written 2026-12-15 from `report/records/catbl_two_phase/ANALYSIS_REPORT.md` (original `/home/kushal/catbl_work/ANALYSIS_REPORT.md`) section 1; the campaign directories are not touched.

**Verdict: DOES NOT BEAT.** CA-TBL driven by the benefit rule does not meet the registered energy-and-accuracy rule on both configurations.

| Config | dE (J) | dA5 (25 m, five workers) |
|---|---|---|
| A_cur | +0.16 (raw recompute +0.155) | -0.0066 (raw recompute) |
| B_cur | -3.11 (raw -3.112) | +0.0003 (raw recompute) |

- B_cur works: about 3.1 J cheaper with accuracy unchanged, as in every later campaign.
- A_cur fails on energy: CA spends more than FT. Its subjects sit on 868 MHz far more than FT's (the traced cause is in `ZEROGAIN_CATBL_RESULT.md`).
- Led to: ZEROGAIN-CATBL (DD 83), after LOST (DD 86) and MIRROR (DD 79) found the same A_cur energy failure.

**Disclosure: BEN has no analysis file.** No analysis output file (a `ben_analysis` counterpart of the other three campaigns) was written at the time. The figures above are recomputed from the campaign's raw output with `scripts/ben_catbl_analyse.py` (analyser at `catbl-lost/scripts/ben_catbl_analyse.py` at the time) and agree to the digits shown with the two decimals recorded in `report/records/catbl_two_phase/ANALYSIS_REPORT.md`; no CI is recorded here. The verdict string above is the analysis report's, not an analyser output file's.

Also disclosed: the `lostwFTdn2` development run (a LOST detector development set) used BEN's registered seeds 3201-3214 as Phase A material, before the LOST registration.
