#!/usr/bin/env bash
# One command, 30 vertical clips (1080x1920, sound) from marketing/scripts.json.
#   tool/make_videos.sh                  all of them, into marketing/out/
#   tool/make_videos.sh 01-snap-wait     only the named ones
#   JOBS=3 tool/make_videos.sh           parallel renderers (default 2)
set -euo pipefail
cd "$(dirname "$0")/.."
out=marketing/out; mkdir -p "$out"
if [ $# -gt 0 ]; then
  flutter test tool/media/video_test.dart --timeout none --dart-define=OUT="$out" --dart-define=ONLY="$(IFS=,; echo "$*")"
  python3 tool/media/mix_audio.py $(printf "$out/%s.json " "$@")
else
  jobs="${JOBS:-2}"; pids=()
  for i in $(seq 0 $((jobs - 1))); do
    flutter test tool/media/video_test.dart --timeout none --dart-define=OUT="$out" --dart-define=SHARD="$i/$jobs" & pids+=($!)
    sleep 5 # let the first one finish pub and asset work
  done
  for p in "${pids[@]}"; do wait "$p"; done
  python3 tool/media/mix_audio.py "$out"/*.json
fi
