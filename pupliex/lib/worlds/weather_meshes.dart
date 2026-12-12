import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'mesh_world.dart';

/// Original weather vignettes. The truncated source entry t007_04 ("Id")
/// remains deliberately unmapped until its intended meaning is confirmed.
const weatherMeshIds = <String>{
  't007_01',
  't007_02',
  't007_03',
  't007_05',
  't007_06',
  't007_07',
  't007_08',
  't007_09',
  't007_010',
  't007_011',
  't007_012',
  't007_013',
  't007_014',
  't007_015',
  't007_016',
  't007_017',
  't007_018',
  't007_019',
  't007_020',
  't007_021',
};
const _sky = Color(0xff7dc4e8),
    _water = Color(0xff439ac8),
    _ice = Color(0xffaedbef),
    _white = Color(0xfff5f7fa),
    _cloud = Color(0xffaabac9),
    _storm = Color(0xff596779),
    _sun = Color(0xfff8c441),
    _hot = Color(0xffe56a45),
    _grass = Color(0xff71a367),
    _earth = Color(0xffb5946d),
    _dark = Color(0xff34495c),
    _fog = Color(0xffc6d1d6),
    _dust = Color(0xffb9a07d),
    _green = Color(0xff4b8668);

List<MeshFace> weatherMeshFaces(String id) => weatherMeshIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_build(id).faces),
      )
    : const [];

void _ball(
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
  const sides = 12, steps = 8;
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
            z + rz * (1 - math.cos(j * math.pi / steps)) / 2,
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

void _rod(
  MeshBuilder b,
  String id,
  V3 a,
  V3 z,
  double radius,
  Color c, {
  int sides = 8,
}) {
  final axis = (z - a).normal,
      u = axis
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

void _ground(MeshBuilder b, String id, Color c) {
  b.box(-1.15, -.85, 0, 2.30, 1.70, .12, _earth, id: id);
  b.box(-1.15, -.85, .12, 2.30, 1.70, .055, c, id: id);
}

void _sunDisk(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double radius = .36,
}) {
  _ball(b, id, x, y, z - radius, radius, radius, 2 * radius, _sun);
  for (var i = 0; i < 12; i++) {
    final a = i * math.pi / 6;
    _rod(
      b,
      id,
      V3(x + radius * 1.20 * math.cos(a), y, z + radius * 1.20 * math.sin(a)),
      V3(x + radius * 1.65 * math.cos(a), y, z + radius * 1.65 * math.sin(a)),
      .037,
      _sun,
    );
  }
}

void _cloudBank(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  Color c, {
  double scale = 1,
}) {
  for (final p in [
    (0.0, 0.0, .38, .36, .50),
    (-.40, .0, .37, .31, .42),
    (.40, .08, .39, .30, .45),
    (.05, .15, .40, .36, .65),
  ]) {
    _ball(
      b,
      id,
      x + p.$1 * scale,
      y + p.$2 * scale,
      z,
      p.$3 * scale,
      p.$4 * scale,
      p.$5 * scale,
      c,
    );
  }
}

void _tree(
  MeshBuilder b,
  String id,
  double x,
  double y, {
  double lean = 0,
  Color leaves = _green,
}) {
  _rod(b, id, V3(x, y, .17), V3(x + lean, y, .86), .065, _earth);
  _ball(b, id, x + lean, y, .65, .35, .30, .78, leaves);
}

void _thermometer(MeshBuilder b, String id, double fraction, Color c) {
  b.box(-.24, -.12, .10, .48, .24, 1.82, _white, id: id);
  b.box(-.07, .125, .39, .14, .04, 1.39, _dark, id: id);
  b.box(-.045, .17, .39, .09, .04, 1.35 * fraction, c, id: id);
  _ball(b, id, 0, .20, .14, .17, .13, .36, c);
  for (var i = 0; i < 8; i++) {
    b.box(
      .08,
      .125,
      .43 + i * .18,
      i.isEven ? .12 : .07,
      .04,
      .023,
      _dark,
      id: id,
    );
  }
}

void _rain(
  MeshBuilder b,
  String id, {
  bool snow = false,
  bool hail = false,
  bool windy = false,
}) {
  for (var i = 0; i < 15; i++) {
    final x = -.85 + (i % 5) * .40,
        y = -.40 + (i ~/ 5) * .36,
        z = .30 + (i % 3) * .31;
    if (snow) {
      for (var j = 0; j < 3; j++) {
        final a = j * math.pi / 3;
        _rod(
          b,
          id,
          V3(x - .07 * math.cos(a), y, z - .07 * math.sin(a)),
          V3(x + .07 * math.cos(a), y, z + .07 * math.sin(a)),
          .013,
          _white,
        );
      }
    } else if (hail) {
      _ball(b, id, x, y, z, .09, .09, .17, _ice);
    } else {
      _rod(
        b,
        id,
        V3(x, y, z),
        V3(x + (windy ? .15 : .04), y, z + .24),
        .024,
        _water,
      );
    }
  }
}

void _bolt(MeshBuilder b, String id, double x, double y, double z) {
  final p = [
    V3(x - .12, y, z),
    V3(x + .15, y, z),
    V3(x - .025, y, z - .43),
    V3(x + .22, y, z - .43),
    V3(x - .23, y, z - 1.03),
    V3(x - .07, y, z - .56),
    V3(x - .29, y, z - .56),
  ];
  // Two triangles for each kink, rather than a nonconvex face.
  final tris = [
    [0, 1, 2],
    [0, 2, 6],
    [6, 2, 5],
    [2, 3, 5],
    [5, 3, 4],
  ];
  for (final t in tris) {
    final q = t.map((i) => p[i]).toList();
    b.face(q, _sun, id: id);
    b.face(q.reversed.toList(), _sun, id: id);
  }
}

void _wind(MeshBuilder b, String id, double z, Color c, {double shift = 0}) {
  for (var j = 0; j < 3; j++) {
    for (var i = 0; i < 12; i++) {
      V3 p(int k) => V3(
        -1.08 + k * .17,
        -.40 + j * .35 + shift,
        z + j * .23 + .065 * math.sin(k * .6),
      );
      _rod(b, id, p(i), p(i + 1), .024, c);
    }
  }
}

MeshBuilder _build(String id) {
  final b = MeshBuilder(), n = int.parse(id.split('_').last);
  switch (n) {
    case 1:
      _thermometer(b, id, .94, _hot);
      _sunDisk(b, id, .79, -.25, 1.63, radius: .32);
      break;
    case 2:
      _thermometer(b, id, .66, _hot);
      _sunDisk(b, id, .78, -.25, 1.47, radius: .24);
      _cloudBank(b, id, .74, .2, .63, _white, scale: .52);
      break;
    case 3:
      _thermometer(b, id, .32, _water);
      _cloudBank(b, id, .75, .03, 1.10, _cloud, scale: .56);
      _wind(b, id, .38, _sky, shift: .35);
      break;
    case 5:
      _thermometer(b, id, .06, _water);
      for (var i = 0; i < 3; i++) {
        b.box(.38 + i * .28, -.33, .05, .25, .30, .25, _ice, id: id);
      }
      _cloudBank(b, id, .67, .10, 1.06, _white, scale: .52);
      break;
    case 6:
      _ground(b, id, _grass);
      _sunDisk(b, id, 0, -.24, 1.70, radius: .49);
      _tree(b, id, -.75, .44);
      _tree(b, id, .78, .50);
      break;
    case 7:
      _ground(b, id, _grass);
      _cloudBank(b, id, -.45, .02, 1.12, _cloud, scale: .84);
      _cloudBank(b, id, .50, .10, 1.49, _white, scale: .82);
      break;
    case 8:
      _ground(b, id, _grass);
      _cloudBank(b, id, 0, 0, 1.52, _storm);
      _rain(b, id);
      _ball(b, id, .22, .25, .18, .65, .37, .045, _water);
      break;
    case 9:
      _ground(b, id, _white);
      _cloudBank(b, id, 0, 0, 1.48, _cloud);
      _rain(b, id, snow: true);
      _tree(b, id, -.80, .48, leaves: _white);
      break;
    case 10:
      _ground(b, id, _grass);
      _tree(b, id, -.45, .42, lean: .65);
      _wind(b, id, .58, _sky);
      for (var i = 0; i < 5; i++) {
        _ball(
          b,
          id,
          -.82 + i * .36,
          -.36,
          .32 + (i % 3) * .14,
          .09,
          .05,
          .035,
          _green,
        );
      }
      break;
    case 11:
      _ground(b, id, _grass);
      _tree(b, id, -.70, .50);
      _tree(b, id, .70, .49);
      for (var i = 0; i < 5; i++) {
        b.box(
          -1.02,
          -.62 + i * .27,
          .27 + i * .10,
          2.04,
          .15,
          .11,
          _fog,
          id: id,
        );
      }
      break;
    case 12:
      _ground(b, id, _grass);
      _sunDisk(b, id, -.58, .02, 1.63, radius: .31);
      _ball(b, id, .42, .21, .23, .52, .39, .11, _water);
      for (var i = 0; i < 7; i++) {
        final x = .12 + (i % 3) * .24, z = .43 + i * .14;
        _rod(b, id, V3(x, -.23, z), V3(x + .07, -.23, z + .18), .027, _sky);
      }
      break;
    case 13:
      _ground(b, id, _ice);
      b.box(-.65, -.82, .18, 1.30, 1.63, .045, _water, id: id);
      for (var i = 0; i < 5; i++) {
        b.box(
          -.52 + (i % 2) * .52,
          -.55 + (i ~/ 2) * .41,
          .23,
          .42,
          .32,
          .07,
          _ice,
          id: id,
        );
      }
      break;
    case 14:
      _ground(b, id, _earth);
      for (var i = 0; i < 5; i++) {
        final x = -.90 + i * .42, h = .36 + (i % 3) * .27;
        b.box(x, -.32, .18, .30, .58, h, _dark, id: id);
      }
      for (var i = 0; i < 4; i++) {
        _cloudBank(
          b,
          id,
          -.47 + (i % 2) * .92,
          -.05,
          .79 + i * .17,
          _fog,
          scale: .67,
        );
      }
      break;
    case 15:
      _ground(b, id, _earth);
      _sunDisk(b, id, -.42, 0, 1.72, radius: .44);
      for (var i = 0; i < 3; i++) {
        for (var j = 0; j < 14; j++) {
          V3 p(int k) =>
              V3(.18 + i * .34 + .05 * math.sin(k * .9), -.42, .30 + k * .085);
          _rod(b, id, p(j), p(j + 1), .028, _hot);
        }
      }
      break;
    case 16:
      _ground(b, id, _grass);
      _cloudBank(b, id, 0, 0, 1.55, _storm);
      _rain(b, id, windy: true);
      _bolt(b, id, .26, -.46, 1.51);
      break;
    case 17:
      _cloudBank(b, id, 0, 0, 1.45, _storm);
      _bolt(b, id, -.32, -.40, 1.46);
      _bolt(b, id, .42, -.32, 1.30);
      break;
    case 18:
      _ground(b, id, _grass);
      _cloudBank(b, id, 0, 0, 1.50, _storm);
      _rain(b, id, hail: true);
      for (var i = 0; i < 6; i++) {
        _ball(
          b,
          id,
          -.82 + (i % 3) * .81,
          -.44 + (i ~/ 3) * .85,
          .18,
          .10,
          .10,
          .20,
          _ice,
        );
      }
      break;
    case 19:
      for (var i = 0; i < 12; i++) {
        final x = -.76 + (i % 4) * .48,
            y = -.48 + (i ~/ 4) * .48,
            r = .13 + (i % 3) * .035;
        _ball(b, id, x, y, 0, r, r, r * 2, _ice);
      }
      break;
    case 20:
      _ground(b, id, _white);
      _cloudBank(b, id, 0, 0, 1.54, _storm);
      _rain(b, id, snow: true);
      _wind(b, id, .42, _ice);
      _ball(b, id, -.65, .47, .18, .46, .31, .28, _white);
      break;
    case 21:
      _ground(b, id, _earth);
      for (var i = 0; i < 4; i++) {
        _cloudBank(
          b,
          id,
          -.56 + i * .36,
          .05,
          .38 + i * .23,
          _dust,
          scale: .70,
        );
      }
      _wind(b, id, .39, _earth);
      for (var i = 0; i < 10; i++) {
        _ball(
          b,
          id,
          -.98 + i * .20,
          -.48,
          .28 + (i % 4) * .14,
          .043,
          .04,
          .055,
          _earth,
        );
      }
      break;
  }
  return b;
}
