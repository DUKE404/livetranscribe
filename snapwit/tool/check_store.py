#!/usr/bin/env python3
"""Checks the store listing against Google Play's limits."""
import pathlib, struct, sys
R = pathlib.Path(__file__).parent.parent / "fastlane/metadata/android"
LIM = {"title.txt": 30, "short_description.txt": 80, "full_description.txt": 4000, "changelogs/default.txt": 500}
bad = []
for d in sorted(p for p in R.iterdir() if p.is_dir()):
    for f, n in LIM.items():
        t = (d / f).read_text().strip() if (d / f).exists() else ""
        if not 0 < len(t) <= n:
            bad.append(f"{d.name}/{f}: {len(t)} of {n} characters")
def size(p):
    return struct.unpack(">II", p.read_bytes()[16:24])
en = R / "en-US/images"
for n, want in (("icon.png", (512, 512)), ("featureGraphic.png", (1024, 500))):
    if not (en / n).exists() or size(en / n) != want:
        bad.append(f"{n}: missing or not {want}")
shots = sorted((en / "phoneScreenshots").glob("*.png"))
if len(shots) != 8:
    bad.append(f"phoneScreenshots: {len(shots)}, expected 8")
for p in shots:
    w, h = size(p)
    if min(w, h) < 1080 or max(w, h) > 2 * min(w, h):
        bad.append(f"{p.name}: {w}x{h}, needs 1080+ px and at most 2:1")
print("\n".join(bad) or "store listing ok")
sys.exit(bool(bad))
