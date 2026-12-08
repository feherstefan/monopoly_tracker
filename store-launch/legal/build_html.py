#!/usr/bin/env python3
"""Render the legal Markdown files to self-contained HTML pages in the passbook palette.

Handles only the Markdown used in these files: #/## headings (optional {#id}),
paragraphs, '- ' lists, **bold**, `code`, and bare www./http(s) links and
e-mail addresses. No external assets: fonts fall back to system faces.

    python3 legal/build_html.py
"""
import html
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent
PAGES = {
    "privacy-policy.md": ("en", "privacy-policy.html", "terms-of-service.html", "Terms of Use"),
    "privacy-policy.ro.md": ("ro", "privacy-policy.ro.html", "terms-of-service.ro.html", "Termeni de utilizare"),
    "terms-of-service.md": ("en", "terms-of-service.html", "privacy-policy.html", "Privacy Policy"),
    "terms-of-service.ro.md": ("ro", "terms-of-service.ro.html", "privacy-policy.ro.html", "Politica de confidențialitate"),
}
OTHER_LANG = {"en": ("Română", ".ro.html"), "ro": ("English", ".html")}

CSS = """
:root { --cover:#0F4D3A; --paper:#E4EEE6; --ink:#1A2420; --muted:#4A5A53; --violet:#5B3A8C; --red:#B3261E; --rule:#A9BFB2; }
* { box-sizing: border-box; }
html { background: var(--cover); }
body { margin: 0; font: 17px/1.6 -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif;
       color: var(--ink); -webkit-text-size-adjust: 100%; }
header { background: var(--cover); color: var(--paper); padding: 28px 20px 26px; }
header .wrap, main { max-width: 760px; margin: 0 auto; }
.brand { font: 600 13px/1 ui-monospace, "SF Mono", Menlo, Consolas, monospace; letter-spacing: .18em; opacity: .85; }
header nav { float: right; font-size: 14px; }
header a { color: var(--paper); }
main { background: var(--paper);
       background-image: repeating-linear-gradient(0deg, transparent 0 31px, rgba(15,77,58,.07) 31px 32px);
       padding: 36px 28px 48px; border-radius: 0 0 14px 14px; }
@media (min-width: 820px) { main { margin-bottom: 48px; } }
h1 { font-size: 34px; line-height: 1.15; margin: 0 0 18px; letter-spacing: -.01em; }
h2 { font-size: 19px; margin: 34px 0 8px; padding-bottom: 6px; border-bottom: 3px solid var(--cover); }
p, ul { margin: 0 0 14px; }
ul { padding-left: 22px; }
li { margin: 4px 0; }
code { font: 14px ui-monospace, "SF Mono", Menlo, Consolas, monospace; background: rgba(15,77,58,.08); padding: 1px 5px; border-radius: 4px; }
a { color: var(--cover); text-underline-offset: 2px; }
.meta { font-size: 15px; color: var(--muted); border-left: 4px solid var(--violet); padding: 4px 0 4px 14px; margin-bottom: 26px; }
.meta p { margin: 0; }
.stamp { display: inline-block; transform: rotate(-6deg); border: 3px solid var(--violet); color: var(--violet); border-radius: 5px;
         font: 800 13px/1 -apple-system, "Segoe UI", sans-serif; letter-spacing: .16em; padding: 6px 9px 5px 11px; margin: 6px 0 22px; }
footer { color: var(--paper); text-align: center; font-size: 13px; padding: 18px 20px 36px; opacity: .8; }
"""


def inline(s):
    s = html.escape(s, quote=False)
    s = re.sub(r"`([^`]+)`", r"<code>\1</code>", s)
    s = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", s)
    s = re.sub(r"(?<![\w/@.])([\w.+-]+@[\w-]+\.[\w.]+\w)", r'<a href="mailto:\1">\1</a>', s)
    s = re.sub(r"(?<![\w/\"])(www\.[\w.-]+\.\w+)", r'<a href="https://\1">\1</a>', s)
    return s


def convert(md):
    out, para, items, meta, title = [], [], [], [], ""
    in_meta = False

    def flush():
        nonlocal para, items
        if para:
            out.append("<p>" + " ".join(inline(x) for x in para) + "</p>")
            para = []
        if items:
            out.append("<ul>" + "".join(f"<li>{inline(i)}</li>" for i in items) + "</ul>")
            items = []

    for line in md.splitlines():
        if line.startswith("# "):
            title = line[2:].strip()
            out.append(f"<h1>{inline(title)}</h1>")
            in_meta = True
            continue
        if in_meta and line.startswith("**"):
            meta.append(f"<p>{inline(line.strip())}</p>")
            continue
        if in_meta and meta and not line.startswith("**"):
            out.append('<div class="meta">' + "".join(meta) + "</div>")
            in_meta = False
        if line.startswith("## "):
            flush()
            m = re.match(r"## (.+?)\s*(\{#([\w-]+)\})?$", line)
            hid = f' id="{m.group(3)}"' if m.group(3) else ""
            out.append(f"<h2{hid}>{inline(m.group(1))}</h2>")
        elif line.startswith("- "):
            if para:
                flush()
            items.append(line[2:])
        elif not line.strip():
            flush()
        else:
            if items:
                flush()
            para.append(line.strip())
    flush()
    return title, "\n".join(out)


def main():
    for src, (lang, dst, sibling, sibling_label) in PAGES.items():
        title, body = convert((HERE / src).read_text(encoding="utf-8"))
        other_label, other_suffix = OTHER_LANG[lang]
        base = dst.split(".")[0]
        other = base + other_suffix
        doc = f"""<!doctype html>
<html lang="{lang}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{html.escape(title)}</title>
<style>{CSS}</style>
</head>
<body>
<header><div class="wrap"><nav><a href="{other}">{other_label}</a> · <a href="{sibling}">{sibling_label}</a></nav><div class="brand">CARNET</div></div></header>
<main>
{body}
</main>
<footer>Carnet · Stefan Feher · <a href="mailto:stefanflorinf@gmail.com" style="color:inherit">stefanflorinf@gmail.com</a></footer>
</body>
</html>
"""
        (HERE / dst).write_text(doc, encoding="utf-8")
        print("wrote", dst)


if __name__ == "__main__":
    main()
