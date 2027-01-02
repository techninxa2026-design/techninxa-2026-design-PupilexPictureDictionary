import 'package:pupliex/core/progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Isolate both public widget fixtures and the private pack test from saved
/// preferences, without depending on a live Android preferences channel.
void resetStudyPreferences() {
  SharedPreferences.setMockInitialValues({});
}

Future<ProgressStore> freshStudyProgress() {
  resetStudyPreferences();
  return ProgressStore.load();
}
