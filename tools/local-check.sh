#!/bin/sh
# The app part of check.yml on the Mac, faster than CI: content build, XcodeGen, the unit tests on an
# iPhone simulator, and the Watch build. Run from the repo root:
#
#   sh tools/local-check.sh            # everything
#   WATCH=0 sh tools/local-check.sh    # skip the Watch build
#   TESTS=0 sh tools/local-check.sh    # only compile (iPhone + Watch), no tests
#
# Needs Xcode, xcodegen and node (brew install xcodegen node). Prints only errors and the result.
set -eu
cd "$(dirname "$0")/.."
for tool in xcodegen node npm xcodebuild xcrun python3; do command -v $tool >/dev/null || { echo "Missing: $tool"; exit 1; }; done

OUT="$(mktemp -d)"
step() { printf '%s … ' "$1"; }
fail() { echo "failed"; grep -E "error:|Test Case .* failed|XCTAssert" "$1" | sort -u | head -60; echo "Full log: $1"; exit 1; }

step "Content"
(cd content && npm ci --silent && npm run build --silent) > "$OUT/content.log" 2>&1 || fail "$OUT/content.log"; echo ok
step "XcodeGen"
(cd app && xcodegen generate --spec project.yml --quiet) > "$OUT/xcodegen.log" 2>&1 || fail "$OUT/xcodegen.log"; echo ok

udid=$(xcrun simctl list devices available -j | python3 -c "
import sys, json
devs = [d for rt, ds in json.load(sys.stdin)['devices'].items() if 'iOS' in rt for d in ds if d['name'].startswith('iPhone')]
pref = [d for d in devs if d['name'] == 'iPhone 17'] or devs
print(pref[-1]['udid'] if pref else '')")
[ -n "$udid" ] || { echo "No iPhone simulator installed (Xcode → Settings → Components)"; exit 1; }

if [ "${TESTS:-1}" = "1" ]; then
  step "iPhone build + unit tests"
  # Same language, region and time zone as CI (a German Mac writes "18,5" and starts the week on Monday).
  (cd app && TEST_RUNNER_TZ=UTC xcodebuild test -project ATHLE.xcodeproj -scheme ATHLE -destination "id=$udid" \
    -testLanguage en -testRegion en_US -only-testing:ATHLETests CODE_SIGNING_ALLOWED=NO) > "$OUT/tests.log" 2>&1 || fail "$OUT/tests.log"
  echo "ok ($(grep -Eo 'Executed [0-9]+ tests' "$OUT/tests.log" | tail -1))"
else
  step "iPhone build"
  (cd app && xcodebuild build -project ATHLE.xcodeproj -scheme ATHLE -destination "id=$udid" \
    CODE_SIGNING_ALLOWED=NO) > "$OUT/build.log" 2>&1 || fail "$OUT/build.log"; echo ok
fi

if [ "${WATCH:-1}" = "1" ]; then
  step "Watch build"
  (cd app && xcodebuild build -project ATHLE.xcodeproj -scheme ATHLEWatch -configuration Debug \
    -destination 'generic/platform=watchOS Simulator' CODE_SIGNING_ALLOWED=NO) > "$OUT/watch.log" 2>&1 || fail "$OUT/watch.log"; echo ok
fi

echo "All green. (UI tests and the Linux checks still run in CI.)"
