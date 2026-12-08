// Highlights the TOC link of the section being read: the last heading whose
// top has passed the top third of the screen. Recomputed on scroll and
// resize (once per frame), so the cutoff is checked continuously rather than
// only when an IntersectionObserver threshold happens to fire.
export function initToc() {
  const toc = document.querySelector("[data-fw-toc]");
  if (!toc) return;
  const links = new Map();
  toc.querySelectorAll('a[href^="#"]').forEach((a) => links.set(decodeURIComponent(a.hash.slice(1)), a));
  const headings = [...links.keys()].map((id) => document.getElementById(id)).filter(Boolean);
  if (!headings.length) return;

  let current = null;
  const setCurrent = (id) => {
    if (id === current) return;
    current = id;
    links.forEach((a, key) => (key === id ? a.setAttribute("aria-current", "true") : a.removeAttribute("aria-current")));
  };

  const update = () => {
    const line = window.innerHeight / 3;
    let active = headings[0].id;
    for (const h of headings) {
      if (h.getBoundingClientRect().top < line) active = h.id;
      else break; // headings are in document order
    }
    setCurrent(active);
  };

  let queued = false;
  const schedule = () => {
    if (queued) return;
    queued = true;
    requestAnimationFrame(() => {
      queued = false;
      update();
    });
  };

  window.addEventListener("scroll", schedule, { passive: true });
  window.addEventListener("resize", schedule);
  update();
}
