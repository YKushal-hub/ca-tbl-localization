#!/bin/bash
# Resumable: runone.py skips a run whose compact row and verified tar exist; a half-done raw dir is deleted and rerun. 6 in parallel.
P=/home/kushal/catbl_work/reg_B
cd $P
python3 - <<'PY' > $P/jobs.txt
for s in range(3281,3301):
    for k in range(1,51):
        for v in ('W8','FT'): print(v,s,k)
PY
xargs -P 6 -L 1 python3 $P/runone.py < $P/jobs.txt >> $P/launch.log 2>&1
echo finished > $P/launch.done
