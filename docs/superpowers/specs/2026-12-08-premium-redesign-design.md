# felipeweber.com — premium redesign ("Direction B") — design

Date: 2026-12-08 · Status: draft for approval

## Intent

The site looks like a documentation template with a blog inside it. The
visual base, Hextra, is a docs theme: it brings the left sidebar, the docs
navbar and the docs search look. Felipe wants it to feel **premium**. He keeps
writing posts in Markdown and deploying the same way (Hugo → Cloudflare Pages).

**Audience:** developers who come to read technical posts (Swift/iOS,
architecture, applied AI, tooling). The design serves reading first: post
discovery, long-form text, and code.

**Chosen look: Direction B, "Craftsman" (Apple product-page style).** Tight
display type, cards with depth, a featured post with an amber glow, and code
blocks framed like an Xcode window. The approved mockups are kept in
`.superpowers/brainstorm/85533-1796750547/content/` (`directions.html`, section
B, and `b-mobile.html`).

## Goals

1. Direction B on every page: home, article, archive, tags index, tag page,
   About, 404.
2. **Fully responsive, mobile as a first-class target** (iPhone-width
   single column first, then tablet and desktop).
3. **Dark and light themes that follow the visitor's system**, plus a toggle
   (system → light → dark) that persists, with no flash of the wrong theme.
4. Keep the authoring workflow: Markdown in `content/pt|en/`, the same front
   matter (`date`, `slug`, `translationKey`, `description`, `tags`, `images`,
   `featured`, `draft`) and the same archetype.
5. Keep all existing behaviour that isn't visual:
   - dated permalinks `/:year/:month/:day/:slug/`, PT at `/` and EN at `/en/`
   - RSS per language, sitemap, `robots.txt`, hreflang alternates
   - og:image / Twitter cards with per-language defaults
   - Giscus comments (opt-in rules as today), Cloudflare Web Analytics
   - favicon set and web manifest, the branded bilingual 404
   - client-side search (FlexSearch, vendored, zero third-party requests)

## Non-goals

- Rewriting content or the About text.
- Redesigning the og:image share PNGs (could be a later follow-up).
- Changing hosting, the comment system or analytics.
- A CMS or any authoring tool beyond Markdown files.

## Anti-goals (it fails if…)

- It still reads as a docs site or a generic template.
- Any published URL changes.
- It adds third-party requests (CDN fonts, scripts) or a JS framework.
- Light mode feels like an afterthought. Both themes have to look intentional.
- Mobile is cramped: horizontal page scroll, tiny tap targets, squeezed code.

## Approaches considered

| | Approach | Trade-off |
|---|---|---|
| **1 ✅ chosen** | **Own lightweight Hugo theme in `layouts/` + plain CSS, Hextra removed** | Full control over look and mobile, small CSS, no theme fighting. Costs: search, TOC, language/theme switches, code copy and Giscus embed must be rebuilt instead of inherited. |
| 2 | Keep Hextra, override harder | Cheaper start and search/TOC for free, but it keeps the docs structure and the ~1,000-line override CSS, and Hextra updates can break the look. |
| 3 | Swap to another ready-made blog theme | No theme looks like B, so it's overrides again on a different base. Dropped. |

Felipe picked **1**.

## Decided by Felipe

- Direction B (Apple-style), for dev readers.
- Responsive, mobile matters.
- Follow the system theme, keep the toggle (dark + light).
- Own theme, Hextra removed.

## Design

### Architecture

- Remove the Hextra module: `config/_default/module.yaml` import, `go.mod`,
  `go.sum`, `_vendor/`. Hugo extended stays; **Go is no longer required**, so
  update the README.
- All templates live in `layouts/` (Hugo ≥ 0.146 template layout:
  `baseof.html`, `home.html`, `single.html`, `list.html`, `taxonomy.html`,
  `term.html`, `_partials/…`, `_markup/…`).
- One stylesheet, `assets/css/main.css`, built with Hugo Pipes (minify +
  fingerprint). It's organised as tokens → base → layout → components →
  pages, and replaces `assets/css/custom.css`.
- Vanilla JS only, bundled with `js.Build`. Pieces: theme toggle, search,
  mobile menu, code copy, reading progress, TOC highlighting. A tiny inline
  script in `<head>` sets the theme before first paint.
- Existing params in `config/_default/params.yaml` stay where they still mean
  something (author, social, projects, comments, analytics, featured.limit).
  Hextra-only keys (`navbar`, `footer`, `toc`, `editURL`, `highlight`,
  `search.type`, …) are removed or renamed to what the new theme reads.

### Visual system (tokens)

Both themes are defined as CSS custom properties on `:root` and
`[data-theme=dark]`, with `prefers-color-scheme` as the default.

| Token | Dark | Light |
|---|---|---|
| background | `#0c0c0e` | `#fbfbfd` |
| text | `#f2f2f4` | `#1d1d1f` |
| muted text | 55% text | 55% text |
| card | white 7%→2% gradient, white 9% border | `#fff`, black 8% border, soft shadow |
| accent (amber) | `#f0b469` | `#a8620f` |
| featured card | radial amber glow `#3a2a12 → #17130e` | radial `#fde9cc → #fff` |
| code surface | `#16161a` | `#f5f5f7` |
| header | 75% background + `backdrop-filter: blur` | same, 80% |

These values come from the mockups. The builder may tune them, but must keep
WCAG AA contrast for body text and muted text in both themes.

**Type:** system UI stack (`-apple-system, BlinkMacSystemFont, "SF Pro
Display", "Inter", system-ui, sans-serif`). Self-host **Inter (variable,
latin + latin-ext)** so non-Apple devices get a close match. Display headings
use weight 700, letter-spacing about -0.035em and tight line-height. The
amber-free hero title uses a subtle top-to-bottom gradient fill. Body copy is
about 17px/1.65 on desktop and 16px on mobile, with a measure of about 68ch.
Mono: `ui-monospace, "SF Mono", "JetBrains Mono", Menlo, monospace`, with
nothing extra hosted. The Source Sans/Serif files and their preloads go away.
*(My call: the mockup reads as SF/Inter, and serif body copy would pull it back
toward Direction A.)*

**Motion:** subtle only. Cards lift a few px with a stronger border on hover,
and the featured glow brightens. Everything is disabled under
`prefers-reduced-motion`.

### Layout and breakpoints

- `< 640px`: single column, 18px side padding, cards full width.
- `640–1023px`: two-column card grid.
- `≥ 1024px`: centred container (~1120px). The home grid is 2–3 columns.
  Articles get a sticky TOC rail on the right when the post has headings.
- Tap targets ≥ 44px. No horizontal page scroll at 320px. Code blocks scroll
  inside their own frame.

### Header and footer

- **Header (sticky, translucent blur):** "Felipe Weber" wordmark linking home.
  On desktop it shows *Sobre · Arquivo · Tópicos*, a search button with a
  `⌘K / Ctrl K` hint, a PT|EN switch and the theme toggle. On mobile it shows
  the wordmark, a search icon and a menu button that opens a sheet with the
  same links, the language switch and the theme toggle.
- **Footer:** © year + name, GitHub / LinkedIn / X / RSS, and the projects
  list from `params.projects`. *(My call: this replaces the old sidebar's
  "Presença" and "Projetos" blocks. The tag cloud moves to the Tópicos page.)*

### Pages

**Home**
1. Hero: a large display title plus a one-line subtitle, both from i18n (PT:
   "Construindo apps iOS que não quebram." / "Swift, arquitetura e IA no
   dispositivo, por quem faz isso todo dia."; EN equivalent). Both strings can
   be edited in `i18n/*.yaml`.
2. Featured card (wide, amber glow): the newest post with `featured: true`,
   falling back to the newest post. It shows tag kicker, title, description
   and reading time.
3. A grid of the next recent posts as cards (tag kicker, title, short date ·
   reading time, description on wider screens), limited to about 9, then a
   "Ver o arquivo completo →" link.
4. **Empty state** (today there are no posts): the hero stays, plus one card
   saying the first post is coming, linking to About and RSS.
- The list/grid toggle, the collapsible "Destaques" box and the month
  scrollspy are **dropped** *(my call: B has a single card layout, and the
  archive covers the dense chronological view)*. `featured.limit` is no
  longer needed. The `featured` front matter key keeps working for the hero
  card.

**Article** (`blog/single`)
- A thin amber reading-progress bar under the header.
- Header: tag kicker (first tags, uppercase), title in display type, and meta
  line *date · N min* plus a "join the discussion" jump when comments are on.
- Body: comfortable measure. Styled h2/h3 with anchor links, blockquotes,
  tables (horizontally scrollable on mobile), images (rounded, full width),
  lists and inline code.
- **TOC:** a sticky right rail on ≥1024px with the active section
  highlighted. Below that it becomes a collapsible "Nesta página" block under
  the header. It's hidden when the post has fewer than 2 headings.
- **Code blocks:** a render hook (`_markup/render-codeblock.html`) wraps Chroma
  output in an "Xcode window" frame. The bar shows three dots, a label and a
  **Copy** button. The label is the fence's `title` attribute when present
  (```` ```swift {title="Package.swift"} ````), otherwise the language name.
  Syntax colours are an Xcode-like palette for dark and for light, generated
  as Chroma classes (`noClasses: false` as today).
- Footer: tag chips, a "Próximo post" card, then Giscus (same enabling rules
  as today: off when `repoId` is empty or `comments: false`). The Giscus theme
  follows the site theme, including on toggle.

**Archive:** a page title, then the posts grouped by **year**. Each row is
*short date · title · first tag*, compact and dense, a single column on mobile.

**Tópicos (tags index):** tag chips sized by count. **Tag page:** title
`#tag` + count, then the same card grid as the home page.

**About, other plain pages:** the article typography without the TOC rail,
progress bar or comments.

**404:** keeps the bilingual copy, in the B style (large title, links home
and to the archive).

### Search

- The vendored `assets/js/vendor/flexsearch.bundle.min.js` stays.
- A JSON output format per language (`/search.json`, `/en/search.json`) with
  title, description, permalink, date, tags and plain-text content (trimmed
  to a sensible length), built from `RegularPages`.
- UI: `⌘K/Ctrl K` or the header button opens a centred modal (full-screen
  sheet on mobile). It has an input, live results (title + highlighted
  snippet + date), keyboard navigation (↑ ↓ ↵ Esc), and loads the index
  lazily on first open.

### i18n

Keep `i18n/pt.yaml` / `en.yaml`. Add the new strings (hero, reading time,
copy/copied, on-this-page, menu, search modal hints, empty state). Remove
the strings that only the dropped features used. Date formats stay in
`languages.yaml`.

### SEO and head

Carry over everything in today's `head-end.html`: theme-color meta (updated
to the new backgrounds), RSS alternates, hreflang, Cloudflare analytics. Add
the standard meta Hextra was emitting for us: title, description, canonical,
Open Graph / Twitter via Hugo's embedded `opengraph.html` and
`twitter_cards.html`, and the favicon links.

## Verification

- `hugo --gc --minify` builds with no errors or warnings.
- Every URL from the current build still exists. Compare the old and new
  `public/` file lists. Removing pages that only Hextra produced (none
  expected for content) has to be called out.
- There are no posts yet, so use **sample posts** (PT + EN, with code,
  tables, images, several headings, tags, one featured) to check layouts.
  They **never go into `content/`**. The last commit removed sample posts
  from there on purpose. They live in `tests/fixtures/` and are only built
  by the check script (`--environment fixtures`), so they never publish.
- Check in the browser at 375px, 768px and 1280px, in light and dark, for
  home (empty and populated), article, archive, tags, About and 404.
- No requests to third-party origins (apart from Giscus/analytics when
  enabled). Lighthouse accessibility ≥ 95.

## Small calls settled during review (mine, easy to change)

- The mockups are a reference for the look. Where they differ from this doc
  (header links, "dark by default"), **this doc wins**.
- Hextra's `pt.search-data.json` / `en.search-data.json` go away. They're
  internal files that nothing external links to, replaced by `search.json`.
- On a page with no translation, the PT|EN switch goes to the other
  language's home page.
- The featured post is **not repeated** in the grid below it.
- The search index covers blog posts only. About is not included.
- Giscus uses its built-in `light` / `dark` themes and swaps on toggle.
- Inter's variable woff2 files come pre-subset (latin, latin-ext) from
  `@fontsource-variable/inter` (the official Inter, packaged by Fontsource)
  and are committed to `static/fonts/`. Downloading them needs Felipe's OK
  at build time.

## Left to the builder

- Exact spacing, radii, shadows and the Chroma token palettes, within the
  tokens above.
- File and partial structure inside `layouts/` and the CSS layer order.
- Reading-time rounding, card description truncation length, and the search
  index content length.
- The exact EN wording of the new strings.
