import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pupliex/core/audio.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:pupliex/main.dart';
import 'package:pupliex/v3/multilingual/course_screen.dart';

class _SilentSpeaker extends Speaker {
  _SilentSpeaker(super.store);
  @override
  Future<void> stop() async {}
}

void main() {
  testWidgets('course-only first launch is usable without legacy corpus or trust bypass',(t) async {
    SharedPreferences.setMockInitialValues({});
    final store=await ProgressStore.load();
    await t.pumpWidget(CourseOnlyRoot(progress:store,speaker:_SilentSpeaker(store)));
    await t.pumpAndSettle();
    expect(find.byType(LanguageCoursesScreen),findsOneWidget);
    expect(find.text('Language courses'),findsOneWidget);
    const configuredBundle = String.fromEnvironment('PUPILEX_BUNDLED_COURSE_INDEX_SHA256') != '';
    if (configuredBundle) {
      expect(find.text('No reviewed language course is installed.'),findsNothing);
      expect(find.text('Retry'),findsOneWidget);
    } else {
      expect(find.text('No reviewed language course is installed.'),findsOneWidget);
    }
    expect(find.byKey(const ValueKey('import-signed-course-pack')),findsNothing);
    expect(find.text('This build has no trusted course signing key.'),findsOneWidget);
    expect(store.onboarded,isFalse);
    await t.pumpWidget(const SizedBox());
    await store.flush();
    store.dispose();
    expect(t.takeException(),isNull);
  });
}
