#!/usr/bin/env python3
"""Synthesises every sound effect from scratch, so there is nothing to license."""
import math, pathlib, random, struct, subprocess, tempfile, wave
R = 44100
out = pathlib.Path(__file__).resolve().parent.parent/'assets/sfx'; out.mkdir(parents=True, exist_ok=True)
def tone(freqs, ms, decay, harm=(1, .35, .12), gain=.5, glide=1.0):
    n = int(R*ms/1000); s = [0.0]*n
    for start, f in freqs:
        o = int(R*start/1000); ph = 0.0
        for i in range(o, n):
            t = (i-o)/R
            ph += 2*math.pi*f*(glide**(t*10))/R
            env = min(1, t*400)*math.exp(-t*decay)
            s[i] += env*sum(h*math.sin(ph*(k+1)) for k, h in enumerate(harm))
    m = max(map(abs, s)) or 1
    fade = int(R*.008)
    return [x/m*gain*min(1, (n-i)/fade) for i, x in enumerate(s)]
def noise(ms, decay, gain):
    r = random.Random(4); return [r.uniform(-1, 1)*gain*math.exp(-i/R*decay) for i in range(int(R*ms/1000))]
def mix(a, b):
    n = max(len(a), len(b)); return [(a[i] if i < len(a) else 0)+(b[i] if i < len(b) else 0) for i in range(n)]
S = {
 'tap': tone([(0, 660)], 60, 60, gain=.3),
 'tick': mix(tone([(0, 1250)], 45, 90, gain=.25), noise(12, 400, .12)),
 'good': tone([(0, 659.3), (55, 987.8)], 260, 16, gain=.45),
 'bad': tone([(0, 185), (0, 174)], 260, 13, (1, .5, .3, .2), .5, .93),
 'go': mix(tone([(0, 880)], 130, 26, gain=.5), noise(18, 260, .25)),
 'beat': mix(tone([(0, 196)], 150, 26, (1, .4), .75, .8), noise(10, 500, .2)),
 'win': tone([(0, 523.3), (90, 659.3), (180, 784), (290, 1046.5)], 900, 6, gain=.5),
 'pad': tone([(0, 392)], 240, 14, (1, .25, .3, .05), .45),
}
for name, s in S.items():
    with tempfile.NamedTemporaryFile(suffix='.wav') as t:
        with wave.open(t.name, 'wb') as w:
            w.setnchannels(1); w.setsampwidth(2); w.setframerate(R)
            w.writeframes(b''.join(struct.pack('<h', int(max(-1, min(1, x))*32767)) for x in s))
        subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', t.name, '-c:a', 'libvorbis', '-q:a', '4', out/f'{name}.ogg'], check=True)
