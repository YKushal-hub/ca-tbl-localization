import sys,csv,glob,collections,re,os,numpy as np
from math import sqrt
from statistics import NormalDist
P='/home/kushal/catbl_work/pilot_M2';O=P+'/out'
R=25.0
RANK={'868MHz':0,'2.4GHz':1,'UWB':2}
SE=[s for s in range(9076,9096) if all(os.path.exists(f'{O}/{c}/{v}/s{s}/k{k}/rc') for c in ('A_cur','B_cur') for v in ('W9','FT') for k in range(1,11))] if len(sys.argv)>1 and sys.argv[1]=='partial' else list(range(9076,9096))
KS=list(range(1,11));K0=len(KS);NS=len(SE)
ARM={'W9':'ca_tbl_full','FT':'fixed_threshold'}
def files(d,arm,seed):
    return [f'{d}/trace_{arm}_seed{seed}.csv']+[f'{d}/subjtrace_{arm}_seed{seed}_subj{w}.csv' for w in range(2,6)]
cache={}
def load(cfg,var,s,k):
    key=(cfg,var,s,k)
    if key in cache: return cache[key]
    d=f'{O}/{cfg}/{var}/s{s}/k{k}';arm=ARM[var];out=[]
    for f in files(d,arm,s):
        r=list(csv.DictReader(open(f)))
        out.append((np.array([float(x['errM']) for x in r]),np.array([RANK[x['activeTier']] for x in r]),np.array([int(x['nAnchors']) for x in r])))
    cache[key]=out;return out
def a5(cfg,var,s,k): return float(np.mean(np.concatenate([e for e,_,_ in load(cfg,var,s,k)])<=R))
def E5(cfg,var,s,k):
    return np.mean([float(r['totalJ']) for r in csv.DictReader(open(f'{O}/{cfg}/{var}/s{s}/k{k}/subject_summary.csv')) if r['arm']==ARM[var] and 1<=int(r['subjectId'])<=5])
def dd(cfg,s,k): return a5(cfg,'W9',s,k)-a5(cfg,'FT',s,k), E5(cfg,'W9',s,k)-E5(cfg,'FT',s,k)
out=[];W=lambda *a:out.append(' '.join(str(x) for x in a))
def boot(v):
    r=np.random.default_rng(20261004);v=np.array(v);n=len(v)
    m=[v[r.integers(0,n,n)].mean() for _ in range(10000)]
    return v.mean(),np.percentile(m,2.5),np.percentile(m,97.5)
def lock(e):
    i=np.flatnonzero(e<=R);return int(i[0]) if len(i) else None
def lockclass(cfg,s,k,w):
    (ec,tc,ac),(ef,tf,af)=load(cfg,'W9',s,k)[w],load(cfg,'FT',s,k)[w]
    lc,lf=lock(ec),lock(ef);d=int((ef<=R).sum())-int((ec<=R).sum())
    if (lc is None and lf is None) or lc==lf: return 'tie',-d
    if lf is not None and (lc is None or lf<lc): dirn='ftfirst';lt,ld,la,ldA=tc,tf,ac,af;lk=lf;sg=-1
    else: dirn='cafirst';lt,ld,la,ldA=tf,tc,af,ac;lk=lc;sg=1;d=-d
    lo=max(0,lk-5)
    cl='i' if (lt[lo:lk+1]<ld[lo:lk+1]).any() else ('ii' if la[lk]<ldA[lk] else 'iii')
    return dirn+':'+cl,sg*d
W(f'# reportJ: pilot J, W9 (two-phase flat-until-lock + caFilterReseed) vs FT; dev seeds 9076-9095 (jitter 3 m, keys 1..10); nothing registered\n')
W('W9 = W7 flags (ZEROGAIN on, KeepLift, ReachSigma, EscOnly) + --twoPhaseFlatUntilLock=true + --caFilterReseed=true (the filter reseed acts on the CA arm only); comparison arm FT; same CC/V flags as pilot_G. Binary: build of local commit ae50bac48 on branch work/2026-12-13-two-phase (sha256 2c292609...), copied to /home/kushal/catbl_work/pilot_M2/bin. Seeds 9076-9095 appear in no earlier prereg, runner, analysis script or run directory (checked). Seeds in this report: '+str(NS)+'. Method as in reportG: dA5 = pooled share of cycles with errM <= 25 m over the five workers, dE = five-worker mean subject energy, both W9 minus FT; seed mean over 10 keys; win = mean dE < 0 and mean dA5 >= 0; bootstrap over seeds B=10000 rng 20261004; ICC from within-/between-seed variance with the between variance corrected by within/K.\n')
Z=NormalDist();summ={}
for cfg in ('A_cur','B_cur'):
    dA=np.zeros((NS,K0));dE=np.zeros((NS,K0))
    for i,s in enumerate(SE):
        for j,k in enumerate(KS): dA[i,j],dE[i,j]=dd(cfg,s,k)
    mdA=dA.mean(1);mdE=dE.mean(1);seA=dA.std(1,ddof=1)/sqrt(K0);seE=dE.std(1,ddof=1)/sqrt(K0)
    wA=np.mean(dA.var(1,ddof=1));wE=np.mean(dE.var(1,ddof=1))
    bA=mdA.var(ddof=1)-wA/K0;bE=mdE.var(ddof=1)-wE/K0
    gA=boot(mdA);gE=boot(mdE)
    W(f'\n## {cfg}\n')
    W('### 1. Totals\n')
    W('| quantity | grand mean | 95% CI | within-seed var | between-seed var (corrected) | between/within | ICC |'); W('|---|---|---|---|---|---|---|')
    for nm,g,w,b in (('dA5',gA,wA,bA),('dE (J)',gE,wE,bE)):
        bb=max(b,0)
        W(f'| {nm} | {g[0]:+.4f} | [{g[1]:+.4f}, {g[2]:+.4f}] | {w:.6g} | {b:.6g}{" (negative, 0 used)" if b<0 else ""} | {bb/w:.3f} | {bb/(bb+w):.3f} |')
    W('\n### 2. Per seed (mean over K=10 keys)\n')
    W('| seed | mdE_s (J) | SE | mdA_s | SE | win (mdE<0 and mdA>=0) |'); W('|---|---|---|---|---|---|')
    wins=0;win=[]
    for i,s in enumerate(SE):
        w=(mdE[i]<0 and mdA[i]>=0);wins+=w;win.append(w)
        W(f'| {s} | {mdE[i]:+.3f} | {seE[i]:.3f} | {mdA[i]:+.4f} | {seA[i]:.4f} | {"WIN" if w else "-"} |')
    W(f'\nWins: {wins} of {NS}.')
    tauA=max(bA,0);tauE=max(bE,0)
    shA=tauA/(tauA+wA/K0) if tauA+wA>0 else 0;shE=tauE/(tauE+wE/K0) if tauE+wE>0 else 0
    thA=gA[0]+shA*(mdA-gA[0]);thE=gE[0]+shE*(mdE-gE[0])
    cov=np.cov(np.vstack([dA.ravel()-np.repeat(mdA,K0),dE.ravel()-np.repeat(mdE,K0)]))*(NS*K0-1)/(NS*(K0-1))
    r=np.random.default_rng(1)
    W(f'\n### 3. PROJECTION (a model, not a measurement): as in reportG: per-seed means shrunk toward the grand mean (shrink factor dA {shA:.2f}, dE {shE:.2f}); per-key (dA, dE) normal with the pooled within-seed covariance divided by K.\n')
    W('| K | expected winning seeds of '+str(NS)+' | P(all win) |'); W('|---|---|---|')
    for K in (10,25,50,100,200):
        ps=[]
        for i in range(NS):
            x=r.multivariate_normal([thA[i],thE[i]],cov/K,size=20000)
            ps.append(np.mean((x[:,0]>=0)&(x[:,1]<0)))
        W(f'| {K} | {sum(ps):.1f} | {np.prod(ps):.3g} |')
    # TP-1
    N=M=T=0;fr=[]
    for s in SE:
        sN=sM=0
        for k in KS:
            m=re.search(r'node-cycles uncertain (\d+) of (\d+); U->false transitions (\d+)',open(f'{O}/{cfg}/W9/s{s}/k{k}/run.log').read())
            n,mm,t=map(int,m.groups());N+=n;M+=mm;T+=t;sN+=n;sM+=mm
        fr.append(sN/sM)
    W(f'\n### 4. TP-1 summary ({cfg}, W9 runs)\n')
    W(f'- node-cycles in phase 1 (U true): {N} of {M} = {N/M*100:.1f} % (per-seed range {min(fr)*100:.1f} - {max(fr)*100:.1f} %); U->false transitions {T} over {NS*K0} runs = {T/(NS*K0):.1f} per run (5 workers). M counts cycles that reach the tier decision (cycles without a decision, e.g. dropouts, are not counted).')
    A=B=C=D=0;perseed=[]
    for s in SE:
        a=b=c=d=0
        for k in KS:
            m=re.search(r'RS-2 caFilterReseed \(ca_tbl_full\): attempts (\d+), accepted (\d+), ambiguous (\d+), reseeds (\d+)',open(f'{O}/{cfg}/W9/s{s}/k{k}/run.log').read())
            x=list(map(int,m.groups()));a+=x[0];b+=x[1];c+=x[2];d+=x[3]
        A+=a;B+=b;C+=c;D+=d;perseed.append(d/K0)
    W(f'\n### 4b. RS-2 caFilterReseed counters ({cfg}, W9 runs, 200 runs, 5 workers each)\n')
    W(f'- attempts {A} ({A/(NS*K0):.0f} per run), accepted (sound, unambiguous fix) {B} ({B/max(A,1)*100:.1f} % of attempts), ambiguous {C} ({C/max(A,1)*100:.1f} %), reseeds {D} ({D/(NS*K0):.1f} per run; per-seed range {min(perseed):.1f} - {max(perseed):.1f} per run).')
    # causes for non-winning seeds
    W(f'\n### 5. Non-winning seeds: cause class (lock-event attribution of reportI: lock = first cycle with errM <= 25 m; FT-first / CA-first cases; class (i) CA on a lower tier at FT\'s lock cycle or within 5 cycles before, (ii) same tier with fewer anchors, (iii) same tier, same anchors = lottery; net = cycles per run, W9 minus FT, summed over 10 keys / 10)\n')
    W('| seed | mdA | mdE (J) | why not a win | FT-first i / ii / iii (cycles per run) | W9-first i / ii / iii | tie | net lock-event cycles per run by class (i, ii, iii, tie) | dominant cause |'); W('|---|---|---|---|---|---|---|---|---|')
    agg=collections.defaultdict(float);dom=collections.Counter()
    for i,s in enumerate(SE):
        c=collections.defaultdict(float)
        for k in KS:
            for w in range(5):
                lab,v=lockclass(cfg,s,k,w);c[lab]+=v/K0
        for l,v in c.items(): agg[l]+=v/NS
        if win[i]: continue
        nt={cl:c['ftfirst:'+cl]+c['cafirst:'+cl] for cl in ('i','ii','iii')}
        ff=[-c['ftfirst:'+cl] for cl in ('i','ii','iii')]; cf=[c['cafirst:'+cl] for cl in ('i','ii','iii')]
        why=[]
        if mdA[i]<0: why.append('dA5<0')
        if mdE[i]>=0: why.append('dE>=0')
        # dominant cause: largest negative net among classes; if dA ok but dE >= 0, energy
        if mdA[i]>=0 and mdE[i]>=0: dc='energy (accuracy not lost; lock events not the cause)'
        else:
            tot=abs(sum(nt.values()))+abs(c['tie'])
            dcl=min(nt,key=lambda x:nt[x]) if min(nt.values())<0 else None
            dc=(f'class ({dcl}) lock events, net {nt[dcl]:+.1f}' if dcl and nt[dcl]<-0.25*max(tot,1e-9) and abs(mdA[i])*3600>3 else 'none above noise (|dA5|x3600 <= 3 cycles or no class carries a quarter of the net): lottery / small start-up differences')
        dom[dc.split(' (')[0] if dc.startswith('class') else dc[:30]]+=1
        W(f'| {s} | {mdA[i]:+.4f} | {mdE[i]:+.3f} | {", ".join(why)} | '+' / '.join(f'{x:+.1f}' for x in ff)+' | '+' / '.join(f'{x:+.1f}' for x in cf)+f' | {c["tie"]:+.1f} | '+', '.join(f'{x:+.1f}' for x in (nt['i'],nt['ii'],nt['iii'],-c['tie']*-1 if False else c['tie']))+f' | {dc} |')
    W(f'\nAll seeds, mean net contribution per run by lock-event class: '+', '.join(f'{k} {v:+.2f}' for k,v in sorted(agg.items())))
    summ[cfg]=(gA,gE,wins,N/M,mdA,mdE)
print('\n'.join(out))
