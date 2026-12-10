# Phase 3 — Learning engine
The phase 2 branch remains the base. No copyrighted resource is uploaded.

- SessionBuilder generates distinct vocabulary questions. Fixed game modes stay fixed; adaptive review can fall back to another eligible mode.
- Picture-based graded questions require an explicit approvedPictures set. The source pack contains located but unverified hotspots; default approval is empty. Later visual QA must provide a reviewed manifest. Audio and eligible spelling questions remain available.
- SessionRun records first attempts and XP immediately, appends one retry per missed word, prevents repeat submissions, and awards the perfect-session bonus once. A timed UI may call finish(timed: true, timedSuccess: false) on expiry; incomplete attempts keep earned XP. No timer UI is included yet.
- Correct responses advance to 1/3/7/14/30-day review; incorrect responses drop a box and are due after ten minutes. A retry is corrective practice, not a second graded attempt.
- Daily challenge requests five due, two weak, three unseen; shortages are filled from eligible distinct entries. Unavailable audio or insufficient distractors can reduce the count.
- XP: ten per correct first attempt, five every third consecutive correct answer, twenty for a perfect session with at least five questions. Level = 1 + floor(sqrt(XP/100)). Streaks count goal-completed local calendar dates.
- Existing persisted XP and word IDs are retained; legacy goal days are inferred from historical XP and the current target when no goal-day history exists.
- Speaker serializes plugin calls and supports recovery from missing device voices; it does not guarantee that Android's voice is offline.

## Verification
From pupliex: flutter pub get; flutter analyze; flutter test test/phase3_engine_test.dart; flutter test.
This branch does not run the main-only push workflow; Flutter and Android execution have not been verified in the authoring environment. Phase 4 integrates question views, Phase 5 connects the session runner, Phase 7 supplies voice and memory games.
