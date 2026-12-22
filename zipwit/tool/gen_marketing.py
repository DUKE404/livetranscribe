#!/usr/bin/env python3
"""Refreshes the Shorts table in docs/MARKETING.md from marketing/scripts.json."""
import json, pathlib, re
R = pathlib.Path(__file__).parents[1]
en = dict(l.split("\t")[:2] for l in (R / "tool/strings.tsv").read_text().splitlines() if l)
rows = ["| # | Gra | Hak na ekranie | Opis pod filmem | Gra (s) |", "|---|---|---|---|---:|"]
for v in json.loads((R / "marketing/scripts.json").read_text()):
    g = v.get("game")
    name = en["g" + g[0].upper() + g[1:]] if g else {"impossible": "Impossible", "mix": "60-second mix"}[v["kind"]]
    rows.append(f"| {v['id'][:2]} | {name} | {v['hook']} | {v['caption']} | {v['seconds']} |")
f = R / "docs/MARKETING.md"
s = f.read_text().replace("{{SHORTS}}", "<!-- shorts -->\n<!-- /shorts -->")
f.write_text(re.sub(r"<!-- shorts -->.*<!-- /shorts -->", lambda _: "<!-- shorts -->\n" + "\n".join(rows) + "\n<!-- /shorts -->", s, flags=re.S))
