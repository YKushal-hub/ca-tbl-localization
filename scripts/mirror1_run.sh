#!/usr/bin/env bash
# MIRROR-1 runner (report/PREREG_MIRROR1.md). usage: bash scripts/mirror1_run.sh <outdir> <base_bin> <base_lib>   (outdir outside the repo)
# DD 79 --acquireMirrorTest off and on, REALISTIC-14's nine emergency cells and flags (copied from realistic14_run.sh), seeds 3101-3140.
# <base_bin>/<base_lib>: the 807f55b26 simulator (the build before DD 79), for the identity runs on seed 3101.
# Committed with the registration, before any run; not edited after the first run.
set -u
cd "$(dirname "$0")/.." || exit 2
OUT=${1:?usage}; BASEBIN=${2:?usage}; BASELIB=${3:?usage}
case "$(cd "$(dirname "$OUT")" 2>/dev/null && pwd)/" in "$(pwd)"/*) echo "refusing: inside the repository"; exit 2;; esac
if [ -e "$OUT/build.sha256" ]; then
    ( cd "$OUT/bin" && sha256sum -c --quiet ../build.sha256 ) || { echo "refusing resume: manifest mismatch"; exit 2; }
    echo "$(date -u +%FT%TZ) resume; source $(git rev-parse --short HEAD) dirty $(git status --porcelain | wc -l)" >> "$OUT/RUN.md"
else
    [ -e "$OUT" ] && { echo "refusing: $OUT exists without a manifest"; exit 2; }
    dirty=$(git status --porcelain --untracked-files=no -- src scratch | wc -l)
    [ "$dirty" -eq 0 ] || { echo "refusing: $dirty tracked modification(s) under src/ scratch/"; exit 2; }
    mkdir -p "$OUT/bin"; cp build/scratch/ns3.47-ca_tbl_causal_sim-optimized "$OUT/bin/" && cp -r build/lib "$OUT/bin/lib" || exit 2
    cp -r scripts/layouts/realistic "$OUT/bin/layouts" || exit 2
    mkdir -p "$OUT/bin/base"; cp "$BASEBIN" "$OUT/bin/base/sim.bin" && cp -r "$BASELIB" "$OUT/bin/base/lib" || exit 2
    ( cd "$OUT/bin" && sha256sum ns3.47-ca_tbl_causal_sim-optimized lib/*.so layouts/*.csv base/sim.bin base/lib/*.so > ../build.sha256 )
    echo "$(date -u +%FT%TZ) launch; source $(git rev-parse --short HEAD) dirty $(git status --porcelain | wc -l)" > "$OUT/RUN.md"
fi
NEW="$OUT/bin/ns3.47-ca_tbl_causal_sim-optimized"; NEWLIB="$OUT/bin/lib"
OLD="$OUT/bin/base/sim.bin"; OLDLIB="$OUT/bin/base/lib"
LAY="$OUT/bin/layouts"
J=${MIRROR1_JOBS:-8}
run() {  # run <dir> <bin> <lib> args...
    local d=$1 b=$2 l=$3; shift 3
    [ -f "$d/rc" ] && [ "$(cat "$d/rc")" = 0 ] && return
    while [ "$(jobs -rp | wc -l)" -ge "$J" ]; do sleep 1; done
    f=$(df -m /mnt/c | awk 'END{print $4}'); [ "$f" -lt 1000 ] && { echo "$(date -u +%FT%TZ) stop: C: $f MB free" >> "$OUT/RUN.md"; wait; exit 4; }
    ( cd "$OUT/bin" && sha256sum -c --quiet ../build.sha256 ) || { echo "manifest mismatch before $d" >> "$OUT/RUN.md"; exit 3; }
    rm -rf "$d"; mkdir -p "$d"
    # Hashes of every output file before pruning (identity check); kept per run: the files mirror1_analyse.py reads.
    # shellcheck disable=SC2068
    ( LD_LIBRARY_PATH="$l" "$b" $@ --outdir="$d" > "$d/run.log" 2>&1; r=$?
      ( cd "$d" && sha256sum -- * > files.sha256 )
      find "$d" -maxdepth 1 -type f ! -name 'trace_*' ! -name 'nodes_*' ! -name 'subjtrace_*' ! -name subject_summary.csv \
           ! -name arm_summary.csv ! -name run.log ! -name run_id.txt ! -name deployment.json ! -name spec_profile.txt ! -name files.sha256 -delete
      touch "$d/.pruned"; echo $r > "$d/rc" ) &
}
D="--specProfile=true --trace=true --gatewayEdgeServer=false --edgeUplinkRanges=false --subjectEdgeUplink=false --rangeHeightCorrect=true"
D="$D --finderSweepFromDispatch=true --finderDigestOnArmTier=true --finderLkpFirst=true --finderStaleSearch=true --reacquireSigmaM=500"
E="$D --duration=7200 --trailDeviateAtS=1800 --trailStopAfterS=600 --searchLaunchOnLoss=0 --searchLaunchAtS=3000 --incidentRandom=true"
A="--arms=ca_tbl_full,fixed_threshold,static_868,static_2p4,poucet_fusion"
site() {  # site args for seed $2 (REALISTIC-14)
    local k=$(( $2 % 10 ))
    case $1 in
        ROAD1) echo "--nGateways=1 --acquireSideOfRoad=true";;
        ROAD3) echo "--acquireSideOfRoad=true";;
        CLUS3) echo "--gwRidge=false --gwLayout=cluster --nGateways=3 --env=0 --vegWide=0";;
        RAND3) echo "--gwRidge=false --gwLayout=file --gwLayoutFile=$LAY/rand_n3_k$k.csv --nGateways=3";;
        ROAD3F4) echo "--acquireSideOfRoad=true --nFinders=4";;
        CREW10) echo "--acquireSideOfRoad=true --measuredSubjects=10 --nTags=10 --relaySlots=false";;
        CREW15) echo "--acquireSideOfRoad=true --measuredSubjects=15 --nTags=15 --relaySlots=false";;
        ROAD3MUL) echo "--acquireSideOfRoad=true --tofErrorModel=muller";;
        CLUS3MUL) echo "--gwRidge=false --gwLayout=cluster --nGateways=3 --env=0 --vegWide=0 --tofErrorModel=muller";;
    esac
}
G="--sparseRangeGeometry=true --peerSplitCi=true --sharedDuty868=true --dutyReport868=true --ekf5WindowThetaWalk=true --sharedDuty868Finders=true --finderDigestBothLora=true"
CELLS="ROAD1 ROAD3 CLUS3 RAND3 ROAD3F4 CREW10 CREW15 ROAD3MUL CLUS3MUL"
# Identity (seed 3101, every cell): the pre-DD-79 build, and the new build with the flag written false; the flag-absent run is off_s3101.
for st in $CELLS; do
    # shellcheck disable=SC2086
    run "$OUT/$st/base_s3101" "$OLD" "$OLDLIB" $E $(site $st 3101) $A $G --seed=3101
    # shellcheck disable=SC2086
    run "$OUT/$st/false_s3101" "$NEW" "$NEWLIB" $E $(site $st 3101) $A $G --seed=3101 --acquireMirrorTest=false
done
for i in $(seq 0 39); do
    s=$((3101 + i))
    for st in $CELLS; do
        # shellcheck disable=SC2086
        run "$OUT/$st/off_s$s" "$NEW" "$NEWLIB" $E $(site $st $s) $A $G --seed=$s
        # shellcheck disable=SC2086
        run "$OUT/$st/on_s$s" "$NEW" "$NEWLIB" $E $(site $st $s) $A $G --seed=$s --acquireMirrorTest=true
    done
done
wait
echo "$(date -u +%FT%TZ) done" >> "$OUT/RUN.md"
