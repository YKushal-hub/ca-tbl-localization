#!/usr/bin/env python3
"""MIRROR-CATBL analysis (report/PREREG_MIRROR_CATBL.md). Reads only <dir>/<cfg>_<off|on>/s<seed>/ and <dir>/bin, <dir>/build.sha256, <dir>/RUN.md;
writes nothing. Prints every number and the verdict by the registered rule.

Cells: A_cur and B_cur (the current preset + --acquireMirrorTest=true on every cell), each with --lostModeInflate=false (dir *_off, PRIMARY) and
=true (dir *_on, SECONDARY), seeds 3241-3260, arms ca_tbl_full, fixed_threshold, static_2p4.
PRIMARY (the verdict), on the lostModeInflate=false cells only: the BEN win rule, verbatim, paired by seed, ca_tbl_full - fixed_threshold, per configuration:
  CA-TBL BEATS the flat threshold iff, in EVERY registered configuration, the upper bound of the energy difference CI is below 0 AND the
  lower bound of the A(25 m) difference CI is above -0.010. If energy is lower everywhere but A(25 m) fails the margin anywhere: TRADES.
  Otherwise: DOES NOT BEAT.
The lostModeInflate=true cells get the same statistics, labelled SECONDARY; they do not enter the verdict.
PREDICTIONS M1, M2 (descriptive), M3 and the stated energy expectation are reported SUPPORTED / FALSIFIED / DESCRIPTIVE (see predictions()).
INVALID (no verdict, no prediction claim) if any validity condition fails (see validity()).
Bootstrap: scripts/camp_spec_analyse.ci, B = 10000, numpy default_rng(20261004) re-seeded before EVERY interval.

usage: mirror_catbl_analyse.py <campaign dir>
       mirror_catbl_analyse.py --selftest <toy dir>   (toy data only: seeds are the s* directories found, the registered hash is not required;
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
SEEDS = list(range(3241, 3261))
PRIM = ["A_cur", "B_cur"]
MODES = ["off", "on"]
CB, FT, S24 = "ca_tbl_full", "fixed_threshold", "static_2p4"
ARMS = [CB, FT, S24]
MARGIN = -0.010
LAMBDA = 100.0
M1_MAX = 0.05          # M1: A_cur ca_tbl_full tag-0 fraction of cycles errM>100, mean over seeds, lostModeInflate=false, must be below this
BEN_A5 = 0.24           # BEN-CATBL A_cur ca_tbl_full five-worker A(25 m), for the descriptive M2 comparison
LOSTFRAC = 100.0        # "lost" = tag-0 cycle with errM > 100 m
SEED0 = 20261004
BASE_FLAGS = ["--arms=ca_tbl_full,fixed_threshold,static_2p4", "--benefitArm=ca_tbl", "--benefitLambda=100", "--benefitSkip868=true",
              "--duration=1800", "--specProfile=true", "--acquireMirrorTest=true"]
SKIP_RE = re.compile(r"TII-1 benefitSkip868 \((\w+), lambda ([0-9.]+) m\^2/J\): 868 MHz slots considered (\d+), skipped (\d+)")
DD79_RE = re.compile(r"^DD79 acquireMirrorTest \((\w+)\): tag-0 windows tested (\d+), reflections applied (\d+)", re.M)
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
    dd79 = {}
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
                elif ll:
                    P.append(f"{tag}: a LOST-1 line on a flag-OFF cell (the flag leaked)")
                dd = {m4.group(1): (int(m4.group(2)), int(m4.group(3))) for m4 in DD79_RE.finditer(lg)}
                for arm in ARMS:
                    if arm not in dd:
                        P.append(f"{tag}: no DD79 acquireMirrorTest line for {arm}")
                dd79[(g, mode, s)] = dd
                if not os.path.exists(os.path.join(d, "arm_summary.csv")):
                    P.append(f"{tag}: arm_summary.csv missing")
    if len(sources) > 1:
        P.append(f"more than one source commit: {sorted(sources)}")
    return P, sources, skipinfo, lost, dd79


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
    problems, sources, skipinfo, lost, dd79 = validity(out, seeds, selftest)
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
    md += ["# MIRROR-CATBL: DD 79 (--acquireMirrorTest) in the current preset and CA-TBL against the flat threshold", "", f"Directory: {out}",
           f"Seeds: {seeds[0] if seeds else 'none'}-{seeds[-1] if seeds else 'none'} ({len(seeds)}); configurations A_cur, B_cur; --acquireMirrorTest=true everywhere; --lostModeInflate off (primary) and on (secondary).",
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
    # ---- PRIMARY (lostModeInflate=false) and SECONDARY (=true): same statistics
    verdicts = {}
    for mode, label in (("off", "PRIMARY (--lostModeInflate=false cells, the verdict)"), ("on", "SECONDARY (--lostModeInflate=true cells; same statistics; NOT part of the verdict)")):
        md += [f"## {label}: ca_tbl_full - fixed_threshold, paired by seed", "",
               f"| cfg | n | dE (J) mean [95 % CI] | energy lower (upper bound < 0) | dA(25 m) five mean [95 % CI] | A margin met (lower bound > {MARGIN}) |",
               "|---|---|---|---|---|---|"]
        e_ok, a_ok = {}, {}
        for g in PRIM:
            (dE, nE), (dA, nA) = pair((g, mode, CB), (g, mode, FT), "E"), pair((g, mode, CB), (g, mode, FT), "a5")
            e_ok[g] = (not math.isnan(dE[2])) and dE[2] < 0
            a_ok[g] = (not math.isnan(dA[1])) and dA[1] > MARGIN
            md.append(f"| {g} | {min(nE, nA)} | {fmt(dE, 2)} | {e_ok[g]} | {fmt(dA)} | {a_ok[g]} |")
        md.append("")
        if problems:
            v, detail = "INVALID", "the campaign is reported INVALID, not a verdict or a prediction claim; every table is descriptive only"
        elif all(e_ok[g] and a_ok[g] for g in PRIM):
            v, detail = "CA-TBL BEATS the flat threshold", "energy upper bound below 0 and A(25 m) lower bound above -0.010 in every primary configuration"
        elif all(e_ok[g] for g in PRIM):
            v, detail = "TRADES", "energy is lower everywhere but A(25 m) fails the margin in: " + ", ".join(g for g in PRIM if not a_ok[g])
        else:
            v, detail = "DOES NOT BEAT", "energy is not lower with a CI upper bound below 0 in: " + ", ".join(g for g in PRIM if not e_ok[g])
        verdicts[mode] = v
        tag = "VERDICT" if mode == "off" else "SECONDARY (not the verdict) rule outcome"
        md += [f"**{tag}: {v}** ({detail}).", ""]
    # ---- PREDICTIONS
    lo = col("A_cur", "off", CB, "lost0")
    m1v = float(np.mean(list(lo.values()))) if lo else float("nan")
    m1 = (not math.isnan(m1v)) and m1v < M1_MAX
    a5 = mean("A_cur", "off", CB, "a5")
    v5 = list(col("A_cur", "off", CB, "a5").values())
    m3_missing = [f"{g}_{mode}/s{s}:{arm}" for g in PRIM for mode in MODES for s in seeds for arm in ARMS if arm not in dd79.get((g, mode, s), {})]
    m3_zero = [f"A_cur_{mode}/s{s}" for mode in MODES for s in seeds if dd79.get(("A_cur", mode, s), {}).get(CB, (1, 0))[0] <= 0]
    m3 = (not m3_missing) and (not m3_zero) and bool(dd79)
    sup = lambda b: "INVALID" if problems else ("SUPPORTED" if b else "FALSIFIED")  # noqa: E731
    md += ["## PREDICTIONS (lostModeInflate=false cells unless stated)", "",
           "| id | quantity | value | result |", "|---|---|---|---|",
           f"| M1 | A_cur ca_tbl_full tag-0 mean fraction of cycles errM>100 (20 seeds) | {fmt(ci(list(lo.values())), 4) if lo else 'n/a'} | {sup(m1)} (mean < {M1_MAX}) |",
           f"| M2 | A_cur ca_tbl_full five-worker A(25 m) against BEN's {BEN_A5} (cross-campaign, DESCRIPTIVE) | {fmt(ci(v5), 3) if v5 else 'n/a'}; exceeds {BEN_A5}: {a5 > BEN_A5} | DESCRIPTIVE |",
           f"| M3 | DD79 line on every cell and arm, ca_tbl_full windows tested > 0 in every A_cur cell | missing {len(m3_missing)}, zero-window A_cur cells {len(m3_zero)} | {sup(m3)} |"]
    dE_a = pair(("A_cur", "off", CB), ("A_cur", "off", FT), "E")[0]
    md += ["", f"Stated expectation (written before any run): the A_cur energy difference ca_tbl_full - fixed_threshold (lostModeInflate=false) is POSITIVE or not below 0, "
           f"so CA-TBL does not beat the flat threshold in A_cur. Observed dE = {fmt(dE_a, 2)}: expectation "
           + ("HELD" if (not problems and dE_a[2] >= 0) else ("NOT HELD" if not problems else "INVALID")) + " (held iff the CI upper bound is >= 0).", ""]
    md += ["## Descriptive: lostModeInflate=true minus false, every arm (the secondary switch on top of DD 79)", "",
           "| cfg | arm | dE (J) | dA(25 m) five | d tag-0 frac errM>100 |", "|---|---|---|---|---|"]
    for g in PRIM:
        for arm in ARMS:
            def oo(k):
                return pair((g, "on", arm), (g, "off", arm), k)[0]
            md.append(f"| {g} | {arm} | {fmt(oo('E'), 2)} | {fmt(oo('a5'))} | {fmt(oo('lost0'), 4)} |")
    md += ["", "### DD 79 reflections applied / windows tested, ca_tbl_full tag 0 (summed over seeds)", "",
           "| cell group | windows tested | reflections applied |", "|---|---|---|"]
    for g in PRIM:
        for mode in MODES:
            w = sum(dd79.get((g, mode, s), {}).get(CB, (0, 0))[0] for s in seeds)
            f = sum(dd79.get((g, mode, s), {}).get(CB, (0, 0))[1] for s in seeds)
            md.append(f"| {g}_{mode} | {w} | {f} |")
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
