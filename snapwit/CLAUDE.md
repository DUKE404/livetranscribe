# Snapwit: notes for whoever continues this

Android game in Flutter: 15 brain mini-games, offline, no backend. Lives in `snapwit/` of a repository that also holds an unrelated app (LiveTranscribe). Do not touch files outside `snapwit/` and `.github/workflows/snapwit.yml`.

Start with `PROJECT_STATUS.md` (what is done and what is next), then `DECISIONS.md` (why).

## Commands

```
flutter pub get
dart analyze lib tool test
flutter test                                    # logic, services, all 15 games played by a bot, layouts in 7 languages
flutter build apk --release --flavor dev --dart-define-from-file=config/dev.json   # test ads
tool/release.sh --check                         # what is missing for the store
python3 tool/gen_l10n.py && flutter gen-l10n    # after editing tool/strings.tsv
tool/make_videos.sh                             # 30 promo clips
python3 site/build.py                           # website into site/dist
```

## Map

- `lib/games/logic.dart`: round generators, pure and seeded. `engine.dart`: difficulty and score. `views_*.dart`: how each game looks and reacts.
- `lib/services/`: `ad_policy` (when), `ad_manager` (how), `billing`, `telemetry`, `remote_params`.
- `lib/app_state.dart`: `Services` (entitlements, rewards, consent), settings and progress notifiers.
- `lib/ui/`: `theme.dart` holds every color and text style. Screens in `ui/screens`.
- `tool/strings.tsv`: all texts in 7 languages, one row per string. Never edit the generated `lib/l10n`.

## Rules that are easy to break

1. **Seeds are a contract.** Any change to a generator, `Rng`, `RunEngine` ladder or `GameId` order changes what a challenge code means. Bump `kGeneratorVersion`; add new games only at the end of `GameId`.
2. A round must be generated from its seed and level only. No clock, no `Random()`.
3. Time measurements start at the frame that shows the signal, and taps count on touch-down.
4. Ads: every call goes through `AdManager`. No ad request before `canRequestAds`. Nothing full-screen during a game or in the first session.
5. Production builds never fall back to test ad ids, and dev builds never use real ones.
6. No invented rankings or percentiles, no claims about IQ, health or improving memory. This also covers store texts and videos.
7. No secrets in the repository: `key.properties`, keystores, service account keys and `google-services.json` stay out.
8. Never publish to a public track, post to social media or deploy without the owner's explicit approval.
9. Import `package:material_ui/material_ui.dart`; `package:flutter/material.dart` is deprecated in this Flutter version.
10. After changing dependencies, run a **release** build on a device. R8 removes things debug builds keep (see `android/app/proguard-rules.pro`).
