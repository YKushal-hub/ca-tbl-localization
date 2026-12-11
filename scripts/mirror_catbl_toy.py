#!/usr/bin/env python3
"""Toy campaign directory for `lost_catbl_analyse.py --selftest` (synthetic numbers; NOT a result of anything).
usage: mirror_catbl_toy.py <outdir> <beats|trades|notbeat|invalid> [nseeds=8]
Writes <outdir>/{build.sha256,RUN.md,bin/} and <outdir>/<A_cur|B_cur>_<off|on>/s<seed>/{rc,run_id.txt,run.log,arm_summary.csv,
subject_summary.csv,trace_*.csv,subjtrace_*.csv}. Scenarios: beats = CA-TBL cheaper everywhere at equal A; trades = cheaper but A lower in B_cur;
notbeat = not cheaper; invalid = beats data with one flag-ON cell missing its LOST-1 line; d3fail = beats data, but the detector fires often in B_cur."""
import hashlib
import os
import sys

import numpy as np

BIN = "ns3.47-ca_tbl_causal_sim-optimized"


def main():
    out, sc = sys.argv[1], sys.argv[2]
    n = int(sys.argv[3]) if len(sys.argv) > 3 else 8
    rng = np.random.default_rng(1)
    os.makedirs(os.path.join(out, "bin"), exist_ok=True)
    open(os.path.join(out, "bin", BIN), "wb").write(b"toy binary")
    h = hashlib.sha256(b"toy binary").hexdigest()
    open(os.path.join(out, "build.sha256"), "w").write(f"{h}  {BIN}\n")
    open(os.path.join(out, "RUN.md"), "w").write("toy\n")
    for cfg in ("A_cur", "B_cur"):
        for mode in ("off", "on"):
            for i in range(n):
                s = 3241 + i
                d = os.path.join(out, f"{cfg}_{mode}", f"s{s}")
                os.makedirs(d, exist_ok=True)
                open(os.path.join(d, "rc"), "w").write("0\n")
                cmd = (f"/x/{BIN} --specProfile=true --sparseRangeGeometry=true --duration=1800 --trace=true --arms=ca_tbl_full,fixed_threshold,static_2p4 "
                       f"--benefitArm=ca_tbl --benefitLambda=100 --benefitSkip868=true --acquireMirrorTest=true --lostModeInflate={'true' if mode == 'on' else 'false'} "
                       + ("--boxHalf=750 --finderMode=1 " if cfg == "B_cur" else "") + f"--seed={s}")
                open(os.path.join(d, "run_id.txt"), "w").write(f"abc\nbuild x | {cmd}\nsource deadbeef dirty 0 profile optimized\nbinary sha256 {h} /x/{BIN}\n")
                log = "    TII-1 benefitSkip868 (ca_tbl_full, lambda 100.000000 m^2/J): 868 MHz slots considered 100, skipped 40 (all measured nodes)\n"
                for arm in ("ca_tbl_full", "fixed_threshold", "static_2p4"):
                    if sc == "invalid" and cfg == "A_cur" and mode == "off" and i == 0 and arm == "fixed_threshold":
                        continue
                    log += f"DD79 acquireMirrorTest ({arm}): tag-0 windows tested 30, reflections applied 1; v6 diagnostics: largest statistic 3\n"
                if mode == "on":
                    bfire = 40 if (sc == "d3fail" and cfg == "B_cur") else 1
                    for arm in ("ca_tbl_full", "fixed_threshold", "static_2p4"):
                        if False:
                            continue
                        f0 = (3 if cfg == "A_cur" else bfire) if arm == "ca_tbl_full" else 1
                        log += f"    LOST-1 lostModeInflate ({arm}): fired {f0 + 2} times (tag 0 {f0})\n"
                open(os.path.join(d, "run.log"), "w").write(log)
                arms = {"ca_tbl_full": 0, "fixed_threshold": 1, "static_2p4": 2}
                with open(os.path.join(d, "arm_summary.csv"), "w") as f1, open(os.path.join(d, "subject_summary.csv"), "w") as f2:
                    f1.write("arm,cep95M,tFirstFixS\n")
                    f2.write("arm,subjectId,totalJ,cep95M\n")
                    for arm in arms:
                        f1.write(f"{arm},{20 + rng.normal():.2f},30\n")
                        base = {"ca_tbl_full": 9.0, "fixed_threshold": 12.0, "static_2p4": 7.5}[arm]
                        if sc == "notbeat" and arm == "ca_tbl_full":
                            base = 12.6
                        e = base + rng.normal(0, 0.3)
                        for k in range(1, 6):
                            f2.write(f"{arm},{k},{e:.3f},10\n")
                        # share of cycles within 25 m
                        okfrac = 0.97
                        if arm == "ca_tbl_full" and cfg == "A_cur":
                            okfrac = 0.975
                        if sc == "trades" and arm == "ca_tbl_full" and cfg == "B_cur" and mode == "off":
                            okfrac = 0.90
                        if False:
                            okfrac = 0.95
                        okfrac += rng.normal(0, 0.004)
                        def trace(path, lost_extra):
                            ok = rng.random(720) < okfrac
                            err = np.where(ok, 10.0, np.where(rng.random(720) < lost_extra, 400.0, 60.0))
                            with open(path, "w") as g:
                                g.write("t,errM\n")
                                for j, v in enumerate(err):
                                    g.write(f"{2.5 * (j + 1)},{v:.2f}\n")
                        lostshare = 0.9 if False else 0.2
                        trace(os.path.join(d, f"trace_{arm}_seed{s}.csv"), lostshare)
                        for k in range(2, 6):
                            trace(os.path.join(d, f"subjtrace_{arm}_seed{s}_subj{k}.csv"), 0.2)


main()
