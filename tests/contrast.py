"""WCAG AA contrast check for the text tokens in assets/css/tokens.css.

Checks text tokens (fg, muted, accent) against every surface they sit on:
page background, code background, and the lightest/darkest stop of the
featured-card glow. Prints failures; exit code = number of failures.
"""
import re, sys

css = open(sys.argv[1]).read()

def block(selector):
    m = re.search(re.escape(selector) + r"\s*\{(.*?)\n\}", css, re.S)
    return dict(re.findall(r"--fw-([\w-]+):\s*([^;]+);", m.group(1)))

def lum(h):
    c = [int(h[i:i + 2], 16) / 255 for i in (1, 3, 5)]
    c = [x / 12.92 if x <= 0.03928 else ((x + 0.055) / 1.055) ** 2.4 for x in c]
    return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]

def ratio(a, b):
    hi, lo = sorted([lum(a), lum(b)], reverse=True)
    return (hi + 0.05) / (lo + 0.05)

fails = 0
for name, sel in (("light", ":root {"), ("dark", '[data-theme="dark"] {')):
    t = block(sel.rstrip(" {"))
    surfaces = {"bg": t["bg"], "code-bg": t["code-bg"]}
    surfaces.update({f"feat-{i}": c for i, c in enumerate(re.findall(r"#[0-9a-fA-F]{6}", t["feat-bg"]))})
    for text in ("fg", "muted", "accent"):
        for sname, s in surfaces.items():
            r = ratio(t[text], s)
            if r < 4.5:
                fails += 1
                print(f"FAIL {name}: {text} {t[text]} on {sname} {s} = {r:.2f}")
sys.exit(fails)
