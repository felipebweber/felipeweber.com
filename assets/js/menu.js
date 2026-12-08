// Mobile menu sheet (<dialog>): open/close, close on link, Esc, backdrop.
export function initMenu() {
  const dialog = document.querySelector("[data-fw-menu]");
  const openBtn = document.querySelector("[data-fw-menu-open]");
  if (!dialog || !openBtn || typeof dialog.showModal !== "function") return;

  openBtn.addEventListener("click", () => dialog.showModal());
  dialog.querySelector("[data-fw-menu-close]")?.addEventListener("click", () => dialog.close());
  dialog.addEventListener("click", (e) => {
    if (e.target === dialog || e.target.closest("a")) dialog.close();
  });
  // Opened on a phone, then the window grew past the breakpoint: close it.
  window.matchMedia("(min-width: 1024px)").addEventListener("change", (e) => {
    if (e.matches && dialog.open) dialog.close();
  });
}
