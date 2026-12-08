# Premium redesign (Direction B) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the Hextra docs theme with a hand-built Hugo theme in the approved "Direction B" (Apple-style) look. It must be responsive, follow the system dark/light setting, and keep the Markdown workflow and every published URL.

**Architecture:** All templates live in `layouts/` with one `baseof.html`. There's one CSS entry (`assets/css/main.css`, which `@import`s small files bundled by Hugo Pipes) and a few vanilla JS modules bundled with `js.Build`. A bash check harness builds the site against committed fixture posts (`--environment fixtures`) and asserts on the generated HTML. Every task adds its checks there first (red), then implements (green).

**Tech Stack:** Hugo extended ≥ 0.146 (dev machine: 0.168), Go templates, plain CSS with custom properties, vanilla ES2020 via `js.Build` (esbuild), FlexSearch (already vendored), bash + grep for checks.

**Spec:** `docs/superpowers/specs/2026-12-08-premium-redesign-design.md`. Read it first. Its token table, page descriptions and "Small calls" section are requirements.

## Global Constraints

- Hugo extended ≥ 0.146.0. **No Go and no Hextra module** after Task 2.
- Permalinks unchanged: `blog: "/:year/:month/:day/:slug/"`, PT at `/`, EN at `/en/`.
- No third-party requests except Giscus (`giscus.app`) and Cloudflare analytics (`static.cloudflareinsights.com`), and only when they're enabled.
- No JS framework and no CSS framework. All fonts are self-hosted in `static/fonts/`.
- The theme follows `prefers-color-scheme` by default. The toggle cycles `system → light → dark` and stores the choice in `localStorage["fw-theme"]`.
- Dark tokens: bg `#0c0c0e`, text `#f2f2f4`, accent `#f0b469`, code `#16161a`. Light tokens: bg `#fbfbfd`, text `#1d1d1f`, accent `#a8620f`, code `#f5f5f7`. Body and muted text must meet WCAG AA in both themes.
- Breakpoints: `<640px` single column, `640–1023px` 2-col grid, `≥1024px` container ~1120px plus the TOC rail.
- Tap targets ≥ 44px. No horizontal page scroll at 320px wide.
- Everything animated is disabled under `prefers-reduced-motion: reduce`.
- All user-visible strings go through `i18n/pt.yaml` and `i18n/en.yaml`. The build must pass with `--printI18nWarnings --panicOnWarning`.
- CSS class prefix is `fw-` (BEM-ish: `fw-card`, `fw-card__title`, `fw-card--featured`). JS hooks use `data-fw-*` attributes.
- Fixture posts live only in `tests/fixtures/`. Never add posts to `content/`.
- Work happens on the branch `redesign/direction-b`, one commit per task. Commit messages follow the repo style (`feat: …`, `chore: …`).

## Review Focus

1. **Page with no translation + language switch:** it must link to the other language's home page, not a 404. *(Test: Task 3, fixture post `so-pt` exists only in PT.)*
2. **Post with fewer than 2 headings:** no TOC rail, no "Nesta página" block and no empty `<nav>`. *(Test: Task 5, fixture `curto`.)*
3. **Zero posts (today's real state):** the home page renders the hero and the empty-state card, the archive renders its empty message, and the build has no template errors. *(Test: the Task 4 and Task 7 checks run against the real `content/` build too.)*
4. **Long code lines and wide tables on a 320px screen:** they scroll inside their own frame and the page itself never scrolls sideways. *(Test: Task 6 browser check at 320px, `document.documentElement.scrollWidth <= 320`.)*
5. **Theme toggle with Giscus already loaded, and first paint on a dark-system device:** no light flash, and the Giscus iframe swaps theme. *(Test: Task 3 checks the inline init script is the first script in `<head>`. Task 5 browser check toggles with Giscus loaded.)*

---

## File structure (end state)

```
config/_default/{hugo,params,languages,menus.pt,menus.en,module}.yaml   # module.yaml: content mounts only
config/fixtures/module.yaml          # adds tests/fixtures/content/* mounts
layouts/
  baseof.html  home.html  single.html  list.html  taxonomy.html  term.html  404.html
  archives.html  robots.txt  home.searchindex.json
  blog/single.html
  _markup/render-codeblock.html  _markup/render-heading.html
  _partials/head/{meta,assets,theme-init}.html
  _partials/{header,footer,lang-switch,theme-toggle,search-dialog,post-card,tag-chips,toc,giscus}.html
assets/css/main.css  (+ tokens.css base.css layout.css components/*.css pages/*.css syntax.css)
assets/js/{theme,menu,search,code-copy,toc}.js  assets/js/main.js  assets/js/vendor/flexsearch.bundle.min.js
static/fonts/inter-latin-wght-normal.woff2  static/fonts/inter-latin-ext-wght-normal.woff2
tests/run.sh  tests/lib.sh  tests/checks/NN-*.sh  tests/baseline-urls.txt
tests/fixtures/content/{pt,en}/blog/*.md  tests/fixtures/static/fixtures/sample.png
```

Removed: `_vendor/`, `go.mod`, `go.sum`, `assets/css/custom.css`, `assets/js/core/aor.js`, `assets/js/head/aor-view.js`, `layouts/_partials/{sidebar,search,language-switch,footer}.html` (the old ones), `layouts/_partials/aor/`, `layouts/_partials/custom/`, and `static/fonts/source*`.

---

### Task 1: Check harness, fixtures and URL baseline (on the current Hextra site)

**Files:**
- Create: `tests/run.sh`, `tests/lib.sh`, `tests/checks/00-build.sh`, `tests/checks/01-urls.sh`, `tests/baseline-urls.txt`
- Create: `config/fixtures/module.yaml`, `tests/fixtures/content/pt/blog/*.md`, `tests/fixtures/content/en/blog/*.md`, `tests/fixtures/static/fixtures/sample.png`
- Modify: `config/_default/module.yaml`, `config/_default/languages.yaml` (move `contentDir` into mounts), `.gitignore` (add `/tests/.out/`)

**Interfaces:**
- Produces:
  - `tests/run.sh [--real-only]` builds twice: the real site into `tests/.out/real`, and the fixtures (`hugo --environment fixtures`) into `tests/.out/fixtures`. Both use `--gc --printI18nWarnings --panicOnWarning`. It then sources every `tests/checks/*.sh` in order and exits non-zero if any assertion failed.
  - `tests/lib.sh` functions. All paths are relative to a build dir, and `$REAL` / `$FIX` hold the two build dirs.
    `assert_file DIR PATH` · `assert_no_file DIR PATH` · `assert_contains DIR PATH REGEX` · `assert_not_contains DIR PATH REGEX` · `assert_count DIR PATH REGEX N` (counts matching lines from `grep -cE`). Each one prints `ok`/`FAIL <description>` and increments `FAILURES`.
  - Fixture posts. Slugs are fixed because later tasks assert on them:

    | file | lang | date | slug | translationKey | featured | notes |
    |---|---|---|---|---|---|---|
    | `pt/blog/modularizando.md` | pt | 2026-12-01 | `modularizando-app-bancario` | `modular` | true | 4 h2/h3, a swift fence with `{title="Package.swift"}`, a 140-char code line, a 6-col table, image `/fixtures/sample.png`, tags `[swift, arquitetura]` |
    | `en/blog/modularizing.md` | en | 2026-12-01 | `modularizing-banking-app` | `modular` | true | translation of the above |
    | `pt/blog/coreml.md` | pt | 2026-11-20 | `core-ml-na-pratica` | `coreml` | – | 3 headings, a fence with no title (`python`), tags `[ia, ios]` |
    | `en/blog/coreml.md` | en | 2026-11-20 | `core-ml-in-practice` | `coreml` | – | translation |
    | `pt/blog/curto.md` | pt | 2026-11-10 | `curto` | `curto` | – | one paragraph, **no headings**, tags `[notas]` |
    | `pt/blog/so-pt.md` | pt | 2025-09-22 | `so-pt` | `so-pt` | – | PT only, 2 headings, tags `[ios]` |

  - `tests/baseline-urls.txt`: the sorted list of public URLs from the current **real** build, generated once from Hextra in this task. It covers `*.html`, `*.xml`, `robots.txt`, `site.webmanifest`, favicons and `images/og-*.png`. It **excludes** `*search-data.json`, `*.search*.js`, `css/`, `js/` and `fonts/`.

- [ ] **Step 1: Create the branch.** `git switch -c redesign/direction-b`
- [ ] **Step 2: Move content dirs to mounts.** Remove `contentDir` from both languages in `languages.yaml`. In `config/_default/module.yaml`, keep the Hextra import for now and add `mounts`: `content/pt → content (lang: pt)` and `content/en → content (lang: en)`, plus explicit default mounts for `static`, `layouts`, `assets`, `i18n`, `archetypes` (defining any mount drops that component's default). `config/fixtures/module.yaml` repeats the whole `mounts` list and adds `tests/fixtures/content/pt` (lang pt), `tests/fixtures/content/en` (lang en) and `tests/fixtures/static → static`.
- [ ] **Step 3: Verify the move changed nothing.** Run `hugo --gc -d /tmp/fw-before` on `main` and `hugo --gc -d tests/.out/real` on the branch, then `diff -r` both trees, ignoring fingerprinted asset names. Expected: no content differences.
- [ ] **Step 4: Write `lib.sh`, `run.sh` and `00-build.sh`.** `00-build.sh` asserts `assert_file "$FIX" 2026/12/01/modularizando-app-bancario/index.html`, `assert_file "$FIX" en/2026/12/01/modularizing-banking-app/index.html` and `assert_file "$FIX" 2025/09/22/so-pt/index.html`.
- [ ] **Step 5: Write the fixture posts** from the table. Make `sample.png` any small PNG (e.g. a copy of `static/android-chrome-192x192.png`).
- [ ] **Step 6: Generate `baseline-urls.txt`** from `tests/.out/real` with the include/exclude rules above. Then write `01-urls.sh`, which asserts every baseline line exists in `$REAL`.
- [ ] **Step 7: Run `tests/run.sh`.** Expected: all `ok`, exit 0, on the Hextra site.
- [ ] **Step 8: Commit.** Message: `test: build check harness, fixture posts and URL baseline`.

---

### Task 2: Remove Hextra, add the base layout, head and design tokens

**Files:**
- Create: `layouts/baseof.html`, `layouts/list.html`, `layouts/single.html` (generic fallbacks), `layouts/_partials/head/{meta,assets,theme-init}.html`, `assets/css/{main,tokens,base,layout}.css`, `assets/js/main.js`, `assets/js/theme.js`, `tests/checks/02-base.sh`
- Delete: `_vendor/`, `go.mod`, `go.sum`, `assets/css/custom.css`, `assets/js/core/`, `assets/js/head/`, `layouts/_partials/custom/`, `layouts/_partials/sidebar.html`, `layouts/_partials/search.html`, `layouts/_partials/language-switch.html`, `layouts/_partials/footer.html`, `layouts/_partials/aor/`, `static/fonts/source*`
- Create: `static/fonts/inter-latin-wght-normal.woff2`, `static/fonts/inter-latin-ext-wght-normal.woff2`
- Modify: `config/_default/module.yaml` (drop the import and `hugoVersion` stays), `config/fixtures/module.yaml`, `config/_default/params.yaml` (drop Hextra-only keys: `navbar`, `theme`, `footer`, `search.type/flexsearch`, `toc`, `editURL`, `blog`, `highlight`, `enableImageLazyLoading`, `featured`), `config/_default/hugo.yaml` (`markup.highlight.noClasses: false` stays), `static/site.webmanifest` (theme/background `#0c0c0e`)
- Temporarily stub: `layouts/home.html`, `layouts/archives.html`, `layouts/taxonomy.html`, `layouts/term.html`, `layouts/404.html`, `layouts/blog/single.html` become minimal `{{ define "main" }}<h1>{{ .Title }}</h1>{{ .Content }}{{ end }}` versions so the build passes. Later tasks replace them.

**Interfaces:**
- Produces:
  - `baseof.html` blocks are `main` (required) and `head-extra` (optional). The body structure is `<body class="fw-body fw-page--{{ .Kind }}">`, then `{{ partial "header.html" . }}` (Task 3; a stub `<header class="fw-header"></header>` for now), `<main id="content" class="fw-main">{{ block "main" . }}{{ end }}</main>`, then `{{ partial "footer.html" . }}` (stub for now).
  - `theme-init.html` is an inline `<script>` and must be the **first** `<script>` in `<head>`. It reads `localStorage["fw-theme"]` (`system|light|dark`, default `system`), resolves `system` via `matchMedia('(prefers-color-scheme: dark)')`, and sets `document.documentElement.dataset.theme = "light"|"dark"` and `dataset.themePref = pref`.
  - `assets/js/theme.js` exports `initTheme()`, `setThemePref(pref: "system"|"light"|"dark")` and `getThemePref()`. Every change updates `data-theme`, `<meta name="theme-color">` and storage, and dispatches `document` event `fw:themechange` with `detail: { theme: "light"|"dark" }`. While the pref is `system`, it follows OS changes.
  - CSS tokens (`tokens.css`): `--fw-bg --fw-fg --fw-muted --fw-card-from --fw-card-to --fw-border --fw-shadow --fw-accent --fw-feat-bg --fw-feat-border --fw-code-bg --fw-header-bg --fw-radius-card: 16px --fw-measure: 68ch --fw-font-sans --fw-font-mono --fw-container: 1120px`. Light values go on `:root`, dark on `[data-theme="dark"]`, and an `@media (prefers-color-scheme: dark) { :root:not([data-theme]) {…} }` fallback covers visitors without JS. Values come from the spec token table.
  - The `assets.html` partial builds `css/main.css` (`resources.Get | css.Build`, or `resources.Concat` if `@import` bundling is unavailable, then `minify | fingerprint`) and `js/main.js` (`js.Build (dict "minify" true "format" "esm")` + fingerprint, loaded with `type=module defer`).
  - `meta.html` emits charset, viewport, `<title>` (`Title – site.Title`, or just site title on home), description (`.Description` → language `params.description`), canonical, `{{ partial "opengraph.html" . }}`, `{{ partial "twitter_cards.html" . }}`, hreflang alternates, RSS alternates, favicon links (`favicon.ico`, `favicon.svg`, `favicon-dark.svg` with the dark media query, apple-touch-icon, manifest), two theme-color metas, and the Cloudflare analytics block. Port these from today's `layouts/_partials/custom/head-end.html`.

- [ ] **Step 1: Write `tests/checks/02-base.sh`.** It asserts for `$REAL index.html`:
  - not contains `hextra|hx:`
  - contains `<html[^>]+lang="pt-BR"`
  - contains `rel="canonical" href="https://felipeweber.com/"`
  - contains `property="og:image" content="https://felipeweber.com/images/og-pt.png"`
  - contains `hreflang="en"`
  - contains `fw-theme`
  - not contains `fonts/source`
  - the first `<script` in the file is the theme init: `grep -o '<script[^>]*>[^<]\{0,40\}' | head -1` must match `fw-theme|localStorage`
  - and for `$REAL en/index.html`, contains `og-en.png`.
- [ ] **Step 2: Run `tests/run.sh`.** Expected: FAIL (hextra present, no `fw-theme`).
- [ ] **Step 3: Get the Inter fonts. Stop and ask the user before downloading.** Name the package `@fontsource-variable/inter` (npm registry) and the two files `files/inter-latin-wght-normal.woff2` and `files/inter-latin-ext-wght-normal.woff2`. After they approve, run `npm pack @fontsource-variable/inter` in an empty scratch dir, extract it there, and copy only those two files into `static/fonts/`. Add their `@font-face` rules (weights `100 900`, `font-display: swap`, the unicode-ranges from today's `custom.css`) to `base.css`, and preload the latin file in `meta.html`.
- [ ] **Step 4: Remove Hextra and the old partials, then add the base layout, head partials, tokens, base and layout CSS, and `theme.js`** as specified in Interfaces. Stub the page templates listed above.
- [ ] **Step 5: Run `tests/run.sh`.** Expected: all `ok`, including `01-urls.sh` (the URL baseline still holds).
- [ ] **Step 6: Browser check.** Run `hugo server` (launch config `hugo`). With the OS in dark mode, a hard reload shows no light flash. In the console, `localStorage.setItem('fw-theme','light')` plus a reload gives `data-theme="light"`.
- [ ] **Step 7: Update the README.** Drop Go from the requirements and Hextra from the intro, change the Structure tree, and add `tests/run.sh` under a "Checking the site" heading.
- [ ] **Step 8: Commit.** Message: `feat: own theme base — drop Hextra, tokens, head, theme init`.

---

### Task 3: Header, mobile menu, language switch, theme toggle, footer

**Files:**
- Create: `layouts/_partials/{header,footer,lang-switch,theme-toggle}.html`, `assets/js/menu.js`, `assets/css/components/{header,footer,menu}.css`, `tests/checks/03-chrome.sh`
- Modify: `config/_default/menus.pt.yaml`, `config/_default/menus.en.yaml` (only `about`, `archives`, `tags` remain; `tags` → `pageRef: /tags`, weight 3), `i18n/pt.yaml`, `i18n/en.yaml`

**Interfaces:**
- Consumes: `setThemePref`/`getThemePref` from `theme.js`.
- Produces:
  - Header markup: `<header class="fw-header">` → `a.fw-header__brand` ("Felipe Weber", links to home), `nav.fw-header__nav` (menu links; hidden <1024px), `button.fw-header__search[data-fw-search-open]` (a label plus a `kbd` "⌘K"/"Ctrl K"; icon-only <1024px), `lang-switch`, `theme-toggle`, and `button.fw-header__menu[data-fw-menu-open]` (shown <1024px only).
  - Menu sheet: `<dialog class="fw-menu" data-fw-menu>` with the nav links, lang-switch and theme-toggle. `menu.js` exports `initMenu()`: open with `showModal()`, close on link click, Esc or backdrop click.
  - `lang-switch.html` takes the page. For each language in `hugo.Sites`, it links to the page's translation in that language when one exists, otherwise to that site's home. The current language gets `aria-current="true"`. Markup: `div.fw-lang > a.fw-lang__link`.
  - `theme-toggle.html`: `button.fw-theme-toggle[data-fw-theme-toggle]` with three icons (system/light/dark, inline SVG). Its `aria-label` is `T "themeToggle"` plus the current mode. A click cycles `system → light → dark`.
  - Footer: `footer.fw-footer` with © year + `params.author.name`, links to GitHub, LinkedIn, X (from `params.social`) and RSS, and a "Projetos" list from `params.projects`.
  - New i18n keys (pt / en): `menu` Menu/Menu, `closeMenu` Fechar/Close, `search` Buscar/Search, `themeToggle` Tema/Theme, `themeSystem` Sistema/System, `themeLight` Claro/Light, `themeDark` Escuro/Dark, `projects` Projetos/Projects, `tagsTitle` (exists). Delete the `sidebar*`, `allTopics`, `viewList`, `viewGrid`, `viewToggleLabel`, `featuredHide`, `featuredShow`, `olderPostsPrompt` keys and the Hextra menu-label keys `github`, `search` (re-added above with new meaning), `rss`, `lang`, `theme`.

- [ ] **Step 1: Write `03-chrome.sh`.**
  - `$REAL index.html` contains `class="fw-header"`, `data-fw-menu-open`, `data-fw-theme-toggle`, `href="/about/"`, `href="/archives/"`, `href="/tags/"`, `class="fw-footer"`, `linkedin.com/in/felipebweber`, `href="/index.xml"`.
  - `$FIX 2026/12/01/modularizando-app-bancario/index.html` lang-switch contains `href="/en/2026/12/01/modularizing-banking-app/"`.
  - `$FIX 2025/09/22/so-pt/index.html` lang-switch contains `href="/en/"` and not contains `/en/2025/09/22/so-pt`. *(Review Focus 1)*
- [ ] **Step 2: Run `tests/run.sh`.** Expected: FAIL on the 03 checks.
- [ ] **Step 3: Implement the partials, menus, i18n, `menu.js`** (wire it into `main.js`) **and the CSS.** The header is sticky with `backdrop-filter: blur(20px)` over `--fw-header-bg` and a 1px `--fw-border` bottom border. Desktop nav shows ≥1024px. The menu dialog is a full-width sheet sliding from the top.
- [ ] **Step 4: Run `tests/run.sh`.** Expected: all ok.
- [ ] **Step 5: Browser check** at 375px and 1280px, light and dark. The menu opens and closes, Esc closes it, and the theme toggle cycles and survives a reload.
- [ ] **Step 6: Commit.** Message: `feat: header, mobile menu, language switch, theme toggle, footer`.

---

### Task 4: Home page (hero, featured card, grid, empty state)

**Files:**
- Create: `layouts/_partials/post-card.html`, `layouts/_partials/tag-chips.html`, `assets/css/components/card.css`, `assets/css/pages/home.css`, `tests/checks/04-home.sh`
- Modify: `layouts/home.html`, `i18n/*.yaml`

**Interfaces:**
- Produces:
  - `post-card.html` takes `dict "page" P "variant" ("featured"|"default")`. It renders `article.fw-card` (+ `fw-card--featured`) containing `span.fw-card__kicker` (first tag, uppercase via CSS), `h2/h3.fw-card__title > a.fw-card__link` (the whole card is clickable through a stretched link), `p.fw-card__meta` (short date · `readingTime`), and `p.fw-card__desc` (description, which the CSS hides <640px on default cards).
  - `tag-chips.html` takes a page and renders `ul.fw-tags > li > a.fw-tag` (`#tag`).
  - i18n: `heroTitle` "Construindo apps iOS que não quebram." / "Building iOS apps that don't break."; `heroSubtitle` "Swift, arquitetura e IA no dispositivo, por quem faz isso todo dia." / "Swift, architecture and on-device AI, from someone who does it every day."; `featured` Em destaque/Featured; `readingTime` one/other `"{{ .Count }} min"`; `seeArchive` "Ver o arquivo completo →" / "See the full archive →"; `emptyTitle` "O primeiro post está chegando." / "The first post is on its way."; `emptyText` "Enquanto isso, conheça quem escreve ou assine o RSS." / "Meanwhile, meet the author or subscribe via RSS."; `about` Sobre/About.
  - Selection: `$posts := (where site.RegularPages "Section" "blog").ByDate.Reverse`. `$feat` is the first post with `Params.featured`, otherwise `index $posts 0`. `$grid := first 9 (complement (slice $feat) $posts)`.

- [ ] **Step 1: Write `04-home.sh`.**
  - `$FIX index.html` contains `fw-hero`, `Construindo apps iOS que não quebram.`, `fw-card--featured`. `assert_count` of `fw-card--featured` is 1.
  - The featured card links `/2026/12/01/modularizando-app-bancario/`, and that URL appears exactly once on the page (not repeated in the grid).
  - It contains `/2026/11/20/core-ml-na-pratica/` and `href="/archives/"`.
  - `$FIX en/index.html` contains `Building iOS apps that don`.
  - `$REAL index.html` contains `fw-empty` and `O primeiro post está chegando.` and not contains `fw-card--featured`. *(Review Focus 3)*
- [ ] **Step 2: Run, expect FAIL.**
- [ ] **Step 3: Implement** `home.html`, the partials and the CSS. Hero title: weight 700, `letter-spacing: -0.035em`, `line-height: 1.05`, clamp ~30px→56px, gradient text fill (`--fw-fg` → muted) with `background-clip: text`. Featured card: `--fw-feat-bg` radial glow and `--fw-feat-border`. Grid: 1 / 2 / 3 columns at the breakpoints. Hover lift `translateY(-2px)` plus a brighter border, off under reduced motion.
- [ ] **Step 4: Run, expect all ok.**
- [ ] **Step 5: Browser check.** Compare against `.superpowers/brainstorm/85533-1796750547/content/b-mobile.html` at 375px, dark and light, and against the desktop B mockup at 1280px.
- [ ] **Step 6: Commit.** Message: `feat: B home page — hero, featured card, post grid, empty state`.

---

### Task 5: Article page (header, progress, typography, TOC, next post, Giscus)

**Files:**
- Create: `layouts/_partials/toc.html`, `layouts/_partials/giscus.html`, `layouts/_markup/render-heading.html`, `assets/js/toc.js`, `assets/css/pages/article.css`, `assets/css/components/prose.css`, `tests/checks/05-article.sh`
- Modify: `layouts/blog/single.html`, `layouts/single.html` (plain pages reuse the prose styles without rail/progress/comments), `i18n/*.yaml`

**Interfaces:**
- Consumes: `tag-chips.html`, `fw:themechange` event.
- Produces:
  - Article structure: `article.fw-article` → `div.fw-progress` (pure CSS: `animation-timeline: scroll(root)` inside `@supports`, hidden otherwise), `header.fw-article__header` (kicker, `h1.fw-article__title`, `p.fw-article__meta` with long date · readingTime · optional `a[href="#comments"]`), `div.fw-article__body.fw-prose`, `aside.fw-toc` (only when `len .Fragments.Identifiers >= 2`), and `footer.fw-article__footer` (tag chips, `a.fw-next` card, `section#comments`).
  - TOC: one `.TableOfContents` render used twice, as a sticky rail ≥1024px and as a `<details class="fw-toc-inline">` with summary `T "onThisPage"` below that. `toc.js` exports `initToc()`, which uses IntersectionObserver to set `aria-current="true"` on the active link.
  - `render-heading.html` outputs headings with `id` and a hover anchor `a.fw-anchor` (`#`).
  - Giscus: same enabling rule as today (`site.Params.comments.giscus.repoId` non-empty and page `comments != false`). It sets `data-theme` to the current resolved theme at load. When `fw:themechange` fires, it posts `{ giscus: { setConfig: { theme } } }` to `iframe.giscus-frame`.
  - i18n keys kept: `onThisPage`, `nextPost`, `comments`, `joinDiscussion`.

- [ ] **Step 1: Write `05-article.sh`.**
  - `$FIX 2026/12/01/modularizando-app-bancario/index.html` contains `fw-article__title`, `fw-progress`, `class="fw-toc"`, `fw-toc-inline`, `fw-anchor`, `/tags/swift/`, `fw-next`.
  - `$FIX 2026/11/10/curto/index.html` not contains `class="fw-toc"` and not contains `fw-toc-inline`. *(Review Focus 2)*
  - `$REAL about/index.html` contains `fw-prose` and not contains `fw-progress|giscus`.
- [ ] **Step 2: Run, expect FAIL.**
- [ ] **Step 3: Implement.** Prose: 17px/1.65 (16px <640px), measure `--fw-measure`, display-type h2/h3, rounded full-width images, tables wrapped in a scroll container (render hook or CSS `display:block; overflow-x:auto` on `table`), blockquote with an accent left border, inline code on `--fw-code-bg`.
- [ ] **Step 4: Run, expect all ok.**
- [ ] **Step 5: Browser check.**
  - At 1280px: the rail is sticky and highlights while scrolling.
  - At 375px: the inline TOC collapses.
  - With Giscus enabled in a local-only edit (`comments.enable` and a real `repoId` already in params; check against a fixture post), toggling the theme swaps the iframe theme. *(Review Focus 5)*
  - Revert any local-only edit.
- [ ] **Step 6: Commit.** Message: `feat: B article page — header, progress, prose, TOC, next post, Giscus`.

---

### Task 6: Code blocks (Xcode frame, syntax palettes, copy)

**Files:**
- Create: `layouts/_markup/render-codeblock.html`, `assets/css/syntax.css`, `assets/css/components/code.css`, `assets/js/code-copy.js`, `tests/checks/06-code.sh`
- Modify: `i18n/*.yaml` (`copyCode` Copiar/Copy, `copied` Copiado/Copied)

**Interfaces:**
- Produces:
  - Markup: `figure.fw-code` → `div.fw-code__bar` (three `span.fw-code__dot`, `span.fw-code__label`, `button.fw-code__copy[data-fw-copy]`), then the `transform.HighlightCodeBlock` output (`.Wrapped`). The label is `.Attributes.title` when present, otherwise `.Type` (empty type → no label text).
  - `code-copy.js` exports `initCodeCopy()`. It copies the `code` element's `innerText` via `navigator.clipboard.writeText` and swaps the button label to `copied` for 1.5s.
  - `syntax.css` is generated, then committed:
    `hugo gen chromastyles --style=xcode > /tmp/l.css` and `hugo gen chromastyles --style=xcode-dark > /tmp/d.css`.
    Prefix every selector in the dark file with `[data-theme="dark"] `. Strip each file's `.bg`/`.chroma` background rules (the frame owns the background). Concatenate the two files with a header comment giving the command used.

- [ ] **Step 1: Write `06-code.sh`.**
  - `$FIX 2026/12/01/modularizando-app-bancario/index.html` contains `class="fw-code"`, `fw-code__label">Package.swift<`, `data-fw-copy`.
  - `$FIX 2026/11/20/core-ml-na-pratica/index.html` contains `fw-code__label">python<`.
  - `$FIX` home not contains `fw-code`.
- [ ] **Step 2: Run, expect FAIL.**
- [ ] **Step 3: Implement** the hook, the CSS (radius 12px, 1px `--fw-border`, `--fw-code-bg`, `pre` with `overflow-x: auto`, `font-size` 12.5px mobile / 14px desktop, dots `--fw-border` coloured), `syntax.css` and `code-copy.js`.
- [ ] **Step 4: Run, expect all ok.**
- [ ] **Step 5: Browser check at 320px wide** on the modularizando fixture. `document.documentElement.scrollWidth <= 320` must be true (long code line and 6-col table scroll internally). *(Review Focus 4)* The copy button copies, in both themes.
- [ ] **Step 6: Commit.** Message: `feat: Xcode-style code blocks with light/dark syntax and copy`.

---

### Task 7: Archive, tags index, tag page, 404

**Files:**
- Modify: `layouts/archives.html`, `layouts/taxonomy.html`, `layouts/term.html`, `layouts/404.html`, `i18n/*.yaml`
- Create: `assets/css/pages/{archive,tags,notfound}.css`, `tests/checks/07-pages.sh`

**Interfaces:**
- Consumes: `post-card.html`, `tag-chips.html`.
- Produces:
  - Archive: `h1.fw-page-title`, the page content as intro, then `section.fw-year` per year (`.ByDate.Reverse.GroupByDate "2006"`) with `h2` year and `ol.fw-archive` rows `li > time (short date) + a + span.fw-archive__tag (first tag)`. Empty: `p.fw-empty-text` `T "noPosts"`.
  - Tags index: `div.fw-tagcloud > a.fw-tag` per term with a count, font-size stepped by count (3 steps). Tag page: `h1` `#term`, the `postCount` subtitle, then the `post-card` grid.
  - 404: the existing `notFoundTitle/Text/Home` keys in B style, linking home and to the archive.

- [ ] **Step 1: Write `07-pages.sh`.**
  - `$FIX archives/index.html` contains `fw-year`, `>2026<`, `>2025<`, `/2025/09/22/so-pt/`.
  - `$REAL archives/index.html` contains `Nenhum post publicado ainda.` *(Review Focus 3)*
  - `$FIX tags/index.html` contains `fw-tagcloud` and `/tags/swift/`.
  - `$FIX tags/swift/index.html` contains `fw-card` and `modularizando-app-bancario`.
  - `$REAL 404.html` contains `Página não encontrada`.
  - `$REAL en/404.html` exists if it is in the baseline.
- [ ] **Step 2: Run, expect FAIL.**
- [ ] **Step 3: Implement** the templates and CSS. Archive rows stay dense (one line ≥640px; the date stacks above the title below that).
- [ ] **Step 4: Run, expect all ok.**
- [ ] **Step 5: Browser check** of all four pages at 375px and 1280px in both themes.
- [ ] **Step 6: Commit.** Message: `feat: B archive, tags, tag page and 404`.

---

### Task 8: Search (index output + dialog)

**Files:**
- Create: `layouts/home.searchindex.json`, `layouts/_partials/search-dialog.html`, `assets/js/search.js`, `assets/css/components/search.css`, `tests/checks/08-search.sh`
- Modify: `config/_default/hugo.yaml` (output format + home outputs), `layouts/baseof.html` (include the dialog), `i18n/*.yaml`

**Interfaces:**
- Consumes: `button[data-fw-search-open]` from the header.
- Produces:
  - Output format `searchindex`: `mediaType: application/json`, `baseName: search`, `isPlainText: true`, `notAlternative: true`. `outputs.home: [HTML, RSS, searchindex]` → `/search.json` and `/en/search.json`.
  - JSON: an array of `{ "title", "description", "url" (RelPermalink), "date" (2006-01-02), "tags": [], "content" (.Plain, truncated to 3000 chars) }` covering `where site.RegularPages "Section" "blog"` only (About excluded, per spec).
  - `search-dialog.html` renders `<dialog class="fw-search" data-fw-search data-index="{{ relLangURL "search.json" }}" data-flexsearch="{{ fingerprinted vendor URL }}">` with an input, `ul.fw-search__results[role=listbox]`, a `div[aria-live=polite]` status, and a footer with key hints.
  - `search.js` exports `initSearch()`:
    - It opens on the header button, `⌘K`/`Ctrl K`, or `/` when the focus is not in an input.
    - On first open it lazy-loads the FlexSearch script plus the index JSON, then builds a `FlexSearch.Document` (`tokenize: "forward"`, fields `title`, `description`, `content`, store all).
    - Each result is a title, a ~120-char snippet around the first hit with the hit wrapped in `<mark>`, and a date.
    - ↑/↓ move `aria-selected`, ↵ navigates, Esc closes (native dialog).
    - With no results it shows `T "searchNoResults"`.
  - i18n: `searchPlaceholder` (exists), `searchNoResults` "Nada encontrado." / "Nothing found.", `searchHints` "↑↓ navegar · ↵ abrir · esc fechar" / "↑↓ navigate · ↵ open · esc close".

- [ ] **Step 1: Write `08-search.sh`.**
  - `$FIX search.json` contains `"url":"/2026/12/01/modularizando-app-bancario/"` and not contains `"/about/"`.
  - `$FIX en/search.json` contains `modularizing-banking-app`.
  - `$REAL search.json` exists (an empty array is fine).
  - `$FIX index.html` contains `data-fw-search` and `data-index="/search.json"`.
- [ ] **Step 2: Run, expect FAIL.**
- [ ] **Step 3: Implement.** The dialog is centred, max 640px wide, ≥1024px. Below that it's a full-screen sheet with the input on top.
- [ ] **Step 4: Run, expect all ok.**
- [ ] **Step 5: Browser check.** With `hugo server --environment fixtures`, `⌘K` opens the dialog, "core" finds the Core ML post, arrows and enter navigate, and it works on the EN site with EN results only. The network panel shows `search.json` and FlexSearch loaded only after the first open.
- [ ] **Step 6: Commit.** Message: `feat: search dialog with lazy FlexSearch index`.

---

### Task 9: Final verification and cleanup

**Files:**
- Create: `tests/checks/09-final.sh`
- Modify: `README.md` (only if anything changed since Task 2), `.claude/launch.json` (add a `hugo-fixtures` configuration: `hugo server --environment fixtures --port 1314`)

- [ ] **Step 1: Write `09-final.sh`.**
  - For every `*.html` in `$REAL` and `$FIX`: no `src=`/`href=` to `https?://` hosts in `<script>`, `<link rel=stylesheet|preload>` or `<img>` other than `felipeweber.com`, `giscus.app` and `static.cloudflareinsights.com`.
  - `grep -r "hextra\|aor-" layouts assets config` finds nothing.
  - No orphan `i18n` keys: every top-level key in `i18n/pt.yaml` is referenced somewhere under `layouts/` (`T "key"` or `i18n "key"`).
  - `i18n/pt.yaml` and `en.yaml` have the same key set.
- [ ] **Step 2: Run `tests/run.sh`, fix until all ok.**
- [ ] **Step 3: Lighthouse** (Chrome DevTools or `npx lighthouse` only if the user approves installing it) on home, an article and the archive, using the fixtures server, mobile preset. Accessibility ≥ 95 in both themes. Record the scores in the PR description.
- [ ] **Step 4: Screenshot matrix** for the PR description: home, article, archive, search open, at 375px and 1280px, light and dark.
- [ ] **Step 5: `hugo --gc --minify`** on the real site. Expected: no warnings.
- [ ] **Step 6: Commit.** Message: `chore: final checks for the B redesign`.
