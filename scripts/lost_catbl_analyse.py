#!/usr/bin/env python3
"""LOST-CATBL analysis (report/PREREG_LOST_CATBL.md). Reads only <dir>/<cfg>_<off|on>/s<seed>/ and <dir>/bin, <dir>/build.sha256, <dir>/RUN.md;
writes nothing. Prints every number and the verdicts by the registered rules.

Cells: A_cur and B_cur (the current preset), each with --lostModeInflate=false (off) and =true (on), seeds 3221-3240, arms ca_tbl_full, fixed_threshold, static_2p4.
PRIMARY (the verdict), on the flag-ON cells only: the BEN win rule, verbatim, paired by seed, ca_tbl_full - fixed_threshold, per configuration:
  CA-TBL BEATS the flat threshold iff, in EVERY registered configuration, the upper bound of the energy difference CI is below 0 AND the
  lower bound of the A(25 m) difference CI is above -0.010. If energy is lower everywhere but A(25 m) fails the margin anywhere: TRADES.
  Otherwise: DOES NOT BEAT.
DETECTOR predictions (flag ON - OFF, paired by seed, ca_tbl_full): D1, D2, D3 (see detector()). Each is reported SUPPORTED / FALSIFIED.
INVALID (no verdict, no detector claim) if any validity condition fails (see validity()).
Bootstrap: scripts/camp_spec_analyse.ci, B = 10000, numpy default_rng(20261004) re-seeded before EVERY interval.

usage: lost_catbl_analyse.py <campaign dir>
       lost_catbl_analyse.py --selftest <toy dir>   (toy data only: seeds are the s* directories found, the registered hash is not required;
                                                    the output is headed SELFTEST and is not a campaign result)
"""
import csv
import hashlib
import math
import os
import re
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import camp_spec_analyse as cs  # noqa: E402
from goal_report import cell as goal_cell  # noqa: E402

REG_SHA = "5f4fec75d1d27f9ecf914f1afe82232c68c602dca893959cecc9db20fdc85ddf"
BINNAME = "ns3.47-ca_tbl_causal_sim-optimized"
SEEDS = list(range(3221, 3241))
PRIM = ["A_cur", "B_cur"]
MODES = ["off", "on"]
CB, FT, S24 = "ca_tbl_full", "fixed_threshold", "static_2p4"
ARMS = [CB, FT, S24]
MARGIN = -0.010
LAMBDA = 100.0
D3_FIRE_MAX = 0.01      # D3: tag-0 firings per tag-0 cycle, ca_tbl_full, B_cur ON, pooled over seeds
D3_A_BAND = 0.010       # D3: |dA| CI inside +-0.010
LOSTFRAC = 100.0        # "lost" = tag-0 cycle with errM > 100 m
SEED0 = 20261004
BASE_FLAGS = ["--arms=ca_tbl_full,fixed_threshold,static_2p4", "--benefitArm=ca_tbl", "--benefitLambda=100", "--benefitSkip868=true",
              "--duration=1800", "--specProfile=true"]
SKIP_RE = re.compile(r"TII-1 benefitSkip868 \((\w+), lambda ([0-9.]+) m\^2/J\): 868 MHz slots considered (\d+), skipped (\d+)")
LOST_RE = re.compile(r"LOST-1 lostModeInflate \((\w+)\): fired (\d+) times \(tag 0 (\d+)\)")


def ci(v):
    cs.RNG = np.random.default_rng(SEED0)
    return cs.ci(v)


def fmt(t, p=3):
    return cs.fmt(*t, p=p)


def read(p):
    try:
        return open(p, errors="replace").read()
    except OSError:
        return ""


def cdir(out, cfg, mode, s):
    return os.path.join(out, f"{cfg}_{mode}", f"s{s}")


def tag0_errs(d, arm, seed):
    p = os.path.join(d, f"trace_{arm}_seed{seed}.csv")
    return np.array([float(r["errM"]) for r in csv.DictReader(open(p))], dtype=float)


def row(d, arm, seed, lost_line):
    g = goal_cell(d, arm)
    if not g:
        return None
    e = tag0_errs(d, arm, seed)
    fired, fired0 = lost_line.get(arm, (float("nan"), float("nan")))
    return {"a0": g[0], "a5": g[1], "cep95": g[2], "E": g[3], "lost0": float(np.mean(e > LOSTFRAC)), "cycles0": float(len(e)),
            "fired": fired, "fired0": fired0}


def validity(out, seeds, selftest):
    P = []
    man = os.path.join(out, "build.sha256")
    binhash = None
    if not os.path.exists(man):
        P.append("build.sha256 missing: no frozen-binary manifest")
    else:
        for ln in read(man).splitlines():
            h, _, rel = ln.partition("  ")
            f = os.path.join(out, "bin", rel)
            if not os.path.exists(f):
                P.append(f"manifest file missing: {rel}")
                continue
            if hashlib.sha256(open(f, "rb").read()).hexdigest() != h:
                P.append(f"HASH MISMATCH: {rel}")
            if rel == BINNAME:
                binhash = h
        if binhash is None:
            P.append("manifest has no line for the binary")
        elif binhash != REG_SHA and not selftest:
            P.append(f"manifest binary {binhash[:12]} is not the registered {REG_SHA[:12]}")
    if "manifest mismatch" in read(os.path.join(out, "RUN.md")):
        P.append("RUN.md records a manifest mismatch before a cell")
    sources, skipinfo, lost = set(), {}, {}
    fired_a_on = 0
    for g in PRIM:
        for mode in MODES:
            for s in seeds:
                d = cdir(out, g, mode, s)
                tag = f"{g}_{mode}/s{s}"
                rc = read(os.path.join(d, "rc")).strip()
                if rc == "":
                    P.append(f"{tag}: no rc file (cell missing or unfinished)")
                    continue
                if rc != "0":
                    P.append(f"{tag}: exit status {rc}, not 0")
                    continue
                rid = read(os.path.join(d, "run_id.txt"))
                m = re.search(r"^source (\S+) dirty (\d+)", rid, re.M)
                if not m or m.group(2) != "0":
                    P.append(f"{tag}: run_id.txt not 'dirty 0'")
                else:
                    sources.add(m.group(1))
                mb = re.search(r"^binary sha256 (\w+)", rid, re.M)
                if not mb or (binhash and mb.group(1) != binhash):
                    P.append(f"{tag}: run_id.txt binary hash is not the manifest's")
                cmd = next((ln for ln in rid.splitlines() if "--arms=" in ln), "")
                want = BASE_FLAGS + [f"--lostModeInflate={'true' if mode == 'on' else 'false'}"]
                if g == "B_cur":
                    want += ["--boxHalf=750", "--finderMode=1"]
                for fl in want:
                    if not re.search(re.escape(fl) + r"(\s|$)", cmd):
                        P.append(f"{tag}: command line lacks {fl}")
                if f"--seed={s}" not in cmd.split():
                    P.append(f"{tag}: command line lacks --seed={s}")
                lg = read(os.path.join(d, "run.log"))
                lines = {m2.group(1): (float(m2.group(2)), int(m2.group(3)), int(m2.group(4))) for m2 in SKIP_RE.finditer(lg)}
                if CB not in lines:
                    P.append(f"{tag}: no TII-1 line for ca_tbl_full (the mechanism did not run)")
                else:
                    lam, cons, sk = lines[CB]
                    skipinfo[(g, mode, s)] = (cons, sk)
                    if sk <= 0:
                        P.append(f"{tag}: TII-1 reports 0 skipped 868 MHz slots for ca_tbl_full")
                    if abs(lam - LAMBDA) > 1e-9:
                        P.append(f"{tag}: TII-1 lambda {lam}, not 100")
                if FT in lines:
                    P.append(f"{tag}: a TII-1 line for fixed_threshold: the flat arm ran the benefit rule")
                ll = {m3.group(1): (int(m3.group(2)), int(m3.group(3))) for m3 in LOST_RE.finditer(lg)}
                if mode == "on":
                    for arm in ARMS:
                        if arm not in ll:
                            P.append(f"{tag}: no LOST-1 line for {arm} on a flag-ON cell")
                    lost[(g, mode, s)] = ll
                    if g == "A_cur":
                        fired_a_on += ll.get(CB, (0, 0))[0]
                elif ll:
                    P.append(f"{tag}: a LOST-1 line on a flag-OFF cell (the flag leaked)")
                if not os.path.exists(os.path.join(d, "arm_summary.csv")):
                    P.append(f"{tag}: arm_summary.csv missing")
    if fired_a_on == 0 and not any("no rc" in p for p in P):
        P.append("0 firings of ca_tbl_full in A_cur ON across all seeds (the mechanism did not run: FALSIFIER)")
    if len(sources) > 1:
        P.append(f"more than one source commit: {sorted(sources)}")
    return P, sources, skipinfo, lost


def main():
    a = sys.argv[1:]
    selftest = bool(a) and a[0] == "--selftest"
    if selftest:
        a = a[1:]
    if len(a) != 1:
        print(__doc__)
        return 2
    out = a[0]
    seeds = SEEDS
    if selftest:
        seeds = sorted({int(x[1:]) for x in os.listdir(os.path.join(out, "A_cur_on")) if re.fullmatch(r"s\d+", x)}) \
            if os.path.isdir(os.path.join(out, "A_cur_on")) else []
    problems, sources, skipinfo, lost = validity(out, seeds, selftest)
    D = {}
    for g in PRIM:
        for mode in MODES:
            for arm in ARMS:
                D[(g, mode, arm)] = {}
                for s in seeds:
                    d = cdir(out, g, mode, s)
                    if read(os.path.join(d, "rc")).strip() != "0":
                        continue
                    ll = lost.get((g, mode, s), {})
                    try:
                        r = row(d, arm, s, ll)
                    except Exception as e:
                        r = None
                        problems.append(f"{g}_{mode}/s{s}: {arm}: unreadable ({type(e).__name__}: {e})")
                    if r is None:
                        problems.append(f"{g}_{mode}/s{s}: {arm}: no arm_summary row or no trace")
                    else:
                        D[(g, mode, arm)][s] = r
                if len(D[(g, mode, arm)]) != len(seeds):
                    problems.append(f"{g}_{mode} {arm}: {len(D[(g, mode, arm)])} seeds usable, not {len(seeds)}")
    md = []
    if selftest:
        md += ["**SELFTEST on toy data: not a campaign result.**", ""]
    md += ["# LOST-CATBL: the lost-mode detector (--lostModeInflate) and CA-TBL against the flat threshold", "", f"Directory: {out}",
           f"Seeds: {seeds[0] if seeds else 'none'}-{seeds[-1] if seeds else 'none'} ({len(seeds)}); configurations A_cur, B_cur; flag OFF and ON.",
           f"Source commit(s): {', '.join(sorted(sources)) or 'none'}.  Registered binary sha256 {REG_SHA}.",
           f"Bootstrap: B = {cs.NBOOT}, numpy default_rng({SEED0}) re-seeded per interval; paired by seed; 95 % percentile interval.", ""]

    def col(g, mode, arm, k):
        return {s: r[k] for s, r in D[(g, mode, arm)].items()}

    def mean(g, mode, arm, k):
        v = [x for x in col(g, mode, arm, k).values() if not math.isnan(x)]
        return float(np.mean(v)) if v else float("nan")

    def pair(x, y, k):
        """x, y = (cfg, mode, arm); paired CI of x - y over seeds where both are defined, and n."""
        cx, cy = col(*x, k), col(*y, k)
        v = [cx[s] - cy[s] for s in sorted(set(cx) & set(cy)) if not (math.isnan(cx[s]) or math.isnan(cy[s]))]
        return (ci(v) if v else (float("nan"),) * 3), len(v)

    md += ["## Validity", "", f"Problems: {len(problems)}" + ("" if problems else " (none)")] + [f"- {p}" for p in problems[:60]]
    if len(problems) > 60:
        md.append(f"- ... and {len(problems) - 60} more")
    md.append("")
    md += ["## Arm means", "",
           "| cfg | flag | arm | A(25 m) five | tag-0 frac errM>100 | E five-worker J | CEP95 tag 0 (m) | firings per run (all / tag 0) |", "|---|---|---|---|---|---|---|---|"]
    for g in PRIM:
        for mode in MODES:
            for arm in ARMS:
                fa = f"{mean(g, mode, arm, 'fired'):.1f} / {mean(g, mode, arm, 'fired0'):.1f}" if mode == "on" else "-"
                md.append(f"| {g} | {mode} | {arm} | {mean(g, mode, arm, 'a5'):.3f} | {mean(g, mode, arm, 'lost0'):.4f} | "
                          f"{mean(g, mode, arm, 'E'):.2f} | {mean(g, mode, arm, 'cep95'):.1f} | {fa} |")
    md.append("")
    # ---- PRIMARY, flag ON only
    md += ["## PRIMARY (flag-ON cells only): ca_tbl_full - fixed_threshold, paired by seed", "",
           f"| cfg | n | dE (J) mean [95 % CI] | energy lower (upper bound < 0) | dA(25 m) five mean [95 % CI] | A margin met (lower bound > {MARGIN}) |",
           "|---|---|---|---|---|---|"]
    e_ok, a_ok = {}, {}
    for g in PRIM:
        (dE, nE), (dA, nA) = pair((g, "on", CB), (g, "on", FT), "E"), pair((g, "on", CB), (g, "on", FT), "a5")
        e_ok[g] = (not math.isnan(dE[2])) and dE[2] < 0
        a_ok[g] = (not math.isnan(dA[1])) and dA[1] > MARGIN
        md.append(f"| {g} | {min(nE, nA)} | {fmt(dE, 2)} | {e_ok[g]} | {fmt(dA)} | {a_ok[g]} |")
    md.append("")
    if problems:
        verdict, detail = "INVALID", "the campaign is reported INVALID, not a verdict or a detector claim; every table is descriptive only"
    elif all(e_ok[g] and a_ok[g] for g in PRIM):
        verdict, detail = "CA-TBL BEATS the flat threshold", "energy upper bound below 0 and A(25 m) lower bound above -0.010 in every primary configuration"
    elif all(e_ok[g] for g in PRIM):
        verdict, detail = "TRADES", "energy is lower everywhere but A(25 m) fails the margin in: " + ", ".join(g for g in PRIM if not a_ok[g])
    else:
        verdict, detail = "DOES NOT BEAT", "energy is not lower with a CI upper bound below 0 in: " + ", ".join(g for g in PRIM if not e_ok[g])
    md += [f"**VERDICT: {verdict}** ({detail}).", ""]
    # ---- DETECTOR
    md += ["## DETECTOR predictions (flag ON - OFF, paired by seed)", "",
           "| prediction | quantity | mean [95 % CI] | n | result |", "|---|---|---|---|---|"]

    def on_off(g, arm, k):
        return pair((g, "on", arm), (g, "off", arm), k)

    d1, n1 = on_off("A_cur", CB, "lost0")
    d2, n2 = on_off("A_cur", CB, "a5")
    d3a, n3 = on_off("B_cur", CB, "a5")
    f0 = col("B_cur", "on", CB, "fired0")
    c0 = col("B_cur", "on", CB, "cycles0")
    tot_c = sum(c0.values())
    rate = (sum(f0.values()) / tot_c) if tot_c else float("nan")
    r1 = (not math.isnan(d1[2])) and d1[2] < 0
    r2 = (not math.isnan(d2[1])) and d2[1] > 0
    r3 = (not math.isnan(rate)) and rate <= D3_FIRE_MAX and (not math.isnan(d3a[1])) and d3a[1] > -D3_A_BAND and d3a[2] < D3_A_BAND
    sup = lambda b: "SUPPORTED" if (b and not problems) else ("INVALID" if problems else "FALSIFIED")  # noqa: E731
    md.append(f"| D1 | A_cur ca_tbl_full tag-0 fraction of cycles errM>100, dFrac | {fmt(d1, 4)} | {n1} | {sup(r1)} (upper bound < 0) |")
    md.append(f"| D2 | A_cur ca_tbl_full five-worker A(25 m), dA | {fmt(d2)} | {n2} | {sup(r2)} (lower bound > 0) |")
    md.append(f"| D3a | B_cur ca_tbl_full tag-0 firings per tag-0 cycle (ON, pooled) | {rate:.4f} | {len(f0)} | "
              f"{'<= ' if rate <= D3_FIRE_MAX else '> '}{D3_FIRE_MAX} |")
    md.append(f"| D3b | B_cur ca_tbl_full five-worker A(25 m), dA | {fmt(d3a)} | {n3} | CI inside +-{D3_A_BAND}: {(d3a[1] > -D3_A_BAND and d3a[2] < D3_A_BAND)} |")
    md.append(f"| D3 | both D3a and D3b | | | {sup(r3)} |")
    md += ["", "### Descriptive: ON - OFF, every arm, both configurations (the flat arm shows whether the fix helps it as much)", "",
           "| cfg | arm | dE (J) | dA(25 m) five | d tag-0 frac errM>100 | d tag-0 A(25 m) |", "|---|---|---|---|---|---|"]
    for g in PRIM:
        for arm in ARMS:
            md.append(f"| {g} | {arm} | {fmt(on_off(g, arm, 'E')[0], 2)} | {fmt(on_off(g, arm, 'a5')[0])} | {fmt(on_off(g, arm, 'lost0')[0], 4)} | "
                      f"{fmt(on_off(g, arm, 'a0')[0])} |")
    md += ["", "### Difference in differences, A_cur: (ca_tbl_full ON - OFF) - (fixed_threshold ON - OFF), descriptive", ""]
    for k, nm, p in (("lost0", "tag-0 frac errM>100", 4), ("a5", "five-worker A(25 m)", 3), ("E", "energy J", 2)):
        cx, cy = col("A_cur", "on", CB, k), col("A_cur", "off", CB, k)
        fx, fy = col("A_cur", "on", FT, k), col("A_cur", "off", FT, k)
        v = [(cx[s] - cy[s]) - (fx[s] - fy[s]) for s in sorted(set(cx) & set(cy) & set(fx) & set(fy))]
        md.append(f"- {nm}: {fmt(ci(v), p) if v else 'n/a'} (n = {len(v)})")
    md += ["", "### 868 MHz skips by ca_tbl_full (TII-1: considered / skipped, all measured nodes), per cell group", "",
           "| cell group | cells with the line | total considered | total skipped | share |", "|---|---|---|---|---|"]
    for g in PRIM:
        for mode in MODES:
            v = [skipinfo[(g, mode, s)] for s in seeds if (g, mode, s) in skipinfo]
            c, k = sum(x[0] for x in v), sum(x[1] for x in v)
            md.append(f"| {g}_{mode} | {len(v)}/{len(seeds)} | {c} | {k} | {(k / c if c else float('nan')):.3f} |")
    print("\n".join(md))
    return 0


if __name__ == "__main__":
    sys.exit(main())
