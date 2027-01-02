import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/v3/multilingual/course_lightning_clock.dart';
import 'package:pupliex/v3/multilingual/course_visual_question.dart';

import 'v3_course_visual_question_test.dart' show visualFixture, visualEngine;

void main() {
  test('Lightning uses exactly sixty seconds of eligible answer time and freezes while loading', () {
    final clock = CourseLightningClock();
    const second = Duration(seconds: 1);
    expect(clock.remaining(second * 5), const Duration(seconds: 60));
    clock.resume(second * 5);
    expect(clock.remaining(second * 15), const Duration(seconds: 50));
    clock.pause(second * 15);
    expect(clock.running, isFalse);
    expect(clock.remaining(second * 30), const Duration(seconds: 50));
    clock.resume(second * 30);
    expect(clock.remaining(second * 79), second);
    expect(clock.remaining(second * 80), Duration.zero);
    clock.pause(second * 80);
    clock.resume(second * 90);
    expect(clock.running, isFalse);
  });
  test('Lightning alternates valid reviewed modes without duplicate target identities', () {
    final planner = CourseVisualPlanner(visualEngine(visualFixture()), 'en-bn');
    final q = planner.lightningQuestions(
      progress: const [],
      now: 1000,
      seed: 1,
      maxQuestions: 5,
    );
    expect(q, hasLength(5));
    expect(q.map((item) => item.word.senseId).toSet(), hasLength(5));
    expect(
      q.map((item) => item.mode).toSet(),
      ReviewedVisualMode.values.toSet(),
    );
    expect(
      planner
          .lightningQuestions(
            progress: const [],
            now: 1000,
            seed: 1,
            saved: {'bank-finance'},
            maxQuestions: 5,
          )
          .single
          .word
          .senseId,
      'bank-finance',
    );
    expect(
      planner.lightningQuestions(
        progress: const [],
        now: 1000,
        seed: 1,
        dueOnly: true,
      ),
      isEmpty,
    );
  });
}
