import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'mesh_world.dart';

/// Supplemental original classroom models. Room hotspots remain separate.
/// Contextual study scenes are not automatically approved for graded quizzes.
const classroomExtraIds = <String>{
  't001_02',
  't001_03',
  't001_04',
  't001_05',
  't001_0A',
  't001_0C',
  't001_0D',
  't001_0E',
  't001_0G',
  't001_0H',
  't001_111',
  't001_112',
  't001_113',
  't001_118',
  't001_119',
  't001_121',
  't001_123',
  't001_125',
  't001_127',
  't001_128',
  't001_129',
  't001_130',
  't001_131',
};
const studyingMeshIds = <String>{
  't004_01',
  't004_0A',
  't004_0B',
  't004_0C',
  't004_0D',
  't004_0E',
  't004_0F',
  't004_0G',
  't004_0H',
  't004_0J',
  't004_18',
};
const conversationMeshIds = <String>{
  't005_01',
  't005_0A',
  't005_0B',
  't005_0D',
  't005_0E',
  't005_0F',
  't005_0G',
};
const _skin = Color(0xffc38c65),
    _skin2 = Color(0xff986747),
    _hair = Color(0xff45352e),
    _teal = Color(0xff398e89),
    _blue = Color(0xff5286bc),
    _green = Color(0xff528b61),
    _gold = Color(0xffedc15b),
    _red = Color(0xffcb725f),
    _violet = Color(0xff8269ad),
    _wood = Color(0xffb88a5b),
    _dark = Color(0xff364655),
    _steel = Color(0xffb4c4ca),
    _paper = Color(0xfffaf5e8),
    _cream = Color(0xffeee3cd),
    _white = Color(0xfff4f7f3),
    _glass = Color(0xffa4d1dc);

bool isClassroomStudyOnly(String id) =>
    classroomExtraIds.contains(id) ||
    studyingMeshIds.contains(id) ||
    conversationMeshIds.contains(id);
bool hasClassroomAction(String id) => const {
  't001_0A',
  't001_0C',
  't001_0D',
  't001_0E',
  't001_0G',
  't001_0H',
  't004_01',
  't004_0A',
  't004_0B',
  't004_0C',
  't004_0D',
  't004_0E',
  't004_0F',
  't004_0G',
  't004_0H',
  't004_0J',
  't004_18',
  't005_01',
  't005_0A',
  't005_0B',
  't005_0D',
  't005_0E',
  't005_0F',
  't005_0G',
}.contains(id);
List<MeshFace> classroomLearningFaces(String id, {double? phase}) {
  if (!isClassroomStudyOnly(id)) {
    return const [];
  }
  if (phase != null && hasClassroomAction(id)) {
    return _build(id, phase.clamp(0.0, 1.0).toDouble()).faces;
  }
  return studyGeometryCache.putIfAbsent(
    id,
    () => List.unmodifiable(_build(id, 1).faces),
  );
}

void _rod(
  MeshBuilder b,
  String id,
  V3 a,
  V3 z,
  double radius,
  Color c, {
  int sides = 8,
}) {
  final axis = (z - a).normal;
  if (axis.dot(axis) == 0) {
    return;
  }
  final u = axis
          .cross(axis.z.abs() > .8 ? const V3(1, 0, 0) : const V3(0, 0, 1))
          .normal,
      v = axis.cross(u).normal;
  List<V3> ring(V3 p) => [
    for (var i = 0; i < sides; i++)
      V3(
        p.x +
            radius *
                (u.x * math.cos(i * 2 * math.pi / sides) +
                    v.x * math.sin(i * 2 * math.pi / sides)),
        p.y +
            radius *
                (u.y * math.cos(i * 2 * math.pi / sides) +
                    v.y * math.sin(i * 2 * math.pi / sides)),
        p.z +
            radius *
                (u.z * math.cos(i * 2 * math.pi / sides) +
                    v.z * math.sin(i * 2 * math.pi / sides)),
      ),
  ];
  final p = ring(a), q = ring(z);
  b.face(p.reversed.toList(), c, id: id);
  b.face(q, c, id: id);
  for (var i = 0; i < sides; i++) {
    final j = (i + 1) % sides;
    b.face([p[i], p[j], q[j], q[i]], c, id: id);
  }
}

void _oval(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double rx,
  double ry,
  double h,
  Color c,
) {
  const sides = 10, steps = 6;
  final rings = [
    for (var j = 0; j <= steps; j++)
      [
        for (var i = 0; i < sides; i++)
          V3(
            x +
                rx *
                    math.max(.02, math.sin(j * math.pi / steps)) *
                    math.cos(i * 2 * math.pi / sides),
            y +
                ry *
                    math.max(.02, math.sin(j * math.pi / steps)) *
                    math.sin(i * 2 * math.pi / sides),
            z + h * (1 - math.cos(j * math.pi / steps)) / 2,
          ),
      ],
  ];
  b.face(rings.first.reversed.toList(), c, id: id);
  b.face(rings.last, c, id: id);
  for (var j = 0; j < steps; j++) {
    for (var i = 0; i < sides; i++) {
      final k = (i + 1) % sides;
      b.face(
        [rings[j][i], rings[j][k], rings[j + 1][k], rings[j + 1][i]],
        c,
        id: id,
      );
    }
  }
}

void _ground(MeshBuilder b, String id, {double w = 2.6, double d = 1.8}) {
  b.box(-w / 2, -d / 2, 0, w, d, .12, _wood, id: id);
  b.box(-w / 2, -d / 2, .12, w, d, .025, _cream, id: id);
}

void _chair(MeshBuilder b, String id, double x, double y) {
  for (final dx in [-.20, .20]) {
    for (final dy in [-.20, .20]) {
      b.box(x + dx - .025, y + dy - .025, .145, .05, .05, .42, _steel, id: id);
    }
  }
  b.box(x - .25, y - .24, .565, .50, .48, .065, _teal, id: id);
  b.box(x - .23, y - .24, .63, .06, .06, .43, _steel, id: id);
  b.box(x + .17, y - .24, .63, .06, .06, .43, _steel, id: id);
  b.box(x - .25, y - .24, .92, .50, .075, .25, _teal, id: id);
}

void _desk(
  MeshBuilder b,
  String id,
  double x,
  double y, {
  double w = 1.25,
  double d = .68,
}) {
  for (final xx in [x - w / 2 + .05, x + w / 2 - .11]) {
    for (final yy in [y - d / 2 + .05, y + d / 2 - .11]) {
      b.box(xx, yy, .145, .06, .06, .70, _steel, id: id);
    }
  }
  b.box(x - w / 2, y - d / 2, .845, w, d, .075, _wood, id: id);
}

V3 _lerp(V3 a, V3 b, double t) =>
    V3(a.x + (b.x - a.x) * t, a.y + (b.y - a.y) * t, a.z + (b.z - a.z) * t);

/// Articulated low-poly person. Arms use explicit shoulder/elbow/hand joints;
/// the knees and hip change with seating rather than translating a rigid figure.
void _person(
  MeshBuilder b,
  String id,
  double x,
  double y, {
  Color shirt = _teal,
  Color skin = _skin,
  double seated = 0,
  double leftRaise = 0,
  double rightRaise = 0,
  double reach = 0,
  double gesture = 0,
  double headTilt = 0,
  double scale = 1,
  bool towardBoard = false,
}) {
  final s = scale,
      hip = .86 - .23 * seated,
      shoulder = hip + .44,
      head = hip + .53,
      dir = towardBoard ? -1.0 : 1.0;
  V3 p(double a, double d, double z) =>
      V3(x + a * s, y + d * s * dir, .145 + z * s);
  for (final side in [-1, 1]) {
    final lx = side * .10;
    final a = p(lx, 0, hip),
        knee = p(lx, .29 * seated, .42),
        ankle = p(lx, .29 * seated, .045);
    _rod(b, id, a, knee, .074 * s, _dark);
    _rod(b, id, knee, ankle, .064 * s, _dark);
    b.box(
      ankle.x - .08 * s,
      ankle.y - .10 * s,
      .145,
      .16 * s,
      .23 * s,
      .085 * s,
      _hair,
      id: id,
    );
  }
  b.box(
    x - .20 * s,
    y - .13 * s,
    .145 + hip * s,
    .40 * s,
    .26 * s,
    .47 * s,
    shirt,
    id: id,
  );
  final headY = y + dir * headTilt * .13 * s;
  _oval(b, id, x, headY, .145 + head * s, .17 * s, .15 * s, .33 * s, skin);
  _oval(
    b,
    id,
    x,
    headY - dir * .015 * s,
    .145 + (head + .24) * s,
    .18 * s,
    .15 * s,
    .13 * s,
    _hair,
  );
  for (final side in [-1, 1]) {
    final raised = side == 1 ? rightRaise : leftRaise;
    final a = p(side * .20, 0, shoulder);
    final resting = p(side * .26, .04, hip + .09);
    final extended = p(
      side * (.31 + gesture * .22),
      .30 + reach * .20,
      shoulder - .10,
    );
    final up = p(side * .32, .06, shoulder + .58);
    final hand = _lerp(_lerp(resting, extended, reach), up, raised);
    final elbow = _lerp(
      p(side * .28, .10, shoulder - .20),
      p(side * .32, .05, shoulder + .21),
      raised,
    );
    _rod(b, id, a, elbow, .058 * s, shirt);
    _rod(b, id, elbow, hand, .043 * s, skin);
    _oval(
      b,
      id,
      hand.x,
      hand.y,
      hand.z - .04 * s,
      .065 * s,
      .06 * s,
      .13 * s,
      skin,
    );
  }
}

void _book(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double w = .86,
  double d = .64,
  Color c = _blue,
  bool open = false,
  int detail = 0,
}) {
  if (open) {
    b.box(x - w / 2, y - d / 2, z, w, d, .045, c, id: id);
    for (final sign in [-1, 1]) {
      final x0 = x + (sign < 0 ? -w / 2 + .025 : .012);
      b.box(
        x0,
        y - d / 2 + .025,
        z + .045,
        w / 2 - .04,
        d - .05,
        .055,
        _paper,
        id: id,
      );
      for (var i = 0; i < 5; i++) {
        b.box(
          x0 + .035,
          y - d / 2 + .08 + i * .085,
          z + .10,
          w / 2 - .11,
          .018,
          .005,
          _steel,
          id: id,
        );
      }
    }
    b.box(x - .018, y - d / 2, z + .045, .036, d, .065, _wood, id: id);
    return;
  }
  b.box(x - w / 2, y - d / 2, z, w, d, .035, c, id: id);
  b.box(
    x - w / 2 + .025,
    y - d / 2 + .018,
    z + .035,
    w - .05,
    d - .036,
    .16,
    _paper,
    id: id,
  );
  b.box(x - w / 2, y - d / 2, z + .195, w, d, .035, c, id: id);
  b.box(x - w / 2, y - d / 2, z + .035, .045, d, .16, c, id: id);
  if (detail == 1) {
    for (var i = 0; i < 5; i++) {
      b.box(
        x - w * .31,
        y - d * .31 + i * .085,
        z + .23,
        w * .62,
        .018,
        .008,
        _paper,
        id: id,
      );
    }
  } else if (detail == 2) {
    for (var j = 0; j < 2; j++) {
      for (var i = 0; i < 2; i++) {
        b.box(
          x - w * .35 + i * w * .38,
          y - d * .33 + j * d * .36,
          z + .23,
          w * .30,
          d * .27,
          .025,
          [_gold, _green, _red, _glass][j * 2 + i],
          id: id,
        );
      }
    }
  }
}

void _paperSheet(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  bool blank = false,
}) {
  b.box(x - .46, y - .33, z, .92, .66, .025, _paper, id: id);
  for (var i = 0; i < 6; i++) {
    if (blank && i == 3) {
      b.box(
        x - .34,
        y - .26 + i * .085,
        z + .025,
        .38,
        .014,
        .005,
        _dark,
        id: id,
      );
      continue;
    }
    b.box(
      x - .34,
      y - .26 + i * .085,
      z + .025,
      .68,
      .014,
      .005,
      _steel,
      id: id,
    );
  }
  b.box(x - .34, y - .30, z + .025, .014, .60, .005, _red, id: id);
}

void _pen(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  Color c = _blue,
  double length = .84,
  bool marker = false,
}) {
  final r = marker ? .075 : .038;
  _rod(b, id, V3(x, y, z), V3(x + length * .80, y, z), r, c, sides: 12);
  _rod(
    b,
    id,
    V3(x + length * .80, y, z),
    V3(x + length * .90, y, z),
    r * .8,
    _steel,
  );
  _rod(b, id, V3(x + length * .90, y, z), V3(x + length, y, z), r * .34, _dark);
  b.box(x + .04, y - r, z + r * .65, length * .25, .025, .035, _steel, id: id);
}

void _board(MeshBuilder b, String id, {double marks = 1}) {
  b.box(-1.16, -.70, .145, 2.32, .13, 1.78, _wood, id: id);
  b.box(-1.07, -.56, .25, 2.14, .035, 1.58, _green, id: id);
  for (var i = 0; i < 3; i++) {
    final w = (.80 - i * .13) * marks;
    if (w > .01) {
      b.box(-.87, -.52, 1.55 - i * .22, w, .014, .028, _paper, id: id);
    }
  }
}

void _cassette(MeshBuilder b, String id, double x, double y, double z) {
  b.box(x - .40, y - .25, z, .80, .50, .075, _cream, id: id);
  b.box(x - .32, y - .12, z + .075, .64, .23, .012, _dark, id: id);
  for (final xx in [x - .19, x + .19]) {
    b.cylinder(xx, y, z + .087, .085, .018, _steel, id: id, sides: 16);
    b.cylinder(xx, y, z + .105, .035, .012, _dark, id: id, sides: 12);
  }
  b.box(x - .29, y + .17, z + .075, .58, .05, .009, _red, id: id);
}

void _player(MeshBuilder b, String id, double x, double y, double z) {
  b.box(x - .68, y - .36, z, 1.36, .72, .44, _dark, id: id);
  b.box(x - .58, y + .37, z + .11, 1.16, .03, .26, _steel, id: id);
  b.box(x - .31, y + .405, z + .14, .62, .015, .20, _glass, id: id);
  for (var i = 0; i < 5; i++) {
    b.box(
      x - .38 + i * .18,
      y - .23,
      z + .44,
      .14,
      .17,
      .035,
      i == 0 ? _red : _steel,
      id: id,
    );
  }
  _cassette(b, id, x, y + .25, z + .475);
}

void _bubble(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  Color c = _blue,
  int count = 3,
  bool question = false,
}) {
  b.box(x - .28, y - .085, z, .56, .17, .30, c, id: id);
  b.face(
    [
      V3(x - .18, y + .085, z),
      V3(x - .04, y + .085, z),
      V3(x - .24, y + .085, z - .15),
    ],
    c,
    id: id,
  );
  if (question) {
    b.box(x - .07, y + .09, z + .20, .14, .012, .035, _white, id: id);
    b.box(x + .035, y + .09, z + .13, .035, .012, .10, _white, id: id);
    b.box(x - .045, y + .09, z + .115, .11, .012, .028, _white, id: id);
    b.box(x - .045, y + .09, z + .075, .028, .012, .050, _white, id: id);
    b.box(x - .045, y + .09, z + .025, .035, .012, .028, _white, id: id);
  } else {
    for (var i = 0; i < count; i++) {
      b.box(
        x - .19 + i * .15,
        y + .09,
        z + .13,
        .07,
        .018,
        .05,
        _white,
        id: id,
      );
    }
  }
}

void _glyph(
  MeshBuilder b,
  String id,
  List<String> pattern,
  double x,
  double y,
  double z,
  double cell,
  Color c,
) {
  for (var j = 0; j < pattern.length; j++) {
    for (var i = 0; i < pattern[j].length; i++) {
      if (pattern[j][i] == '1') {
        b.box(
          x + i * cell,
          y + (pattern.length - 1 - j) * cell,
          z,
          cell * .92,
          cell * .92,
          .038,
          c,
          id: id,
        );
      }
    }
  }
}

const _alphabet = <List<String>>[
  ['010', '101', '111', '101', '101'],
  ['110', '101', '110', '101', '110'],
  ['011', '100', '100', '100', '011'],
  ['110', '101', '101', '101', '110'],
  ['111', '100', '110', '100', '111'],
  ['111', '100', '110', '100', '100'],
  ['011', '100', '101', '101', '011'],
  ['101', '101', '111', '101', '101'],
  ['111', '010', '010', '010', '111'],
  ['001', '001', '001', '101', '010'],
  ['101', '101', '110', '101', '101'],
  ['100', '100', '100', '100', '111'],
  ['10001', '11011', '10101', '10001', '10001'],
  ['1001', '1101', '1011', '1001', '1001'],
  ['010', '101', '101', '101', '010'],
  ['110', '101', '110', '100', '100'],
  ['0100', '1010', '1010', '0110', '0001'],
  ['110', '101', '110', '101', '101'],
  ['011', '100', '010', '001', '110'],
  ['111', '010', '010', '010', '010'],
  ['101', '101', '101', '101', '111'],
  ['101', '101', '101', '101', '010'],
  ['10001', '10001', '10101', '11011', '10001'],
  ['101', '101', '010', '101', '101'],
  ['101', '101', '010', '010', '010'],
  ['111', '001', '010', '100', '111'],
];
const _digits = <List<String>>[
  ['111', '101', '101', '101', '111'],
  ['010', '110', '010', '010', '111'],
  ['110', '001', '010', '100', '111'],
  ['110', '001', '010', '001', '110'],
  ['101', '101', '111', '001', '001'],
  ['111', '100', '110', '001', '110'],
  ['011', '100', '110', '101', '010'],
  ['111', '001', '010', '010', '010'],
  ['010', '101', '010', '101', '010'],
  ['010', '101', '011', '001', '110'],
];
MeshBuilder _build(String id, double t) {
  final b = MeshBuilder();
  final wave = math.sin(t * math.pi * 2), pulse = math.sin(t * math.pi);
  if (id.startsWith('t001_')) {
    switch (id) {
      case 't001_02':
        b.box(-.94, -.13, .55, 1.88, .11, 1.25, _paper, id: id);
        b.box(-1.0, -.16, 1.80, 2.0, .17, .13, _dark, id: id);
        b.box(-1.0, -.15, .50, 2.0, .13, .065, _steel, id: id);
        b.cylinder(0, 0, 0, .46, .07, _dark, id: id);
        b.cylinder(0, -.04, .07, .045, .48, _steel, id: id);
        break;
      case 't001_03':
        _ground(b, id);
        _chair(b, id, 0, -.25);
        _desk(b, id, 0, .42, w: 1.1);
        _person(b, id, 0, -.25, seated: 1, shirt: _blue, reach: .80);
        _book(b, id, 0, .42, .92, open: true);
        break;
      case 't001_04':
        b.box(-.62, -.42, .05, 1.24, .84, .20, _dark, id: id);
        b.box(-.54, -.34, .25, 1.08, .68, .045, _glass, id: id);
        b.box(.45, -.29, .295, .09, .09, 1.14, _steel, id: id);
        b.box(-.03, -.29, 1.34, .57, .11, .10, _dark, id: id);
        b.box(-.21, -.42, 1.25, .43, .38, .18, _steel, id: id);
        b.cylinder(0, -.23, 1.17, .13, .08, _dark, id: id);
        break;
      case 't001_05':
        _ground(b, id);
        _board(b, id);
        _person(
          b,
          id,
          -.12,
          .04,
          shirt: _violet,
          reach: .88,
          gesture: .8,
          towardBoard: true,
        );
        _desk(b, id, .73, .53, w: .65, d: .44);
        break;
      case 't001_0A':
        _ground(b, id);
        _desk(b, id, 0, .54, w: 1.05);
        _chair(b, id, 0, -.30);
        _person(
          b,
          id,
          0,
          -.30,
          seated: 1,
          rightRaise: .22 + .78 * t,
          shirt: _blue,
          reach: .24,
        );
        break;
      case 't001_0C':
        _ground(b, id);
        _desk(b, id, 0, .45);
        _chair(b, id, 0, -.25);
        _person(
          b,
          id,
          0,
          -.25,
          seated: 1,
          shirt: _teal,
          headTilt: .35 + .50 * pulse,
          reach: .2,
        );
        _player(b, id, .07, .42, .92);
        for (var i = 0; i < 3; i++) {
          final z = 1.39 + i * .16 + .04 * wave;
          _rod(
            b,
            id,
            V3(.40 + i * .08, .18, z),
            V3(.52 + i * .08, .24, z + .07),
            .026,
            _gold,
          );
        }
        break;
      case 't001_0D':
      case 't001_0E':
        _ground(b, id);
        _chair(b, id, 0, -.10);
        final sitting = id == 't001_0D' ? 1 - t : t;
        _person(
          b,
          id,
          0,
          -.10 + .24 * (1 - sitting),
          seated: sitting,
          shirt: _blue,
          reach: .22 + .44 * pulse,
        );
        break;
      case 't001_0G':
      case 't001_0H':
        _ground(b, id);
        final writing = id == 't001_0G';
        _board(b, id, marks: writing ? t : 1 - t);
        _person(
          b,
          id,
          -.10,
          -.12,
          shirt: writing ? _blue : _red,
          reach: 1,
          rightRaise: .28 + .12 * wave,
          gesture: .62,
          towardBoard: true,
        );
        // Separate chalk / eraser on the board, with distinct traces over time.
        if (writing) {
          b.box(.39 + .14 * wave, -.51, 1.36, .16, .035, .043, _paper, id: id);
        } else {
          b.box(.33 + .18 * wave, -.51, 1.35, .28, .07, .12, _dark, id: id);
        }
        break;
      case 't001_111':
        _player(b, id, 0, 0, .04);
        break;
      case 't001_112':
        b.box(-.96, -.62, .04, 1.92, 1.24, .045, _paper, id: id);
        for (var i = 0; i < 5; i++) {
          b.box(-.84 + i * .36, -.54, .085, .012, 1.08, .008, _glass, id: id);
          b.box(-.84, -.49 + i * .21, .085, 1.69, .012, .008, _glass, id: id);
        }
        for (final p in [
          (-.66, -.31, .49, .38),
          (-.14, .03, .37, .42),
          (.33, -.15, .44, .30),
        ]) {
          b.box(p.$1, p.$2, .10, p.$3, p.$4, .025, _green, id: id);
        }
        b.cylinder(.68, .39, .10, .10, .025, _red, id: id, sides: 12);
        break;
      case 't001_113':
        b.box(-.45, -.38, .05, .90, .76, .72, _teal, id: id);
        b.box(-.34, -.29, .11, .68, .61, .33, _glass, id: id);
        _rod(
          b,
          id,
          const V3(0, .38, .51),
          const V3(0, .60, .51),
          .09,
          _steel,
          sides: 16,
        );
        _rod(
          b,
          id,
          const V3(0, .60, .51),
          const V3(.30, .60, .51),
          .052,
          _steel,
        );
        _rod(
          b,
          id,
          const V3(.30, .60, .51),
          const V3(.30, .80, .51),
          .075,
          _dark,
        );
        b.vessel(
          0,
          0,
          .77,
          .14,
          .04,
          _steel,
          _dark,
          id: id,
          wall: .035,
          sides: 16,
        );
        break;
      case 't001_118':
        _pen(b, id, -.83, 0, .09, length: 1.66);
        break;
      case 't001_119':
        _pen(b, id, -.70, 0, .12, length: 1.40, c: _red, marker: true);
        _rod(
          b,
          id,
          const V3(.60, .35, .12),
          const V3(.93, .35, .12),
          .086,
          _dark,
        );
        break;
      case 't001_121':
        b.box(-.55, -.31, .05, 1.1, .62, .27, _red, id: id);
        b.box(-.16, -.315, .05, .42, .63, .275, _blue, id: id);
        b.box(-.13, -.32, .33, .36, .64, .012, _paper, id: id);
        break;
      case 't001_123':
        _book(b, id, 0, 0, .05, w: 1.48, d: 1.05, c: _teal, open: true);
        _paperSheet(b, id, .26, -.04, .16, blank: true);
        _pen(b, id, -.59, .47, .15, length: 1.12, c: _gold);
        break;
      case 't001_125':
        for (var i = 0; i < 4; i++) {
          _paperSheet(b, id, i * .025, -i * .017, .04 + i * .03);
        }
        break;
      case 't001_127':
        b.box(-1.12, -.23, .04, 2.24, .46, .075, _wood, id: id);
        for (var i = 0; i < 21; i++) {
          b.box(
            -1.04 + i * .10,
            .19 - (i % 5 == 0 ? .15 : .08),
            .115,
            .012,
            i % 5 == 0 ? .15 : .08,
            .006,
            _dark,
            id: id,
          );
        }
        break;
      case 't001_128':
        _book(b, id, 0, 0, .05, w: 1.28, d: .99, c: _blue, detail: 1);
        break;
      case 't001_129':
        _book(b, id, 0, 0, .05, w: 1.30, d: 1.03, c: _green, detail: 2);
        break;
      case 't001_130':
        b.box(-1.35, -.98, .04, 2.7, 1.96, .09, _paper, id: id);
        for (var i = 0; i < _alphabet.length; i++) {
          final x = -1.23 + (i % 7) * .36, y = .60 - (i ~/ 7) * .42;
          _glyph(
            b,
            id,
            _alphabet[i],
            x,
            y,
            .13,
            .06,
            [_blue, _teal, _red][i % 3],
          );
        }
        break;
      case 't001_131':
        b.box(-1.20, -.65, .04, 2.4, 1.30, .09, _paper, id: id);
        for (var i = 0; i < 10; i++) {
          _glyph(
            b,
            id,
            _digits[i],
            -1.03 + (i % 5) * .46,
            .20 - (i ~/ 5) * .55,
            .13,
            .095,
            _blue,
          );
        }
        break;
    }
    return b;
  }
  if (id.startsWith('t004_')) {
    final paired = const {'t004_01', 't004_0J'}.contains(id);
    _ground(b, id);
    _desk(b, id, 0, .34, w: paired ? 2 : 1.34);
    _chair(b, id, paired ? -.49 : 0, -.42);
    final asks = id == 't004_0G',
        answers = id == 't004_0H',
        speaks = id == 't004_0C' || id == 't004_0D';
    final writing = id == 't004_0F' || id == 't004_18';
    _person(
      b,
      id,
      paired ? -.49 : 0,
      -.42,
      seated: 1,
      shirt: _blue,
      rightRaise: asks ? .25 + .75 * t : 0,
      reach: writing ? .7 + .2 * pulse : .55,
      headTilt: id == 't004_0B' ? .35 + .45 * pulse : 0,
    );
    if (paired) {
      _chair(b, id, .49, -.42);
      _person(
        b,
        id,
        .49,
        -.42,
        seated: 1,
        shirt: _teal,
        skin: _skin2,
        reach: .55,
        gesture: .40 * pulse,
      );
    }
    if (writing) {
      _paperSheet(b, id, .22, .35, .92, blank: id == 't004_18');
      _pen(b, id, -.32 + .16 * wave, .24, .97, length: .56, c: _gold);
      for (var i = 0; i < (t * 4).floor(); i++) {
        b.box(.12 + i * .055, .32, .956, .04, .012, .005, _dark, id: id);
      }
    } else {
      _book(
        b,
        id,
        0,
        .34,
        .92,
        w: 1.00,
        d: .60,
        open: true,
        c: id == 't004_0A' ? _violet : _teal,
      );
    }
    if (id == 't004_0A') {
      _book(b, id, -.41, .52, .92, w: .44, d: .36, c: _violet, detail: 1);
      final searchX = .27 + .12 * wave;
      b.vessel(
        searchX,
        .21,
        .99,
        .14,
        .05,
        _steel,
        _glass,
        id: id,
        wall: .025,
        sides: 16,
      );
      _rod(
        b,
        id,
        V3(searchX + .10, .12, 1.02),
        V3(searchX + .30, -.04, 1.02),
        .032,
        _dark,
      );
    }
    if (id == 't004_0E') {
      for (var i = 0; i < (1 + 2 * t).floor(); i++) {
        _glyph(b, id, _alphabet[i], -.43 + i * .31, .36, .99, .07, _red);
      }
    }
    if (speaks || answers || asks || id == 't004_0J') {
      _bubble(
        b,
        id,
        .53,
        .03,
        1.73 + .045 * pulse,
        c: asks ? _violet : _teal,
        question: asks,
        count: answers ? 2 : 3,
      );
      if (id == 't004_0D') {
        _bubble(b, id, -.53, .07, 1.94, c: _blue, count: 3);
      }
    }
    return b;
  }
  // Conversation: gestures are contextual illustrations, not unique definitions.
  _ground(b, id, w: 2.8);
  final group = id == 't005_0F',
      apology = id == 't005_01',
      greet = id == 't005_0A',
      intro = id == 't005_0D',
      check = id == 't005_0E',
      praise = id == 't005_0G';
  _person(
    b,
    id,
    group ? -.85 : -.52,
    -.10,
    shirt: _blue,
    reach: .40 + .34 * pulse,
    rightRaise: greet ? .68 + .20 * wave : 0,
    gesture: intro ? .45 : .12,
    headTilt: apology ? .8 * pulse : 0,
  );
  _person(
    b,
    id,
    group ? 0 : .52,
    -.10,
    shirt: _teal,
    skin: _skin2,
    leftRaise: greet ? .58 + .18 * wave : 0,
    reach: check ? .72 : .35,
    gesture: .24 * pulse,
  );
  if (group) {
    _person(b, id, .86, .10, shirt: _violet, reach: .58, skin: _skin2);
  }
  _bubble(
    b,
    id,
    -.62,
    -.19,
    2.07 + .05 * pulse,
    c: apology ? _violet : _blue,
    question: check,
  );
  if (id == 't005_0B' || check || group || greet) {
    _bubble(b, id, .65, .02, 2.12, c: _teal, count: 2);
  }
  if (praise) {
    b.cylinder(.58, .27, 1.93, .12, .04, _gold, id: id, sides: 5);
    for (var i = 0; i < 5; i++) {
      final a = i * math.pi * 2 / 5;
      _rod(
        b,
        id,
        const V3(.58, .27, 1.96),
        V3(.58 + .22 * math.cos(a), .27, 1.96 + .22 * math.sin(a)),
        .035,
        _gold,
      );
    }
  }
  if (intro) {
    b.box(-.74, .065, 1.22, .28, .028, .15, _paper, id: id);
    b.box(-.70, .098, 1.26, .20, .014, .025, _blue, id: id);
  }
  return b;
}
