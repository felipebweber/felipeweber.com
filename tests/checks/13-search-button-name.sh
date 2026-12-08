# The header search button is named by its own visible text ("Buscar ⌘K"),
# not by an aria-label that differs from it (WCAG 2.5.3 Label in Name).
assert_not_contains "$REAL" index.html 'data-fw-search-open[^>]*aria-label'
assert_not_contains "$REAL" en/index.html 'data-fw-search-open[^>]*aria-label'
# On small screens the label is hidden visually, never removed from the
# accessibility tree, so the icon-only button still has a name.
CSS=$(ls "$REAL"/css/main*.css | head -1)
if grep -qE '\.fw-header__search-label[^{]*\{[^}]*display: ?none' "$CSS"; then
  _fail "search label must not use display:none"; else _pass "search label stays in the accessibility tree"; fi
