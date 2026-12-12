import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'mesh_world.dart';

/// Original contextual study scenes for descriptive contrasts. Some concepts
/// have no single correct visual interpretation; keep them out of graded quizzes.
const contrastMeshIds = <String>{
  't008_01',
  't008_03',
  't008_04',
  't008_05',
  't008_06',
  't008_07',
  't008_08',
  't008_09',
  't008_010',
  't008_011',
  't008_013',
  't008_014',
  't008_015',
  't008_016',
  't008_017',
  't008_018',
  't008_019',
  't008_020',
  't008_021',
  't008_022',
  't008_023',
  't008_024',
  't008_072',
};
const _teal = Color(0xff419a90),
    _blue = Color(0xff5288b9),
    _ink = Color(0xff354652),
    _paper = Color(0xfffaf1dc),
    _wood = Color(0xffb28a62),
    _red = Color(0xffd47763),
    _green = Color(0xff719952),
    _gold = Color(0xffe8bf59),
    _steel = Color(0xffb2c3cb),
    _cream = Color(0xffe9dbc0),
    _glass = Color(0xffa3d6e0),
    _skin = Color(0xffc39370),
    _hair = Color(0xff493b33),
    _white = Color(0xfff5f5ef),
    _violet = Color(0xff8970ac),
    _water = Color(0xff519ac2),
    _soil = Color(0xff8d7056);
List<MeshFace> contrastMeshFaces(String id) => contrastMeshIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_build(id).faces),
      )
    : const [];

void _rod(
  MeshBuilder b,
  String id,
  V3 a,
  V3 z,
  double radius,
  Color c, {
  int sides = 10,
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
  const sides = 12;
  final rings = [
    for (var j = 0; j <= 6; j++)
      [
        for (var i = 0; i < sides; i++)
          V3(
            x +
                rx *
                    math.max(.02, math.sin(j * math.pi / 6)) *
                    math.cos(i * 2 * math.pi / sides),
            y +
                ry *
                    math.max(.02, math.sin(j * math.pi / 6)) *
                    math.sin(i * 2 * math.pi / sides),
            z + h * (1 - math.cos(j * math.pi / 6)) / 2,
          ),
      ],
  ];
  b.face(rings.first.reversed.toList(), c, id: id);
  b.face(rings.last, c, id: id);
  for (var j = 0; j < 6; j++) {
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

void _base(
  MeshBuilder b,
  String id, {
  Color c = _cream,
  double w = 2.7,
  double d = 1.8,
}) {
  b.box(-w / 2, -d / 2, 0, w, d, .10, _soil, id: id);
  b.box(-w / 2, -d / 2, .10, w, d, .045, c, id: id);
}

const _digits = <List<String>>[
  ['111', '101', '101', '101', '111'],
  ['010', '110', '010', '010', '111'],
  ['110', '001', '010', '100', '111'],
  ['110', '001', '010', '001', '110'],
  ['101', '101', '111', '001', '001'],
  ['111', '100', '110', '001', '110'],
  ['011', '100', '110', '101', '010'],
  ['111', '001', '010', '010', '010'],
  ['111', '101', '111', '101', '111'],
  ['111', '101', '111', '001', '110'],
];
void _number(
  MeshBuilder b,
  String id,
  String value,
  double x,
  double y,
  double z,
  double cell,
  Color color,
) {
  for (var k = 0; k < value.length; k++) {
    final ch = value[k], n = int.tryParse(ch);
    final p = n == null
        ? switch (ch) {
            '+' => ['000', '010', '111', '010', '000'],
            '-' => ['000', '000', '111', '000', '000'],
            '=' => ['000', '111', '000', '111', '000'],
            '?' => ['110', '001', '010', '000', '010'],
            'X' => ['101', '101', '010', '101', '101'],
            _ => ['000', '000', '000', '000', '000'],
          }
        : _digits[n];
    for (var j = 0; j < p.length; j++) {
      for (var i = 0; i < p[j].length; i++) {
        if (p[j][i] == '1') {
          b.box(
            x + k * cell * 4 + i * cell,
            y + (p.length - 1 - j) * cell,
            z,
            cell * .89,
            cell * .89,
            .014,
            color,
            id: id,
          );
        }
      }
    }
  }
}

void _chair(MeshBuilder b, String id, bool soft) {
  for (final x in [-.43, .36]) {
    for (final y in [-.35, .28]) {
      b.box(x, y, 0, .075, .075, .65, _wood, id: id);
    }
  }
  b.box(-.49, -.42, .65, .98, .84, .12, _wood, id: id);
  for (final x in [-.43, .36]) {
    b.box(x, -.39, .77, .075, .075, .94, _wood, id: id);
  }
  b.box(-.48, -.43, 1.01, .96, .13, .65, _wood, id: id);
  if (soft) {
    b.box(-.57, -.44, .70, 1.14, .96, .25, _teal, id: id);
    _oval(b, id, 0, .04, .86, .53, .43, .17, _teal);
    b.box(-.57, -.42, .93, 1.14, .27, .83, _teal, id: id);
    for (final x in [-.67, .55]) {
      b.box(x, -.40, .84, .15, .80, .28, _teal, id: id);
    }
  }
}

void _book(MeshBuilder b, String id, bool thick) {
  final h = thick ? .65 : .11;
  b.box(-.82, -.58, .03, 1.64, 1.16, .055, _blue, id: id);
  b.box(-.79, -.55, .085, 1.57, 1.10, h, _paper, id: id);
  b.box(-.82, -.58, .085 + h, 1.64, 1.16, .055, _blue, id: id);
  b.box(-.82, -.58, .085, .085, 1.16, h, _blue, id: id);
  for (var i = 0; i < (thick ? 12 : 3); i++) {
    b.box(
      -.72,
      .552,
      .105 + i * h / (thick ? 13 : 4),
      1.41,
      .012,
      .008,
      _steel,
      id: id,
    );
  }
  b.box(-.42, -.32, .14 + h, .85, .16, .015, _gold, id: id);
}

void _car(MeshBuilder b, String id, bool fast) {
  _base(b, id, c: _steel, w: 3, d: 1.7);
  b.box(-1.5, -.30, .145, 3, .025, .008, _white, id: id);
  b.box(-1.5, .72, .145, 3, .025, .008, _white, id: id);
  b.box(-.77, -.32, .32, 1.54, .89, .32, _red, id: id);
  b.box(-.42, -.28, .64, .72, .81, .35, _glass, id: id);
  b.box(-.45, -.30, .99, .79, .85, .06, _red, id: id);
  // Driver seen through the open side window.
  _oval(b, id, -.10, .35, .71, .13, .10, .20, _skin);
  for (final x in [-.49, .49]) {
    for (final y in [-.36, .59]) {
      _rod(b, id, V3(x, y, .31), V3(x, y + .11, .31), .23, _ink, sides: 20);
      _rod(
        b,
        id,
        V3(x, y + .11, .31),
        V3(x, y + .135, .31),
        .105,
        _steel,
        sides: 16,
      );
    }
  }
  for (var i = 0; i < (fast ? 4 : 1); i++) {
    final y = -.16 + i * .21;
    b.box(-1.43, y, .23, fast ? .57 : .19, .035, .027, _blue, id: id);
  }
}

void _person(
  MeshBuilder b,
  String id,
  double x,
  double y, {
  Color shirt = _teal,
  bool loud = false,
  double scale = 1,
}) {
  final s = scale;
  for (final d in [-1, 1]) {
    _rod(
      b,
      id,
      V3(x + d * .08 * s, y, .68 * s + .145),
      V3(x + d * .10 * s, y, .145 + .08 * s),
      .06 * s,
      _ink,
    );
    b.box(
      x + d * .10 * s - .065 * s,
      y - .06 * s,
      .145,
      .13 * s,
      .20 * s,
      .07 * s,
      _hair,
      id: id,
    );
  }
  b.box(
    x - .17 * s,
    y - .10 * s,
    .145 + .68 * s,
    .34 * s,
    .20 * s,
    .36 * s,
    shirt,
    id: id,
  );
  _oval(b, id, x, y, .145 + 1.04 * s, .15 * s, .13 * s, .28 * s, _skin);
  _oval(
    b,
    id,
    x,
    y - .025 * s,
    .145 + 1.24 * s,
    .15 * s,
    .12 * s,
    .12 * s,
    _hair,
  );
  for (final d in [-1, 1]) {
    final a = V3(x + d * .17 * s, y, .145 + .98 * s),
        z = V3(
          x + d * (loud ? .35 : .21) * s,
          y + .08 * s,
          .145 + (loud ? 1.22 : .69) * s,
        );
    _rod(b, id, a, z, .044 * s, shirt);
    _oval(b, id, z.x, z.y, z.z - .04 * s, .06 * s, .06 * s, .12 * s, _skin);
  }
}

void _children(MeshBuilder b, String id, bool noisy) {
  _base(b, id);
  for (var i = 0; i < 3; i++) {
    final x = -.82 + i * .82;
    _person(
      b,
      id,
      x,
      -.05,
      shirt: [_red, _blue, _gold][i],
      loud: noisy,
      scale: .87,
    );
    if (noisy) {
      for (var k = 0; k < 3; k++) {
        final z = 1.37 + k * .13;
        _rod(
          b,
          id,
          V3(x + .13, .10, z),
          V3(x + .24 + k * .045, .10, z + .04),
          .025,
          _gold,
        );
      }
    } else {
      b.box(x - .16, .30, .15, .32, .24, .06, _blue, id: id);
      b.box(x - .14, .32, .21, .28, .20, .03, _paper, id: id);
    }
  }
}

void _boxWeight(MeshBuilder b, String id, bool heavy) {
  _base(b, id);
  b.vessel(0, 0, .145, .61, .18, _steel, _paper, id: id, wall: .055);
  b.box(-.69, -.45, .34, 1.38, .90, .13, _ink, id: id);
  b.box(-.55, -.37, .47, 1.10, .74, .73, _wood, id: id);
  b.box(-.08, -.37, 1.20, .16, .74, .025, _cream, id: id);
  b.box(-.56, .37, .72, 1.12, .02, .31, _paper, id: id);
  _number(b, id, heavy ? '20' : '1', -.35, .13, 1.23, .065, _ink);
  // Gauge example: a heavier box depresses the weighing mechanism.
  b.box(-.70, .48, .19, 1.40, .30, .12, _paper, id: id);
  _number(b, id, heavy ? '20' : '1', -.27, .55, .315, .036, _ink);
}

void _closet(MeshBuilder b, String id, bool messy) {
  _base(b, id, w: 2.8, d: 1.6);
  b.box(-1.16, -.67, .145, 2.32, 1.08, .10, _wood, id: id);
  for (final x in [-1.16, 1.05]) {
    b.box(x, -.67, .245, .11, 1.08, 1.93, _wood, id: id);
  }
  b.box(-1.05, -.67, .245, 2.10, .09, 1.93, _cream, id: id);
  b.box(-1.16, -.67, 2.175, 2.32, 1.08, .10, _wood, id: id);
  b.box(-1.05, -.55, 1.53, 2.10, .91, .07, _wood, id: id);
  _rod(
    b,
    id,
    const V3(-1.01, -.14, 1.38),
    const V3(1.01, -.14, 1.38),
    .035,
    _steel,
  );
  for (var i = 0; i < 5; i++) {
    final x = -.83 + i * .39, c = [_blue, _teal, _red, _violet, _gold][i];
    if (!messy || i < 2) {
      _rod(b, id, V3(x, -.14, 1.37), V3(x, -.14, 1.20), .022, _steel);
      b.box(x - .15, -.21, .55, .30, .15, .65, c, id: id);
      b.box(x - .24, -.21, 1.02, .48, .15, .18, c, id: id);
    } else {
      final xx = -.81 + (i - 2) * .59;
      b.box(xx, .09, .245 + (i % 2) * .11, .49, .50, .17, c, id: id);
    }
  }
  for (var i = 0; i < 3; i++) {
    b.box(
      -.85 + i * .24,
      -.40,
      1.60 + (messy ? (i % 2) * .09 : 0),
      .22,
      .57,
      .20,
      [_paper, _red, _blue][i],
      id: id,
    );
  }
  if (messy) {
    b.box(-.29, .45, .145, .53, .43, .16, _violet, id: id);
  }
}

void _dog(MeshBuilder b, String id, bool good) {
  _base(b, id, c: _green);
  _oval(b, id, -.10, 0, .43, .61, .28, .53, _wood);
  for (final x in [-.50, .30]) {
    for (final y in [-.18, .18]) {
      _rod(b, id, V3(x, y, .60), V3(x + (good ? 0 : .08), y, .18), .085, _wood);
      _oval(b, id, x, y, .145, .12, .09, .14, _cream);
    }
  }
  _oval(b, id, .48, 0, .66, .28, .23, .43, _wood);
  _oval(b, id, .71, 0, .71, .23, .16, .20, _cream);
  _oval(b, id, .91, 0, .78, .075, .09, .08, _ink);
  for (final y in [-.17, .17]) {
    b.box(.29, y - .055, .90, .15, .11, .26, _hair, id: id);
  }
  _rod(
    b,
    id,
    const V3(-.62, 0, .70),
    V3(-.99, 0, good ? 1.06 : .49),
    .068,
    _wood,
  );
  if (good) {
    b.vessel(.78, .54, .145, .25, .12, _teal, _paper, id: id, wall: .035);
    for (var i = 0; i < 5; i++) {
      b.cylinder(.64 + i * .06, .54, .19, .035, .045, _wood, id: id, sides: 8);
    }
  } else {
    // A chewed slipper depicts a behavior, not a supposedly bad breed.
    b.box(.73, .53, .145, .45, .24, .085, _red, id: id);
    b.box(.76, .54, .23, .13, .18, .13, _red, id: id);
    for (var i = 0; i < 4; i++) {
      b.box(
        .67 + i * .14,
        .37 + (i % 2) * .10,
        .15,
        .07,
        .05,
        .04,
        _red,
        id: id,
      );
    }
  }
}

void _ring(MeshBuilder b, String id, bool costly) {
  final color = costly ? _gold : _steel;
  // Open-center band, not a bowl with a closed base.
  for (var i = 0; i < 32; i++) {
    final a = i * math.pi * 2 / 32, d = (i + 1) * math.pi * 2 / 32;
    V3 p(double radius, double angle, double z) =>
        V3(radius * math.cos(angle), radius * math.sin(angle), z);
    final a0 = p(.59, a, .06),
        a1 = p(.59, d, .06),
        a2 = p(.59, d, .30),
        a3 = p(.59, a, .30);
    final i0 = p(.48, a, .06),
        i1 = p(.48, d, .06),
        i2 = p(.48, d, .30),
        i3 = p(.48, a, .30);
    b.face([a0, a1, a2, a3], color, id: id);
    b.face([i1, i0, i3, i2], color, id: id);
    b.face([a3, a2, i2, i3], color, id: id);
    b.face([a1, a0, i0, i1], color, id: id);
  }
  if (costly) {
    b.cylinder(
      0,
      -.52,
      .30,
      .23,
      .19,
      _steel,
      id: id,
      sides: 8,
      topRadius: .15,
    );
    b.cylinder(
      0,
      -.52,
      .49,
      .15,
      .13,
      _glass,
      id: id,
      sides: 8,
      topRadius: .025,
    );
  } else {
    b.cylinder(0, -.52, .30, .12, .11, _violet, id: id, sides: 12);
  }
  b.box(.56, .23, .03, .83, .43, .05, _paper, id: id);
  _number(b, id, costly ? '900' : '5', .66, .34, .08, .043, _ink);
}

void _view(MeshBuilder b, String id, bool pleasant) {
  _base(b, id, c: pleasant ? _green : _steel, w: 3.0, d: 2.0);
  if (pleasant) {
    b.box(-.33, -.94, .145, .68, 1.88, .018, _water, id: id);
    for (final x in [-1.10, .68]) {
      b.cylinder(x, -.20, .145, .085, .56, _wood, id: id, sides: 10);
      b.cylinder(
        x,
        -.20,
        .60,
        .35,
        .63,
        _green,
        id: id,
        sides: 14,
        topRadius: .025,
      );
    }
    for (var i = 0; i < 3; i++) {
      b.cylinder(
        -.90 + i * .90,
        .63,
        .145,
        .48,
        .85 + (i % 2) * .38,
        _blue,
        id: id,
        sides: 8,
        topRadius: .03,
      );
    }
    b.cylinder(.84, -.66, .145, .32, .15, _gold, id: id, sides: 20);
  } else {
    for (var i = 0; i < 4; i++) {
      b.box(
        -1.20 + i * .61,
        .35,
        .145,
        .48,
        .43,
        .65 + (i % 2) * .49,
        _steel,
        id: id,
      );
      b.box(
        -1.09 + i * .61,
        .45,
        .80 + (i % 2) * .49,
        .16,
        .18,
        .56,
        _ink,
        id: id,
      );
    }
    for (var i = 0; i < 10; i++) {
      b.box(
        -1.23 + (i % 5) * .51,
        -.64 + (i ~/ 5) * .40,
        .145,
        .23,
        .18,
        .10,
        [_ink, _wood, _red][i % 3],
        id: id,
      );
    }
    b.box(-.29, -.92, .15, .58, .51, .05, _soil, id: id);
  }
}

MeshBuilder _build(String id) {
  final b = MeshBuilder(), n = int.parse(id.split('_').last);
  switch (n) {
    case 1:
      b.cylinder(0, 0, .03, .90, .10, _ink, id: id, sides: 40);
      b.cylinder(0, 0, .13, .83, .06, _paper, id: id, sides: 40);
      for (var i = 0; i < 12; i++) {
        final a = i * math.pi / 6;
        b.cylinder(
          .70 * math.cos(a),
          .70 * math.sin(a),
          .19,
          .027,
          .025,
          _ink,
          id: id,
          sides: 8,
        );
      }
      _rod(b, id, const V3(0, 0, .23), const V3(.49, .28, .23), .035, _ink);
      _rod(b, id, const V3(0, 0, .28), const V3(-.16, .29, .28), .065, _red);
      b.cylinder(0, 0, .29, .075, .035, _gold, id: id, sides: 16);
      break;
    case 3:
    case 4:
      _car(b, id, n == 3);
      break;
    case 5:
    case 6:
      _chair(b, id, n == 6);
      break;
    case 7:
    case 8:
      _book(b, id, n == 7);
      break;
    case 9:
    case 10:
      // Cutaway wall preserves the visible water level in the opaque mesh renderer.
      b.cylinder(0, 0, .04, .54, .075, _steel, id: id, sides: 24);
      for (var i = 0; i < 16; i++) {
        final a = math.pi * .25 + i * math.pi * 1.5 / 16,
            d = math.pi * .25 + (i + 1) * math.pi * 1.5 / 16;
        final p = V3(.54 * math.cos(a), .54 * math.sin(a), .115),
            q = V3(.54 * math.cos(d), .54 * math.sin(d), .115);
        final r = V3(q.x, q.y, 1.28), s = V3(p.x, p.y, 1.28);
        b.face([p, q, r, s], _glass, id: id);
        b.face([s, r, q, p], _glass, id: id);
      }
      if (n == 9) {
        b.cylinder(0, 0, .115, .48, 1.04, _water, id: id, sides: 28);
      }
      break;
    case 11:
    case 72:
      _children(b, id, n == 11);
      break;
    case 13:
    case 14:
      _boxWeight(b, id, n == 13);
      break;
    case 15:
    case 16:
      _closet(b, id, n == 16);
      break;
    case 17:
    case 18:
      _dog(b, id, n == 17);
      break;
    case 19:
    case 20:
      _ring(b, id, n == 19);
      break;
    case 21:
    case 22:
      _view(b, id, n == 21);
      break;
    case 23:
    case 24:
      b.box(-1.4, -.76, .03, 2.8, 1.52, .07, _paper, id: id);
      b.box(-1.4, .55, .10, 2.8, .21, .03, _teal, id: id);
      _number(b, id, n == 23 ? '2+2=?' : '27X36', -1.16, .02, .10, .10, _ink);
      if (n == 24) {
        _number(b, id, '=?', -.30, -.58, .10, .095, _red);
      } else {
        for (var i = 0; i < 4; i++) {
          b.cylinder(
            -.72 + i * .47,
            -.41,
            .10,
            .13,
            .12,
            _gold,
            id: id,
            sides: 16,
          );
        }
      }
      break;
  }
  return b;
}
