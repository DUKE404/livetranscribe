#!/usr/bin/env python3
"""Adds the recorded game sounds to clips rendered by video_test.dart."""
import array, json, pathlib, subprocess, sys

RATE = 44100
SFX = pathlib.Path(__file__).parents[2] / "assets/sfx"
cache = {}


def load(name, step):
    """Decoded sample, resampled to shift the pitch by [step] semitones."""
    if (name, step) not in cache:
        pcm = subprocess.run(["ffmpeg", "-loglevel", "error", "-i", SFX / f"{name}.ogg", "-ac", "1", "-ar", str(RATE),
                              "-f", "s16le", "-"], capture_output=True, check=True).stdout
        a = array.array("h", pcm)
        k = 2 ** (step / 12)
        cache[name, step] = [a[int(i * k)] for i in range(int(len(a) / k))]
    return cache[name, step]


for meta in map(pathlib.Path, sys.argv[1:]):
    m = json.loads(meta.read_text())
    mix = [0] * int(m["seconds"] * RATE)
    for at, name, step in m["events"]:
        o = int(at * RATE)
        for i, x in enumerate(load(name, step)):
            if o + i < len(mix):
                mix[o + i] += x
    pcm = array.array("h", (max(-32768, min(32767, int(x * .8))) for x in mix)).tobytes()
    base = meta.with_suffix("")
    silent = pathlib.Path(f"{base}.silent.mp4")
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", silent, "-f", "s16le", "-ar", str(RATE), "-ac", "1",
                    "-i", "-", "-c:v", "copy", "-c:a", "aac", "-b:a", "128k", "-shortest", "-movflags", "+faststart",
                    f"{base}.mp4"], input=pcm, check=True)
    silent.unlink()
    print(f"{base.name}.mp4  {m['seconds']:.0f} s  score {m['score']}  {m['code'] or ''}")
