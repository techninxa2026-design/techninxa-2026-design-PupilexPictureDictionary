import 'package:pupliex/core/progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Isolate both public widget fixtures and the private pack test from saved
/// preferences, without depending on a live Android preferences channel.
Future<ProgressStore> freshStudyProgress() {
  SharedPreferences.setMockInitialValues({});
  return ProgressStore.load();
}
