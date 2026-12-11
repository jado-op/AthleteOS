#!/bin/bash
# Build and upload a TestFlight build from your own Mac (Apple silicon: ~5–10 min
# instead of ~50 on the GitHub runner).
#
# Needs, once:
#   - the newest Xcode, signed in under Xcode → Settings → Accounts with the team's
#     Apple ID (Admin or App Manager), so automatic signing can make profiles;
#   - brew install xcodegen node gh   (gh logged in: gh auth login)
#   - your team ID in ~/.config/athleteos/apple-team-id (never in this repo).
#
# CI signs manually with its own profiles (project.yml); here Xcode signs automatically
# with your account and re-signs for the App Store on export.
#
# Run from the repo root on an up-to-date master:  sh tools/local-testflight.sh
#
# Build number: the newest GitHub TestFlight run number + ".1" (e.g. 255.1). It sorts
# after that CI build and before the next one, so the two never collide and the phone
# still picks up tomorrow's CI build. A second local build the same day: LOCAL_N=2.
# A full number instead: BUILD=259 sh tools/local-testflight.sh — then the GitHub run with
# that number can't upload (App Store Connect wants a higher one); the run after it can.
set -euo pipefail

cd "$(dirname "$0")/.."
[ "$(uname)" = Darwin ] || { echo "Run this on a Mac."; exit 1; }
TEAM=$(cat "$HOME/.config/athleteos/apple-team-id" 2>/dev/null || true)
echo "$TEAM" | grep -qE '^[A-Z0-9]{10}$' || { echo "~/.config/athleteos/apple-team-id must hold the 10-character team ID (developer.apple.com → Account → Membership details), not an email."; exit 1; }
for tool in xcodegen node npm gh xcodebuild; do command -v $tool >/dev/null || { echo "Missing: $tool"; exit 1; }; done

git fetch -q origin master
[ "$(git rev-parse HEAD)" = "$(git rev-parse origin/master)" ] || echo "Note: HEAD is not origin/master — building what you have checked out."

LAST=$(gh run list --workflow testflight.yml -L 1 --json number --jq '.[0].number')
BUILD="${BUILD:-${LAST}.${LOCAL_N:-1}}"
echo "Build number $BUILD"
# Food logging is off by default; FOOD_LOGGING=1 builds with it (it always stays in the code; owner, 2026-12-11).
if [ "${FOOD_LOGGING:-0}" = "1" ]; then FOOD_FLAG=YES; echo "Food logging: on"; else FOOD_FLAG=NO; echo "Food logging: off"; fi

(cd content && npm ci --silent && npm run build --silent)
(cd app && xcodegen generate --spec project.yml --quiet)

OUT="$(mktemp -d)"
xcodebuild archive \
  -project app/ATHLE.xcodeproj -scheme ATHLE -configuration Release \
  -destination 'generic/platform=iOS' -archivePath "$OUT/ATHLE.xcarchive" \
  -allowProvisioningUpdates \
  DEVELOPMENT_TEAM="$TEAM" CURRENT_PROJECT_VERSION="$BUILD" FOOD_LOGGING_ENABLED="$FOOD_FLAG" \
  CODE_SIGN_STYLE=Automatic CODE_SIGN_IDENTITY="Apple Development" PROVISIONING_PROFILE_SPECIFIER= \
  > "$OUT/archive.log" 2>&1 || {
    grep -E "error:" "$OUT/archive.log" | sort -u | head -40
    echo "Archive failed — full log: $OUT/archive.log"; exit 65; }
echo "Archived."


cat > "$OUT/ExportOptions.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>method</key><string>app-store-connect</string>
  <key>teamID</key><string>$TEAM</string>
  <key>signingStyle</key><string>automatic</string>
  <key>destination</key><string>upload</string>
  <key>uploadSymbols</key><true/>
  <key>manageAppVersionAndBuildNumber</key><false/>
</dict></plist>
PLIST

xcodebuild -exportArchive -archivePath "$OUT/ATHLE.xcarchive" \
  -exportOptionsPlist "$OUT/ExportOptions.plist" -exportPath "$OUT/export" \
  -allowProvisioningUpdates
echo "Uploaded build $BUILD. Apple processes it for up to an hour before it shows in TestFlight."
