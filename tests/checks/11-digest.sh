# Digest iOS + AI section (merged from main), in the new theme.
D=digest/semana-06-a-13-11-2026/index.html
assert_contains "$REAL" digest/index.html 'fw-year|fw-archive'
assert_contains "$REAL" digest/index.html 'href="?/digest/semana-06-a-13-11-2026/"?'
assert_contains "$REAL" digest/index.html 'Plugin oficial do Xcode'          # description shown
# EN listing shows the same Portuguese editions.
assert_contains "$REAL" en/digest/index.html 'href="?/digest/semana-06-a-13-11-2026/"?'
assert_contains "$REAL" $D 'fw-article__title'
assert_contains "$REAL" $D 'fw-article__week[^>]*>Semana de 06 a 13/11/2026'
assert_contains "$REAL" $D 'fw-toc'
assert_not_contains "$REAL" $D 'hx:|aor-'
# Header links to the Digest in both languages.
assert_contains "$REAL" index.html 'href="?/digest/"?'
assert_contains "$REAL" en/index.html 'href="?/en/digest/"?'
# Digest editions are searchable (as on main); the feed stays blog-only (main had none in it).
assert_not_contains "$REAL" index.xml '<link>https://felipeweber.com/about/</link>'
assert_contains "$REAL" search.json '"url":"/digest/semana-06-a-13-11-2026/"'
# The EN listing links the PT editions with their PT titles.
assert_contains "$REAL" en/digest/index.html 'lang="?pt-BR"?[^>]*>Digest iOS (\+|&#43;) AI no X'
