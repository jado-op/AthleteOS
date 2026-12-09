#!/bin/bash
# Record the app-videos flows on your own Mac (much faster than waiting for a GitHub Mac runner),
# then hand them over as a draft GitHub release (visible to the repo's collaborators only).
#
#   sh tools/record-videos.sh                 # every flow
#   FLOWS="Campus Reading" sh tools/record-videos.sh
#
# Same steps as .github/workflows/app-videos.yml. Needs Xcode, xcodegen, node and gh (logged in).
set -euo pipefail
cd "$(dirname "$0")/.."
[ "$(uname)" = Darwin ] || { echo "Run this on a Mac."; exit 1; }
for tool in xcodegen node npm gh xcodebuild; do command -v $tool >/dev/null || { echo "Missing: $tool"; exit 1; }; done
FLOWS="${FLOWS:-Home Workout Live CheckIn Twin Gym Calendar Coach Campus Reading}"

(cd content && npm ci --silent && npm run build --silent)
(cd app && BUILD_NUMBER=1 xcodegen generate --spec project.yml --quiet)   # an empty CFBundleVersion makes the simulator refuse to launch

UDID=$(xcrun simctl list devices available | grep -E "iPhone 1[0-9] Pro Max" | tail -1 | grep -oE '[0-9A-F]{8}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{4}-[0-9A-F]{12}' || true)
[ -n "$UDID" ] || { echo "No iPhone Pro Max simulator: Xcode → Settings → Components."; exit 1; }
echo "Simulator $UDID"

(cd app && xcodebuild build-for-testing -project ATHLE.xcodeproj -scheme ATHLE -destination "id=$UDID" \
  -derivedDataPath build CODE_SIGNING_ALLOWED=NO -quiet)

xcrun simctl boot "$UDID" 2>/dev/null || true
xcrun simctl bootstatus "$UDID" -b >/dev/null
open "$(xcode-select -p)/Applications/Simulator.app" --args -CurrentDeviceUDID "$UDID" || true
APP=$(find app/build/Build/Products -maxdepth 2 -name 'ATHLE.app' -path '*iphonesimulator*' | head -1)
TMPAPP=$(mktemp -d)/ATHLE.app
cp -R "$APP" "$TMPAPP"; rm -rf "$TMPAPP/PlugIns" "$TMPAPP/Watch"
xcrun simctl install "$UDID" "$TMPAPP"
xcrun simctl launch "$UDID" com.studentathlete.app -demoData >/dev/null || echo "(first launch failed; the tests launch the app themselves)"
sleep 20
xcrun simctl terminate "$UDID" com.studentathlete.app || true
DATA=$(xcrun simctl get_app_container "$UDID" com.studentathlete.app data)
mkdir -p "$DATA/Library/Application Support/packs"
cp content/dist/*.json "$DATA/Library/Application Support/packs/"
xcrun simctl status_bar "$UDID" override --time 9:41 --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3 || true
xcrun simctl ui "$UDID" appearance light

OUT=$(mktemp -d)/app-videos
mkdir -p "$OUT" /tmp/aos-video
for flow in $FLOWS; do
  name=$(echo "$flow" | tr '[:upper:]' '[:lower:]')
  echo "Recording $flow"
  xcrun simctl io "$UDID" recordVideo --codec h264 --force "$OUT/$name.mov" 2>/dev/null &
  REC=$!
  python3 -c 'import time; print(time.time())' > "$OUT/$name.recstart"
  sleep 1
  (cd app && TEST_RUNNER_AOS_VIDEO=1 xcodebuild test-without-building -project ATHLE.xcodeproj -scheme ATHLE \
    -destination "id=$UDID" -derivedDataPath build \
    -only-testing:ATHLEUITests/WebsiteVideoUITests/testVideo$flow CODE_SIGNING_ALLOWED=NO -quiet > "$OUT/$name.log" 2>&1) \
    || echo "  ($flow test reported a failure; the recording is kept)"
  sleep 1
  kill -INT $REC; wait $REC 2>/dev/null || true
  [ -f "/tmp/aos-video/$name.json" ] && cp "/tmp/aos-video/$name.json" "$OUT/$name.json"
done

TAG="videos-$(date +%Y%m%d-%H%M%S)"
(cd "$(dirname "$OUT")" && zip -qr app-videos.zip app-videos)
gh release create "$TAG" "$(dirname "$OUT")/app-videos.zip" --draft --title "$TAG" --notes "App recordings (tools/record-videos.sh)" >/dev/null
echo "Done: uploaded as draft release $TAG"
