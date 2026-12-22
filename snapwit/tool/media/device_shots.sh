#!/usr/bin/env bash
# Photographs the running device_main.dart on an emulator.
#   flutter run --release --flavor dev -t tool/media/device_main.dart ...   (or build + adb install)
#   tool/media/device_shots.sh OUT_DIR
set -euo pipefail
out="$1"; mkdir -p "$out"; tmp="$(mktemp -d)"
adb logcat -c
adb shell am force-stop app.snapwit.game.dev
adb shell am start -n app.snapwit.game.dev/app.snapwit.game.MainActivity >/dev/null
adb logcat -s flutter | while read -r line; do
  case "$line" in *"SHOT end"*) break ;; *"SHOT "*) ;; *) continue ;; esac
  n="${line##*SHOT }"; n="${n%$'\r'}"
  adb emu screenrecord screenshot "$tmp" >/dev/null
  mv "$tmp"/* "$out/$n.png"; echo "$n"
done
