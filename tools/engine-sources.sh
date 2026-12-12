#!/bin/sh
# Puts the app's Foundation-only engine sources (the V6 workout engine, gym
# planner, Campus, twin analysis...) into one Swift target directory, with the
# few app-only pieces stubbed. Used by tools/engine-harness.sh (links) and by
# the developer portal's server build (copies), so both compile exactly the
# same files.
#
#   tools/engine-sources.sh <target dir> [link|copy]
set -eu
REPO=${AOS_REPO:-$(cd "$(dirname "$0")/.." && pwd)}
SRC="$REPO/app/Shared/Sources"
DEST=$1
MODE=${2:-link}
mkdir -p "$DEST"
put() { if [ "$MODE" = copy ]; then cp "$1" "$2"; else ln -s "$1" "$2"; fi; }

for f in CatalogueModels ExerciseProfile SportDemands WorkoutEngine GymFocus DayChoice ConditioningEngine SessionBuilder PlanExplanation \
         PlanGenerator SeasonPhase TrainingExperience SeededGenerator Mindset ReflectionInsight TodayPlan \
         CampusContent CampusQuiz CampusLibrary CampusLessonsSupplements CampusLessonsDigital CampusLessonsPsychology \
         CampusLessonsTraining CampusLessonsAnatomy CampusLessonsNutrition CampusLessonsSleep CampusLessonsSelfCoaching CampusLessonsBody CampusGrowth CampusLessonsResearch CampusPack \
         AcademyModels TwinAnalysis Performances AcademyStore SupportResources UsageCounts TellParser TellSpelling TellLexicon TellModelReader CompetitionCoach MuscleTraining SleepMath GameTime ProgressionEngine WearableSignals HealthMetric HealthWidgetRegistry WorkoutTagging TwinWeek AthleteContext WorkoutVoice WeekBend TrainingCalendar PlanRecord PlanChanges TwinKnowledge PracticeRoutine HeartSignals TwinPage TwinAgent GoogleHealthModel TwinBand TwinChanges TwinReadings BodyScores LiveSet PushUps FoodLog Localization ContentLocalization WeekBalance SportLanguage ParentConsent PainReturn DistanceUnits ReminderTiming WeekReview WeekPlacement TaperCalculator TaperApplier KnowledgeSystem \
         Generated/Qualities Generated/Equipment Generated/AllSports Generated/AcademyContent Generated/Muscles Generated/TellLexiconBundled Generated/CampusPackContent; do
  put "$SRC/$f.swift" "$DEST/$(basename "$f").swift"
done
# App-only lines stripped.
grep -v "KnowledgeReleaseStore" "$SRC/CatalogueStore.swift" > "$DEST/CatalogueStore.swift"
awk '/^\/\/\/ Today.s workouts with today.s pain/{exit} {print}' "$SRC/PainFilter.swift" > "$DEST/PainFilter.swift"
{ echo "import Foundation"; awk '/^public enum LessonPicker/,/^}/' "$SRC/CampusToday.swift"; } > "$DEST/LessonPicker.swift"
{
  echo "import Foundation"
  awk '/^public enum PainArea/,/^}/' "$SRC/DailyLoop.swift"
  awk '/^public enum PainLevel/,/^}/' "$SRC/DailyLoop.swift"
  awk '/^public struct PainReport: Codable/,/^}/' "$SRC/DailyLoop.swift"
  awk '/^public struct EveningSignal/,/^}/' "$SRC/DailyLoop.swift"
  awk '/^public struct Dose: Codable/,/^}/' "$SRC/AthleteModels.swift"
} > "$DEST/Shims.swift"

