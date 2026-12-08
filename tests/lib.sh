# Assertion helpers for tests/run.sh. Paths are relative to a build dir.
# Every helper prints "ok"/"FAIL" and bumps FAILURES on failure.

FAILURES=${FAILURES:-0}

_pass() { printf '  ok    %s\n' "$1"; }
_fail() { printf '  FAIL  %s\n' "$1"; FAILURES=$((FAILURES + 1)); }

# Short label for a build dir: "real" or "fixtures".
_label() { basename "$1"; }

assert_file() { # DIR PATH
  if [ -f "$1/$2" ]; then _pass "$(_label "$1") has $2"; else _fail "$(_label "$1") missing $2"; fi
}

assert_no_file() { # DIR PATH
  if [ ! -e "$1/$2" ]; then _pass "$(_label "$1") has no $2"; else _fail "$(_label "$1") should not have $2"; fi
}

assert_contains() { # DIR PATH REGEX
  if [ ! -f "$1/$2" ]; then _fail "$(_label "$1") $2 missing (wanted /$3/)"; return; fi
  if grep -qE -- "$3" "$1/$2"; then _pass "$(_label "$1") $2 =~ /$3/"; else _fail "$(_label "$1") $2 lacks /$3/"; fi
}

assert_not_contains() { # DIR PATH REGEX
  if [ ! -f "$1/$2" ]; then _fail "$(_label "$1") $2 missing"; return; fi
  if grep -qE -- "$3" "$1/$2"; then _fail "$(_label "$1") $2 should not match /$3/"; else _pass "$(_label "$1") $2 !~ /$3/"; fi
}

assert_count() { # DIR PATH REGEX N   (counts matches, not lines)
  if [ ! -f "$1/$2" ]; then _fail "$(_label "$1") $2 missing"; return; fi
  local n
  n=$(grep -oE -- "$3" "$1/$2" | wc -l | tr -d ' ')
  if [ "$n" = "$4" ]; then _pass "$(_label "$1") $2 has $4× /$3/"; else _fail "$(_label "$1") $2 has $n× /$3/, wanted $4"; fi
}
