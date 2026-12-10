# Phase 7 — Advanced games and personalization

Added FlashcardsScreen, MemoryMatchScreen, SpeakScreen, PracticeHubScreen, SearchScreen, ProgressScreen and SettingsScreen. The existing practice launch path also supports the three advanced games in every learnable topic. The shell exposes global search and settings.

Flashcards use a 350ms 3D flip, self-rated recall, one missed-word retry, and standard first-attempt rewards. If no approved picture or successfully requested audio cue was available before reveal, the card becomes ungraded self-study. Memory match requires exactly six distinct approved picture/word pairs, preloads images, counts moves/time and awards 10 XP once per matched pair; it is recognition practice, not a perfect recall session. Speak It requests on-device English speech recognition, uses normalized Levenshtein similarity >= 0.8, does not store recordings, and permits an ungraded skip on unavailable recognition. It measures recognized text similarity, not pronunciation quality. Android microphone permissions and recognition-service queries are scheduled for Phase 8; actual device support is unverified.

Progress includes a 14-day calendar, all 13 badge definitions, unit progress, weak vocabulary and a practice shortcut. Settings include name, avatar, daily goal, theme, speech rate/pitch, automatic speech, haptics and a confirmed reset that retains profile/preferences.

The optional local approval manifest remains required for graded visuals. No copyrighted assets were committed. Flutter compilation and physical-device tests have not been executed. Run flutter pub get, flutter analyze, flutter test test/phase7_advanced_test.dart, flutter test, flutter run from pupliex.
