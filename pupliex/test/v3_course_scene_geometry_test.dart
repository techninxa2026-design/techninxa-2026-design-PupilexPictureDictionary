import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/v3/data/models.dart';
import 'package:pupliex/v3/multilingual/course_scene.dart';
import 'package:pupliex/v3/pilot/pilot_catalog.dart';

Json region(String sense, int index, double left, double right) => {
  'senseId': sense,
  'label': sense,
  'accessibleLabelKey': 'label-$sense',
  'order': index,
  'overlapRule': 'reject',
  'polygon': [
    [left, .2],
    [right, .2],
    [right, .4],
    [left, .4],
  ],
};
PilotScene scene({double other = .5}) => PilotScene.fromJson({
  'sceneId': 'scene-fixture',
  'assetId': 'fixture-scene',
  'imageRevision': 1,
  'pageIndex': 1,
  'hotspots': [
    region('first', 0, .1, .3),
    region('second', 1, other, other + .2),
  ],
});

void main() {
  test('Scene uses exact normalized regions and 7% unique tolerance', () {
    final cue = scene();
    expect(
      gradeScenePoint(cue, 'first', const Offset(.2, .3)),
      Outcome.correct,
    );
    expect(
      gradeScenePoint(cue, 'first', const Offset(.55, .3)),
      Outcome.incorrect,
    );
    expect(
      gradeScenePoint(cue, 'first', const Offset(.35, .3)),
      Outcome.correct,
    );
    expect(
      gradeScenePoint(cue, 'first', const Offset(.38, .3)),
      Outcome.incorrect,
    );
    expect(
      gradeScenePoint(cue, 'first', const Offset(-.01, .3)),
      Outcome.ungraded,
    );
    expect(
      gradeScenePoint(cue, 'first', const Offset(double.nan, .3)),
      Outcome.ungraded,
    );
    expect(
      gradeScenePoint(cue, 'unknown', const Offset(.2, .3)),
      Outcome.ungraded,
    );
  });
  test('A different exact region beats tolerance; ambiguous near hits are ungraded', () {
    final cue = scene(other: .4);
    expect(
      gradeScenePoint(cue, 'first', const Offset(.41, .3)),
      Outcome.incorrect,
    );
    expect(
      gradeScenePoint(cue, 'first', const Offset(.35, .3)),
      Outcome.ungraded,
    );
    expect(
      gradeScenePoint(cue, 'second', const Offset(.35, .3)),
      Outcome.ungraded,
    );
  });
}
