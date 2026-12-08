# Article page: header, progress, TOC, anchors, next post; plain pages.
A=2026/12/01/modularizando-app-bancario/index.html
assert_contains "$FIX" $A 'fw-article__title'
assert_contains "$FIX" $A 'fw-progress'
assert_contains "$FIX" $A 'class="?fw-toc"?'
assert_contains "$FIX" $A 'fw-toc-inline'
assert_contains "$FIX" $A 'fw-anchor'
assert_contains "$FIX" $A 'href="?/tags/swift/"?'
assert_contains "$FIX" $A 'fw-next'
assert_contains "$FIX" $A '<h1 class="?fw-article__title'
# A post with no headings gets no TOC at all.
assert_not_contains "$FIX" 2026/11/10/curto/index.html 'class="?fw-toc"?'
assert_not_contains "$FIX" 2026/11/10/curto/index.html 'fw-toc-inline'
# Plain pages (About) use prose styles without article chrome.
assert_contains "$REAL" about/index.html 'fw-prose'
assert_not_contains "$REAL" about/index.html 'fw-progress|giscus'
