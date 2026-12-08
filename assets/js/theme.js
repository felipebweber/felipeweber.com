// Theme preference: "system" | "light" | "dark", persisted in localStorage.
// The inline head script applied it before paint; this keeps it in sync.
const KEY = "fw-theme";
const PREFS = ["system", "light", "dark"];
const media = window.matchMedia("(prefers-color-scheme: dark)");

export function getThemePref() {
  try {
    const v = localStorage.getItem(KEY);
    return PREFS.includes(v) ? v : "system";
  } catch {
    return "system";
  }
}

function resolve(pref) {
  return pref === "system" ? (media.matches ? "dark" : "light") : pref;
}

function apply(pref) {
  const root = document.documentElement;
  const theme = resolve(pref);
  const changed = root.dataset.theme !== theme;
  root.dataset.theme = theme;
  root.dataset.themePref = pref;
  // Browser chrome follows the page, not only the OS.
  document.querySelectorAll('meta[name="theme-color"]').forEach((m) => {
    m.setAttribute("content", theme === "dark" ? "#0c0c0e" : "#fbfbfd");
  });
  if (changed) {
    document.dispatchEvent(new CustomEvent("fw:themechange", { detail: { theme } }));
  }
}

export function setThemePref(pref) {
  if (!PREFS.includes(pref)) return;
  try {
    if (pref === "system") localStorage.removeItem(KEY);
    else localStorage.setItem(KEY, pref);
  } catch {
    /* storage unavailable: the choice lasts for this page only */
  }
  apply(pref);
}

export function initTheme() {
  apply(getThemePref());
  media.addEventListener("change", () => {
    if (getThemePref() === "system") apply("system");
  });
}
