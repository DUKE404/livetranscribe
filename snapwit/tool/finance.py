#!/usr/bin/env python3
"""Financial model. Every input is an assumption; edit and rerun:
   python3 tool/finance.py          (rewrites docs/FINANCE.md)
"""
import math, pathlib

FX = 3.60  # PLN per USD
FEE = 0.15  # Google Play service + billing fee on the first 1M USD a year
TIER_ECPM = {  # USD per 1000 impressions
    "interstitial": (8.0, 3.0, 1.0), "rewarded": (18.0, 7.0, 2.0), "banner": (0.80, 0.25, 0.08)}
S = {
    "pesymistyczny": dict(geo=(.10, .30, .60), market=.70, fill=.80, imp=dict(interstitial=.5, rewarded=.10, banner=1.5),
                          ret=(.18, .035, .008), conv=.0015, price=2.40),
    "bazowy": dict(geo=(.30, .35, .35), market=.85, fill=.90, imp=dict(interstitial=.9, rewarded=.20, banner=2.5),
                   ret=(.25, .07, .02), conv=.004, price=3.40),
    "optymistyczny": dict(geo=(.50, .30, .20), market=1.0, fill=.95, imp=dict(interstitial=1.4, rewarded=.40, banner=3.5),
                          ret=(.32, .12, .05), conv=.010, price=4.00),
}
DAU = (100, 1000, 5000, 10_000, 50_000, 100_000)


def active_days(ret):
    """Average active days per install over 180 days (log-log interpolation)."""
    pts = list(zip((1, 7, 30), ret))
    tot = 1.0
    for d in range(1, 181):
        (a, ra), (b, rb) = (pts[0], pts[1]) if d <= 7 else (pts[1], pts[2])
        k = math.log(rb / ra) / math.log(b / a)
        tot += ra * (d / a) ** k
    return tot


def infra(dau):
    """USD per month: free tiers of Firebase and static hosting, a domain (~1.25) and above ~50k DAU some headroom."""
    return 1.25 + (10 if dau >= 50_000 else 0)


def month(s, dau):
    ads = 0
    for f, n in s["imp"].items():
        ecpm = sum(g * e for g, e in zip(s["geo"], TIER_ECPM[f])) * s["market"]
        ads += dau * 30 * n * s["fill"] * ecpm / 1000
    installs = dau * 30 / active_days(s["ret"])
    iap = installs * s["conv"] * s["price"] * (1 - FEE)
    return dict(ads=ads, iap=iap, installs=installs, net=ads + iap - infra(dau), arpdau=(ads + iap) / dau / 30)


def dau_for(s, pln):
    lo, hi = 1, 10_000_000
    while hi - lo > 1:
        m = (lo + hi) // 2
        lo, hi = (lo, m) if month(s, m)["net"] * FX >= pln else (m, hi)
    return hi


n = lambda x: f"{x:,.0f}".replace(",", " ")
o = ["# Model finansowy", "",
     "**Wszystkie dane wejściowe to założenia, nie pomiary.** Aplikacja nie ma jeszcze użytkowników. Plik generuje `python3 tool/finance.py`; po miesiącu działania podmień założenia na dane z AdMob, Play Console i Firebase.", "",
     f"Kwoty przed podatkiem dochodowym. Kurs {FX:.2f} PLN/USD (założenie). Prowizja Google Play {FEE:.0%} od zakupów. Prowizja AdMob jest już odjęta w eCPM.", "",
     "## Założenia", "", "| | " + " | ".join(S) + " |", "|---|" + "---:|" * 3,
     "| Udział krajów Tier 1 / 2 / 3 | " + " | ".join(" / ".join(f"{g:.0%}" for g in s["geo"]) for s in S.values()) + " |",
     "| Korekta eCPM (nowa aplikacja, sezon) | " + " | ".join(f"×{s['market']:.2f}" for s in S.values()) + " |",
     "| Fill rate | " + " | ".join(f"{s['fill']:.0%}" for s in S.values()) + " |"]
for f, name in (("interstitial", "Pełnoekranowe"), ("rewarded", "Z nagrodą"), ("banner", "Banery")):
    o.append(f"| {name} na DAU dziennie | " + " | ".join(f"{s['imp'][f]:.1f}" for s in S.values()) + " |")
o += ["| Retencja D1 / D7 / D30 | " + " | ".join(" / ".join(f"{r:.1%}" for r in s["ret"]) for s in S.values()) + " |",
      "| Aktywne dni na instalację (180 dni) | " + " | ".join(f"{active_days(s['ret']):.1f}" for s in S.values()) + " |",
      "| Instalacje kończące się zakupem | " + " | ".join(f"{s['conv']:.2%}" for s in S.values()) + " |",
      "| Średnia cena zakupu bez VAT | " + " | ".join(f"{s['price']:.2f} USD" for s in S.values()) + " |", "",
      "eCPM przed korektą (USD, Tier 1 / 2 / 3): " + "; ".join(f"{k} {v[0]:.2f} / {v[1]:.2f} / {v[2]:.2f}" for k, v in TIER_ECPM.items()) + ". Poziom zgodny z dolną częścią widełek z blogów branżowych (źródła w `RESEARCH.md`).", ""]
for k, s in S.items():
    o += [f"## Scenariusz {k}", "", "| DAU | Potrzebne instalacje / mies. | Reklamy USD | Zakupy USD | Koszty USD | Wynik USD / mies. | Wynik PLN / mies. | ARPDAU USD |", "|---:|" * 1 + "---:|" * 7]
    for d in DAU:
        m = month(s, d)
        o.append(f"| {n(d)} | {n(m['installs'])} | {n(m['ads'])} | {n(m['iap'])} | {infra(d):.2f} | {n(m['net'])} | **{n(m['net'] * FX)}** | {m['arpdau']:.4f} |")
    o.append("")
o += ["## Ile DAU trzeba do celu", "", "| Cel | " + " | ".join(S) + " |", "|---|" + "---:|" * 3]
for g in (1000, 10_000):
    o.append(f"| {n(g)} PLN / mies. | " + " | ".join(f"{n(dau_for(s, g))} DAU ({n(month(s, dau_for(s, g))['installs'])} instalacji / mies.)" for s in S.values()) + " |")
o += ["", "## Wnioski", "",
      "- Koszty stałe są pomijalne. O wyniku decydują instalacje i retencja, nie infrastruktura.",
      "- Przy małym ruchu wynik jest wrażliwy na kraj użytkownika: ta sama reklama w Tier 1 daje około 8 razy tyle co w Tier 3.",
      "- Retencja działa podwójnie: podnosi DAU z tej samej liczby instalacji i liczbę reklam na instalację. Dlatego limity reklam są łagodne (min. 4 gry i 180 s).",
      "- Jednorazowe opłaty: konto Google Play 25 USD. Domena własna jest opcjonalna (ok. 15 USD rocznie, ujęta w kosztach).",
      "- Model nie zakłada płatnego pozyskiwania użytkowników. Przy tych przychodach na instalację kampanie płatne byłyby stratne w scenariuszu pesymistycznym i bazowym."]
pathlib.Path(__file__).parents[1].joinpath("docs/FINANCE.md").write_text("\n".join(o) + "\n")
print("\n".join(o[-14:-7])); [print(k, [round(month(s, d)["net"] * FX) for d in DAU], round(sum([month(s,1000)["ads"]+month(s,1000)["iap"]])/month(s,1000)["installs"],3)) for k, s in S.items()]
