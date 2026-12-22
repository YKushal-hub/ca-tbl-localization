#!/usr/bin/env bash
# G13 negative fixtures (rule 6). The audit runs in a scratch tree that is not a git checkout, so history
# resolves nothing and only the maps can. Never touches the repository's results/ (rule 7).
#   control : a sidecar citing an old SHA held only in docs/SHA_MAP_*.md resolves (the 2026-12-10 defect)
#   fake    : a sidecar citing a SHA held nowhere must fail
#   nomap   : with docs/SHA_MAP_*.md removed, the control's SHA must fail (the docs tables are really read)
set -u
W=${1:?usage: sidecar_sha_audit_selftest.sh <workdir>}
REPO=$(pwd); AUDIT="$REPO/scripts/sidecar_sha_audit.py"; bad=0
mk() { local d="$W/$1"; mkdir -p "$d/results/x" "$d/docs"; cp SHA_MAP.md "$d/"; cp docs/SHA_MAP_*.md "$d/docs/"
       printf 'ca_tbl_causal_sim\ninv\nsource %s dirty 0 profile optimized\n' "$2" > "$d/results/x/run_id.txt"; echo "$d"; }
old=$(grep -o '`[0-9a-f]\{12\}`' docs/SHA_MAP_COLLAPSE_ONMAIN.md | head -1 | tr -d '`' | cut -c1-9)
d=$(mk control "$old"); if (cd "$d" && python3 "$AUDIT" > out 2>&1); then echo "  G13 ok    control  $old resolves via docs/SHA_MAP_*.md"
else echo "  G13 FAIL  control  $old did not resolve"; bad=1; fi
d=$(mk fake 1234567ab); if (cd "$d" && python3 "$AUDIT" > out 2>&1); then echo "  G13 FAIL  fake     a made-up SHA passed"; bad=1
else echo "  G13 ok    fake     a made-up SHA is refused"; fi
d=$(mk nomap "$old"); rm -f "$d"/docs/SHA_MAP_*.md
if (cd "$d" && python3 "$AUDIT" > out 2>&1); then echo "  G13 FAIL  nomap    resolved without the docs table"; bad=1
else echo "  G13 ok    nomap    refused without the docs table"; fi
[ $bad = 0 ] && echo "  G13 selftest: all as expected" || echo "  G13 selftest: FAILED"
exit $bad
