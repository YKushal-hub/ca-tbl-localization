#!/usr/bin/env python3
"""usage: runone.py <cfg A_cur|B_cur> <var W10|FT> <seed> <key> [--keep]  -- run, extract compact row, tar the per-cycle files, delete the raw dir.
Resumable: skipped when rows/<id>.json and the verified tar exist."""
import sys,os,subprocess,time,json,glob,csv,re,shutil,tarfile,datetime,numpy as np
P='/home/kushal/catbl_work/pilot_Q'
BIN='/home/kushal/catbl_work/pilot_Q/bin2/ns3.47-ca_tbl_causal_sim-optimized'
LIB='/home/kushal/catbl_work/pilot_Q/bin2/lib'
CC="--specProfile=true --sparseRangeGeometry=true --peerSplitCi=true --sharedDuty868=true --dutyReport868=true --duration=1800 --trace=true --reportAirtime=true --acquireMirrorTest=true"
V="--benefitArm=ca_tbl --benefitLambda=100 --benefitSkip868=true --lostModeInflate=false --benefitZeroGainCheapest=true"
W7="--benefitSkipKeepLift=true --benefitReachSigma=true --benefitReachSigmaEscOnly=true"
W8=W7+" --twoPhaseFlatUntilLock=true"
W11=W8+" --twoPhaseLockLevelM2=3 --twoPhaseReentryM2=6 --twoPhaseExitDwell=10 --subjDeadPollVeto=2 --subjDeadPollVetoAfterFix=true --subjDeadPollVetoProbeEvery=4"
W12=W8+" --twoPhaseLockLevelM2=3 --twoPhaseReentryM2=6 --twoPhaseExitDwell=10 --subjDeadPollVeto=4 --subjDeadPollVetoAfterFix=true --subjDeadPollVetoProbeEvery=2"
W14=W8+" --twoPhaseLockLevelM2=3 --twoPhaseReentryM2=6 --twoPhaseExitDwell=10"
W10=W8+" --twoPhaseLockLevelM2=3 --twoPhaseReentryM2=6 --twoPhaseExitDwell=10 --subjDeadPollVeto=2"
GB="--boxHalf=750 --finderMode=1"
R=25.0;WK=['t0','s2','s3','s4','s5']
def errs(f): return np.array([float(r['errM']) for r in csv.DictReader(open(f))],dtype=float)
def row(kd,cfg,var,seed,key,arm):
    # identical logic to pilot_G/compact_build.py
    fs=[f'{kd}/trace_{arm}_seed{seed}.csv']+sorted(glob.glob(f'{kd}/subjtrace_{arm}_seed{seed}_subj*.csv'))
    E=[errs(f) for f in fs];assert len(E)==5,(kd,len(E))
    r=dict(cfg=cfg,variant=var,seed=seed,key=key)
    r['rc']=open(kd+'/rc').read().strip() if os.path.exists(kd+'/rc') else ''
    r['wall_s']=open(kd+'/wall').read().strip() if os.path.exists(kd+'/wall') else ''
    r['finished_utc']=datetime.datetime.fromtimestamp(os.path.getmtime(kd+'/wall'),datetime.timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ') if os.path.exists(kd+'/wall') else ''
    J={}
    for x in csv.DictReader(open(kd+'/subject_summary.csv')):
        if x['arm']==arm: J[int(x['subjectId'])]=float(x['totalJ'])
    for i,w in enumerate(WK): r['A25_'+w]=round(float(np.mean(E[i]<=R)),6)
    for i,w in enumerate(WK): r['totalJ_'+w]=J[i+1]
    r['n_cycles']=int(sum(len(e) for e in E))
    r['A5']=round(float(np.mean(np.concatenate(E)<=R)),9)
    r['E']=float(np.mean([J[i] for i in range(1,6)]))
    for c in ('dv1_vetoes','dv1_probes','tp1_uncertain','tp1_cycles','tp1_u_to_false','tp1_tag0_uncertain','tp1_tag0_cycles','tp1_tag0_u_to_false','rs2_attempts','rs2_accepted','rs2_ambiguous','rs2_reseeds'): r[c]=''
    if arm=='ca_tbl_full':
        t=open(kd+'/run.log',errors='replace').read()
        m=re.search(r'TP-1 twoPhaseFlatUntilLock[^\n]*?node-cycles uncertain (\d+) of (\d+); U->false transitions (\d+)',t)
        if m: r['tp1_uncertain'],r['tp1_cycles'],r['tp1_u_to_false']=m.groups()
        m=re.search(r'TP-1 twoPhaseFlatUntilLock[^\n]*?\(tag 0: (\d+) of (\d+), (\d+)\)',t)
        if m: r['tp1_tag0_uncertain'],r['tp1_tag0_cycles'],r['tp1_tag0_u_to_false']=m.groups()
        m=re.search(r'DV-1 subjDeadPollVeto[^\n]*?vetoed polls (\d+), probes (\d+)',t)
        if m: r['dv1_vetoes'],r['dv1_probes']=m.groups()
        m=re.search(r'RS-2 caFilterReseed[^\n]*?attempts (\d+), accepted (\d+), ambiguous (\d+), reseeds (\d+)',t)
        if m: r['rs2_attempts'],r['rs2_accepted'],r['rs2_ambiguous'],r['rs2_reseeds']=m.groups()
    return r
KEEP_PAT=('trace_','subjtrace_')
KEEP_NAMES=('subject_summary.csv','arm_summary.csv','run.log','rc','wall')
def main():
    cfg,var,seed,key=sys.argv[1],sys.argv[2],int(sys.argv[3]),int(sys.argv[4]);keep='--keep' in sys.argv
    arm='ca_tbl_full' if var in ('W10','W11','W12','W14') else 'fixed_threshold'
    rid=f'{cfg}_{var}_s{seed}_k{key}';rowf=f'{P}/rows/{rid}.json';tarf=f'{P}/tars/{rid}.tar.gz'
    if os.path.exists(rowf) and os.path.exists(tarf): return
    d=f'{P}/work/{cfg}/{var}/s{seed}/k{key}'
    if os.path.isdir(d): shutil.rmtree(d)
    os.makedirs(d)
    x={'W14':W14,'W10':W10,'W11':W11,'W12':W12}.get(var,'')
    gb=GB if cfg=='B_cur' else ''
    cmd=f"{BIN} {CC} {gb} --arms={arm} {V} {x} --worldJitterM=3 --worldJitterKey={key} --seed={seed} --outdir={d}"
    t0=time.time()
    with open(d+'/run.log','w') as lg: rc=subprocess.call(cmd.split(),stdout=lg,stderr=subprocess.STDOUT,env=dict(os.environ,LD_LIBRARY_PATH=LIB))
    open(d+'/rc','w').write(f'{rc}\n');open(d+'/wall','w').write(f'{int(time.time()-t0)}\n')
    if rc!=0: print('RC',rc,rid);return
    r=row(d,cfg,var,seed,key,arm)
    files=sorted(f for f in os.listdir(d) if f.startswith(KEEP_PAT) or f in KEEP_NAMES)
    tmp=tarf+'.part'
    with tarfile.open(tmp,'w:gz') as t:
        for f in files: t.add(f'{d}/{f}',arcname=f'{cfg}/{var}/s{seed}/k{key}/{f}')
    with tarfile.open(tmp) as t: names=t.getnames()
    assert len(names)==len(files)==len(set(names)),(rid,len(names),len(files))
    os.rename(tmp,tarf)
    json.dump(r,open(rowf+'.part','w'));os.rename(rowf+'.part',rowf)
    if not keep: shutil.rmtree(d)
if __name__=='__main__': main()
