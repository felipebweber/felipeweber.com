// Search dialog: ⌘K / Ctrl K / "/" or the header button. The FlexSearch
// bundle and the language's search.json load on first open only.
let ready = null;

function loadScript(src) {
  return new Promise((resolve, reject) => {
    const s = document.createElement("script");
    s.src = src;
    s.onload = resolve;
    s.onerror = reject;
    document.head.appendChild(s);
  });
}

async function buildIndex(dialog) {
  const [, docs] = await Promise.all([
    window.FlexSearch ? null : loadScript(dialog.dataset.flexsearch),
    fetch(dialog.dataset.index).then((r) => r.json()),
  ]);
  const index = new window.FlexSearch.Document({
    tokenize: "forward",
    document: { id: "id", index: ["title", "description", "content"] },
  });
  docs.forEach((d, i) => index.add({ id: i, ...d }));
  return { index, docs };
}

function escapeHtml(s) {
  return s.replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c]);
}

export function snippet(doc, query) {
  const text = doc.content || doc.description || "";
  const terms = query.toLowerCase().split(/\s+/).filter(Boolean);
  const lower = text.toLowerCase();
  let at = -1;
  for (const t of terms) {
    at = lower.indexOf(t);
    if (at >= 0) break;
  }
  const start = Math.max(0, at - 40);
  const end = Math.min(text.length, start + 120);
  const slice = text.slice(start, end);
  const lowerSlice = slice.toLowerCase();

  // Mark every term occurrence on the raw text, then escape piece by piece,
  // so highlighting never touches markup or entities.
  const hit = new Array(slice.length).fill(false);
  for (const t of terms) {
    for (let i = lowerSlice.indexOf(t); i >= 0; i = lowerSlice.indexOf(t, i + 1)) {
      for (let j = i; j < i + t.length; j++) hit[j] = true;
    }
  }
  let out = start > 0 ? "…" : "";
  for (let i = 0; i < slice.length; ) {
    let j = i;
    while (j < slice.length && hit[j] === hit[i]) j++;
    const piece = escapeHtml(slice.slice(i, j));
    out += hit[i] ? `<mark>${piece}</mark>` : piece;
    i = j;
  }
  return out + (end < text.length ? "…" : "");
}

function search(state, query) {
  if (!query.trim()) return [];
  const groups = state.index.search(query, { limit: 10 });
  // Title hits first, then description, then content; no duplicates.
  const order = ["title", "description", "content"];
  groups.sort((a, b) => order.indexOf(a.field) - order.indexOf(b.field));
  const seen = new Set();
  const out = [];
  for (const g of groups) for (const id of g.result) if (!seen.has(id)) { seen.add(id); out.push(state.docs[id]); }
  return out.slice(0, 10);
}

export function initSearch() {
  const dialog = document.querySelector("[data-fw-search]");
  if (!dialog || typeof dialog.showModal !== "function") return;
  const input = dialog.querySelector(".fw-search__input");
  const list = dialog.querySelector(".fw-search__results");
  const status = dialog.querySelector(".fw-search__status");
  let selected = -1;

  const select = (i) => {
    const items = [...list.children];
    if (!items.length) return;
    selected = (i + items.length) % items.length;
    items.forEach((li, j) => li.setAttribute("aria-selected", String(j === selected)));
    input.setAttribute("aria-activedescendant", items[selected].id);
    items[selected].scrollIntoView({ block: "nearest" });
  };

  const render = async () => {
    const q = input.value;
    if (!ready) return;
    let state;
    try {
      state = await ready;
    } catch {
      status.textContent = "";
      return;
    }
    if (q !== input.value) return; // a newer keystroke is rendering
    const hits = search(state, q);
    list.innerHTML = hits
      .map((d, i) => `<li id="fw-sr-${i}" role="option" aria-selected="false">
        <a class="fw-search__hit" href="${escapeHtml(d.url)}">
          <span class="fw-search__title">${escapeHtml(d.title)}</span>
          <span class="fw-search__snippet">${snippet(d, q)}</span>
          <span class="fw-search__date">${escapeHtml(d.date)}</span>
        </a></li>`)
      .join("");
    input.setAttribute("aria-expanded", String(hits.length > 0));
    status.textContent = q.trim() && !hits.length ? dialog.dataset.noResults : "";
    selected = -1;
    if (hits.length) select(0);
  };

  const open = () => {
    if (dialog.open) return;
    dialog.showModal();
    input.select();
    if (!ready) {
      status.textContent = dialog.dataset.loading;
      ready = buildIndex(dialog);
      ready.then(() => { status.textContent = ""; render(); }, () => { ready = null; status.textContent = ""; });
    }
  };

  document.querySelectorAll("[data-fw-search-open]").forEach((b) => b.addEventListener("click", open));
  dialog.querySelector("[data-fw-search-close]")?.addEventListener("click", () => dialog.close());
  dialog.addEventListener("click", (e) => { if (e.target === dialog) dialog.close(); });

  document.addEventListener("keydown", (e) => {
    const typing = e.target.closest?.("input, textarea, select, [contenteditable]");
    if ((e.key === "k" && (e.metaKey || e.ctrlKey)) || (e.key === "/" && !typing && !dialog.open)) {
      e.preventDefault();
      open();
    }
  });

  input.addEventListener("input", render);
  input.addEventListener("keydown", (e) => {
    if (e.key === "ArrowDown") { e.preventDefault(); select(selected + 1); }
    else if (e.key === "ArrowUp") { e.preventDefault(); select(selected - 1); }
    else if (e.key === "Enter" && selected >= 0) {
      e.preventDefault();
      list.children[selected]?.querySelector("a")?.click();
    }
  });
}
