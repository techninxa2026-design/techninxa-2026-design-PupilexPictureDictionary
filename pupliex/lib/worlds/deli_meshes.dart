import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'mesh_world.dart';
import 'food_geometry.dart';

const deliMeshIds = <String>{
  't040_01',
  't040_02',
  't040_03',
  't040_04',
  't040_05',
  't040_06',
  't040_07',
  't040_08',
  't040_09',
  't040_010',
  't040_011',
  't040_012',
  't040_013',
  't040_014',
  't040_015',
  't040_016',
  't040_017',
  't040_018',
  't040_019',
  't040_020',
  't040_021',
  't040_022',
  't040_023',
  't040_024',
  't040_025',
  't040_026',
  't040_027',
  't040_028',
  't040_029',
  't040_030',
};

List<MeshFace> deliMeshFaces(String id) => deliMeshIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_build(id).faces),
      )
    : const [];
const _shell = Color(0xffb7a08b),
    _fish = Color(0xff6d8995),
    _silver = Color(0xffc4d3d1);
void _bread(MeshBuilder b, String id, Color crumb) {
  for (var i = 0; i < 5; i++) {
    final x = -.65 + i * .28;
    // Convex cross-section of each upright slice; crust and inset crumb.
    final yz = [
      const Offset(-.40, 0),
      const Offset(.40, 0),
      const Offset(.40, .53),
      const Offset(.31, .73),
      const Offset(0, .83),
      const Offset(-.31, .73),
      const Offset(-.40, .53),
    ];
    void slice(List<Offset> p, double a, double w, Color c) {
      final f = p.map((v) => V3(a, v.dx, v.dy)).toList(),
          g = p.map((v) => V3(a + w, v.dx, v.dy)).toList();
      b.face(f.reversed.toList(), c, id: id);
      b.face(g, c, id: id);
      for (var j = 0; j < f.length; j++) {
        final k = (j + 1) % f.length;
        b.face([f[j], f[k], g[k], g[j]], c, id: id);
      }
    }

    slice(yz, x, .24, roast);
    slice(
      yz.map((v) => Offset(v.dx * .85, .055 + v.dy * .86)).toList(),
      x + .24,
      .012,
      crumb,
    );
  }
}

void _deli(
  MeshBuilder b,
  String id,
  Color col,
  Color edge, {
  bool speckled = false,
}) {
  foodOval(b, id, -.43, -.07, .01, .58, .42, .34, edge);
  for (var i = 0; i < 4; i++) {
    final x = -.15 + i * .27, y = .13 + i * .12, z = .02 + i * .07;
    foodSlice(b, id, x, y, z, .34, .31, .065, col, edge: edge);
    if (speckled)
      for (var j = 0; j < 8; j++) {
        final a = j * 2.399, r = .22 * math.sqrt(j / 8);
        b.cylinder(
          x + r * math.cos(a),
          y + r * math.sin(a),
          z + .065,
          .027,
          .01,
          fat,
          id: id,
          sides: 6,
        );
      }
  }
}

void _cheese(
  MeshBuilder b,
  String id,
  Color col, {
  bool swiss = false,
  bool jack = false,
}) {
  foodPrism(
    b,
    id,
    const [Offset(-.78, -.45), Offset(.77, -.45), Offset(.77, .50)],
    0,
    .45,
    col,
    edge: Color.lerp(col, rind, .13),
  );
  foodPrism(
    b,
    id,
    const [Offset(-.60, -.32), Offset(.60, -.32), Offset(.60, .36)],
    .48,
    .07,
    col,
  );
  if (swiss || jack)
    for (var i = 0; i < 8; i++) {
      final x = .05 + (i % 4) * .15, y = -.26 + (i ~/ 4) * .17;
      b.cylinder(
        x,
        y,
        .551,
        swiss ? .057 : .019,
        .006,
        Color.lerp(col, rind, .35)!,
        id: id,
        sides: 12,
      );
    }
}

void _salad(MeshBuilder b, String id, int style) {
  b.vessel(0, 0, 0, .73, .35, blue, cream, id: id, wall: .045);
  for (var i = 0; i < 26; i++) {
    final a = i * 2.399,
        r = .59 * math.sqrt(i / 26),
        x = r * math.cos(a),
        y = r * math.sin(a);
    final z = .29 + (i % 3) * .045;
    if (style == 0) {
      b.box(
        x - .09,
        y - .09,
        z,
        .18,
        .18,
        .16,
        i % 5 == 0 ? green : cream,
        id: id,
      );
    }
    if (style == 1) {
      foodRod(
        b,
        id,
        V3(x - .12, y, z),
        V3(x + .14, y + .06, z + .045),
        .038,
        i % 4 == 0 ? orange : cream,
      );
    }
    if (style == 2) {
      foodRod(
        b,
        id,
        V3(x - .08, y, z),
        V3(x + .09, y + .06, z),
        .069,
        i % 4 == 0 ? red : cream,
      );
      if (i % 4 == 0) {
        foodOval(b, id, x, y, z + .04, .08, .07, .06, green, sides: 8, rows: 5);
      }
    }
  }
}

void _fishModel(
  MeshBuilder b,
  String id,
  Color col, {
  double length = 1.0,
  double width = .34,
  double height = .24,
  bool whiskers = false,
  bool spots = false,
  bool flat = false,
}) {
  final rings = <List<V3>>[];
  final profile = [
    (-.88, .04),
    (-.64, .65),
    (-.20, 1.0),
    (.22, .82),
    (.65, .30),
    (.81, .08),
  ];
  for (final p in profile) {
    rings.add([
      for (var i = 0; i < 16; i++)
        V3(
          p.$1 * length,
          width * p.$2 * math.cos(i * math.pi / 8),
          .22 + height * p.$2 * math.sin(i * math.pi / 8),
        ),
    ]);
  }
  b.face(rings.first.reversed.toList(), col, id: id);
  b.face(rings.last, col, id: id);
  for (var k = 0; k < rings.length - 1; k++)
    for (var i = 0; i < 16; i++) {
      final j = (i + 1) % 16,
          c = spots && (k * 7 + i * 3) % 9 == 0
              ? dark
              : (i < 8 ? col : _silver);
      b.face(
        [rings[k][i], rings[k][j], rings[k + 1][j], rings[k + 1][i]],
        c,
        id: id,
      );
    }
  void fin(List<V3> q) {
    b.face(q, col, id: id);
    b.face(q.reversed.toList(), col, id: id);
  }

  fin([
    V3(.72 * length, 0, .22),
    V3(1.12 * length, 0, .57),
    V3(.97 * length, 0, .22),
    V3(1.12 * length, 0, -.08),
  ]);
  fin([
    V3(-.26 * length, 0, .40),
    V3(.04 * length, 0, .72),
    V3(.38 * length, 0, .41),
  ]);
  for (final s in [-1, 1]) {
    fin([
      V3(-.28 * length, s * width * .7, .24),
      V3(.14 * length, s * width * 1.42, .12),
      V3(.04 * length, s * width * .65, .23),
    ]);
    foodOval(
      b,
      id,
      -.65 * length,
      s * width * .54,
      .26,
      .058,
      .039,
      .055,
      dark,
      sides: 10,
      rows: 6,
    );
    if (whiskers)
      for (var j = 0; j < 3; j++) {
        foodRod(
          b,
          id,
          V3(-.77 * length, s * .05, .19),
          V3(-1.04 * length, s * (.17 + j * .13), .17 + j * .035),
          .016,
          col,
          sides: 6,
        );
      }
  }
  if (flat) {
    fin([
      const V3(-.53, 0, .22),
      const V3(-.12, .62, .19),
      const V3(.62, 0, .22),
      const V3(-.12, -.62, .19),
    ]);
  }
}

void _claw(MeshBuilder b, String id, double x, double y, Color col) {
  foodOval(b, id, x, y, .07, .24, .18, .13, col);
  for (final s in [-1, 1]) {
    foodOval(b, id, x + s * .13, y - .18, .10, .095, .20, .10, col);
  }
}

void _crustacean(MeshBuilder b, String id, bool lobster) {
  final col = lobster ? const Color(0xffc45e42) : const Color(0xffb77b53);
  foodOval(
    b,
    id,
    0,
    0,
    .09,
    lobster ? .32 : .53,
    lobster ? .45 : .39,
    .23,
    col,
  );
  for (final s in [-1, 1]) {
    for (var i = 0; i < 4; i++) {
      final x = s * (lobster ? .24 : .41), y = -.28 + i * .19;
      foodRod(b, id, V3(x, y, .24), V3(s * .76, y + .09, .13), .045, col);
      foodRod(
        b,
        id,
        V3(s * .76, y + .09, .13),
        V3(s * .93, y + .19, .045),
        .033,
        col,
      );
    }
    foodRod(b, id, V3(s * .27, -.23, .22), V3(s * .63, -.56, .17), .075, col);
    _claw(b, id, s * .63, -.66, col);
    if (lobster) {
      foodRod(
        b,
        id,
        V3(s * .15, -.30, .27),
        V3(s * .58, -1.11, .24),
        .022,
        col,
      );
    }
  }
  if (lobster) {
    for (var j = 0; j < 5; j++) {
      foodOval(b, id, 0, .35 + j * .15, .07, .31 - j * .027, .18, .16, col);
    }
    for (final s in [-1, 1]) {
      foodOval(b, id, s * .16, 1.10, .05, .22, .18, .06, col);
    }
  }
}

void _shrimp(MeshBuilder b, String id, double x, double y) {
  for (var j = 0; j < 8; j++) {
    final a = j * .34, r = .33;
    foodOval(
      b,
      id,
      x + r * math.cos(a),
      y + r * math.sin(a),
      .05,
      .16 - j * .008,
      .14 - j * .007,
      .12,
      Color.lerp(orange, cream, j % 2 * .32)!,
      sides: 12,
      rows: 7,
    );
  }
  foodPrism(
    b,
    id,
    [
      Offset(x - .31, y + .12),
      Offset(x - .62, y + .09),
      Offset(x - .53, y + .38),
    ],
    .05,
    .065,
    red,
  );
}

void _bivalve(MeshBuilder b, String id, double x, double y, int type) {
  final color = [
    cream,
    const Color(0xff344958),
    _shell,
    const Color(0xffb6a48c),
  ][type];
  final rx = type == 1 ? .25 : .34, ry = type == 1 ? .42 : .29;
  foodOval(
    b,
    id,
    x,
    y,
    .025,
    rx,
    ry,
    .13,
    color,
    sides: 20,
    rows: 8,
    tint: (j, i) => i % 4 == 0 ? Color.lerp(color, dark, .20)! : color,
  );
  if (type == 1 || type == 2) {
    foodOval(b, id, x, y, .19, rx * .85, ry * .83, .055, orange);
    foodOval(b, id, x, y - .09, .25, rx * .9, ry * .8, .065, color);
  }
}

MeshBuilder _build(String id) {
  final b = MeshBuilder();
  switch (id) {
    case 't040_01':
      _bread(b, id, cream);
      break;
    case 't040_02':
      _bread(b, id, const Color(0xffd2b180));
      break;
    case 't040_03':
      _bread(b, id, const Color(0xff9d795a));
      break;
    case 't040_04':
      _deli(b, id, skin, roast);
      break;
    case 't040_05':
      _deli(b, id, meatRed, rind, speckled: true);
      break;
    case 't040_06':
      _deli(b, id, const Color(0xffb76a5a), dark);
      break;
    case 't040_07':
      _deli(b, id, const Color(0xffa46b53), rind);
      break;
    case 't040_08':
      _deli(b, id, const Color(0xffd68183), roast);
      break;
    case 't040_09':
      _cheese(b, id, const Color(0xffedba55));
      break;
    case 't040_010':
      _cheese(b, id, const Color(0xffdd9135));
      break;
    case 't040_011':
      _cheese(b, id, const Color(0xffead18b), swiss: true);
      break;
    case 't040_012':
      _cheese(b, id, const Color(0xfff0dfb3), jack: true);
      break;
    case 't040_013':
      _salad(b, id, 0);
      break;
    case 't040_014':
      _salad(b, id, 1);
      break;
    case 't040_015':
      _salad(b, id, 2);
      break;
    case 't040_016':
      _fishModel(b, id, _fish, spots: true);
      break;
    case 't040_017':
      _fishModel(b, id, dark, length: 1.06, width: .32, whiskers: true);
      break;
    case 't040_018':
      _fishModel(b, id, _silver, length: 1.12, width: .40, spots: true);
      break;
    case 't040_019':
      foodPrism(
        b,
        id,
        const [
          Offset(-.72, -.36),
          Offset(.45, -.49),
          Offset(.72, -.14),
          Offset(.66, .34),
          Offset(.20, .50),
          Offset(-.62, .35),
        ],
        .04,
        .27,
        orange,
        edge: _fish,
      );
      for (var i = 0; i < 4; i++) {
        foodRod(
          b,
          id,
          V3(-.46 + i * .27, -.28, .315),
          V3(-.28 + i * .27, .27, .315),
          .023,
          cream,
        );
      }
      b.cylinder(.03, .03, .31, .09, .025, cream, id: id);
      break;
    case 't040_020':
      _fishModel(
        b,
        id,
        const Color(0xff8d8e7d),
        length: 1.05,
        width: .51,
        height: .11,
        flat: true,
      );
      break;
    case 't040_021':
      _fishModel(
        b,
        id,
        const Color(0xffb2a88b),
        length: .94,
        width: .38,
        height: .075,
        flat: true,
      );
      break;
    case 't040_022':
      _crustacean(b, id, false);
      break;
    case 't040_023':
      _crustacean(b, id, true);
      break;
    case 't040_024':
      _shrimp(b, id, -.43, -.14);
      _shrimp(b, id, .40, .21);
      break;
    case 't040_025':
      for (var i = 0; i < 3; i++) {
        b.cylinder(
          (i - 1) * .54,
          i % 2 * .30,
          .025,
          .24,
          .22,
          cream,
          id: id,
          topRadius: .22,
        );
      }
      break;
    case 't040_026':
    case 't040_027':
    case 't040_028':
      final type = id == 't040_026'
          ? 1
          : id == 't040_027'
          ? 2
          : 3;
      for (var i = 0; i < 3; i++) {
        _bivalve(b, id, (i - 1) * .59, i % 2 * .22, type);
      }
      break;
    case 't040_029':
      foodPlate(b, id, radius: 1.22);
      _fishModel(b, id, _silver, length: .90, spots: true);
      break;
    case 't040_030':
      _fishModel(b, id, sea, length: .89, width: .32);
      for (var i = 0; i < 6; i++) {
        b.box(
          -.78 + i * .27,
          -.50 + i % 2 * .89,
          .03,
          .23,
          .20,
          .21,
          const Color(0xffbadbe2),
          id: id,
        );
      }
      break;
  }
  return b;
}
