#!/usr/bin/env bash
# Builds the real site and the fixtures site, then runs every check in
# tests/checks/ against the generated HTML. Exit code = number of failures.
#
#   tests/run.sh            build both and run all checks
#   tests/run.sh 04         only checks whose file name starts with 04
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/tests/.out"
REAL="$OUT/real"
FIX="$OUT/fixtures"
export ROOT REAL FIX

cd "$ROOT"
rm -rf "$OUT"
mkdir -p "$OUT"

# Warnings (including missing translations) fail the build. FW_STRICT=0 turns
# that off; only needed while the old Hextra theme was still in place.
STRICT_FLAGS=(--printI18nWarnings --panicOnWarning)
[ "${FW_STRICT:-1}" = "0" ] && STRICT_FLAGS=()

build() { # NAME DEST [extra hugo args...]
  local name=$1 dest=$2; shift 2
  if ! hugo --gc ${STRICT_FLAGS[@]+"${STRICT_FLAGS[@]}"} -d "$dest" "$@" >"$OUT/$name.log" 2>&1; then
    echo "BUILD FAILED ($name):"
    tail -20 "$OUT/$name.log"
    exit 99
  fi
}

build real "$REAL"
build fixtures "$FIX" --environment fixtures

# shellcheck source=tests/lib.sh
source "$ROOT/tests/lib.sh"

for check in "$ROOT"/tests/checks/${1:-}*.sh; do
  echo "== $(basename "$check")"
  # shellcheck disable=SC1090
  source "$check"
done

echo
if [ "$FAILURES" -eq 0 ]; then echo "ALL CHECKS PASSED"; else echo "$FAILURES CHECK(S) FAILED"; fi
exit "$FAILURES"
