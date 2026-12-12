import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'mesh_world.dart';

/// Original animated contextual daily routines. These scenes are study-only.
const routineMeshIds = <String>{
  't019_0A',
  't019_0B',
  't019_0C',
  't019_0D',
  't019_0E',
  't019_0F',
  't019_0G',
  't019_0H',
  't019_0I',
  't019_0J',
  't019_0K',
  't019_0L',
};
bool hasRoutineAction(String id) => routineMeshIds.contains(id);
List<MeshFace> routineMeshFaces(String id) => hasRoutineAction(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_build(id, .5).faces),
      )
    : const [];
List<MeshFace> routineActionFaces(String id, double phase) =>
    hasRoutineAction(id)
    ? List.unmodifiable(
        _build(
          id,
          phase.isFinite ? phase.clamp(0.0, 1.0).toDouble() : 0.0,
        ).faces,
      )
    : const [];

const _skin = Color(0xffc28d6b),
    _hair = Color(0xff483a34),
    _teal = Color(0xff428d85),
    _blue = Color(0xff668caf),
    _wood = Color(0xffaa815d),
    _cream = Color(0xffeee0c9),
    _ink = Color(0xff405360),
    _white = Color(0xfffaf7ef),
    _gold = Color(0xffe4b957),
    _red = Color(0xffc96f61),
    _green = Color(0xff72975a),
    _steel = Color(0xffafc3c9),
    _water = Color(0xff86c9df),
    _violet = Color(0xff8975a4);

void _oval(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double rx,
  double ry,
  double rz,
  Color c,
) {
  const n = 12, m = 6;
  final rings = [
    for (var j = 0; j <= m; j++)
      [
        for (var i = 0; i < n; i++)
          V3(
            x +
                rx *
                    math.max(.015, math.sin(j * math.pi / m)) *
                    math.cos(i * 2 * math.pi / n),
            y +
                ry *
                    math.max(.015, math.sin(j * math.pi / m)) *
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

void _rod(MeshBuilder b, String id, V3 a, V3 z, double r, Color c) {
  final axis = (z - a).normal;
  if (axis.dot(axis) == 0) return;
  final u = axis
      .cross(axis.z.abs() > .8 ? const V3(1, 0, 0) : const V3(0, 0, 1))
      .normal;
  final v = axis.cross(u).normal;
  List<V3> ring(V3 p) => [
    for (var i = 0; i < 8; i++)
      V3(
        p.x +
            r *
                (u.x * math.cos(i * math.pi / 4) +
                    v.x * math.sin(i * math.pi / 4)),
        p.y +
            r *
                (u.y * math.cos(i * math.pi / 4) +
                    v.y * math.sin(i * math.pi / 4)),
        p.z +
            r *
                (u.z * math.cos(i * math.pi / 4) +
                    v.z * math.sin(i * math.pi / 4)),
      ),
  ];
  final low = ring(a), high = ring(z);
  b.face(low.reversed.toList(), c, id: id);
  b.face(high, c, id: id);
  for (var i = 0; i < 8; i++) {
    final k = (i + 1) % 8;
    b.face([low[i], low[k], high[k], high[i]], c, id: id);
  }
}

void _base(MeshBuilder b, String id, {double w = 3.2, double d = 2.4}) {
  b.box(-w / 2, -d / 2, 0, w, d, .09, _wood, id: id);
  b.box(-w / 2, -d / 2, .09, w, d, .035, _cream, id: id);
}

/// Articulated small figure. Local limb poses, with a separate seat/bed origin.
void _person(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double scale = 1,
  double arm = 0,
  double step = 0,
  double recline = 0,
  bool seated = false,
  bool awake = true,
  Color shirt = _teal,
}) {
  final p = MeshBuilder();
  final hip = const V3(0, 0, .68), shoulder = const V3(0, 0, 1.18);
  _oval(p, id, 0, 0, .93, .24, .16, .31, shirt);
  _rod(p, id, shoulder, const V3(0, 0, 1.31), .083, _skin);
  _oval(p, id, 0, 0, 1.49, .205, .18, .23, _skin);
  _oval(p, id, 0, -.03, 1.66, .21, .18, .09, _hair);
  for (final s in [-1.0, 1.0]) {
    _oval(p, id, s * .068, .171, 1.53, .026, .015, awake ? .023 : .006, _ink);
    final knee = V3(
      s * .115,
      seated ? .27 : s * step * .20,
      seated ? .60 : .36,
    );
    final foot = V3(s * .13, seated ? .30 : s * step * .34, seated ? .24 : .06);
    _rod(p, id, V3(s * .115, hip.y, hip.z), knee, .092, _ink);
    _rod(p, id, knee, foot, .071, _ink);
    _oval(p, id, foot.x, foot.y + .035, foot.z, .09, .14, .07, _hair);
    final elbow = V3(s * .35, .08 + arm * .13, 1.0 + arm * .12);
    final hand = V3(s * (.27 - .13 * arm), .10 + arm * .33, .79 + arm * .50);
    _rod(p, id, V3(s * .21, 0, 1.14), elbow, .064, shirt);
    _rod(p, id, elbow, hand, .049, _skin);
    _oval(p, id, hand.x, hand.y, hand.z, .057, .047, .065, _skin);
  }
  final cos = math.cos(recline), sin = math.sin(recline);
  for (final f in p.faces) {
    b.face(
      f.vertices
          .map(
            (v) => V3(
              x + scale * v.x,
              y + scale * (v.y * cos - v.z * sin),
              z + scale * (v.y * sin + v.z * cos),
            ),
          )
          .toList(),
      f.color,
      id: id,
    );
  }
}

void _bed(MeshBuilder b, String id) {
  b.box(-.60, -1.03, .125, 1.20, 2.04, .24, _wood, id: id);
  b.box(-.58, -1.01, .365, 1.16, 2.0, .14, _white, id: id);
  b.box(-.60, -1.03, .36, 1.20, .12, .56, _wood, id: id);
  _oval(b, id, 0, -.74, .56, .44, .22, .09, _cream);
}

void _table(
  MeshBuilder b,
  String id,
  double x,
  double y, {
  double height = .86,
  double w = 1.15,
}) {
  for (final dx in [-w * .40, w * .40])
    for (final dy in [-.28, .28]) {
      b.box(
        x + dx - .045,
        y + dy - .045,
        .125,
        .09,
        .09,
        height - .125,
        _wood,
        id: id,
      );
    }
  b.box(x - w / 2, y - .36, height, w, .72, .085, _wood, id: id);
}

void _plate(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  bool food = true,
}) {
  b.cylinder(x, y, z, .25, .04, _white, id: id, sides: 24);
  if (food) {
    _oval(b, id, x - .07, y, z + .075, .14, .115, .055, _gold);
    for (var i = 0; i < 3; i++) {
      _oval(
        b,
        id,
        x + .095 + i * .032,
        y - .075,
        z + .07,
        .044,
        .044,
        .038,
        _green,
      );
    }
  }
}

void _school(MeshBuilder b, String id, double x, double y) {
  b.box(x - .48, y - .32, .125, .96, .64, 1.06, _white, id: id);
  b.box(x - .54, y - .36, 1.185, 1.08, .72, .13, _red, id: id);
  b.box(x - .13, y + .323, .125, .26, .026, .63, _blue, id: id);
  for (final side in [-1.0, 1.0]) {
    b.box(x + side * .29 - .11, y + .324, .77, .22, .024, .24, _water, id: id);
  }
  b.cylinder(x, y + .338, 1.03, .12, .025, _gold, id: id, sides: 16);
}

void _vehicle(
  MeshBuilder b,
  String id,
  double x,
  double y, {
  bool bus = false,
}) {
  final length = bus ? 1.72 : 1.15;
  final width = bus ? .66 : .55;
  b.box(
    x - length / 2,
    y - width / 2,
    .26,
    length,
    width,
    .30,
    bus ? _gold : _red,
    id: id,
  );
  b.box(
    x - length * .38,
    y - width * .43,
    .56,
    length * .76,
    width * .86,
    bus ? .55 : .28,
    _water,
    id: id,
  );
  b.box(
    x - length * .40,
    y - width / 2,
    bus ? 1.11 : .84,
    length * .80,
    width,
    .085,
    bus ? _gold : _red,
    id: id,
  );
  for (final side in [-1.0, 1.0]) {
    for (final end in [-1.0, 1.0]) {
      _oval(
        b,
        id,
        x + end * length * .31,
        y + side * width * .49,
        .28,
        .18,
        .078,
        .18,
        _ink,
      );
      _oval(
        b,
        id,
        x + end * length * .31,
        y + side * width * .55,
        .28,
        .085,
        .027,
        .085,
        _steel,
      );
    }
  }
  if (bus) {
    for (var i = 1; i <= 3; i++) {
      b.box(
        x - length * .38 + i * length * .19,
        y - width * .44,
        .57,
        .035,
        width * .88,
        .53,
        _gold,
        id: id,
      );
    }
    b.box(
      x + length * .22,
      y + width * .505,
      .30,
      .28,
      .03,
      .66,
      _blue,
      id: id,
    );
  }
}

void _book(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double lift = 0,
}) {
  b.box(x - .27, y - .19, z, .54, .38, .035, _blue, id: id);
  b.box(x - .25, y - .17, z + .035, .25, .34, .04, _white, id: id);
  b.face(
    [
      V3(x, y - .17, z + .075),
      V3(x + .25, y - .17, z + .075 + lift),
      V3(x + .25, y + .17, z + .075 + lift),
      V3(x, y + .17, z + .075),
    ],
    _white,
    id: id,
  );
}

void _market(MeshBuilder b, String id) {
  _table(b, id, .55, -.18, height: .66, w: 1.30);
  for (final x in [-.12, 1.22]) {
    b.box(x, -.58, .125, .07, .07, 1.70, _wood, id: id);
  }
  for (var i = 0; i < 6; i++) {
    b.box(
      -.18 + i * .245,
      -.67,
      1.82,
      .245,
      .91,
      .085,
      i.isEven ? _red : _white,
      id: id,
    );
  }
  for (var i = 0; i < 4; i++) {
    for (var j = 0; j < 2; j++) {
      _oval(
        b,
        id,
        .08 + i * .29,
        -.37 + j * .25,
        .81,
        .10,
        .10,
        .10,
        (i + j).isEven ? _green : _gold,
      );
    }
  }
}

MeshBuilder _build(String id, double t) {
  final b = MeshBuilder();
  _base(b, id);
  final wave = math.sin(t * math.pi), walk = math.sin(t * math.pi * 2);
  switch (id) {
    case 't019_0A':
      _bed(b, id);
      // Person remains lying down; eyes open and arms stretch on waking.
      _person(
        b,
        id,
        0,
        .71,
        .67,
        scale: .74,
        recline: math.pi / 2,
        awake: t > .20,
        arm: wave * .7,
      );
      b.box(-.52, -.02, .76, 1.04, .80, .10, _blue, id: id);
      b.box(.74, -.83, .125, .43, .43, .48, _wood, id: id);
      b.cylinder(.95, -.62, .61, .16, .10, _gold, id: id, sides: 16);
      break;
    case 't019_0B':
      _bed(b, id);
      // Rise from seated posture beside bed; legs extend and torso rises.
      _person(
        b,
        id,
        .91,
        .15,
        .125 + (1 - t) * .18,
        seated: t < .5,
        recline: (1 - t) * .24,
        arm: wave * .4,
      );
      break;
    case 't019_0C':
      b.box(-.62, -.65, .125, 1.24, 1.30, .10, _steel, id: id);
      b.box(-.62, -.65, .225, .07, 1.30, 1.78, _water, id: id);
      b.box(-.62, -.65, .225, 1.24, .07, 1.78, _steel, id: id);
      _rod(
        b,
        id,
        const V3(.18, -.55, 1.98),
        const V3(.18, -.10, 1.98),
        .037,
        _steel,
      );
      b.cylinder(.18, -.10, 1.93, .18, .065, _steel, id: id, sides: 16);
      // Fully clothed symbolic demonstration for a child-friendly study scene.
      _person(
        b,
        id,
        0,
        0,
        .225,
        scale: .88,
        arm: .35 + wave * .42,
        shirt: _blue,
      );
      for (var i = 0; i < 12; i++) {
        final z = 1.91 - ((i * .137 + t * .70) % 1.15);
        _rod(
          b,
          id,
          V3(-.02 + (i % 4) * .10, -.14 + (i % 3) * .10, z),
          V3(-.02 + (i % 4) * .10, -.14 + (i % 3) * .10, z - .10),
          .012,
          _water,
        );
      }
      break;
    case 't019_0D':
      _person(
        b,
        id,
        -.30,
        0,
        .125,
        arm: wave * .8,
        shirt: t > .5 ? _blue : _teal,
      );
      b.box(.58, -.60, .125, .76, .65, 1.55, _wood, id: id);
      b.box(.64, -.53, 1.41, .64, .52, .07, _cream, id: id);
      // A spare shirt moves toward the torso as dressing progresses.
      final x = .86 - .92 * t, z = .98 + .23 * wave;
      b.box(x - .18, .27, z - .20, .36, .075, .40, _blue, id: id);
      for (final s in [-1.0, 1.0]) {
        b.box(x + s * .23 - .10, .27, z + .05, .20, .075, .14, _blue, id: id);
      }
      break;
    case 't019_0E':
      _person(b, id, -.62, -.16, .27, seated: true, arm: wave * .8);
      _table(b, id, .28, .36, height: .78);
      _plate(b, id, .15, .36, .87, food: t < .70);
      final z = .93 + .62 * wave;
      _rod(b, id, V3(-.39, .22, z), V3(-.12, .22, z), .023, _steel);
      _oval(b, id, -.12, .22, z, .08, .045, .022, _steel);
      b.cylinder(.62, .37, .87, .09, .21, _blue, id: id, sides: 12);
      break;
    case 't019_0F':
      _person(b, id, -.60, -.28, .125, arm: .35 + wave * .55);
      _table(b, id, .46, .30, height: .88);
      b.box(.03, .01, .965, .64, .47, .035, _wood, id: id);
      b.box(.12, .10, 1.00, .38, .28, .045, _cream, id: id);
      b.box(.14, .12, 1.045 + .24 * (1 - t), .34, .24, .025, _green, id: id);
      b.box(.12, .10, 1.07 + .42 * (1 - t), .38, .28, .045, _cream, id: id);
      b.box(.76, .12, .965, .32, .39, .17, _blue, id: id);
      break;
    case 't019_0G':
      _school(b, id, .89, -.60);
      _person(b, id, -1.03 + .85 * t, .55, .125, scale: .82, step: walk);
      _person(
        b,
        id,
        -.45 + .85 * t,
        .55,
        .125,
        scale: .52,
        step: -walk,
        shirt: _violet,
      );
      b.box(-.60 + .85 * t, .38, .75, .19, .15, .24, _gold, id: id);
      break;
    case 't019_0H':
      _school(b, id, .99, -.58);
      _vehicle(b, id, -.75 + .54 * t, .36, bus: true);
      _person(
        b,
        id,
        -1.17 + .42 * t,
        .88,
        .125,
        scale: .50,
        step: walk,
        shirt: _violet,
      );
      break;
    case 't019_0I':
      b.box(-1.5, -.04, .125, 3.0, .72, .025, _ink, id: id);
      for (var i = 0; i < 6; i++) {
        b.box(-1.42 + i * .49, .30, .15, .25, .035, .008, _white, id: id);
      }
      b.box(.88, -1.02, .125, .55, .66, 1.54, _steel, id: id);
      for (var i = 0; i < 4; i++) {
        b.box(1.00, -.35, .37 + i * .29, .27, .025, .16, _water, id: id);
      }
      _vehicle(b, id, -.90 + 1.48 * t, .32);
      _oval(b, id, -1.03 + 1.48 * t, .32, .72, .07, .07, .08, _skin);
      break;
    case 't019_0J':
      b.box(-1.29, -.77, .125, 2.58, .07, 1.66, _white, id: id);
      b.box(-1.10, -.68, .81, 2.20, .04, .79, _green, id: id);
      _person(b, id, .77, -.31, .125, scale: .70, arm: wave * .6);
      _person(
        b,
        id,
        -.67,
        .20,
        .30,
        scale: .50,
        seated: true,
        arm: wave * .25,
        shirt: _violet,
      );
      _table(b, id, -.54, .56, height: .66, w: .89);
      _book(b, id, -.54, .56, .745, lift: .22 * wave);
      break;
    case 't019_0K':
      _person(b, id, -.58, -.19, .29, seated: true, arm: .20 + wave * .45);
      _table(b, id, .40, .39, height: .82);
      b.box(.18, .21, .905, .53, .34, .045, _ink, id: id);
      b.box(.18, .22, .95, .53, .055, .38, _steel, id: id);
      b.box(.21, .278, .99, .47, .02, .29, _water, id: id);
      for (var i = 0; i < 6; i++) {
        b.box(.22 + i * .075, .37, .955, .045, .055, .014, _white, id: id);
      }
      b.box(.78, .23, .905, .26, .33, .05, _white, id: id);
      break;
    case 't019_0L':
      _market(b, id);
      _person(
        b,
        id,
        -.79 + .30 * t,
        .47,
        .125,
        scale: .82,
        arm: wave * .55,
        step: walk,
      );
      b.vessel(
        -.68 + .30 * t,
        .85,
        .18 + .18 * wave,
        .20,
        .25,
        _wood,
        _cream,
        id: id,
        sides: 16,
      );
      _oval(
        b,
        id,
        -.68 + .30 * t,
        .85,
        .44 + .18 * wave,
        .09,
        .09,
        .09,
        _green,
      );
      break;
  }
  return b;
}

/// Life milestones and fictional document examples. These are educational
/// illustrations, not official credentials or templates for reproduction.
const lifeActionIds = <String>{
  't020_0A',
  't020_0B',
  't020_0C',
  't020_0D',
  't020_0E',
  't020_0F',
  't020_0G',
  't020_0H',
  't020_0J',
  't020_0K',
  't020_0L',
};
const lifeDocumentIds = <String>{
  't020_11',
  't020_12',
  't020_13',
  't020_14',
  't020_15',
  't020_16',
  't020_17',
  't020_18',
  't020_19',
};
const lifeMeshIds = <String>{...lifeActionIds, ...lifeDocumentIds};
bool hasLifeAction(String id) => lifeActionIds.contains(id);
List<MeshFace> lifeMeshFaces(String id) => lifeMeshIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_lifeScene(id, .55).faces),
      )
    : const [];
List<MeshFace> lifeActionFaces(String id, double phase) => hasLifeAction(id)
    ? List.unmodifiable(
        _lifeScene(
          id,
          phase.isFinite ? phase.clamp(0.0, 1.0).toDouble() : 0.0,
        ).faces,
      )
    : const [];

void _document(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double w = .65,
  double d = .84,
  Color accent = _blue,
  bool portrait = false,
  bool seal = false,
  bool ribbon = false,
  bool signature = false,
}) {
  b.box(x - w / 2, y - d / 2, z, w, d, .035, _white, id: id);
  b.box(
    x - w * .43,
    y + d * .28,
    z + .035,
    w * .86,
    d * .10,
    .012,
    accent,
    id: id,
  );
  for (var i = 0; i < 4; i++) {
    b.box(
      x - w * .40,
      y + d * .12 - i * d * .11,
      z + .035,
      w * (i == 3 ? .45 : .70),
      d * .026,
      .010,
      _steel,
      id: id,
    );
  }
  if (portrait) {
    b.box(
      x - w * .40,
      y - d * .37,
      z + .046,
      w * .29,
      d * .34,
      .012,
      _cream,
      id: id,
    );
    _oval(
      b,
      id,
      x - w * .255,
      y - d * .23,
      z + .071,
      w * .077,
      d * .069,
      .020,
      _skin,
    );
    _oval(
      b,
      id,
      x - w * .255,
      y - d * .30,
      z + .071,
      w * .12,
      d * .064,
      .020,
      accent,
    );
  }
  if (seal) {
    b.cylinder(
      x + w * .28,
      y - d * .28,
      z + .047,
      w * .12,
      .025,
      _gold,
      id: id,
      sides: 20,
    );
    b.cylinder(
      x + w * .28,
      y - d * .28,
      z + .072,
      w * .076,
      .012,
      accent,
      id: id,
      sides: 12,
    );
  }
  if (ribbon) {
    for (final side in [-1.0, 1.0]) {
      b.box(
        x + w * .27 + side * w * .04,
        y - d * .43,
        z + .045,
        w * .055,
        d * .20,
        .016,
        _red,
        id: id,
      );
    }
  }
  if (signature) {
    for (var i = 0; i < 5; i++) {
      final dx = x - w * .35 + i * w * .073;
      _rod(
        b,
        id,
        V3(dx, y - d * .34, z + .05),
        V3(dx + w * .068, y - d * .34 + (i.isEven ? .065 : -.035), z + .05),
        .008,
        accent,
      );
    }
  }
}

void _cap(MeshBuilder b, String id, double x, double y, double z) {
  b.cylinder(x, y, z, .20, .12, _ink, id: id, sides: 16);
  b.box(x - .32, y - .32, z + .12, .64, .64, .045, _ink, id: id);
  b.cylinder(x, y, z + .165, .035, .025, _gold, id: id, sides: 10);
  _rod(b, id, V3(x, y, z + .18), V3(x + .29, y + .26, z + .18), .016, _gold);
  _rod(
    b,
    id,
    V3(x + .29, y + .26, z + .18),
    V3(x + .29, y + .26, z - .04),
    .021,
    _gold,
  );
}

void _scroll(MeshBuilder b, String id, double x, double y, double z) {
  _rod(b, id, V3(x - .29, y, z), V3(x + .29, y, z), .085, _cream);
  _rod(b, id, V3(x - .06, y, z), V3(x + .06, y, z), .091, _red);
}

void _suitcase(MeshBuilder b, String id, double x, double y, double z) {
  b.box(x - .27, y - .15, z, .54, .30, .45, _blue, id: id);
  for (final s in [-1.0, 1.0]) {
    b.box(x + s * .16 - .025, y - .153, z, .05, .306, .45, _wood, id: id);
  }
  b.box(x - .09, y - .045, z + .45, .18, .09, .055, _ink, id: id);
}

void _heart(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double size,
) {
  _oval(
    b,
    id,
    x - size * .23,
    y,
    z + size * .15,
    size * .30,
    size * .15,
    size * .30,
    _red,
  );
  _oval(
    b,
    id,
    x + size * .23,
    y,
    z + size * .15,
    size * .30,
    size * .15,
    size * .30,
    _red,
  );
  b.face(
    [
      V3(x - size * .50, y + .06, z + size * .12),
      V3(x, y + .06, z - size * .50),
      V3(x + size * .50, y + .06, z + size * .12),
    ],
    _red,
    id: id,
  );
}

void _ring(MeshBuilder b, String id, double x, double y, double z) {
  const n = 20, r = .16, inner = .105;
  for (var i = 0; i < n; i++) {
    final a = i * 2 * math.pi / n, c = (i + 1) * 2 * math.pi / n;
    V3 v(double angle, double radius, double h) =>
        V3(x + radius * math.cos(angle), y + radius * math.sin(angle), z + h);
    b.face(
      [v(a, r, .04), v(c, r, .04), v(c, inner, .04), v(a, inner, .04)],
      _gold,
      id: id,
    );
    b.face([v(a, r, 0), v(c, r, 0), v(c, r, .04), v(a, r, .04)], _gold, id: id);
    b.face(
      [v(c, inner, 0), v(a, inner, 0), v(a, inner, .04), v(c, inner, .04)],
      _gold,
      id: id,
    );
  }
}

MeshBuilder _lifeScene(String id, double t) {
  final b = MeshBuilder();
  _base(b, id);
  final wave = math.sin(t * math.pi);
  switch (id) {
    case 't020_0A':
      // Hospital bassinet and swaddled newborn; parent reaches toward infant.
      b.box(.20, -.38, .125, 1.0, .74, .55, _steel, id: id);
      b.box(.15, -.43, .67, 1.10, .84, .16, _white, id: id);
      _oval(b, id, .69, -.05, .88, .36, .23, .13, _cream);
      _oval(b, id, .40, -.05, .98, .17, .15, .16, _skin);
      _oval(b, id, .39 + .015 * wave, .09, .99, .023, .012, .013, _ink);
      _person(b, id, -.58, .25, .125, scale: .90, arm: .38 + .30 * wave);
      break;
    case 't020_0B':
      _school(b, id, .75, -.55);
      _person(
        b,
        id,
        -.98 + 1.15 * t,
        .43,
        .125,
        scale: .58,
        step: math.sin(t * math.pi * 2),
        shirt: _violet,
      );
      b.box(-1.09 + 1.15 * t, .19, .64, .22, .16, .26, _gold, id: id);
      _book(b, id, .79, .50, .125, lift: .12 * wave);
      break;
    case 't020_0C':
      // Moving between two homes, with luggage and a symbolic route.
      _school(b, id, -1.0, -.70);
      b.box(.68, -1.0, .125, .82, .65, .85, _white, id: id);
      b.box(.62, -1.04, .975, .94, .73, .10, _red, id: id);
      b.box(.97, -.35, .125, .19, .026, .50, _blue, id: id);
      for (var i = 0; i < 5; i++) {
        b.box(-.85 + i * .40, .38, .125, .18, .035, .02, _gold, id: id);
      }
      _person(
        b,
        id,
        -.90 + 1.65 * t,
        .64,
        .125,
        scale: .72,
        step: math.sin(t * math.pi * 2),
      );
      _suitcase(b, id, -.58 + 1.65 * t, .78, .125);
      break;
    case 't020_0D':
      b.box(-1.16, -.62, .125, 2.32, 1.18, .24, _wood, id: id);
      _person(b, id, -.47, 0, .365, scale: .83, shirt: _ink, arm: wave * .55);
      _cap(b, id, -.47, -.015, 1.79);
      _person(b, id, .55, 0, .365, scale: .83, arm: .35 + .27 * wave);
      _scroll(b, id, .28 - .55 * t, .30, 1.22 + .12 * wave);
      break;
    case 't020_0E':
      b.box(-1.45, .11, .125, 2.90, .80, .025, _ink, id: id);
      _vehicle(b, id, -.76 + 1.22 * t, .39);
      _person(b, id, .76, -.58, .125, scale: .67, arm: .3 + .4 * wave);
      for (var i = 0; i < 4; i++) {
        b.box(-1.20 + i * .70, .46, .151, .35, .03, .009, _white, id: id);
      }
      _oval(b, id, -.87 + 1.22 * t, .39, .72, .085, .07, .08, _skin);
      break;
    case 't020_0F':
      // Enlistment desk and an unarmed uniformed recruit.
      _person(b, id, -.52, .18, .125, shirt: _green, arm: .25 + .5 * wave);
      b.cylinder(-.52, .18, 1.82, .22, .075, _green, id: id, sides: 16);
      b.box(-.68, .33, 1.82, .32, .13, .035, _green, id: id);
      _table(b, id, .70, .33, height: .82, w: .89);
      _document(
        b,
        id,
        .70,
        .33,
        .905,
        w: .46,
        d: .58,
        accent: _green,
        signature: true,
      );
      _rod(
        b,
        id,
        const V3(.55, .42, .96),
        V3(.80 - .25 * t, .42, .96),
        .014,
        _ink,
      );
      break;
    case 't020_0G':
      _person(b, id, -.66, -.20, .29, seated: true, arm: .25 + .55 * wave);
      _person(
        b,
        id,
        .65,
        -.20,
        .29,
        seated: true,
        shirt: _violet,
        arm: .25 + .55 * wave,
      );
      _table(b, id, 0, .53, height: .76, w: 1.22);
      _document(b, id, 0, .53, .845, w: .42, d: .54, signature: true);
      _suitcase(b, id, -.91, .64, .125);
      break;
    case 't020_0H':
      _person(b, id, -.48, .02, .125, arm: wave * .70);
      _person(b, id, .59, .02, .125, shirt: _violet, arm: .35 + wave * .25);
      _document(
        b,
        id,
        .38 - .70 * t,
        .35,
        1.16 + .10 * wave,
        w: .42,
        d: .50,
        seal: true,
        ribbon: true,
      );
      b.box(.92, -.62, .125, .055, .055, 1.65, _wood, id: id);
      b.box(.975, -.62, 1.40, .45, .035, .29, _blue, id: id);
      break;
    case 't020_0J':
      // College entrance with columns, stairs, student carrying books.
      for (var i = 0; i < 3; i++) {
        b.box(
          .08 - i * .05,
          -.82 - i * .14,
          .125,
          1.30 + i * .10,
          .42 + i * .14,
          .10 * (3 - i),
          _steel,
          id: id,
        );
      }
      for (var i = 0; i < 3; i++) {
        b.cylinder(
          .24 + i * .46,
          -.60,
          .43,
          .085,
          .94,
          _white,
          id: id,
          sides: 14,
        );
      }
      b.box(.05, -.84, 1.37, 1.40, .48, .14, _wood, id: id);
      _person(
        b,
        id,
        -1.05 + .78 * t,
        .49,
        .125,
        scale: .88,
        step: math.sin(t * math.pi * 2),
        arm: .5,
      );
      _book(b, id, -1.05 + .78 * t, .85, .98, lift: .025);
      break;
    case 't020_0K':
      _person(b, id, -.70 + .20 * t, .10, .125, scale: .85, arm: wave * .65);
      _person(
        b,
        id,
        .70 - .20 * t,
        .10,
        .125,
        scale: .85,
        arm: wave * .65,
        shirt: _violet,
      );
      _heart(b, id, 0, .30, 1.66 + .20 * wave, .58);
      break;
    case 't020_0L':
      for (final s in [-1.0, 1.0]) {
        b.box(s * 1.03 - .075, -.56, .125, .15, .15, 1.90, _wood, id: id);
      }
      b.box(-1.10, -.56, 1.99, 2.20, .15, .12, _wood, id: id);
      for (var i = 0; i < 7; i++) {
        _oval(
          b,
          id,
          -.90 + i * .30,
          -.43,
          2.10,
          .10,
          .10,
          .10,
          i.isEven ? _red : _green,
        );
      }
      _person(
        b,
        id,
        -.53,
        .12,
        .125,
        scale: .9,
        shirt: _white,
        arm: .30 + .55 * wave,
      );
      _person(
        b,
        id,
        .53,
        .12,
        .125,
        scale: .9,
        shirt: _ink,
        arm: .30 + .55 * wave,
      );
      _ring(b, id, -.32 + .25 * t, .61, 1.14 + .1 * wave);
      _ring(b, id, .32 - .25 * t, .61, 1.14 + .1 * wave);
      break;
    case 't020_11':
      _document(
        b,
        id,
        0,
        0,
        .125,
        w: 1.14,
        d: 1.52,
        accent: _teal,
        seal: true,
        signature: true,
      );
      _oval(b, id, -.35, .77, .23, .14, .12, .09, _skin);
      break;
    case 't020_12':
      _document(
        b,
        id,
        0,
        0,
        .125,
        w: 1.22,
        d: .91,
        accent: _ink,
        seal: true,
        ribbon: true,
      );
      _scroll(b, id, .08, -.73, .25);
      break;
    case 't020_13':
      _document(
        b,
        id,
        0,
        0,
        .125,
        w: 1.46,
        d: .85,
        accent: _green,
        portrait: true,
        signature: true,
      );
      b.box(.43, -.25, .17, .16, .11, .02, _green, id: id);
      break;
    case 't020_14':
      _document(
        b,
        id,
        0,
        0,
        .125,
        w: 1.46,
        d: .85,
        accent: _blue,
        portrait: true,
        signature: true,
      );
      b.cylinder(.45, -.24, .17, .13, .028, _ink, id: id, sides: 16);
      b.cylinder(.45, -.24, .198, .075, .014, _white, id: id, sides: 12);
      break;
    case 't020_15':
      _document(b, id, 0, 0, .125, w: 1.35, d: .82, accent: _violet);
      b.box(-.44, -.21, .172, .88, .13, .018, _blue, id: id);
      break;
    case 't020_16':
      _document(
        b,
        id,
        0,
        0,
        .125,
        w: 1.24,
        d: 1.52,
        accent: _gold,
        portrait: true,
        seal: true,
        signature: true,
      );
      break;
    case 't020_17':
      _document(
        b,
        id,
        0,
        0,
        .125,
        w: 1.32,
        d: 1.00,
        accent: _violet,
        seal: true,
        ribbon: true,
        signature: true,
      );
      _cap(b, id, .62, -.75, .15);
      break;
    case 't020_18':
      _document(
        b,
        id,
        0,
        0,
        .125,
        w: 1.18,
        d: 1.50,
        accent: _red,
        seal: true,
        signature: true,
      );
      _ring(b, id, -.24, -.83, .13);
      _ring(b, id, .24, -.83, .13);
      break;
    case 't020_19':
      b.box(-.59, -.78, .125, 1.18, 1.56, .15, _ink, id: id);
      b.box(-.54, -.74, .277, 1.08, 1.48, .048, _cream, id: id);
      b.box(-.59, -.78, .325, 1.18, 1.56, .075, _blue, id: id);
      b.cylinder(0, .08, .401, .23, .022, _gold, id: id, sides: 24);
      for (var i = 0; i < 3; i++) {
        b.box(-.13, -.02 + i * .10, .424, .26, .018, .008, _blue, id: id);
      }
      b.box(-.018, -.13, .424, .036, .42, .008, _blue, id: id);
      break;
  }
  return b;
}

// Graduation scenes are original contextual study illustrations.
const graduationWordIds = <String>{
  't022_01',
  't022_02',
  't022_03',
  't022_04',
  't022_05',
  't022_06',
  't022_07',
  't022_08',
  't022_09',
  't022_010',
  't022_011',
  't022_112',
  't022_114',
  't022_115',
  't022_116',
  't022_117',
};
const graduationActionIds = <String>{
  't022_0B',
  't022_0C',
  't022_0D',
  't022_0E',
  't022_1F',
  't022_1G',
  't022_1H',
  't022_1J',
};
const graduationMeshIds = <String>{
  ...graduationWordIds,
  ...graduationActionIds,
};
bool hasGraduationAction(String id) => graduationActionIds.contains(id);
List<MeshFace> graduationMeshFaces(String id) => graduationMeshIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_graduationScene(id, .5).faces),
      )
    : const [];
List<MeshFace> graduationActionFaces(String id, double phase) =>
    hasGraduationAction(id)
    ? List.unmodifiable(
        _graduationScene(
          id,
          phase.isFinite ? phase.clamp(0.0, 1.0).toDouble() : 0.0,
        ).faces,
      )
    : const [];

void _gown(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double scale,
) {
  // Flared robe with front gold stole and broad sleeves.
  final top = z + 1.13 * scale, bottom = z + .22 * scale;
  for (var i = 0; i < 12; i++) {
    final a = i * math.pi / 6, c = (i + 1) * math.pi / 6;
    V3 point(double angle, double radius, double height) => V3(
      x + radius * scale * math.cos(angle),
      y + radius * .65 * scale * math.sin(angle),
      height,
    );
    b.face(
      [
        point(a, .24, top),
        point(c, .24, top),
        point(c, .38, bottom),
        point(a, .38, bottom),
      ],
      _ink,
      id: id,
    );
  }
  for (final s in [-1.0, 1.0]) {
    _rod(
      b,
      id,
      V3(x + s * .20 * scale, y, top),
      V3(x + s * .39 * scale, y, z + .62 * scale),
      .13 * scale,
      _ink,
    );
    _rod(
      b,
      id,
      V3(x + s * .07 * scale, y + .17 * scale, top),
      V3(x + s * .13 * scale, y + .24 * scale, z + .45 * scale),
      .035 * scale,
      _gold,
    );
  }
}

void _graduate(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double scale = .8,
  bool diploma = false,
}) {
  _person(b, id, x, y, z, scale: scale, shirt: _ink, arm: diploma ? .7 : 0);
  _gown(b, id, x, y, z, scale);
  if (scale >= .7) {
    _cap(b, id, x, y, z + 1.67 * scale);
  } else {
    b.box(x - .19, y - .19, z + 1.73 * scale, .38, .38, .035, _ink, id: id);
    b.cylinder(x, y, z + 1.62 * scale, .13, .08, _ink, id: id, sides: 12);
  }
  if (diploma) _scroll(b, id, x, y + .34, z + 1.15 * scale);
}

void _stage(MeshBuilder b, String id) {
  b.box(-1.32, -.81, .125, 2.64, 1.56, .29, _wood, id: id);
  for (var i = 0; i < 3; i++) {
    b.box(-.48, .75 + i * .13, .125, .96, .14, .23 - i * .065, _steel, id: id);
  }
  for (final x in [-1.27, 1.02]) {
    b.box(x, -.81, .415, .25, .10, 1.64, _violet, id: id);
  }
  b.box(-1.32, -.83, 1.91, 2.64, .14, .16, _violet, id: id);
}

void _podium(MeshBuilder b, String id, double x, double y, double z) {
  b.box(x - .38, y - .28, z, .76, .56, .08, _wood, id: id);
  b.box(x - .27, y - .19, z + .08, .54, .38, .86, _wood, id: id);
  b.box(x - .42, y - .29, z + .94, .84, .58, .12, _wood, id: id);
  b.box(x - .20, y + .196, z + .28, .40, .02, .36, _gold, id: id);
  _rod(
    b,
    id,
    V3(x + .24, y - .12, z + 1.06),
    V3(x + .12, y + .02, z + 1.32),
    .022,
    _ink,
  );
  _oval(b, id, x + .12, y + .02, z + 1.32, .05, .065, .035, _ink);
}

void _camera(MeshBuilder b, String id, double x, double y, double z) {
  b.box(x - .25, y - .10, z - .15, .50, .20, .30, _ink, id: id);
  _oval(b, id, x, y + .16, z, .145, .12, .145, _steel);
  _oval(b, id, x, y + .265, z, .105, .026, .105, _blue);
  b.box(x - .17, y - .065, z + .15, .18, .13, .055, _ink, id: id);
}

void _chair(MeshBuilder b, String id, double x, double y) {
  for (final dx in [-.14, .14])
    for (final dy in [-.13, .13]) {
      b.box(x + dx - .023, y + dy - .023, .125, .046, .046, .28, _wood, id: id);
    }
  b.box(x - .18, y - .16, .405, .36, .32, .055, _blue, id: id);
  b.box(x - .18, y - .17, .46, .36, .06, .34, _blue, id: id);
}

void _danceTiles(MeshBuilder b, String id) {
  for (var i = 0; i < 5; i++)
    for (var j = 0; j < 4; j++) {
      b.box(
        -1.25 + i * .5,
        -.9 + j * .45,
        .125,
        .49,
        .44,
        .045,
        (i + j).isEven ? _violet : _white,
        id: id,
      );
    }
}

void _turnPerson(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double angle, {
  Color shirt = _teal,
  double arm = 0,
  double scale = .85,
}) {
  final p = MeshBuilder();
  _person(p, id, 0, 0, 0, scale: scale, shirt: shirt, arm: arm);
  final c = math.cos(angle), s = math.sin(angle);
  for (final face in p.faces) {
    b.face(
      face.vertices
          .map((v) => V3(x + v.x * c - v.y * s, y + v.x * s + v.y * c, z + v.z))
          .toList(),
      face.color,
      id: id,
    );
  }
}

MeshBuilder _graduationScene(String id, double t) {
  final b = MeshBuilder();
  _base(b, id);
  final wave = math.sin(t * math.pi), beat = math.sin(t * math.pi * 2);
  switch (id) {
    case 't022_01':
      for (var i = 0; i < 4; i++) {
        _graduate(b, id, -1.05 + i * .70, -.42, .125, scale: .64);
      }
      for (var i = 0; i < 3; i++) {
        _graduate(b, id, -.7 + i * .70, .49, .125, scale: .64);
      }
      break;
    case 't022_02':
      _gown(b, id, 0, 0, .16, 1.48);
      _rod(b, id, const V3(-.40, 0, 1.86), const V3(.40, 0, 1.86), .032, _wood);
      _rod(b, id, const V3(0, 0, 1.86), const V3(0, 0, 2.08), .028, _steel);
      break;
    case 't022_03':
      _cap(b, id, 0, 0, .125);
      break;
    case 't022_04':
      _stage(b, id);
      break;
    case 't022_05':
      _podium(b, id, 0, 0, .125);
      break;
    case 't022_06':
      _graduate(b, id, 0, 0, .125, scale: 1, diploma: true);
      break;
    case 't022_07':
      _document(
        b,
        id,
        0,
        0,
        .125,
        w: 1.65,
        d: 1.18,
        seal: true,
        ribbon: true,
        signature: true,
      );
      _scroll(b, id, 0, -.79, .25);
      break;
    case 't022_08':
      _stage(b, id);
      _graduate(b, id, -.45, -.22, .415, scale: .78);
      _podium(b, id, -.45, .13, .415);
      // Honor cord, manuscript and fellow graduates distinguish the student speaker.
      _book(b, id, -.45, .13, 1.475);
      _graduate(b, id, .65, -.20, .415, scale: .60);
      break;
    case 't022_09':
      _stage(b, id);
      _person(b, id, 0, -.28, .415, scale: .9, shirt: _violet, arm: .55);
      _podium(b, id, 0, .17, .415);
      _graduate(b, id, .93, -.34, .415, scale: .55);
      break;
    case 't022_010':
      for (var row = 0; row < 2; row++)
        for (var i = 0; i < 3; i++) {
          final x = -.78 + i * .78, y = -.50 + row * .88;
          _chair(b, id, x, y);
          _person(
            b,
            id,
            x,
            y,
            .30,
            scale: .57,
            seated: true,
            shirt: i.isEven ? _teal : _violet,
          );
        }
      break;
    case 't022_011':
      _person(b, id, -.43, 0, .125, arm: 1.05, shirt: _blue);
      _camera(b, id, -.43, .47, 1.43);
      _graduate(b, id, .71, -.32, .125, scale: .70);
      break;
    case 't022_112':
      _person(b, id, -.65, -.25, .125, shirt: _white, arm: .6);
      b.cylinder(-.65, -.25, 1.78, .20, .16, _white, id: id, sides: 12);
      _table(b, id, .49, .28, height: .78, w: 1.45);
      for (var i = 0; i < 3; i++) {
        _plate(b, id, .02 + i * .45, .28, .865);
      }
      break;
    case 't022_114':
      _table(b, id, 0, 0, height: .72, w: 1.05);
      _plate(b, id, 0, 0, .805);
      _person(b, id, -.92, .13, .125, scale: .73, shirt: _violet, arm: .4);
      _person(b, id, .92, .13, .125, scale: .73, shirt: _blue, arm: .4);
      _person(b, id, 0, -.67, .125, scale: .73, shirt: _red, arm: .4);
      break;
    case 't022_115':
      for (final x in [-1.16, 1.16]) {
        b.box(x - .035, -.23, .125, .07, .07, 1.68, _wood, id: id);
      }
      b.box(-1.12, -.25, 1.12, 2.24, .04, .61, _violet, id: id);
      for (var i = 0; i < 7; i++) {
        b.box(-.88 + i * .27, -.20, 1.22, .12, .025, .08, _gold, id: id);
      }
      _cap(b, id, 0, -.19, 1.47);
      break;
    case 't022_116':
      _danceTiles(b, id);
      break;
    case 't022_117':
      _person(b, id, 0, -.35, .125, shirt: _violet, arm: .5);
      _table(b, id, 0, .29, height: .83, w: 1.64);
      for (final x in [-.48, .48]) {
        b.cylinder(x, .29, .915, .24, .035, _ink, id: id, sides: 24);
        b.cylinder(x, .29, .95, .09, .015, _red, id: id, sides: 14);
      }
      for (var i = 0; i < 4; i++) {
        b.box(-.12 + i * .08, .18, .92, .035, .19, .025, _steel, id: id);
      }
      break;
    case 't022_0B':
      // Hands move from apart to contact and separate.
      _person(b, id, 0, 0, .125, arm: .5 + 1.5 * wave, shirt: _blue);
      break;
    case 't022_0C':
      _person(b, id, 0, 0, .125, arm: .40 + .20 * wave, shirt: _violet);
      for (final s in [-1.0, 1.0]) {
        _oval(b, id, s * .068, .192, 1.65 - .30 * t, .025, .018, .062, _water);
      }
      break;
    case 't022_0D':
      _person(b, id, -.58, 0, .125, shirt: _blue, arm: .25 + .8 * wave);
      _camera(b, id, -.58, .27 + .20 * wave, 1.04 + .39 * wave);
      _graduate(b, id, .77, -.25, .125, scale: .70);
      if (t > .40 && t < .60) {
        _oval(b, id, -.58, .56, 1.60, .19, .10, .16, _gold);
      }
      break;
    case 't022_0E':
      _person(b, id, 0, -.31, .125, shirt: _violet, arm: .3 + .7 * wave);
      _podium(b, id, 0, .14, .125);
      _book(b, id, 0, .14, 1.185, lift: .12 * wave);
      break;
    case 't022_1F':
      // Cheek kiss greeting: face one another, approach briefly, then separate.
      _turnPerson(
        b,
        id,
        -.62 + .43 * wave,
        0,
        .125,
        -math.pi / 2,
        shirt: _teal,
        scale: .8,
      );
      _turnPerson(
        b,
        id,
        .62 - .43 * wave,
        .12,
        .125,
        math.pi / 2,
        shirt: _violet,
        scale: .8,
      );
      break;
    case 't022_1G':
      _turnPerson(
        b,
        id,
        -.69 + .36 * wave,
        0,
        .125,
        -math.pi / 2,
        arm: wave,
        shirt: _blue,
      );
      _turnPerson(
        b,
        id,
        .69 - .36 * wave,
        0,
        .125,
        math.pi / 2,
        arm: wave,
        shirt: _red,
      );
      break;
    case 't022_1H':
      _person(
        b,
        id,
        0,
        0,
        .125 + .045 * wave,
        recline: .08 * beat,
        arm: .35 + .3 * wave,
      );
      _oval(b, id, 0, .187, 1.55, .075, .024, .025 + .04 * wave, _ink);
      break;
    case 't022_1J':
      _danceTiles(b, id);
      _person(
        b,
        id,
        -.52 + .22 * beat,
        0,
        .17,
        arm: .55 + .30 * beat,
        step: beat,
        shirt: _red,
      );
      _person(
        b,
        id,
        .52 - .22 * beat,
        .23,
        .17,
        arm: .55 - .30 * beat,
        step: -beat,
        shirt: _blue,
      );
      break;
  }
  return b;
}

/// Housing process scenes are contextual, study-only demonstrations.
const findingHomeIds = <String>{
  't024_04',
  't024_0B',
  't024_0C',
  't024_0E',
  't024_0F',
  't024_0H',
  't024_0I',
  't024_0K',
  't024_0L',
};
bool hasFindingHomeAction(String id) => findingHomeIds.contains(id);
List<MeshFace> findingHomeFaces(String id) => findingHomeIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_findingHomeScene(id, .5).faces),
      )
    : const [];
List<MeshFace> findingHomeActionFaces(String id, double phase) =>
    hasFindingHomeAction(id)
    ? List.unmodifiable(
        _findingHomeScene(
          id,
          phase.isFinite ? phase.clamp(0.0, 1.0).toDouble() : 0.0,
        ).faces,
      )
    : const [];

void _rentalBuilding(MeshBuilder b, String id, double x, double y) {
  b.box(x - .52, y - .32, .125, 1.04, .64, 1.44, _cream, id: id);
  b.box(x - .56, y - .36, 1.565, 1.12, .72, .09, _wood, id: id);
  for (var floor = 0; floor < 3; floor++) {
    for (final s in [-1.0, 1.0]) {
      b.box(
        x + s * .28 - .13,
        y + .325,
        .45 + floor * .35,
        .26,
        .025,
        .21,
        _water,
        id: id,
      );
    }
  }
  b.box(x - .14, y + .327, .125, .28, .035, .51, _blue, id: id);
}

void _movingCarton(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double opening = 0,
}) {
  const w = .65, d = .52, h = .39;
  for (final side in [-1.0, 1.0]) {
    b.box(x + side * w / 2 - .025, y - d / 2, z, .05, d, h, _wood, id: id);
    b.box(x - w / 2, y + side * d / 2 - .025, z, w, .05, h, _wood, id: id);
  }
  b.box(x - w / 2, y - d / 2, z, w, d, .035, _wood, id: id);
  final a = opening * math.pi * .78;
  for (final s in [-1.0, 1.0]) {
    final y0 = y + s * d / 2, y1 = y0 - s * d * .50 * math.cos(a);
    final z1 = z + h + d * .50 * math.sin(a);
    b.face(
      [
        V3(x - w / 2, y0, z + h),
        V3(x + w / 2, y0, z + h),
        V3(x + w / 2, y1, z1),
        V3(x - w / 2, y1, z1),
      ],
      _cream,
      id: id,
    );
  }
}

void _sofaPiece(MeshBuilder b, String id, double x, double y) {
  b.box(x - .65, y - .29, .125, 1.30, .58, .24, _wood, id: id);
  b.box(x - .59, y - .25, .365, 1.18, .50, .18, _teal, id: id);
  b.box(x - .65, y - .29, .545, 1.30, .15, .40, _teal, id: id);
  for (final s in [-1.0, 1.0]) {
    b.box(x + s * .58 - .085, y - .29, .54, .17, .58, .22, _teal, id: id);
  }
}

void _houseToken(MeshBuilder b, String id, double x, double y, double z) {
  b.box(x - .25, y - .18, z, .50, .36, .36, _cream, id: id);
  final a = V3(x - .29, y - .21, z + .36), c = V3(x + .29, y - .21, z + .36);
  final d = V3(x - .29, y + .21, z + .36), e = V3(x + .29, y + .21, z + .36);
  final p = V3(x, y - .21, z + .60), q = V3(x, y + .21, z + .60);
  b.face([a, p, q, d], _red, id: id);
  b.face([c, e, q, p], _red, id: id);
  b.face([a, c, p], _cream, id: id);
  b.face([d, q, e], _cream, id: id);
  b.box(x - .07, y + .183, z, .14, .025, .24, _teal, id: id);
}

void _payment(MeshBuilder b, String id, double x, double y, double z) {
  b.box(x - .20, y - .12, z, .40, .24, .065, _green, id: id);
  for (var i = 1; i <= 2; i++) {
    b.box(x - .18, y - .13, z + i * .019, .36, .014, .008, _cream, id: id);
  }
  b.box(x - .045, y - .12, z + .065, .09, .24, .012, _cream, id: id);
}

void _key(MeshBuilder b, String id, double x, double y, double z) {
  for (var i = 0; i < 16; i++) {
    final a = i * math.pi / 8, c = (i + 1) * math.pi / 8;
    V3 p(double angle, double r) =>
        V3(x + r * math.cos(angle), y + r * math.sin(angle), z);
    b.face([p(a, .085), p(c, .085), p(c, .047), p(a, .047)], _gold, id: id);
  }
  b.box(x + .075, y - .022, z, .22, .044, .025, _gold, id: id);
  b.box(x + .22, y - .065, z, .045, .065, .025, _gold, id: id);
}

void _meetingDesk(MeshBuilder b, String id, double wave) {
  _person(
    b,
    id,
    -.71,
    -.22,
    .125,
    scale: .80,
    arm: .3 + .5 * wave,
    shirt: _blue,
  );
  _person(
    b,
    id,
    .71,
    -.22,
    .125,
    scale: .80,
    arm: .3 + .5 * wave,
    shirt: _violet,
  );
  _table(b, id, 0, .40, height: .74, w: 1.36);
}

MeshBuilder _findingHomeScene(String id, double t) {
  final b = MeshBuilder();
  _base(b, id);
  final wave = math.sin(t * math.pi), walk = math.sin(t * math.pi * 2);
  switch (id) {
    case 't024_04':
      _rentalBuilding(b, id, -.89, -.56);
      _rentalBuilding(b, id, .89, -.56);
      _person(
        b,
        id,
        -.90 + 1.65 * t,
        .53,
        .125,
        scale: .66,
        step: walk,
        arm: .4,
      );
      // A listing card and magnifying lens move with the searcher.
      _document(
        b,
        id,
        -.90 + 1.65 * t,
        .90,
        .91,
        w: .27,
        d: .34,
        accent: _teal,
      );
      final x = -.70 + 1.65 * t;
      for (var i = 0; i < 16; i++) {
        final a = i * math.pi / 8, c = (i + 1) * math.pi / 8;
        V3 p(double angle, double r) =>
            V3(x + r * math.cos(angle), .96, .99 + r * math.sin(angle));
        b.face([p(a, .10), p(c, .10), p(c, .077), p(a, .077)], _ink, id: id);
      }
      _rod(b, id, V3(x + .07, .96, .92), V3(x + .19, .96, .80), .024, _ink);
      break;
    case 't024_0B':
      _meetingDesk(b, id, wave);
      _key(b, id, .38, .35, .835);
      // Alternating speech bubbles show a conversation rather than a transaction.
      final x = t < .5 ? -.63 : .63;
      _oval(b, id, x, .05, 1.80, .30, .09, .18, _cream);
      for (var i = 0; i < 3; i++) {
        _oval(b, id, x - .12 + i * .12, .14, 1.80, .028, .014, .028, _blue);
      }
      break;
    case 't024_0C':
      _meetingDesk(b, id, wave);
      _document(b, id, 0, .40, .825, w: .60, d: .55, accent: _blue);
      for (var i = 0; i < (t * 6).floor(); i++) {
        final x = -.17 + i * .047;
        _rod(
          b,
          id,
          V3(x, .26, .88),
          V3(x + .047, .26 + (i.isEven ? .035 : -.035), .88),
          .009,
          _ink,
        );
      }
      _rod(
        b,
        id,
        V3(-.18 + .30 * t, .26, .89),
        V3(-.32 + .30 * t, .34, 1.07),
        .020,
        _ink,
      );
      break;
    case 't024_0E':
      _person(b, id, -.65, -.24, .125, scale: .82, arm: .2 + .75 * wave);
      _movingCarton(b, id, .43, .30, .125, opening: t);
      _oval(
        b,
        id,
        .43 - .31 * t,
        .30 + .15 * t,
        .34 + .70 * t,
        .14,
        .12,
        .15,
        _blue,
      );
      _movingCarton(b, id, .96, -.49, .125, opening: 1);
      b.box(.82, -.60, .22, .28, .22, .18, _teal, id: id);
      break;
    case 't024_0F':
      _meetingDesk(b, id, wave);
      _key(b, id, .39, .44, .835);
      _payment(b, id, -.44 + .88 * t, .40, .845 + .12 * wave);
      _document(
        b,
        id,
        .05,
        .63,
        .825,
        w: .42,
        d: .31,
        accent: _teal,
        signature: true,
      );
      break;
    case 't024_0H':
      _meetingDesk(b, id, wave);
      _houseToken(b, id, .51, .34, .825);
      _document(
        b,
        id,
        -.50 + .78 * t,
        .47,
        .835 + .12 * wave,
        w: .42,
        d: .44,
        accent: _gold,
        signature: true,
      );
      break;
    case 't024_0I':
      _meetingDesk(b, id, wave);
      // Fictional bank counter, file and funds, no real financial document.
      for (final s in [-1.0, 1.0]) {
        b.cylinder(s * .48, -.91, .125, .075, 1.39, _white, id: id, sides: 12);
      }
      b.box(-.65, -.98, 1.515, 1.30, .15, .14, _steel, id: id);
      _document(
        b,
        id,
        -.30,
        .43,
        .825,
        w: .43,
        d: .45,
        accent: _blue,
        seal: true,
      );
      _payment(b, id, .48 - .90 * t, .38, .845 + .14 * wave);
      break;
    case 't024_0K':
      b.box(-1.39, -.96, .125, 2.78, .09, 1.31, _cream, id: id);
      b.box(-1.39, -.96, .125, .09, 1.92, .85, _cream, id: id);
      _sofaPiece(b, id, .64 - .87 * t, -.43);
      _person(
        b,
        id,
        .98 - .87 * t,
        .34,
        .125,
        scale: .72,
        arm: .72,
        step: walk,
      );
      _table(b, id, -.61, .64, height: .46, w: .66);
      break;
    case 't024_0L':
      _meetingDesk(b, id, wave);
      _houseToken(b, id, .38, .40, .825);
      _document(
        b,
        id,
        -.10,
        .55,
        .825,
        w: .44,
        d: .43,
        accent: _blue,
        seal: true,
      );
      // Installment record fills across a series of payments.
      for (var i = 0; i < 3; i++) {
        b.box(
          -.52 + i * .18,
          .66,
          .875,
          .13,
          .08,
          .02,
          i <= (t * 3).floor() ? _green : _steel,
          id: id,
        );
      }
      _payment(b, id, -.54 + .76 * t, .21, .845 + .08 * wave);
      break;
  }
  return b;
}

/// Original, context-specific animated housework demonstrations.
const houseworkIds = <String>{
  't034_0A',
  't034_0B',
  't034_0C',
  't034_0D',
  't034_0E',
  't034_0F',
  't034_0G',
  't034_0H',
  't034_0I',
  't034_0J',
  't034_0K',
  't034_0L',
};
bool hasHouseworkAction(String id) => houseworkIds.contains(id);
List<MeshFace> houseworkFaces(String id) => hasHouseworkAction(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_housework(id, .5).faces),
      )
    : const [];
List<MeshFace> houseworkActionFaces(String id, double phase) =>
    hasHouseworkAction(id)
    ? List.unmodifiable(
        _housework(
          id,
          phase.isFinite ? phase.clamp(0.0, 1.0).toDouble() : 0.0,
        ).faces,
      )
    : const [];
void _workHand(MeshBuilder b, String id, V3 hand) {
  final elbow = V3(hand.x - .39, -.65, 1.22);
  _rod(b, id, V3(hand.x - .55, -.77, 1.55), elbow, .10, _teal);
  _rod(b, id, elbow, hand, .073, _skin);
  _oval(b, id, hand.x, hand.y, hand.z, .09, .07, .08, _skin);
}

void _workDust(MeshBuilder b, String id, double x, double y, double z, int n) {
  for (var i = 0; i < n; i++) {
    _oval(
      b,
      id,
      x + (i % 5) * .08,
      y + (i ~/ 5) * .09,
      z,
      .028,
      .026,
      .012,
      _ink,
    );
  }
}

void _workCloth(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  Color c,
) {
  b.box(x - .21, y - .16, z, .42, .32, .035, c, id: id);
  for (var i = 0; i < 5; i++) {
    b.box(x - .19 + i * .08, y - .15, z + .035, .04, .30, .008, _cream, id: id);
  }
}

void _workPaper(MeshBuilder b, String id, double x, double y, double z) {
  b.box(x - .23, y - .31, z, .46, .62, .028, _white, id: id);
  for (var i = 0; i < 5; i++) {
    b.box(x - .19, y - .25 + i * .08, z + .029, .34, .018, .007, _ink, id: id);
  }
  b.box(x - .19, y + .20, z + .03, .34, .045, .008, _blue, id: id);
}

void _workBox(MeshBuilder b, String id, double x, Color c) {
  b.box(x - .45, -.45, .125, .90, .90, .10, c, id: id);
  for (final dx in [-.45, .35]) {
    b.box(x + dx, -.45, .225, .10, .90, .60, c, id: id);
  }
  for (final y in [-.45, .35]) {
    b.box(x - .35, y, .225, .70, .10, .60, c, id: id);
  }
}

void _workTiles(MeshBuilder b, String id) {
  for (var i = 0; i < 5; i++)
    for (var j = 0; j < 4; j++) {
      {
        b.box(
          -1.45 + i * .58,
          -1.03 + j * .52,
          .125,
          .56,
          .50,
          .02,
          _steel,
          id: id,
        );
      }
    }
}

MeshBuilder _housework(String id, double t) {
  final b = MeshBuilder();
  _base(b, id);
  final x = -.70 + 1.40 * t, wave = math.sin(math.pi * t);
  switch (id) {
    case 't034_0A':
      _table(b, id, 0, .20, w: 2.15);
      _workDust(b, id, x + .22, .14, .951, ((1 - t) * 15).ceil());
      final grip = V3(x - .26, -.39, 1.28);
      _rod(b, id, grip, V3(x, .20, 1.02), .045, _wood);
      for (var i = 0; i < 9; i++) {
        _oval(b, id, x - .23 + i * .057, .20, 1.03, .075, .18, .068, _violet);
      }
      _workHand(b, id, grip);
      break;
    case 't034_0B':
      _workBox(b, id, .79, _blue);
      for (var i = 0; i < 3; i++) {
        _workPaper(b, id, -.78, .19, .13 + i * .032);
      }
      final px = -.78 + 1.57 * t, pz = .23 + .82 * wave + .16 * t;
      _workPaper(b, id, px, .19, pz);
      _workHand(b, id, V3(px - .20, .18, pz + .08));
      break;
    case 't034_0C':
      b.box(-.76, -.54, .125, 1.52, 1.08, .16, _steel, id: id);
      for (final xx in [-.76, .61]) {
        b.box(xx, -.54, .285, .15, 1.08, 1.07, _steel, id: id);
      }
      b.box(-.61, -.54, .285, 1.22, .10, 1.07, _ink, id: id);
      b.box(-.76, -.54, 1.355, 1.52, 1.08, .13, _steel, id: id);
      b.box(-.61, .54, .29, 1.22, .62, .09, _ink, id: id);
      for (var i = 0; i < 10; i++) {
        _rod(
          b,
          id,
          V3(-.52 + i * .115, -.40, .67),
          V3(-.52 + i * .115, .47, .67),
          .015,
          _steel,
        );
      }
      _workDust(b, id, x * .65 + .12, .07, .29, ((1 - t) * 10).ceil());
      _workCloth(b, id, x * .65, .15, .30, _gold);
      _workHand(b, id, V3(x * .65, .15, .40));
      break;
    case 't034_0D':
      b.box(-1.10, -.30, .125, 2.20, .14, 1.78, _wood, id: id);
      b.box(-1.00, -.15, .235, 2.00, .035, 1.56, _water, id: id);
      for (final xx in [-1.1, .99]) {
        b.box(xx, -.15, .125, .11, .09, 1.78, _cream, id: id);
      }
      for (final zz in [.125, 1.795]) {
        b.box(-1.1, -.15, zz, 2.2, .09, .11, _cream, id: id);
      }
      for (var i = 0; i < 8; i++) {
        final dx = -.88 + i * .23;
        if (dx > x) b.box(dx, -.105, .40, .025, .012, 1.12, _white, id: id);
      }
      final z = .66 + .64 * wave, grip = V3(x, .33, z - .31);
      b.box(x - .24, -.095, z, .48, .07, .09, _ink, id: id);
      _rod(b, id, V3(x, -.05, z), grip, .055, _steel);
      _workHand(b, id, grip);
      break;
    case 't034_0E':
      for (var i = 0; i < 8; i++) {
        b.box(-1.53 + i * .39, -1.12, .126, .38, 2.24, .015, _wood, id: id);
      }
      _workDust(b, id, x + .24, -.10, .15, ((1 - t) * 17).ceil());
      b.box(x - .32, -.16, .23, .64, .32, .10, _wood, id: id);
      for (var i = 0; i < 12; i++)
        for (final yy in [-.11, 0.0, .11]) {
          _rod(
            b,
            id,
            V3(x - .27 + i * .05, yy, .23),
            V3(x - .30 + i * .055, yy + .06, .145),
            .016,
            _gold,
          );
        }
      final grip = V3(x - .36, -.51, 1.34);
      _rod(b, id, V3(x, 0, .33), grip, .045, _wood);
      _workHand(b, id, grip);
      break;
    case 't034_0F':
      b.vessel(-.76, .08, .125, .36, .65, _teal, _ink, id: id, wall: .055);
      b.vessel(.78, .10, .125, .43, .81, _ink, _cream, id: id, wall: .055);
      final px = -.76 + 1.54 * t, z = .61 + .78 * wave;
      _oval(b, id, px, .10, z, .25, .21, .20, _cream);
      _rod(b, id, V3(px, .10, z + .12), V3(px, .10, z + .28), .035, _ink);
      _workHand(b, id, V3(px, .10, z + .31));
      break;
    case 't034_0G':
      _bed(b, id);
      final length = .32 + 1.34 * t;
      b.box(-.57, 1.00 - length, .51, 1.14, length, .055, _blue, id: id);
      for (var i = 0; i < 7; i++) {
        b.box(
          -.53 + i * .16,
          1.00 - length,
          .565,
          .065,
          length,
          .008,
          _teal,
          id: id,
        );
      }
      _workHand(b, id, V3(-.45, 1.00 - length, .63));
      break;
    case 't034_0H':
      _workBox(b, id, .82, _wood);
      b.box(.37, -.50, .825, .90, .10, .78, _teal, id: id);
      _oval(b, id, -.95, .47, .28, .16, .16, .16, _gold);
      b.cylinder(.82, -.05, .23, .13, .32, _blue, id: id, sides: 16);
      final px = -.76 + 1.58 * t, z = .125 + .90 * wave + .17 * t;
      b.box(px - .15, -.15, z, .30, .30, .30, _red, id: id);
      _workHand(b, id, V3(px, 0, z + .34));
      break;
    case 't034_0I':
      b.box(-1.28, -.87, .125, 2.56, 1.74, .035, _violet, id: id);
      for (var i = 0; i < 12; i++) {
        b.box(-1.23 + i * .21, -.85, .16, .065, 1.70, .006, _blue, id: id);
      }
      _workDust(b, id, x + .23, -.05, .175, ((1 - t) * 15).ceil());
      _oval(b, id, -1.05, .65, .39, .36, .27, .23, _red);
      for (final yy in [.38, .91]) {
        _oval(b, id, -1.05, yy, .32, .18, .065, .18, _ink);
      }
      final grip = V3(x - .28, -.46, 1.21);
      b.box(x - .25, -.17, .17, .50, .34, .10, _ink, id: id);
      _rod(b, id, V3(x, 0, .27), grip, .052, _steel);
      for (var i = 0; i < 12; i++) {
        V3 p(int j) {
          final q = j / 12;
          return V3(
            -1.05 + (grip.x + 1.05) * q,
            .65 + (grip.y - .65) * q,
            .55 + (grip.z - .55) * q + .31 * math.sin(q * math.pi),
          );
        }

        _rod(b, id, p(i), p(i + 1), .035, _ink);
      }
      _workHand(b, id, grip);
      break;
    case 't034_0J':
      _workTiles(b, id);
      for (var i = 0; i < 6; i++) {
        final xx = -1.22 + i * .39;
        if (xx < x) b.box(xx, -.58, .146, .28, .78, .008, _water, id: id);
      }
      b.vessel(-1.15, .69, .145, .30, .47, _teal, _water, id: id, wall: .05);
      b.box(x - .27, -.13, .21, .54, .26, .07, _steel, id: id);
      for (var i = 0; i < 13; i++)
        for (final s in [-1.0, 1.0]) {
          _rod(
            b,
            id,
            V3(x - .20 + i * .033, 0, .21),
            V3(x - .30 + i * .05, s * .19, .15),
            .02,
            _white,
          );
        }
      final grip = V3(x - .28, -.46, 1.29);
      _rod(b, id, V3(x, 0, .28), grip, .045, _wood);
      _workHand(b, id, grip);
      break;
    case 't034_0K':
      _table(b, id, 0, .20, w: 2.15);
      for (var i = 0; i < 8; i++) {
        final xx = -.98 + i * .27;
        b.box(xx, -.12, .946, .24, .64, .008, xx < x ? _gold : _wood, id: id);
      }
      b.cylinder(-.87, .53, .951, .12, .29, _teal, id: id, sides: 20);
      b.cylinder(-.87, .53, 1.241, .09, .065, _ink, id: id, sides: 16);
      _workCloth(b, id, x, .20, .956, _cream);
      _workHand(b, id, V3(x, .20, 1.08));
      break;
    case 't034_0L':
      _workTiles(b, id);
      _workDust(b, id, x + .20, .06, .147, ((1 - t) * 13).ceil());
      b.box(x - .22, -.13, .22, .44, .26, .095, _red, id: id);
      for (var i = 0; i < 8; i++)
        for (var j = 0; j < 4; j++) {
          _rod(
            b,
            id,
            V3(x - .19 + i * .052, -.10 + j * .065, .22),
            V3(x - .19 + i * .052, -.10 + j * .065, .146),
            .012,
            _cream,
          );
        }
      for (var i = 0; i < 6; i++) {
        _oval(b, id, x - .25 + i * .085, .21, .17, .045, .042, .025, _white);
      }
      _workHand(b, id, V3(x, 0, .37));
      break;
  }
  return b;
}

/// Contextual vocabulary examples, not repair or pest-control instructions.
const repairMeshIds = <String>{
  't036_01',
  't036_02',
  't036_03',
  't036_04',
  't036_05',
  't036_06',
  't036_07',
  't036_08',
  't036_09',
  't036_010',
  't036_011',
  't036_012',
  't036_013',
  't036_014',
  't036_115',
  't036_116',
  't036_117',
  't036_118',
  't036_119',
  't036_120',
  't036_121',
  't036_122',
  't036_123',
  't036_124',
  't036_125',
  't036_126',
  't036_127',
};
const repairActionIds = <String>{
  't036_01',
  't036_02',
  't036_03',
  't036_04',
  't036_05',
  't036_06',
  't036_07',
  't036_115',
  't036_116',
  't036_117',
  't036_118',
  't036_119',
};
bool hasRepairAction(String id) => repairActionIds.contains(id);
List<MeshFace> repairFaces(String id) => repairMeshIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_repair(id, .5).faces),
      )
    : const [];
List<MeshFace> repairActionFaces(String id, double phase) => hasRepairAction(id)
    ? List.unmodifiable(
        _repair(
          id,
          phase.isFinite ? phase.clamp(0.0, 1.0).toDouble() : 0.0,
        ).faces,
      )
    : const [];
void _repairWall(MeshBuilder b, String id) {
  b.box(-1.05, -.43, .125, 2.1, .15, 1.75, _cream, id: id);
}

void _repairCrack(MeshBuilder b, String id, List<V3> p, {double r = .018}) {
  for (var i = 0; i < p.length - 1; i++) {
    _rod(b, id, p[i], p[i + 1], r, _ink);
  }
}

void _repairDrop(MeshBuilder b, String id, double x, double y, double z) {
  _oval(b, id, x, y, z, .055, .052, .10, _water);
}

void _repairRoof(MeshBuilder b, String id) {
  for (final x in [-1.04, .98]) {
    b.box(x, -.68, .125, .06, 1.36, 1.10, _wood, id: id);
  }
  b.box(-1.04, -.68, .125, 2.08, .10, 1.10, _cream, id: id);
  for (var i = 0; i < 8; i++) {
    final x = -1.14 + i * .285;
    final z = 1.18 + .66 * (1 - (x + .14).abs() / 1.14);
    final zz = 1.18 + .66 * (1 - (x + .425).abs() / 1.14);
    b.face(
      [
        V3(x, -.80, z),
        V3(x + .285, -.80, zz),
        V3(x + .285, .80, zz),
        V3(x, .80, z),
      ],
      _red,
      id: id,
    );
  }
}

void _repairGauge(MeshBuilder b, String id, double x, double y, double z) {
  _rod(b, id, V3(x, y - .05, z), V3(x, y + .05, z), .19, _cream);
  _rod(b, id, V3(x, y + .054, z), V3(x + .09, y + .054, z + .08), .022, _ink);
}

void _repairPanel(MeshBuilder b, String id, {bool power = false}) {
  b.box(-.53, -.26, .45, 1.06, .23, 1.12, _steel, id: id);
  b.box(-.45, -.03, .53, .90, .04, .96, _ink, id: id);
  for (var i = 0; i < 4; i++)
    for (var j = 0; j < 2; j++) {
      final x = -.36 + j * .48, z = .64 + i * .19;
      b.box(x, .015, z, .26, .10, .14, _cream, id: id);
      b.box(
        x + .08,
        .115,
        z + (power ? .02 : .07),
        .09,
        .035,
        .055,
        _red,
        id: id,
      );
    }
}

void _repairFaucet(MeshBuilder b, String id) {
  _rod(b, id, const V3(0, -.39, .99), const V3(0, -.39, 1.52), .085, _steel);
  _rod(b, id, const V3(0, -.39, 1.52), const V3(0, .15, 1.52), .085, _steel);
  _rod(b, id, const V3(0, .15, 1.52), const V3(0, .15, 1.37), .075, _steel);
  for (final x in [-.25, .25]) {
    b.cylinder(x, -.40, .98, .13, .17, _steel, id: id, sides: 18);
  }
}

void _repairSink(MeshBuilder b, String id) {
  for (final x in [-.79, .70]) {
    b.box(x, -.57, .125, .09, 1.14, .85, _wood, id: id);
  }
  b.box(-.79, -.57, .125, 1.58, .10, .85, _wood, id: id);
  b.box(-.79, -.57, .90, 1.58, 1.14, .10, _cream, id: id);
  b.vessel(0, .04, 1.0, .46, .18, _steel, _ink, id: id, wall: .045);
  _repairFaucet(b, id);
}

void _repairToolbag(MeshBuilder b, String id, double x, double y) {
  b.box(x - .27, y - .16, .125, .54, .32, .30, _ink, id: id);
  _rod(b, id, V3(x - .17, y, .425), V3(x - .17, y, .55), .035, _steel);
  _rod(b, id, V3(x + .17, y, .425), V3(x + .17, y, .55), .035, _steel);
  _rod(b, id, V3(x - .17, y, .55), V3(x + .17, y, .55), .035, _steel);
}

void _repairInsect(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double s,
  int type,
) {
  final z = .125 + s * .15;
  // Distinct body plans: termite, flea (laterally compressed), ant, roach.
  if (type == 1) {
    _oval(b, id, x, y, z + s * .28, s * .26, s * .11, s * .31, _wood);
    _oval(b, id, x + s * .21, y, z + s * .45, s * .13, s * .09, s * .14, _ink);
    for (final d in [-1.0, 1.0])
      for (var i = 0; i < 3; i++) {
        final p = V3(x - s * .16 + i * s * .16, y + d * s * .08, z + s * .22);
        final knee = V3(p.x - s * .28, y + d * s * .26, z + s * .05);
        _rod(b, id, p, knee, s * .025, _ink);
        _rod(
          b,
          id,
          knee,
          V3(knee.x + s * .27, y + d * s * .39, .125),
          s * .018,
          _ink,
        );
      }
    return;
  }
  final c = type == 0
      ? _cream
      : type == 2
      ? _ink
      : _wood;
  if (type == 3) {
    _oval(b, id, x, y, z + s * .12, s * .24, s * .48, s * .17, c);
    _rod(
      b,
      id,
      V3(x, y - s * .38, z + s * .28),
      V3(x, y + s * .38, z + s * .28),
      s * .018,
      _ink,
    );
  } else {
    _oval(b, id, x, y - s * .22, z, s * .19, s * .25, s * .15, c);
    _oval(b, id, x, y + s * .10, z, s * .12, s * .16, s * .12, c);
  }
  _oval(
    b,
    id,
    x,
    y + s * .36,
    z,
    s * .16,
    s * .15,
    s * .13,
    type == 0 ? _wood : _ink,
  );
  for (final d in [-1.0, 1.0]) {
    for (var i = 0; i < 3; i++) {
      final yy = y - s * .22 + i * s * .18;
      final p = V3(x + d * s * .12, yy, z),
          q = V3(x + d * s * .32, yy + s * .04, z + s * .06);
      _rod(b, id, p, q, s * .025, _ink);
      _rod(b, id, q, V3(x + d * s * .48, yy - s * .08, .125), s * .017, _ink);
    }
    _rod(
      b,
      id,
      V3(x + d * s * .09, y + s * .44, z),
      V3(x + d * s * .32, y + s * (type == 3 ? .94 : .66), z + s * .15),
      s * .018,
      _ink,
    );
  }
}

void _repairRodent(MeshBuilder b, String id, double scale, {bool rat = false}) {
  final s = scale;
  _oval(
    b,
    id,
    0,
    0,
    .125 + s * .29,
    s * .32,
    s * .52,
    s * .29,
    rat ? _ink : _steel,
  );
  _oval(
    b,
    id,
    0,
    s * .42,
    .125 + s * .31,
    s * .23,
    s * .28,
    s * .23,
    rat ? _ink : _steel,
  );
  _oval(b, id, 0, s * .64, .125 + s * .24, s * .13, s * .17, s * .12, _cream);
  for (final d in [-1.0, 1.0]) {
    _oval(
      b,
      id,
      d * s * .17,
      s * .34,
      .125 + s * .52,
      s * .105,
      s * .07,
      s * .14,
      _red,
    );
    _oval(
      b,
      id,
      d * s * .17,
      s * .55,
      .125 + s * .37,
      s * .035,
      s * .035,
      s * .035,
      _ink,
    );
    for (final y in [-.22, .35]) {
      _oval(
        b,
        id,
        d * s * .23,
        y * s,
        .125 + s * .045,
        s * .10,
        s * .14,
        s * .045,
        _cream,
      );
    }
  }
  final length = rat ? 1.32 : .85;
  for (var i = 0; i < 14; i++) {
    V3 p(int j) {
      final t = j / 14;
      return V3(
        s * .38 * math.sin(t * math.pi),
        -s * (.46 + length * t),
        .125 + s * .10 * (1 - t),
      );
    }

    _rod(b, id, p(i), p(i + 1), s * (.046 - .025 * i / 14), _skin);
  }
}

MeshBuilder _repair(String id, double t) {
  final b = MeshBuilder();
  _base(b, id);
  final wave = math.sin(t * math.pi);
  switch (id) {
    case 't036_01':
      b.cylinder(0, 0, .125, .49, 1.46, _steel, id: id, sides: 32);
      b.cylinder(
        0,
        0,
        1.585,
        .49,
        .09,
        _cream,
        id: id,
        sides: 32,
        topRadius: .36,
      );
      for (final x in [-.23, .23]) {
        _rod(b, id, V3(x, 0, 1.67), V3(x, 0, 1.89), .07, _steel);
      }
      b.box(-.24, .45, .72, .48, .10, .35, _ink, id: id);
      b.box(-.15, .55, .83, .30, .025, .10, _blue, id: id);
      _repairCrack(b, id, [
        V3(-.13, .58, .76 + .05 * wave),
        const V3(.13, .58, 1.02),
      ], r: .035);
      break;
    case 't036_02':
      _repairWall(b, id);
      _repairPanel(b, id, power: true);
      _rod(
        b,
        id,
        const V3(.85, .2, .125),
        const V3(.85, .2, 1.34),
        .055,
        _wood,
      );
      b.cylinder(
        .85,
        .2,
        1.34,
        .29,
        .38,
        t < .25 ? _gold : _ink,
        id: id,
        sides: 24,
        topRadius: .16,
      );
      break;
    case 't036_03':
      _repairRoof(b, id);
      b.vessel(.08, .10, .125, .32, .37, _blue, _steel, id: id, wall: .045);
      for (var i = 0; i < 3; i++) {
        _repairDrop(b, id, .08, .10, .52 + 1.05 * ((t + i / 3) % 1));
      }
      break;
    case 't036_04':
      _repairWall(b, id);
      final p = [
        const V3(-.62, -.27, 1.68),
        const V3(-.30, -.27, 1.38),
        const V3(-.42, -.27, 1.13),
        const V3(.08, -.27, .89),
        const V3(.01, -.27, .57),
        const V3(.54, -.27, .28),
      ];
      _repairCrack(b, id, p.take(2 + (t * 4).floor()).toList(), r: .025);
      break;
    case 't036_05':
      for (final x in [-.94, .82]) {
        b.box(x, -.24, .125, .12, .14, 1.60, _wood, id: id);
      }
      for (final z in [.125, 1.605]) {
        b.box(-.94, -.24, z, 1.88, .14, .12, _wood, id: id);
      }
      b.face(
        [
          const V3(-.82, -.10, .245),
          const V3(-.82, -.10, 1.605),
          const V3(.02, -.10, 1.18),
          const V3(-.27, -.10, .84),
        ],
        _water,
        id: id,
      );
      b.face(
        [
          const V3(.82, -.10, 1.605),
          const V3(.82, -.10, .245),
          const V3(.21, -.10, .56),
          V3(.20 + .18 * t, -.10, 1.05),
        ],
        _water,
        id: id,
      );
      b.face(
        [
          const V3(-.82, -.10, .245),
          const V3(.82, -.10, .245),
          const V3(.05, -.10, .60),
        ],
        _blue,
        id: id,
      );
      break;
    case 't036_06':
      b.box(-.75, -.23, .125, 1.50, .19, 1.70, _wood, id: id);
      _rod(
        b,
        id,
        const V3(.38, -.035, 1.0),
        const V3(.38, .09, 1.0),
        .24,
        _steel,
      );
      _rod(
        b,
        id,
        const V3(.38, .10, 1.0),
        V3(.38 + .25 * t, .32, 1.0 - .16 * t),
        .10,
        _ink,
      );
      b.box(.34, .10, .88, .07, .05, .17, _ink, id: id);
      break;
    case 't036_07':
      for (var i = 0; i < 4; i++) {
        final y = -.86 + i * .44, z = .125 + i * .27;
        b.box(-.75, y, .125, 1.50, .44, z - .125 + .24, _wood, id: id);
      }
      b.box(-.75, .02, .665, .62, .42, .15, _cream, id: id);
      b.box(.22, .02, .665 - .24 * t, .52, .42, .15, _cream, id: id);
      _repairCrack(b, id, [
        const V3(-.13, .02, .82),
        const V3(.02, .22, .82),
        const V3(-.13, .44, .82),
      ]);
      break;
    case 't036_08':
      _repairRoof(b, id);
      _person(b, id, .50, -.82, .125, scale: .72, arm: .65, shirt: _blue);
      _repairToolbag(b, id, -.74, .85);
      break;
    case 't036_09':
      _repairWall(b, id);
      _repairPanel(b, id);
      _person(b, id, .84, .34, .125, scale: .85, arm: .74, shirt: _gold);
      _repairToolbag(b, id, -.85, .56);
      break;
    case 't036_010':
      _person(b, id, -.49, .05, .125, scale: .93, arm: .48);
      _table(b, id, .64, .20, height: .73, w: .98);
      b.box(.30, -.02, .815, .68, .44, .35, _steel, id: id);
      b.box(.40, .43, .89, .48, .035, .18, _ink, id: id);
      _repairToolbag(b, id, .98, .81);
      break;
    case 't036_011':
      b.box(.10, -.31, .125, 1.15, .17, 1.65, _wood, id: id);
      _rod(
        b,
        id,
        const V3(.29, -.13, 1.02),
        const V3(.29, .04, 1.02),
        .15,
        _steel,
      );
      _person(b, id, -.65, .22, .125, scale: .82, arm: .75, shirt: _blue);
      for (var i = 0; i < 3; i++) {
        _rod(
          b,
          id,
          V3(.52 + i * .14, .26, .19),
          V3(.52 + i * .14, .26, .45),
          .035,
          _gold,
        );
      }
      break;
    case 't036_012':
      _table(b, id, .42, .20, w: 1.75);
      b.box(-.22, .10, .945, 1.38, .24, .13, _wood, id: id);
      b.face(
        [
          const V3(.20, .35, 1.12),
          const V3(.82, .35, 1.12),
          const V3(.40, .35, 1.40),
        ],
        _steel,
        id: id,
      );
      b.box(.11, .32, 1.17, .17, .10, .20, _ink, id: id);
      _person(b, id, -.85, -.41, .125, scale: .82, arm: .50, shirt: _gold);
      break;
    case 't036_013':
      _repairPanel(b, id);
      b.box(-.93, -.26, .45, .39, .06, 1.12, _steel, id: id);
      break;
    case 't036_014':
      b.box(-.64, -.26, .45, 1.28, .46, .75, _steel, id: id);
      b.box(-.47, .20, .80, .94, .035, .24, _ink, id: id);
      for (var i = 0; i < 5; i++) {
        b.box(-.40 + i * .17, .24, .84, .13, .025, .14, _cream, id: id);
      }
      for (final x in [-.40, .40]) {
        _rod(b, id, V3(x, 0, 1.20), V3(x, 0, 1.76), .09, _steel);
      }
      _repairGauge(b, id, 0, .26, .64);
      break;
    case 't036_115':
      b.box(-.68, -.54, .125, 1.36, 1.08, 1.32, _steel, id: id);
      b.box(-.57, .54, .27, 1.14, .05, .87, _ink, id: id);
      for (var i = 0; i < 5; i++) {
        b.box(-.46 + i * .19, .60, .42, .13, .025, .52, _steel, id: id);
      }
      b.box(-.31, -.32, 1.445, .62, .64, .43, _steel, id: id);
      b.box(-.35, .64, 1.16, .70, .04, .12, wave > .35 ? _red : _ink, id: id);
      break;
    case 't036_116':
      _repairSink(b, id);
      _repairDrop(b, id, 0, .15, 1.18 - .22 * t);
      break;
    case 't036_117':
      _repairSink(b, id);
      b.cylinder(0, .04, 1.15, .41, .022, _water, id: id, sides: 28);
      for (var i = 0; i < 3; i++) {
        _repairDrop(b, id, .32, .38, .91 - .70 * ((t + i / 3) % 1));
        _repairDrop(b, id, -.32, .38, .91 - .70 * ((t + i / 3) % 1));
      }
      b.cylinder(0, .40, .126, .40 + .24 * t, .015, _water, id: id, sides: 28);
      break;
    case 't036_118':
      b.box(-.48, -.60, .125, .96, .43, .95, _cream, id: id);
      b.box(-.53, -.64, 1.075, 1.06, .51, .10, _white, id: id);
      b.cylinder(
        0,
        .10,
        .125,
        .33,
        .37,
        _cream,
        id: id,
        sides: 24,
        topRadius: .43,
      );
      b.vessel(
        0,
        .20,
        .49,
        .48,
        .29,
        _white,
        _water,
        id: id,
        wall: .06,
        sides: 32,
      );
      b.cylinder(0, .20, .69 + .07 * t, .41, .017, _water, id: id, sides: 28);
      _oval(b, id, 0, .19, .70, .17, .12, .05, _cream);
      break;
    case 't036_119':
      _rod(b, id, const V3(-1.04, 0, .65), const V3(1.04, 0, .65), .18, _steel);
      for (var i = 0; i < 7; i++) {
        final x = -.80 + i * .26;
        _oval(b, id, x, 0, .65, .17 + .04 * t, .24, .24, _water);
        _rod(
          b,
          id,
          V3(x, .06, .83),
          V3(x, .06, .97 + .13 * wave),
          .032,
          _white,
        );
      }
      break;
    case 't036_120':
      _repairSink(b, id);
      _person(
        b,
        id,
        -.91,
        .21,
        .125,
        scale: .82,
        seated: true,
        arm: .5,
        shirt: _blue,
      );
      _repairToolbag(b, id, -.75, .80);
      break;
    case 't036_121':
      _person(b, id, -.52, 0, .125, scale: .92, arm: .42, shirt: _gold);
      b.cylinder(.47, -.10, .125, .24, .75, _steel, id: id, sides: 20);
      _rod(
        b,
        id,
        const V3(.47, -.10, .875),
        const V3(.47, -.10, 1.10),
        .045,
        _ink,
      );
      _rod(
        b,
        id,
        const V3(.47, -.10, 1.10),
        const V3(.72, -.10, 1.10),
        .045,
        _ink,
      );
      _repairInsect(b, id, .72, .63, .24, 3);
      break;
    case 't036_122':
      b.box(-1.10, -.48, .125, 2.2, .96, .10, _wood, id: id);
      for (final x in [-.52, .52]) {
        _repairInsect(b, id, x, 0, .83, 0);
      }
      break;
    case 't036_123':
      _repairInsect(b, id, 0, 0, 1.40, 1);
      break;
    case 't036_124':
      for (final x in [-.71, .66]) {
        _repairInsect(b, id, x, 0, .90, 2);
      }
      break;
    case 't036_125':
      _repairInsect(b, id, 0, 0, 1.35, 3);
      break;
    case 't036_126':
      _repairRodent(b, id, .83);
      break;
    case 't036_127':
      _repairRodent(b, id, 1.05, rat: true);
      break;
  }
  return b;
}

/// Original restaurant scenes and tableware; roles are contextual examples.
const restaurantIds = <String>{
  't048_01',
  't048_02',
  't048_03',
  't048_05',
  't048_0A',
  't048_0B',
  't048_0C',
  't048_0D',
  't048_0E',
  't048_0G',
  't048_0H',
  't048_0J',
  't048_0L',
  't048_16',
  't048_17',
  't048_18',
  't048_19',
  't048_110',
  't048_111',
  't048_112',
  't048_113',
  't048_114',
  't048_115',
  't048_116',
  't048_117',
  't048_118',
  't048_119',
  't048_120',
  't048_121',
  't048_122',
  't048_123',
  't048_124',
  't048_125',
  't048_126',
  't048_127',
  't048_128',
  't048_129',
};
const restaurantActionIds = <String>{
  't048_0A',
  't048_0B',
  't048_0C',
  't048_0D',
  't048_0E',
  't048_0G',
  't048_0H',
  't048_0J',
  't048_0L',
};
bool hasRestaurantAction(String id) => restaurantActionIds.contains(id);
List<MeshFace> restaurantFaces(String id) => restaurantIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_restaurant(id, .5).faces),
      )
    : const [];
List<MeshFace> restaurantActionFaces(String id, double phase) =>
    hasRestaurantAction(id)
    ? List.unmodifiable(
        _restaurant(
          id,
          phase.isFinite ? phase.clamp(0.0, 1.0).toDouble() : 0.0,
        ).faces,
      )
    : const [];
void _restChair(MeshBuilder b, String id, double x, double y) {
  for (final dx in [-.18, .18])
    for (final dy in [-.18, .18]) {
      {
        b.box(x + dx - .03, y + dy - .03, .125, .06, .06, .44, _wood, id: id);
      }
    }
  b.box(x - .25, y - .24, .56, .50, .48, .08, _red, id: id);
  b.box(x - .25, y - .24, .64, .50, .07, .53, _wood, id: id);
  for (var i = 0; i < 4; i++) {
    b.box(x - .20 + i * .12, y - .24, .66, .06, .07, .48, _red, id: id);
  }
}

void _restMenu(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  bool open = false,
}) {
  final w = open ? .62 : .34;
  b.box(x - w / 2, y - .24, z, w, .48, .045, _teal, id: id);
  b.box(
    x - w / 2 + .025,
    y - .215,
    z + .045,
    w - .05,
    .43,
    .014,
    _cream,
    id: id,
  );
  for (var i = 0; i < 5; i++) {
    b.box(
      x - w / 2 + .055,
      y - .15 + i * .061,
      z + .06,
      w * .62,
      .016,
      .006,
      _ink,
      id: id,
    );
    b.box(
      x + w * .25,
      y - .15 + i * .061,
      z + .06,
      w * .10,
      .016,
      .006,
      _gold,
      id: id,
    );
  }
  if (open) b.box(x - .013, y - .22, z + .059, .026, .44, .015, _wood, id: id);
}

void _restGlass(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double s = 1,
  bool stem = false,
  bool filled = false,
}) {
  if (stem) {
    b.cylinder(x, y, z, .24 * s, .045 * s, _steel, id: id, sides: 28);
    b.cylinder(
      x,
      y,
      z + .045 * s,
      .045 * s,
      .43 * s,
      _steel,
      id: id,
      sides: 18,
    );
    b.vessel(
      x,
      y,
      z + .475 * s,
      .30 * s,
      .44 * s,
      _water,
      _cream,
      id: id,
      wall: .025 * s,
      sides: 32,
    );
    if (filled) {
      b.cylinder(
        x,
        y,
        z + .70 * s,
        .265 * s,
        .015 * s,
        _red,
        id: id,
        sides: 28,
      );
    }
  } else {
    b.vessel(
      x,
      y,
      z,
      .25 * s,
      .59 * s,
      _water,
      _cream,
      id: id,
      wall: .028 * s,
      sides: 32,
    );
    if (filled) {
      b.cylinder(
        x,
        y,
        z + .39 * s,
        .215 * s,
        .014 * s,
        _blue,
        id: id,
        sides: 28,
      );
    }
  }
}

void _restDish(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double radius, {
  bool bowl = false,
  Color color = _white,
}) {
  b.vessel(
    x,
    y,
    z,
    radius,
    bowl ? .34 : .09,
    color,
    _cream,
    id: id,
    wall: .035,
    sides: 32,
  );
  b.cylinder(x, y, z + .005, radius * .62, .035, color, id: id, sides: 28);
}

void _restCutlery(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double s = 1,
  int type = 0,
}) {
  final handle = V3(x, y - .52 * s, z + .035),
      neck = V3(x, y + .12 * s, z + .035);
  _rod(b, id, handle, neck, .043 * s, _steel);
  if (type == 0 || type == 1) {
    b.box(
      x - .115 * s,
      y + .12 * s,
      z,
      .23 * s,
      .16 * s,
      .05 * s,
      _steel,
      id: id,
    );
    for (var i = 0; i < 4; i++) {
      b.box(
        x + (-.105 + i * .059) * s,
        y + .27 * s,
        z,
        .033 * s,
        .22 * s,
        .045 * s,
        _steel,
        id: id,
      );
    }
  } else if (type == 2 || type == 3) {
    b.box(
      x - .09 * s,
      y + .08 * s,
      z,
      .18 * s,
      .39 * s,
      .045 * s,
      _steel,
      id: id,
    );
    if (type == 2)
      for (var i = 0; i < 7; i++) {
        b.box(
          x - .115 * s,
          y + (.10 + i * .051) * s,
          z,
          .035 * s,
          .025 * s,
          .036 * s,
          _ink,
          id: id,
        );
      }
  } else {
    _oval(b, id, x, y + .29 * s, z + .04, .15 * s, .23 * s, .055 * s, _steel);
    _oval(b, id, x, y + .30 * s, z + .09, .11 * s, .18 * s, .012 * s, _white);
  }
}

void _restNapkin(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double s,
) {
  b.box(
    x - .30 * s,
    y - .24 * s,
    z,
    .60 * s,
    .48 * s,
    .035 * s,
    _white,
    id: id,
  );
  b.face(
    [
      V3(x - .30 * s, y - .24 * s, z + .035 * s),
      V3(x + .30 * s, y - .24 * s, z + .035 * s),
      V3(x + .30 * s, y + .24 * s, z + .09 * s),
    ],
    _cream,
    id: id,
  );
  for (var i = 0; i < 7; i++) {
    b.box(
      x + (-.27 + i * .08) * s,
      y - .22 * s,
      z + .037 * s,
      .04 * s,
      .018 * s,
      .008 * s,
      _blue,
      id: id,
    );
  }
}

void _restPlace(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double s = 1,
}) {
  _restDish(b, id, x, y, z, .34 * s);
  _restCutlery(b, id, x - .47 * s, y, z + .02, s: .54 * s);
  _restCutlery(b, id, x + .47 * s, y, z + .02, s: .54 * s, type: 3);
  _restGlass(b, id, x + .46 * s, y - .33 * s, z, s: .50 * s, filled: true);
  _restNapkin(b, id, x - .46 * s, y + .29 * s, z, .54 * s);
}

void _restTray(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  bool desserts = false,
}) {
  b.vessel(x, y, z, .62, .085, _steel, _cream, id: id, wall: .04, sides: 32);
  for (var i = 0; i < 3; i++) {
    final a = i * 2 * math.pi / 3,
        dx = x + .32 * math.cos(a),
        dy = y + .32 * math.sin(a);
    if (desserts) {
      b.box(dx - .14, dy - .13, z + .085, .28, .26, .22, _gold, id: id);
      b.box(dx - .14, dy - .13, z + .305, .28, .26, .045, _red, id: id);
      _oval(b, id, dx, dy, z + .39, .06, .06, .05, _red);
    } else {
      _restDish(b, id, dx, dy, z + .08, .23);
    }
  }
}

void _restChef(MeshBuilder b, String id, double x, double y) {
  _person(b, id, x, y, .125, scale: 1, arm: .38, shirt: _white);
  b.cylinder(x, y, 1.78, .19, .16, _white, id: id, sides: 24);
  for (var i = 0; i < 5; i++) {
    final a = i * 2 * math.pi / 5;
    _oval(
      b,
      id,
      x + .13 * math.cos(a),
      y + .13 * math.sin(a),
      2.0,
      .13,
      .13,
      .16,
      _white,
    );
  }
}

void _restKitchen(MeshBuilder b, String id, {bool wash = false}) {
  b.box(-1.45, -.65, .125, 2.90, .65, .84, _steel, id: id);
  b.box(-1.49, -.68, .965, 2.98, .71, .09, _cream, id: id);
  if (wash) {
    for (final x in [-.85, .25]) {
      b.vessel(
        x,
        -.32,
        1.055,
        .28,
        .18,
        _steel,
        _ink,
        id: id,
        wall: .04,
        sides: 24,
      );
    }
    _rod(
      b,
      id,
      const V3(-.85, -.58, 1.05),
      const V3(-.85, -.58, 1.56),
      .05,
      _steel,
    );
    _rod(
      b,
      id,
      const V3(-.85, -.58, 1.56),
      const V3(-.85, -.25, 1.56),
      .05,
      _steel,
    );
    for (var i = 0; i < 5; i++) {
      b.box(.70 + i * .13, -.54, 1.06, .045, .46, .36, _white, id: id);
    }
  } else {
    for (final x in [-.99, -.45])
      for (final y in [-.47, -.17]) {
        {
          b.cylinder(x, y, 1.055, .12, .045, _ink, id: id, sides: 20);
        }
      }
    b.box(-1.29, -.05, .30, .91, .06, .45, _ink, id: id);
    b.vessel(
      .57,
      -.33,
      1.055,
      .31,
      .32,
      _steel,
      _ink,
      id: id,
      wall: .04,
      sides: 24,
    );
    b.box(.95, -.57, 1.055, .39, .48, .06, _wood, id: id);
  }
}

MeshBuilder _restaurant(String id, double t) {
  final b = MeshBuilder(), wave = math.sin(math.pi * t);
  if (id.compareTo('t048_114') < 0) _base(b, id);
  switch (id) {
    case 't048_01':
      b.box(-.59, -.44, .125, 1.18, .71, 1.02, _wood, id: id);
      b.box(-.65, -.48, 1.145, 1.30, .79, .09, _cream, id: id);
      _restMenu(b, id, 0, -.02, 1.24, open: true);
      _person(b, id, .76, -.41, .125, arm: .65, shirt: _violet);
      break;
    case 't048_02':
      for (final x in [-.77, .77]) {
        _table(b, id, x, .12, w: 1.12);
        _restChair(b, id, x, -.69);
        _restPlace(b, id, x, .12, .945, s: .74);
      }
      b.box(-1.48, -1.10, .125, 2.96, .08, 1.65, _cream, id: id);
      for (var i = 0; i < 3; i++) {
        b.box(-1.27 + i * .94, -1.00, .94, .69, .028, .55, _water, id: id);
      }
      break;
    case 't048_03':
      _restMenu(b, id, 0, 0, .125, open: true);
      break;
    case 't048_05':
      _table(b, id, .45, .25, w: 1.36);
      _restChair(b, id, -.68, -.42);
      _person(b, id, -.68, -.42, .62, scale: .78, seated: true, arm: .70);
      _restPlace(b, id, .40, .25, .945);
      _plate(b, id, .40, .25, 1.01);
      break;
    case 't048_0A':
      _table(b, id, 0, .18, w: 1.74);
      _restDish(b, id, -.55 + 1.10 * t, .15, .945 + .48 * wave, .29);
      _restCutlery(b, id, -.48, .15, .965, s: .60);
      _restGlass(b, id, .50, -.13, .945, s: .60);
      _workHand(b, id, V3(-.55 + 1.10 * t, .15, 1.06 + .48 * wave));
      break;
    case 't048_0B':
      _table(b, id, .52, .34, w: 1.35);
      _restChair(b, id, -.24, -.40 + .21 * t);
      _person(b, id, -1.04, -.21, .125, scale: .84, arm: .55, shirt: _violet);
      _person(
        b,
        id,
        -.24,
        -.90 + .50 * t,
        .125 + .49 * t,
        scale: .82,
        seated: t > .6,
        step: wave,
        arm: .22,
      );
      break;
    case 't048_0C':
      _table(b, id, 0, .22, w: 1.50);
      _restGlass(b, id, .28, .30, .945, s: .75, filled: t > .3);
      b.vessel(
        -.43 + .12 * t,
        .24,
        1.35 + .10 * wave,
        .22,
        .42,
        _steel,
        _water,
        id: id,
        wall: .04,
        sides: 24,
      );
      _rod(
        b,
        id,
        V3(-.22 + .12 * t, .24, 1.70),
        const V3(.28, .30, 1.46),
        .065,
        _steel,
      );
      _workHand(b, id, V3(-.58 + .12 * t, .24, 1.60));
      for (var i = 0; i < 3; i++) {
        _oval(
          b,
          id,
          .28,
          .30,
          1.38 - .34 * ((t + i / 3) % 1),
          .025,
          .025,
          .06,
          _water,
        );
      }
      break;
    case 't048_0D':
      _table(b, id, 0, .15, w: 1.52);
      _restMenu(b, id, .03, .15, .945, open: true);
      _person(b, id, -.67, -.56, .125, scale: .90, arm: .45 + .35 * wave);
      _person(b, id, .92, -.35, .125, scale: .85, arm: .36, shirt: _white);
      _workHand(b, id, V3(-.12 + .28 * t, .13, 1.08));
      break;
    case 't048_0E':
      _table(b, id, 0, .26, w: 1.25);
      _restMenu(b, id, -.16, .26, .945, open: true);
      _person(b, id, .84, .18, .125, scale: .84, arm: .45, shirt: _white);
      b.box(.59, .54, 1.08, .33, .24, .045, _cream, id: id);
      for (var i = 0; i < 4; i++) {
        b.box(.62, .57 + i * .045, 1.126, .25, .012, .006, _ink, id: id);
      }
      _rod(
        b,
        id,
        V3(.64 + .22 * t, .64, 1.14),
        V3(.64 + .22 * t, .70, 1.42),
        .018,
        _blue,
      );
      break;
    case 't048_0G':
      _table(b, id, 0, .18, w: 1.74);
      _restTray(b, id, .76, -.53, 1.10 + .20 * wave);
      _restDish(
        b,
        id,
        -.40 + 1.16 * t,
        .16 - .69 * t,
        .945 + .39 * wave + .16 * t,
        .30,
      );
      _workHand(
        b,
        id,
        V3(-.40 + 1.16 * t, .16 - .69 * t, 1.03 + .39 * wave + .16 * t),
      );
      break;
    case 't048_0H':
      _person(
        b,
        id,
        -.72 + 1.44 * t,
        0,
        .125,
        arm: .85,
        step: math.sin(t * math.pi * 2),
        shirt: _white,
      );
      _restTray(b, id, -.72 + 1.44 * t, .48, 1.30);
      break;
    case 't048_0J':
      _table(b, id, 0, .20, w: 1.45);
      _restDish(b, id, .39, .20, .945, .25);
      b.box(
        -.40 + .65 * t,
        .08,
        .95 + .26 * wave,
        .37,
        .18,
        .025,
        _green,
        id: id,
      );
      for (var i = 0; i < 3; i++) {
        b.cylinder(
          .21 + i * .09,
          .04,
          .97,
          .045,
          .018,
          _gold,
          id: id,
          sides: 20,
        );
      }
      _workHand(b, id, V3(-.40 + .65 * t, .08, 1.01 + .26 * wave));
      break;
    case 't048_0L':
      _table(b, id, 0, .18, w: 1.48);
      b.box(-.35, -.05, .945, .66, .43, .06, _ink, id: id);
      b.box(-.32, -.02, 1.005, .60, .37, .018, _white, id: id);
      for (var i = 0; i < 4; i++) {
        b.box(-.27, .025 + i * .07, 1.024, .40, .015, .006, _ink, id: id);
      }
      b.box(
        -.64 + .91 * t,
        .26,
        .97 + .32 * wave,
        .33,
        .21,
        .03,
        _blue,
        id: id,
      );
      _workHand(b, id, V3(-.64 + .91 * t, .26, 1.04 + .32 * wave));
      break;
    case 't048_16':
      _person(b, id, 0, -.11, .125, arm: .83, shirt: _white);
      b.box(-.20, .16, .62, .40, .035, .36, _ink, id: id);
      _restTray(b, id, 0, .56, 1.29);
      break;
    case 't048_17':
      _restTray(b, id, 0, 0, .125, desserts: true);
      break;
    case 't048_18':
      b.vessel(
        0,
        0,
        .125,
        .62,
        .30,
        _wood,
        _cream,
        id: id,
        wall: .05,
        sides: 32,
      );
      for (var i = 0; i < 18; i++) {
        final a = i * math.pi / 9;
        _rod(
          b,
          id,
          V3(.56 * math.cos(a), .56 * math.sin(a), .15),
          V3(.60 * math.cos(a), .60 * math.sin(a), .42),
          .022,
          _gold,
        );
      }
      for (var i = 0; i < 4; i++) {
        _oval(
          b,
          id,
          -.30 + (i % 2) * .60,
          -.20 + (i ~/ 2) * .40,
          .40,
          .25,
          .19,
          .15,
          _gold,
        );
      }
      break;
    case 't048_19':
      _person(b, id, -.58, -.13, .125, arm: .64, shirt: _blue);
      _table(b, id, .60, .22, w: 1.15);
      b.vessel(.60, .22, .945, .36, .25, _ink, _cream, id: id, wall: .04);
      for (var i = 0; i < 3; i++) {
        _restDish(b, id, .60, .22, .98 + i * .085, .26);
      }
      break;
    case 't048_110':
      _restKitchen(b, id);
      break;
    case 't048_111':
      _restChef(b, id, 0, 0);
      break;
    case 't048_112':
      _restKitchen(b, id, wash: true);
      break;
    case 't048_113':
      _restKitchen(b, id, wash: true);
      _person(b, id, -.85, .39, .125, scale: .82, arm: .76, shirt: _blue);
      break;
    case 't048_114':
      b.box(-1.05, -.78, 0, 2.10, 1.56, .08, _wood, id: id);
      _restPlace(b, id, 0, 0, .08, s: 1.6);
      break;
    case 't048_115':
      _restDish(b, id, 0, 0, .04, .91);
      break;
    case 't048_116':
      _restDish(b, id, 0, 0, .04, .55);
      b.box(-.16, -.13, .13, .32, .26, .055, _gold, id: id);
      break;
    case 't048_117':
      _restDish(b, id, 0, 0, .04, .72, color: _cream);
      break;
    case 't048_118':
      _restDish(b, id, 0, 0, .04, .71, bowl: true);
      break;
    case 't048_119':
      _restGlass(b, id, 0, 0, .04, s: 1.65, filled: true);
      break;
    case 't048_120':
      _restGlass(b, id, 0, 0, .04, s: 1.50, stem: true, filled: true);
      break;
    case 't048_121':
      b.vessel(
        0,
        0,
        .04,
        .43,
        .58,
        _white,
        _cream,
        id: id,
        wall: .05,
        sides: 32,
      );
      for (var i = 0; i < 18; i++) {
        V3 p(int k) {
          final a = -math.pi / 2 + k * math.pi / 18;
          return V3(.41 + .30 * math.cos(a), 0, .34 + .23 * math.sin(a));
        }

        _rod(b, id, p(i), p(i + 1), .052, _white);
      }
      break;
    case 't048_122':
      _restDish(b, id, 0, 0, .04, .60);
      b.vessel(
        0,
        0,
        .10,
        .25,
        .055,
        _white,
        _cream,
        id: id,
        wall: .035,
        sides: 28,
      );
      break;
    case 't048_123':
      _restNapkin(b, id, 0, 0, .05, 2.6);
      break;
    case 't048_124':
      _restCutlery(b, id, 0, 0, .05, s: 1.4);
      break;
    case 't048_125':
      _restCutlery(b, id, 0, 0, .05, s: 1.8, type: 1);
      break;
    case 't048_126':
      _restCutlery(b, id, 0, 0, .05, s: 1.8, type: 2);
      break;
    case 't048_127':
      _restCutlery(b, id, 0, 0, .05, s: 1.8, type: 3);
      break;
    case 't048_128':
      _restCutlery(b, id, 0, 0, .05, s: 1.35, type: 4);
      break;
    case 't048_129':
      _restCutlery(b, id, 0, 0, .05, s: 1.75, type: 5);
      break;
  }
  return b;
}

String? restaurantStudyNote(String id) => switch (id) {
  't048_113' => 'A dishwasher can mean a person or a machine; this restaurant example depicts the worker.',
  't048_124' || 't048_125' => 'Salad forks are usually smaller than dinner forks; individual designs vary.',
  't048_128' || 't048_129' =>
    'Teaspoons are generally smaller than soup spoons; designs vary.',
  't048_115' || 't048_116' || 't048_117' => 'Plate sizes and shapes vary; compare dinner, bread and salad plates in the place setting.',
  _ => null,
};

/// Original supermarket study objects and contextual department dioramas.
const marketMeshIds = <String>{
  't041_01',
  't041_02',
  't041_03',
  't041_04',
  't041_05',
  't041_06',
  't041_07',
  't041_08',
  't041_09',
  't041_010',
  't041_011',
  't041_024',
  't041_025',
  't041_028',
  't041_029',
  't041_032',
  't041_033',
  't041_036',
  't041_037',
  't041_112',
  't041_113',
  't041_114',
  't041_115',
  't041_116',
  't041_117',
  't041_118',
  't041_119',
  't041_120',
  't041_121',
  't041_122',
  't041_123',
  't041_140',
  't041_141',
  't041_144',
  't041_145',
  't041_148',
  't041_149',
  't041_152',
  't041_153',
};
List<MeshFace> marketMeshFaces(String id) => marketMeshIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_marketStudy(id).faces),
      )
    : const [];
void _marketCan(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  Color c, {
  double s = 1,
  bool tuna = false,
}) {
  final h = (tuna ? .24 : .56) * s, r = .20 * s;
  b.cylinder(x, y, z, r, h, c, id: id, sides: 24);
  for (final dz in [0.0, h - .035 * s]) {
    b.cylinder(x, y, z + dz, r + .012 * s, .035 * s, _steel, id: id, sides: 24);
  }
  b.box(
    x - r * .67,
    y + r * .78,
    z + h * .30,
    r * 1.34,
    .033 * s,
    h * .39,
    _cream,
    id: id,
  );
  if (tuna) {
    _oval(b, id, x, y, z + h + .012 * s, .10 * s, .045 * s, .012 * s, _ink);
  } else {
    for (var i = 0; i < 3; i++) {
      b.box(
        x - r * .50,
        y + r * .82,
        z + h * .36 + i * h * .08,
        r,
        .018 * s,
        .012 * s,
        _red,
        id: id,
      );
    }
  }
}

void _marketPack(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  Color c, {
  double w = .48,
  double h = .67,
  double d = .24,
}) {
  b.box(x - w / 2, y - d / 2, z, w, d, h, c, id: id);
  b.box(
    x - w * .36,
    y + d / 2,
    z + h * .27,
    w * .72,
    .012,
    h * .40,
    _cream,
    id: id,
  );
  for (var i = 0; i < 3; i++) {
    b.box(
      x - w * .28,
      y + d / 2 + .012,
      z + h * (.34 + i * .09),
      w * .56,
      .010,
      .022,
      _ink,
      id: id,
    );
  }
  b.box(x - w / 2, y - d / 2, z + h, w, d, .025, _white, id: id);
}

void _marketBottle(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  Color c, {
  double s = 1,
  bool water = false,
}) {
  b.cylinder(
    x,
    y,
    z,
    .19 * s,
    .65 * s,
    c,
    id: id,
    sides: 24,
    topRadius: .22 * s,
  );
  b.cylinder(
    x,
    y,
    z + .65 * s,
    .22 * s,
    .20 * s,
    c,
    id: id,
    sides: 24,
    topRadius: .09 * s,
  );
  b.cylinder(x, y, z + .85 * s, .09 * s, .13 * s, _steel, id: id, sides: 20);
  b.cylinder(
    x,
    y,
    z + .98 * s,
    .12 * s,
    .065 * s,
    water ? _blue : _red,
    id: id,
    sides: 20,
  );
  if (water) {
    for (var i = 0; i < 4; i++) {
      b.cylinder(
        x,
        y,
        z + .08 * s + i * .12 * s,
        .205 * s,
        .024 * s,
        _water,
        id: id,
        sides: 24,
      );
    }
  }
  b.box(
    x - .14 * s,
    y + .18 * s,
    z + .25 * s,
    .28 * s,
    .04 * s,
    .22 * s,
    _cream,
    id: id,
  );
}

void _marketLoaf(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double s = 1,
}) {
  b.box(x - .25 * s, y - .42 * s, z, .50 * s, .84 * s, .25 * s, _gold, id: id);
  _oval(b, id, x, y, z + .26 * s, .26 * s, .43 * s, .22 * s, _gold);
  for (var i = 0; i < 5; i++) {
    _rod(
      b,
      id,
      V3(x - .20 * s, y + (-.27 + i * .13) * s, z + .36 * s),
      V3(x + .12 * s, y + (-.34 + i * .13) * s, z + .41 * s),
      .014 * s,
      _wood,
    );
  }
}

void _marketShelf(
  MeshBuilder b,
  String id,
  double x,
  double y, {
  int type = 0,
  double scale = 1,
}) {
  final s = scale;
  for (final dx in [-.95, .90]) {
    b.box(
      x + dx * s,
      y - .30 * s,
      .125,
      .06 * s,
      .64 * s,
      1.64 * s,
      _steel,
      id: id,
    );
  }
  b.box(
    x - .95 * s,
    y - .30 * s,
    .125,
    1.90 * s,
    .07 * s,
    1.65 * s,
    _cream,
    id: id,
  );
  for (var j = 0; j < 3; j++) {
    final z = .20 + j * .50 * s;
    b.box(
      x - .95 * s,
      y - .30 * s,
      z,
      1.90 * s,
      .64 * s,
      .075 * s,
      _steel,
      id: id,
    );
    for (var i = 0; i < 4; i++) {
      final xx = x + (-.70 + i * .46) * s, zz = z + .075 * s;
      switch (type) {
        case 0:
          _marketCan(
            b,
            id,
            xx,
            y + .02 * s,
            zz,
            i.isEven ? _red : _green,
            s: .67 * s,
          );
          break;
        case 1:
          _marketLoaf(b, id, xx, y + .02 * s, zz, s: .48 * s);
          break;
        case 2:
          _marketPack(
            b,
            id,
            xx,
            y + .02 * s,
            zz,
            i.isEven ? _blue : _white,
            w: .37 * s,
            h: .35 * s,
            d: .35 * s,
          );
          break;
        case 3:
          _marketPack(
            b,
            id,
            xx,
            y + .02 * s,
            zz,
            i.isEven ? _gold : _red,
            w: .37 * s,
            h: .37 * s,
            d: .23 * s,
          );
          break;
        case 4:
          for (var k = 0; k < 2; k++) {
            b.cylinder(
              xx,
              y + .03 * s,
              zz + k * .16 * s,
              .16 * s,
              .16 * s,
              _white,
              id: id,
              sides: 20,
            );
          }
          break;
        case 5:
          _marketBottle(
            b,
            id,
            xx,
            y + .02 * s,
            zz,
            i.isEven ? _red : _water,
            s: .36 * s,
            water: i.isOdd,
          );
          break;
        case 6:
          _marketPack(
            b,
            id,
            xx,
            y + .02 * s,
            zz,
            i.isEven ? _red : _violet,
            w: .36 * s,
            h: .32 * s,
            d: .22 * s,
          );
          break;
      }
    }
  }
}

void _marketCart(MeshBuilder b, String id, {bool basket = false}) {
  final z = basket ? .12 : .55;
  final w = basket ? .62 : .82, d = basket ? .42 : .56, h = basket ? .53 : .65;
  final c = basket ? _blue : _steel;
  b.box(-w, -d, z, w * 2, d * 2, .07, c, id: id);
  for (final x in [-w, w]) {
    _rod(b, id, V3(x, -d, z + h), V3(x, d, z + h), .035, c);
    for (var i = 0; i < 9; i++) {
      _rod(
        b,
        id,
        V3(x, -d + i * d / 4, z),
        V3(x, -d + i * d / 4, z + h),
        .019,
        c,
      );
    }
  }
  for (final y in [-d, d]) {
    _rod(b, id, V3(-w, y, z + h), V3(w, y, z + h), .035, c);
    for (var i = 0; i < 11; i++) {
      _rod(
        b,
        id,
        V3(-w + i * w / 5, y, z),
        V3(-w + i * w / 5, y, z + h),
        .019,
        c,
      );
    }
  }
  for (final dz in [.16, .32, .48]) {
    for (final x in [-w, w]) {
      _rod(b, id, V3(x, -d, z + dz), V3(x, d, z + dz), .015, c);
    }
    for (final y in [-d, d]) {
      _rod(b, id, V3(-w, y, z + dz), V3(w, y, z + dz), .015, c);
    }
  }
  if (basket) {
    for (final x in [-w, w])
      for (var i = 0; i < 12; i++) {
        V3 p(int j) {
          final a = j * math.pi / 12;
          return V3(x, d * math.cos(a), z + h + .43 * math.sin(a));
        }

        _rod(b, id, p(i), p(i + 1), .037, _ink);
      }
  } else {
    for (final x in [-.62, .62])
      for (final y in [-.42, .42]) {
        _rod(b, id, V3(x, y, z), V3(x, y, .22), .035, _steel);
        _rod(b, id, V3(x, y - .045, .21), V3(x, y + .045, .21), .13, _ink);
      }
    _rod(
      b,
      id,
      const V3(-.82, -.56, 1.20),
      const V3(-.82, -.85, 1.45),
      .038,
      _steel,
    );
    _rod(
      b,
      id,
      const V3(.82, -.56, 1.20),
      const V3(.82, -.85, 1.45),
      .038,
      _steel,
    );
    _rod(
      b,
      id,
      const V3(-.82, -.85, 1.45),
      const V3(.82, -.85, 1.45),
      .053,
      _red,
    );
  }
}

void _marketCheckout(MeshBuilder b, String id, {bool register = true}) {
  b.box(-1.20, -.37, .125, 2.40, .74, .80, _wood, id: id);
  b.box(-1.25, -.42, .925, 2.50, .84, .09, _steel, id: id);
  b.box(-1.12, -.32, 1.015, 1.20, .64, .035, _ink, id: id);
  for (var i = 0; i < 8; i++) {
    b.box(-1.10 + i * .15, -.31, 1.05, .012, .62, .008, _steel, id: id);
  }
  if (register) {
    b.box(.36, -.25, 1.015, .62, .48, .20, _cream, id: id);
    b.box(.44, -.15, 1.215, .44, .16, .32, _ink, id: id);
    b.box(.48, .012, 1.265, .36, .018, .22, _water, id: id);
    for (var i = 0; i < 4; i++)
      for (var j = 0; j < 2; j++) {
        {
          b.box(
            .40 + i * .13,
            .08 + j * .07,
            1.215,
            .08,
            .045,
            .018,
            _steel,
            id: id,
          );
        }
      }
  }
}

void _marketBag(
  MeshBuilder b,
  String id, {
  bool plastic = false,
  double x = 0,
  double y = 0,
  double z = .125,
  double s = 1,
}) {
  final c = plastic ? _water : _gold;
  b.box(x - .39 * s, y - .23 * s, z, .78 * s, .46 * s, .07 * s, c, id: id);
  for (final xx in [-.39, .34]) {
    b.box(
      x + xx * s,
      y - .23 * s,
      z + .07 * s,
      .05 * s,
      .46 * s,
      .74 * s,
      c,
      id: id,
    );
  }
  for (final yy in [-.23, .18]) {
    b.box(
      x - .34 * s,
      y + yy * s,
      z + .07 * s,
      .68 * s,
      .05 * s,
      .74 * s,
      c,
      id: id,
    );
  }
  if (plastic) {
    for (final yy in [-.23, .23])
      for (var i = 0; i < 12; i++) {
        V3 p(int j) {
          final a = j * math.pi / 12;
          return V3(
            x + .29 * s * math.cos(a),
            y + yy * s,
            z + .80 * s + .35 * s * math.sin(a),
          );
        }

        _rod(b, id, p(i), p(i + 1), .035 * s, c);
      }
    for (var i = 0; i < 5; i++) {
      b.box(
        x + (-.32 + i * .14) * s,
        y + .23 * s,
        z + .12 * s,
        .022 * s,
        .015 * s,
        .55 * s,
        _white,
        id: id,
      );
    }
  } else {
    for (var i = 0; i < 5; i++) {
      b.box(
        x + (-.34 + i * .16) * s,
        y + .23 * s,
        z + .70 * s,
        .045 * s,
        .015 * s,
        .11 * s,
        _wood,
        id: id,
      );
    }
  }
}

void _marketColdCase(MeshBuilder b, String id, {int type = 0}) {
  b.box(-1.15, -.48, .125, 2.30, .96, .68, _steel, id: id);
  b.box(-1.08, -.41, .805, 2.16, .82, .07, _cream, id: id);
  for (var i = 0; i < 4; i++) {
    final x = -.80 + i * .52;
    if (type == 0) {
      b.box(x - .23, -.29, .875, .46, .58, .06, _white, id: id);
      _oval(b, id, x, 0, .99, .19, .22, .10, i.isEven ? _red : _gold);
    } else {
      _marketPack(
        b,
        id,
        x,
        0,
        .875,
        i.isEven ? _blue : _violet,
        w: .40,
        h: .26,
        d: .47,
      );
    }
  }
  for (final x in [-1.15, 1.10]) {
    b.box(x, -.48, .875, .05, .96, .40, _steel, id: id);
  }
  b.box(-1.15, -.48, 1.275, 2.30, .96, .025, _water, id: id);
  for (var i = 0; i < 3; i++) {
    b.box(-.95 + i * .70, .48, .39, .55, .025, .20, _cream, id: id);
  }
}

void _marketTub(
  MeshBuilder b,
  String id,
  Color c,
  Color content, {
  bool ice = false,
}) {
  b.cylinder(0, 0, .125, .43, .65, c, id: id, sides: 32, topRadius: .55);
  b.vessel(0, 0, .76, .55, .08, c, content, id: id, wall: .035, sides: 32);
  b.cylinder(0, 0, .79, .49, .02, content, id: id, sides: 32);
  b.box(-.30, .50, .32, .60, .04, .24, _white, id: id);
  if (ice) {
    for (var i = 0; i < 3; i++) {
      _oval(
        b,
        id,
        -.26 + i * .26,
        .04,
        .88,
        .24,
        .24,
        .20,
        i.isEven ? _cream : _red,
      );
    }
  } else {
    b.cylinder(.67, 0, .125, .48, .055, _white, id: id, sides: 32);
  }
}

void _marketLoose(
  MeshBuilder b,
  String id,
  Color c, {
  bool grain = false,
  bool flour = false,
}) {
  b.vessel(
    .35,
    .15,
    .125,
    .50,
    .20,
    _white,
    _cream,
    id: id,
    wall: .035,
    sides: 32,
  );
  for (var i = 0; i < 38; i++) {
    final a = i * 2.399, r = .40 * math.sqrt(i / 38);
    _oval(
      b,
      id,
      .35 + r * math.cos(a),
      .15 + r * math.sin(a),
      .34 + (i % 4) * .018,
      grain ? .075 : .048,
      grain ? .025 : .048,
      .028,
      c,
    );
  }
  _marketPack(
    b,
    id,
    -.50,
    -.03,
    .125,
    flour ? _blue : _gold,
    w: .68,
    h: 1.0,
    d: .38,
  );
  if (flour) b.box(-.75, .17, .70, .50, .02, .14, _white, id: id);
}

MeshBuilder _marketStudy(String id) {
  final b = MeshBuilder();
  _base(b, id);
  switch (id) {
    case 't041_01':
      b.box(-.80, -.42, .125, 1.60, .84, 1.64, _steel, id: id);
      b.box(-.68, .42, 1.05, 1.36, .04, .53, _ink, id: id);
      _rod(b, id, const V3(0, .46, 1.31), const V3(0, .64, 1.31), .24, _steel);
      b.box(-.68, .46, .35, 1.36, .31, .24, _blue, id: id);
      _marketBottle(b, id, -.46, .70, .59, _water, s: .55, water: true);
      _marketBottle(b, id, .22, .70, .59, _green, s: .53);
      break;
    case 't041_02':
      _marketColdCase(b, id);
      break;
    case 't041_03':
      _marketCart(b, id);
      break;
    case 't041_04':
      for (var i = 0; i < 4; i++) {
        _marketCan(
          b,
          id,
          -.54 + (i % 2) * 1.08,
          -.33 + (i ~/ 2) * .66,
          .125,
          i.isEven ? _red : _green,
          s: 1.1,
        );
      }
      _marketCan(b, id, -.54, -.33, .76, _blue, s: 1.1);
      break;
    case 't041_05':
      _marketShelf(b, id, -.38, -.72, scale: .68);
      _marketShelf(b, id, -.38, .74, type: 3, scale: .68);
      _person(b, id, 1.0, .02, .125, scale: .76, step: .65, shirt: _violet);
      break;
    case 't041_06':
      _marketShelf(b, id, 0, 0, type: 1);
      break;
    case 't041_07':
      _marketCart(b, id, basket: true);
      break;
    case 't041_08':
      _person(b, id, -.48, 0, .125, arm: .35, shirt: _violet);
      b.box(-.62, .17, 1.06, .28, .035, .14, _white, id: id);
      _table(b, id, .67, .19, w: 1.25);
      b.box(.43, -.12, .945, .49, .36, .22, _ink, id: id);
      _restMenu(b, id, .83, .30, .945, open: true);
      break;
    case 't041_09':
      _marketShelf(b, id, 0, 0, type: 2);
      break;
    case 't041_010':
      _marketPack(b, id, -.54, 0, .125, _violet, w: .72, h: 1.18, d: .38);
      b.vessel(
        .55,
        .15,
        .125,
        .43,
        .22,
        _steel,
        _cream,
        id: id,
        wall: .04,
        sides: 28,
      );
      for (var i = 0; i < 20; i++) {
        final a = i * 2.399, r = .35 * math.sqrt(i / 20);
        _oval(
          b,
          id,
          .55 + r * math.cos(a),
          .15 + r * math.sin(a),
          .33,
          .06,
          .05,
          .045,
          _wood,
        );
      }
      _oval(b, id, -.54, .21, .72, .14, .035, .12, _wood);
      for (final x in [-.68, -.54, -.40]) {
        _oval(b, id, x, .21, .87, .05, .028, .05, _wood);
      }
      break;
    case 't041_011':
      for (final x in [-.72, .72]) {
        b.box(x - .63, -.50, .125, 1.26, 1, .55, _wood, id: id);
        b.box(x - .63, -.50, .675, 1.26, 1, .12, _cream, id: id);
        for (var i = 0; i < 9; i++) {
          final xx = x - .40 + (i % 3) * .40, y = -.31 + (i ~/ 3) * .30;
          _oval(b, id, xx, y, .93, .17, .17, .15, x < 0 ? _red : _green);
        }
      }
      break;
    case 't041_024':
      _marketCan(b, id, -.50, 0, .125, _red, s: 1.5);
      b.vessel(
        .57,
        0,
        .125,
        .49,
        .24,
        _white,
        _cream,
        id: id,
        wall: .04,
        sides: 32,
      );
      b.cylinder(.57, 0, .34, .44, .02, _gold, id: id, sides: 28);
      for (var i = 0; i < 8; i++) {
        b.box(
          .34 + (i % 3) * .17,
          -.17 + (i ~/ 3) * .15,
          .36,
          .08,
          .08,
          .035,
          i.isEven ? _green : _red,
          id: id,
        );
      }
      break;
    case 't041_025':
      _marketCan(b, id, -.48, 0, .125, _blue, s: 1.5, tuna: true);
      b.vessel(
        .54,
        0,
        .125,
        .31,
        .31,
        _steel,
        _cream,
        id: id,
        wall: .035,
        sides: 28,
      );
      for (var i = 0; i < 8; i++) {
        _oval(
          b,
          id,
          .54 + (i % 3 - 1) * .14,
          (i ~/ 3 - 1) * .13,
          .38,
          .10,
          .08,
          .055,
          _red,
        );
      }
      break;
    case 't041_028':
      _marketLoose(b, id, _cream, grain: true);
      break;
    case 't041_029':
      _marketLoaf(b, id, -.30, 0, .125, s: 1.6);
      for (var i = 0; i < 3; i++) {
        b.box(.43 + i * .13, -.32, .125, .10, .64, .49, _cream, id: id);
      }
      break;
    case 't041_032':
      for (var i = 0; i < 3; i++) {
        b.cylinder(0, 0, .125 + i * .23, .73, .16, _gold, id: id, sides: 36);
        b.cylinder(0, 0, .285 + i * .23, .73, .07, _red, id: id, sides: 36);
      }
      for (var i = 0; i < 8; i++) {
        _oval(
          b,
          id,
          .51 * math.cos(i * math.pi / 4),
          .51 * math.sin(i * math.pi / 4),
          .91,
          .11,
          .11,
          .10,
          _cream,
        );
      }
      break;
    case 't041_033':
      _marketTub(b, id, _blue, _white);
      break;
    case 't041_036':
      b.box(-.72, -.38, .125, 1.07, .76, .27, _gold, id: id);
      b.box(-.75, -.41, .395, 1.13, .82, .025, _cream, id: id);
      for (var i = 0; i < 4; i++) {
        b.box(.45 + i * .14, -.32, .125, .10, .64, .24, _gold, id: id);
      }
      break;
    case 't041_037':
      _marketTub(b, id, _green, _cream);
      b.box(-.25, .56, .39, .50, .03, .11, _green, id: id);
      break;
    case 't041_112':
      _marketColdCase(b, id, type: 1);
      break;
    case 't041_113':
      _marketShelf(b, id, 0, 0, type: 3);
      break;
    case 't041_114':
      _marketShelf(b, id, 0, 0, type: 4);
      break;
    case 't041_115':
      _marketShelf(b, id, 0, 0, type: 5);
      break;
    case 't041_116':
      _marketShelf(b, id, 0, 0, type: 6);
      break;
    case 't041_117':
      _marketCheckout(b, id);
      break;
    case 't041_118':
      b.box(-.73, -.50, .125, 1.46, 1.0, .29, _steel, id: id);
      b.box(-.66, -.43, .415, 1.32, .86, .19, _cream, id: id);
      b.box(-.43, -.39, .605, .86, .30, .55, _ink, id: id);
      b.box(-.36, -.075, .69, .72, .035, .35, _water, id: id);
      for (var i = 0; i < 5; i++)
        for (var j = 0; j < 4; j++) {
          {
            b.box(
              -.58 + i * .24,
              .03 + j * .095,
              .61,
              .15,
              .065,
              .045,
              _steel,
              id: id,
            );
          }
        }
      b.box(-.53, .50, .22, 1.06, .04, .08, _ink, id: id);
      break;
    case 't041_119':
      _marketCheckout(b, id);
      _person(b, id, .65, -.77, .125, scale: .79, arm: .66, shirt: _blue);
      _marketCan(b, id, -.48, .01, 1.06, _red, s: .6);
      break;
    case 't041_120':
      for (var i = 0; i < 3; i++) {
        _person(
          b,
          id,
          -.95 + i * .88,
          .27,
          .125,
          scale: .82,
          shirt: [_blue, _teal, _violet][i],
        );
      }
      b.box(-1.42, -.56, .125, 2.84, .13, .72, _wood, id: id);
      break;
    case 't041_121':
      _marketCheckout(b, id, register: false);
      _person(b, id, .62, -.77, .125, scale: .82, arm: .72, shirt: _green);
      _marketBag(b, id, x: .58, y: .02, z: 1.015, s: .48);
      _marketPack(b, id, -.26, .08, 1.05, _red, w: .34, h: .39, d: .19);
      break;
    case 't041_122':
      _marketBag(b, id);
      break;
    case 't041_123':
      _marketBag(b, id, plastic: true);
      break;
    case 't041_140':
      _marketPack(b, id, -.45, 0, .125, _red, w: .70, h: 1.12, d: .27);
      for (var i = 0; i < 6; i++) {
        _oval(
          b,
          id,
          .46 + (i % 2) * .22,
          -.32 + (i ~/ 2) * .23,
          .20 + (i % 3) * .04,
          .24,
          .18,
          .045,
          _gold,
        );
      }
      break;
    case 't041_141':
      b.box(-.72, -.28, .125, 1.44, .56, .16, _violet, id: id);
      b.box(-.44, -.29, .285, .88, .58, .025, _cream, id: id);
      for (var i = 0; i < 3; i++) {
        b.box(-.54 + i * .36, .42, .125, .32, .34, .15, _wood, id: id);
      }
      break;
    case 't041_144':
      _marketTub(b, id, _violet, _cream, ice: true);
      break;
    case 't041_145':
      _marketLoose(b, id, _white, flour: true);
      break;
    case 't041_148':
      _marketLoose(b, id, _white);
      break;
    case 't041_149':
      _marketBottle(b, id, 0, 0, .125, _gold, s: 1.65);
      break;
    case 't041_152':
      _marketCan(b, id, 0, 0, .125, _red, s: 2.0);
      b.box(-.20, .41, .68, .40, .025, .18, _white, id: id);
      break;
    case 't041_153':
      _marketBottle(b, id, 0, 0, .125, _water, s: 1.65, water: true);
      break;
  }
  return b;
}

String? marketStudyNote(String id) => switch (id) {
  't041_08' || 't041_119' || 't041_121' => 'The role is illustrated by the task and workplace, not a person’s appearance.',
  't041_033' || 't041_037' => 'Packaging is illustrative; yogurt and sour cream can look alike. Read the product label.',
  't041_145' || 't041_148' => 'White flour and sugar may look similar; these are example packages, not universal identification marks.',
  _ => null,
};

/// US kitchen-measure examples and original food-preparation demonstrations.
const kitchenMeasureIds = <String>{
  't043_01',
  't043_02',
  't043_03',
  't043_04',
  't043_05',
  't043_06',
  't043_07',
  't043_08',
  't043_09',
  't043_010',
  't043_011',
  't043_012',
  't043_030',
  't043_0A',
};
const foodPrepIds = <String>{
  't044_045',
  't044_0A',
  't044_0B',
  't044_0C',
  't044_0D',
  't044_0E',
  't044_0F',
  't044_0G',
  't044_0H',
  't044_0I',
  't044_0J',
  't044_0K',
};
const foodStudyIds = <String>{...kitchenMeasureIds, ...foodPrepIds};
const foodStudyActionIds = <String>{
  't043_0A',
  't044_0A',
  't044_0B',
  't044_0C',
  't044_0D',
  't044_0E',
  't044_0F',
  't044_0G',
  't044_0H',
  't044_0I',
  't044_0J',
  't044_0K',
};
bool hasFoodStudyAction(String id) => foodStudyActionIds.contains(id);
List<MeshFace> foodStudyFaces(String id) => foodStudyIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_foodStudy(id, .5).faces),
      )
    : const [];
List<MeshFace> foodStudyActionFaces(String id, double phase) =>
    hasFoodStudyAction(id)
    ? List.unmodifiable(
        _foodStudy(
          id,
          phase.isFinite ? phase.clamp(0.0, 1.0).toDouble() : 0.0,
        ).faces,
      )
    : const [];
void _measureCup(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double r,
  double h,
  Color c, {
  bool filled = true,
  double level = .88,
}) {
  b.vessel(x, y, z, r, h, _steel, _cream, id: id, wall: .035, sides: 32);
  if (filled) {
    b.cylinder(x, y, z + h * level, r - .04, .014, c, id: id, sides: 32);
  }
  _rod(
    b,
    id,
    V3(x + r, y, z + h * .70),
    V3(x + r + .32, y, z + h * .70),
    .035,
    _ink,
  );
  for (var i = 1; i < 5; i++) {
    b.box(x - .11, y + r, z + h * i / 5, .22, .018, .012, _ink, id: id);
  }
}

void _measureSpoon(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double s,
  Color c, {
  bool filled = true,
}) {
  b.vessel(
    x,
    y,
    z,
    .23 * s,
    .10 * s,
    _steel,
    _cream,
    id: id,
    wall: .025 * s,
    sides: 24,
  );
  if (filled) _oval(b, id, x, y, z + .10 * s, .18 * s, .18 * s, .045 * s, c);
  _rod(
    b,
    id,
    V3(x, y - .23 * s, z + .07 * s),
    V3(x, y - .84 * s, z + .07 * s),
    .048 * s,
    _steel,
  );
}

void _measureJug(MeshBuilder b, String id, double h, double r, Color c) {
  b.cylinder(0, 0, .05, r, h * .68, c, id: id, sides: 32);
  b.cylinder(
    0,
    0,
    .05 + h * .68,
    r,
    h * .22,
    c,
    id: id,
    sides: 32,
    topRadius: r * .42,
  );
  b.cylinder(0, 0, .05 + h * .90, r * .42, h * .10, _blue, id: id, sides: 24);
  for (var i = 0; i < 12; i++) {
    V3 p(int j) {
      final a = -math.pi / 2 + j * math.pi / 12;
      return V3(r + r * .35 * math.cos(a), 0, h * .64 + h * .21 * math.sin(a));
    }

    _rod(b, id, p(i), p(i + 1), .045, _cream);
  }
  b.box(-r * .62, r * .93, h * .30, r * 1.24, .025, h * .26, _white, id: id);
}

void _foodBowl(
  MeshBuilder b,
  String id, {
  Color contents = _gold,
  double z = .125,
}) {
  b.vessel(0, 0, z, .67, .35, _steel, _cream, id: id, wall: .05, sides: 32);
  b.cylinder(0, 0, z + .24, .60, .02, contents, id: id, sides: 32);
}

void _prepPan(MeshBuilder b, String id, {Color contents = _gold}) {
  b.vessel(0, 0, .125, .73, .16, _ink, _steel, id: id, wall: .045, sides: 36);
  b.cylinder(0, 0, .19, .66, .025, contents, id: id, sides: 32);
  _rod(b, id, const V3(.73, 0, .21), const V3(1.34, 0, .27), .085, _ink);
}

void _prepEgg(MeshBuilder b, String id, double x, double y, double z) {
  _oval(b, id, x, y, z, .19, .19, .27, _cream);
}

void _prepOnion(MeshBuilder b, String id, double x, double y, double z) {
  _oval(b, id, x, y, z, .23, .23, .21, _violet);
  for (var i = 0; i < 8; i++) {
    final a = i * math.pi / 4;
    _rod(
      b,
      id,
      V3(x + .22 * math.cos(a), y + .22 * math.sin(a), z),
      V3(x, y, z + .20),
      .009,
      _cream,
    );
  }
}

void _prepBroccoli(MeshBuilder b, String id, double x, double y, double z) {
  _rod(b, id, V3(x, y, z), V3(x, y, z + .22), .07, _green);
  for (var i = 0; i < 5; i++) {
    final a = i * 2 * math.pi / 5;
    _oval(
      b,
      id,
      x + .10 * math.cos(a),
      y + .10 * math.sin(a),
      z + .26,
      .12,
      .12,
      .11,
      _green,
    );
  }
}

void _prepWhisk(MeshBuilder b, String id, double x, double y, double z) {
  for (var j = 0; j < 4; j++)
    for (var i = 0; i < 12; i++) {
      V3 p(int k) {
        final a = k * math.pi / 6, q = j * math.pi / 4;
        return V3(
          x + .16 * math.sin(a) * math.cos(q),
          y + .16 * math.sin(a) * math.sin(q),
          z + .29 * math.cos(a),
        );
      }

      _rod(b, id, p(i), p(i + 1), .013, _steel);
    }
  _rod(b, id, V3(x, y, z + .29), V3(x, y, z + .75), .055, _ink);
}

void _prepSpoon(MeshBuilder b, String id, double x, double y, double z) {
  _oval(b, id, x, y, z, .13, .21, .05, _wood);
  _rod(b, id, V3(x, y, z), V3(x - .30, y - .32, z + .58), .045, _wood);
}

void _prepSteam(MeshBuilder b, String id, double t) {
  for (final x in [-.32, 0.0, .32])
    for (var i = 0; i < 7; i++) {
      V3 p(int j) => V3(x + .055 * math.sin(j * .75 + t * 6), 0, .75 + j * .09);
      _rod(b, id, p(i), p(i + 1), .014, _white);
    }
}

MeshBuilder _foodStudy(String id, double t) {
  final b = MeshBuilder(),
      w = math.sin(math.pi * t),
      x = .36 * math.cos(t * math.pi * 2),
      y = .36 * math.sin(t * math.pi * 2);
  switch (id) {
    case 't043_01':
      _measureCup(b, id, 0, 0, .05, .29, .54, _water, level: .33);
      break;
    case 't043_02':
      _measureSpoon(b, id, 0, 0, .06, 1, _white, filled: false);
      break;
    case 't043_03':
      _measureCup(b, id, 0, 0, .05, .43, .88, _white);
      break;
    case 't043_04':
      _measureJug(b, id, 1.24, .40, _white);
      break;
    case 't043_05':
      _measureJug(b, id, 1.64, .62, _gold);
      break;
    case 't043_06':
      _measureSpoon(b, id, 0, 0, .06, 1, _white);
      break;
    case 't043_07':
      _measureSpoon(b, id, 0, 0, .06, 1.44, _cream);
      break;
    case 't043_08':
      _measureCup(b, id, 0, 0, .05, .34, .48, _wood);
      for (var i = 0; i < 20; i++) {
        final a = i * 2.399, r = .26 * math.sqrt(i / 20);
        _oval(
          b,
          id,
          r * math.cos(a),
          r * math.sin(a),
          .49,
          .035,
          .035,
          .018,
          _wood,
        );
      }
      break;
    case 't043_09':
      _measureCup(b, id, 0, 0, .05, .41, .61, _ink);
      for (var i = 0; i < 18; i++) {
        final a = i * 2.399, r = .32 * math.sqrt(i / 18);
        _oval(
          b,
          id,
          r * math.cos(a),
          r * math.sin(a),
          .62,
          .069,
          .046,
          .042,
          _wood,
        );
      }
      break;
    case 't043_010':
      _measureCup(b, id, 0, 0, .05, .48, .75, _white);
      break;
    case 't043_011':
    case 't043_012':
      b.box(-.80, -.60, .05, 1.60, 1.20, .22, _steel, id: id);
      b.box(-.68, -.48, .27, 1.36, .96, .06, _cream, id: id);
      b.box(-.32, .61, .10, .64, .035, .12, _ink, id: id);
      if (id == 't043_011') {
        b.box(-.23, -.20, .33, .46, .40, .22, _gold, id: id);
        for (var i = 0; i < 3; i++) {
          b.cylinder(
            -.13 + i * .13,
            .04,
            .55,
            .037,
            .008,
            _wood,
            id: id,
            sides: 12,
          );
        }
      } else {
        _oval(b, id, 0, 0, .67, .57, .45, .34, _wood);
        for (var i = 0; i < 3; i++) {
          _oval(b, id, .40 + i * .14, .19, .37, .11, .31, .09, _red);
        }
      }
      break;
    case 't043_030':
      _measureCup(b, id, 0, 0, .05, .28, 1.30, _water, level: .58);
      for (var i = 1; i < 10; i++) {
        b.box(
          -.10,
          .28,
          .05 + i * .125,
          i.isEven ? .20 : .12,
          .018,
          .010,
          _ink,
          id: id,
        );
      }
      break;
    case 't043_0A':
      _base(b, id);
      _foodBowl(b, id, contents: _cream);
      _measureSpoon(b, id, -.65 + .65 * t, .10, .60 + .28 * w, 1, _white);
      _workHand(b, id, V3(-.65 + .65 * t, -.73, .67 + .28 * w));
      for (var i = 0; i < 6; i++) {
        _oval(
          b,
          id,
          -.65 + .65 * t,
          .10,
          .60 - .27 * ((t + i / 6) % 1),
          .025,
          .025,
          .025,
          _white,
        );
      }
      break;
    case 't044_045':
      b.cylinder(0, 0, .05, .77, .17, _steel, id: id, sides: 40);
      b.cylinder(0, 0, .22, .70, .035, _white, id: id, sides: 40);
      for (var i = 0; i < 60; i++) {
        final a = i * math.pi / 30;
        _rod(
          b,
          id,
          V3(.62 * math.cos(a), .62 * math.sin(a), .26),
          V3(.69 * math.cos(a), .69 * math.sin(a), .26),
          i % 5 == 0 ? .019 : .008,
          _ink,
        );
      }
      _rod(b, id, const V3(0, 0, .27), const V3(.35, .35, .27), .028, _blue);
      _rod(b, id, const V3(0, 0, .28), const V3(-.13, .26, .28), .035, _red);
      break;
    case 't044_0A':
      _base(b, id);
      _foodBowl(b, id, contents: _white);
      for (var i = 0; i < 3; i++) {
        if (t < (i + 1) / 3) _prepEgg(b, id, -1.08 + i * .33, -.70, .37);
      }
      for (var i = 0; i < 3; i++) {
        if (t > i / 3) {
          _oval(b, id, -.27 + i * .27, 0, .39, .12, .12, .06, _gold);
        }
      }
      for (final s in [-1.0, 1.0]) {
        b.vessel(
          s * (.17 + .20 * w),
          0,
          .81,
          .19,
          .16,
          _cream,
          _white,
          id: id,
          wall: .03,
          sides: 18,
        );
      }
      _workHand(b, id, V3(-.17 - .20 * w, 0, .96));
      break;
    case 't044_0B':
      _base(b, id);
      _foodBowl(b, id);
      _prepWhisk(b, id, x * .55, y * .55, .66);
      _workHand(b, id, V3(x * .55, y * .55, 1.35));
      break;
    case 't044_0C':
      _base(b, id);
      _prepPan(b, id, contents: _steel);
      for (var i = 0; i < 9; i++) {
        if (i / 9 < t) {
          b.box(
            -.42 + (i % 3) * .28,
            -.42 + (i ~/ 3) * .28,
            .217,
            .24,
            .24,
            .008,
            _gold,
            id: id,
          );
        }
      }
      b.box(x - .12, y - .09, .23, .24, .18, .10, _gold, id: id);
      _workHand(b, id, V3(x, y, .40));
      break;
    case 't044_0D':
      _base(b, id);
      _prepPan(b, id, contents: _steel);
      b.vessel(
        -.65 + .22 * t,
        -.25,
        .64 + .14 * w,
        .40,
        .27,
        _steel,
        _gold,
        id: id,
        wall: .035,
      );
      for (var i = 0; i < 8; i++) {
        _oval(
          b,
          id,
          -.25 + .20 * ((t + i / 8) % 1),
          0,
          .26 + .50 * ((t + i / 8) % 1),
          .045,
          .045,
          .08,
          _gold,
        );
      }
      b.cylinder(0, 0, .22, .12 + .49 * t, .018, _gold, id: id, sides: 32);
      _workHand(b, id, V3(-.90 + .22 * t, -.25, .82));
      break;
    case 't044_0E':
      _base(b, id);
      _prepPan(b, id);
      _prepSpoon(b, id, x, y, .28);
      _workHand(b, id, V3(x - .30, y - .32, .86));
      break;
    case 't044_0F':
      _base(b, id);
      _prepPan(b, id);
      for (var i = 0; i < 12; i++) {
        final a = i * 2.399, r = .48 * math.sqrt(i / 12);
        _oval(
          b,
          id,
          r * math.cos(a),
          r * math.sin(a),
          .25,
          .16,
          .12,
          .04 + .08 * t,
          _gold,
        );
      }
      _prepSteam(b, id, t);
      break;
    case 't044_0G':
      _base(b, id);
      b.box(-.95, -.62, .125, 1.90, 1.24, .085, _wood, id: id);
      _prepOnion(b, id, -.48, .10, .43);
      for (var i = 0; i < 10; i++) {
        if (i / 10 < t) {
          b.box(
            .20 + (i % 3) * .16,
            -.27 + (i ~/ 3) * .16,
            .21,
            .12,
            .12,
            .07,
            _violet,
            id: id,
          );
        }
      }
      b.box(-.12, -.36, .28 + .36 * w, .09, .62, .20, _steel, id: id);
      _rod(
        b,
        id,
        V3(-.08, -.36, .39 + .36 * w),
        V3(-.08, -.80, .49 + .36 * w),
        .065,
        _ink,
      );
      _workHand(b, id, V3(-.08, -.80, .49 + .36 * w));
      break;
    case 't044_0H':
      _base(b, id);
      _prepPan(b, id, contents: _wood);
      for (var i = 0; i < 17; i++) {
        final a = i * 2.399 + t * 2, r = .52 * math.sqrt(i / 17);
        b.box(
          r * math.cos(a) - .05,
          r * math.sin(a) - .05,
          .23,
          .10,
          .10,
          .06,
          Color.lerp(_violet, _gold, t)!,
          id: id,
        );
      }
      _prepSpoon(b, id, x, y, .30);
      _workHand(b, id, V3(x - .30, y - .32, .88));
      break;
    case 't044_0I':
      _base(b, id);
      b.vessel(
        0,
        0,
        .125,
        .66,
        .64,
        _steel,
        _water,
        id: id,
        wall: .045,
        sides: 32,
      );
      for (var i = 0; i < 5; i++) {
        final a = i * 2 * math.pi / 5;
        _prepBroccoli(b, id, .34 * math.cos(a), .34 * math.sin(a), .58);
      }
      _prepSteam(b, id, t);
      break;
    case 't044_0J':
      _base(b, id);
      b.box(-.41, -.27, .125, .82, .54, 1.22, _steel, id: id);
      for (var i = 0; i < 5; i++)
        for (var j = 0; j < 7; j++) {
          {
            b.box(
              -.32 + i * .14,
              .27,
              .23 + j * .15,
              .075,
              .025,
              .055,
              _ink,
              id: id,
            );
          }
        }
      b.box(-.21, .30, .40 + .47 * w, .42, .29, .25, _gold, id: id);
      for (var i = 0; i < 14; i++) {
        if (i / 14 < t) {
          b.box(
            -.58 + (i % 5) * .20,
            .46 + (i ~/ 5) * .15,
            .125,
            .15,
            .035,
            .035,
            _gold,
            id: id,
          );
        }
      }
      _workHand(b, id, V3(0, .56, .56 + .47 * w));
      break;
    case 't044_0K':
      _base(b, id);
      _foodBowl(b, id, contents: _cream);
      for (var i = 0; i < 12; i++) {
        final a = i * 2.399 + 6 * t, r = .46 * math.sqrt(i / 12);
        _oval(
          b,
          id,
          r * math.cos(a),
          r * math.sin(a),
          .40,
          .09,
          .07,
          .05,
          i.isEven ? _green : _red,
        );
      }
      _prepSpoon(b, id, x, y, .43);
      _workHand(b, id, V3(x - .30, y - .32, 1.01));
      break;
  }
  return b;
}

String? foodStudyNote(String id) => switch (id) {
  't043_01' =>
    'A US fluid ounce measures volume, not weight. The model is illustrative.',
  't043_02' => 'tsp means teaspoon; it is a volume measure.',
  't043_03' => 'A US liquid pint is two US cups.',
  't043_04' => 'A US liquid quart is four US cups.',
  't043_05' => 'A US liquid gallon is four quarts.',
  't043_06' => 'A US teaspoon of salt; the quantity is measured by volume.',
  't043_07' => 'A US tablespoon is three teaspoons.',
  't043_08' => 'One quarter of a US cup of brown sugar.',
  't043_09' => 'One half of a US cup of raisins.',
  't043_010' => 'One US cup of flour; weight varies with how it is filled.',
  't043_011' => 'One ounce by weight; use a scale rather than estimating from the pictured size.',
  't043_012' => 'One pound by weight, or sixteen ounces.',
  't043_030' =>
    'Milliliters measure volume; read the graduation on a measuring vessel.',
  't044_045' => 'Each small division on the clock represents one minute.',
  't044_0D' => 'The source phrase is incomplete; this scene depicts pouring beaten eggs into a pan as a contextual example.',
  't044_0F' => 'A vocabulary demonstration, not a food-safety timing or temperature guide.',
  _ => null,
};

/// Original laundry vocabulary and animated contextual actions.
const laundryIds = <String>{
  't054_01',
  't054_02',
  't054_03',
  't054_04',
  't054_05',
  't054_06',
  't054_07',
  't054_08',
  't054_09',
  't054_010',
  't054_011',
  't054_012',
  't054_013',
  't054_014',
  't054_015',
  't054_016',
  't054_017',
  't054_018',
  't054_019',
  't054_020',
  't054_0A',
  't054_0B',
  't054_0C',
  't054_0D',
  't054_0E',
  't054_0F',
  't054_0G',
  't054_0H',
};
const laundryActionIds = <String>{
  't054_0A',
  't054_0B',
  't054_0C',
  't054_0D',
  't054_0E',
  't054_0F',
  't054_0G',
  't054_0H',
};
bool hasLaundryAction(String id) => laundryActionIds.contains(id);
List<MeshFace> laundryFaces(String id) => laundryIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_laundry(id, .5).faces),
      )
    : const [];
List<MeshFace> laundryActionFaces(String id, double phase) =>
    hasLaundryAction(id)
    ? List.unmodifiable(
        _laundry(
          id,
          phase.isFinite ? phase.clamp(0.0, 1.0).toDouble() : 0.0,
        ).faces,
      )
    : const [];
void _laundryShirt(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  Color c, {
  double s = 1,
  double wrinkle = 0,
  bool collar = false,
  bool stain = false,
  bool wet = false,
}) {
  final pts = <List<double>>[
    [-.33, -.50],
    [.33, -.50],
    [.33, .21],
    [.56, .10],
    [.70, .41],
    [.35, .62],
    [.13, .65],
    [.09, .49],
    [-.09, .49],
    [-.13, .65],
    [-.35, .62],
    [-.70, .41],
    [-.56, .10],
    [-.33, .21],
  ];
  // Triangulated flat garment silhouette with separately shaped torso and sleeves.
  void panel(List<int> indexes) {
    final v = indexes.map((i) {
      final p = pts[i];
      return V3(
        x + p[0] * s,
        y + p[1] * s,
        z + wrinkle * .055 * math.sin(i * 2.1),
      );
    }).toList();
    b.face(v, c, id: id);
    b.face(v.reversed.toList(), c, id: id);
  }

  panel([0, 1, 2, 13]);
  panel([13, 2, 7, 8]);
  panel([2, 3, 4, 5, 6, 7]);
  panel([8, 9, 10, 11, 12, 13]);
  for (var i = 0; i < pts.length; i++) {
    final p = pts[i], q = pts[(i + 1) % pts.length];
    _rod(
      b,
      id,
      V3(x + p[0] * s, y + p[1] * s, z + wrinkle * .055 * math.sin(i * 2.1)),
      V3(
        x + q[0] * s,
        y + q[1] * s,
        z + wrinkle * .055 * math.sin(((i + 1) % pts.length) * 2.1),
      ),
      .009 * s,
      Color.lerp(c, _ink, .18)!,
    );
  }
  if (collar) {
    for (final side in [-1.0, 1.0]) {
      b.face(
        [
          V3(x, y + .46 * s, z + .018),
          V3(x + side * .23 * s, y + .59 * s, z + .018),
          V3(x + side * .14 * s, y + .25 * s, z + .028),
        ],
        _cream,
        id: id,
      );
    }
    for (var i = 0; i < 4; i++) {
      b.cylinder(
        x,
        y + (.23 - i * .17) * s,
        z + .022,
        .023 * s,
        .012,
        _cream,
        id: id,
        sides: 12,
      );
    }
  }
  if (stain)
    for (var i = 0; i < 11; i++) {
      final angle = i * 2.399, r = .12 * s * math.sqrt(i / 11);
      _oval(
        b,
        id,
        x + .09 * s + r * math.cos(angle),
        y - .10 * s + r * math.sin(angle),
        z + .019,
        .065 * s,
        .045 * s,
        .011,
        _wood,
      );
    }
  if (wet)
    for (var i = 0; i < 6; i++) {
      _oval(
        b,
        id,
        x + (-.26 + i * .10) * s,
        y - .61 * s,
        z + .012,
        .028,
        .047,
        .025,
        _water,
      );
    }
}

void _laundryBasket(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  bool full = false,
  double s = 1,
}) {
  final r = .52 * s, h = .53 * s;
  b.cylinder(x, y, z, r * .86, .075 * s, _teal, id: id, sides: 24);
  for (var i = 0; i < 24; i++) {
    final a = i * math.pi / 12;
    _rod(
      b,
      id,
      V3(x + r * .86 * math.cos(a), y + r * .86 * math.sin(a), z + .075 * s),
      V3(x + r * math.cos(a), y + r * math.sin(a), z + h),
      .023 * s,
      _teal,
    );
  }
  for (var j = 0; j < 4; j++)
    for (var i = 0; i < 24; i++) {
      final a = i * math.pi / 12,
          q = (i + 1) * math.pi / 12,
          rr = r * (.86 + .14 * j / 3);
      _rod(
        b,
        id,
        V3(
          x + rr * math.cos(a),
          y + rr * math.sin(a),
          z + .08 * s + j * .145 * s,
        ),
        V3(
          x + rr * math.cos(q),
          y + rr * math.sin(q),
          z + .08 * s + j * .145 * s,
        ),
        .021 * s,
        _teal,
      );
    }
  if (full)
    for (var i = 0; i < 4; i++) {
      _oval(
        b,
        id,
        x + (-.23 + i * .15) * s,
        y + ((i % 2) * .20 - .10) * s,
        z + h,
        .22 * s,
        .24 * s,
        .12 * s,
        [_cream, _red, _blue, _violet][i],
      );
    }
}

void _laundryMachine(
  MeshBuilder b,
  String id,
  double x,
  double y, {
  bool dryer = false,
  bool open = false,
}) {
  b.box(x - .63, y - .45, .125, 1.26, .90, 1.48, _white, id: id);
  b.box(x - .57, y + .452, 1.31, 1.14, .035, .23, _steel, id: id);
  b.box(x - .51, y + .49, 1.39, .38, .025, .085, _ink, id: id);
  _rod(
    b,
    id,
    V3(x + .35, y + .49, 1.42),
    V3(x + .35, y + .55, 1.42),
    .10,
    _ink,
  );
  _rod(b, id, V3(x, y + .45, .79), V3(x, y + .50, .79), .43, _steel);
  _rod(
    b,
    id,
    V3(x, y + .505, .79),
    V3(x, y + .52, .79),
    .34,
    dryer ? _ink : _water,
  );
  if (open) {
    _rod(
      b,
      id,
      V3(x - .46, y + .50, .78),
      V3(x - .72, y + .80, .78),
      .035,
      _steel,
    );
    for (var i = 0; i < 32; i++) {
      final a = i * math.pi / 16, q = (i + 1) * math.pi / 16;
      _rod(
        b,
        id,
        V3(x - .78, y + .83 + .33 * math.cos(a), .79 + .33 * math.sin(a)),
        V3(x - .78, y + .83 + .33 * math.cos(q), .79 + .33 * math.sin(q)),
        .045,
        _steel,
      );
    }
  }
  if (dryer)
    for (var i = 0; i < 7; i++) {
      b.box(x - .36 + i * .11, y + .48, .30, .06, .022, .035, _ink, id: id);
    }
}

void _laundryIron(MeshBuilder b, String id, double x, double y, double z) {
  final p = [
    V3(x - .24, y - .32, z),
    V3(x + .24, y - .32, z),
    V3(x + .24, y + .14, z),
    V3(x, y + .42, z),
    V3(x - .24, y + .14, z),
  ];
  final q = p.map((v) => V3(v.x, v.y, z + .075)).toList();
  b.face(p.reversed.toList(), _steel, id: id);
  b.face(q, _steel, id: id);
  for (var i = 0; i < p.length; i++) {
    b.face(
      [p[i], p[(i + 1) % p.length], q[(i + 1) % p.length], q[i]],
      _steel,
      id: id,
    );
  }
  _oval(b, id, x, y - .04, z + .16, .21, .29, .13, _blue);
  for (var i = 0; i < 14; i++) {
    V3 at(int j) {
      final a = j * math.pi / 14;
      return V3(x, y + .23 * math.cos(a), z + .20 + .23 * math.sin(a));
    }

    _rod(b, id, at(i), at(i + 1), .055, _ink);
  }
  b.cylinder(x, y + .07, z + .28, .055, .025, _red, id: id, sides: 16);
}

void _laundryBoard(MeshBuilder b, String id) {
  for (final side in [-1.0, 1.0]) {
    _rod(
      b,
      id,
      V3(-.72 * side, -.21, .125),
      V3(.72 * side, .21, .92),
      .038,
      _steel,
    );
    _rod(
      b,
      id,
      V3(-.72 * side, .21, .125),
      V3(.72 * side, -.21, .92),
      .038,
      _steel,
    );
  }
  _oval(b, id, 0, 0, .96, 1.19, .39, .075, _blue);
}

void _laundryHanger(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double s = 1,
}) {
  for (final side in [-1.0, 1.0]) {
    _rod(
      b,
      id,
      V3(x, y, z + .45 * s),
      V3(x + side * .60 * s, y, z),
      .025 * s,
      _wood,
    );
  }
  _rod(b, id, V3(x - .60 * s, y, z), V3(x + .60 * s, y, z), .025 * s, _wood);
  _rod(b, id, V3(x, y, z + .45 * s), V3(x, y, z + .61 * s), .022 * s, _steel);
  for (var i = 0; i < 15; i++) {
    V3 p(int j) {
      final a = -math.pi / 2 + j * math.pi * 1.7 / 15;
      return V3(
        x + .14 * s * math.cos(a),
        y,
        z + .75 * s + .14 * s * math.sin(a),
      );
    }

    _rod(b, id, p(i), p(i + 1), .018 * s, _steel);
  }
}

void _laundryPin(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double s = 1,
}) {
  for (final side in [-1.0, 1.0]) {
    _rod(
      b,
      id,
      V3(x + side * .10 * s, y, z),
      V3(x + side * .035 * s, y, z + .59 * s),
      .063 * s,
      _wood,
    );
  }
  _rod(
    b,
    id,
    V3(x - .10 * s, y, z + .25 * s),
    V3(x + .10 * s, y, z + .25 * s),
    .05 * s,
    _steel,
  );
}

void _laundryLine(MeshBuilder b, String id) {
  for (final x in [-1.28, 1.28]) {
    b.cylinder(x, 0, .125, .065, 1.58, _steel, id: id, sides: 16);
    b.cylinder(x, 0, .125, .22, .08, _wood, id: id, sides: 20);
  }
  _rod(b, id, const V3(-1.28, 0, 1.70), const V3(1.28, 0, 1.70), .018, _ink);
}

void _hangingShirt(
  MeshBuilder b,
  String id,
  double x,
  double z,
  Color c, {
  double s = .58,
}) {
  final p = MeshBuilder();
  _laundryShirt(p, id, 0, 0, 0, c, s: s);
  for (final f in p.faces) {
    b.face(
      f.vertices.map((v) => V3(x + v.x, v.z, z + v.y)).toList(),
      f.color,
      id: id,
    );
  }
}

MeshBuilder _laundry(String id, double t) {
  final b = MeshBuilder(), wave = math.sin(math.pi * t);
  switch (id) {
    case 't054_01':
      _base(b, id);
      _laundryBasket(b, id, -.50, .06, .125, full: true);
      for (var i = 0; i < 3; i++) {
        _workCloth(b, id, .62, .10, .125 + i * .072, [_blue, _cream, _red][i]);
      }
      break;
    case 't054_02':
      _laundryBasket(b, id, 0, 0, .05, s: 1.25);
      break;
    case 't054_03':
      _laundryMachine(b, id, 0, 0);
      break;
    case 't054_04':
      _laundryMachine(b, id, 0, 0, dryer: true);
      break;
    case 't054_05':
      _marketPack(b, id, -.47, 0, .05, _violet, w: .66, h: .52, d: .34);
      for (var i = 0; i < 4; i++) {
        b.box(
          .12 + i * .035,
          -.31,
          .06 + i * .025,
          .62,
          .62,
          .012,
          _white,
          id: id,
        );
      }
      break;
    case 't054_06':
      _marketBottle(b, id, 0, 0, .05, _pinkLaundry, s: 1.35);
      break;
    case 't054_07':
      _marketPack(b, id, 0, 0, .05, _blue, w: .77, h: 1.20, d: .43);
      b.vessel(.56, .16, .05, .19, .20, _white, _cream, id: id, wall: .03);
      break;
    case 't054_08':
      _marketBottle(b, id, 0, 0, .05, _white, s: 1.52);
      b.box(-.19, .29, .45, .38, .026, .24, _red, id: id);
      break;
    case 't054_09':
      _base(b, id);
      _laundryLine(b, id);
      _hangingShirt(b, id, -.52, 1.27, _blue);
      _hangingShirt(b, id, .51, 1.27, _cream);
      break;
    case 't054_010':
      _laundryPin(b, id, 0, 0, .05, s: 1.8);
      break;
    case 't054_011':
      _laundryHanger(b, id, 0, 0, .05, s: 1.4);
      break;
    case 't054_012':
      b.cylinder(0, 0, .05, .25, 1.07, _blue, id: id, sides: 28);
      b.cylinder(
        0,
        0,
        1.12,
        .25,
        .14,
        _white,
        id: id,
        sides: 24,
        topRadius: .17,
      );
      b.box(-.10, -.10, 1.26, .20, .20, .15, _cream, id: id);
      b.box(-.19, .247, .42, .38, .025, .31, _white, id: id);
      break;
    case 't054_013':
      _laundryIron(b, id, 0, 0, .05);
      break;
    case 't054_014':
      _laundryBoard(b, id);
      break;
    case 't054_015':
      _laundryShirt(b, id, 0, 0, .12, _cream, stain: true, wrinkle: .55);
      break;
    case 't054_016':
      _laundryShirt(b, id, 0, 0, .12, _cream);
      break;
    case 't054_017':
      _laundryShirt(b, id, 0, 0, .12, _blue, wet: true, wrinkle: .4);
      break;
    case 't054_018':
      _laundryShirt(b, id, 0, 0, .12, _blue);
      break;
    case 't054_019':
      _laundryShirt(b, id, 0, 0, .14, _cream, wrinkle: 1.4, collar: true);
      for (var i = 0; i < 5; i++) {
        _rod(
          b,
          id,
          V3(-.26, -.30 + i * .14, .16),
          V3(.22, -.22 + i * .14, .22),
          .014,
          _steel,
        );
      }
      break;
    case 't054_020':
      _laundryShirt(b, id, 0, 0, .12, _cream, collar: true);
      break;
    case 't054_0A':
      _base(b, id);
      _laundryBasket(b, id, -.83, .10, .125, full: true, s: .83);
      _laundryBasket(b, id, .82, .10, .125, s: .83);
      final x = -.83 + 1.65 * t, z = .61 + .57 * wave;
      _laundryShirt(b, id, x, .10, z, _red, s: .44);
      _workHand(b, id, V3(x, .10, z + .08));
      break;
    case 't054_0B':
      _base(b, id);
      _laundryMachine(b, id, .38, -.20);
      b.box(-.15, .28, 1.40, .53, .38, .08, _cream, id: id);
      b.vessel(
        -.60 + .35 * t,
        .49,
        1.52 + .20 * wave,
        .17,
        .23,
        _blue,
        _white,
        id: id,
        wall: .035,
      );
      _workHand(b, id, V3(-.60 + .35 * t, .49, 1.70 + .20 * wave));
      for (var i = 0; i < 7; i++) {
        _oval(
          b,
          id,
          -.27,
          .46,
          1.48 + .22 * ((t + i / 7) % 1),
          .023,
          .023,
          .023,
          _white,
        );
      }
      break;
    case 't054_0C':
      _base(b, id);
      _laundryMachine(b, id, .53, -.28, open: true);
      _laundryBasket(b, id, -.83, .45, .125, full: true, s: .74);
      final x = -.83 + 1.36 * t,
          y = .45 - .09 * t,
          z = .60 + .46 * wave + .15 * t;
      _laundryShirt(b, id, x, y, z, _blue, s: .36, wrinkle: .7);
      _workHand(b, id, V3(x, y, z + .09));
      break;
    case 't054_0D':
      _base(b, id);
      _laundryMachine(b, id, .42, -.38, dryer: true, open: true);
      final y = .19 + .67 * t;
      b.box(-.13, y, 1.10, .55, .36, .055, _steel, id: id);
      for (var i = 0; i < 9; i++) {
        _rod(
          b,
          id,
          V3(-.10 + i * .055, y + .03, 1.16),
          V3(-.10 + i * .055, y + .33, 1.16),
          .010,
          _ink,
        );
      }
      _workDust(b, id, .02, y + .05, 1.18, ((1 - t) * 12).ceil());
      _workHand(b, id, V3(.16, y + .16, 1.27));
      break;
    case 't054_0E':
      _base(b, id);
      _laundryMachine(b, id, .55, -.28, dryer: true, open: true);
      _laundryBasket(b, id, -.83, .45, .125, s: .74);
      final x = .55 - 1.38 * t, z = .79 + .36 * wave - .25 * t;
      _laundryShirt(b, id, x, .45, z, _violet, s: .38, wrinkle: .6);
      _workHand(b, id, V3(x, .45, z + .09));
      break;
    case 't054_0F':
      _base(b, id);
      _table(b, id, 0, .15, w: 1.95);
      b.box(
        -.44,
        -.17,
        .95,
        .88 * (1 - .48 * t),
        .68 * (1 - .36 * t),
        .035 + .12 * t,
        _blue,
        id: id,
      );
      final z = .99 + .34 * wave;
      b.face(
        [
          const V3(-.44, .16, .99),
          V3(.44 - .42 * t, .16, z),
          V3(.44 - .42 * t, .46, z),
          const V3(-.44, .46, .99),
        ],
        _blue,
        id: id,
      );
      _workHand(b, id, V3(.38 - .38 * t, .45, z + .09));
      break;
    case 't054_0G':
      _base(b, id);
      _laundryBoard(b, id);
      _laundryShirt(
        b,
        id,
        0,
        0,
        1.045,
        _cream,
        s: .62,
        wrinkle: 1 - t,
        collar: true,
      );
      final x = -.61 + 1.22 * t;
      _laundryIron(b, id, x, -.05, 1.11);
      _workHand(b, id, V3(x, -.05, 1.51));
      break;
    case 't054_0H':
      _base(b, id);
      _laundryLine(b, id);
      final z = .63 + .64 * t;
      _hangingShirt(b, id, 0, z, _red, s: .60);
      _laundryPin(b, id, -.18, .03, z + .34, s: .34);
      _workHand(b, id, V3(-.18, .04, z + .49));
      break;
  }
  return b;
}

const _pinkLaundry = Color(0xffd69fb0);
String? laundryStudyNote(String id) => switch (id) {
  't054_06' || 't054_07' || 't054_08' || 't054_012' => 'Packaging is an illustrative example; use the actual product label and instructions.',
  't054_017' || 't054_018' => 'Wet and dry fabric may look similar; drops and shading are contextual cues.',
  't054_0B' => 'A vocabulary demonstration; follow the appliance and detergent label for actual use.',
  't054_0G' => 'An illustrative action, not a heat-setting or safety guide.',
  _ => null,
};
