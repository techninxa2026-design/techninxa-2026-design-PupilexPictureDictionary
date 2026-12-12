import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'mesh_world.dart';
import 'food_geometry.dart';

/// Independently authored food and dining study geometry.
const fastFoodIds = <String>{
  't046_01',
  't046_02',
  't046_03',
  't046_04',
  't046_05',
  't046_06',
  't046_07',
  't046_08',
  't046_09',
  't046_010',
  't046_011',
  't046_012',
  't046_013',
  't046_014',
  't046_015',
  't046_016',
  't046_017',
  't046_018',
  't046_019',
  't046_020',
  't046_021',
  't046_022',
  't046_023',
  't046_024',
  't046_025',
  't046_026',
};
const coffeeMenuIds = <String>{
  't047_01',
  't047_02',
  't047_03',
  't047_04',
  't047_05',
  't047_06',
  't047_07',
  't047_08',
  't047_09',
  't047_010',
  't047_011',
  't047_012',
  't047_013',
  't047_014',
  't047_015',
  't047_016',
  't047_018',
  't047_019',
  't047_020',
  't047_021',
  't047_022',
  't047_023',
  't047_024',
};
const mealIds = <String>{...fastFoodIds, ...coffeeMenuIds};
List<MeshFace> mealFaces(String id) => mealIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(
          (coffeeMenuIds.contains(id) ? _coffeeMenu(id) : _fastFood(id)).faces,
        ),
      )
    : const [];
const _bun = Color(0xffd7a05b),
    _cheese = Color(0xffefca55),
    _white = Color(0xfffaf6ea),
    _leaf = Color(0xff7dac59),
    _choc = Color(0xff764b3a),
    _ice = Color(0xffc0e2e9),
    _steel = Color(0xffa8b9bf),
    _wood = Color(0xffab835c),
    _pink = Color(0xffdb9a9c);
void _burger(MeshBuilder b, String id, {bool cheese = false}) {
  foodOval(b, id, 0, 0, .03, .68, .65, .16, _bun);
  b.cylinder(0, 0, .30, .63, .08, _leaf, id: id, sides: 32);
  foodOval(b, id, 0, 0, .34, .64, .62, .10, _choc);
  if (cheese) b.box(-.47, -.47, .53, .94, .94, .055, _cheese, id: id);
  for (var i = 0; i < 3; i++) {
    b.cylinder(
      .27 * math.cos(i * 2.1),
      .27 * math.sin(i * 2.1),
      cheese ? .58 : .53,
      .26,
      .05,
      red,
      id: id,
      sides: 20,
    );
  }
  foodOval(b, id, 0, 0, cheese ? .63 : .58, .70, .67, .25, _bun);
  for (var i = 0; i < 13; i++) {
    final a = i * 2.399,
        r = .47 * math.sqrt(i / 13),
        x = r * math.cos(a),
        y = r * math.sin(a);
    foodOval(
      b,
      id,
      x,
      y,
      (cheese ? .63 : .58) + .25 + .25 * math.sqrt(1 - r * r / .49),
      .038,
      .019,
      .008,
      cream,
      sides: 8,
      rows: 4,
    );
  }
}

void _cup(
  MeshBuilder b,
  String id,
  Color liquid, {
  bool lid = false,
  bool ice = false,
  bool clear = false,
}) {
  final c = clear ? _ice : cream;
  b.cylinder(0, 0, .04, .33, 1.15, c, id: id, sides: 32, topRadius: .49);
  b.vessel(0, 0, 1.14, .49, .075, c, liquid, id: id, wall: .035, sides: 32);
  b.cylinder(0, 0, 1.17, .445, .015, liquid, id: id, sides: 32);
  if (ice)
    for (var i = 0; i < 5; i++) {
      b.box(
        -.24 + (i % 3) * .18,
        -.17 + (i ~/ 3) * .22,
        1.19,
        .14,
        .14,
        .10,
        _ice,
        id: id,
      );
    }
  if (lid) {
    b.cylinder(0, 0, 1.23, .52, .10, _white, id: id, sides: 32, topRadius: .41);
  }
  foodRod(b, id, const V3(.10, .03, 1.19), const V3(.23, .03, 1.72), .037, red);
}

void _lettuce(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double s,
) {
  for (var j = 0; j < 3; j++)
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6 + j * .21;
      final p = V3(x, y, z + j * .09 * s),
          q = V3(
            x + s * .32 * math.cos(a),
            y + s * .32 * math.sin(a),
            z + .07 * s + j * .09 * s,
          ),
          k = V3(
            x + s * .40 * math.cos(a + .35),
            y + s * .40 * math.sin(a + .35),
            z + .24 * s + j * .09 * s,
          ),
          v = V3(
            x + s * .24 * math.cos(a + .65),
            y + s * .24 * math.sin(a + .65),
            z + .10 * s + j * .09 * s,
          );
      b.face([p, q, k, v], i.isEven ? _leaf : green, id: id);
      b.face([v, k, q, p], i.isEven ? _leaf : green, id: id);
    }
}

void _salad(
  MeshBuilder b,
  String id, {
  double x = 0,
  double y = 0,
  double z = .06,
}) {
  b.vessel(x, y, z, .74, .25, _white, cream, id: id, wall: .045, sides: 32);
  for (var i = 0; i < 7; i++) {
    final a = i * 2.399, r = .46 * math.sqrt(i / 7);
    _lettuce(b, id, x + r * math.cos(a), y + r * math.sin(a), z + .18, .52);
  }
  for (var i = 0; i < 5; i++) {
    final a = i * math.pi * 2 / 5;
    foodSlice(
      b,
      id,
      x + .44 * math.cos(a),
      y + .44 * math.sin(a),
      z + .34,
      .14,
      .10,
      .05,
      red,
      edge: red,
      sides: 12,
    );
  }
}

void _bottle(MeshBuilder b, String id, Color c, {bool squeeze = true}) {
  b.cylinder(0, 0, .04, .34, .92, c, id: id, sides: 32, topRadius: .40);
  b.cylinder(0, 0, .96, .40, .25, c, id: id, sides: 32, topRadius: .18);
  b.cylinder(0, 0, 1.21, .18, .12, _white, id: id, sides: 24);
  if (squeeze) {
    b.cylinder(
      0,
      0,
      1.33,
      .10,
      .21,
      _white,
      id: id,
      sides: 20,
      topRadius: .035,
    );
  }
  b.box(-.24, .37, .35, .48, .035, .32, cream, id: id);
}

void _packet(MeshBuilder b, String id, Color c, double w, double h) {
  b.box(-w / 2, -.10, .05, w, .20, h, c, id: id);
  for (var i = 0; i < 9; i++)
    for (final z in [.055, h + .025]) {
      {
        b.box(-w / 2 + i * w / 9, -.11, z, w / 11, .22, .025, _white, id: id);
      }
    }
  b.box(-w * .35, .10, h * .27, w * .70, .015, h * .37, cream, id: id);
}

void _tableMeal(MeshBuilder b, String id, double x, double y, double w) {
  for (final dx in [-w * .39, w * .39])
    for (final dy in [-.38, .38]) {
      {
        b.box(x + dx - .05, y + dy - .05, 0, .10, .10, .88, _wood, id: id);
      }
    }
  b.box(x - w / 2, y - .50, .88, w, 1, .10, cream, id: id);
}

MeshBuilder _fastFood(String id) {
  final b = MeshBuilder();
  switch (id) {
    case 't046_01':
      _burger(b, id);
      break;
    case 't046_02':
      foodPrism(
        b,
        id,
        const [
          Offset(-.63, -.32),
          Offset(.63, -.32),
          Offset(.46, .36),
          Offset(-.46, .36),
        ],
        .03,
        .11,
        red,
      );
      for (var i = 0; i < 16; i++) {
        final x = -.47 + (i % 6) * .18,
            y = -.22 + (i ~/ 6) * .20,
            z = .18 + (i % 4) * .06;
        b.box(x, y, z, .13, .12, .70 + (i % 5) * .09, _cheese, id: id);
      }
      b.box(-.58, .30, .12, 1.16, .09, .50, red, id: id);
      b.box(-.28, .39, .29, .56, .015, .19, cream, id: id);
      break;
    case 't046_03':
      _burger(b, id, cheese: true);
      break;
    case 't046_04':
      _cup(b, id, _choc, lid: true);
      break;
    case 't046_05':
      _cup(b, id, roast, ice: true, clear: true);
      break;
    case 't046_06':
      foodOval(b, id, -.23, 0, .05, .30, .92, .22, _bun);
      foodOval(b, id, .23, 0, .05, .30, .92, .22, _bun);
      foodOval(b, id, 0, 0, .30, .23, 1.02, .19, roast);
      for (var i = 0; i < 18; i++) {
        V3 p(int j) => V3(.13 * math.sin(j * .90), -.81 + j * .09, .69);
        foodRod(b, id, p(i), p(i + 1), .025, _cheese);
      }
      break;
    case 't046_07':
      b.cylinder(0, 0, .04, .86, .17, _bun, id: id, sides: 48);
      b.cylinder(0, 0, .21, .75, .045, red, id: id, sides: 48);
      b.cylinder(0, 0, .255, .72, .06, _cheese, id: id, sides: 48);
      for (var i = 0; i < 9; i++) {
        final a = i * 2.399, r = .58 * math.sqrt(i / 9);
        b.cylinder(
          r * math.cos(a),
          r * math.sin(a),
          .315,
          .115,
          .035,
          red,
          id: id,
          sides: 16,
        );
      }
      for (var i = 0; i < 8; i++) {
        final a = i * math.pi / 4;
        foodRod(
          b,
          id,
          const V3(0, 0, .322),
          V3(.84 * math.cos(a), .84 * math.sin(a), .322),
          .009,
          roast,
        );
      }
      break;
    case 't046_08':
      _salad(b, id);
      break;
    case 't046_09':
      for (var i = 0; i < 18; i++) {
        final a = i * math.pi / 18, c = (i + 1) * math.pi / 18;
        b.face(
          [
            V3(-.81 * math.cos(a), -.45, .12 + .63 * math.sin(a)),
            V3(-.81 * math.cos(c), -.45, .12 + .63 * math.sin(c)),
            V3(-.81 * math.cos(c), .45, .12 + .63 * math.sin(c)),
            V3(-.81 * math.cos(a), .45, .12 + .63 * math.sin(a)),
          ],
          _bun,
          id: id,
        );
      }
      for (var i = 0; i < 7; i++) {
        foodOval(
          b,
          id,
          -.57 + i * .19,
          0,
          .61,
          .14,
          .33,
          .11,
          _choc,
          sides: 10,
          rows: 5,
        );
        _lettuce(b, id, -.57 + i * .19, 0, .76, .42);
        b.box(-.60 + i * .19, -.06, .91, .12, .15, .06, red, id: id);
      }
      break;
    case 't046_010':
      foodPlate(b, id, radius: .96);
      for (var i = 0; i < 14; i++) {
        final a = i * 2.399,
            r = .62 * math.sqrt(i / 14),
            x = r * math.cos(a),
            y = r * math.sin(a),
            z = .10 + (i % 4) * .055;
        foodPrism(
          b,
          id,
          [
            Offset(x - .22, y - .20),
            Offset(x + .24, y - .13),
            Offset(x, y + .28),
          ],
          z,
          .045,
          _bun,
        );
        b.box(x - .09, y - .09, z + .045, .18, .17, .035, _cheese, id: id);
        if (i % 3 == 0) {
          b.cylinder(x, y, z + .08, .07, .045, green, id: id, sides: 12);
        }
      }
      break;
    case 't046_011':
      b.cylinder(0, 0, .03, .30, .51, cream, id: id, sides: 32, topRadius: .48);
      for (var i = 0; i < 18; i++) {
        final a = i * math.pi / 3, r = .39 * (1 - i / 22);
        foodOval(
          b,
          id,
          r * math.cos(a),
          r * math.sin(a),
          .52 + i * .053,
          .25 * (1 - i / 24),
          .25 * (1 - i / 24),
          .13,
          _white,
          sides: 12,
          rows: 6,
        );
      }
      break;
    case 't046_012':
      _cup(b, id, _pink, clear: true);
      foodOval(b, id, 0, 0, 1.19, .32, .32, .15, _white);
      break;
    case 't046_013':
      b.box(-1.10, -.48, 0, 2.20, .96, .97, _wood, id: id);
      b.box(-1.17, -.55, .97, 2.34, 1.10, .12, cream, id: id);
      for (var i = 0; i < 4; i++) {
        b.box(-.99 + i * .51, .48, .11, .45, .05, .73, _steel, id: id);
      }
      b.box(-.83, -.39, 1.09, .49, .36, .26, dark, id: id);
      b.box(-.77, -.04, 1.18, .37, .035, .12, _ice, id: id);
      break;
    case 't046_014':
      b.cylinder(0, 0, .04, .41, .56, cream, id: id, sides: 24, topRadius: .55);
      for (var i = 0; i < 24; i++) {
        final a = i * math.pi / 12;
        foodRod(
          b,
          id,
          V3(.39 * math.cos(a), .39 * math.sin(a), .06),
          V3(.54 * math.cos(a), .54 * math.sin(a), .60),
          .020,
          _bun,
        );
      }
      foodOval(b, id, 0, 0, .54, .64, .62, .27, _bun);
      for (var i = 0; i < 8; i++) {
        foodOval(
          b,
          id,
          .38 * math.cos(i * 2.399),
          .38 * math.sin(i * 2.399),
          .96,
          .06,
          .05,
          .03,
          _choc,
          sides: 8,
          rows: 4,
        );
      }
      break;
    case 't046_015':
      for (var j = 0; j < 12; j++)
        for (var i = 0; i < 40; i++) {
          V3 p(int k, int l) {
            final a = k * math.pi / 20, t = l * math.pi / 6;
            return V3(
              (.52 + .24 * math.cos(t)) * math.cos(a),
              (.52 + .24 * math.cos(t)) * math.sin(a),
              .27 + .24 * math.sin(t),
            );
          }

          b.face(
            [p(i, j), p(i + 1, j), p(i + 1, j + 1), p(i, j + 1)],
            j < 6 ? _pink : _bun,
            id: id,
          );
        }
      break;
    case 't046_016':
      _tableMeal(b, id, 0, 0, 2.60);
      for (var i = 0; i < 5; i++) {
        final x = -1.0 + i * .50;
        b.vessel(
          x,
          0,
          .98,
          .22,
          .14,
          _steel,
          cream,
          id: id,
          wall: .025,
          sides: 20,
        );
        for (var j = 0; j < 4; j++) {
          foodOval(
            b,
            id,
            x + (j % 2 - .5) * .15,
            (j ~/ 2 - .5) * .15,
            1.08,
            .075,
            .075,
            .055,
            [green, red, _cheese, _leaf, orange][i],
            sides: 8,
            rows: 4,
          );
        }
      }
      for (final x in [-1.24, 1.24]) {
        foodRod(b, id, V3(x, -.35, .99), V3(x, -.35, 1.65), .035, _steel);
      }
      b.box(-1.29, -.36, 1.65, 2.58, .76, .035, _ice, id: id);
      break;
    case 't046_017':
      _lettuce(b, id, 0, 0, .03, 1.80);
      break;
    case 't046_018':
      _bottle(b, id, orange, squeeze: false);
      break;
    case 't046_019':
      for (final x in [-.85, .85]) {
        b.box(x - .33, -.63, .10, .66, 1.26, .38, _wood, id: id);
        b.box(x - .33, -.63, .48, .66, 1.26, .15, red, id: id);
        b.box(x + (x < 0 ? -.33 : .22), -.63, .63, .11, 1.26, .70, red, id: id);
      }
      _tableMeal(b, id, 0, 0, .85);
      break;
    case 't046_020':
      foodRod(
        b,
        id,
        const V3(-.35, 0, .05),
        const V3(0, 0, 1.33),
        .064,
        red,
        sides: 24,
      );
      foodRod(
        b,
        id,
        const V3(0, 0, 1.33),
        const V3(.42, 0, 1.73),
        .064,
        red,
        sides: 24,
      );
      for (var i = 0; i < 7; i++) {
        b.cylinder(
          -.04 + i * .023,
          0,
          1.25 + i * .028,
          .078,
          .018,
          _white,
          id: id,
          sides: 20,
        );
      }
      break;
    case 't046_021':
      b.vessel(
        0,
        0,
        .05,
        .59,
        .24,
        _white,
        cream,
        id: id,
        wall: .045,
        sides: 32,
      );
      for (var i = 0; i < 40; i++) {
        final a = i * 2.399, r = .47 * math.sqrt(i / 40);
        b.box(
          r * math.cos(a) - .047,
          r * math.sin(a) - .047,
          .28 + (i % 3) * .042,
          .094,
          .094,
          .048,
          _white,
          id: id,
        );
      }
      break;
    case 't046_022':
      _packet(b, id, blue, .88, 1.35);
      b.box(-.24, .13, .80, .48, .025, .12, blue, id: id);
      break;
    case 't046_023':
      _bottle(b, id, red);
      break;
    case 't046_024':
      _bottle(b, id, _cheese);
      break;
    case 't046_025':
      b.vessel(
        0,
        0,
        .05,
        .48,
        1.02,
        cream,
        _white,
        id: id,
        wall: .055,
        sides: 32,
      );
      b.cylinder(0, 0, .97, .50, .13, blue, id: id, sides: 32);
      b.box(-.32, .45, .38, .64, .04, .36, _white, id: id);
      break;
    case 't046_026':
      b.vessel(0, 0, .05, .49, .90, _ice, green, id: id, wall: .055, sides: 32);
      for (var i = 0; i < 20; i++) {
        final a = i * 2.399, r = .39 * math.sqrt(i / 20);
        b.box(
          r * math.cos(a) - .04,
          r * math.sin(a) - .04,
          .85 + (i % 3) * .035,
          .08,
          .08,
          .06,
          i.isEven ? green : _leaf,
          id: id,
        );
      }
      b.cylinder(.63, 0, .05, .32, .08, _cheese, id: id, sides: 24);
      break;
  }
  return b;
}

String? mealStudyNote(String id) => switch (id) {
  't047_022' =>
    'Regular coffee is shown in a cup; caffeine cannot be identified visually.',
  't047_023' => 'Decaffeinated coffee may look identical to regular coffee. The green packet is an example of a decaf marker, not a universal color code.',
  't047_010' => 'Soup of the day changes with the menu. This is one example.',
  _ => null,
};
void _toast(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  bool garlic = false,
}) {
  final w = garlic ? .72 : .88, d = garlic ? .36 : .75;
  final p = [
    Offset(x - w / 2, y - d / 2),
    Offset(x + w / 2, y - d / 2),
    Offset(x + w * .53, y + d * .18),
    Offset(x + w * .33, y + d * .51),
    Offset(x - w * .33, y + d * .51),
    Offset(x - w * .53, y + d * .18),
  ];
  foodPrism(b, id, p, z, .13, garlic ? _cheese : _bun, edge: roast);
  if (garlic) {
    for (var i = 0; i < 9; i++) {
      b.box(
        x - .27 + (i % 3) * .20,
        y - .12 + (i ~/ 3) * .10,
        z + .131,
        .035,
        .035,
        .012,
        green,
        id: id,
      );
    }
  } else {
    for (var i = 0; i < 5; i++) {
      foodOval(
        b,
        id,
        x - .23 + i * .11,
        y - .07,
        z + .132,
        .035,
        .025,
        .008,
        roast,
        sides: 8,
        rows: 4,
      );
    }
  }
}

void _mug(
  MeshBuilder b,
  String id,
  Color liquid, {
  bool decaf = false,
  bool tea = false,
}) {
  b.vessel(0, 0, .02, .68, .085, _white, cream, id: id, wall: .035, sides: 32);
  b.vessel(
    -.08,
    0,
    .105,
    .38,
    .60,
    _white,
    cream,
    id: id,
    wall: .05,
    sides: 32,
  );
  b.cylinder(-.08, 0, .65, .32, .026, liquid, id: id, sides: 32);
  for (var i = 0; i < 16; i++) {
    V3 p(int j) {
      final a = -math.pi / 2 + j * math.pi / 16;
      return V3(.25 + .25 * math.cos(a), 0, .405 + .22 * math.sin(a));
    }

    foodRod(b, id, p(i), p(i + 1), .052, _white);
  }
  if (decaf) {
    b.box(.48, -.27, .11, .35, .54, .045, green, id: id);
    b.box(.52, -.17, .155, .27, .27, .014, cream, id: id);
  }
  if (tea) {
    foodRod(
      b,
      id,
      const V3(-.08, .12, .67),
      const V3(-.43, .24, .72),
      .008,
      cream,
    );
    foodRod(
      b,
      id,
      const V3(-.43, .24, .72),
      const V3(-.53, .28, .18),
      .008,
      cream,
    );
    b.box(-.65, .24, .12, .23, .045, .20, _cheese, id: id);
  }
}

void _grain(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  int n, {
  bool pilaf = false,
}) {
  for (var i = 0; i < n; i++) {
    final a = i * 2.399, r = .63 * math.sqrt(i / n);
    foodOval(
      b,
      id,
      x + r * math.cos(a),
      y + r * math.sin(a),
      z + .09 * (1 - r),
      .09,
      .047,
      .035,
      pilaf && i % 5 == 0 ? green : cream,
      sides: 8,
      rows: 4,
    );
  }
}

MeshBuilder _coffeeMenu(String id) {
  final b = MeshBuilder();
  switch (id) {
    case 't047_01':
      foodPlate(b, id);
      for (var i = 0; i < 19; i++) {
        final a = i * 2.399, r = .55 * math.sqrt(i / 19);
        foodOval(
          b,
          id,
          r * math.cos(a),
          r * math.sin(a),
          .09 + (i % 3) * .04,
          .20,
          .15,
          .10,
          i.isEven ? _cheese : cream,
          sides: 12,
          rows: 6,
        );
      }
      break;
    case 't047_02':
      foodPlate(b, id);
      for (var i = 0; i < 3; i++) {
        final x = -.43 + i * .43;
        foodOval(b, id, x, 0, .08, .17, .65, .16, roast);
        for (var j = 0; j < 4; j++) {
          foodRod(
            b,
            id,
            V3(x - .10, -.38 + j * .23, .33),
            V3(x + .11, -.31 + j * .23, .33),
            .014,
            _choc,
          );
        }
      }
      break;
    case 't047_03':
      foodPlate(b, id);
      _toast(b, id, -.26, -.15, .10);
      _toast(b, id, .28, .20, .22);
      break;
    case 't047_04':
      foodPlate(b, id, radius: .96);
      b.box(-.63, -.63, .09, 1.26, 1.26, .13, _bun, id: id);
      for (var i = 0; i < 7; i++) {
        b.box(-.64 + i * .20, -.64, .22, .065, 1.28, .12, roast, id: id);
        b.box(-.64, -.64 + i * .20, .22, 1.28, .065, .12, roast, id: id);
      }
      b.box(-.17, -.13, .34, .34, .26, .09, _cheese, id: id);
      break;
    case 't047_05':
      b.cylinder(0, 0, .04, .37, .85, roast, id: id, sides: 32, topRadius: .42);
      b.cylinder(0, 0, .89, .42, .22, roast, id: id, sides: 32, topRadius: .21);
      b.cylinder(0, 0, 1.11, .21, .18, _white, id: id, sides: 24);
      b.box(-.28, .40, .35, .56, .025, .38, cream, id: id);
      for (var i = 0; i < 4; i++) {
        b.box(-.21, .43, .40 + i * .07, .42, .015, .025, _choc, id: id);
      }
      break;
    case 't047_06':
      foodPlate(b, id);
      for (var i = 0; i < 4; i++) {
        foodSlice(
          b,
          id,
          0,
          0,
          .10 + i * .10,
          .66,
          .64,
          .10,
          _bun,
          edge: roast,
          sides: 40,
        );
      }
      b.box(-.16, -.13, .50, .32, .26, .07, _cheese, id: id);
      foodRod(
        b,
        id,
        const V3(-.32, .22, .515),
        const V3(.31, .31, .515),
        .029,
        roast,
      );
      break;
    case 't047_07':
      foodPlate(b, id);
      for (var j = 0; j < 3; j++)
        for (var i = 0; i < 8; i++) {
          final x = -.66 + i * .165,
              y = -.36 + j * .32,
              z = .12 + .045 * math.sin(i * 1.8);
          b.box(x, y, z, .17, .29, .05, roast, id: id);
          b.box(x, y + .08, z + .05, .17, .055, .014, fat, id: id);
        }
      break;
    case 't047_08':
      foodPlate(b, id);
      for (final s in [-1.0, 1.0]) {
        final p = [
          Offset(s * .04, -.52),
          Offset(s * .66, -.52),
          Offset(s * .04, .52),
        ];
        foodPrism(b, id, p, .10, .13, _bun, edge: roast);
        foodPrism(b, id, p, .23, .075, _cheese, edge: _cheese);
        foodPrism(b, id, p, .305, .13, _bun, edge: roast);
      }
      break;
    case 't047_09':
      _salad(b, id);
      for (var i = 0; i < 5; i++) {
        final a = i * math.pi * 2 / 5;
        b.box(
          .44 * math.cos(a) - .10,
          .44 * math.sin(a) - .07,
          .41,
          .20,
          .14,
          .07,
          i.isEven ? meatRed : _cheese,
          id: id,
        );
      }
      for (final x in [-.18, .18]) {
        foodOval(b, id, x, .10, .40, .15, .23, .085, _white);
        foodOval(b, id, x, .10, .55, .09, .12, .035, _cheese);
      }
      break;
    case 't047_010':
      b.vessel(
        0,
        0,
        .06,
        .70,
        .34,
        _white,
        cream,
        id: id,
        wall: .05,
        sides: 32,
      );
      b.cylinder(0, 0, .36, .63, .018, orange, id: id, sides: 32);
      for (var i = 0; i < 12; i++) {
        final a = i * 2.399, r = .51 * math.sqrt(i / 12);
        b.box(
          r * math.cos(a) - .045,
          r * math.sin(a) - .045,
          .379,
          .09,
          .09,
          .045,
          i.isEven ? green : _cheese,
          id: id,
        );
      }
      break;
    case 't047_011':
      foodPlate(b, id);
      for (var i = 0; i < 15; i++) {
        final a = i * 2.399, r = .44 * math.sqrt(i / 15);
        foodOval(
          b,
          id,
          r * math.cos(a),
          r * math.sin(a),
          .10 + (1 - r) * .15,
          .24,
          .20,
          .13,
          cream,
          sides: 12,
          rows: 6,
        );
      }
      foodSlice(b, id, 0, 0, .46, .24, .20, .025, roast, edge: roast);
      break;
    case 't047_012':
      foodPlate(b, id, radius: 1.02);
      foodOval(b, id, 0, -.10, .10, .59, .63, .39, roast);
      for (final s in [-1.0, 1.0]) {
        foodOval(b, id, s * .46, -.02, .16, .21, .38, .20, roast);
        foodOval(b, id, s * .36, .36, .13, .23, .40, .23, roast);
        foodRod(
          b,
          id,
          V3(s * .36, .60, .30),
          V3(s * .44, .83, .20),
          .065,
          cream,
        );
      }
      break;
    case 't047_013':
      foodPlate(b, id);
      foodPrism(
        b,
        id,
        const [
          Offset(-.58, -.38),
          Offset(.28, -.49),
          Offset(.67, -.12),
          Offset(.50, .40),
          Offset(-.28, .48),
          Offset(-.65, .10),
        ],
        .10,
        .22,
        roast,
        edge: _choc,
      );
      for (var i = 0; i < 5; i++) {
        foodRod(
          b,
          id,
          V3(-.42 + i * .19, -.28, .324),
          V3(-.25 + i * .19, .24, .324),
          .016,
          _choc,
        );
      }
      break;
    case 't047_014':
      foodPlate(b, id);
      foodOval(b, id, 0, 0, .10, .69, .44, .31, roast);
      foodPrism(
        b,
        id,
        const [
          Offset(-.48, 0),
          Offset(0, -.24),
          Offset(.48, 0),
          Offset(0, .24),
        ],
        .54,
        .045,
        cream,
        edge: cream,
      );
      b.box(-.16, -.12, .59, .32, .24, .07, _cheese, id: id);
      for (var i = 0; i < 5; i++) {
        b.box(-.31 + i * .12, .13, .59, .05, .025, .012, green, id: id);
      }
      break;
    case 't047_015':
      foodPlate(b, id);
      for (var i = 0; i < 18; i++) {
        final x = -.54 + (i % 6) * .21,
            y = -.36 + (i ~/ 6) * .28,
            z = .11 + (i % 4) * .055;
        for (var j = 0; j < 8; j++) {
          V3 p(int k) {
            final a = k * math.pi / 4;
            return V3(
              x + .14 * math.cos(a),
              y + .14 * math.sin(a),
              z + .025 * k,
            );
          }

          foodRod(b, id, p(j), p(j + 1), .029, _cheese, sides: 8);
        }
      }
      for (var i = 0; i < 4; i++) {
        foodOval(
          b,
          id,
          -.31 + i * .21,
          .02,
          .37,
          .16,
          .15,
          .06,
          red,
          sides: 12,
          rows: 5,
        );
      }
      break;
    case 't047_016':
      foodPlate(b, id);
      _toast(b, id, -.28, -.25, .10, garlic: true);
      _toast(b, id, .20, .04, .18, garlic: true);
      _toast(b, id, -.10, .30, .25, garlic: true);
      break;
    case 't047_018':
      foodPlate(b, id);
      _grain(b, id, 0, 0, .10, 62, pilaf: true);
      break;
    case 't047_019':
      final p = const [Offset(-.58, -.45), Offset(.62, -.45), Offset(.03, .64)];
      for (var i = 0; i < 3; i++) {
        foodPrism(b, id, p, .08 + i * .19, .13, _bun, edge: roast);
        foodPrism(b, id, p, .21 + i * .19, .06, _pink, edge: _pink);
      }
      foodOval(b, id, .02, -.09, .65, .15, .14, .09, _white);
      break;
    case 't047_020':
      b.vessel(
        0,
        0,
        .04,
        .62,
        .30,
        _white,
        cream,
        id: id,
        wall: .04,
        sides: 32,
      );
      foodOval(b, id, 0, 0, .17, .56, .55, .25, _choc);
      foodOval(b, id, 0, 0, .66, .13, .13, .09, _white);
      break;
    case 't047_021':
      final p = const [
        Offset(0, .67),
        Offset(-.66, -.42),
        Offset(-.42, -.64),
        Offset(0, -.72),
        Offset(.42, -.64),
        Offset(.66, -.42),
      ];
      foodPrism(b, id, p, .05, .10, _bun, edge: roast);
      foodPrism(b, id, p, .15, .21, red, edge: red);
      for (var i = 0; i < 5; i++) {
        final y = -.52 + i * .21, w = .59 * (1 - (y + .52) / 1.35);
        b.box(-w, y, .36, w * 2, .09, .05, _bun, id: id);
      }
      for (var i = 0; i < 4; i++) {
        final x = -.36 + i * .24;
        b.box(x, -.54, .41, .075, .80 - .25 * x.abs(), .045, _bun, id: id);
      }
      break;
    case 't047_022':
      _mug(b, id, _choc);
      break;
    case 't047_023':
      _mug(b, id, _choc, decaf: true);
      break;
    case 't047_024':
      _mug(b, id, roast, tea: true);
      break;
  }
  return b;
}
