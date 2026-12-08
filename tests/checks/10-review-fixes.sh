# Fixes from the whole-branch review.

# RSS lists blog posts only (no About/Archive items).
assert_contains "$FIX" index.xml '<link>https://felipeweber.com/2026/12/01/modularizando-app-bancario/</link>'
assert_not_contains "$FIX" index.xml '<link>https://felipeweber.com/about/</link>'
assert_not_contains "$FIX" index.xml '<link>https://felipeweber.com/archives/</link>'
assert_not_contains "$REAL" en/index.xml '<item>'

# Only h2/h3 count toward the TOC; an h4-only post gets none.
assert_not_contains "$FIX" 2026/10/01/so-h4/index.html 'class="?fw-toc"?|fw-toc-inline'

# Search snippet highlighting (node unit test of assets/js/search.js).
if command -v node >/dev/null; then
  if out=$(node "$ROOT/tests/js/snippet.test.mjs" 2>&1); then _pass "search snippet highlighting"; else _fail "search snippet: $out"; fi
fi
