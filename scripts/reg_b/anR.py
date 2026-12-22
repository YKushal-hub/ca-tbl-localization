#!/usr/bin/env python3
"""anR.py: analysis of the registered endgame test REG-B (B_cur, W8 vs FT). Adapted from pilot_P/anP.py.
usage: anR.py --rows DIR [--seeds LO HI] [--keys K] [--out FILE]
Defaults: rows = /home/kushal/catbl_work/reg_B/rows, seeds 3281 3300, keys 50.
Estimators (preregistered): mdA_s = mean over keys of A5(W8) - mean over keys of A5(FT); mdE_s likewise for E. A5 and E come from the compact rows
(runone.py: A5 = pooled share of cycles with errM <= 25 m over the five workers; E = mean totalJ over subject_summary rows 1-5).
Rules: energy mdE_s < 0; R0 mdA_s >= 0; R1 mdA_s >= -0.0025; R2 mdA_s >= -0.005 (plain float comparisons, no epsilon).
A key is MISSING when the W8 row or the FT row of that (seed, key) is absent or has rc != 0. A seed with any missing key FAILS every accuracy rule.
Headline: the strictest of R0/R1/R2 that ALL seeds pass together with the energy rule on all seeds; none -> the registered goal fails."""
import sys,json,glob,argparse,numpy as np
from math import sqrt
ap=argparse.ArgumentParser();ap.add_argument('--rows',default='/home/kushal/catbl_work/reg_B/rows');ap.add_argument('--seeds',type=int,nargs=2,default=[3281,3300]);ap.add_argument('--keys',type=int,default=50);ap.add_argument('--out',default='');a=ap.parse_args()
R={}
for f in glob.glob(a.rows+'/*.json'):
    r=json.load(open(f));R[(r['variant'],int(r['seed']),int(r['key']))]=r
SEEDS=list(range(a.seeds[0],a.seeds[1]+1));KS=list(range(1,a.keys+1));K=len(KS)
RULES=[('R0 strict (mdA_s >= 0)',0.0),('R1 (mdA_s >= -0.0025)',-0.0025),('R2 (mdA_s >= -0.005)',-0.005)]
def ok(v,s,k): r=R.get((v,s,k)); return r is not None and str(r['rc'])=='0'
out=[];W=lambda *x:out.append(' '.join(str(y) for y in x))
rec=[]
for s in SEEDS:
    good=[k for k in KS if ok('W8',s,k) and ok('FT',s,k)];miss=[k for k in KS if k not in good]
    if good:
        dA=np.array([R[('W8',s,k)]['A5']-R[('FT',s,k)]['A5'] for k in good]);dE=np.array([R[('W8',s,k)]['E']-R[('FT',s,k)]['E'] for k in good])
        mA=float(np.mean([R[('W8',s,k)]['A5'] for k in good])-np.mean([R[('FT',s,k)]['A5'] for k in good]))
        mE=float(np.mean([R[('W8',s,k)]['E'] for k in good])-np.mean([R[('FT',s,k)]['E'] for k in good]))
        se=float(dA.std(ddof=1)/sqrt(len(good))) if len(good)>1 else float('nan')
    else: mA=mE=se=float('nan')
    rec.append(dict(s=s,n=len(good),miss=miss,mA=mA,mE=mE,se=se))
n=len(SEEDS)
def passes(r,t): return (not r['miss']) and r['mA']>=t
def epass(r): return (not r['miss']) and r['mE']<0
W(f'# REG-B result: B_cur, W8 vs FT, seeds {SEEDS[0]}-{SEEDS[-1]}, keys 1..{K}, jitter 3 m\n')
W(f'Runs present: W8 {sum(1 for k in R if k[0]=="W8" and k[1] in SEEDS)}, FT {sum(1 for k in R if k[0]=="FT" and k[1] in SEEDS)}; expected {n*K} each. Missing keys: {sum(len(r["miss"]) for r in rec)}.\n')
W('## Per seed\n');W('| seed | keys used | mdE_s (J) | mdA_s | SE(mdA_s) | energy | R0 | R1 | R2 |');W('|---|---|---|---|---|---|---|---|---|')
for r in rec:
    c=['pass' if passes(r,t) else 'FAIL' for _,t in RULES]
    W(f'| {r["s"]} | {r["n"]}{" (MISSING "+",".join(map(str,r["miss"]))+")" if r["miss"] else ""} | {r["mE"]:+.3f} | {r["mA"]:+.4f} | {r["se"]:.4f} | {"pass" if epass(r) else "FAIL"} | {c[0]} | {c[1]} | {c[2]} |')
W('')
mA=np.array([r['mA'] for r in rec]);mE=np.array([r['mE'] for r in rec]);ws=int(np.nanargmin(mA))
W('## Pass counts\n');W('| rule | seeds passing accuracy | seeds passing accuracy AND energy | all 20 pass (with energy rule) |');W('|---|---|---|---|')
allp={}
for nm,t in RULES:
    pa=sum(passes(r,t) for r in rec);pb=sum(passes(r,t) and epass(r) for r in rec);allp[nm]=(pb==n);W(f'| {nm} | {pa} of {n} | {pb} of {n} | {"YES" if pb==n else "no"} |')
W(f'\nEnergy rule (mdE_s < 0): {sum(epass(r) for r in rec)} of {n} seeds; max mdE_s {np.nanmax(mE):+.3f} J.')
W(f'Worst seed mdA_s: seed {rec[ws]["s"]}, mdA_s {mA[ws]:+.5f} (margin to -0.0025: {mA[ws]+0.0025:+.5f}; to -0.005: {mA[ws]+0.005:+.5f}).\n')
W('## Headline (fixed in the preregistration)\n')
head=[nm for nm,_ in RULES if allp[nm]]
if head: W(f'**Strictest rule passed on all {n} seeds together with the energy rule: {head[0]}.**')
else: W('**No rule (R0, R1, R2) is passed on all seeds with the energy rule: the registered goal FAILS.**')
r=np.random.default_rng(20261004);bm=lambda v:(np.mean(v),*np.percentile([np.array(v)[r.integers(0,len(v),len(v))].mean() for _ in range(10000)],[2.5,97.5]))
gA=bm(mA);gE=bm(mE)
W(f'\nDescriptive: grand mean dA5 {gA[0]:+.4f} [{gA[1]:+.4f}, {gA[2]:+.4f}], dE {gE[0]:+.3f} J [{gE[1]:+.3f}, {gE[2]:+.3f}] (bootstrap over seeds B=10000, rng 20261004).')
txt='\n'.join(out)+'\n'
if a.out: open(a.out,'w').write(txt)
print(txt)
