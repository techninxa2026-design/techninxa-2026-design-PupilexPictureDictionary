import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'mesh_world.dart';

/// Contextual study dioramas, not automatic visual-grading assets.
const housingPlaceIds = <String>{
  't023_01',
  't023_02',
  't023_03',
  't023_04',
  't023_05',
  't023_06',
  't023_07',
  't023_08',
  't023_09',
  't023_010',
  't023_011',
  't023_012',
  't023_013',
};
List<MeshFace> housingPlaceFaces(String id) => housingPlaceIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_scene(id).faces),
      )
    : const [];
String? housingPlaceNote(String id) => switch (id) {
  't023_09' => 'A student residence: shared rooms and study space.',
  't023_010' =>
    'One example of temporary housing with beds and shared facilities.',
  't023_011' =>
    'One residential care setting with accessible rooms and staff support.',
  't023_012' => 'A ranch raises livestock; ranches can also grow crops.',
  't023_013' => 'This example grows crops; farms can also raise animals.',
  _ => null,
};
const _grass = Color(0xff78a36b),
    _soil = Color(0xff9b7551),
    _stone = Color(0xffaebcc0),
    _ink = Color(0xff435563),
    _roof = Color(0xffa95749),
    _cream = Color(0xffeee2cb),
    _window = Color(0xff82b8cd),
    _white = Color(0xfff8f4eb),
    _wood = Color(0xffa77b50),
    _blue = Color(0xff6489a8),
    _teal = Color(0xff488d85);
void _ground(
  MeshBuilder b,
  String id, {
  Color color = _grass,
  double w = 3.2,
  double d = 2.6,
}) {
  b.box(-w / 2, -d / 2, 0, w, d, .09, _soil, id: id);
  b.box(-w / 2, -d / 2, .09, w, d, .035, color, id: id);
}

void _gable(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double w,
  double d,
  double h,
) {
  final a = V3(x, y, z),
      c = V3(x + w, y, z),
      e = V3(x, y + d, z),
      f = V3(x + w, y + d, z);
  final p = V3(x + w / 2, y, z + h), q = V3(x + w / 2, y + d, z + h);
  b.face([a, p, q, e], _roof, id: id);
  b.face([c, f, q, p], _roof, id: id);
  b.face([a, c, p], _cream, id: id);
  b.face([e, q, f], _cream, id: id);
}

void _house(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double s, {
  Color wall = _cream,
}) {
  b.box(x - .48 * s, y - .38 * s, z, .96 * s, .76 * s, .68 * s, wall, id: id);
  _gable(
    b,
    id,
    x - .53 * s,
    y - .42 * s,
    z + .68 * s,
    1.06 * s,
    .84 * s,
    .35 * s,
  );
  b.box(
    x - .12 * s,
    y + .382 * s,
    z,
    .24 * s,
    .025 * s,
    .43 * s,
    _teal,
    id: id,
  );
  for (final side in [-1.0, 1.0]) {
    b.box(
      x + side * .30 * s - .10 * s,
      y + .384 * s,
      z + .29 * s,
      .20 * s,
      .023 * s,
      .21 * s,
      _window,
      id: id,
    );
    b.box(
      x + side * .30 * s - .013 * s,
      y + .407 * s,
      z + .29 * s,
      .026 * s,
      .018 * s,
      .21 * s,
      _white,
      id: id,
    );
  }
}

void _block(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double w,
  double d,
  int floors, {
  Color wall = _cream,
}) {
  const z = .125;
  final h = floors * .32 + .13;
  b.box(x - w / 2, y - d / 2, z, w, d, h, wall, id: id);
  b.box(
    x - w / 2 - .035,
    y - d / 2 - .035,
    z + h,
    w + .07,
    d + .07,
    .07,
    _ink,
    id: id,
  );
  final columns = math.max(2, (w / .27).floor());
  for (var f = 0; f < floors; f++) {
    for (var i = 0; i < columns; i++) {
      final cell = w / columns;
      b.box(
        x - w / 2 + (i + .18) * cell,
        y + d / 2 + .005,
        z + .16 + f * .32,
        cell * .61,
        .025,
        .17,
        _window,
        id: id,
      );
    }
    for (var i = 0; i < 2; i++) {
      b.box(
        x + w / 2 + .005,
        y - d / 2 + .08 + i * d * .50,
        z + .16 + f * .32,
        .026,
        d * .25,
        .17,
        _window,
        id: id,
      );
    }
  }
  b.box(x - .12, y + d / 2 + .035, z, .24, .04, .29, _teal, id: id);
}

void _tree(MeshBuilder b, String id, double x, double y, {double s = 1}) {
  b.cylinder(x, y, .125, .045 * s, .39 * s, _wood, id: id, sides: 9);
  for (var i = 0; i < 3; i++) {
    b.cylinder(
      x,
      y,
      .34 * s + .125 + i * .14 * s,
      .24 * s - i * .045 * s,
      .27 * s,
      _grass,
      id: id,
      topRadius: .035 * s,
      sides: 12,
    );
  }
}

void _road(MeshBuilder b, String id, double x, double y, double w, double d) {
  b.box(x, y, .125, w, d, .014, _ink, id: id);
  if (w > d) {
    for (var i = 0; i < (w / .40).floor(); i++) {
      b.box(
        x + .12 + i * .40,
        y + d / 2 - .012,
        .14,
        .20,
        .024,
        .008,
        _white,
        id: id,
      );
    }
  } else {
    for (var i = 0; i < (d / .40).floor(); i++) {
      b.box(
        x + w / 2 - .012,
        y + .12 + i * .40,
        .14,
        .024,
        .20,
        .008,
        _white,
        id: id,
      );
    }
  }
}

void _bed(
  MeshBuilder b,
  String id,
  double x,
  double y, {
  Color blanket = _blue,
  double z = .125,
}) {
  b.box(x - .19, y - .35, z, .38, .70, .15, _wood, id: id);
  b.box(x - .18, y - .34, z + .15, .36, .68, .065, _white, id: id);
  b.box(x - .17, y - .11, z + .215, .34, .43, .035, blanket, id: id);
  b.box(x - .13, y - .30, z + .215, .26, .15, .055, _cream, id: id);
  b.box(x - .20, y - .37, z, .40, .055, .40, _wood, id: id);
}

void _table(MeshBuilder b, String id, double x, double y) {
  for (final dx in [-.15, .15])
    for (final dy in [-.12, .12]) {
      b.box(x + dx - .022, y + dy - .022, .125, .044, .044, .32, _wood, id: id);
    }
  b.box(x - .20, y - .16, .445, .40, .32, .05, _wood, id: id);
}

void _cutaway(MeshBuilder b, String id) {
  b.box(-1.42, -1.02, .125, 2.84, .10, .85, _cream, id: id);
  for (final x in [-1.42, 1.32]) {
    b.box(x, -1.02, .125, .10, 2.04, .55, _cream, id: id);
  }
}

void _fence(MeshBuilder b, String id, double x, double y, double w) {
  for (var i = 0; i <= 8; i++) {
    b.box(x + i * w / 8 - .025, y, .125, .05, .06, .44, _wood, id: id);
  }
  for (final z in [.23, .43]) {
    b.box(x, y, z, w, .05, .05, _cream, id: id);
  }
}

void _barn(MeshBuilder b, String id, double x, double y, double s) {
  b.box(
    x - .48 * s,
    y - .32 * s,
    .125,
    .96 * s,
    .64 * s,
    .67 * s,
    _roof,
    id: id,
  );
  _gable(
    b,
    id,
    x - .53 * s,
    y - .37 * s,
    .125 + .67 * s,
    1.06 * s,
    .74 * s,
    .37 * s,
  );
  b.box(
    x - .22 * s,
    y + .325 * s,
    .125,
    .44 * s,
    .03 * s,
    .49 * s,
    _wood,
    id: id,
  );
  b.box(
    x - .02 * s,
    y + .356 * s,
    .125,
    .04 * s,
    .02 * s,
    .49 * s,
    _cream,
    id: id,
  );
}

void _livestock(MeshBuilder b, String id, double x, double y) {
  // Original stylized cow silhouette with four legs, head, ears, horns and spots.
  b.box(x - .20, y - .10, .34, .40, .20, .23, _white, id: id);
  for (final dx in [-.15, .15])
    for (final dy in [-.065, .065]) {
      b.box(x + dx - .028, y + dy - .028, .13, .056, .056, .22, _ink, id: id);
    }
  b.box(x + .19, y - .065, .43, .14, .13, .16, _cream, id: id);
  b.box(x + .30, y - .075, .42, .09, .15, .075, _wood, id: id);
  for (final dy in [-.09, .09]) {
    b.box(x + .21, y + dy - .025, .55, .09, .05, .04, _ink, id: id);
    b.box(x + .26, y + dy - .013, .57, .035, .026, .07, _cream, id: id);
  }
  b.box(x - .14, y + .101, .40, .15, .012, .11, _ink, id: id);
  b.box(x - .24, y - .018, .38, .05, .035, .19, _ink, id: id);
}

MeshBuilder _scene(String id) {
  final b = MeshBuilder();
  _ground(b, id);
  switch (id) {
    case 't023_01':
      _road(b, id, -1.60, -.24, 3.2, .48);
      _road(b, id, -.24, -1.30, .48, 2.60);
      _block(b, id, -.98, -.75, .88, .76, 7, wall: _stone);
      _block(b, id, .91, -.76, .93, .76, 5, wall: _blue);
      _block(b, id, -.95, .77, .84, .75, 4);
      _block(b, id, .92, .77, .92, .75, 6, wall: _stone);
      break;
    case 't023_02':
      _road(b, id, -1.60, -.23, 3.20, .46);
      for (final x in [-1.05, 0.0, 1.05]) {
        _house(b, id, x, -.78, .125, .82);
        _house(b, id, x, .77, .125, .82, wall: _white);
      }
      _tree(b, id, -1.48, .44, s: .65);
      _tree(b, id, 1.48, -.43, s: .65);
      break;
    case 't023_03':
      _road(b, id, -1.60, -.22, 3.2, .44);
      _block(b, id, -.91, -.72, .86, .74, 2);
      _block(b, id, .06, -.72, .88, .74, 2, wall: _blue);
      _house(b, id, 1.04, -.72, .125, .80);
      _house(b, id, -1.02, .77, .125, .81);
      b.cylinder(.60, .77, .125, .43, .10, _stone, id: id, sides: 20);
      b.cylinder(.60, .77, .225, .32, .06, _window, id: id, sides: 20);
      b.cylinder(.60, .77, .285, .045, .31, _stone, id: id, sides: 12);
      _tree(b, id, 1.28, .83, s: .76);
      break;
    case 't023_04':
      _house(b, id, -1.02, -.65, .125, .76);
      b.box(-.40, -1.20, .125, 1.84, 2.40, .025, _soil, id: id);
      for (var i = 0; i < 6; i++) {
        b.box(-.31 + i * .28, -1.12, .15, .14, 2.25, .05, _grass, id: id);
      }
      _tree(b, id, -1.05, .70);
      _tree(b, id, -.66, .95, s: .68);
      break;
    case 't023_05':
      _block(b, id, 0, -.22, 1.75, 1.35, 5);
      for (var f = 1; f < 5; f++) {
        b.box(-.75, .47, .125 + f * .32, 1.50, .24, .055, _stone, id: id);
        b.box(-.75, .69, .18 + f * .32, 1.50, .025, .13, _ink, id: id);
      }
      _tree(b, id, 1.25, .65, s: .78);
      break;
    case 't023_06':
      _house(b, id, 0, -.15, .125, 1.85);
      b.box(-.20, .55, .125, .40, .72, .03, _stone, id: id);
      _tree(b, id, 1.27, .62, s: .72);
      break;
    case 't023_07':
      for (var i = 0; i < 3; i++) {
        final x = -.92 + i * .92;
        _house(b, id, x, -.35, .125, .96, wall: i == 1 ? _stone : _cream);
        b.box(
          x - .46,
          -.715,
          .79,
          .92,
          .73,
          .36,
          i == 1 ? _stone : _cream,
          id: id,
        );
        _gable(b, id, x - .46, -.715, 1.15, .92, .73, .24);
        b.box(x - .13, .018, .86, .26, .024, .19, _window, id: id);
      }
      for (var i = 0; i < 3; i++) {
        b.box(-1.08 + i * .92, .08, .125, .32, .95, .025, _stone, id: id);
      }
      break;
    case 't023_08':
      b.box(-1.25, -.53, .39, 2.50, 1.06, .77, _cream, id: id);
      b.box(-1.29, -.57, 1.16, 2.58, 1.14, .10, _stone, id: id);
      b.box(-1.11, .536, .39, .32, .025, .61, _teal, id: id);
      for (final x in [-.52, .45, .92]) {
        b.box(x - .16, .536, .78, .32, .025, .23, _window, id: id);
      }
      for (final x in [-.64, .66]) {
        b.box(x - .08, -.37, .125, .16, .74, .27, _stone, id: id);
        for (final y in [-.43, .43]) {
          b.cylinder(x, y, .13, .14, .18, _ink, id: id, sides: 14);
        }
      }
      b.box(-1.13, .54, .125, .42, .23, .12, _stone, id: id);
      b.box(-1.13, .54, .245, .42, .13, .12, _stone, id: id);
      b.face(
        [
          const V3(1.25, -.30, .34),
          const V3(1.25, .30, .34),
          const V3(1.57, 0, .34),
        ],
        _ink,
        id: id,
      );
      break;
    case 't023_09':
      _cutaway(b, id);
      for (final x in [-.87, .87]) {
        _bed(b, id, x, -.55);
        _bed(b, id, x, -.55, z: .76, blanket: _teal);
        for (final dx in [-.19, .19])
          for (final y in [-.90, -.20]) {
            {
              b.box(
                x + dx - .022,
                y - .022,
                .125,
                .044,
                .044,
                .98,
                _wood,
                id: id,
              );
            }
          }
        for (var i = 0; i < 4; i++) {
          b.box(x + .21, -.62, .24 + i * .15, .18, .035, .03, _wood, id: id);
        }
        _table(b, id, x, .54);
        b.box(x - .12, .42, .495, .24, .19, .025, _blue, id: id);
      }
      break;
    case 't023_010':
      _cutaway(b, id);
      for (final x in [-.91, 0.0, .91]) {
        _bed(b, id, x, -.53, blanket: _teal);
      }
      _table(b, id, 0, .51);
      for (final x in [-.30, .30]) {
        b.box(x - .10, .72, .125, .20, .20, .25, _stone, id: id);
      }
      b.box(-1.13, .38, .125, .40, .60, .65, _wood, id: id);
      for (var i = 0; i < 3; i++) {
        b.box(-1.12, .99, .23 + i * .16, .38, .025, .028, _cream, id: id);
      }
      break;
    case 't023_011':
      _cutaway(b, id);
      _bed(b, id, -.69, -.40, blanket: _teal, z: .27);
      for (final x in [-.88, -.50]) {
        b.box(x - .025, -.66, .48, .05, .53, .13, _stone, id: id);
      }
      _table(b, id, -.12, -.49);
      b.box(.39, -.68, .125, .52, .63, .47, _blue, id: id);
      b.box(.39, -.69, .595, .52, .10, .43, _blue, id: id);
      for (final x in [.39, .86]) {
        b.box(x, -.55, .59, .05, .43, .10, _stone, id: id);
      }
      b.box(-1.12, .48, .125, 2.24, .44, .04, _stone, id: id);
      for (final x in [-1.10, 1.10]) {
        b.box(x - .022, .39, .125, .044, .044, .48, _wood, id: id);
      }
      b.box(-1.10, .39, .605, 2.20, .044, .044, _wood, id: id);
      break;
    case 't023_012':
      _barn(b, id, -.97, -.78, .91);
      _fence(b, id, -1.46, .93, 2.92);
      _fence(b, id, -.10, -.48, 1.56);
      for (final x in [-.78, .0, .77]) {
        _livestock(b, id, x, .39);
      }
      _tree(b, id, 1.22, -.78, s: .78);
      break;
    case 't023_013':
      _barn(b, id, -.99, -.78, .82);
      b.cylinder(-.27, -.78, .125, .25, .97, _stone, id: id, sides: 18);
      b.cylinder(
        -.27,
        -.78,
        1.095,
        .25,
        .24,
        _roof,
        id: id,
        topRadius: .02,
        sides: 18,
      );
      for (var i = 0; i < 5; i++) {
        final x = -1.25 + i * .53;
        b.box(x, .04, .125, .37, 1.13, .045, _soil, id: id);
        for (var j = 0; j < 4; j++) {
          b.cylinder(
            x + .18,
            .18 + j * .27,
            .17,
            .025,
            .22,
            _grass,
            id: id,
            sides: 8,
          );
          b.cylinder(
            x + .18,
            .18 + j * .27,
            .26,
            .09,
            .13,
            _grass,
            id: id,
            topRadius: .015,
            sides: 8,
          );
        }
      }
      break;
  }
  return b;
}

/// Apartment vocabulary: original study-only objects and contextual dioramas.
const apartmentMeshIds = <String>{
  't025_01',
  't025_02',
  't025_03',
  't025_04',
  't025_05',
  't025_06',
  't025_07',
  't025_09',
  't025_010',
  't025_011',
  't025_012',
  't025_013',
  't025_014',
  't025_015',
  't025_116',
  't025_117',
  't025_118',
  't025_119',
  't025_120',
  't025_121',
  't025_122',
  't025_123',
  't025_124',
  't025_125',
  't025_126',
  't025_127',
  't025_128',
  't025_129',
  't025_130',
  't025_131',
  't025_132',
  't025_133',
  't025_134',
  't025_135',
  't025_136',
};
List<MeshFace> apartmentMeshFaces(String id) => apartmentMeshIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_apartmentScene(id).faces),
      )
    : const [];
String? apartmentStudyNote(String id) => switch (id) {
  't025_01' || 't025_02' || 't025_03' || 't025_04' => 'The gold band marks the selected floor; this example uses US floor numbering.',
  't025_010' => 'A building entrance attendant is shown beside the lobby door.',
  't025_012' =>
    'The building manager is shown at a desk with maintenance records.',
  't025_122' => 'Two residents greet each other at adjacent apartment doors.',
  't025_132' =>
    'The owner is shown providing a key and rental agreement to a resident.',
  't025_133' =>
    'The resident is shown receiving a key beside their moving boxes.',
  't025_126' => 'A stairway is the passage containing stairs and landings.',
  't025_135' => 'The steps themselves are the stairs.',
  _ => null,
};
const _accent = Color(0xffd5a64c), _apSkin = Color(0xffba8969);
void _apFloor(MeshBuilder b, String id, int target) {
  _ground(b, id, color: _stone, w: 2.3, d: 1.9);
  _block(b, id, 0, -.13, 1.64, 1.20, 4);
  for (var i = 0; i < 4; i++) {
    final z = .125 + i * .32;
    b.box(
      -.88,
      .48,
      z,
      1.76,
      .12,
      .065,
      i == target ? _accent : _stone,
      id: id,
    );
    if (i == target) {
      b.box(-.87, .60, z + .04, .07, .05, .27, _accent, id: id);
      b.box(.80, .60, z + .04, .07, .05, .27, _accent, id: id);
      b.box(-.87, .60, z + .31, 1.74, .05, .04, _accent, id: id);
    }
  }
}

void _apDoor(
  MeshBuilder b,
  String id,
  double x,
  double y, {
  double w = .82,
  Color panel = _teal,
}) {
  b.box(x - w / 2 - .07, y - .05, .125, w + .14, .14, 1.70, _cream, id: id);
  b.box(x - w / 2, y + .10, .16, w, .07, 1.61, panel, id: id);
  b.box(x + w * .32 - .035, y + .18, .91, .07, .09, .07, _accent, id: id);
}

void _apPerson(
  MeshBuilder b,
  String id,
  double x,
  double y, {
  Color shirt = _blue,
  double s = 1,
}) {
  b.cylinder(
    x,
    y,
    .125 + .63 * s,
    .18 * s,
    .52 * s,
    shirt,
    id: id,
    sides: 12,
    topRadius: .22 * s,
  );
  b.cylinder(
    x,
    y,
    .125 + 1.17 * s,
    .15 * s,
    .29 * s,
    _apSkin,
    id: id,
    sides: 16,
  );
  b.cylinder(
    x,
    y,
    .125 + 1.42 * s,
    .16 * s,
    .09 * s,
    _ink,
    id: id,
    sides: 14,
    topRadius: .12 * s,
  );
  for (final side in [-1.0, 1.0]) {
    b.box(
      x + side * .10 * s - .06 * s,
      y - .065 * s,
      .125,
      .12 * s,
      .13 * s,
      .64 * s,
      _ink,
      id: id,
    );
    b.box(
      x + side * .10 * s - .075 * s,
      y - .06 * s,
      .125,
      .15 * s,
      .23 * s,
      .09 * s,
      _ink,
      id: id,
    );
    b.box(
      x + side * .24 * s - .048 * s,
      y - .04 * s,
      .125 + .79 * s,
      .096 * s,
      .12 * s,
      .37 * s,
      shirt,
      id: id,
    );
    b.box(
      x + side * .24 * s - .04 * s,
      y + .04 * s,
      .125 + .73 * s,
      .08 * s,
      .09 * s,
      .14 * s,
      _apSkin,
      id: id,
    );
  }
}

void _apRail(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double width,
) {
  for (var i = 0; i <= 8; i++) {
    b.box(x + i * width / 8 - .018, y, z, .036, .04, .42, _ink, id: id);
  }
  b.box(x - .025, y - .02, z + .40, width + .05, .08, .055, _ink, id: id);
}

void _apSteps(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  int n = 7,
  double w = .9,
  double run = .18,
  double rise = .15,
}) {
  for (var i = 0; i < n; i++) {
    b.box(x, y + i * run, z, w, run + .01, (i + 1) * rise, _stone, id: id);
    b.box(
      x,
      y + i * run,
      z + (i + 1) * rise,
      w,
      run + .025,
      .025,
      _cream,
      id: id,
    );
  }
}

void _apRing(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double outer,
  double inner,
  Color color,
) {
  for (var i = 0; i < 24; i++) {
    final a = i * math.pi / 12, c = (i + 1) * math.pi / 12;
    V3 p(double a, double radius) =>
        V3(x + radius * math.cos(a), y + radius * math.sin(a), z);
    b.face([p(a, outer), p(c, outer), p(c, inner), p(a, inner)], color, id: id);
  }
}

void _apVent(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double w,
  double h,
) {
  b.box(x, y, z, w, .24, h, _white, id: id);
  b.box(x + .04, y + .245, z + .04, w - .08, .025, h - .08, _ink, id: id);
  for (var i = 1; i <= 6; i++) {
    b.box(x + .06, y + .27, z + h * i / 7, w - .12, .035, .024, _stone, id: id);
  }
}

void _apPaper(MeshBuilder b, String id, double x, double y, double z) {
  b.box(x - .24, y - .16, z, .48, .32, .025, _white, id: id);
  for (var i = 0; i < 4; i++) {
    b.box(
      x - .19,
      y - .10 + i * .055,
      z + .025,
      .31,
      .016,
      .008,
      _blue,
      id: id,
    );
  }
}

void _apKey(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double scale,
) {
  _apRing(b, id, x, y, z, .19 * scale, .10 * scale, _accent);
  b.box(
    x + .16 * scale,
    y - .045 * scale,
    z,
    .48 * scale,
    .09 * scale,
    .045 * scale,
    _accent,
    id: id,
  );
  for (var i = 0; i < 3; i++) {
    b.box(
      x + (.36 + i * .09) * scale,
      y - .12 * scale,
      z,
      .06 * scale,
      .10 * scale,
      .045 * scale,
      _accent,
      id: id,
    );
  }
}

MeshBuilder _apartmentScene(String id) {
  final b = MeshBuilder();
  switch (id) {
    case 't025_01':
      _apFloor(b, id, 0);
      break;
    case 't025_02':
      _apFloor(b, id, 1);
      break;
    case 't025_03':
      _apFloor(b, id, 2);
      break;
    case 't025_04':
      _apFloor(b, id, 3);
      break;
    case 't025_05':
      _ground(b, id, color: _stone);
      _block(b, id, 0, 0, 2.3, 1.8, 3);
      b.box(-1.12, -.86, 1.32, 2.24, 1.72, .045, _grass, id: id);
      for (final x in [-.79, .79])
        for (final y in [-.50, .50]) {
          b.box(x - .23, y - .16, 1.365, .46, .32, .13, _wood, id: id);
          for (var j = 0; j < 3; j++) {
            b.cylinder(
              x - .15 + j * .15,
              y,
              1.50,
              .08,
              .23,
              _grass,
              id: id,
              sides: 10,
              topRadius: .025,
            );
          }
        }
      _apRail(b, id, -1.15, .91, 1.32, 2.30);
      b.box(-.32, -.60, 1.365, .64, 1.20, .035, _stone, id: id);
      break;
    case 't025_06':
      _ground(b, id, color: _cream);
      for (final x in [-1.1, -.25])
        for (final s in [-1.0, 1.0]) {
          b.box(x - .035, s * .40, .125, .07, .07, 1.34, _blue, id: id);
        }
      b.box(-1.15, -.44, 1.45, .95, .88, .08, _blue, id: id);
      for (final y in [-.16, .16]) {
        b.box(-.76, y - .012, .69, .025, .025, .76, _ink, id: id);
      }
      b.box(-.95, -.18, .65, .38, .36, .06, _wood, id: id);
      _apSteps(b, id, .30, -.75, .125, n: 5, w: .50, run: .12, rise: .15);
      b.box(.30, -.15, .90, .50, .34, .06, _accent, id: id);
      b.face(
        [
          const V3(.30, .19, .96),
          const V3(.80, .19, .96),
          const V3(.80, 1.0, .16),
          const V3(.30, 1.0, .16),
        ],
        _accent,
        id: id,
      );
      break;
    case 't025_07':
      _ground(b, id, color: _stone);
      _block(b, id, -.35, -.22, 1.36, 1.08, 4);
      for (var f = 0; f < 4; f++) {
        final z = .18 + f * .32;
        b.box(.38, -.59, z, .68, .42, .04, _ink, id: id);
        _apRail(b, id, .38, -.15, z, .68);
        if (f < 3) {
          _apSteps(b, id, .50, -.62, z, n: 4, w: .30, run: .11, rise: .08);
        }
      }
      break;
    case 't025_09':
      _ground(b, id, color: _stone);
      _apDoor(b, id, -.53, -.46);
      b.box(.25, -.43, 1.08, .47, .13, .62, _white, id: id);
      for (var i = 0; i < 3; i++)
        for (var j = 0; j < 3; j++) {
          {
            b.box(
              .31 + i * .12,
              -.285,
              1.17 + j * .12,
              .065,
              .025,
              .065,
              _ink,
              id: id,
            );
          }
        }
      b.box(.33, -.28, 1.55, .30, .025, .075, _window, id: id);
      b.box(-.15, -.44, 1.94, .38, .25, .16, _ink, id: id);
      b.cylinder(.04, -.23, 1.96, .065, .15, _window, id: id, sides: 16);
      break;
    case 't025_010':
      _ground(b, id, color: _stone);
      _apDoor(b, id, .51, -.47, w: 1);
      _apPerson(b, id, -.60, .10, shirt: _ink);
      b.box(-.79, .03, 1.65, .38, .23, .07, _ink, id: id);
      b.box(-.72, .14, 1.12, .08, .026, .10, _accent, id: id);
      break;
    case 't025_011':
      _ground(b, id, color: _stone);
      _block(b, id, -.40, -.37, 1.48, .86, 3);
      b.box(.65, .38, .125, .07, .07, 1.13, _wood, id: id);
      b.box(.30, .36, .86, .75, .09, .48, _white, id: id);
      // Study-only signage: simple open-room pictogram, no fabricated address.
      b.box(.37, .46, 1.00, .22, .025, .22, _teal, id: id);
      b.box(.45, .49, 1.00, .12, .025, .18, _cream, id: id);
      for (var i = 0; i < 3; i++) {
        b.box(.65, .46, 1.03 + i * .075, .29, .025, .035, _ink, id: id);
      }
      break;
    case 't025_012':
      _ground(b, id, color: _stone);
      _apPerson(b, id, 0, -.45, shirt: _teal);
      _table(b, id, 0, .40);
      _apPaper(b, id, 0, .40, .50);
      b.box(.63, -.82, .125, .61, .40, 1.10, _wood, id: id);
      for (var i = 0; i < 3; i++) {
        b.box(.70, -.40, .25 + i * .28, .45, .035, .21, _cream, id: id);
      }
      break;
    case 't025_013':
      _ground(b, id, color: _stone);
      _apRail(b, id, -1.2, 0, .125, 2.4);
      for (var i = 0; i < 13; i++) {
        b.box(-1.20 + i * .20, 0, .125, .045, .055, 1.39, _ink, id: id);
      }
      b.box(-1.25, -.035, 1.49, 2.50, .12, .075, _ink, id: id);
      b.box(-.06, .06, .90, .12, .075, .14, _accent, id: id);
      break;
    case 't025_014':
      b.box(-.70, -.38, .125, 1.40, .76, 1.55, _stone, id: id);
      for (final x in [-.65, .05]) {
        b.box(x, .39, .19, .60, .05, 1.40, _blue, id: id);
        for (var i = 0; i < 4; i++) {
          b.box(x + .12, .45, 1.26 + i * .055, .36, .025, .021, _ink, id: id);
        }
        b.box(x + .46, .45, .83, .075, .05, .15, _accent, id: id);
      }
      break;
    case 't025_015':
      _ground(b, id, color: _stone);
      b.box(-1.40, -.95, .125, 2.8, 1.90, .025, _ink, id: id);
      for (final x in [-.78, .78]) {
        b.box(x, -.87, .15, .06, 1.74, .015, _white, id: id);
      }
      b.box(-.78, -.87, .15, 1.62, .06, .015, _white, id: id);
      b.box(-.42, -.64, .25, .84, 1.26, .28, _teal, id: id);
      b.box(-.34, -.29, .53, .68, .59, .29, _window, id: id);
      for (final x in [-.46, .46])
        for (final y in [-.41, .40]) {
          {
            b.box(x - .075, y - .14, .16, .15, .28, .28, _ink, id: id);
          }
        }
      break;
    case 't025_116':
      _ground(b, id, color: _cream);
      b.box(-1.29, -.90, .125, 2.58, 1.80, .12, _stone, id: id);
      b.box(-1.08, -.68, .25, 2.16, 1.36, .045, _window, id: id);
      for (final x in [-.96, .96]) {
        b.box(x - .018, -.63, .296, .036, 1.26, .012, _white, id: id);
      }
      for (final x in [.64, .88]) {
        b.box(x, -.77, .29, .045, .045, .50, _ink, id: id);
      }
      for (var i = 0; i < 3; i++) {
        b.box(.64, -.77, .34 + i * .17, .28, .05, .035, _ink, id: id);
      }
      break;
    case 't025_117':
      _ground(b, id, color: _stone);
      _block(b, id, 0, -.36, 1.82, 1.13, 3);
      b.box(-.77, .22, .82, 1.54, .68, .075, _stone, id: id);
      _apRail(b, id, -.77, .86, .895, 1.54);
      for (final x in [-.77, .73]) {
        b.box(x, .27, .895, .045, .58, .44, _ink, id: id);
      }
      b.cylinder(.54, .48, .895, .13, .20, _wood, id: id, sides: 14);
      b.cylinder(
        .54,
        .48,
        1.095,
        .17,
        .26,
        _grass,
        id: id,
        sides: 12,
        topRadius: .025,
      );
      break;
    case 't025_118':
      _ground(b, id, color: _stone);
      _block(b, id, -1.10, -.20, .65, 1.85, 3);
      _block(b, id, 1.10, -.20, .65, 1.85, 3);
      _block(b, id, 0, -.91, 1.52, .44, 2);
      b.box(-.66, -.52, .125, 1.32, 1.64, .045, _grass, id: id);
      b.cylinder(0, .18, .17, .32, .12, _stone, id: id, sides: 20);
      b.cylinder(0, .18, .29, .24, .04, _window, id: id, sides: 20);
      break;
    case 't025_119':
      _apVent(b, id, -.75, -.15, .40, 1.5, .64);
      b.box(-.61, .14, .88, 1.22, .045, .06, _window, id: id);
      b.box(-.61, .15, .39, 1.22, .20, .06, _ink, id: id);
      break;
    case 't025_120':
      b.vessel(0, 0, .125, .48, .74, _teal, _ink, id: id, sides: 20);
      b.cylinder(0, 0, .89, .53, .08, _teal, id: id, sides: 20);
      b.box(-.16, -.055, .97, .32, .11, .09, _ink, id: id);
      for (final x in [-.32, .32]) {
        b.box(x - .07, -.19, .125, .14, .26, .19, _ink, id: id);
      }
      break;
    case 't025_121':
      _ground(b, id, color: _stone);
      _block(b, id, -1.03, 0, .85, 2.1, 4);
      _block(b, id, 1.03, 0, .85, 2.1, 4, wall: _stone);
      b.box(-.60, -1.24, .125, 1.20, 2.48, .025, _ink, id: id);
      b.box(-.48, -.83, .15, .33, .38, .43, _teal, id: id);
      break;
    case 't025_122':
      _ground(b, id, color: _stone);
      _apDoor(b, id, -.83, -.58);
      _apDoor(b, id, .83, -.58, panel: _blue);
      _apPerson(b, id, -.50, .38, s: .76);
      _apPerson(b, id, .50, .38, s: .76, shirt: _teal);
      break;
    case 't025_123':
      _ground(b, id, color: _stone);
      _apDoor(b, id, 0, -.39, panel: _roof);
      b.box(-.33, -.20, 1.96, .66, .10, .24, _teal, id: id);
      b.box(-.24, -.09, 2.04, .31, .025, .045, _white, id: id);
      b.face(
        [
          const V3(.05, -.07, 1.98),
          const V3(.05, -.07, 2.14),
          const V3(.24, -.07, 2.06),
        ],
        _white,
        id: id,
      );
      b.box(-.33, -.20, .92, .66, .14, .07, _stone, id: id);
      break;
    case 't025_124':
      b.box(-.57, -.24, .125, 1.14, .48, 1.62, _stone, id: id);
      b.box(-.39, .25, .75, .78, .07, .59, _ink, id: id);
      b.face(
        [
          const V3(-.39, .32, .75),
          const V3(.39, .32, .75),
          const V3(.39, .72, 1.09),
          const V3(-.39, .72, 1.09),
        ],
        _blue,
        id: id,
      );
      b.box(-.18, .72, 1.08, .36, .07, .06, _accent, id: id);
      // Chute opening: raised side cheeks and hinge barrel make the tilting hopper readable.
      for (final s in [-1.0, 1.0]) {
        final x = s * .39;
        b.face(
          [V3(x, .32, .75), V3(x, .72, 1.09), V3(x, .32, 1.09)],
          _stone,
          id: id,
        );
        b.face(
          [
            V3(x + s * .025, .32, .75),
            V3(x + s * .025, .32, 1.09),
            V3(x + s * .025, .72, 1.09),
          ],
          _stone,
          id: id,
        );
        b.face(
          [
            V3(x, .32, 1.09),
            V3(x, .72, 1.09),
            V3(x + s * .025, .72, 1.09),
            V3(x + s * .025, .32, 1.09),
          ],
          _ink,
          id: id,
        );
      }
      b.box(-.42, .28, .72, .84, .09, .065, _ink, id: id);
      break;
    case 't025_125':
      b.cylinder(0, 0, .45, .62, .10, _cream, id: id, sides: 32);
      b.cylinder(
        0,
        0,
        .55,
        .53,
        .16,
        _white,
        id: id,
        sides: 32,
        topRadius: .48,
      );
      for (var i = 0; i < 20; i++) {
        final a = i * math.pi / 10;
        b.box(
          .40 * math.cos(a) - .026,
          .40 * math.sin(a) - .026,
          .71,
          .052,
          .052,
          .027,
          _ink,
          id: id,
        );
      }
      b.cylinder(0, 0, .71, .18, .035, _stone, id: id, sides: 20);
      b.cylinder(.22, 0, .71, .045, .04, _roof, id: id, sides: 12);
      break;
    case 't025_126':
      _ground(b, id, color: _stone);
      _apSteps(b, id, -1.05, -.85, .125, n: 6, w: .86, run: .20, rise: .15);
      b.box(-1.05, .35, 1.025, 1.95, .65, .10, _stone, id: id);
      b.box(-1.17, -.90, .125, .10, 2.00, 1.58, _cream, id: id);
      _apRail(b, id, -1.05, .98, 1.125, 1.95);
      break;
    case 't025_127':
      _ground(b, id, color: _stone);
      _apDoor(b, id, 0, -.40);
      // Lens close-up beside the door, shown as layered optical rings.
      b.cylinder(.95, .20, .125, .27, .12, _ink, id: id, sides: 24);
      b.cylinder(.95, .20, .245, .23, .12, _accent, id: id, sides: 24);
      b.cylinder(.95, .20, .365, .15, .055, _window, id: id, sides: 24);
      b.box(-.04, -.20, 1.35, .08, .045, .08, _accent, id: id);
      break;
    case 't025_128':
      b.box(-.98, -.13, .125, 1.96, .26, 1.23, _wood, id: id);
      b.box(-.75, .14, .73, .30, .09, .22, _stone, id: id);
      b.box(.47, .14, .73, .32, .09, .22, _stone, id: id);
      for (var i = 0; i < 8; i++) {
        _apRing(
          b,
          id,
          -.53 + i * .15,
          .34,
          .80 - (i % 2) * .055,
          .11,
          .07,
          _accent,
        );
      }
      break;
    case 't025_129':
      b.box(-.55, -.18, .125, .72, .36, 1.35, _wood, id: id);
      b.box(.22, -.18, .125, .38, .36, 1.35, _cream, id: id);
      b.box(.05, .19, .80, .47, .18, .22, _stone, id: id);
      b.box(-.32, .19, .71, .32, .13, .40, _ink, id: id);
      b.box(-.25, .33, .83, .18, .065, .13, _accent, id: id);
      break;
    case 't025_130':
      b.cylinder(0, 0, .125, .43, .075, _stone, id: id, sides: 28);
      b.cylinder(0, 0, .20, .15, .30, _accent, id: id, sides: 20);
      b.cylinder(
        0,
        0,
        .50,
        .32,
        .18,
        _accent,
        id: id,
        sides: 28,
        topRadius: .38,
      );
      b.cylinder(
        0,
        0,
        .68,
        .38,
        .18,
        _accent,
        id: id,
        sides: 28,
        topRadius: .23,
      );
      b.cylinder(0, 0, .86, .12, .025, _ink, id: id, sides: 16);
      break;
    case 't025_131':
      _apKey(b, id, -.36, 0, .125, 2.0);
      break;
    case 't025_132':
      _ground(b, id, color: _stone);
      _apPerson(b, id, -.69, -.24, shirt: _ink);
      _apPerson(b, id, .69, -.24, shirt: _teal);
      _table(b, id, 0, .37);
      _apPaper(b, id, 0, .37, .50);
      _apKey(b, id, -.19, .56, .54, .65);
      b.box(-1.35, -.74, .125, .42, .45, .85, _wood, id: id);
      break;
    case 't025_133':
      _ground(b, id, color: _stone);
      _apDoor(b, id, .60, -.54);
      _apPerson(b, id, -.42, .16, shirt: _teal);
      b.box(.48, .43, .125, .55, .46, .42, _wood, id: id);
      b.box(.54, .50, .545, .40, .32, .30, _cream, id: id);
      _apKey(b, id, -.56, .42, 1.0, .60);
      break;
    case 't025_134':
      _ground(b, id, color: _stone);
      b.box(-.91, -.56, .125, 1.82, .16, 1.90, _stone, id: id);
      for (final x in [-.91, .70]) {
        b.box(x, -.40, .125, .21, .69, 1.90, _stone, id: id);
      }
      b.box(-.70, -.38, .125, 1.40, .65, .10, _ink, id: id);
      b.box(-.68, .30, .23, .53, .08, 1.70, _blue, id: id);
      b.box(.15, .30, .23, .53, .08, 1.70, _blue, id: id);
      b.box(.82, .39, .95, .14, .065, .42, _ink, id: id);
      for (var i = 0; i < 2; i++) {
        b.box(.86, .46, 1.04 + i * .15, .06, .025, .06, _accent, id: id);
      }
      break;
    case 't025_135':
      _ground(b, id, color: _stone, w: 1.8, d: 2.2);
      _apSteps(b, id, -.64, -.83, .125, n: 8, w: 1.28, run: .20, rise: .17);
      break;
    case 't025_136':
      b.box(-.88, -.20, .125, 1.76, .40, 1.42, _stone, id: id);
      for (var i = 0; i < 3; i++)
        for (var j = 0; j < 4; j++) {
          final x = -.80 + i * .55, z = .20 + j * .32;
          b.box(x, .21, z, .50, .06, .27, _blue, id: id);
          b.box(x + .08, .28, z + .18, .34, .025, .038, _ink, id: id);
          b.box(x + .37, .28, z + .055, .065, .025, .065, _accent, id: id);
        }
      break;
  }
  return b;
}
