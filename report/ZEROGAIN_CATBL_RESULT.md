# ZEROGAIN-CATBL result: `--benefitZeroGainCheapest` (ZG-1, DD 83) on top of DD 79

Registration: `report/PREREG_ZEROGAIN_CATBL.md` (commit d7d18bb43; runner and analyser `scripts/zerogain_catbl_run.sh`, `scripts/zerogain_catbl_analyse.py`, `scripts/zerogain_catbl_toy.py`; mechanism ab5eb2c8c). Seeds 3261-3280, 20 per configuration, A_cur and B_cur, flag on (primary) and off (a replication of MIRROR-CATBL), `--acquireMirrorTest=true`, `--lostModeInflate=false`. Paired by seed, bootstrap B = 10000, rng 20261004. Campaign `campaigns/zerogain_catbl_2026-12-11`; registered binary sha256 571c2b0dbcc4bb98c0011b28699c11ccd73ba257dcafdf18f49daee9d66aa64c. Analysis outputs (not in the repo): `report/records/catbl_two_phase/zerogain_corrected.txt` (original `/home/kushal/catbl_work/zerogain_corrected.txt`) (the one to cite) and `report/records/catbl_two_phase/zerogain_strict.txt`.

**Verdict: TRADES** (energy is lower everywhere but A(25 m) fails the margin in A_cur).

| Config | dE (J) [95% CI] | energy rule | dA5 [95% CI] | accuracy margin (lower bound > -0.010) |
|---|---|---|---|---|
| A_cur | -0.63 [-0.83, -0.45] | met | -0.027 [-0.063, +0.007] | not met |
| B_cur | -3.21 [-3.39, -3.03] | met | -0.001 [-0.005, +0.001] | met |

- The traced cause of A_cur's energy failure in BEN, LOST and MIRROR: CA's subjects sat on 868 MHz 63.6% of the time against FT's 20.0%. The zero-gain rule moves them to 27.8% and lowers energy by 1.13 J (prediction Z2: -1.13 [-1.31, -0.95], SUPPORTED; Z1 occupancy -0.358 SUPPORTED), at the price of more switching (868 <-> 2.4 GHz switches per subject 39.4 -> 84.8) and a lower dA5 (-0.022 [-0.051, +0.006] on the on-minus-off difference).
- B_cur unchanged by the flag (Z3 SUPPORTED: dE -0.03, dA 0.000). The flag leaves `fixed_threshold` and `static_2p4` byte-identical (Z4: 4560 comparisons, 0 differing).
- Descriptive off cells reproduce MIRROR: A_cur dE +0.50, dA5 -0.005.
- Led to: ZEROGAIN on as the base of every later pilot (W7 = ZEROGAIN + KeepLift + ReachSigma + EscOnly), then the two-phase design (`report/CATBL_TWO_PHASE_RESULTS.md`).

**Disclosure.** `report/records/catbl_two_phase/zerogain_strict.txt` reads INVALID because its analyser carried the wrong binary hash, 5f4fec75 (the LOST/MIRROR binary). The campaign binary is 571c2b0d. The hash was corrected in the analyser after the run (commit b89cd9f17) and the correction was disclosed; the tables in `report/records/catbl_two_phase/zerogain_strict.txt` and `report/records/catbl_two_phase/zerogain_corrected.txt` are identical, and the corrected file carries the verdict.
