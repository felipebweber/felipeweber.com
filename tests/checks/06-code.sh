# Xcode-style code blocks.
assert_contains "$FIX" 2026/12/01/modularizando-app-bancario/index.html 'class="?fw-code"?'
assert_contains "$FIX" 2026/12/01/modularizando-app-bancario/index.html 'fw-code__label"?>Package.swift<'
assert_contains "$FIX" 2026/12/01/modularizando-app-bancario/index.html 'data-fw-copy'
assert_contains "$FIX" 2026/11/20/core-ml-na-pratica/index.html 'fw-code__label"?>python<'
assert_not_contains "$FIX" index.html 'fw-code'
