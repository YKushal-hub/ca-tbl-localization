#!/usr/bin/env python3
# Clean-build reproduction of REG-B / REG-C pairs. Same command lines as scripts/reg_{b,c}/runone.py; only BIN, LIB and the outdir differ, plus --stampBuildCommit --stampBinaryHash (run_id.txt only).
import os,subprocess,tarfile,io,sys,concurrent.futures as cf
R='/home/kushal/catbl_work/repro'
BIN='/home/kushal/ns/catbl-2phase/build/scratch/ns3.47-ca_tbl_causal_sim-optimized'
CC="--specProfile=true --sparseRangeGeometry=true --peerSplitCi=true --sharedDuty868=true --dutyReport868=true --duration=1800 --trace=true --reportAirtime=true --acquireMirrorTest=true"
V="--benefitArm=ca_tbl --benefitLambda=100 --benefitSkip868=true --lostModeInflate=false --benefitZeroGainCheapest=true"
W7="--benefitSkipKeepLift=true --benefitReachSigma=true --benefitReachSigmaEscOnly=true"
W8=W7+" --twoPhaseFlatUntilLock=true"
W14=W8+" --twoPhaseLockLevelM2=3 --twoPhaseReentryM2=6 --twoPhaseExitDwell=10"
GB="--boxHalf=750 --finderMode=1"
jobs=[]
for cfg,seed,key in [('B_cur',3301,1),('B_cur',3304,5),('B_cur',3314,7),('B_cur',3320,10),('A_cur',3309,2),('A_cur',3304,5),('A_cur',3314,4),('A_cur',3320,9)]:
    for var in ('W14','FT'): jobs.append(('C',cfg,var,seed,key))
for seed,key in [(3281,1),(3290,17)]:
    for var in ('W8','FT'): jobs.append(('B','B_cur',var,seed,key))
def run(j):
    reg,cfg,var,seed,key=j
    arm='ca_tbl_full' if var!='FT' else 'fixed_threshold'
    x={'W14':W14,'W8':W8,'FT':''}[var]
    gb=GB if cfg=='B_cur' else ''
    d=f'{R}/work/reg{reg}/{cfg}/{var}/s{seed}/k{key}'
    os.makedirs(d,exist_ok=True)
    cmd=f"{BIN} {CC} {gb} --arms={arm} {V} {x} --worldJitterM=3 --worldJitterKey={key} --seed={seed} --outdir={d} --stampBuildCommit=true --stampBinaryHash=true"
    with open(d+'/run.log','w') as lg: rc=subprocess.call(cmd.split(),stdout=lg,stderr=subprocess.STDOUT)
    open(d+'/rc','w').write(f'{rc}\n')
    # compare with tar
    tarf=f'/home/kushal/catbl_work/reg_{reg}/tars/{cfg}_{var}_s{seed}_k{key}.tar.gz'
    oldd=f'/home/kushal/catbl_work/reg_{reg}/work/{cfg}/{var}/s{seed}/k{key}'
    res=[];n=0
    with tarfile.open(tarf) as t:
        for m in t.getmembers():
            name=os.path.basename(m.name)
            if name=='wall': continue
            old=t.extractfile(m).read(); 
            try: new=open(f'{d}/{name}','rb').read()
            except FileNotFoundError: res.append(('MISSING',name)); continue
            if name=='run.log': old=old.replace(oldd.encode(),b'@OUT@'); new=new.replace(d.encode(),b'@OUT@')
            n+=1
            if old!=new: res.append(('DIFF',name))
    return j,rc,n,res
with cf.ThreadPoolExecutor(10) as ex:
    out=list(ex.map(run,jobs))
bad=0
for j,rc,n,res in out:
    print(j,'rc',rc,'files compared',n,'OK' if rc==0 and not res else res); bad+= (rc!=0 or bool(res))
print('TOTAL',len(out),'runs; problems',bad)
