# Own theme base: no Hextra, correct head, theme init first.
assert_not_contains "$REAL" index.html 'hextra|hx:'
assert_contains "$REAL" index.html '<html[^>]+lang="?pt-BR'
assert_contains "$REAL" index.html 'rel="?canonical"? href="?https://felipeweber.com/"?'
assert_contains "$REAL" index.html 'property="?og:image"? content="?https://felipeweber.com/images/og-pt.png'
assert_contains "$REAL" index.html 'hreflang="?en'
assert_contains "$REAL" index.html 'fw-theme'
assert_not_contains "$REAL" index.html 'fonts/source'
assert_contains "$REAL" en/index.html 'og-en.png'
# The theme init script must be the first script in the document.
first_script=$(grep -o '<script[^>]*>.\{0,200\}' "$REAL/index.html" | head -1)
if printf '%s' "$first_script" | grep -qE 'fw-theme|localStorage'; then
  _pass "first <script> is the theme init"
else
  _fail "first <script> is not the theme init: $first_script"
fi
