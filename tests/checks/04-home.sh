# Home: hero, featured card, grid, empty state.
H=index.html
assert_contains "$FIX" $H 'fw-hero'
assert_contains "$FIX" $H 'Construindo apps iOS que não quebram.'
assert_count "$FIX" $H 'fw-card--featured' 1
# The featured post links once (its card) and is not repeated in the grid.
assert_count "$FIX" $H 'href="?/2026/12/01/modularizando-app-bancario/"?' 1
assert_contains "$FIX" $H 'href="?/2026/11/20/core-ml-na-pratica/"?'
assert_contains "$FIX" $H 'class="?fw-home__more[^>]*href="?/archives/"?|href="?/archives/"?[^>]*class="?fw-home__more'
assert_contains "$FIX" en/$H "Building iOS apps that don"
# Today's real site has no posts: hero + empty state, no featured card.
assert_contains "$REAL" $H 'fw-empty'
assert_contains "$REAL" $H 'O primeiro post está chegando.'
assert_not_contains "$REAL" $H 'fw-card--featured'
# Card titles are real heading elements, not escaped text.
assert_contains "$FIX" $H '<h2 class="?fw-card__title'
assert_contains "$FIX" $H '<h3 class="?fw-card__title'
assert_not_contains "$FIX" $H '&lt;h[23]'
