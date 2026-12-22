#!/usr/bin/env bash
# Builds the signed production bundle and APK.
#
#   tool/release.sh            store build; stops if any production value is missing
#   tool/release.sh --check    only reports what is missing
#   tool/release.sh --preview  signed build without AdMob/licence values, for own testing only
set -euo pipefail
cd "$(dirname "$0")/.."
mode="${1:-store}"
missing=()
need() { [ -n "$(python3 -c 'import json,sys; print(json.load(open("config/prod.json")).get(sys.argv[1],""))' "$1")" ] || missing+=("config/prod.json: $1"); }
for k in SITE_HOST SUPPORT_EMAIL PLAY_LICENSE_KEY ADMOB_APP_ID ADMOB_BANNER_ID ADMOB_INTERSTITIAL_ID ADMOB_REWARDED_ID; do need "$k"; done
[ -f android/key.properties ] || missing+=("android/key.properties (upload key, see DEPLOYMENT.md)")
[ -f android/app/google-services.json ] || [ -f android/app/src/prod/google-services.json ] || missing+=("android/app/google-services.json (Firebase)")
if grep -q 'ca-app-pub-3940256099942544' config/prod.json; then missing+=("config/prod.json contains Google's test ad ids"); fi

if [ ${#missing[@]} -gt 0 ]; then
  echo "Missing for a store build:"; printf '  - %s\n' "${missing[@]}"
  [ "$mode" = "--preview" ] || exit 1
  echo "Continuing: PREVIEW build. Do not upload it to a public track."
fi
[ "$mode" = "--check" ] && { echo "Everything is in place."; exit 0; }

flags=(--release --flavor prod --dart-define-from-file=config/prod.json --obfuscate --split-debug-info=build/symbols)
flutter build appbundle "${flags[@]}"
flutter build apk "${flags[@]}" --target-platform android-arm64,android-arm
ls -la build/app/outputs/bundle/prodRelease/*.aab build/app/outputs/flutter-apk/app-prod-release.apk
