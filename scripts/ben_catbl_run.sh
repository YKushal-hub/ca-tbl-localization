#!/usr/bin/env bash
# BEN-CATBL runner (report/PREREG_BEN_CATBL.md): copy of pareto3_run.sh's skeleton and common flags, one invocation per
# (configuration, seed) with --arms=ca_tbl_full,fixed_threshold,static_2p4 and the benefit rule on the ca_tbl arm.
# usage: bash scripts/ben_catbl_run.sh [<outdir>]    default /home/kushal/catbl_work/campaigns/ben_catbl_2026-12-11 (outside the repo)
#   DRY=1          print the command lines of the first 2 cells and exit; touches nothing.
#   FREEZE_ONLY=1  copy the binary + libraries, write the SHA-256 manifest, run no cell.
#   BEN_JOBS=n     parallel cells (default 6; ~0.3 GB each at 1800 s on this 8 GB machine).
# Resume: run it again; cells whose rc file holds 0 are skipped, any other cell directory is deleted and re-run.
# Committed with the registration, before any cell; not edited after the first cell.
set -u
cd "$(dirname "$0")/.." || exit 2
. scripts/preset_pins.sh
OUT=${1:-/home/kushal/catbl_work/campaigns/ben_catbl_2026-12-11}
REG_SHA=aa4f5d2762ea9b03a7530f4c66ea1710460553fee2270607ccb83b17b4ab08c9   # the frozen binary registered in PREREG_BEN_CATBL.md
SRC_BIN=build/scratch/ns3.47-ca_tbl_causal_sim-optimized
case "$(cd "$(dirname "$OUT")" 2>/dev/null && pwd)/" in "$(pwd)"/*) echo "refusing: inside the repository"; exit 2;; esac
BIN="$OUT/bin/ns3.47-ca_tbl_causal_sim-optimized"
DRYRUN=${DRY:-0}
if [ "$DRYRUN" != 1 ]; then
    if [ -e "$OUT/build.sha256" ]; then
        # RESUME: the same frozen binary, verified; finished cells are skipped, partial ones are deleted and re-run by cell().
        ( cd "$OUT/bin" && sha256sum -c --quiet ../build.sha256 ) || { echo "refusing resume: manifest mismatch"; exit 2; }
        [ "$(grep -E ' ns3\.47-ca_tbl_causal_sim-optimized$' "$OUT/build.sha256" | cut -d' ' -f1)" = "$REG_SHA" ] || { echo "refusing: manifest binary is not the registered one"; exit 2; }
        echo "$(date -u +%FT%TZ) resume; source $(git rev-parse --short HEAD) dirty $(git status --porcelain | wc -l)" >> "$OUT/RUN.md"
    else
        [ -n "$(ls -A "$OUT" 2>/dev/null)" ] && { echo "refusing: $OUT is not empty and has no manifest"; exit 2; }
        [ "$(sha256sum "$SRC_BIN" | cut -d' ' -f1)" = "$REG_SHA" ] || { echo "refusing: $SRC_BIN is not the registered binary"; exit 2; }
        dirty=$(git status --porcelain --untracked-files=no -- src scratch | wc -l)
        [ "$dirty" -eq 0 ] || { echo "refusing: $dirty tracked modification(s) under src/ scratch/"; exit 2; }
        mkdir -p "$OUT/bin"; cp "$SRC_BIN" "$OUT/bin/" && cp -r build/lib "$OUT/bin/lib" || exit 2
        ( cd "$OUT/bin" && sha256sum ns3.47-ca_tbl_causal_sim-optimized lib/*.so > ../build.sha256 )
        echo "$(date -u +%FT%TZ) freeze; source $(git rev-parse --short HEAD) dirty $(git status --porcelain | wc -l)" > "$OUT/RUN.md"
    fi
    [ "${FREEZE_ONLY:-0}" = 1 ] && { echo "frozen: $OUT/build.sha256"; exit 0; }
    export LD_LIBRARY_PATH="$OUT/bin/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
fi
J=${BEN_JOBS:-6}
NCELL=0
cell() {
    local d=$1; shift
    if [ "$DRYRUN" = 1 ]; then
        NCELL=$((NCELL + 1))
        echo "cell $NCELL: ( cd $(pwd) && LD_LIBRARY_PATH=$OUT/bin/lib $BIN $* --outdir=$d )"
        [ "$NCELL" -ge 2 ] && exit 0
        return
    fi
    [ -f "$d/rc" ] && [ "$(cat "$d/rc")" = 0 ] && return
    while [ "$(jobs -rp | wc -l)" -ge "$J" ]; do sleep 1; done
    ( cd "$OUT/bin" && sha256sum -c --quiet ../build.sha256 ) || { echo "manifest mismatch before $d" >> "$OUT/RUN.md"; exit 3; }
    rm -rf "$d"; mkdir -p "$d"
    # shellcheck disable=SC2068
    ( "$BIN" $@ --outdir="$d" > "$d/run.log" 2>&1; echo $? > "$d/rc" ) &
}
# PARETO-3's common flags without its deployment pin (the CURRENT preset's deployment), and with it (the PARETO-3 replication).
CC="--specProfile=true --sparseRangeGeometry=true --peerSplitCi=true --sharedDuty868=true --dutyReport868=true --duration=1800 --trace=true --reportAirtime=true"
# The one registered treatment: three arms in one invocation; the benefit rule and the 868 MHz skip on the ca_tbl arm only (DD 82).
V="--arms=ca_tbl_full,fixed_threshold,static_2p4 --benefitArm=ca_tbl --benefitLambda=100 --benefitSkip868=true"
declare -A G
# PRIMARY (the verdict): the current preset's deployment. SECONDARY: PIN_PRE_DD27 (--nGateways=12 --gwLayout=legacy --gwRidge=false
# --baseCampFrac=0 --nFinders=12 --searchLaunchOnLoss=0), PARETO-3's deployment, reported, not in the verdict.
G[A_cur]=""
G[B_cur]="--boxHalf=750 --finderMode=1"
G[A_pin]="$PIN_PRE_DD27"
G[B_pin]="$PIN_PRE_DD27 --boxHalf=750 --finderMode=1"
for s in $(seq 3201 3220); do
    for cfg in A_cur B_cur A_pin B_pin; do
        # shellcheck disable=SC2086
        cell "$OUT/$cfg/s$s" $CC ${G[$cfg]} $V --seed=$s
    done
done
wait
echo "$(date -u +%FT%TZ) done" >> "$OUT/RUN.md"
