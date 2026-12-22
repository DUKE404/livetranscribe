#!/usr/bin/env python3
"""Builds the static site into site/dist.

  python3 site/build.py            draft: missing owner data shows as [brackets]
  python3 site/build.py --release  fails if anything a public site needs is missing

Game names, hints and code format come from the app's sources, so the site
cannot drift away from it. Only the standard library is needed.
"""
import datetime, html, json, pathlib, re, shutil, sys

HERE = pathlib.Path(__file__).parent
APP = HERE.parent
SRC, OUT = HERE / "src", HERE / "dist"
cfg = json.loads((HERE / "config.json").read_text())
release = "--release" in sys.argv

missing = [k for k in ("developerName", "contactEmail", "certFingerprints", "effectiveDate") if not cfg[k]]
if release and missing:
    sys.exit("site/config.json is missing: " + ", ".join(missing))

rows = [l.split("\t") for l in (APP / "tool/strings.tsv").read_text().splitlines() if l]
en = {r[0]: r[1] for r in rows[1:]}
cat = (APP / "lib/games/catalog.dart").read_text()
ids = re.findall(r"^  (\w+),$", cat.split("enum GameId {")[1].split("}")[0], re.M)
skill_of = dict(re.findall(r"GameId\.(\w+),\s*Skill\.(\w+)", cat))
version = re.search(r"kGeneratorVersion = (\d+)", (APP / "lib/core/rng.dart").read_text())[1]
up = lambda s: s[0].upper() + s[1:]
assert len(ids) == 15 and len(skill_of) == 15

COLORS = dict(speed="var(--orange)", memory="var(--blue)", focus="var(--green)", logic="var(--accent)", precision="var(--pink)")
games = "".join(
    f'<li style="--c:{c}"><h3>{en["s" + up(s)]}</h3><dl>'
    + "".join(f'<dt>{html.escape(en["g" + up(g)])}</dt><dd>{html.escape(en["h" + up(g)])}</dd>' for g in ids if skill_of[g] == s)
    + "</dl></li>"
    for s, c in COLORS.items()
)
play = f"https://play.google.com/store/apps/details?id={cfg['applicationId']}"
draft = lambda v, label: html.escape(v) if v else f"[{label}]"
mail = cfg["contactEmail"]
vals = {
    "games": games,
    "gameNames": json.dumps([en["g" + up(g)] for g in ids]),
    "generatorVersion": version,
    "cta": f'<a class="btn" href="{play}">Get it on Google Play</a>' if cfg["playLive"]
           else '<p class="muted">Coming to Google Play.</p>',
    "ctaText": f'<a href="{play}">Get Snapwit on Google Play</a>.' if cfg["playLive"] else "Snapwit is coming to Google Play.",
    "developer": draft(", ".join(x for x in (cfg["developerName"], cfg["postalAddress"]) if x), "developer name and address"),
    "contact": f'<a href="mailto:{html.escape(mail)}">{html.escape(mail)}</a>' if mail else "[contact email]",
    "effectiveDate": draft(cfg["effectiveDate"], "date"),
}
shots = sorted((HERE / "static/shots").glob("*.webp"))
alts = json.loads((HERE / "static/shots/alt.json").read_text()) if shots else {}
vals["shots"] = ('<div class="shots" tabindex="0" role="group" aria-label="Screenshots">' + "".join(
    f'<img src="/shots/{p.name}" alt="{html.escape(alts.get(p.stem, ""))}" width="540" height="960" loading="lazy">' for p in shots
) + "</div>") if shots else ""

MARK = '<svg viewBox="-15 2 138 104" aria-hidden="true"><path fill="#ffc533" d="M-13 52a50 50 0 0 1 100 0z"/><path class="b" d="M21 56a50 50 0 0 0 100 0z"/></svg>'
SHELL = """<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{title}</title>
<meta name="description" content="{desc}">
{extra}<meta property="og:title" content="{title}">
<meta property="og:description" content="{desc}">
<meta property="og:image" content="{site}/og.png">
<meta name="twitter:card" content="summary_large_image">
<meta name="theme-color" content="#ffc533">
<link rel="icon" href="/icon.svg" type="image/svg+xml">
<link rel="preload" href="/archivo.woff2" as="font" type="font/woff2" crossorigin>
<link rel="stylesheet" href="/style.css">
</head>
<body>
<header class="wrap"><a class="brand" href="/">{mark}Snapwit</a></header>
{body}
<footer class="wrap"><a href="/support">Help and contact</a><a href="/privacy">Privacy policy</a><a href="/terms">Terms of use</a></footer>
</body>
</html>
"""


def page(src, dst, path=None):
    body = (SRC / src).read_text()
    meta = dict(re.findall(r"<!-- (title|description): (.*?) -->", body))
    noindex = "<!-- noindex -->" in body
    body = re.sub(r"^<!-- .*? -->\n", "", body, flags=re.M)
    body = re.sub(r"\{\{(\w+)\}\}", lambda m: vals[m[1]], body)
    extra = '<meta name="robots" content="noindex">\n' if noindex else f'<link rel="canonical" href="{cfg["site"]}{path}">\n'
    f = OUT / dst
    f.parent.mkdir(parents=True, exist_ok=True)
    f.write_text(SHELL.format(title=html.escape(meta["title"]), desc=html.escape(meta["description"]),
                              extra=extra, site=cfg["site"], mark=MARK, body=body))


shutil.rmtree(OUT, ignore_errors=True)
OUT.mkdir()
if (HERE / "static").exists():
    shutil.copytree(HERE / "static", OUT, dirs_exist_ok=True)
    (OUT / "shots/alt.json").unlink(missing_ok=True)
shutil.copy(APP / "brand/icon-rounded.svg", OUT / "icon.svg")
shutil.copy(SRC / "style.css", OUT / "style.css")
page("index.html", "index.html", "/")
for n in ("privacy", "terms", "support"):
    page(f"{n}.html", f"{n}/index.html", f"/{n}")
page("challenge.html", "c/index.html")
page("404.html", "404.html")

if cfg["admobPublisherId"]:
    pub = cfg["admobPublisherId"].removeprefix("ca-app-")
    assert re.fullmatch(r"pub-\d{16}", pub), "admobPublisherId should look like pub-1234567890123456"
    (OUT / "app-ads.txt").write_text(f"google.com, {pub}, DIRECT, f08c47fec0942fa0\n")
if cfg["certFingerprints"]:
    (OUT / ".well-known").mkdir()
    (OUT / ".well-known/assetlinks.json").write_text(json.dumps([{
        "relation": ["delegate_permission/common.handle_all_urls"],
        "target": {"namespace": "android_app", "package_name": cfg["applicationId"],
                   "sha256_cert_fingerprints": cfg["certFingerprints"]},
    }], indent=2))
(OUT / "robots.txt").write_text(f"User-agent: *\nAllow: /\nSitemap: {cfg['site']}/sitemap.xml\n")
(OUT / "sitemap.xml").write_text(
    '<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">'
    + "".join(f"<url><loc>{cfg['site']}{p}</loc></url>" for p in ("/", "/privacy", "/terms", "/support")) + "</urlset>\n")

print(f"built {sum(1 for p in OUT.rglob('*') if p.is_file())} files in {OUT}")
if missing:
    print("DRAFT, not ready to publish. Missing in site/config.json:", ", ".join(missing))
