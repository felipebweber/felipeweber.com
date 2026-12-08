# Header, menu, switches and footer.
assert_contains "$REAL" index.html 'class="?fw-header'
assert_contains "$REAL" index.html 'data-fw-menu-open'
assert_contains "$REAL" index.html 'data-fw-theme-toggle'
assert_contains "$REAL" index.html 'href="?/about/"?'
assert_contains "$REAL" index.html 'href="?/archives/"?'
assert_contains "$REAL" index.html 'href="?/tags/"?'
assert_contains "$REAL" index.html 'class="?fw-footer'
assert_contains "$REAL" index.html 'linkedin.com/in/felipebweber'
assert_contains "$REAL" index.html 'href="?/index.xml"?'
assert_contains "$REAL" en/index.html 'href="?/en/about/"?'
# Language switch follows the translation when there is one...
assert_contains "$FIX" 2026/12/01/modularizando-app-bancario/index.html 'href="?/en/2026/12/01/modularizing-banking-app/"?'
# ...and falls back to the other language's home when there isn't.
assert_contains "$FIX" 2025/09/22/so-pt/index.html 'class="?fw-lang__link[^>]*href="?/en/"?|href="?/en/"?[^>]*class="?fw-lang__link'
assert_not_contains "$FIX" 2025/09/22/so-pt/index.html '/en/2025/09/22/so-pt'
