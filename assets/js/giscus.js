// Loads Giscus when the comments come near the viewport, with the site's
// current theme, and keeps the iframe in sync when the theme changes.
const ORIGIN = "https://giscus.app";

function load(host) {
  const s = document.createElement("script");
  s.src = `${ORIGIN}/client.js`;
  s.async = true;
  s.crossOrigin = "anonymous";
  const map = {
    repo: "repo", repoId: "repo-id", category: "category", categoryId: "category-id",
    mapping: "mapping", strict: "strict", reactionsEnabled: "reactions-enabled",
    emitMetadata: "emit-metadata", inputPosition: "input-position", lang: "lang",
  };
  for (const [key, attr] of Object.entries(map)) s.setAttribute(`data-${attr}`, host.dataset[key]);
  s.setAttribute("data-theme", document.documentElement.dataset.theme === "dark" ? "dark" : "light");
  s.setAttribute("data-loading", "lazy");
  host.appendChild(s);
}

export function initGiscus() {
  const host = document.querySelector("[data-fw-giscus]");
  if (!host) return;

  if ("IntersectionObserver" in window) {
    const io = new IntersectionObserver((entries) => {
      if (entries.some((e) => e.isIntersecting)) {
        io.disconnect();
        load(host);
      }
    }, { rootMargin: "600px 0px" });
    io.observe(host);
  } else {
    load(host);
  }

  document.addEventListener("fw:themechange", (e) => {
    const frame = document.querySelector("iframe.giscus-frame");
    frame?.contentWindow?.postMessage({ giscus: { setConfig: { theme: e.detail.theme } } }, ORIGIN);
  });
}
