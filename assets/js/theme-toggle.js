import { getThemePref, setThemePref } from "./theme.js";

const ORDER = ["system", "light", "dark"];

function label(btn, pref) {
  btn.setAttribute("aria-label", `${btn.dataset.label}: ${btn.dataset["label" + pref[0].toUpperCase() + pref.slice(1)]}`);
}

// Every [data-fw-theme-toggle] cycles system → light → dark.
export function initThemeToggle() {
  const buttons = document.querySelectorAll("[data-fw-theme-toggle]");
  buttons.forEach((btn) => {
    label(btn, getThemePref());
    btn.addEventListener("click", () => {
      const next = ORDER[(ORDER.indexOf(getThemePref()) + 1) % ORDER.length];
      setThemePref(next);
      buttons.forEach((b) => label(b, next));
    });
  });
}

// Show the platform's search shortcut.
export function initKbdHints() {
  const mac = /Mac|iPhone|iPad/.test(navigator.platform || navigator.userAgent);
  if (mac) document.querySelectorAll("[data-fw-kbd]").forEach((k) => (k.textContent = "⌘K"));
}
