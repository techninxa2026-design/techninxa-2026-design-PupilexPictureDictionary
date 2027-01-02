import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/core/progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _key = 'pupilex.v1.state';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'Legacy v1 fixture restores and round-trips without data loss',
    () async {
      final fixture = File('test/fixtures/v3/legacy_progress_v1.json');
      final raw = fixture.readAsStringSync();
      final original = jsonDecode(raw) as Map<String, dynamic>;
      SharedPreferences.setMockInitialValues({_key: raw});
      final now = DateTime(2026, 12, 11, 12);
      final store = await ProgressStore.load(clock: () => now);
      expect(store.onboarded, isTrue);
      expect(store.name, 'Fixture learner');
      expect(store.avatar, '🦊');
      expect(store.dailyGoal, 60);
      expect(store.ttsRate, 0.24);
      expect(store.ttsPitch, 1.2);
      expect(store.themeMode.name, 'dark');
      expect(store.haptics, isFalse);
      expect(store.autoSpeak, isFalse);
      expect(store.soundEffects, isFalse);
      expect(store.xp, 410);
      expect(store.level, 3);
      expect(store.streak, 2);
      expect(store.bestStreak, 7);
      expect(store.sessions, 8);
      expect(store.perfectSessions, 2);
      expect(store.speakPass, 3);
      expect(store.memoryWins, 1);
      expect(store.lightningWins, 1);
      expect(store.badges, {'first_steps', 'on_fire'});
      expect(store.lastTopicId, 'fixture-topic');
      expect(store.boxOf('fixture-known'), 4);
      expect(store.isStarred('fixture-unmapped'), isTrue);
      expect(store.progressOf('fixture-unmapped')!.seen, 2);
      expect(store.saveError, isNull);

      // Trigger the real v1 writer without changing any business value.
      store.updateSettings(name: store.name);
      await store.flush();
      final prefs = await SharedPreferences.getInstance();
      final saved = jsonDecode(prefs.getString(_key)!) as Map<String, dynamic>;
      final savedStats = saved['stats'] as Map<String, dynamic>;
      // The additive activity migration is the only allowed shape change.
      // Assert exact known historical dates, then compare every old value.
      expect(savedStats.remove('activityDays'), ['2026-12-10', '2026-12-11']);
      expect(saved, original);
      expect(store.saveError, isNull);
      store.dispose();

      final restored = await ProgressStore.load(clock: () => now);
      final words = original['words'] as Map<String, dynamic>;
      final known = restored.progressOf('fixture-known')!.toJson();
      final unmapped = restored.progressOf('fixture-unmapped')!.toJson();
      expect(known, words['fixture-known']);
      expect(unmapped, words['fixture-unmapped']);
      expect(restored.xp, 410);
      expect(restored.activityDays, {'2026-12-10', '2026-12-11'});
      restored.dispose();
    },
  );

  test('Unsupported state is retained in the legacy recovery key', () async {
    const raw = '{"schemaVersion":999,"words":{"unknown":{}}}';
    SharedPreferences.setMockInitialValues({_key: raw});
    final store = await ProgressStore.load();
    final prefs = await SharedPreferences.getInstance();
    expect(store.saveError, isNotNull);
    expect(prefs.getString(_key), raw);
    expect(prefs.getString('$_key.recovery'), raw);
    store.dispose();
  });
}

