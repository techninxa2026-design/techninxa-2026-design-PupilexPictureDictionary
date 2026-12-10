# Phase 5 — Session runner and results

The seven question views now connect to SessionScreen. The temporary foundation home exposes a Daily challenge entry; Phase 6 will supply the full navigation and topic-specific launchers. Timed mode is supported by SessionScreen(timed: true), but the dedicated Lightning launcher follows later.

First attempts immediately record mastery and XP. Wrong words retry once after the initial queue; retries grant no duplicate XP. Unavailable resources skip without penalty and cannot qualify as perfect. The 60-second timer continues during backgrounding and feedback. Timeout preserves attempted progress, not unanswered items. No XP is awarded by ResultScreen. Replays generate new question lists and new attempt keys. Leaving intentionally ends the current session; no partial queue restoration is implemented.

Results show first-attempt accuracy, corrected mistakes, skips, unanswered questions, XP, stars and new badge conditions. Confetti is played for perfect results with reduced-motion disabled. Stars: zero with no graded attempts, three when every planned word is correct, two for at least 70% accuracy otherwise, one for lower accuracy. A perfect bonus requires at least five planned questions.

Run from pupliex:
```sh
flutter pub get
flutter analyze
flutter test test/phase5_session_test.dart
flutter test
```

Tests cover ungraded skips, timed finish, summary math, replay, timeout and empty queue. Flutter execution and device testing remain unverified. Approved picture IDs remain empty by default. No original artwork or extracted vocabulary has been committed.
