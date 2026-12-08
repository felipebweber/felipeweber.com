// Highlights the TOC link of the section being read.
export function initToc() {
  const toc = document.querySelector("[data-fw-toc]");
  if (!toc || !("IntersectionObserver" in window)) return;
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

  const observer = new IntersectionObserver(
    () => {
      // The current section is the last heading above the top third of the screen.
      const line = window.innerHeight / 3;
      let active = headings[0].id;
      for (const h of headings) if (h.getBoundingClientRect().top < line) active = h.id;
      setCurrent(active);
    },
    { rootMargin: "0px 0px -60% 0px", threshold: [0, 1] }
  );
  headings.forEach((h) => observer.observe(h));
}
