# Whole-site guards.

# 1. No third-party scripts, stylesheets, preloads or images (Giscus and
#    Cloudflare analytics are injected/allowed separately).
offenders=$(grep -rhoE '<(script|img)[^>]+src="?https?://[^" >]+|<link[^>]+rel="?(stylesheet|preload)"?[^>]+href="?https?://[^" >]+' "$REAL" "$FIX" --include='*.html' \
  | grep -vE 'https?://(felipeweber\.com|giscus\.app|static\.cloudflareinsights\.com)' | sort -u)
if [ -z "$offenders" ]; then _pass "no third-party assets"; else _fail "third-party assets: $offenders"; fi

# 2. Nothing left of the old theme.
leftovers=$(grep -rlE 'hextra|aor-|hx:' "$ROOT/layouts" "$ROOT/assets/css" "$ROOT/assets/js"/*.js "$ROOT/config" 2>/dev/null)
if [ -z "$leftovers" ]; then _pass "no Hextra/aor leftovers"; else _fail "old theme names in: $leftovers"; fi

# 3. PT and EN define the same i18n keys.
keys() { grep -oE '^[A-Za-z]+:' "$1" | sort; }
if diff <(keys "$ROOT/i18n/pt.yaml") <(keys "$ROOT/i18n/en.yaml") >/dev/null; then
  _pass "pt/en i18n key sets match"
else
  _fail "pt/en i18n keys differ: $(diff <(keys "$ROOT/i18n/pt.yaml") <(keys "$ROOT/i18n/en.yaml") | grep '^[<>]' | tr '\n' ' ')"
fi

# 4. Every i18n key is used by a template.
orphans=""
for k in $(keys "$ROOT/i18n/pt.yaml" | tr -d ':'); do
  grep -rqE "(T|i18n) \"$k\"" "$ROOT/layouts" || orphans="$orphans $k"
done
if [ -z "$orphans" ]; then _pass "no orphan i18n keys"; else _fail "orphan i18n keys:$orphans"; fi

# 5. Text tokens meet WCAG AA (4.5:1) on every surface, in both themes.
if out=$(python3 "$ROOT/tests/contrast.py" "$ROOT/assets/css/tokens.css"); then
  _pass "text tokens meet WCAG AA in both themes"
else
  _fail "contrast: $out"
fi
