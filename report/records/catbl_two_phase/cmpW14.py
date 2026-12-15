#!/usr/bin/env python3
# A_cur: compare W14 (ca_tbl_full) per-cycle traces with FT traces: every shared column, every node. Report first differing cycle/column.
import tarfile,io,csv,glob,sys,collections
P='/home/kushal/catbl_work/pilot_Q/tars'
def load(tf,cfg,var,s,k):
    out={}
    with tarfile.open(tf) as t:
        for m in t.getmembers():
            b=m.name.split('/')[-1]
            if b.startswith('trace_') or b.startswith('subjtrace_'):
                node='t0' if b.startswith('trace_') else b.split('_')[-1][:-4]
                out[node]=list(csv.DictReader(io.StringIO(t.extractfile(m).read().decode())))
    return out
nd=0;res=[];first=collections.Counter()
for s in range(9116,9126):
  for k in range(1,11):
    a=load(f'{P}/A_cur_FT_s{s}_k{k}.tar.gz','A_cur','FT',s,k); b=load(f'{P}/A_cur_W14_s{s}_k{k}.tar.gz','A_cur','W14',s,k)
    d=None
    for node in sorted(a):
        A,B=a[node],b[node]
        if len(A)!=len(B): d=(node,-1,'len',len(A),len(B));break
        for i,(x,y) in enumerate(zip(A,B)):
            for c in x:
                if c!='arm' and c in y and x[c]!=y[c]:
                    if d is None or i<d[1]: d=(node,i,c,x[c],y[c])
                    break
    if d: nd+=1;res.append((s,k,d));first[(d[0],d[2])]+=1
print('A_cur keys with any per-cycle difference vs FT (all shared columns, 5 nodes):',nd,'of 100')
for r in res[:20]: print(r)
print(first.most_common(10))
