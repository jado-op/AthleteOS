#!/bin/sh
# Compile and test the Foundation-only parts of the app (the V6 workout
# engine, reflection insights, Campus content) on Linux with Docker, without
# waiting for CI. Needs Docker and a built content/dist (cd content && npm run build).
#
#   tools/engine-harness.sh [dir]        # default dir: /tmp/aos-engine-harness
#
# The app's own files are linked, not copied; a few app-only pieces are
# stubbed (SwiftData's Dose, PainArea, EveningSignal, the knowledge quarantine).
set -eu
REPO=$(cd "$(dirname "$0")/.." && pwd)
SRC="$REPO/app/Shared/Sources"
TESTS="$REPO/app/ATHLETests/Sources"
H=${1:-/tmp/aos-engine-harness}
rm -rf "$H"
mkdir -p "$H/Sources/Engine" "$H/Tests/EngineTests"

# The engine sources: one list, shared with the developer portal (devportal/).
"$REPO/tools/engine-sources.sh" "$H/Sources/Engine" link

for t in WorkoutEngineTests TrainingRulesTests ReflectionInsightTests CampusLessonTests TodayPlanTests TwinAnalysisTests TellParserTests IntakeDraftTests MuscleTrainingTests SleepMathTests GymFocusTests ProgressionEngineTests WearableSignalsTests HealthInsightsTests WorkoutTaggingTests TwinWeekTests AthleteContextTests WorkoutVoiceTests PlanBecauseTests TrainingCalendarTests PlanRecordTests PlanChangesTests TwinKnowledgeTests PracticeRoutineTests HeartSignalsTests TwinPageTests LiveSetTests PushUpTests PushUpLoadTests WeekBalanceTests SportLanguageTests TwinEvidenceTests TwinChangesTests TwinReadingsTests HealthDuplicateTests TwinLookTests PushUpEditTests PushUpWatchTests FoodLogTests LocalizationTests ParentConsentTests PainReturnTests WeekReviewTests ReminderTimingTests DistanceUnitsTests TwinAgentTests GoogleHealthTests BodyScoresTests CampusGrowthTests CampusPackTests; do
  ln -s "$TESTS/$t.swift" "$H/Tests/EngineTests/$t.swift"
done

cat > "$H/Package.swift" <<'EOF'
// swift-tools-version:5.9
import PackageDescription
let package = Package(name: "Engine", targets: [
  .target(name: "Engine", path: "Sources/Engine", swiftSettings: [.unsafeFlags(["-strict-concurrency=complete"])]),
  .testTarget(name: "EngineTests", dependencies: ["Engine"], path: "Tests/EngineTests"),
])
EOF

docker run --rm -v "$H:/w" -v "$REPO:$REPO:ro" -e AOS_CONTENT_DIST="$REPO/content/dist" -w /w swift:6.0 swift test 2>&1 \
  | grep -E "error:|failed|Executed .* tests" | sort -u
