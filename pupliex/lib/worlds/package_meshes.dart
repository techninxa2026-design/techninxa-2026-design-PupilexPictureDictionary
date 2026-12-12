import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'mesh_world.dart';
import 'food_geometry.dart';

const packageMeshIds = <String>{
  't042_01',
  't042_02',
  't042_03',
  't042_04',
  't042_05',
  't042_06',
  't042_07',
  't042_08',
  't042_09',
  't042_010',
  't042_011',
  't042_012',
  't042_013',
  't042_014',
  't042_015',
  't042_016',
  't042_017',
  't042_018',
  't042_019',
  't042_020',
  't042_021',
  't042_022',
  't042_023',
  't042_024',
};

List<MeshFace> packageMeshFaces(String id) => packageMeshIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_build(id).faces),
      )
    : const [];
const _metal = Color(0xffb9c7ca),
    _paper = Color(0xffe9ddc6),
    _card = Color(0xffb5976e),
    _teal = Color(0xff4d9b93),
    _yellow = Color(0xffe8bd52),
    _purple = Color(0xff9976a9),
    _white = Color(0xfff6f6f1),
    _glass = Color(0xff9fc7b9);
void _bottle(
  MeshBuilder b,
  String id, {
  Color col = _glass,
  Color cap = _teal,
  bool soda = false,
}) {
  b.cylinder(0, 0, 0, .32, .13, col, id: id);
  b.cylinder(0, 0, .13, .32, .77, col, id: id, topRadius: .31);
  b.cylinder(0, 0, .90, .31, .29, col, id: id, topRadius: .12);
  b.cylinder(0, 0, 1.19, .12, .20, col, id: id);
  b.cylinder(0, 0, 1.39, .145, .13, cap, id: id, sides: 20);
  if (soda) {
    b.cylinder(0, 0, .38, .326, .38, red, id: id);
    // Original pictorial bubbles, no trademark or answer text.
    for (var i = 0; i < 5; i++) {
      final a = i * .65;
      foodOval(
        b,
        id,
        .326 * math.cos(a),
        .326 * math.sin(a),
        .43 + i * .045,
        .055,
        .055,
        .05,
        cream,
        sides: 10,
        rows: 5,
      );
    }
  }
}

void _jar(MeshBuilder b, String id, {bool jam = false}) {
  final col = jam ? const Color(0xffa94b69) : _glass;
  b.cylinder(0, 0, 0, .43, .12, col, id: id);
  b.cylinder(0, 0, .12, .43, .64, col, id: id);
  b.cylinder(0, 0, .76, .43, .12, col, id: id, topRadius: .38);
  b.cylinder(0, 0, .88, .43, .13, jam ? red : _metal, id: id);
  if (jam) {
    b.cylinder(0, 0, .24, .436, .32, _paper, id: id);
    for (var i = 0; i < 3; i++) {
      foodOval(
        b,
        id,
        .32 + i * .027,
        .30 - i * .042,
        .31,
        .07,
        .07,
        .065,
        red,
        sides: 10,
        rows: 6,
      );
    }
  }
}

void _can(
  MeshBuilder b,
  String id, {
  Color color = _metal,
  double x = 0,
  double y = 0,
  double h = 1.0,
  double r = .32,
  bool soup = false,
}) {
  b.cylinder(x, y, 0, r + .02, .06, _metal, id: id);
  b.cylinder(x, y, .06, r, h - .12, color, id: id);
  b.cylinder(x, y, h - .06, r + .02, .06, _metal, id: id);
  b.vessel(
    x,
    y,
    h,
    r * .83,
    .022,
    _metal,
    _metal,
    id: id,
    wall: .015,
    sides: 20,
  );
  b.vessel(
    x + .03,
    y,
    h + .025,
    r * .27,
    .018,
    _metal,
    dark,
    id: id,
    wall: .02,
    sides: 12,
  );
  if (soup) {
    b.cylinder(x, y, .23, r + .005, .45, red, id: id);
    foodOval(
      b,
      id,
      x + r * .70,
      y + r * .70,
      .32,
      .11,
      .09,
      .095,
      orange,
      sides: 12,
      rows: 6,
    );
  }
}

void _box(
  MeshBuilder b,
  String id,
  double w,
  double d,
  double h,
  Color col, {
  bool cereal = false,
}) {
  b.box(-w / 2, -d / 2, 0, w, d, h, col, id: id);
  b.box(
    -w / 2 + .02,
    -d / 2 + .01,
    h,
    .5 * w - .025,
    d - .02,
    .022,
    Color.lerp(col, _white, .25)!,
    id: id,
  );
  b.box(
    .006,
    -d / 2 + .01,
    h,
    .5 * w - .026,
    d - .02,
    .022,
    Color.lerp(col, dark, .12)!,
    id: id,
  );
  b.box(-w * .41, d / 2, .17, w * .82, .012, h * .60, _paper, id: id);
  if (cereal) {
    // Bowl and raised grains on the front panel; no text labels.
    b.box(-w * .27, d / 2 + .014, .28, w * .54, .028, .22, blue, id: id);
    for (var j = 0; j < 3; j++)
      for (var i = 0; i < 5; i++) {
        {
          foodOval(
            b,
            id,
            -w * .26 + i * w * .12,
            d / 2 + .04,
            .50 + j * .075,
            .045,
            .025,
            .037,
            _yellow,
            sides: 8,
            rows: 5,
          );
        }
      }
  }
}

void _bag(MeshBuilder b, String id, Color color, {bool flour = false}) {
  final z = [0.0, .12, .69, .96, 1.08],
      w = [.40, .44, .41, .36, .39],
      d = [.19, .25, .22, .075, .045];
  final rings = [
    for (var j = 0; j < z.length; j++)
      [
        V3(-w[j], -d[j], z[j]),
        V3(w[j], -d[j], z[j]),
        V3(w[j], d[j], z[j]),
        V3(-w[j], d[j], z[j]),
      ],
  ];
  b.face(rings.first.reversed.toList(), color, id: id);
  b.face(rings.last, color, id: id);
  for (var j = 0; j < rings.length - 1; j++)
    for (var i = 0; i < 4; i++) {
      final k = (i + 1) % 4;
      b.face(
        [rings[j][i], rings[j][k], rings[j + 1][k], rings[j + 1][i]],
        Color.lerp(color, dark, i.isEven ? .04 : .10)!,
        id: id,
      );
    }
  b.box(-.36, -.075, 1.07, .72, .15, .045, _card, id: id);
  if (flour) {
    b.box(-.25, .225, .28, .50, .014, .33, _white, id: id);
    for (var i = 0; i < 4; i++) {
      foodRod(
        b,
        id,
        V3(-.17 + i * .10, .25, .32),
        V3(-.13 + i * .10, .25, .57),
        .022,
        _yellow,
      );
    }
  }
}

void _loaf(MeshBuilder b, String id, {bool sliced = false}) {
  final n = sliced ? 6 : 1;
  for (var i = 0; i < n; i++) {
    final x = sliced ? -.69 + i * .27 : 0.0;
    foodOval(
      b,
      id,
      x,
      0,
      0,
      sliced ? .145 : .81,
      .40,
      .43,
      roast,
      sides: 20,
      rows: 10,
    );
    if (sliced) {
      foodOval(
        b,
        id,
        x + .09,
        0,
        .045,
        .067,
        .35,
        .36,
        cream,
        sides: 18,
        rows: 9,
      );
    }
  }
  if (!sliced)
    for (var i = 0; i < 4; i++) {
      final x = -.44 + i * .29;
      foodRod(b, id, V3(x, -.18, .74), V3(x + .10, .18, .74), .023, _paper);
    }
}

void _roll(MeshBuilder b, String id, bool towels) {
  foodRod(
    b,
    id,
    const V3(0, 0, 0),
    const V3(0, 0, 1.05),
    .37,
    towels ? _white : _paper,
    sides: 24,
  );
  b.vessel(
    0,
    0,
    1.05,
    .37,
    .025,
    towels ? _white : _paper,
    _card,
    id: id,
    wall: .27,
    sides: 24,
  );
  b.vessel(0, 0, 1.05, .10, .035, _card, dark, id: id, wall: .025, sides: 18);
  if (towels)
    for (var i = 0; i < 7; i++) {
      final a = i * math.pi / 3.5;
      foodRod(
        b,
        id,
        V3(.371 * math.cos(a), .371 * math.sin(a), .07),
        V3(.371 * math.cos(a), .371 * math.sin(a), .98),
        .009,
        _paper,
        sides: 6,
      );
    }
}

void _tube(MeshBuilder b, String id, bool toothpaste) {
  final col = toothpaste ? _white : _teal;
  b.cylinder(0, 0, .15, .27, .78, col, id: id, topRadius: .24);
  foodPrism(
    b,
    id,
    const [
      Offset(-.26, -.07),
      Offset(.26, -.07),
      Offset(.26, .07),
      Offset(-.26, .07),
    ],
    .93,
    .13,
    col,
  );
  b.cylinder(0, 0, 0, .17, .17, toothpaste ? blue : _metal, id: id);
  if (toothpaste) b.cylinder(0, 0, .45, .275, .24, _teal, id: id);
}

void _six(MeshBuilder b, String id, bool soda) {
  for (var j = 0; j < 2; j++)
    for (var i = 0; i < 3; i++) {
      _can(
        b,
        id,
        color: soda ? red : _teal,
        x: (i - 1) * .55,
        y: (j - .5) * .55,
        h: .83,
        r: .245,
      );
    }
  b.box(-.82, -.55, .13, 1.64, .07, .35, _card, id: id);
  b.box(-.82, .48, .13, 1.64, .07, .35, _card, id: id);
  b.box(-.82, -.55, 0, .07, 1.10, .43, _card, id: id);
  b.box(.75, -.55, 0, .07, 1.10, .43, _card, id: id);
  b.box(-.35, -.08, .85, .70, .16, .08, _card, id: id);
}

MeshBuilder _build(String id) {
  final b = MeshBuilder();
  switch (id) {
    case 't042_01':
      _bottle(b, id);
      break;
    case 't042_02':
      _jar(b, id);
      break;
    case 't042_03':
      _can(b, id);
      break;
    case 't042_04':
      b.box(-.37, -.28, 0, .74, .56, .97, _paper, id: id);
      final a = const V3(-.37, -.28, .97),
          c = const V3(.37, -.28, .97),
          d = const V3(.37, .28, .97),
          e = const V3(-.37, .28, .97),
          p = const V3(-.37, 0, 1.23),
          q = const V3(.37, 0, 1.23);
      b.face([a, c, q, p], blue, id: id);
      b.face([d, e, p, q], blue, id: id);
      b.face([a, p, e], _paper, id: id);
      b.face([c, d, q], _paper, id: id);
      b.box(-.37, -.04, 1.23, .74, .08, .065, blue, id: id);
      break;
    case 't042_05':
      b.vessel(0, 0, 0, .57, .52, _teal, _paper, id: id, wall: .05);
      b.cylinder(0, 0, .52, .60, .10, _white, id: id);
      break;
    case 't042_06':
      _box(b, id, .86, .68, 1.06, _card);
      break;
    case 't042_07':
      _bag(b, id, _card);
      break;
    case 't042_08':
      b.box(-.68, -.40, 0, 1.36, .80, .28, _purple, id: id);
      b.box(-.69, -.41, .03, .06, .82, .22, _paper, id: id);
      b.box(.63, -.41, .03, .06, .82, .22, _paper, id: id);
      b.box(-.34, -.25, .28, .68, .50, .016, _yellow, id: id);
      break;
    case 't042_09':
      _six(b, id, false);
      break;
    case 't042_010':
      _loaf(b, id);
      break;
    case 't042_011':
      _roll(b, id, false);
      break;
    case 't042_012':
      _tube(b, id, false);
      break;
    case 't042_013':
      _bottle(b, id, col: const Color(0xff785d43), cap: red, soda: true);
      break;
    case 't042_014':
      _jar(b, id, jam: true);
      break;
    case 't042_015':
      _can(b, id, color: _paper, soup: true);
      break;
    case 't042_016':
      b.box(-.85, -.55, 0, 1.70, 1.10, .13, _card, id: id);
      for (var j = 0; j < 2; j++)
        for (var i = 0; i < 3; i++) {
          final x = (i - 1) * .53, y = (j - .5) * .53;
          b.vessel(
            x,
            y,
            .13,
            .25,
            .19,
            _card,
            _paper,
            id: id,
            wall: .035,
            sides: 16,
          );
          foodOval(b, id, x, y, .20, .17, .17, .25, i.isEven ? _paper : skin);
        }
      b.box(-.85, -.70, .12, 1.70, .13, .72, _card, id: id);
      b.box(-.85, -.67, .79, 1.70, .47, .10, _card, id: id);
      break;
    case 't042_017':
      b.vessel(0, 0, 0, .49, .49, _white, _paper, id: id, wall: .04);
      b.cylinder(0, 0, .16, .497, .20, blue, id: id);
      b.cylinder(0, 0, .49, .53, .085, _white, id: id);
      for (var i = 0; i < 5; i++) {
        foodOval(
          b,
          id,
          -.22 + i * .10,
          .17,
          .56,
          .05,
          .05,
          .024,
          cream,
          sides: 8,
          rows: 5,
        );
      }
      break;
    case 't042_018':
      _box(b, id, .83, .35, 1.27, _yellow, cereal: true);
      break;
    case 't042_019':
      _bag(b, id, _paper, flour: true);
      break;
    case 't042_020':
      b.box(-.70, -.40, 0, 1.40, .80, .17, red, id: id);
      for (var i = 0; i < 4; i++) {
        final x = -.48 + i * .32;
        b.cylinder(x, .06, .17, .19, .075, roast, id: id);
        for (var j = 0; j < 4; j++) {
          b.cylinder(
            x + .10 * math.cos(j * 1.57),
            .06 + .10 * math.sin(j * 1.57),
            .245,
            .027,
            .014,
            dark,
            id: id,
            sides: 7,
          );
        }
      }
      break;
    case 't042_021':
      _six(b, id, true);
      break;
    case 't042_022':
      _loaf(b, id, sliced: true);
      b.box(-.91, -.46, .015, .055, .92, .88, _teal, id: id);
      b.box(.83, -.46, .02, .04, .92, .87, _teal, id: id);
      break;
    case 't042_023':
      _roll(b, id, true);
      break;
    case 't042_024':
      _tube(b, id, true);
      break;
  }
  return b;
}
