# Fixture posts build at their dated permalinks in both languages.
assert_file "$FIX" 2026/12/01/modularizando-app-bancario/index.html
assert_file "$FIX" en/2026/12/01/modularizing-banking-app/index.html
assert_file "$FIX" 2025/09/22/so-pt/index.html
# Fixture posts never leak into the real build.
assert_no_file "$REAL" 2026/12/01/modularizando-app-bancario/index.html
