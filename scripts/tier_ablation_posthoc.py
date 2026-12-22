#!/usr/bin/env python3
"""TIER-ABLATION, exploratory, after the verdicts: where the energy differences come from. Changes no verdict.
Mean radio energy per subject-hour, split by radio, all subjects of a run, seeds 2401-2420; and seeds arrived, summed over cells.
usage: tier_ablation_posthoc.py <uwboff outdir> <tier-ablation outdir>
"""
import csv, os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import uwboff_analyse as ub  # noqa: E402

V = [("full", "FULL", "ca_tbl_full"), ("no-UWB", "CAP", "ca_tbl_full"), ("no-2.4", "NO24", "ca_tbl_two_tier"), ("no-868", "NO868", "ca_tbl_no868")]
COL = ("j_868", "j_2p4", "j_uwb", "totalJ")


def cell(out, st, v, arm):
    q = []
    for s in ub.SEEDS:
        rows = [r for r in csv.DictReader(open(os.path.join(out, f"E_{st}_{v}", f"s{s}", "subject_summary.csv"))) if r["arm"] == arm]
        q.append([np.mean([float(r[c]) / (float(r["steps"]) * 2.5 / 3600) for r in rows]) for c in COL])
    return np.mean(q, axis=0)


if __name__ == "__main__":
    if len(sys.argv) != 3:
        print(__doc__); sys.exit(2)
    o1, o2 = sys.argv[1:3]
    print("| cell | " + " | ".join(l for l, *_ in V) + " |\n|---|" + "---|" * len(V))
    A = {}
    for st in ub.SITES:
        for l, v, arm in V:
            A[st, l] = cell(o1 if l in ("full", "no-UWB") else o2, st, v, arm)
        print(f"| {st} | " + " | ".join(" / ".join(f"{x:.1f}" for x in A[st, l]) for l, *_ in V) + " |")
    print("| mean | " + " | ".join(" / ".join(f"{x:.1f}" for x in np.mean([A[st, l] for st in ub.SITES], axis=0)) for l, *_ in V) + " |")
