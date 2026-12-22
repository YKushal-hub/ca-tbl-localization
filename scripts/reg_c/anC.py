#!/usr/bin/env python3
"""anC.py: analysis of the registered test REG-C (W14 = W8 + TP-2 dwell rule, vs FT). Adapted from scripts/reg_b/anR.py.
usage: anC.py [--rows DIR] [--tars DIR] [--seeds LO HI] [--keys K] [--variant W14] [--out FILE]
Defaults: rows /home/kushal/catbl_work/reg_C/rows, tars /home/kushal/catbl_work/reg_C/tars, seeds 3301 3320, keys 10, variant W14.
Row ids and tar names are <cfg>_<variant>_s<seed>_k<key> in both reg_C and pilot_Q, so the dry run is --rows pilot_Q/rows --tars pilot_Q/tars --seeds 9116 9125.

B_cur (primary): estimators and rules exactly as REG-B (anR.py). A5 and E from the compact rows. mdA_s = mean over keys of A5(var) - mean over keys of A5(FT); mdE_s likewise
for E. Energy rule mdE_s < 0; R0 mdA_s >= 0; R1 >= -0.0025; R2 >= -0.005 (plain float comparisons). A key is MISSING when the var row or the FT row is absent or rc != 0; a seed with
a missing key FAILS every accuracy rule and the energy rule. Headline: the strictest of R0/R1/R2 that ALL seeds pass together with the energy rule on all seeds; none -> goal FAILS.
Always reported: pass counts of all three rules (alone and with energy), per-seed table, worst seed mdA_s, worst (largest) mdE_s.

A_cur (secondary): EXACT TIE. For every (seed, key) pair: E(var) == E(FT) and A5(var) == A5(FT) exactly (float ==, rows as written by runone.py), AND the per-cycle traces
(trace_*.csv for tag 0 and subjtrace_*_subjN.csv for the four subjects, from the per-run tars) identical in every column shared by the two arms except the arm-name column.
The claim holds only if ALL pairs match; a missing pair (row absent, rc != 0, tar absent) fails it. A_cur does NOT meet the "cheaper on every seed" goal: parity by construction."""
import sys,json,glob,argparse,tarfile,io,csv,os,collections,numpy as np
from math import sqrt
ap=argparse.ArgumentParser()
ap.add_argument('--rows',default='/home/kushal/catbl_work/reg_C/rows');ap.add_argument('--tars',default='/home/kushal/catbl_work/reg_C/tars')
ap.add_argument('--seeds',type=int,nargs=2,default=[3301,3320]);ap.add_argument('--keys',type=int,default=10);ap.add_argument('--variant',default='W14');ap.add_argument('--out',default='')
a=ap.parse_args();VAR=a.variant
R={}
for f in glob.glob(a.rows+'/*.json'):
    r=json.load(open(f));R[(r['cfg'],r['variant'],int(r['seed']),int(r['key']))]=r
SEEDS=list(range(a.seeds[0],a.seeds[1]+1));KS=list(range(1,a.keys+1));K=len(KS);n=len(SEEDS)
RULES=[('R0 strict (mdA_s >= 0)',0.0),('R1 (mdA_s >= -0.0025)',-0.0025),('R2 (mdA_s >= -0.005)',-0.005)]
def ok(c,v,s,k): r=R.get((c,v,s,k)); return r is not None and str(r['rc'])=='0'
out=[];W=lambda *x:out.append(' '.join(str(y) for y in x))
# ---------------- B_cur ----------------
c='B_cur'
rec=[];dAall=[];dEall=[]
for s in SEEDS:
    good=[k for k in KS if ok(c,VAR,s,k) and ok(c,'FT',s,k)];miss=[k for k in KS if k not in good]
    if good:
        dA=np.array([R[(c,VAR,s,k)]['A5']-R[(c,'FT',s,k)]['A5'] for k in good]);dE=np.array([R[(c,VAR,s,k)]['E']-R[(c,'FT',s,k)]['E'] for k in good])
        dAall+=list(dA);dEall+=list(dE)
        mA=float(np.mean([R[(c,VAR,s,k)]['A5'] for k in good])-np.mean([R[(c,'FT',s,k)]['A5'] for k in good]))
        mE=float(np.mean([R[(c,VAR,s,k)]['E'] for k in good])-np.mean([R[(c,'FT',s,k)]['E'] for k in good]))
        se=float(dA.std(ddof=1)/sqrt(len(good))) if len(good)>1 else float('nan')
    else: mA=mE=se=float('nan')
    rec.append(dict(s=s,n=len(good),miss=miss,mA=mA,mE=mE,se=se))
def passes(r,t): return (not r['miss']) and r['mA']>=t
def epass(r): return (not r['miss']) and r['mE']<0
W(f'# REG-C result, B_cur (primary): {VAR} vs FT, seeds {SEEDS[0]}-{SEEDS[-1]}, keys 1..{K}, jitter 3 m\n')
W(f'Runs present: {VAR} {sum(1 for k in R if k[0]==c and k[1]==VAR and k[2] in SEEDS)}, FT {sum(1 for k in R if k[0]==c and k[1]=="FT" and k[2] in SEEDS)}; expected {n*K} each. Missing keys: {sum(len(r["miss"]) for r in rec)}.\n')
W('## Per seed\n');W('| seed | keys used | mdE_s (J) | mdA_s | SE(mdA_s) | energy | R0 | R1 | R2 |');W('|---|---|---|---|---|---|---|---|---|')
for r in rec:
    cc=['pass' if passes(r,t) else 'FAIL' for _,t in RULES]
    W(f'| {r["s"]} | {r["n"]}{" (MISSING "+",".join(map(str,r["miss"]))+")" if r["miss"] else ""} | {r["mE"]:+.3f} | {r["mA"]:+.5f} | {r["se"]:.5f} | {"pass" if epass(r) else "FAIL"} | {cc[0]} | {cc[1]} | {cc[2]} |')
W('')
mA=np.array([r['mA'] for r in rec]);mE=np.array([r['mE'] for r in rec]);ws=int(np.nanargmin(mA));we=int(np.nanargmax(mE))
W('## Pass counts\n');W('| rule | seeds passing accuracy | seeds passing accuracy AND energy | all seeds pass (with energy rule) |');W('|---|---|---|---|')
allp={}
for nm,t in RULES:
    pa=sum(passes(r,t) for r in rec);pb=sum(passes(r,t) and epass(r) for r in rec);allp[nm]=(pb==n);W(f'| {nm} | {pa} of {n} | {pb} of {n} | {"YES" if pb==n else "no"} |')
W(f'\nEnergy rule (mdE_s < 0): {sum(epass(r) for r in rec)} of {n} seeds. Worst mdE_s (largest): seed {rec[we]["s"]}, {mE[we]:+.4f} J.')
W(f'Worst seed mdA_s: seed {rec[ws]["s"]}, mdA_s {mA[ws]:+.6f} (margin to -0.0025: {mA[ws]+0.0025:+.6f}; to -0.005: {mA[ws]+0.005:+.6f}).\n')
W('## Headline B_cur (fixed in the preregistration)\n')
head=[nm for nm,_ in RULES if allp[nm]]
if head: W(f'**Strictest rule passed on all {n} seeds together with the energy rule: {head[0]}.**')
else: W('**No rule (R0, R1, R2) is passed on all seeds with the energy rule: the registered B_cur goal FAILS.**')
rg=np.random.default_rng(20261004);bm=lambda v:(np.mean(v),*np.percentile([np.array(v)[rg.integers(0,len(v),len(v))].mean() for _ in range(10000)],[2.5,97.5]))
gA=bm(mA);gE=bm(mE)
dA_=np.array(dAall);dE_=np.array(dEall)
W(f'\nDescriptive: grand mean dA5 {gA[0]:+.5f} [{gA[1]:+.5f}, {gA[2]:+.5f}], dE {gE[0]:+.3f} J [{gE[1]:+.3f}, {gE[2]:+.3f}] (bootstrap over seeds, B=10000, rng 20261004).')
if len(dA_)>1: W(f'Key level ({len(dA_)} keys): dA5 exactly 0 on {int((dA_==0).sum())}; key SD of dA5 {dA_.std(ddof=1):.5f}; largest |dA5| {np.abs(dA_).max():.5f}; dE range [{dE_.min():+.3f}, {dE_.max():+.3f}] J, SD {dE_.std(ddof=1):.3f} J.')
# ---------------- A_cur ----------------
c='A_cur'
def load_tar(path):
    o={}
    with tarfile.open(path) as t:
        for m in t.getmembers():
            b=os.path.basename(m.name)
            if b.startswith('trace_') or b.startswith('subjtrace_'):
                node='t0' if b.startswith('trace_') else b.split('_')[-1][:-4]
                o[node]=list(csv.DictReader(io.StringIO(t.extractfile(m).read().decode())))
    return o
def trace_diff(s,k):
    ta=f'{a.tars}/{c}_FT_s{s}_k{k}.tar.gz';tb=f'{a.tars}/{c}_{VAR}_s{s}_k{k}.tar.gz'
    if not (os.path.exists(ta) and os.path.exists(tb)): return ('missing tar',)
    A=load_tar(ta);B=load_tar(tb)
    if sorted(A)!=sorted(B) or len(A)!=5: return ('nodes',sorted(A),sorted(B))
    d=None
    for node in sorted(A):
        if len(A[node])!=len(B[node]): return (node,-1,'length',len(A[node]),len(B[node]))
        for i,(x,y) in enumerate(zip(A[node],B[node])):
            for col in x:
                if col!='arm' and col in y and x[col]!=y[col]:
                    if d is None or i<d[1]: d=(node,i,col,x[col],y[col])
                    break
    return d
W(f'\n# REG-C result, A_cur (secondary): exact tie of {VAR} with FT, seeds {SEEDS[0]}-{SEEDS[-1]}, keys 1..{K}\n')
W('A_cur does NOT meet the "cheaper on every seed" goal: the claim is parity by construction (ANALYSIS_REPORT section 7e).\n')
bad=[];miss=[];nE=nA=nT=0;npair=n*K
for s in SEEDS:
    for k in KS:
        if not (ok(c,VAR,s,k) and ok(c,'FT',s,k)): miss.append((s,k));continue
        rv=R[(c,VAR,s,k)];rf=R[(c,'FT',s,k)]
        eE=rv['E']==rf['E'];eA=rv['A5']==rf['A5'];nE+=eE;nA+=eA
        d=trace_diff(s,k)
        if d is None: nT+=1
        if not(eE and eA and d is None): bad.append((s,k,eE,eA,d))
W(f'Pairs expected {npair}; missing {len(miss)}; E exactly equal {nE}; A5 exactly equal {nA}; per-cycle traces identical in every shared column (5 nodes) {nT}.')
for b in bad[:20]: W('  differs:',b)
for m in miss[:20]: W('  missing:',m)
tie=(not miss) and (not bad)
W(f'\n**A_cur exact-tie claim ({npair} of {npair} pairs identical): {"HOLDS" if tie else "FAILS"}.**')
txt='\n'.join(out)+'\n'
if a.out: open(a.out,'w').write(txt)
print(txt)
