# Home shows the latest Digest edition, in both languages.
L='href="?/digest/semana-06-a-13-11-2026/"?'
assert_contains "$REAL" index.html 'fw-card--digest'
assert_contains "$REAL" index.html "$L"
assert_count "$REAL" index.html 'fw-card--digest' 1
assert_contains "$REAL" index.html 'Semana de 06 a 13/11/2026'
assert_contains "$REAL" index.html 'class="?fw-digest-card__all"?[^>]*href="?/digest/"?|href="?/digest/"?[^>]*class="?fw-digest-card__all'
# EN home points at the same (Portuguese) edition and the EN listing.
assert_contains "$REAL" en/index.html "$L"
assert_contains "$REAL" en/index.html 'href="?/en/digest/"?[^>]*class="?fw-digest-card__all|class="?fw-digest-card__all"?[^>]*href="?/en/digest/"?'
# Only the latest edition is on the home page.
assert_not_contains "$REAL" index.html 'href="?/digest/semana-23-a-30-10-2026/"?'
# With blog posts present (fixtures), the blog featured card still leads.
assert_count "$FIX" index.html 'fw-card--featured' 1
assert_contains "$FIX" index.html 'fw-card--digest'
