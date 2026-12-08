# Search index per language + dialog markup.
assert_contains "$FIX" search.json '"url":"/2026/12/01/modularizando-app-bancario/"'
assert_not_contains "$FIX" search.json '"/about/"'
assert_contains "$FIX" en/search.json 'modularizing-banking-app'
assert_not_contains "$FIX" en/search.json 'so-pt'
assert_file "$REAL" search.json
assert_contains "$FIX" index.html 'data-fw-search[ >]'
assert_contains "$FIX" index.html 'data-index="?/search.json"?'
assert_contains "$FIX" en/index.html 'data-index="?/en/search.json"?'
# Hextra's old index files are gone.
assert_no_file "$REAL" pt.search-data.json
assert_contains "$FIX" search.json '"content":"Rodar modelo no dispositivo'
assert_not_contains "$FIX" en/search.json 'python Copy|Copy import'
assert_not_contains "$FIX" en/search.json 'Converting#'
assert_not_contains "$FIX" search.json '\u0026#'
