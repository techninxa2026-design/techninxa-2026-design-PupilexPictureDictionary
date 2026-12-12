import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'mesh_world.dart';

/// Fictional contextual examples, not a method of diagnosing emotions from
/// appearance. Each remains study-only and has its own scene composition.
const feelingMeshIds = <String>{
  't021_01',
  't021_04',
  't021_05',
  't021_06',
  't021_07',
  't021_08',
  't021_09',
  't021_010',
  't021_011',
  't021_013',
  't021_014',
  't021_015',
  't021_016',
  't021_017',
  't021_018',
  't021_019',
  't021_120',
  't021_121',
  't021_123',
  't021_124',
  't021_127',
  't021_128',
  't021_129',
  't021_131',
};
const _skin = Color(0xffc99674),
    _hair = Color(0xff493932),
    _ink = Color(0xff344852),
    _teal = Color(0xff438e87),
    _blue = Color(0xff6897bf),
    _cream = Color(0xffeee1cb),
    _gold = Color(0xffe7bb57),
    _red = Color(0xffcf7468),
    _white = Color(0xfffaf7ef),
    _green = Color(0xff759657),
    _wood = Color(0xffb18a64),
    _violet = Color(0xff8978a8),
    _water = Color(0xff86c3db);

List<MeshFace> feelingMeshFaces(String id) => feelingMeshIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_scene(id).faces),
      )
    : const [];

void _oval(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double rx,
  double ry,
  double rz,
  Color c, {
  int n = 12,
  int m = 6,
}) {
  final rings = [
    for (var j = 0; j <= m; j++)
      [
        for (var i = 0; i < n; i++)
          V3(
            x +
                rx *
                    math.max(.02, math.sin(j * math.pi / m)) *
                    math.cos(i * 2 * math.pi / n),
            y +
                ry *
                    math.max(.02, math.sin(j * math.pi / m)) *
                    math.sin(i * 2 * math.pi / n),
            z - rz * math.cos(j * math.pi / m),
          ),
      ],
  ];
  b.face(rings.first.reversed.toList(), c, id: id);
  b.face(rings.last, c, id: id);
  for (var j = 0; j < m; j++) {
    for (var i = 0; i < n; i++) {
      final k = (i + 1) % n;
      b.face(
        [rings[j][i], rings[j][k], rings[j + 1][k], rings[j + 1][i]],
        c,
        id: id,
      );
    }
  }
}

void _rod(
  MeshBuilder b,
  String id,
  V3 a,
  V3 z,
  double r,
  Color c, {
  int n = 8,
}) {
  final axis = (z - a).normal;
  if (axis.dot(axis) == 0) return;
  final u = axis
      .cross(axis.z.abs() > .8 ? const V3(1, 0, 0) : const V3(0, 0, 1))
      .normal;
  final v = axis.cross(u).normal;
  List<V3> ring(V3 p) => [
    for (var i = 0; i < n; i++)
      V3(
        p.x +
            r *
                (u.x * math.cos(i * 2 * math.pi / n) +
                    v.x * math.sin(i * 2 * math.pi / n)),
        p.y +
            r *
                (u.y * math.cos(i * 2 * math.pi / n) +
                    v.y * math.sin(i * 2 * math.pi / n)),
        p.z +
            r *
                (u.z * math.cos(i * 2 * math.pi / n) +
                    v.z * math.sin(i * 2 * math.pi / n)),
      ),
  ];
  final low = ring(a), high = ring(z);
  b.face(low.reversed.toList(), c, id: id);
  b.face(high, c, id: id);
  for (var i = 0; i < n; i++) {
    final k = (i + 1) % n;
    b.face([low[i], low[k], high[k], high[i]], c, id: id);
  }
}

enum _Expression {
  neutral,
  smile,
  frown,
  open,
  tense,
  disgust,
  sleepy,
  puzzled,
}

enum _Pose {
  resting,
  belly,
  crossed,
  face,
  raised,
  fists,
  temple,
  chest,
  reaching,
}

void _person(
  MeshBuilder b,
  String id, {
  double x = 0,
  double y = 0,
  double scale = 1,
  _Expression expression = _Expression.neutral,
  _Pose pose = _Pose.resting,
  Color shirt = _teal,
  bool scarf = false,
  bool tear = false,
}) {
  final p = MeshBuilder();
  _oval(p, id, 0, 0, .43, .49, .26, .43, shirt);
  p.cylinder(0, 0, .70, .17, .26, _skin, id: id, sides: 12);
  _oval(p, id, 0, 0, 1.31, .43, .37, .49, _skin, n: 20, m: 10);
  _oval(p, id, 0, -.055, 1.67, .44, .37, .16, _hair, n: 20, m: 8);
  for (final side in [-1.0, 1.0]) {
    _oval(p, id, side * .42, 0, 1.31, .073, .087, .12, _skin);
    final closed = expression == _Expression.sleepy;
    _oval(
      p,
      id,
      side * .15,
      .346,
      1.38,
      .082,
      .036,
      closed ? .012 : .045,
      _white,
    );
    _oval(
      p,
      id,
      side * .15,
      .379,
      1.38,
      .032,
      .012,
      closed ? .008 : .034,
      _ink,
    );
    final slope = switch (expression) {
      _Expression.tense => -.07,
      _Expression.frown => .07,
      _Expression.puzzled => side * .08,
      _Expression.disgust => -.035,
      _ => 0.0,
    };
    _rod(
      p,
      id,
      V3(side * .07, .344, 1.49 + slope),
      V3(side * .23, .335, 1.49 - slope),
      .018,
      _hair,
    );
  }
  _oval(p, id, 0, .357, 1.26, .058, .067, .087, _skin);
  if (expression == _Expression.open || expression == _Expression.disgust) {
    _oval(
      p,
      id,
      0,
      .337,
      1.12,
      .11,
      .032,
      expression == _Expression.open ? .095 : .045,
      _ink,
    );
  } else {
    final curve = switch (expression) {
      _Expression.smile => -.065,
      _Expression.frown => .065,
      _Expression.tense => .018,
      _ => 0.0,
    };
    for (var i = 0; i < 6; i++) {
      final a = -.12 + i * .04, z = -.12 + (i + 1) * .04;
      double level(double u) =>
          1.12 + curve * (1 - math.pow(u / .12, 2).toDouble());
      _rod(p, id, V3(a, .338, level(a)), V3(z, .338, level(z)), .015, _ink);
    }
  }
  if (tear) {
    _oval(p, id, .15, .377, 1.29, .026, .024, .072, _water);
    _oval(p, id, -.15, .377, 1.26, .025, .024, .050, _water);
  }
  for (final side in [-1.0, 1.0]) {
    final sh = V3(side * .43, 0, .64);
    final elbow = switch (pose) {
      _Pose.raised => V3(side * .69, .10, .94),
      _Pose.face || _Pose.temple => V3(side * .64, .14, .76),
      _Pose.fists => V3(side * .60, .18, .50),
      _ => V3(side * .61, .04, .32),
    };
    final hand = switch (pose) {
      _Pose.belly => V3(side * .14, .34, .34),
      _Pose.crossed => V3(-side * .18, .33, .58),
      _Pose.face => V3(side * .27, .37, 1.12),
      _Pose.temple => V3(side * .36, .27, 1.53),
      _Pose.raised => V3(side * .68, .16, 1.40),
      _Pose.fists => V3(side * .49, .29, .78),
      _Pose.chest => V3(side * .13, .32, .68),
      _Pose.reaching => V3(side * .53, .58, .50),
      _ => V3(side * .38, .18, .12),
    };
    _rod(p, id, sh, elbow, .083, shirt);
    _rod(p, id, elbow, hand, .059, _skin);
    _oval(p, id, hand.x, hand.y, hand.z, .083, .061, .085, _skin);
  }
  if (scarf) {
    _oval(p, id, 0, 0, .88, .24, .19, .10, _violet);
    p.box(.06, .16, .48, .13, .07, .41, _violet, id: id);
  }
  for (final f in p.faces) {
    b.face(
      f.vertices
          .map((v) => V3(x + scale * v.x, y + scale * v.y, .12 + scale * v.z))
          .toList(),
      f.color,
      id: id,
    );
  }
}

void _base(MeshBuilder b, String id, {double width = 2.9, double depth = 2.0}) {
  b.box(-width / 2, -depth / 2, 0, width, depth, .08, _wood, id: id);
  b.box(-width / 2, -depth / 2, .08, width, depth, .035, _cream, id: id);
}

void _sun(MeshBuilder b, String id, double x, double z) {
  _oval(b, id, x, .12, z, .23, .07, .23, _gold);
  for (var i = 0; i < 8; i++) {
    final a = i * math.pi / 4;
    _rod(
      b,
      id,
      V3(x + .27 * math.cos(a), .12, z + .27 * math.sin(a)),
      V3(x + .39 * math.cos(a), .12, z + .39 * math.sin(a)),
      .027,
      _gold,
    );
  }
}

void _snow(MeshBuilder b, String id, double x, double z) {
  for (var i = 0; i < 3; i++) {
    final a = i * math.pi / 3;
    _rod(
      b,
      id,
      V3(x - .20 * math.cos(a), .15, z - .20 * math.sin(a)),
      V3(x + .20 * math.cos(a), .15, z + .20 * math.sin(a)),
      .024,
      _blue,
    );
  }
}

void _table(
  MeshBuilder b,
  String id,
  double x,
  double y, {
  double width = 1.0,
}) {
  for (final dx in [-width * .40, width * .40]) {
    for (final dy in [-.26, .26]) {
      b.box(x + dx - .04, y + dy - .04, .115, .08, .08, .48, _wood, id: id);
    }
  }
  b.box(x - width / 2, y - .35, .59, width, .70, .08, _wood, id: id);
}

void _meal(MeshBuilder b, String id, double x, double y, bool eaten) {
  b.cylinder(x, y, .67, .28, .035, _white, id: id, sides: 24);
  if (!eaten) {
    _oval(b, id, x - .08, y, .75, .15, .12, .055, _gold);
    for (var i = 0; i < 4; i++) {
      _oval(b, id, x + .08 + i * .035, y - .10, .73, .046, .055, .04, _green);
    }
  } else {
    for (var i = 0; i < 3; i++) {
      b.box(x - .10 + i * .075, y + .04, .71, .035, .033, .015, _gold, id: id);
    }
  }
  b.box(x + .31, y - .24, .68, .035, .45, .022, _ink, id: id);
}

void _seat(MeshBuilder b, String id, double x, bool soft) {
  final c = soft ? _blue : _wood;
  b.box(x - .42, -.33, .12, .84, .68, .26, c, id: id);
  b.box(x - .42, -.37, .38, .84, .12, .77, c, id: id);
  if (soft) {
    _oval(b, id, x, 0, .40, .40, .34, .15, _blue);
    for (final s in [-1.0, 1.0]) {
      _oval(b, id, x + s * .43, 0, .63, .11, .34, .17, _blue);
    }
  } else {
    for (final s in [-1.0, 1.0]) {
      b.box(x + s * .35, -.28, .115, .07, .07, .25, _ink, id: id);
    }
  }
}

void _heart(MeshBuilder b, String id, double x, double z) {
  _oval(b, id, x - .11, .25, z + .08, .15, .09, .15, _red);
  _oval(b, id, x + .11, .25, z + .08, .15, .09, .15, _red);
  b.face(
    [V3(x - .25, .31, z + .05), V3(x, .31, z - .25), V3(x + .25, .31, z + .05)],
    _red,
    id: id,
  );
}

void _house(MeshBuilder b, String id, double x, double y) {
  b.box(x - .35, y - .28, .12, .70, .56, .65, _white, id: id);
  final a = V3(x - .42, y - .32, .77),
      q = V3(x + .42, y - .32, .77),
      r = V3(x, y - .32, 1.17);
  final A = V3(x - .42, y + .32, .77),
      Q = V3(x + .42, y + .32, .77),
      R = V3(x, y + .32, 1.17);
  b.face([a, r, q], _red, id: id);
  b.face([A, Q, R], _red, id: id);
  b.face([a, A, R, r], _red, id: id);
  b.face([q, r, R, Q], _red, id: id);
  b.box(x - .095, y + .282, .12, .19, .025, .40, _wood, id: id);
}

void _card(MeshBuilder b, String id, double x, double z, {Color c = _white}) {
  b.box(x - .31, .20, z, .62, .055, .42, c, id: id);
  for (var i = 0; i < 3; i++) {
    b.box(x - .23, .258, z + .29 - i * .075, .38, .015, .025, _blue, id: id);
  }
}

void _puzzle(MeshBuilder b, String id, double x, double y, bool scattered) {
  b.box(x - .36, y - .28, .12, .72, .56, .08, _white, id: id);
  for (var j = 0; j < 2; j++) {
    for (var i = 0; i < 3; i++) {
      if (i == 2 && j == 1) continue;
      b.box(
        x - .32 + i * .22,
        y - .24 + j * .23,
        .20,
        .19,
        .19,
        .055,
        (i + j).isEven ? _blue : _gold,
        id: id,
      );
      b.cylinder(
        x - .13 + i * .22,
        y - .145 + j * .23,
        .20,
        .045,
        .055,
        (i + j).isEven ? _blue : _gold,
        id: id,
        sides: 10,
      );
    }
  }
  b.box(
    x + (scattered ? .38 : .14),
    y + (scattered ? .28 : .44),
    .20,
    .19,
    .19,
    .055,
    _green,
    id: id,
  );
}

MeshBuilder _scene(String id) {
  final b = MeshBuilder();
  _base(b, id);
  switch (id) {
    case 't021_01':
      _person(
        b,
        id,
        x: -.25,
        expression: _Expression.tense,
        pose: _Pose.raised,
      );
      _sun(b, id, .93, 1.55);
      for (var i = 0; i < 3; i++) {
        _oval(
          b,
          id,
          -.62 + i * .12,
          .39,
          1.58 - i * .12,
          .027,
          .024,
          .06,
          _water,
        );
      }
      break;
    case 't021_04':
      _person(
        b,
        id,
        x: -.25,
        expression: _Expression.tense,
        pose: _Pose.crossed,
        scarf: true,
      );
      _snow(b, id, .90, 1.55);
      _snow(b, id, .65, .92);
      break;
    case 't021_05':
      _person(b, id, x: -.45, expression: _Expression.frown, pose: _Pose.belly);
      _table(b, id, .65, .30);
      _meal(b, id, .65, .30, false);
      break;
    case 't021_06':
      _person(b, id, x: -.45, expression: _Expression.smile, pose: _Pose.belly);
      _table(b, id, .65, .30);
      _meal(b, id, .65, .30, true);
      break;
    case 't021_07':
      _seat(b, id, 0, true);
      _person(b, id, y: .08, expression: _Expression.sleepy, scale: .85);
      _oval(b, id, .84, .35, .26, .20, .18, .14, _gold);
      break;
    case 't021_08':
      _seat(b, id, 0, false);
      _person(
        b,
        id,
        y: .09,
        expression: _Expression.tense,
        pose: _Pose.crossed,
        scale: .85,
      );
      b.box(.65, .36, .12, .42, .12, .22, _wood, id: id);
      break;
    case 't021_09':
      _person(
        b,
        id,
        x: -.42,
        expression: _Expression.disgust,
        pose: _Pose.face,
      );
      _table(b, id, .67, .30);
      _oval(b, id, .67, .30, .76, .25, .22, .065, _green);
      for (var i = 0; i < 5; i++) {
        _rod(
          b,
          id,
          V3(.48 + i * .08, .31, .88),
          V3(.53 + i * .08, .31, 1.08),
          .018,
          _ink,
        );
      }
      break;
    case 't021_010':
      _person(b, id, expression: _Expression.sleepy, pose: _Pose.chest);
      b.vessel(.85, .43, .12, .20, .28, _cream, _wood, id: id, sides: 16);
      for (var i = 0; i < 4; i++) {
        _oval(
          b,
          id,
          .85 + (i - 1.5) * .10,
          .43,
          .51 + i * .055,
          .055,
          .035,
          .20,
          _green,
        );
      }
      break;
    case 't021_011':
      _person(b, id, x: -.42, expression: _Expression.tense, pose: _Pose.fists);
      _table(b, id, .65, .29);
      _card(b, id, .65, .70);
      b.cylinder(.95, .32, .68, .09, .22, _blue, id: id, sides: 12);
      break;
    case 't021_013':
      _person(
        b,
        id,
        x: -.42,
        expression: _Expression.frown,
        pose: _Pose.temple,
      );
      _table(b, id, .65, .30);
      _card(b, id, .65, .69);
      b.cylinder(.65, .29, 1.26, .23, .07, _ink, id: id, sides: 20);
      b.cylinder(.65, .29, 1.33, .19, .016, _white, id: id, sides: 20);
      b.box(.635, .28, 1.35, .03, .14, .012, _red, id: id);
      break;
    case 't021_014':
      _person(b, id, x: -.42, expression: _Expression.frown, pose: _Pose.chest);
      _table(b, id, .68, .32);
      b.box(.38, .10, .67, .42, .36, .16, _blue, id: id);
      b.box(.46, .19, .835, .26, .13, .025, _white, id: id);
      b.cylinder(.83, .35, .67, .045, .32, _white, id: id, sides: 12);
      b.cylinder(.83, .35, .96, .055, .075, _red, id: id, sides: 12);
      break;
    case 't021_015':
      _person(b, id, expression: _Expression.smile, pose: _Pose.raised);
      _oval(b, id, .91, .38, .30, .23, .19, .23, _green);
      _rod(
        b,
        id,
        const V3(.91, .38, .53),
        const V3(.95, .38, .65),
        .035,
        _wood,
      );
      break;
    case 't021_016':
      _person(b, id, x: -.35, expression: _Expression.smile, pose: _Pose.chest);
      _card(b, id, .75, .73);
      _rod(
        b,
        id,
        const V3(.63, .28, 1.03),
        const V3(.72, .28, .94),
        .032,
        _green,
      );
      _rod(
        b,
        id,
        const V3(.72, .28, .94),
        const V3(.94, .28, 1.16),
        .032,
        _green,
      );
      break;
    case 't021_017':
      _person(
        b,
        id,
        x: -.30,
        expression: _Expression.frown,
        pose: _Pose.reaching,
      );
      b.box(.22, .57, .53, .22, .14, .11, _white, id: id);
      b.box(.29, .57, .55, .08, .145, .08, _cream, id: id);
      _oval(b, id, .74, .35, .28, .18, .16, .16, _water);
      break;
    case 't021_018':
      _person(b, id, x: -.79, expression: _Expression.frown);
      _seat(b, id, .65, true);
      break;
    case 't021_019':
      _person(
        b,
        id,
        x: -.65,
        expression: _Expression.smile,
        pose: _Pose.reaching,
        scale: .82,
      );
      _person(
        b,
        id,
        x: .65,
        expression: _Expression.smile,
        pose: _Pose.reaching,
        scale: .82,
        shirt: _violet,
      );
      _heart(b, id, 0, 1.70);
      break;
    case 't021_120':
      _person(
        b,
        id,
        expression: _Expression.frown,
        pose: _Pose.face,
        tear: true,
      );
      break;
    case 't021_121':
      _person(b, id, x: -.70, expression: _Expression.frown, pose: _Pose.chest);
      _house(b, id, .75, -.08);
      b.box(.50, .37, .12, .48, .28, .42, _blue, id: id);
      b.box(.66, .45, .54, .16, .07, .09, _ink, id: id);
      break;
    case 't021_123':
      _person(b, id, expression: _Expression.smile, pose: _Pose.raised);
      for (var i = 0; i < 7; i++) {
        final x = -1.10 + i * .34, z = 1.88 + .12 * math.sin(i * 2);
        b.box(x, .15, z, .075, .07, .11, i.isEven ? _gold : _red, id: id);
      }
      break;
    case 't021_124':
      _person(b, id, x: -.52, expression: _Expression.open, pose: _Pose.face);
      _oval(b, id, .79, .25, .42, .30, .24, .13, _ink);
      for (final s in [-1.0, 1.0]) {
        for (var i = 0; i < 4; i++) {
          _rod(
            b,
            id,
            V3(.79 + i * .075 - .11, .25, .42),
            V3(.79 + i * .075 - .11, .25 + s * .35, .29),
            .025,
            _ink,
          );
        }
      }
      break;
    case 't021_127':
      _person(
        b,
        id,
        x: -.44,
        expression: _Expression.puzzled,
        pose: _Pose.temple,
      );
      _puzzle(b, id, .68, .27, false);
      break;
    case 't021_128':
      _person(b, id, x: -.44, expression: _Expression.tense, pose: _Pose.fists);
      _puzzle(b, id, .68, .27, true);
      b.box(.91, .68, .12, .17, .17, .07, _red, id: id);
      break;
    case 't021_129':
      _person(b, id, expression: _Expression.tense, pose: _Pose.fists);
      for (final side in [-1.0, 1.0]) {
        _rod(
          b,
          id,
          V3(side * .63, .12, 1.58),
          V3(side * .84, .12, 1.74),
          .036,
          _red,
        );
        _rod(
          b,
          id,
          V3(side * .84, .12, 1.74),
          V3(side * .72, .12, 1.79),
          .036,
          _red,
        );
      }
      break;
    case 't021_131':
      _person(b, id, x: -.42, expression: _Expression.open, pose: _Pose.raised);
      b.box(.36, .13, .12, .65, .60, .47, _gold, id: id);
      b.box(.32, .09, .72, .73, .68, .09, _red, id: id);
      b.box(.63, .13, .12, .10, .60, .49, _red, id: id);
      for (var i = 0; i < 3; i++) {
        _oval(
          b,
          id,
          .55 + i * .15,
          .35,
          .82 + i * .15,
          .055,
          .055,
          .055,
          _gold,
        );
      }
      break;
  }
  return b;
}
