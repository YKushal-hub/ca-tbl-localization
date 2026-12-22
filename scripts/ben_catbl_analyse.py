#!/usr/bin/env python3
"""BEN-CATBL analysis (report/PREREG_BEN_CATBL.md). Reads only the campaign directory <dir>/<cfg>/s<seed>/ and <dir>/bin, <dir>/build.sha256,
<dir>/RUN.md; writes nothing. Prints every number and the verdict by the registered rule.

Configurations: A_cur, B_cur (current preset; the verdict) and A_pin, B_pin (PIN_PRE_DD27, PARETO-3 replication; reported, not in the verdict).
Primary (paired by seed, ca_tbl_full - fixed_threshold, per configuration, 95 % bootstrap CI): E = five-worker mean subject energy (J),
A = five-worker A(25 m) (scripts/goal_report.py: tag 0 plus the four subjects, every cycle). Win rule (verbatim in the registration):
  CA-TBL BEATS the flat threshold iff, in EVERY registered configuration, the upper bound of the energy difference CI is below 0 AND the
  lower bound of the A(25 m) difference CI is above -0.010. If energy is lower everywhere but A(25 m) fails the margin anywhere: TRADES.
  Otherwise: DOES NOT BEAT.
INVALID (no verdict) if any validity condition fails (see validity()).

Bootstrap: scripts/camp_spec_analyse.ci, B = 10000 resamples with numpy default_rng(20261004) (PARETO-3's), the generator re-seeded before
EVERY interval so that each interval is reproducible alone and does not depend on the order of the prints.

usage: ben_catbl_analyse.py <campaign dir>
       ben_catbl_analyse.py --selftest <toy dir>   (toy data only: seeds are the s* directories found, the registered hash is not required;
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

REG_SHA = "aa4f5d2762ea9b03a7530f4c66ea1710460553fee2270607ccb83b17b4ab08c9"
BINNAME = "ns3.47-ca_tbl_causal_sim-optimized"
SEEDS = list(range(3201, 3221))
PRIM = ["A_cur", "B_cur"]   # the verdict reads these only
SECO = ["A_pin", "B_pin"]   # PARETO-3 replication (PIN_PRE_DD27): same statistics, no part of the verdict
CFGS = PRIM + SECO
CFGNAME = {"A_cur": "5 km, current preset", "B_cur": "endgame, current preset (--boxHalf=750 --finderMode=1)",
           "A_pin": "5 km, PIN_PRE_DD27 (secondary)", "B_pin": "endgame, PIN_PRE_DD27 (secondary)"}
CB, FT, S24 = "ca_tbl_full", "fixed_threshold", "static_2p4"
ARMS = [CB, FT, S24]
MARGIN = -0.010
LAMBDA = 100.0
NEED_FLAGS = ["--arms=ca_tbl_full,fixed_threshold,static_2p4", "--benefitArm=ca_tbl", "--benefitLambda=100", "--benefitSkip868=true",
              "--duration=1800", "--specProfile=true"]
SEED0 = 20261004
SKIP_RE = re.compile(r"TII-1 benefitSkip868 \((\w+), lambda ([0-9.]+) m\^2/J\): 868 MHz slots considered (\d+), skipped (\d+)")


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


def t25(d, arm, seed):
    """Seconds to tag 0's first cycle with errM <= 25 m (2.5 s per row, as pareto3_analyse.py), NaN if never."""
    p = os.path.join(d, f"trace_{arm}_seed{seed}.csv")
    if not os.path.exists(p):
        return float("nan")
    for i, r in enumerate(csv.DictReader(open(p))):
        if float(r["errM"]) <= 25.0:
            return 2.5 * (i + 1)
    return float("nan")


def arm_fields(d, arm):
    for r in csv.DictReader(open(os.path.join(d, "arm_summary.csv"))):
        if r["arm"] == arm:
            return r
    return None


def subj_cep95(d, arm):
    """Mean CEP95 over the subjects other than tag 0 (subject_summary.csv, subjectId >= 2)."""
    v = [float(r["cep95M"]) for r in csv.DictReader(open(os.path.join(d, "subject_summary.csv")))
         if r["arm"] == arm and int(r["subjectId"]) >= 2]
    return float(np.mean(v)) if v else float("nan")


def row(d, arm, seed):
    """dict of the per-(cell, arm) numbers, or None."""
    g = goal_cell(d, arm)
    a = arm_fields(d, arm)
    if not g or a is None:
        return None
    return {"a0": g[0], "a5": g[1], "cep95": g[2], "E": g[3], "t25": t25(d, arm, seed),
            "ttff": float(a.get("tFirstFixS", "nan") or "nan"), "cep95s": subj_cep95(d, arm)}


def validity(out, seeds, selftest):
    """(problems, sources, skipinfo). Every problem makes the campaign INVALID."""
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
            hh = hashlib.sha256(open(f, "rb").read()).hexdigest()
            if hh != h:
                P.append(f"HASH MISMATCH: {rel} (manifest {h[:12]}, now {hh[:12]})")
            if rel == BINNAME:
                binhash = h
        if binhash is None:
            P.append("manifest has no line for the binary")
        elif binhash != REG_SHA and not selftest:
            P.append(f"manifest binary {binhash[:12]} is not the registered {REG_SHA[:12]}")
    if "manifest mismatch" in read(os.path.join(out, "RUN.md")):
        P.append("RUN.md records a manifest mismatch before a cell")
    sources, skipinfo = set(), {}
    for g in CFGS:
        for s in seeds:
            d = os.path.join(out, g, f"s{s}")
            tag = f"{g}/s{s}"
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
            for fl in NEED_FLAGS:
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
                skipinfo[(g, s)] = (cons, sk)
                if sk <= 0:
                    P.append(f"{tag}: TII-1 reports 0 skipped 868 MHz slots for ca_tbl_full (FALSIFIER)")
                if abs(lam - LAMBDA) > 1e-9:
                    P.append(f"{tag}: TII-1 lambda {lam}, not 100")
            if FT in lines:
                P.append(f"{tag}: a TII-1 line for fixed_threshold: the flat arm ran the benefit rule")
            if not os.path.exists(os.path.join(d, "arm_summary.csv")):
                P.append(f"{tag}: arm_summary.csv missing")
    if len(sources) > 1:
        P.append(f"more than one source commit: {sorted(sources)}")
    return P, sources, skipinfo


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
        seeds = sorted({int(x[1:]) for g in CFGS if os.path.isdir(os.path.join(out, g)) for x in os.listdir(os.path.join(out, g))
                        if re.fullmatch(r"s\d+", x)})
    problems, sources, skipinfo = validity(out, seeds, selftest)
    D = {}
    for g in CFGS:
        for arm in ARMS:
            D[(g, arm)] = {}
            for s in seeds:
                d = os.path.join(out, g, f"s{s}")
                if read(os.path.join(d, "rc")).strip() != "0":
                    continue
                try:
                    r = row(d, arm, s)
                except Exception as e:  # a malformed cell is a validity problem, not a crash
                    r = None
                    problems.append(f"{g}/s{s}: {arm}: unreadable ({type(e).__name__}: {e})")
                if r is None:
                    problems.append(f"{g}/s{s}: {arm}: no arm_summary row or no trace")
                else:
                    D[(g, arm)][s] = r
            if len(D[(g, arm)]) != len(seeds):
                problems.append(f"{g} {arm}: {len(D[(g, arm)])} seeds usable, not {len(seeds)}")
    md = []
    if selftest:
        md += ["**SELFTEST on toy data: not a campaign result.**", ""]
    md += ["# BEN-CATBL: CA-TBL with the predicted-benefit rule against the flat threshold",
           "", f"Directory: {out}", f"Seeds: {seeds[0] if seeds else 'none'}-{seeds[-1] if seeds else 'none'} ({len(seeds)}); configurations: "
           + "; ".join(f"{g} = {CFGNAME[g]}" for g in CFGS) + ".",
           f"Source commit(s): {', '.join(sorted(sources)) or 'none'}.  Registered binary sha256 {REG_SHA}.",
           f"Bootstrap: B = {cs.NBOOT}, numpy default_rng({SEED0}) re-seeded per interval; paired by seed; 95 % percentile interval.", ""]

    def col(g, arm, k):
        return {s: r[k] for s, r in D[(g, arm)].items()}

    def mean(g, arm, k):
        v = [x for x in col(g, arm, k).values() if not math.isnan(x)]
        return (float(np.mean(v)), len(v)) if v else (float("nan"), 0)

    def pair(g, x, y, k):
        """paired CI of x - y over the seeds where both are defined; also n."""
        cx, cy = col(g, x, k), col(g, y, k)
        v = [cx[s] - cy[s] for s in sorted(set(cx) & set(cy)) if not (math.isnan(cx[s]) or math.isnan(cy[s]))]
        return (ci(v) if v else (float("nan"),) * 3), len(v)

    md += ["## Validity", ""]
    md += [f"Problems: {len(problems)}" + ("" if problems else " (none)")] + [f"- {p}" for p in problems[:60]]
    if len(problems) > 60:
        md.append(f"- ... and {len(problems) - 60} more")
    md.append("")
    md += ["## Arm means (every cell; n = seeds with a defined value)", "",
           "| cfg | arm | A(25 m) five | A(25 m) tag 0 | E five-worker J | CEP95 tag 0 / lost worker (m) | CEP95 subjects 2-5 (m) | time to first 25 m (s), n | TTFF (s) |",
           "|---|---|---|---|---|---|---|---|---|"]
    for g in CFGS:
        for arm in ARMS:
            t, tn = mean(g, arm, "t25")
            md.append(f"| {g} | {arm} | {mean(g, arm, 'a5')[0]:.3f} | {mean(g, arm, 'a0')[0]:.3f} | {mean(g, arm, 'E')[0]:.2f} | "
                      f"{mean(g, arm, 'cep95')[0]:.1f} | {mean(g, arm, 'cep95s')[0]:.1f} | {t:.0f}, {tn}/{len(D[(g, arm)])} | {mean(g, arm, 'ttff')[0]:.0f} |")
    md.append("")
    md += ["## PRIMARY: ca_tbl_full - fixed_threshold, paired by seed (the registered rule reads only the A_cur and B_cur rows; the pinned rows below it are secondary)", "",
           f"| cfg | n | dE (J) mean [95 % CI] | energy lower (upper bound < 0) | dA(25 m) five mean [95 % CI] | A margin met (lower bound > {MARGIN}) |",
           "|---|---|---|---|---|---|"]
    e_ok, a_ok = {}, {}
    for g in CFGS:
        if g == SECO[0]:
            md += ["", "### SECONDARY (PARETO-3 replication under PIN_PRE_DD27): same statistics, NOT part of the verdict", "",
                   md[md.index(next(x for x in md if x.startswith("| cfg | n | dE")))],
                   "|---|---|---|---|---|---|"]
        (dE, nE), (dA, nA) = pair(g, CB, FT, "E"), pair(g, CB, FT, "a5")
        e_ok[g] = (not math.isnan(dE[2])) and dE[2] < 0
        a_ok[g] = (not math.isnan(dA[1])) and dA[1] > MARGIN
        md.append(f"| {g} | {min(nE, nA)} | {fmt(dE, 2)} | {e_ok[g]} | {fmt(dA)} | {a_ok[g]} |")
    md.append("")
    if problems:
        verdict = "INVALID"
        detail = "the campaign is reported INVALID, not a verdict; the primary table above is descriptive only"
    elif all(e_ok[g] and a_ok[g] for g in PRIM):
        verdict = "CA-TBL BEATS the flat threshold"
        detail = "energy upper bound below 0 and A(25 m) lower bound above -0.010 in every primary configuration"
    elif all(e_ok[g] for g in PRIM):
        verdict = "TRADES"
        detail = "energy is lower everywhere but A(25 m) fails the margin in: " + ", ".join(g for g in PRIM if not a_ok[g])
    else:
        verdict = "DOES NOT BEAT"
        detail = "energy is not lower with a CI upper bound below 0 in: " + ", ".join(g for g in PRIM if not e_ok[g])
    md += [f"**VERDICT: {verdict}** ({detail}).", ""]
    md += ["## Secondary (reported; not part of the rule)", "",
           "| cfg | d CEP95 tag 0 (m) | d CEP95 subjects 2-5 (m) | d time to first 25 m (s) [n paired] | d TTFF (s) |", "|---|---|---|---|---|"]
    for g in CFGS:
        t, tn = pair(g, CB, FT, "t25")
        md.append(f"| {g} | {fmt(pair(g, CB, FT, 'cep95')[0], 2)} | {fmt(pair(g, CB, FT, 'cep95s')[0], 2)} | {fmt(t, 1)} [{tn}] | "
                  f"{fmt(pair(g, CB, FT, 'ttff')[0], 1)} |")
    md += ["", "(CEP95 of the lost worker is tag 0's cep95M in arm_summary.csv; the two names in the registration are the same quantity. "
           "Time to first 25 m: tag 0's first cycle with errM <= 25 m, only seeds where both arms ever reach it.)", ""]
    md += ["### 868 MHz slots skipped by ca_tbl_full (the TII-1 line; considered / skipped, summed over all five measured nodes, per cell)", "",
           "| cfg | cells with the line | total considered | total skipped | share skipped | smallest per-cell skipped |", "|---|---|---|---|---|---|"]
    for g in CFGS:
        v = [skipinfo[(g, s)] for s in seeds if (g, s) in skipinfo]
        c, k = sum(x[0] for x in v), sum(x[1] for x in v)
        md.append(f"| {g} | {len(v)}/{len(seeds)} | {c} | {k} | {(k / c if c else float('nan')):.3f} | {min((x[1] for x in v), default=float('nan'))} |")
    md += ["", "### Both arms against static_2p4 (2.4 GHz only; the E* of every PARETO campaign). Descriptive: it does not enter the verdict.", "",
           f"| cfg | rule arm | dE vs static_2p4 (J) | energy lower (upper < 0) | dA(25 m) five vs static_2p4 | A margin met (lower > {MARGIN}) | E (J) / A five |",
           "|---|---|---|---|---|---|---|"]
    beats24 = {}
    for g in CFGS:
        for arm in (CB, FT):
            (dE, _), (dA, _) = pair(g, arm, S24, "E"), pair(g, arm, S24, "a5")
            eo, ao = (not math.isnan(dE[2])) and dE[2] < 0, (not math.isnan(dA[1])) and dA[1] > MARGIN
            beats24[(g, arm)] = eo and ao
            md.append(f"| {g} | {arm} | {fmt(dE, 2)} | {eo} | {fmt(dA)} | {ao} | {mean(g, arm, 'E')[0]:.2f} / {mean(g, arm, 'a5')[0]:.3f} |")
    both = all(beats24[(g, CB)] for g in PRIM)
    md += ["", f"CA-TBL+BEN against 2.4 GHz only, the same two conditions applied (disclosure only): "
           + ("lower energy AND within the margin in every primary configuration." if both else
              "NOT lower energy with an upper bound below 0 and within the margin in every primary configuration (cells above; the pinned rows are reported, not counted)."), ""]
    print("\n".join(md))
    return 0


if __name__ == "__main__":
    sys.exit(main())
