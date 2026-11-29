#!/usr/bin/env bash
# G193 (DD 81) runner. Collapse, the current preset (DD 75's shadow on under --collapse), seed 731 (development), 20 workers.
# solo:  --arms=ca_tbl_full
# after: every arm, ca_tbl_full last, so five arms' shadow states have come and gone before it starts
set -u
cd "$(dirname "$0")/.." || exit 2
BIN="$(pwd)/build/scratch/ns3.47-ca_tbl_causal_sim-optimized"
if [ $# -ge 1 ]; then D=$1; mkdir -p "$D" || exit 2; else D=$(mktemp -d "${TMPDIR:-/tmp}/g193.XXXXXX") || exit 2; trap 'rm -rf "$D"' EXIT; fi
run() { local n=$1; shift; mkdir -p "$D/$n"; "$BIN" "$@" --outdir="$D/$n" > "$D/$n.log" 2>&1; echo $? > "$D/$n.rc"; }
E="--specProfile=true --seed=731 --trace=true --collapse=true --gwRidge=false --baseCampFrac=0 --searchLaunchAtS=1 --relaySlots=false --duration=1800 --collapseFootX=39.74 --collapseFootY=39.74 --collapseDepthMin=0.1 --collapseDepthSolve=true --uwbFutilityCycles=4 --collapseBracket=central --collapseNominalHeights=true --collapsePileH=2.286 --collapseDepthMax=2.286"
# shellcheck disable=SC2086
run solo $E --arms=ca_tbl_full & run after $E --arms=static_868,static_2p4,static_uwb,fixed_threshold,ca_tbl_no_integrity,ca_tbl_full &
wait
python3 scripts/shadow_arm_order_gate.py "$D"
