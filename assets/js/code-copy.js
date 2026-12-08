// Copy buttons on code blocks.

// Older browsers and locked-down webviews refuse the async clipboard API;
// fall back to a selection + execCommand there.
async function copyText(text) {
  try {
    await navigator.clipboard.writeText(text);
    return true;
  } catch {
    const ta = document.createElement("textarea");
    ta.value = text;
    ta.setAttribute("readonly", "");
    ta.style.cssText = "position:fixed;top:0;left:0;opacity:0";
    document.body.appendChild(ta);
    ta.select();
    let ok = false;
    try {
      ok = document.execCommand("copy");
    } catch {
      ok = false;
    }
    ta.remove();
    return ok;
  }
}

export function initCodeCopy() {
  document.addEventListener("click", async (e) => {
    const btn = e.target.closest("[data-fw-copy]");
    if (!btn) return;
    const code = btn.closest(".fw-code")?.querySelector("pre code");
    if (!code) return;
    if (!(await copyText(code.textContent.replace(/\n$/, "")))) return;
    const original = btn.dataset.label || btn.textContent;
    btn.dataset.label = original;
    btn.textContent = btn.dataset.copied;
    btn.classList.add("is-copied");
    clearTimeout(btn._fwTimer);
    btn._fwTimer = setTimeout(() => {
      btn.textContent = original;
      btn.classList.remove("is-copied");
    }, 1500);
  });
}
