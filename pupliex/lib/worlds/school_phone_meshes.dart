import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'mesh_world.dart';

/// Original contextual study dioramas. Visual grading remains independently
/// restricted; a facility or service can be semantically ambiguous.
const schoolMeshIds = <String>{
  't003_01',
  't003_02',
  't003_03',
  't003_04',
  't003_05',
  't003_07',
  't003_08',
  't003_09',
  't003_010',
  't003_011',
  't003_012',
  't003_013',
  't003_014',
  't003_016',
  't003_017',
  't003_018',
};
const phoneMeshIds = <String>{
  't006_01',
  't006_02',
  't006_03',
  't006_04',
  't006_05',
  't006_06',
  't006_07',
  't006_08',
  't006_09',
  't006_010',
  't006_011',
  't006_012',
  't006_013',
  't006_014',
  't006_015',
  't006_016',
};
const _wood = Color(0xffb68c60),
    _cream = Color(0xffeee2ce),
    _paper = Color(0xfffaf5e8),
    _blue = Color(0xff5388b9),
    _teal = Color(0xff40958c),
    _dark = Color(0xff344657),
    _steel = Color(0xffaabcc6),
    _green = Color(0xff568f61),
    _coral = Color(0xffd47560),
    _gold = Color(0xffe9bb54),
    _glass = Color(0xff9ed1db),
    _skin = Color(0xffb98260),
    _hair = Color(0xff4b3831),
    _white = Color(0xfff4f4ee),
    _violet = Color(0xff8069a8);

List<MeshFace> schoolPhoneFaces(String id) {
  if (!schoolMeshIds.contains(id) && !phoneMeshIds.contains(id)) {
    return const [];
  }
  return studyGeometryCache.putIfAbsent(
    id,
    () => List.unmodifiable(
      (schoolMeshIds.contains(id) ? _school(id) : _phone(id)).faces,
    ),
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

void _ball(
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
    for (var j = 0; j <= 8; j++)
      [
        for (var i = 0; i < sides; i++)
          V3(
            x +
                rx *
                    math.max(.02, math.sin(j * math.pi / 8)) *
                    math.cos(i * 2 * math.pi / sides),
            y +
                ry *
                    math.max(.02, math.sin(j * math.pi / 8)) *
                    math.sin(i * 2 * math.pi / sides),
            z + h * (1 - math.cos(j * math.pi / 8)) / 2,
          ),
      ],
  ];
  b.face(rings.first.reversed.toList(), c, id: id);
  b.face(rings.last, c, id: id);
  for (var j = 0; j < 8; j++) {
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

void _floor(
  MeshBuilder b,
  String id, {
  Color c = _cream,
  double w = 2.8,
  double d = 2.2,
}) {
  b.box(-w / 2, -d / 2, 0, w, d, .10, _dark, id: id);
  b.box(-w / 2, -d / 2, .10, w, d, .035, c, id: id);
}

void _wall(MeshBuilder b, String id) {
  b.box(-1.38, -1.08, .135, 2.76, .095, 1.5, _cream, id: id);
  b.box(-1.38, -.985, .135, .095, 2.02, 1.5, _cream, id: id);
}

void _table(
  MeshBuilder b,
  String id,
  double x,
  double y, {
  double w = .92,
  double d = .60,
  double h = .78,
}) {
  for (final dx in [.045, w - .10]) {
    for (final dy in [.045, d - .10]) {
      b.box(x + dx, y + dy, .135, .065, .065, h - .135, _dark, id: id);
    }
  }
  b.box(x, y, h, w, d, .08, _wood, id: id);
}

void _chair(MeshBuilder b, String id, double x, double y, {Color c = _teal}) {
  for (final dx in [.025, .31]) {
    for (final dy in [.025, .31]) {
      b.box(x + dx, y + dy, .135, .05, .05, .31, _steel, id: id);
    }
  }
  b.box(x, y, .445, .39, .39, .06, c, id: id);
  b.box(x, y, .505, .045, .055, .41, _steel, id: id);
  b.box(x + .345, y, .505, .045, .055, .41, _steel, id: id);
  b.box(x, y, .70, .39, .065, .25, c, id: id);
}

void _person(
  MeshBuilder b,
  String id,
  double x,
  double y, {
  Color shirt = _teal,
  bool seated = false,
  bool pointing = false,
  double scale = 1,
}) {
  final s = scale, z = .135;
  final hip = seated ? .56 : .78;
  for (final sign in [-1, 1]) {
    final xx = x + sign * .105 * s;
    if (seated) {
      _rod(
        b,
        id,
        V3(xx, y, z + hip * s),
        V3(xx, y + .28 * s, z + .40 * s),
        .072 * s,
        _dark,
      );
      _rod(
        b,
        id,
        V3(xx, y + .28 * s, z + .40 * s),
        V3(xx, y + .28 * s, z + .05 * s),
        .065 * s,
        _dark,
      );
    } else {
      _rod(
        b,
        id,
        V3(xx, y, z + .78 * s),
        V3(xx, y, z + .07 * s),
        .075 * s,
        _dark,
      );
    }
    b.box(
      xx - .08 * s,
      y + (seated ? .27 : 0) * s - .07 * s,
      z,
      .16 * s,
      .25 * s,
      .085 * s,
      _hair,
      id: id,
    );
  }
  b.box(
    x - .20 * s,
    y - .13 * s,
    z + hip * s,
    .40 * s,
    .26 * s,
    .45 * s,
    shirt,
    id: id,
  );
  _ball(b, id, x, y, z + (hip + .48) * s, .17 * s, .15 * s, .34 * s, _skin);
  _ball(
    b,
    id,
    x,
    y - .015 * s,
    z + (hip + .72) * s,
    .18 * s,
    .15 * s,
    .14 * s,
    _hair,
  );
  for (final sign in [-1, 1]) {
    final a = V3(x + sign * .20 * s, y, z + (hip + .36) * s);
    final end = V3(
      x + sign * (pointing && sign == 1 ? .52 : .27) * s,
      y + .13 * s,
      z + (hip + (pointing && sign == 1 ? .55 : .03)) * s,
    );
    _rod(b, id, a, end, .055 * s, shirt);
    _ball(
      b,
      id,
      end.x,
      end.y,
      end.z - .04 * s,
      .065 * s,
      .065 * s,
      .12 * s,
      _skin,
    );
  }
}

void _book(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double w = .5,
  double d = .38,
  Color c = _blue,
}) {
  b.box(x, y, z, w, d, .035, c, id: id);
  b.box(x + .025, y + .018, z + .035, w - .035, d - .036, .09, _paper, id: id);
  b.box(x, y, z + .125, w, d, .033, c, id: id);
  b.box(x, y, z + .035, .035, d, .09, c, id: id);
}

void _computer(MeshBuilder b, String id, double x, double y, double z) {
  b.box(x, y, z, .46, .35, .045, _steel, id: id);
  b.box(x + .20, y + .10, z + .045, .06, .07, .23, _dark, id: id);
  b.box(x - .045, y, z + .25, .56, .09, .39, _dark, id: id);
  b.box(x - .01, y + .095, z + .285, .49, .018, .32, _glass, id: id);
  b.box(x - .02, y + .35, z, .55, .26, .045, _dark, id: id);
  for (var j = 0; j < 3; j++) {
    for (var i = 0; i < 8; i++) {
      b.box(
        x + .015 + i * .060,
        y + .37 + j * .065,
        z + .045,
        .044,
        .045,
        .012,
        _steel,
        id: id,
      );
    }
  }
}

void _board(MeshBuilder b, String id) {
  b.box(-.91, -.95, .82, 1.82, .085, .88, _wood, id: id);
  b.box(-.84, -.86, .89, 1.68, .025, .74, _green, id: id);
  for (var i = 0; i < 3; i++) {
    b.box(
      -.65,
      -.83,
      1.41 - i * .16,
      .73 - i * .13,
      .012,
      .025,
      _paper,
      id: id,
    );
  }
}

void _office(MeshBuilder b, String id, {int role = 0}) {
  _floor(b, id);
  _wall(b, id);
  _table(b, id, -.46, -.25, w: 1.15, d: .62);
  _chair(b, id, -.18, -.70);
  _computer(b, id, .14, -.16, .86);
  _book(b, id, -.37, .11, .86, c: _coral);
  b.box(-1.17, -.93, .135, .40, .34, 1.10, _blue, id: id);
  for (var i = 0; i < 3; i++) {
    b.box(-1.13, -.585, .24 + i * .29, .32, .035, .22, _steel, id: id);
  }
  if (role == 1) {
    _person(b, id, -.12, -.58, shirt: _blue, seated: true);
    b.box(-.70, -.84, 1.04, .45, .035, .48, _gold, id: id);
    b.box(-.63, -.80, 1.11, .31, .015, .34, _paper, id: id);
  } else if (role == 2) {
    _person(b, id, -.12, -.58, shirt: _violet, seated: true);
    _chair(b, id, -.25, .58, c: _gold);
    _person(b, id, -.05, .73, shirt: _teal, seated: true, scale: .72);
  } else if (role == 3) {
    _person(b, id, -.12, -.58, shirt: _teal, seated: true);
    for (var i = 0; i < 3; i++) {
      _book(b, id, -.40, .22, .86 + i * .10, w: .30, d: .25, c: _gold);
    }
  }
}

void _bleachers(MeshBuilder b, String id) {
  for (var i = 0; i < 4; i++) {
    final z = .18 + i * .25, y = .66 - i * .39;
    b.box(-1.20, y, .135, 2.40, .36, z - .135 + .04, _steel, id: id);
    b.box(-1.20, y, z + .04, 2.40, .36, .08, _wood, id: id);
  }
}

MeshBuilder _school(String id) {
  final b = MeshBuilder(), n = int.parse(id.split('_').last);
  switch (n) {
    case 1:
      _floor(b, id);
      _wall(b, id);
      _board(b, id);
      for (final x in [-.94, .27]) {
        for (final y in [-.24, .53]) {
          _table(b, id, x, y, w: .61, d: .35, h: .56);
          _chair(b, id, x + .10, y + .36);
          _book(b, id, x + .06, y + .04, .64, w: .29, d: .24, c: _coral);
        }
      }
      break;
    case 2:
      _floor(b, id);
      _wall(b, id);
      _board(b, id);
      _person(b, id, -.35, .05, shirt: _blue, pointing: true);
      _table(b, id, .42, .25, w: .70, d: .50);
      _book(b, id, .48, .30, .86);
      break;
    case 3:
      _floor(b, id);
      _wall(b, id);
      b.box(-1.25, -1, .135, 2.5, .65, .25, _wood, id: id);
      for (final x in [-1.24, 1.02]) {
        b.box(x, -.96, .39, .22, .16, 1.28, _coral, id: id);
      }
      b.box(-.96, -.91, .40, 1.92, .10, 1.10, _dark, id: id);
      for (final x in [-.98, -.30, .38]) {
        for (final y in [-.13, .57]) {
          _chair(b, id, x, y, c: _coral);
        }
      }
      break;
    case 4:
      _floor(b, id);
      _wall(b, id);
      b.box(-1.23, -.92, .135, 2.46, .46, .78, _steel, id: id);
      for (var i = 0; i < 4; i++) {
        b.vessel(
          -.88 + i * .57,
          -.69,
          .915,
          .20,
          .075,
          _white,
          _green,
          id: id,
          wall: .027,
          sides: 16,
        );
      }
      _table(b, id, -1.03, .23, w: 1.8, d: .52, h: .65);
      for (final x in [-.85, -.12, .61]) {
        _chair(b, id, x, .77, c: _gold);
        b.vessel(
          x + .18,
          .48,
          .73,
          .13,
          .045,
          _white,
          _coral,
          id: id,
          wall: .02,
          sides: 12,
        );
      }
      break;
    case 5:
      _floor(b, id, w: 2.7, d: 1.8);
      _table(b, id, -1.06, -.35, w: 2.12, d: .70, h: .79);
      for (final y in [-.72, .48]) {
        b.box(-1.09, y, .51, 2.18, .27, .085, _wood, id: id);
        for (final x in [-.94, .83]) {
          b.box(x, y + .08, .135, .10, .10, .375, _steel, id: id);
        }
      }
      break;
    case 7:
      _floor(b, id, w: 2.6, d: 1.3);
      for (var i = 0; i < 4; i++) {
        final x = -1.15 + i * .58;
        b.box(x, -.35, .135, .54, .58, 1.82, _steel, id: id);
        b.box(
          x + .035,
          .235,
          .21,
          .47,
          .055,
          1.67,
          i.isEven ? _teal : _blue,
          id: id,
        );
        for (var j = 0; j < 4; j++) {
          b.box(x + .12, .295, 1.52 + j * .06, .28, .012, .025, _dark, id: id);
        }
        b.box(x + .40, .29, .99, .045, .08, .13, _gold, id: id);
      }
      break;
    case 8:
      _floor(b, id, c: _steel);
      _wall(b, id);
      for (final x in [-.85, .65]) {
        b.box(x - .31, -.90, .135, .62, .28, .65, _white, id: id);
        b.vessel(x, -.46, .37, .33, .21, _white, _glass, id: id, wall: .075);
        b.box(x - .18, -.53, .135, .36, .31, .26, _white, id: id);
      }
      b.box(-.12, -.96, .135, .10, 1.12, 1.30, _teal, id: id);
      b.vessel(.79, .65, .74, .30, .17, _white, _glass, id: id, wall: .055);
      b.cylinder(.79, .65, .135, .11, .61, _steel, id: id);
      break;
    case 9:
      _floor(b, id, c: _wood);
      b.box(-.09, -1.05, .135, .045, .11, 1.95, _steel, id: id);
      b.box(-.48, -.95, 1.57, .84, .08, .53, _white, id: id);
      b.vessel(
        -.06,
        -.72,
        1.52,
        .22,
        .045,
        _coral,
        _white,
        id: id,
        wall: .035,
        sides: 16,
      );
      for (final x in [-1.13, 1.10]) {
        b.box(x, -.85, .135, .025, 1.70, .014, _white, id: id);
      }
      b.box(-1.13, 0, .135, 2.26, .025, .014, _white, id: id);
      _ball(b, id, .68, .38, .15, .21, .21, .42, _coral);
      break;
    case 10:
      _floor(b, id);
      _bleachers(b, id);
      break;
    case 11:
      _floor(b, id, c: _green, w: 3.1, d: 2.0);
      // Nested oval running lanes surrounding the field.
      for (var lane = 0; lane < 3; lane++) {
        final rx = 1.38 - lane * .13, ry = .83 - lane * .13;
        for (var i = 0; i < 40; i++) {
          V3 p(int k) {
            final a = k * 2 * math.pi / 40;
            return V3(rx * math.cos(a), ry * math.sin(a), .15);
          }

          _rod(b, id, p(i), p(i + 1), .055, _coral, sides: 6);
        }
      }
      for (var lane = 0; lane < 4; lane++) {
        final rx = 1.445 - lane * .13, ry = .895 - lane * .13;
        for (var i = 0; i < 40; i++) {
          V3 p(int k) {
            final a = k * 2 * math.pi / 40;
            return V3(rx * math.cos(a), ry * math.sin(a), .191);
          }

          _rod(b, id, p(i), p(i + 1), .009, _white, sides: 6);
        }
      }
      break;
    case 12:
      _floor(b, id, c: _green, w: 3.1, d: 2.0);
      for (final y in [-.85, .82, 0.0]) {
        b.box(-1.40, y, .137, 2.8, .028, .012, _white, id: id);
      }
      for (final x in [-1.40, 1.37]) {
        b.box(x, -.85, .137, .028, 1.70, .012, _white, id: id);
        for (final y in [-.36, .36]) {
          b.box(x, y, .15, .035, .035, .46, _white, id: id);
        }
        b.box(x, -.36, .61, .035, .75, .035, _white, id: id);
      }
      _ball(b, id, .2, .15, .15, .12, .12, .24, _white);
      break;
    case 13:
      _office(b, id);
      break;
    case 14:
      _office(b, id, role: 1);
      break;
    case 16:
      _office(b, id, role: 2);
      break;
    case 17:
      _floor(b, id);
      _wall(b, id);
      b.box(-1.20, .12, .135, 2.40, .48, .88, _wood, id: id);
      b.box(-1.24, .08, 1.015, 2.48, .56, .085, _cream, id: id);
      _computer(b, id, -.70, .15, 1.10);
      _computer(b, id, .47, .15, 1.10);
      _chair(b, id, -.56, -.52);
      _chair(b, id, .62, -.52);
      b.box(-1.15, -.88, .135, .55, .40, 1.23, _blue, id: id);
      break;
    case 18:
      _office(b, id, role: 3);
      break;
  }
  return b;
}

void _handset(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double s = 1,
  Color c = _dark,
}) {
  b.box(
    x - .14 * s,
    y - .48 * s,
    z + .13 * s,
    .28 * s,
    .96 * s,
    .15 * s,
    c,
    id: id,
  );
  for (final dy in [-.47, .47]) {
    b.box(
      x - .25 * s,
      y + (dy - .19) * s,
      z,
      .50 * s,
      .38 * s,
      .28 * s,
      c,
      id: id,
    );
    for (var i = 0; i < 3; i++) {
      b.cylinder(
        x + (i - 1) * .10 * s,
        y + dy * s,
        z + .28 * s,
        .021 * s,
        .01 * s,
        _steel,
        id: id,
        sides: 8,
      );
    }
  }
}

void _keypad(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double s = 1,
}) {
  for (var j = 0; j < 4; j++) {
    for (var i = 0; i < 3; i++) {
      b.box(
        x + i * .14 * s,
        y + j * .115 * s,
        z,
        .105 * s,
        .086 * s,
        .035 * s,
        _steel,
        id: id,
      );
    }
  }
}

void _coil(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double length = 1.3,
  double radius = .10,
}) {
  for (var i = 0; i < 72; i++) {
    V3 p(int k) {
      final t = k / 72, a = t * math.pi * 14;
      return V3(
        x + t * length,
        y + radius * math.cos(a),
        z + radius * math.sin(a),
      );
    }

    _rod(b, id, p(i), p(i + 1), .024, _dark, sides: 6);
  }
}

void _deskPhone(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double s = 1,
}) {
  b.box(
    x - .61 * s,
    y - .64 * s,
    z,
    1.22 * s,
    1.28 * s,
    .20 * s,
    _teal,
    id: id,
  );
  b.box(
    x - .57 * s,
    y - .60 * s,
    z + .20 * s,
    1.14 * s,
    1.2 * s,
    .045 * s,
    _dark,
    id: id,
  );
  _handset(b, id, x - .31 * s, y, z + .245 * s, s: .80 * s, c: _cream);
  _keypad(b, id, x + .03 * s, y - .34 * s, z + .245 * s, s: .90 * s);
  b.box(
    x + .02 * s,
    y + .21 * s,
    z + .245 * s,
    .45 * s,
    .18 * s,
    .025 * s,
    _glass,
    id: id,
  );
}

void _mobile(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double s = 1,
  bool cordless = false,
}) {
  b.box(x - .30 * s, y - .61 * s, z, .60 * s, 1.22 * s, .12 * s, _dark, id: id);
  b.box(
    x - .25 * s,
    y + .06 * s,
    z + .12 * s,
    .50 * s,
    .44 * s,
    .018 * s,
    _glass,
    id: id,
  );
  _keypad(b, id, x - .19 * s, y - .49 * s, z + .12 * s, s: .90 * s);
  if (cordless) {
    _rod(
      b,
      id,
      V3(x + .23 * s, y + .59 * s, z + .06 * s),
      V3(x + .23 * s, y + .91 * s, z + .06 * s),
      .045 * s,
      _steel,
    );
  } else {
    b.box(
      x - .16 * s,
      y + .54 * s,
      z + .12 * s,
      .32 * s,
      .045 * s,
      .015 * s,
      _steel,
      id: id,
    );
  }
}

void _home(MeshBuilder b, String id, double x, double y, {Color c = _cream}) {
  b.box(x - .27, y - .24, .15, .54, .48, .48, c, id: id);
  b.box(x - .075, y + .24, .15, .15, .025, .27, _teal, id: id);
  final a = V3(x - .32, y - .28, .63),
      d = V3(x + .32, y - .28, .63),
      e = V3(x - .32, y + .28, .63),
      f = V3(x + .32, y + .28, .63),
      p = V3(x, y - .28, .91),
      q = V3(x, y + .28, .91);
  b.face([a, p, q, e], _coral, id: id);
  b.face([d, f, q, p], _coral, id: id);
  b.face([a, d, p], _cream, id: id);
  b.face([e, q, f], _cream, id: id);
}

void _link(
  MeshBuilder b,
  String id,
  double x1,
  double x2, {
  double y = 0,
  double h = .58,
}) {
  for (var i = 0; i < 16; i++) {
    V3 p(int k) {
      final t = k / 16;
      return V3(x1 + (x2 - x1) * t, y, .20 + h * math.sin(t * math.pi));
    }

    if (i.isEven) {
      _rod(b, id, p(i), p(i + 1), .028, _gold);
    }
  }
}

void _digits(
  MeshBuilder b,
  String id,
  String digits,
  double x,
  double y,
  double z,
) {
  const segments = <String, List<int>>{
    '0': [0, 1, 2, 3, 4, 5],
    '1': [1, 2],
    '2': [0, 1, 6, 4, 3],
    '3': [0, 1, 6, 2, 3],
    '4': [5, 6, 1, 2],
    '5': [0, 5, 6, 2, 3],
    '6': [0, 5, 6, 4, 2, 3],
    '7': [0, 1, 2],
    '8': [0, 1, 2, 3, 4, 5, 6],
    '9': [0, 1, 2, 3, 5, 6],
  };
  const shapes = [
    (.035, .34, .17, .03),
    (.19, .19, .03, .15),
    (.19, .035, .03, .15),
    (.035, .005, .17, .03),
    (.005, .035, .03, .15),
    (.005, .19, .03, .15),
    (.035, .175, .17, .03),
  ];
  for (var i = 0; i < digits.length; i++) {
    for (final segment in segments[digits[i]] ?? const <int>[]) {
      final p = shapes[segment];
      b.box(x + i * .29 + p.$1, y + p.$2, z, p.$3, p.$4, .012, _white, id: id);
    }
  }
}

MeshBuilder _phone(String id) {
  final b = MeshBuilder(), n = int.parse(id.split('_').last);
  switch (n) {
    case 1:
      _deskPhone(b, id, 0, 0, .06);
      _coil(b, id, -.72, -.38, .17, length: .78);
      break;
    case 2:
      _handset(b, id, 0, 0, .08, s: 1.3, c: _teal);
      break;
    case 3:
      _coil(b, id, -.92, 0, .20, length: 1.84, radius: .16);
      b.box(-1.15, -.08, .12, .23, .16, .15, _steel, id: id);
      b.box(.92, -.08, .12, .23, .16, .15, _steel, id: id);
      break;
    case 4:
      _floor(b, id, c: _green, w: 2.7, d: 1.65);
      _home(b, id, -.70, -.08);
      _home(b, id, .65, -.08, c: _blue);
      b.box(-1.28, .45, .135, 2.56, .32, .035, _steel, id: id);
      _link(b, id, -.70, .65, y: .22, h: .96);
      _mobile(b, id, -.65, .59, .18, s: .32);
      _mobile(b, id, .65, .59, .18, s: .32);
      break;
    case 5:
      _floor(b, id, c: _green, w: 3.1, d: 1.80);
      _home(b, id, -1.02, -.1);
      _home(b, id, 1.02, -.1, c: _blue);
      for (var i = 0; i < 4; i++) {
        b.cylinder(
          -.48 + i * .29,
          0,
          .15,
          .25,
          .28 + (i % 2) * .24,
          _green,
          id: id,
          sides: 10,
          topRadius: .06,
        );
      }
      _link(b, id, -1.03, 1.03, y: .39, h: 1.18);
      _mobile(b, id, -1.03, .61, .17, s: .31);
      _mobile(b, id, 1.03, .61, .17, s: .31);
      break;
    case 6:
      _ball(b, id, 0, 0, .14, .62, .62, 1.24, _blue);
      for (final p in [
        (-.29, -.36, .71),
        (.24, .27, .99),
        (-.14, .45, .46),
        (.43, -.12, .57),
      ]) {
        _ball(b, id, p.$1, p.$2, p.$3, .24, .15, .24, _green);
      }
      _mobile(b, id, -.92, .27, .12, s: .64);
      _mobile(b, id, .92, -.25, .12, s: .64);
      _link(b, id, -.92, .92, y: .48, h: 1.58);
      break;
    case 7:
      _floor(b, id);
      _table(b, id, -.48, -.11, w: 1.24, d: .62);
      _chair(b, id, -.18, -.57);
      _person(b, id, -.06, -.39, shirt: _blue, seated: true);
      _computer(b, id, .16, -.04, .86);
      // Headset and boom mic, worn by the operator.
      for (var i = 0; i < 12; i++) {
        V3 p(int k) {
          final a = k * math.pi / 12;
          return V3(-.06 + .19 * math.cos(a), -.39, 1.54 + .19 * math.sin(a));
        }

        _rod(b, id, p(i), p(i + 1), .023, _dark);
      }
      b.box(.09, -.46, 1.42, .11, .15, .16, _dark, id: id);
      _rod(
        b,
        id,
        const V3(.14, -.32, 1.46),
        const V3(.03, -.13, 1.39),
        .022,
        _dark,
      );
      break;
    case 8:
      _deskPhone(b, id, -.50, -.06, .12, s: .86);
      _book(b, id, .30, -.48, .12, w: .75, d: .91, c: _gold);
      b.box(.36, -.38, .28, .62, .48, .025, _dark, id: id);
      _digits(b, id, '411', .38, -.32, .305);
      break;
    case 9:
      _deskPhone(b, id, -.52, -.06, .12, s: .86);
      b.box(.23, -.43, .12, .94, .75, .13, _coral, id: id);
      _digits(b, id, '911', .28, -.30, .25);
      b.cylinder(
        .70,
        .52,
        .12,
        .19,
        .29,
        _coral,
        id: id,
        sides: 20,
        topRadius: .13,
      );
      b.cylinder(.70, .52, .12, .24, .07, _dark, id: id);
      break;
    case 10:
      b.box(-.82, -.48, .05, 1.64, .96, .075, _teal, id: id);
      b.box(-.76, -.41, .125, 1.52, .24, .012, _blue, id: id);
      b.box(-.64, -.04, .125, .38, .28, .015, _gold, id: id);
      _handset(b, id, .38, .08, .125, s: .36, c: _cream);
      break;
    case 11:
      _floor(b, id, c: _steel, w: 1.7, d: 1.4);
      b.box(-.52, -.48, .135, 1.04, .14, 2.12, _blue, id: id);
      b.box(-.52, -.34, .135, .12, .88, 2.12, _blue, id: id);
      b.box(.40, -.34, .135, .12, .88, 2.12, _blue, id: id);
      b.box(-.52, -.48, 2.255, 1.04, 1.02, .11, _cream, id: id);
      b.box(-.35, -.27, .79, .70, .25, 1.01, _steel, id: id);
      _keypad(b, id, -.12, .015, 1.82, s: .66);
      _rod(
        b,
        id,
        const V3(-.28, .02, .92),
        const V3(-.28, .02, 1.55),
        .09,
        _dark,
      );
      b.box(.12, -.008, 1.10, .12, .04, .12, _gold, id: id);
      break;
    case 12:
      b.box(-.44, -.74, .04, .88, 1.48, .18, _teal, id: id);
      _mobile(b, id, 0, -.04, .22, s: 1.0, cordless: true);
      break;
    case 13:
      _mobile(b, id, 0, 0, .06, s: 1.15);
      break;
    case 14:
      b.box(-.90, -.57, .06, 1.80, 1.14, .27, _dark, id: id);
      b.box(-.77, .16, .33, 1.54, .32, .045, _glass, id: id);
      for (var i = 0; i < 4; i++) {
        b.cylinder(
          -.66 + i * .40,
          -.29,
          .33,
          .13,
          .055,
          i == 0 ? _coral : _steel,
          id: id,
          sides: 16,
        );
      }
      for (var j = 0; j < 4; j++) {
        for (var i = 0; i < 7; i++) {
          b.cylinder(
            -.75 + i * .083,
            -.08 + j * .060,
            .375,
            .018,
            .006,
            _dark,
            id: id,
            sides: 8,
          );
        }
      }
      break;
    case 15:
      _book(b, id, -.88, -.57, .06, w: 1.76, d: 1.14, c: _gold);
      b.box(-.73, -.44, .219, 1.46, .87, .012, _cream, id: id);
      for (var i = 0; i < 10; i++) {
        for (final x in [-.61, .13]) {
          b.box(x, -.35 + i * .075, .231, .46, .022, .008, _dark, id: id);
        }
      }
      _handset(b, id, .61, .02, .24, s: .38, c: _teal);
      break;
    case 16:
      b.box(-.69, -.41, .07, 1.38, .82, .25, _dark, id: id);
      b.box(-.54, .06, .32, 1.08, .25, .025, _glass, id: id);
      for (var i = 0; i < 3; i++) {
        b.box(-.45 + i * .36, -.27, .32, .24, .16, .06, _steel, id: id);
      }
      b.box(-.40, -.25, .02, .80, .50, .05, _steel, id: id);
      break;
  }
  return b;
}
