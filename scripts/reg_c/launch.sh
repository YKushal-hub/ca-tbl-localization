#!/bin/bash
# REG-C launcher. Resumable: runone.py skips a run whose compact row and verified tar exist; a half-done raw dir is deleted and rerun. 6 in parallel.
# B_cur (primary) first, then A_cur (secondary). Run it a second time (once) to rerun any rc != 0 run.
P=/home/kushal/catbl_work/reg_C
cd $P
python3 - <<'PY' > $P/jobs.txt
for c in ('B_cur','A_cur'):
    for s in range(3301,3321):
        for k in range(1,11):
            for v in ('W14','FT'): print(c,v,s,k)
PY
xargs -P 6 -L 1 python3 $P/runone.py < $P/jobs.txt >> $P/launch.log 2>&1
echo finished > $P/launch.done
