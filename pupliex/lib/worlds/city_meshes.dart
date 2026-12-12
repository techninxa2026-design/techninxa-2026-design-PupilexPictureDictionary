import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'mesh_world.dart';
import 'food_geometry.dart';

/// Original miniature urban scenes. All storefront contents are geometric,
/// not reproductions of brands or source artwork.
const cityStreetIds = <String>{
  't066_01',
  't066_02',
  't066_03',
  't066_04',
  't066_05',
  't066_06',
  't066_07',
  't066_08',
  't066_09',
  't066_010',
  't066_011',
  't066_012',
  't066_013',
  't066_014',
  't066_015',
  't066_116',
  't066_117',
  't066_118',
  't066_119',
  't066_120',
  't066_121',
  't066_122',
  't066_123',
  't066_124',
  't066_125',
  't066_126',
  't066_127',
  't066_128',
  't066_129',
};
const intersectionIds = <String>{
  't067_01',
  't067_02',
  't067_03',
  't067_04',
  't067_05',
  't067_06',
  't067_07',
  't067_08',
  't067_09',
  't067_010',
  't067_011',
  't067_012',
  't067_013',
  't067_014',
  't067_015',
  't067_116',
  't067_117',
  't067_118',
  't067_119',
  't067_120',
  't067_121',
  't067_123',
  't067_124',
  't067_125',
  't067_126',
  't067_127',
  't067_128',
  't067_129',
  't067_130',
  't067_131',
};
const mallIds = <String>{
  't068_01',
  't068_02',
  't068_03',
  't068_04',
  't068_05',
  't068_06',
  't068_07',
  't068_08',
  't068_09',
  't068_010',
  't068_011',
  't068_012',
  't068_113',
  't068_114',
  't068_115',
  't068_116',
  't068_117',
  't068_118',
  't068_119',
  't068_120',
  't068_121',
  't068_122',
};
const cityIds = <String>{...cityStreetIds, ...intersectionIds, ...mallIds};
List<MeshFace> cityFaces(String id) => cityIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_city(id).faces),
      )
    : const [];
const _wall = Color(0xffeee3d0),
    _stone = Color(0xffa9b5bc),
    _road = Color(0xff4d5762),
    _glass = Color(0xff78b1c6),
    _green = Color(0xff609b70),
    _wood = Color(0xffab815d),
    _red = Color(0xffc25d55),
    _gold = Color(0xffe0b65d),
    _navy = Color(0xff426781),
    _white = Color(0xfff5f3e8),
    _ink = Color(0xff344550),
    _pink = Color(0xffcc8ca3),
    _purple = Color(0xff8b7fb0),
    _skin = Color(0xffdbb297);
void _rod(MeshBuilder b, String id, V3 a, V3 z, double r, Color c) =>
    foodRod(b, id, a, z, r, c, sides: 12);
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
) => foodOval(b, id, x, y, z - rz, rx, ry, rz, c, sides: 12, rows: 6);
void _ground(
  MeshBuilder b,
  String id, {
  double w = 3.0,
  double d = 2.1,
  Color c = _stone,
}) => b.box(-w / 2, -d / 2, 0, w, d, .08, c, id: id);
void _place(
  MeshBuilder b,
  MeshBuilder p,
  String id,
  double x,
  double y,
  double z, {
  double s = 1,
  double yaw = 0,
}) {
  for (final f in p.faces) {
    b.face(
      f.vertices
          .map(
            (v) => V3(
              x + s * (v.x * math.cos(yaw) - v.y * math.sin(yaw)),
              y + s * (v.x * math.sin(yaw) + v.y * math.cos(yaw)),
              z + s * v.z,
            ),
          )
          .toList(),
      f.color,
      id: id,
    );
  }
}

void _tree(MeshBuilder b, String id, double x, double y, {double s = 1}) {
  b.cylinder(x, y, .08, .055 * s, .58 * s, _wood, id: id, sides: 10);
  _oval(b, id, x, y, .70 * s + .08, .30 * s, .26 * s, .39 * s, _green);
}

void _person(
  MeshBuilder b,
  String id,
  double x,
  double y, {
  double z = .08,
  double s = 1,
  Color c = _navy,
}) {
  _oval(b, id, x, y, z + 1.12 * s, .14 * s, .13 * s, .17 * s, _skin);
  _oval(b, id, x, y - .02 * s, z + 1.25 * s, .14 * s, .13 * s, .065 * s, _ink);
  _oval(b, id, x, y, z + .77 * s, .19 * s, .12 * s, .23 * s, c);
  for (final q in [-1.0, 1.0]) {
    _rod(
      b,
      id,
      V3(x + q * .14 * s, y, z + .90 * s),
      V3(x + q * .25 * s, y + .04 * s, z + .64 * s),
      .048 * s,
      c,
    );
    _oval(
      b,
      id,
      x + q * .25 * s,
      y + .04 * s,
      z + .61 * s,
      .052 * s,
      .045 * s,
      .060 * s,
      _skin,
    );
    _rod(
      b,
      id,
      V3(x + q * .08 * s, y, z + .56 * s),
      V3(x + q * .09 * s, y, z + .11 * s),
      .055 * s,
      _ink,
    );
    _oval(
      b,
      id,
      x + q * .09 * s,
      y + .05 * s,
      z + .07 * s,
      .077 * s,
      .13 * s,
      .06 * s,
      _ink,
    );
  }
}

void _window(
  MeshBuilder b,
  String id,
  double x,
  double z,
  double w,
  double h, {
  double y = .62,
}) {
  b.box(x - w / 2, y, z, w, .05, h, _navy, id: id);
  b.box(
    x - w / 2 + .035,
    y + .051,
    z + .035,
    w - .07,
    .02,
    h - .07,
    _glass,
    id: id,
  );
  b.box(x - .012, y + .073, z, .024, .015, h, _white, id: id);
}

void _door(
  MeshBuilder b,
  String id,
  double x, {
  double y = .64,
  double z = .08,
  double h = .84,
  double w = .40,
}) {
  b.box(x - w / 2, y, z, w, .075, h, _wood, id: id);
  b.box(
    x - w / 2 + .04,
    y + .076,
    z + .12,
    w - .08,
    .018,
    h - .18,
    _glass,
    id: id,
  );
  _oval(b, id, x + w * .36, y + .10, z + h * .45, .028, .018, .028, _gold);
}

void _roof(
  MeshBuilder b,
  String id,
  double w,
  double d,
  double z,
  Color c, {
  double h = .38,
}) {
  final p = [
    V3(-w / 2, -d / 2, z),
    V3(w / 2, -d / 2, z),
    V3(w / 2, -d / 2, z + h),
    V3(-w / 2, -d / 2, z + h),
  ];
  b.face([p[0], p[1], V3(0, -d / 2, z + h)], c, id: id);
  b.face(
    [V3(-w / 2, d / 2, z), V3(0, d / 2, z + h), V3(w / 2, d / 2, z)],
    c,
    id: id,
  );
  b.face(
    [p[0], V3(0, -d / 2, z + h), V3(0, d / 2, z + h), V3(-w / 2, d / 2, z)],
    c,
    id: id,
  );
  b.face(
    [p[1], V3(w / 2, d / 2, z), V3(0, d / 2, z + h), V3(0, -d / 2, z + h)],
    c,
    id: id,
  );
}

void _cross(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double s,
  Color c,
) {
  b.box(x - .24 * s, y, z - .055 * s, .48 * s, .04, .11 * s, c, id: id);
  b.box(x - .055 * s, y, z - .24 * s, .11 * s, .04, .48 * s, c, id: id);
}

void _car(
  MeshBuilder b,
  String id, {
  Color c = _red,
  double length = 1.18,
  double height = .52,
  int kind = 0,
}) {
  final l = length / 2;
  b.box(-l, -.30, .18, length, .60, .27, c, id: id);
  if (kind == 1 || kind == 2) {
    b.box(-l + .04, -.29, .45, length - .08, .58, height, c, id: id);
    for (var i = 0; i < (kind == 1 ? 5 : 3); i++) {
      final x = -l + .10 + i * (length - .16) / (kind == 1 ? 5 : 3);
      b.box(
        x,
        .292,
        .52,
        (length - .24) / (kind == 1 ? 5 : 3),
        .02,
        height * .48,
        _glass,
        id: id,
      );
    }
  } else {
    final p = [
      const V3(-.34, -.25, .45),
      const V3(.35, -.25, .45),
      const V3(.21, -.25, .71),
      const V3(-.20, -.25, .71),
    ];
    final q = p.map((v) => V3(v.x, .25, v.z)).toList();
    b.face(p, c, id: id);
    b.face(q, c, id: id);
    for (var i = 0; i < 4; i++) {
      b.face(
        [p[i], p[(i + 1) % 4], q[(i + 1) % 4], q[i]],
        i == 1 || i == 3 ? _glass : c,
        id: id,
      );
    }
    b.box(-.18, .252, .49, .36, .02, .16, _glass, id: id);
  }
  for (final x in [-l * .69, l * .69])
    for (final y in [-.33, .33]) {
      _rod(b, id, V3(x, y - .045, .18), V3(x, y + .045, .18), .17, _ink);
      _rod(b, id, V3(x, y - .052, .18), V3(x, y + .052, .18), .085, _stone);
    }
  for (final y in [-.19, .19]) {
    b.box(l, y - .055, .27, .028, .11, .10, _gold, id: id);
  }
}

void _bench(MeshBuilder b, String id, double x, double y, {double s = 1}) {
  b.box(
    x - .38 * s,
    y - .13 * s,
    .35 * s + .08,
    .76 * s,
    .26 * s,
    .07 * s,
    _wood,
    id: id,
  );
  b.box(
    x - .38 * s,
    y - .15 * s,
    .55 * s + .08,
    .76 * s,
    .05 * s,
    .18 * s,
    _wood,
    id: id,
  );
  for (final q in [-1.0, 1.0]) {
    _rod(
      b,
      id,
      V3(x + q * .29 * s, y, .08),
      V3(x + q * .29 * s, y, .35 * s + .08),
      .03 * s,
      _ink,
    );
  }
}

void _lamp(MeshBuilder b, String id, double x, double y, {double s = 1}) {
  b.cylinder(x, y, .08, .10 * s, .10 * s, _stone, id: id, sides: 16);
  _rod(b, id, V3(x, y, .18 * s), V3(x, y, 1.80 * s), .032 * s, _ink);
  _rod(b, id, V3(x, y, 1.80 * s), V3(x + .36 * s, y, 1.80 * s), .033 * s, _ink);
  _oval(b, id, x + .36 * s, y, 1.76 * s, .18 * s, .12 * s, .075 * s, _gold);
}

void _fountain(MeshBuilder b, String id) {
  b.vessel(0, 0, .08, .84, .27, _stone, _glass, id: id, wall: .08, sides: 36);
  b.cylinder(0, 0, .34, .16, .55, _stone, id: id, sides: 24);
  b.vessel(0, 0, .77, .39, .12, _stone, _glass, id: id, wall: .045, sides: 28);
  for (var i = 0; i < 8; i++) {
    final a = i * math.pi / 4;
    final p = [
      for (var j = 0; j <= 10; j++)
        V3(
          .67 * j / 10 * math.cos(a),
          .67 * j / 10 * math.sin(a),
          .89 + .38 * math.sin(j * math.pi / 10) - .53 * j / 10,
        ),
    ];
    for (var j = 0; j < p.length - 1; j++) {
      _rod(b, id, p[j], p[j + 1], .013, _glass);
    }
  }
}

void _shelf(
  MeshBuilder b,
  String id, {
  double x = 0,
  double y = .27,
  double z = .16,
  double w = 1.70,
}) {
  for (final dx in [-w / 2, w / 2 - .06]) {
    b.box(x + dx, y - .10, z, .06, .31, 1.14, _wood, id: id);
  }
  for (var j = 0; j < 3; j++) {
    b.box(x - w / 2, y - .10, z + j * .40, w, .31, .055, _wood, id: id);
  }
}

void _cup(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double s = 1,
}) {
  b.vessel(
    x,
    y,
    z,
    .14 * s,
    .24 * s,
    _white,
    _wood,
    id: id,
    wall: .024 * s,
    sides: 20,
  );
  for (var i = 0; i < 16; i++) {
    V3 p(int j) {
      final a = j * math.pi / 8;
      return V3(
        x + .14 * s + .075 * s * math.cos(a),
        y,
        z + .13 * s + .08 * s * math.sin(a),
      );
    }

    _rod(b, id, p(i), p(i + 1), .016 * s, _white);
  }
}

void _bread(MeshBuilder b, String id, double x, double y, double z) {
  _oval(b, id, x, y, z + .10, .20, .12, .10, _wood);
  for (var i = 0; i < 3; i++) {
    _rod(
      b,
      id,
      V3(x - .12 + i * .10, y - .06, z + .19),
      V3(x - .07 + i * .10, y + .06, z + .19),
      .012,
      _gold,
    );
  }
}

void _book(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  Color c, {
  double w = .15,
  double h = .30,
}) {
  b.box(x, y, z, w, .19, h, c, id: id);
  b.box(x + .025, y + .191, z + .035, w - .05, .015, h - .07, _white, id: id);
}

void _flower(MeshBuilder b, String id, double x, double y, double z, Color c) {
  _rod(b, id, V3(x, y, z), V3(x, y, z + .37), .014, _green);
  for (var i = 0; i < 5; i++) {
    final a = i * math.pi * 2 / 5;
    _oval(
      b,
      id,
      x + .063 * math.cos(a),
      y,
      z + .37 + .063 * math.sin(a),
      .045,
      .038,
      .045,
      c,
    );
  }
  _oval(b, id, x, y + .028, z + .37, .037, .025, .037, _gold);
}

void _shop(MeshBuilder b, String id, String type, Color accent) {
  _ground(b, id, w: 2.66, d: 1.95);
  // Open-front storefront with actual inventory inside.
  b.box(-1.13, -.67, .08, 2.26, .14, 1.48, _wall, id: id);
  for (final x in [-1.13, 1.02]) {
    b.box(x, -.53, .08, .11, 1.13, 1.48, _wall, id: id);
  }
  b.box(-1.18, -.70, 1.56, 2.36, 1.36, .11, accent, id: id);
  b.box(-1.13, .60, 1.29, 2.26, .14, .29, accent, id: id);
  // Striped awning and counter.
  for (var i = 0; i < 10; i++) {
    b.box(
      -1.13 + i * .226,
      .70,
      1.27,
      .226,
      .31,
      .07,
      i.isEven ? accent : _white,
      id: id,
    );
  }
  if (type == 'cafe' || type == 'food' || type == 'ice' || type == 'donut') {
    b.box(-.95, -.24, .08, 1.90, .42, .54, _wood, id: id);
    b.box(-1.0, -.29, .62, 2.0, .52, .07, _white, id: id);
    for (var i = 0; i < 4; i++) {
      final x = -.66 + i * .43;
      if (type == 'cafe') {
        _cup(b, id, x, .01, .69, s: .95);
      } else if (type == 'food') {
        _oval(b, id, x, .01, .77, .16, .13, .065, _wood);
        _oval(b, id, x, .01, .83, .16, .13, .025, _green);
        _oval(b, id, x, .01, .88, .16, .13, .06, _gold);
      } else if (type == 'donut')
        b.vessel(
          x,
          0,
          .70,
          .15,
          .09,
          _wood,
          _pink,
          id: id,
          wall: .07,
          sides: 20,
        );
      else {
        b.cylinder(
          x,
          0,
          .69,
          .075,
          .24,
          _wood,
          id: id,
          sides: 16,
          topRadius: .14,
        );
        _oval(b, id, x, 0, .97, .13, .13, .13, [_pink, _white, _gold][i % 3]);
      }
    }
    _person(b, id, .72, -.42, s: .60, c: accent);
  } else if (type == 'furniture') {
    _bench(b, id, -.53, .03, s: 1.3);
    b.box(.21, -.18, .08, .69, .64, .53, _wood, id: id);
    b.box(.16, -.23, .61, .79, .74, .08, _white, id: id);
  } else if (type == 'barber' || type == 'hair' || type == 'nail') {
    b.cylinder(0, 0, .08, .34, .09, _stone, id: id, sides: 24);
    b.cylinder(0, 0, .17, .07, .30, _stone, id: id, sides: 20);
    b.box(-.27, -.22, .47, .54, .44, .12, _navy, id: id);
    b.box(-.27, -.25, .59, .54, .07, .49, _navy, id: id);
    b.box(-.81, -.49, .74, .50, .025, .63, _glass, id: id);
    if (type == 'barber') {
      b.cylinder(.88, .38, .12, .08, 1.14, _white, id: id, sides: 20);
      for (var i = 0; i < 8; i++) {
        b.cylinder(
          .88,
          .38,
          .18 + i * .13,
          .087,
          .045,
          i.isEven ? _red : _navy,
          id: id,
          sides: 20,
        );
      }
    }
    if (type == 'nail') {
      b.box(.36, -.18, .08, .54, .43, .63, _wood, id: id);
      for (var i = 0; i < 4; i++) {
        b.cylinder(.42 + i * .10, .06, .71, .04, .12, _pink, id: id, sides: 10);
        b.cylinder(.42 + i * .10, .06, .83, .025, .06, _ink, id: id, sides: 10);
      }
    }
    if (type == 'hair') _person(b, id, .76, -.16, s: .70, c: _pink);
  } else if (type == 'laundry' || type == 'dryclean') {
    for (var i = 0; i < 3; i++) {
      final x = -.69 + i * .69;
      if (type == 'laundry') {
        b.box(x - .29, -.26, .08, .58, .58, .82, _white, id: id);
        _rod(b, id, V3(x, .32, .51), V3(x, .36, .51), .19, _stone);
        _rod(b, id, V3(x, .362, .51), V3(x, .38, .51), .15, _glass);
      } else {
        _rod(b, id, V3(x, -.10, .32), V3(x, -.10, 1.10), .03, _stone);
        b.box(
          x - .20,
          -.16,
          .39,
          .40,
          .13,
          .52,
          [_navy, _pink, _green][i],
          id: id,
        );
        for (final q in [-1.0, 1.0]) {
          b.box(
            x + q * .20 - .05,
            -.16,
            .65,
            .10,
            .13,
            .25,
            [_navy, _pink, _green][i],
            id: id,
          );
        }
      }
    }
    if (type == 'dryclean') {
      _rod(
        b,
        id,
        const V3(-.90, -.10, 1.17),
        const V3(.90, -.10, 1.17),
        .03,
        _stone,
      );
    }
  } else {
    _shelf(b, id, y: -.12);
    for (var j = 0; j < 3; j++)
      for (var i = 0; i < 5; i++) {
        final x = -.67 + i * .30,
            z = .22 + j * .40,
            c = [accent, _gold, _green, _pink, _navy][(i + j) % 5];
        switch (type) {
          case 'bakery':
            _bread(b, id, x, .02, z);
            break;
          case 'library':
          case 'books':
          case 'news':
          case 'cards':
          case 'video':
            _book(
              b,
              id,
              x - .07,
              -.05,
              z,
              c,
              w: .16,
              h: type == 'news' ? .25 : .30,
            );
            break;
          case 'hardware':
            _rod(b, id, V3(x, 0, z + .04), V3(x, 0, z + .28), .028, _stone);
            b.box(x - .10, -.05, z + .25, .20, .10, .07, _ink, id: id);
            break;
          case 'pharmacy':
            b.cylinder(x, 0, z, .08, .21, c, id: id, sides: 16);
            b.cylinder(x, 0, z + .21, .08, .06, _white, id: id, sides: 16);
            break;
          case 'photo':
          case 'electronics':
            b.box(x - .12, -.04, z, .24, .12, .20, _ink, id: id);
            b.box(x - .10, .084, z + .025, .20, .01, .15, _glass, id: id);
            if (type == 'photo') {
              _rod(
                b,
                id,
                V3(x, .09, z + .11),
                V3(x, .16, z + .11),
                .062,
                _stone,
              );
            }
            break;
          case 'jewelry':
            for (var k = 0; k < 12; k++) {
              final a = k * math.pi / 6, q = (k + 1) * math.pi / 6;
              _rod(
                b,
                id,
                V3(x + .083 * math.cos(a), .08, z + .14 + .10 * math.sin(a)),
                V3(x + .083 * math.cos(q), .08, z + .14 + .10 * math.sin(q)),
                .014,
                _gold,
              );
            }
            break;
          case 'music':
            _oval(b, id, x, 0, z + .10, .083, .055, .10, _wood);
            _rod(b, id, V3(x, 0, z + .14), V3(x, 0, z + .33), .023, _wood);
            break;
          case 'candy':
            for (var k = 0; k < 3; k++) {
              _oval(
                b,
                id,
                x - .065 + k * .065,
                .04,
                z + .07,
                .034,
                .036,
                .036,
                c,
              );
            }
            break;
          case 'toys':
            _oval(b, id, x, 0, z + .12, .10, .07, .11, c);
            _oval(b, id, x, 0, z + .26, .078, .064, .065, _gold);
            break;
          case 'pet':
            b.box(x - .12, -.08, z, .24, .17, .20, _glass, id: id);
            _oval(b, id, x, .02, z + .11, .07, .035, .043, _gold);
            break;
          case 'optics':
            for (final q in [-1.0, 1.0]) {
              _rod(
                b,
                id,
                V3(x + q * .055, .04, z + .14),
                V3(x + q * .055, .065, z + .14),
                .048,
                _glass,
              );
            }
            _rod(
              b,
              id,
              V3(x - .11, .066, z + .14),
              V3(x + .11, .066, z + .14),
              .009,
              _ink,
            );
            break;
          case 'travel':
            b.box(x - .11, -.04, z, .22, .08, .28, _white, id: id);
            _oval(b, id, x, .052, z + .16, .075, .016, .09, _glass);
            break;
          case 'shoes':
            _oval(b, id, x, .06, z + .065, .11, .16, .065, c);
            _oval(b, id, x, -.025, z + .13, .095, .095, .075, c);
            break;
          case 'florist':
            b.cylinder(x, 0, z, .074, .12, _wood, id: id, sides: 12);
            _flower(b, id, x, 0, z + .09, c);
            break;
          case 'maternity':
          case 'department':
            b.box(x - .085, -.05, z, .17, .13, .29, c, id: id);
            for (final q in [-1.0, 1.0]) {
              b.box(
                x + q * .095 - .035,
                -.05,
                z + .18,
                .07,
                .13,
                .08,
                c,
                id: id,
              );
            }
            break;
          case 'market':
            _oval(b, id, x, .05, z + .09, .09, .075, .09, c);
            break;
          default:
            b.box(x - .09, -.05, z, .18, .16, .25, c, id: id);
            b.box(x - .065, .112, z + .09, .13, .015, .08, _white, id: id);
        }
      }
  }
  if (type == 'pharmacy') _cross(b, id, 0, .75, 1.44, .48, _white);
}

void _building(MeshBuilder b, String id, int kind) {
  _ground(b, id, w: 2.8, d: 2.1);
  final floors = kind == 124
      ? 4
      : kind == 125
      ? 7
      : kind == 5
      ? 3
      : kind == 122
      ? 2
      : 2;
  final h = .66 * floors,
      c = kind == 7
          ? _white
          : kind == 119
          ? _stone
          : _wall;
  b.box(-1.02, -.58, .08, 2.04, 1.20, h, c, id: id);
  for (var j = 0; j < floors; j++)
    for (var i = 0; i < 3; i++) {
      if (j == 0 && i == 1) continue;
      _window(b, id, -.68 + i * .68, .20 + j * .66, .43, .42);
    }
  _door(b, id, 0, h: .56);
  if (kind == 1) {
    b.box(-.88, .66, .08, 1.76, .07, .77, _red, id: id);
    for (var j = 0; j < 7; j++) {
      b.box(-.85, .734, .12 + j * .095, 1.70, .014, .023, _stone, id: id);
    }
    final p = MeshBuilder();
    _car(p, id, c: _red, kind: 2, length: 1.40, height: .36);
    _place(b, p, id, 0, .92, .07, s: .54);
  } else if (kind == 3 || kind == 117 || kind == 118 || kind == 128) {
    for (final x in [-.82, -.28, .28, .82]) {
      b.cylinder(x, .75, .08, .065, .99, _white, id: id, sides: 16);
    }
    b.face(
      [
        const V3(-1.10, .79, 1.07),
        const V3(1.10, .79, 1.07),
        const V3(0, .79, 1.53),
      ],
      _stone,
      id: id,
    );
    if (kind == 3) {
      b.vessel(
        0,
        .85,
        1.15,
        .16,
        .07,
        _gold,
        _gold,
        id: id,
        wall: .04,
        sides: 24,
      );
    }
    if (kind == 117) {
      b.cylinder(0, -.1, h + .08, .035, .54, _ink, id: id, sides: 12);
    }
    if (kind == 118) {
      _rod(
        b,
        id,
        const V3(-.30, .84, 1.31),
        const V3(.30, .84, 1.31),
        .017,
        _gold,
      );
      for (final x in [-.30, .30]) {
        b.vessel(
          x,
          .84,
          1.14,
          .11,
          .04,
          _gold,
          _gold,
          id: id,
          wall: .02,
          sides: 16,
        );
      }
    }
    if (kind == 128)
      for (var i = 0; i < 4; i++) {
        _book(b, id, -.33 + i * .17, .86, 1.10, _navy, w: .14, h: .20);
      }
  } else if (kind == 7) {
    _cross(b, id, 0, .67, h - .19, .64, _red);
  } else if (kind == 119) {
    b.face(
      [
        V3(-.19, .68, h - .06),
        V3(.19, .68, h - .06),
        V3(.16, .68, h - .43),
        V3(0, .68, h - .56),
        V3(-.16, .68, h - .43),
      ],
      _navy,
      id: id,
    );
  } else if (kind == 129) {
    b.box(-.35, .67, h - .44, .70, .06, .34, _blueCity, id: id);
    b.face(
      [V3(-.35, .735, h - .10), V3(0, .735, h - .30), V3(.35, .735, h - .10)],
      _white,
      id: id,
    );
  } else if (kind == 127) {
    _roof(b, id, 2.25, 1.32, h + .08, _red);
    b.box(-.16, .64, h - .28, .32, .04, .19, _gold, id: id);
  } else if (kind == 10 || kind == 11) {
    b.box(-.93, .66, .80, 1.86, .27, .22, _red, id: id);
    for (var i = 0; i < 8; i++) {
      _oval(b, id, -.81 + i * .23, .95, .91, .04, .023, .04, _gold);
    }
    if (kind == 10) {
      for (final x in [-.44, .44]) {
        _oval(b, id, x, .68, 1.22, .18, .025, .14, _gold);
      }
    } else {
      b.box(-.30, .68, 1.12, .60, .04, .27, _ink, id: id);
    }
  } else if (kind == 121) {
    for (final x in [-.60, .60]) {
      _rod(b, id, V3(x - .20, .81, 1.12), V3(x + .20, .81, 1.12), .035, _ink);
      for (final q in [-1.0, 1.0]) {
        _rod(
          b,
          id,
          V3(x + q * .21, .81, 1.02),
          V3(x + q * .21, .81, 1.22),
          .065,
          _stone,
        );
      }
    }
  } else if (kind == 122 || kind == 5) {
    _bench(b, id, .71, .92, s: .65);
    b.box(-.40, .66, h - .16, .80, .06, .16, _gold, id: id);
    if (kind == 122) {
      final p = MeshBuilder();
      _car(p, id, c: _navy);
      _place(b, p, id, -.66, .87, .08, s: .48);
    }
  } else if (kind == 126) {
    for (var j = 0; j < 3; j++) {
      b.box(-.97, .65, .16 + j * .44, 1.94, .06, .32, _ink, id: id);
      for (var i = 0; i < 3; i++) {
        final p = MeshBuilder();
        _car(p, id, c: [_red, _navy, _gold][i]);
        _place(b, p, id, -.65 + i * .65, .72, .17 + j * .44, s: .35);
      }
    }
  } else if (kind == 124 || kind == 125) {
    b.box(-.43, -.36, h + .08, .86, .72, .19, _stone, id: id);
  }
}

const _blueCity = Color(0xff557eaf);
void _worship(MeshBuilder b, String id, int kind) {
  _ground(b, id);
  b.box(-.89, -.60, .08, 1.78, 1.20, 1.05, _wall, id: id);
  _door(b, id, 0, h: .76);
  for (final x in [-.57, .57]) {
    _window(b, id, x, .40, .26, .58);
  }
  if (kind == 123) {
    _oval(b, id, 0, 0, 1.32, .65, .55, .42, _green);
    b.cylinder(.93, -.38, .08, .16, 1.95, _wall, id: id, sides: 20);
    b.cylinder(.93, -.38, 1.60, .23, .10, _gold, id: id, sides: 20);
    b.cylinder(
      .93,
      -.38,
      2.03,
      .18,
      .26,
      _green,
      id: id,
      sides: 20,
      topRadius: .025,
    );
  } else {
    _roof(b, id, 1.96, 1.33, 1.13, _wood);
    if (kind == 6) {
      b.box(-.19, -.53, 1.13, .38, .42, .63, _wall, id: id);
      b.cylinder(
        0,
        -.32,
        1.76,
        .28,
        .49,
        _wood,
        id: id,
        sides: 4,
        topRadius: .015,
      );
      _cross(b, id, 0, -.32, 2.36, .49, _gold);
    } else {
      for (var j = 0; j < 2; j++) {
        final p = [
          for (var i = 0; i < 3; i++)
            V3(
              .19 * math.cos(i * math.pi * 2 / 3 + j * math.pi / 3),
              .67,
              1.35 + .19 * math.sin(i * math.pi * 2 / 3 + j * math.pi / 3),
            ),
        ];
        for (var i = 0; i < 3; i++) {
          _rod(b, id, p[i], p[(i + 1) % 3], .017, _navy);
        }
      }
    }
  }
}

void _roadScene(MeshBuilder b, String id, int kind) {
  _ground(b, id, c: _road);
  if (kind == 5) {
    for (final x in [-.75, .75]) {
      b.box(x - .025, -.78, .085, .05, 1.56, .015, _white, id: id);
    }
    b.box(-.75, -.78, .085, 1.50, .05, .015, _white, id: id);
    final p = MeshBuilder();
    _car(p, id, c: _navy);
    _place(b, p, id, 0, 0, .085, s: .86, yaw: math.pi / 2);
  } else if (kind == 8) {
    for (var i = 0; i < 7; i++) {
      b.box(-1.30 + i * .37, -.30, .085, .25, .60, .015, _white, id: id);
    }
    _person(b, id, 0, 0, s: .80, c: _red);
  } else if (kind == 9) {
    for (var i = 0; i < 4; i++) {
      b.box(-1.35 + i * .73, -.035, .085, .44, .07, .012, _gold, id: id);
    }
    final p = MeshBuilder();
    _car(p, id);
    _place(b, p, id, .55, .38, .08, s: .76);
  } else if (kind == 10 || kind == 126) {
    b.box(-1.50, -1.05, .08, 3.0, .57, .16, _stone, id: id);
    for (var i = 0; i < 7; i++) {
      b.box(
        -1.48 + i * .42,
        -.48,
        .08,
        .40,
        .10,
        .15,
        kind == 10 ? _gold : _stone,
        id: id,
      );
    }
    if (kind == 126) {
      _person(b, id, -.50, -.75, s: .70);
      _tree(b, id, .93, -.74, s: .65);
    }
  } else {
    b.box(-1.5, -1.05, .08, 1.48, 1.07, .14, _stone, id: id);
    for (var i = 0; i < 4; i++) {
      b.box(.15 + i * .30, -.02, .085, .19, .36, .014, _white, id: id);
    }
    _lamp(b, id, -.17, -.18, s: .80);
  }
}

void _traffic(MeshBuilder b, String id) {
  b.cylinder(0, 0, .05, .18, .12, _stone, id: id, sides: 24);
  _rod(b, id, const V3(0, 0, .17), const V3(0, 0, 1.40), .045, _ink);
  b.box(-.21, -.16, 1.07, .42, .32, .86, _ink, id: id);
  for (var i = 0; i < 3; i++) {
    _rod(
      b,
      id,
      V3(0, .16, 1.23 + i * .25),
      V3(0, .21, 1.23 + i * .25),
      .11,
      [_green, _gold, _red][i],
    );
  }
}

MeshBuilder _city(String id) {
  final b = MeshBuilder(), n = int.parse(id.split('_').last);
  if (id.startsWith('t066_')) {
    switch (n) {
      case 2:
        _shop(b, id, 'cafe', _wood);
        break;
      case 4:
        _ground(b, id);
        b.box(-1.04, -.65, .08, 2.08, .24, 1.24, _glass, id: id);
        b.box(-1.10, -.67, 1.32, 2.20, .76, .14, _navy, id: id);
        for (var i = 0; i < 3; i++) {
          final p = MeshBuilder();
          _car(p, id, c: [_red, _navy, _gold][i]);
          _place(b, p, id, -.86 + i * .85, .38, .08, s: .61);
        }
        break;
      case 6:
      case 9:
      case 123:
        _worship(b, id, n);
        break;
      case 8:
        _ground(b, id, c: _green);
        _tree(b, id, -.96, -.58);
        _tree(b, id, .94, -.44);
        b.box(-.20, -1.04, .084, .40, 2.08, .013, _stone, id: id);
        _bench(b, id, .70, .51);
        break;
      case 12:
        _ground(b, id);
        b.box(-1.14, -.60, 1.56, 2.28, 1.22, .13, _red, id: id);
        for (final x in [-.90, .90]) {
          b.box(x - .055, -.47, .08, .11, .11, 1.48, _stone, id: id);
        }
        for (final x in [-.42, .42]) {
          b.box(x - .19, -.20, .08, .38, .39, .86, _white, id: id);
          b.box(x - .13, .201, .67, .26, .025, .17, _ink, id: id);
          _rod(b, id, V3(x + .20, 0, .80), V3(x + .25, .20, .32), .023, _ink);
        }
        break;
      case 13:
        _shop(b, id, 'furniture', _wood);
        break;
      case 14:
        _shop(b, id, 'hardware', _navy);
        break;
      case 15:
        _shop(b, id, 'barber', _red);
        break;
      case 116:
        _shop(b, id, 'bakery', _gold);
        break;
      case 120:
        _shop(b, id, 'market', _green);
        break;
      default:
        _building(b, id, n);
    }
    return b;
  }
  if (id.startsWith('t068_')) {
    switch (n) {
      case 1:
        _shop(b, id, 'music', _purple);
        break;
      case 2:
        _shop(b, id, 'jewelry', _gold);
        break;
      case 3:
        _shop(b, id, 'candy', _pink);
        break;
      case 4:
        _shop(b, id, 'books', _wood);
        break;
      case 5:
        _shop(b, id, 'toys', _gold);
        break;
      case 6:
        _shop(b, id, 'pet', _green);
        break;
      case 7:
        _shop(b, id, 'cards', _pink);
        break;
      case 8:
        _shop(b, id, 'optics', _navy);
        break;
      case 9:
        _shop(b, id, 'travel', _glass);
        break;
      case 10:
        _shop(b, id, 'shoes', _wood);
        break;
      case 11:
        _fountain(b, id);
        break;
      case 12:
        _shop(b, id, 'florist', _green);
        break;
      case 113:
        _shop(b, id, 'department', _navy);
        break;
      case 114:
        _ground(b, id);
        for (final x in [-.68, .68]) {
          b.cylinder(x, 0, .08, .055, .65, _stone, id: id, sides: 16);
          b.cylinder(x, 0, .73, .45, .08, _wood, id: id, sides: 24);
          _cup(b, id, x, 0, .81, s: .85);
          _bench(b, id, x, .62, s: .72);
        }
        break;
      case 115:
        _shop(b, id, 'video', _purple);
        break;
      case 116:
        _shop(b, id, 'hair', _purple);
        break;
      case 117:
        _shop(b, id, 'maternity', _pink);
        break;
      case 118:
        _shop(b, id, 'electronics', _blueCity);
        break;
      case 119:
        b.box(-.57, -.17, .05, 1.14, .34, 1.52, _stone, id: id);
        b.box(-.49, .175, .33, .98, .025, 1.09, _white, id: id);
        for (var i = 0; i < 4; i++)
          for (var j = 0; j < 3; j++) {
            {
              b.box(
                -.42 + i * .22,
                .205,
                .44 + j * .29,
                .16,
                .016,
                .21,
                [_green, _gold, _pink, _navy][(i + j) % 4],
                id: id,
              );
            }
          }
        break;
      case 120:
        _shop(b, id, 'ice', _pink);
        break;
      case 121:
        for (var i = 0; i < 11; i++) {
          b.box(
            -1.02 + i * .19,
            -.39,
            .08,
            .20,
            .78,
            .14 + i * .12,
            _stone,
            id: id,
          );
        }
        for (final y in [-.43, .43]) {
          _rod(b, id, V3(-1.02, y, .50), V3(1.10, y, 1.84), .047, _ink);
        }
        break;
      case 122:
        _ground(b, id);
        b.box(-.64, -.39, .08, 1.28, .78, .75, _navy, id: id);
        b.box(-.72, -.46, .83, 1.44, .92, .10, _white, id: id);
        _person(b, id, 0, -.45, s: .76);
        b.box(-.09, .47, 1.02, .18, .04, .44, _glass, id: id);
        break;
    }
    return b;
  }
  switch (n) {
    case 1:
      _shop(b, id, 'laundry', _blueCity);
      break;
    case 2:
      _shop(b, id, 'pharmacy', _green);
      break;
    case 3:
      _shop(b, id, 'grocery', _gold);
      break;
    case 4:
      _shop(b, id, 'photo', _purple);
      break;
    case 5:
    case 8:
    case 9:
    case 10:
    case 117:
    case 126:
      _roadScene(b, id, n);
      break;
    case 6:
      _traffic(b, id);
      break;
    case 7:
      _ground(b, id);
      _person(b, id, 0, 0, s: 1.4, c: _red);
      break;
    case 11:
      _shop(b, id, 'news', _navy);
      break;
    case 12:
      b.box(-.43, -.29, .05, .86, .58, .99, _blueCity, id: id);
      _oval(b, id, 0, 0, 1.04, .43, .29, .26, _blueCity);
      b.box(-.28, .294, .84, .56, .025, .10, _ink, id: id);
      b.box(-.23, .323, .53, .46, .015, .20, _white, id: id);
      break;
    case 13:
      _ground(b, id);
      b.box(-.77, -.45, .08, 1.54, .90, 1.36, _wall, id: id);
      b.box(-.49, .454, .58, .98, .025, .60, _glass, id: id);
      b.box(-.56, .49, .54, 1.12, .20, .07, _stone, id: id);
      break;
    case 14:
      _shop(b, id, 'food', _red);
      break;
    case 15:
      _car(b, id, c: _gold, kind: 1, length: 2.50, height: .55);
      break;
    case 116:
      _ground(b, id);
      _bench(b, id, 0, -.18, s: 1.3);
      for (final x in [-.79, .79]) {
        _rod(b, id, V3(x, -.53, .08), V3(x, -.53, 1.39), .04, _navy);
      }
      b.box(-.85, -.56, 1.39, 1.70, .87, .09, _glass, id: id);
      break;
    case 118:
      b.cylinder(0, 0, .05, .09, .13, _stone, id: id, sides: 20);
      _rod(b, id, const V3(0, 0, .18), const V3(0, 0, 1.17), .047, _stone);
      _oval(b, id, 0, 0, 1.35, .22, .15, .30, _navy);
      b.box(-.11, .151, 1.41, .22, .025, .13, _white, id: id);
      break;
    case 119:
      for (final x in [-.56, .56]) {
        _rod(b, id, V3(x, -.065, .30), V3(x, .065, .30), .26, _ink);
        _rod(b, id, V3(x, -.074, .30), V3(x, .074, .30), .13, _stone);
      }
      _rod(b, id, const V3(-.56, 0, .30), const V3(0, 0, .61), .06, _red);
      _rod(b, id, const V3(0, 0, .61), const V3(.56, 0, .30), .06, _red);
      _oval(b, id, -.10, 0, .65, .29, .13, .12, _red);
      b.box(-.49, -.13, .75, .44, .26, .09, _ink, id: id);
      _rod(b, id, const V3(.42, 0, .43), const V3(.30, 0, .93), .045, _stone);
      _rod(
        b,
        id,
        const V3(.30, -.25, .93),
        const V3(.30, .25, .93),
        .035,
        _ink,
      );
      break;
    case 120:
      _shop(b, id, 'donut', _pink);
      break;
    case 121:
      b.box(-.36, -.19, .05, .72, .38, 1.35, _navy, id: id);
      b.box(-.24, .196, .91, .48, .025, .27, _white, id: id);
      for (var i = 0; i < 3; i++)
        for (var j = 0; j < 4; j++) {
          {
            b.box(
              -.17 + i * .14,
              .225,
              .42 + j * .10,
              .09,
              .025,
              .06,
              _stone,
              id: id,
            );
          }
        }
      _rod(
        b,
        id,
        const V3(-.35, .24, .47),
        const V3(-.35, .24, 1.02),
        .075,
        _ink,
      );
      break;
    case 123:
      _lamp(b, id, 0, 0, s: 1.05);
      break;
    case 124:
      _shop(b, id, 'dryclean', _navy);
      break;
    case 125:
      _shop(b, id, 'nail', _pink);
      break;
    case 127:
      _car(b, id, c: _green, kind: 2, length: 2.18, height: .58);
      b.box(-1.12, -.31, .48, .64, .62, .61, _stone, id: id);
      break;
    case 128:
      b.cylinder(0, 0, .05, .31, .10, _red, id: id, sides: 24);
      b.cylinder(0, 0, .15, .20, .73, _red, id: id, sides: 24);
      _oval(b, id, 0, 0, .91, .23, .23, .14, _red);
      for (final q in [-1.0, 1.0]) {
        _rod(b, id, const V3(0, 0, .58), V3(q * .36, 0, .58), .13, _red);
      }
      break;
    case 129:
      _rod(b, id, const V3(0, 0, .05), const V3(0, 0, 1.42), .037, _stone);
      b.box(-.47, -.055, 1.05, .94, .11, .48, _green, id: id);
      _rod(
        b,
        id,
        const V3(-.30, .06, 1.29),
        const V3(.26, .06, 1.29),
        .025,
        _white,
      );
      _rod(
        b,
        id,
        const V3(.26, .06, 1.29),
        const V3(.12, .06, 1.40),
        .025,
        _white,
      );
      _rod(
        b,
        id,
        const V3(.26, .06, 1.29),
        const V3(.12, .06, 1.18),
        .025,
        _white,
      );
      break;
    case 130:
    case 131:
      b.box(-.61, -.30, .34, 1.22, .60, .42, _wood, id: id);
      for (final x in [-.46, .46]) {
        _rod(b, id, V3(x, -.37, .25), V3(x, .37, .25), .23, _ink);
      }
      _rod(b, id, const V3(.61, 0, .67), const V3(.98, 0, .83), .043, _stone);
      for (var i = 0; i < 4; i++) {
        _oval(
          b,
          id,
          -.43 + i * .28,
          0,
          .83,
          .12,
          .11,
          .10,
          [_green, _red, _gold][i % 3],
        );
      }
      if (n == 130) {
        _person(b, id, -.78, -.42, s: .94, c: _navy);
        _rod(
          b,
          id,
          const V3(0, -.24, .76),
          const V3(0, -.24, 1.64),
          .033,
          _stone,
        );
        b.cylinder(
          0,
          -.24,
          1.64,
          .77,
          .20,
          _red,
          id: id,
          sides: 24,
          topRadius: .025,
        );
      }
      break;
  }
  return b;
}

String? cityStudyNote(String id) => cityIds.contains(id)
    ? 'Illustrative urban example. Buildings and shops vary by location; study the named feature or context.'
    : null;

/// Mail, banking and library vocabulary. All account/address examples are
/// synthetic and contain no personal information, real codes or credentials.
const mailIds = <String>{
  't070_01',
  't070_02',
  't070_03',
  't070_04',
  't070_05',
  't070_06',
  't070_07',
  't070_08',
  't070_09',
  't070_010',
  't070_011',
  't070_012',
  't070_013',
  't070_014',
  't070_015',
};
const bankIds = <String>{
  't071_01',
  't071_02',
  't071_03',
  't071_04',
  't071_05',
  't071_06',
  't071_08',
  't071_09',
  't071_0A',
  't071_0B',
  't071_0C',
  't071_0D',
  't071_0E',
  't071_0F',
};
const libraryIds = <String>{
  't072_01',
  't072_02',
  't072_03',
  't072_04',
  't072_05',
  't072_06',
  't072_07',
  't072_08',
  't072_09',
  't072_010',
  't072_011',
  't072_012',
  't072_013',
  't072_014',
  't072_015',
  't072_016',
  't072_017',
  't072_018',
  't072_019',
  't072_020',
  't072_021',
  't072_022',
};
const civicIds = <String>{...mailIds, ...bankIds, ...libraryIds};
const civicActionIds = <String>{
  't071_0A',
  't071_0B',
  't071_0C',
  't071_0D',
  't071_0E',
  't071_0F',
};
bool hasCivicAction(String id) => civicActionIds.contains(id);
List<MeshFace> civicFaces(String id) => civicIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_civic(id, .5).faces),
      )
    : const [];
List<MeshFace> civicActionFaces(String id, double phase) => hasCivicAction(id)
    ? List.unmodifiable(
        _civic(
          id,
          phase.isFinite ? phase.clamp(0.0, 1.0).toDouble() : 0.0,
        ).faces,
      )
    : const [];
void _paper(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double w = .85,
  double h = 1.10,
  int lines = 6,
  Color c = _white,
}) {
  b.box(x - w / 2, y, z, w, .035, h, c, id: id);
  for (var i = 0; i < lines; i++) {
    b.box(
      x - w * .37,
      y + .036,
      z + .12 + i * (h - .20) / lines,
      w * (i % 3 == 0 ? .58 : .74),
      .008,
      .025,
      _stone,
      id: id,
    );
  }
}

void _envelope(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  int mode = 0,
  double s = 1,
}) {
  b.box(x - .63 * s, y, z, 1.26 * s, .07 * s, .78 * s, _white, id: id);
  b.face(
    [
      V3(x - .63 * s, y + .071, z + .78 * s),
      V3(x + .63 * s, y + .071, z + .78 * s),
      V3(x, y + .075, z + .32 * s),
    ],
    _wall,
    id: id,
  );
  if (mode == 0) return;
  b.box(
    x + .38 * s,
    y + .077,
    z + .55 * s,
    .18 * s,
    .009,
    .16 * s,
    mode == 4 ? _red : _blueCity,
    id: id,
  );
  if (mode == 1 || mode == 3 || mode == 6) {
    for (var i = 0; i < 3; i++) {
      b.box(
        x - .51 * s,
        y + .079,
        z + (.54 + i * .065) * s,
        .35 * s,
        .008,
        .018 * s,
        mode == 1 ? _gold : _stone,
        id: id,
      );
    }
  }
  if (mode == 2 || mode == 3 || mode == 6)
    for (var i = 0; i < 3; i++) {
      b.box(
        x - .18 * s,
        y + .079,
        z + (.20 + i * .075) * s,
        .58 * s,
        .008,
        .026 * s,
        mode == 2 ? _gold : _stone,
        id: id,
      );
    }
  if (mode == 4)
    for (var i = 0; i < 16; i++) {
      final a = i * math.pi / 8, q = (i + 1) * math.pi / 8;
      _rod(
        b,
        id,
        V3(
          x + .34 * s + .12 * s * math.cos(a),
          y + .094,
          z + .61 * s + .12 * s * math.sin(a),
        ),
        V3(
          x + .34 * s + .12 * s * math.cos(q),
          y + .094,
          z + .61 * s + .12 * s * math.sin(q),
        ),
        .008 * s,
        _ink,
      );
    }
  if (mode == 5 || mode == 6)
    for (var i = 0; i < 13; i++) {
      b.box(
        x - .62 * s + i * .097 * s,
        y + .081,
        z + .02 * s,
        .050 * s,
        .012,
        .035 * s,
        i.isEven ? _red : _blueCity,
        id: id,
      );
    }
}

void _parcel(MeshBuilder b, String id, {int mode = 0}) {
  b.box(-.68, -.43, .05, 1.36, .86, .80, _wood, id: id);
  b.box(-.10, -.435, .05, .20, .87, .81, _gold, id: id);
  b.box(.10, .06, .86, .48, .30, .014, _white, id: id);
  for (var i = 0; i < 9; i++) {
    b.box(.14 + i * .042, .13, .878, .017, .16, .006, _ink, id: id);
  }
  if (mode != 0) {
    b.box(
      -.59,
      .435,
      .42,
      1.18,
      .020,
      .28,
      mode == 1 ? _blueCity : _red,
      id: id,
    );
  }
}

void _atm(MeshBuilder b, String id, {double x = 0}) {
  b.box(x - .48, -.30, .05, .96, .60, 1.78, _stone, id: id);
  b.box(x - .40, .305, 1.17, .80, .035, .49, _ink, id: id);
  b.box(x - .32, .344, 1.23, .64, .016, .36, _glass, id: id);
  for (var i = 0; i < 3; i++) {
    b.box(x - .25, .363, 1.28 + i * .085, .38, .007, .022, _white, id: id);
  }
  b.box(x - .37, .31, .94, .74, .19, .10, _navy, id: id);
  for (var i = 0; i < 3; i++)
    for (var j = 0; j < 4; j++) {
      {
        b.box(
          x - .24 + i * .12,
          .37,
          .98 + j * .038,
          .075,
          .035,
          .022,
          _white,
          id: id,
        );
      }
    }
  b.box(x + .16, .31, .72, .20, .03, .075, _ink, id: id);
  b.box(x - .29, .31, .52, .58, .03, .10, _ink, id: id);
}

void _bankCard(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double s = 1,
}) {
  b.box(x - .43 * s, y, z, .86 * s, .038 * s, .54 * s, _navy, id: id);
  b.box(
    x - .30 * s,
    y + .040,
    z + .28 * s,
    .17 * s,
    .009,
    .13 * s,
    _gold,
    id: id,
  );
  for (var i = 0; i < 4; i++) {
    b.box(
      x - .32 * s + i * .18 * s,
      y + .041,
      z + .12 * s,
      .12 * s,
      .009,
      .025 * s,
      _white,
      id: id,
    );
  }
}

void _cash(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double s = 1,
}) {
  for (var i = 0; i < 3; i++) {
    b.box(
      x - .36 * s,
      y - .14 * s,
      z + i * .035 * s,
      .72 * s,
      .28 * s,
      .027 * s,
      _green,
      id: id,
    );
  }
  _oval(b, id, x, y, z + .11 * s, .09 * s, .07 * s, .014 * s, _white);
}

void _desk(MeshBuilder b, String id, {Color c = _wood}) {
  b.box(-.83, -.32, .08, 1.66, .64, .70, c, id: id);
  b.box(-.89, -.38, .78, 1.78, .76, .09, _white, id: id);
}

void _computer(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double s = 1,
}) {
  b.box(x - .29 * s, y - .08 * s, z, .58 * s, .16 * s, .06 * s, _ink, id: id);
  _rod(b, id, V3(x, y, z + .06 * s), V3(x, y, z + .24 * s), .055 * s, _stone);
  b.box(
    x - .43 * s,
    y - .08 * s,
    z + .23 * s,
    .86 * s,
    .16 * s,
    .61 * s,
    _ink,
    id: id,
  );
  b.box(
    x - .36 * s,
    y + .082 * s,
    z + .30 * s,
    .72 * s,
    .015,
    .46 * s,
    _glass,
    id: id,
  );
  for (var i = 0; i < 4; i++) {
    b.box(
      x - .30 * s,
      y + .098 * s,
      z + (.34 + i * .09) * s,
      .50 * s,
      .008,
      .025 * s,
      _white,
      id: id,
    );
  }
}

void _openBook(
  MeshBuilder b,
  String id, {
  double x = 0,
  double y = 0,
  double z = .06,
  double s = 1,
  int highlight = 0,
}) {
  for (final q in [-1.0, 1.0]) {
    final v = [
      V3(x, y - .40 * s, z + .10 * s),
      V3(x + q * .66 * s, y - .40 * s, z + .06 * s),
      V3(x + q * .66 * s, y + .40 * s, z + .06 * s),
      V3(x, y + .40 * s, z + .10 * s),
    ];
    b.face(v, _white, id: id);
    b.face(v.reversed.toList(), _navy, id: id);
    for (var i = 0; i < 6; i++) {
      b.box(
        x + (q < 0 ? -.57 : .10) * s,
        y + (-.28 + i * .095) * s,
        z + .105 * s,
        .47 * s,
        .02 * s,
        .007 * s,
        (highlight == 1 && i == 0) || (highlight == 2 && i == 4)
            ? _gold
            : _stone,
        id: id,
      );
    }
  }
}

void _mediaDisc(MeshBuilder b, String id, bool record) {
  final r = record ? .66 : .49;
  b.vessel(
    0,
    0,
    .05,
    r,
    .04,
    record ? _ink : _stone,
    _stone,
    id: id,
    wall: r - .065,
    sides: 48,
  );
  b.vessel(
    0,
    0,
    .092,
    .16,
    .02,
    record ? _red : _glass,
    _white,
    id: id,
    wall: .10,
    sides: 24,
  );
  for (var j = 0; j < 6; j++) {
    b.vessel(
      0,
      0,
      .094,
      .22 + j * .045,
      .008,
      record ? _navy : _glass,
      _stone,
      id: id,
      wall: .007,
      sides: 36,
    );
  }
}

void _cassette(MeshBuilder b, String id, bool video) {
  final w = video ? 1.60 : 1.30, h = video ? .84 : .69;
  b.box(-w / 2, -.12, .05, w, .24, h, video ? _ink : _wall, id: id);
  b.box(-w * .32, .122, .28, w * .64, .024, .24, _glass, id: id);
  for (final x in [-w * .20, w * .20]) {
    _rod(b, id, V3(x, .15, .40), V3(x, .17, .40), .095, _stone);
  }
  b.box(-w * .33, .126, .08, w * .66, .015, .12, _navy, id: id);
}

MeshBuilder _civic(String id, double t) {
  final b = MeshBuilder();
  if (id.startsWith('t070_')) {
    final n = int.parse(id.split('_').last);
    switch (n) {
      case 1:
        _envelope(b, id, 0, 0, .05);
        break;
      case 2:
        _paper(b, id, 0, 0, .05);
        _envelope(b, id, .69, .10, .04, s: .58);
        break;
      case 3:
        b.box(-.69, -.04, .05, 1.38, .08, .80, _white, id: id);
        b.box(-.62, .045, .13, .58, .014, .63, _glass, id: id);
        _tree(b, id, -.34, .10, s: .35);
        for (var i = 0; i < 4; i++) {
          b.box(.04, .045, .15 + i * .12, .53, .009, .024, _stone, id: id);
        }
        break;
      case 4:
        _paper(b, id, 0, 0, .05, w: 1.00, h: 1.22, lines: 2, c: _pink);
        _flower(b, id, 0, .09, .56, _red);
        break;
      case 5:
        _parcel(b, id);
        break;
      case 6:
        _person(b, id, -.20, 0, s: 1.2, c: _blueCity);
        b.box(.03, .19, .55, .49, .25, .46, _wood, id: id);
        _envelope(b, id, .43, .25, .99, s: .42);
        break;
      case 7:
      case 8:
      case 9:
        _envelope(
          b,
          id,
          0,
          0,
          .05,
          mode: n == 7
              ? 1
              : n == 8
              ? 2
              : 4,
        );
        break;
      case 10:
        b.box(-.45, -.04, .05, .90, .08, 1.05, _blueCity, id: id);
        for (var i = 0; i < 8; i++) {
          b.box(-.49, -.04, .05 + i * .14, .07, .08, .065, _white, id: id);
          b.box(.42, -.04, .05 + i * .14, .07, .08, .065, _white, id: id);
        }
        b.box(-.33, .043, .18, .66, .016, .78, _wall, id: id);
        _flower(b, id, 0, .075, .42, _green);
        break;
      case 11:
        _envelope(b, id, 0, 0, .05, mode: 3);
        b.box(-.52, .085, .12, .29, .020, .26, _green, id: id);
        break;
      case 12:
        _parcel(b, id, mode: 1);
        break;
      case 13:
        _envelope(b, id, 0, 0, .05, mode: 5);
        break;
      case 14:
        _parcel(b, id);
        final p = MeshBuilder();
        _car(p, id, c: _blueCity, kind: 2, length: 1.60, height: .42);
        _place(b, p, id, .85, .10, .05, s: .55);
        break;
      case 15:
        _parcel(b, id, mode: 2);
        for (var i = 0; i < 3; i++) {
          b.box(-.98, .46, .20 + i * .20, .22, .025, .04, _gold, id: id);
        }
        break;
    }
    return b;
  }
  if (id.startsWith('t071_')) {
    switch (id) {
      case 't071_01':
        _desk(b, id);
        _person(b, id, 0, -.40, z: .38, s: .80, c: _navy);
        _cash(b, id, .50, .10, .87, s: .65);
        break;
      case 't071_02':
        b.box(-.73, -.45, .05, 1.46, .90, 1.50, _stone, id: id);
        _rod(b, id, const V3(0, .45, .80), const V3(0, .54, .80), .59, _ink);
        _rod(b, id, const V3(0, .55, .80), const V3(0, .59, .80), .45, _stone);
        for (var i = 0; i < 6; i++) {
          final a = i * math.pi / 3;
          _rod(
            b,
            id,
            const V3(0, .62, .80),
            V3(.32 * math.cos(a), .62, .80 + .32 * math.sin(a)),
            .031,
            _ink,
          );
        }
        break;
      case 't071_03':
        _atm(b, id);
        break;
      case 't071_04':
        _person(b, id, 0, 0, s: 1.4, c: _navy);
        b.box(-.15, .18, 1.10, .12, .025, .16, _gold, id: id);
        break;
      case 't071_05':
        _openBook(b, id, s: .84);
        b.box(-.50, -.38, .04, 1.00, .76, .025, _green, id: id);
        break;
      case 't071_06':
      case 't071_08':
        _paper(b, id, 0, 0, .05, lines: 4);
        b.box(
          -.34,
          .04,
          id == 't071_06' ? .82 : .43,
          .68,
          .016,
          .09,
          _gold,
          id: id,
        );
        for (var i = 0; i < 6; i++) {
          b.box(
            -.27 + i * .09,
            .058,
            id == 't071_06' ? .84 : .45,
            .058,
            .009,
            .025,
            _ink,
            id: id,
          );
        }
        break;
      case 't071_09':
        _bankCard(b, id, 0, 0, .05, s: 1.5);
        break;
      default:
        _atm(b, id);
        final wave = math.sin(t * math.pi);
        switch (id) {
          case 't071_0A':
            _bankCard(b, id, .24, .89 - .55 * t, .71, s: .48);
            break;
          case 't071_0B':
            _oval(b, id, .12, .64 - .24 * wave, 1.10, .10, .08, .11, _skin);
            break;
          case 't071_0C':
            _cash(b, id, 0, .83 - .49 * t, .51, s: .58);
            break;
          case 't071_0D':
            _cash(b, id, 0, .36 + .53 * t, .51, s: .62);
            break;
          case 't071_0E':
            _bankCard(b, id, -.75 + .65 * t, .62, 1.18, s: .40);
            _bankCard(b, id, .74 - .37 * t, .65, 1.39, s: .40);
            break;
          case 't071_0F':
            _bankCard(b, id, .24, .34 + .61 * t, .71, s: .48);
            break;
        }
    }
    return b;
  }
  final n = int.parse(id.split('_').last);
  switch (n) {
    case 1:
      _desk(b, id);
      _person(b, id, 0, -.40, z: .36, s: .80, c: _green);
      _openBook(b, id, x: .43, y: .15, z: .88, s: .60);
      break;
    case 2:
      _desk(b, id);
      _computer(b, id, -.35, 0, .88, s: .63);
      _openBook(b, id, x: .45, y: .15, z: .88, s: .55);
      break;
    case 3:
      _openBook(b, id);
      for (var i = 0; i < 5; i++) {
        _oval(
          b,
          id,
          -.35 + .03 * math.sin(i),
          -.24 + i * .10,
          .18,
          .17,
          .075,
          .018,
          _green,
        );
      }
      break;
    case 4:
      _computer(b, id, 0, 0, .30);
      b.box(-.52, -.28, .05, 1.04, .56, .24, _stone, id: id);
      b.vessel(
        .35,
        .12,
        .29,
        .13,
        .065,
        _ink,
        _white,
        id: id,
        wall: .05,
        sides: 20,
      );
      break;
    case 5:
      for (final x in [-.33, .33]) {
        b.vessel(
          x,
          0,
          .05,
          .28,
          .14,
          _ink,
          _white,
          id: id,
          wall: .13,
          sides: 32,
        );
      }
      b.box(-.34, -.09, .19, .68, .18, .026, _stone, id: id);
      break;
    case 6:
      _shelf(b, id);
      for (var j = 0; j < 3; j++)
        for (var i = 0; i < 6; i++) {
          {
            _book(
              b,
              id,
              -.80 + i * .26,
              .20,
              .22 + j * .40,
              [_pink, _green, _gold][i % 3],
              w: .22,
              h: .28,
            );
          }
        }
      break;
    case 7:
      _paper(b, id, 0, 0, .05, lines: 3, c: _pink);
      b.box(-.29, .038, .61, .58, .018, .31, _glass, id: id);
      break;
    case 8:
      _paper(b, id, 0, 0, .05, lines: 8);
      for (var i = 0; i < 5; i++) {
        b.box(.12, .043, .15 + i * .14, .26, .01, .026, _ink, id: id);
      }
      break;
    case 9:
      _computer(b, id, 0, 0, .05, s: 1.35);
      break;
    case 10:
      b.box(-.72, -.36, .05, 1.44, .72, 1.26, _wood, id: id);
      for (var i = 0; i < 3; i++)
        for (var j = 0; j < 4; j++) {
          final x = -.65 + i * .44, z = .11 + j * .29;
          b.box(x, .362, z, .40, .035, .26, _wall, id: id);
          b.box(x + .15, .40, z + .10, .11, .025, .05, _stone, id: id);
        }
      break;
    case 11:
      _shelf(b, id);
      for (var j = 0; j < 3; j++)
        for (var i = 0; i < 5; i++) {
          {
            _book(
              b,
              id,
              -.78 + i * .31,
              .20,
              .22 + j * .40,
              _navy,
              w: .24,
              h: .25,
            );
          }
        }
      _computer(b, id, .85, -.24, .13, s: .45);
      break;
    case 12:
      _cassette(b, id, false);
      break;
    case 13:
      _cassette(b, id, true);
      break;
    case 14:
      _mediaDisc(b, id, false);
      break;
    case 15:
      _mediaDisc(b, id, true);
      break;
    case 16:
      _desk(b, id, c: _navy);
      _computer(b, id, -.36, -.03, .88, s: .62);
      for (var i = 0; i < 3; i++) {
        b.box(
          .18,
          .03,
          .88 + i * .075,
          .60,
          .38,
          .062,
          [_green, _gold, _pink][i],
          id: id,
        );
      }
      break;
    case 17:
      _desk(b, id, c: _navy);
      _person(b, id, 0, -.40, z: .36, s: .80, c: _pink);
      _computer(b, id, .53, .01, .88, s: .48);
      break;
    case 18:
      for (var i = 0; i < 6; i++) {
        _book(b, id, -.84 + i * .28, 0, .05, _navy, w: .24, h: .91);
      }
      break;
    case 19:
      _bankCard(b, id, 0, 0, .05, s: 1.5);
      for (var i = 0; i < 9; i++) {
        b.box(-.50 + i * .11, .064, .55, .045, .012, .12, _white, id: id);
      }
      break;
    case 20:
      _book(b, id, -.49, 0, .05, _green, w: .98, h: 1.30);
      b.box(-.40, .21, .93, .80, .025, .20, _white, id: id);
      break;
    case 21:
      _openBook(b, id, highlight: 1, s: 1.10);
      break;
    case 22:
      _openBook(b, id, highlight: 2, s: 1.10);
      break;
  }
  return b;
}

String? civicStudyNote(String id) => civicIds.contains(id)
    ? 'Illustrative vocabulary model; forms, service names and equipment may vary. No real account or address information is shown.'
    : null;

/// Original transport vocabulary and motion scenes.
const transitIds = <String>{
  't077_01',
  't077_02',
  't077_03',
  't077_04',
  't077_05',
  't077_06',
  't077_07',
  't077_08',
  't077_09',
  't077_010',
  't077_011',
  't077_012',
  't077_013',
  't077_014',
  't077_015',
  't077_016',
  't077_017',
  't077_018',
  't077_019',
  't077_020',
  't077_021',
  't077_022',
  't077_023',
};
const motionIds = <String>{
  't078_01',
  't078_02',
  't078_03',
  't078_04',
  't078_05',
  't078_06',
  't078_07',
  't078_08',
  't078_09',
  't078_010',
  't078_011',
};
const vehicleIds = <String>{
  't079_01',
  't079_02',
  't079_03',
  't079_04',
  't079_05',
  't079_06',
  't079_07',
  't079_08',
  't079_09',
  't079_010',
  't079_015',
  't079_016',
  't079_017',
  't079_041',
  't079_042',
  't079_043',
  't079_044',
};
const trafficSignIds = <String>{
  't080_01',
  't080_02',
  't080_03',
  't080_04',
  't080_05',
  't080_06',
  't080_07',
  't080_08',
  't080_09',
  't080_010',
  't080_013',
  't080_014',
};
const transportIds = <String>{
  ...transitIds,
  ...motionIds,
  ...vehicleIds,
  ...trafficSignIds,
};
const transportActionIds = <String>{...motionIds};
bool hasTransportAction(String id) => transportActionIds.contains(id);
List<MeshFace> transportFaces(String id) => transportIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_transport(id, .35).faces),
      )
    : const [];
List<MeshFace> transportActionFaces(String id, double phase) =>
    hasTransportAction(id)
    ? List.unmodifiable(
        _transport(
          id,
          phase.isFinite ? phase.clamp(0.0, 1.0).toDouble() : 0.0,
        ).faces,
      )
    : const [];
void _vWheel(MeshBuilder b, String id, double x, double y, double z, double r) {
  _rod(b, id, V3(x, y - .045, z), V3(x, y + .045, z), r, _ink);
  _rod(b, id, V3(x, y - .052, z), V3(x, y + .052, z), r * .52, _stone);
}

void _vBody(
  MeshBuilder b,
  String id, {
  double l = 1.60,
  double w = .72,
  double roof = .82,
  double cabin = .45,
  Color c = _navy,
  int type = 0,
}) {
  final a = l / 2;
  b.box(-a, -w / 2, .21, l, w, .25, c, id: id);
  for (final x in [-a * .67, a * .67])
    for (final q in [-1.0, 1.0]) {
      {
        _vWheel(b, id, x, q * w * .52, .20, .19);
      }
    }
  if (type != 1) {
    final x0 = -a * cabin, x1 = a * cabin;
    final p = [
      V3(x0 - .13, -w * .43, .46),
      V3(x1 + .17, -w * .43, .46),
      V3(x1, -w * .43, roof),
      V3(x0, -w * .43, roof),
    ];
    final q = p.map((v) => V3(v.x, w * .43, v.z)).toList();
    b.face(p, _glass, id: id);
    b.face(q, _glass, id: id);
    for (var i = 0; i < 4; i++) {
      b.face(
        [p[i], p[(i + 1) % 4], q[(i + 1) % 4], q[i]],
        i == 2 ? c : _glass,
        id: id,
      );
    }
    for (final yy in [-w * .44, w * .44]) {
      _rod(b, id, V3(0, yy, .46), V3(0, yy, roof), .025, c);
    }
  } else {
    for (final x in [-.20, .20]) {
      b.box(x - .12, -.19, .46, .24, .38, .13, _ink, id: id);
    }
    b.face(
      [
        V3(.25, -w * .40, .46),
        V3(.25, w * .40, .46),
        V3(.10, w * .40, .77),
        V3(.10, -w * .40, .77),
      ],
      _glass,
      id: id,
    );
  }
  for (final yy in [-w * .30, w * .30]) {
    b.box(a, yy - .06, .28, .025, .12, .10, _gold, id: id);
    b.box(-a - .025, yy - .06, .28, .025, .12, .08, _red, id: id);
  }
}

void _vTruck(MeshBuilder b, String id, int type) {
  final l = type == 0
      ? 2.70
      : type == 1
      ? 1.06
      : type == 2
      ? 2.12
      : 2.32;
  if (type != 2) {
    final cx = -l / 2 + .38;
    b.box(cx - .34, -.38, .20, .70, .76, .38, _navy, id: id);
    b.box(cx - .30, -.36, .58, .58, .72, .53, _navy, id: id);
    b.box(cx - .31, .363, .73, .56, .022, .28, _glass, id: id);
    b.box(cx - .32, -.33, .77, .022, .66, .27, _glass, id: id);
  }
  if (type != 1) {
    final x = type == 2 ? -l / 2 : -l / 2 + .80, w = type == 2 ? l : l - .80;
    b.box(x, -.41, .20, w, .82, .15, _stone, id: id);
    if (type == 3) {
      b.box(x, -.43, .35, w, .86, .62, _white, id: id);
      b.box(x + .12, .435, .68, w - .24, .020, .18, _glass, id: id);
    } else if (type == 4) {
      b.box(x, -.43, .35, w, .86, .10, _wood, id: id);
      for (final y in [-.43, .35]) {
        b.box(x, y, .45, w, .08, .48, _gold, id: id);
      }
      b.box(x + w - .07, -.43, .45, .07, .86, .48, _gold, id: id);
    } else if (type == 5) {
      _rod(
        b,
        id,
        V3(x + .10, 0, .35),
        V3(x + w * .66, 0, 1.17),
        .055,
        _silverCity,
      );
      _rod(
        b,
        id,
        V3(x + w * .66, 0, 1.17),
        V3(x + w * .66, 0, .65),
        .023,
        _ink,
      );
      _oval(b, id, x + w * .66, 0, .61, .07, .045, .08, _gold);
    } else {
      b.box(x, -.43, .35, w, .86, .72, type == 6 ? _wood : _white, id: id);
      for (var i = 0; i < 5; i++) {
        b.box(
          x + w * .06 + i * w * .18,
          .434,
          .43,
          .024,
          .018,
          .58,
          _stone,
          id: id,
        );
      }
    }
  }
  final xs = type == 1
      ? [-.30, .30]
      : type == 2
      ? [-.50, .76]
      : [-l / 2 + .36, l / 2 - .34, l / 2 - .70];
  for (final x in xs)
    for (final y in [-.45, .45]) {
      {
        _vWheel(b, id, x, y, .18, .18);
      }
    }
  if (type == 1) b.box(-.05, -.25, .34, .45, .50, .09, _ink, id: id);
}

const _silverCity = Color(0xffc0cdd3);
void _vTrain(MeshBuilder b, String id, {bool subway = false, int cars = 2}) {
  final c = subway ? _silverCity : _navy;
  for (var j = 0; j < cars; j++) {
    final x = (j - (cars - 1) * .5) * 1.12;
    b.box(x - .53, -.32, .20, 1.06, .64, .55, c, id: id);
    b.box(x - .50, -.29, .75, 1.00, .58, .10, _stone, id: id);
    for (var i = 0; i < 3; i++) {
      b.box(x - .43 + i * .30, .324, .47, .23, .018, .18, _glass, id: id);
    }
    for (final xx in [x - .33, x + .33])
      for (final y in [-.34, .34]) {
        {
          _vWheel(b, id, xx, y, .15, .13);
        }
      }
    if (j < cars - 1) {
      _rod(b, id, V3(x + .53, 0, .32), V3(x + .60, 0, .32), .045, _ink);
    }
  }
}

void _vTrack(MeshBuilder b, String id) {
  for (var i = 0; i < 12; i++) {
    b.box(-1.43 + i * .25, -.43, .08, .12, .86, .07, _wood, id: id);
  }
  for (final y in [-.28, .28]) {
    b.box(-1.50, y - .025, .15, 3.0, .05, .065, _stone, id: id);
  }
}

void _vFerry(MeshBuilder b, String id) {
  foodPrism(
    b,
    id,
    const [
      Offset(-1.18, -.36),
      Offset(.66, -.36),
      Offset(1.13, 0),
      Offset(.66, .36),
      Offset(-1.18, .36),
    ],
    .07,
    .27,
    _navy,
  );
  b.box(-.76, -.30, .34, 1.42, .60, .45, _white, id: id);
  for (var i = 0; i < 5; i++) {
    b.box(-.68 + i * .26, .304, .52, .19, .020, .17, _glass, id: id);
  }
  b.box(-.79, -.33, .79, 1.48, .66, .08, _stone, id: id);
  b.cylinder(-.31, 0, .87, .095, .30, _red, id: id, sides: 20);
}

void _vStop(MeshBuilder b, String id) {
  _ground(b, id);
  _bench(b, id, 0, -.20, s: 1.24);
  for (final x in [-.77, .77]) {
    _rod(b, id, V3(x, -.55, .08), V3(x, -.55, 1.45), .035, _navy);
  }
  b.box(-.84, -.58, 1.45, 1.68, .84, .09, _glass, id: id);
  _rod(
    b,
    id,
    const V3(1.10, .15, .08),
    const V3(1.10, .15, 1.62),
    .035,
    _stone,
  );
  b.box(.91, .12, 1.27, .38, .06, .40, _navy, id: id);
}

void _vTicket(MeshBuilder b, String id, {int type = 0}) {
  b.box(-.63, -.05, .05, 1.26, .10, .78, type == 1 ? _pink : _white, id: id);
  b.box(-.56, .055, .60, 1.12, .016, .17, _navy, id: id);
  for (var i = 0; i < 9; i++) {
    b.box(.12 + i * .044, .056, .16, .018, .012, .34, _ink, id: id);
  }
  for (var i = 0; i < 3; i++) {
    b.box(-.53, .055, .20 + i * .12, .46, .010, .025, _stone, id: id);
  }
  if (type == 2) b.box(-.54, .073, .62, .57, .008, .13, _gold, id: id);
}

void _vRoute(MeshBuilder b, String id, {bool schedule = false}) {
  b.box(-.82, -.05, .05, 1.64, .10, 1.31, _white, id: id);
  if (schedule) {
    for (var i = 0; i < 5; i++) {
      b.box(-.72, .055, .22 + i * .22, 1.44, .012, .022, _stone, id: id);
    }
    for (var i = 0; i < 4; i++) {
      b.box(-.72 + i * .47, .057, .22, .022, .012, .90, _stone, id: id);
    }
  } else {
    final pts = [
      const V3(-.62, .07, .30),
      const V3(-.27, .07, .55),
      const V3(.06, .07, .55),
      const V3(.06, .07, .90),
      const V3(.63, .07, 1.18),
    ];
    for (var i = 0; i < pts.length - 1; i++) {
      _rod(b, id, pts[i], pts[i + 1], .031, _navy);
    }
    for (final p in pts) {
      _oval(b, id, p.x, p.y + .022, p.z, .053, .022, .053, _gold);
    }
  }
}

void _vArrow(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double s = 1,
  bool bend = false,
}) {
  final p = [V3(x - .26 * s, y, z), V3(x + .24 * s, y, z)];
  if (bend) {
    _rod(b, id, V3(x - .25 * s, y, z - .24 * s), p[0], .030 * s, _white);
  }
  _rod(b, id, p[0], p[1], .030 * s, _white);
  for (final q in [-1.0, 1.0]) {
    _rod(b, id, p[1], V3(x + .09 * s, y, z + q * .14 * s), .030 * s, _white);
  }
}

void _vSign(MeshBuilder b, String id, int n) {
  _rod(b, id, const V3(0, 0, .06), const V3(0, 0, 1.40), .035, _stone);
  if (n == 3) {
    final p = [
      for (var i = 0; i < 8; i++)
        V3(
          .53 * math.cos(i * math.pi / 4 + math.pi / 8),
          .025,
          1.26 + .53 * math.sin(i * math.pi / 4 + math.pi / 8),
        ),
    ];
    b.face(p, _red, id: id);
    b.face(p.reversed.toList(), _red, id: id);
    for (var i = 0; i < 8; i++) {
      _rod(b, id, p[i], p[(i + 1) % 8], .017, _white);
    }
    // Raised letter-like STOP mark: the octagonal sign is the main visual cue.
    for (var i = 0; i < 4; i++) {
      b.box(-.33 + i * .18, .055, 1.17, .12, .020, .16, _white, id: id);
    }
  } else if (n == 4) {
    _rod(b, id, const V3(0, 0, 1.26), const V3(0, .055, 1.26), .48, _red);
    b.box(-.34, .06, 1.19, .68, .02, .14, _white, id: id);
  } else if (n == 5) {
    b.box(-.35, -.04, .88, .70, .08, .81, _white, id: id);
    for (final x in [-.32, .30]) {
      b.box(x, .045, .92, .022, .016, .73, _ink, id: id);
    }
    for (final z in [.92, 1.62]) {
      b.box(-.32, .045, z, .64, .016, .022, _ink, id: id);
    }
    b.box(-.24, .05, 1.48, .48, .014, .07, _ink, id: id);
    for (var i = 0; i < 2; i++) {
      b.box(-.19 + i * .24, .05, 1.16, .13, .015, .18, _ink, id: id);
    }
  } else if (n == 10 || n == 13) {
    final p = [
      const V3(0, .04, 1.79),
      const V3(.52, .04, 1.26),
      const V3(0, .04, .73),
      const V3(-.52, .04, 1.26),
    ];
    b.face(p, _gold, id: id);
    b.face(p.reversed.toList(), _gold, id: id);
    for (final x in n == 13 ? [-.12, .12] : [0.0]) {
      _oval(b, id, x, .065, 1.44, .052, .018, .055, _ink);
      _rod(b, id, V3(x, .07, 1.35), V3(x, .07, 1.15), .028, _ink);
      for (final q in [-1.0, 1.0]) {
        _rod(b, id, V3(x, .07, 1.18), V3(x + q * .085, .07, 1.04), .021, _ink);
      }
    }
  } else {
    b.box(
      -.55,
      -.035,
      .95,
      1.10,
      .07,
      .59,
      n == 14
          ? _blueCity
          : n == 8
          ? _gold
          : _navy,
      id: id,
    );
    if (n == 6 || n == 9) _vArrow(b, id, 0, .045, 1.25, s: 1.45, bend: n == 9);
    if (n == 7) {
      for (var i = 0; i < 16; i++) {
        final a = i * math.pi / 16;
        _rod(
          b,
          id,
          V3(.22 * math.cos(a), .05, 1.23 + .18 * math.sin(a)),
          V3(.22 * math.cos(a + .196), .05, 1.23 + .18 * math.sin(a + .196)),
          .028,
          _white,
        );
      }
      for (final x in [-.22, .22]) {
        _rod(b, id, V3(x, .05, 1.23), V3(x, .05, 1.08), .028, _white);
      }
    }
    if (n == 8) {
      b.box(-.05, .045, 1.04, .10, .025, .32, _ink, id: id);
      b.box(-.21, .045, 1.35, .42, .025, .07, _red, id: id);
    }
    if (n == 14) {
      _oval(b, id, -.06, .06, 1.43, .065, .023, .065, _white);
      for (var i = 0; i < 24; i++) {
        final a = i * math.pi / 12;
        _rod(
          b,
          id,
          V3(-.02 + .17 * math.cos(a), .06, 1.15 + .16 * math.sin(a)),
          V3(
            -.02 + .17 * math.cos(a + .262),
            .06,
            1.15 + .16 * math.sin(a + .262),
          ),
          .021,
          _white,
        );
      }
      _rod(
        b,
        id,
        const V3(-.06, .07, 1.37),
        const V3(-.02, .07, 1.23),
        .03,
        _white,
      );
      _rod(
        b,
        id,
        const V3(-.02, .07, 1.23),
        const V3(.20, .07, 1.23),
        .025,
        _white,
      );
    }
  }
}

MeshBuilder _transport(String id, double t) {
  final b = MeshBuilder(), n = int.parse(id.split('_').last);
  if (id.startsWith('t077_')) {
    switch (n) {
      case 1:
        _vStop(b, id);
        break;
      case 2:
        _vRoute(b, id);
        break;
      case 3:
        _vRoute(b, id, schedule: true);
        break;
      case 4:
        _car(b, id, c: _blueCity, kind: 1, length: 2.42, height: .57);
        break;
      case 5:
        _cash(b, id, -.32, 0, .05);
        _vTicket(b, id, type: 1);
        break;
      case 6:
        _vTicket(b, id, type: 2);
        _vArrow(b, id, .04, .08, 1.04, s: .70);
        break;
      case 7:
        _bench(b, id, 0, 0, s: 1.2);
        _person(b, id, 0, .20, s: .85);
        break;
      case 8:
        _person(b, id, -.50, 0, s: 1.1);
        final p = MeshBuilder();
        _car(p, id, c: _blueCity, kind: 1, length: 2.2, height: .52);
        _place(b, p, id, .55, .15, .06, s: .66);
        break;
      case 9:
        _ground(b, id, c: _road);
        _vTrack(b, id);
        final p = MeshBuilder();
        _vTrain(p, id, subway: true);
        _place(b, p, id, 0, 0, .13);
        break;
      case 10:
        _ground(b, id);
        _vTrack(b, id);
        break;
      case 11:
        b.vessel(
          0,
          0,
          .05,
          .50,
          .10,
          _gold,
          _gold,
          id: id,
          wall: .06,
          sides: 40,
        );
        b.cylinder(0, 0, .09, .43, .045, _gold, id: id, sides: 40);
        _oval(b, id, 0, 0, .14, .10, .08, .025, _stone);
        break;
      case 12:
        _bankCard(b, id, 0, 0, .05, s: 1.35);
        _vArrow(b, id, .06, .08, .72, s: .55);
        break;
      case 13:
        _ground(b, id);
        b.box(-1.36, -.88, .08, 2.72, .62, .27, _stone, id: id);
        for (final x in [-1.10, 1.10]) {
          _rod(b, id, V3(x, -.67, .35), V3(x, -.67, 1.55), .045, _navy);
        }
        b.box(-1.28, -.91, 1.55, 2.56, .80, .08, _glass, id: id);
        _vTrack(b, id);
        final p = MeshBuilder();
        _vTrain(p, id);
        _place(b, p, id, 0, .22, .15, s: .90);
        break;
      case 14:
        _vTicket(b, id);
        break;
      case 15:
        _ground(b, id);
        _vTrack(b, id);
        b.box(-1.50, -1.05, .08, 3.0, .58, .29, _stone, id: id);
        b.box(-1.49, -.49, .37, 2.98, .05, .022, _gold, id: id);
        break;
      case 16:
        _person(b, id, -.48, 0, s: 1.15, c: _navy);
        _vTicket(b, id);
        break;
      case 17:
        _vTrain(b, id, cars: 3);
        break;
      case 18:
        _vBody(b, id, c: _gold);
        b.box(-.18, -.14, .82, .36, .28, .13, _white, id: id);
        break;
      case 19:
        _vStop(b, id);
        final p = MeshBuilder();
        _vBody(p, id, c: _gold);
        p.box(-.16, -.12, .82, .32, .24, .10, _white, id: id);
        _place(b, p, id, .18, .63, .08, s: .66);
        break;
      case 20:
        _person(b, id, -.60, 0, s: 1.1);
        final p = MeshBuilder();
        _vBody(p, id, c: _gold);
        p.box(-.16, -.12, .82, .32, .24, .10, _white, id: id);
        _place(b, p, id, .60, .10, .08, s: .66);
        break;
      case 21:
        b.box(-.54, -.22, .05, 1.08, .44, .69, _ink, id: id);
        b.box(-.43, .224, .31, .86, .02, .29, _glass, id: id);
        for (var i = 0; i < 4; i++) {
          b.box(-.35 + i * .19, .248, .39, .12, .012, .10, _white, id: id);
        }
        break;
      case 22:
        _vTicket(b, id, type: 1);
        _oval(b, id, -.38, .077, .34, .13, .02, .15, _stone);
        break;
      case 23:
        _ground(b, id, c: _glass);
        _vFerry(b, id);
        break;
    }
    return b;
  }
  if (id.startsWith('t079_')) {
    switch (n) {
      case 1:
        _vBody(b, id, l: 1.15, w: .62, roof: .79, cabin: .60, c: _green);
        break;
      case 2:
        _vBody(b, id, l: 1.37, w: .67, roof: .80, cabin: .51, c: _navy);
        break;
      case 3:
        _vBody(b, id, l: 1.58, w: .72, roof: .82, cabin: .46, c: _red);
        break;
      case 4:
        _vBody(b, id, l: 1.90, w: .80, roof: .85, cabin: .44, c: _stone);
        break;
      case 5:
        _vBody(b, id, l: 1.60, roof: .80, c: _pink, type: 1);
        break;
      case 6:
        _vBody(b, id, l: 1.78, w: .84, roof: .67, cabin: .32, c: _red);
        break;
      case 7:
        _vBody(b, id, l: 1.90, w: .81, roof: .90, cabin: .34, c: _navy);
        b.box(-.92, -.40, .46, .52, .80, .09, _ink, id: id);
        for (final y in [-.40, .33]) {
          b.box(-.93, y, .53, .54, .07, .20, _navy, id: id);
        }
        break;
      case 8:
        _vBody(b, id, l: 1.95, w: .75, roof: .86, cabin: .72, c: _wood);
        break;
      case 9:
        _vBody(b, id, l: 1.94, w: .88, roof: 1.10, cabin: .71, c: _green);
        break;
      case 10:
        _car(b, id, c: _navy, kind: 2, length: 1.94, height: .67);
        break;
      case 15:
        _vTruck(b, id, 0);
        break;
      case 16:
        _vTruck(b, id, 1);
        break;
      case 17:
        _vTruck(b, id, 2);
        break;
      case 41:
        _vTruck(b, id, 3);
        break;
      case 42:
        _vTruck(b, id, 4);
        break;
      case 43:
        _vTruck(b, id, 5);
        break;
      case 44:
        _vTruck(b, id, 6);
        break;
    }
    return b;
  }
  if (id.startsWith('t080_')) {
    if (n == 1) {
      _roadScene(b, id, 117);
    } else if (n == 2) {
      _ground(b, id, c: _road);
      b.box(-.82, -.68, .08, 1.64, 1.36, .17, _stone, id: id);
      for (final x in [-.49, .49])
        for (final y in [-.36, .36]) {
          {
            b.box(x - .24, y - .23, .25, .48, .46, .52, _wall, id: id);
          }
        }
    } else
      _vSign(b, id, n);
    return b;
  }
  _ground(b, id, c: n == 1 || n == 2 || n == 3 ? _glass : _road);
  if (n == 1 || n == 2) {
    for (final x in [-1.0, 1.0]) {
      b.box(x - .16, -.49, .08, .32, .98, .78, _stone, id: id);
    }
    b.box(-1.30, -.56, .86, 2.60, 1.12, .12, _stone, id: id);
    for (final y in [-.55, .55]) {
      b.box(-1.30, y, .98, 2.60, .045, .17, _navy, id: id);
    }
    final p = MeshBuilder();
    if (n == 1) {
      _vFerry(p, id);
    } else {
      _vBody(p, id, c: _red);
    }
    _place(
      b,
      p,
      id,
      -.92 + 1.84 * t,
      n == 1 ? .12 : 0,
      n == 1 ? .08 : 1.00,
      s: .44,
    );
  } else if (n == 3) {
    final p = MeshBuilder();
    _vFerry(p, id);
    _place(b, p, id, -.96 + 1.92 * t, 0, .08, s: .51);
  } else if (n == 4 || n == 5) {
    final p = MeshBuilder();
    _vBody(p, id, c: _gold);
    p.box(-.15, -.13, .82, .30, .26, .11, _white, id: id);
    _place(b, p, id, .33, -.28, .08, s: .75);
    final q = n == 4 ? t : 1 - t;
    _person(b, id, -.81 + .83 * q, .74 - .54 * q, s: .68, c: _pink);
  } else if (n == 6 || n == 7) {
    b.box(-1.5, -.30, .08, 3.0, .60, .02, _stone, id: id);
    for (var i = 0; i < 5; i++) {
      b.box(-1.32 + i * .56, -.02, .105, .35, .04, .014, _gold, id: id);
    }
    final p = MeshBuilder();
    _vBody(p, id, c: _red);
    final q = n == 6 ? t : 1 - t;
    _place(b, p, id, -.98 + 1.96 * q, .85 - .85 * q, .12, s: .49);
  } else if (n == 8 || n == 9) {
    for (var i = 0; i < 7; i++) {
      b.box(
        -1.12 + i * .32,
        -.50,
        .08,
        .32,
        1.0,
        .13 + i * .16,
        _stone,
        id: id,
      );
    }
    final q = n == 9 ? t : 1 - t;
    _person(b, id, -1.0 + 1.95 * q, 0, z: .21 + .96 * q, s: .55, c: _red);
  } else if (n == 10) {
    b.box(-1.50, -1.05, .08, 1.55, 1.25, .26, _stone, id: id);
    final a = -math.pi / 2 + t * math.pi / 2;
    _person(
      b,
      id,
      .12 + .75 * math.cos(a),
      .22 + .75 * math.sin(a),
      s: .62,
      c: _red,
    );
  } else {
    for (var i = 0; i < 16; i++) {
      final a = i * math.pi / 16, q = (i + 1) * math.pi / 16;
      b.face(
        [
          V3(-1.18, .65 * math.cos(a), .10 + .72 * math.sin(a)),
          V3(1.18, .65 * math.cos(a), .10 + .72 * math.sin(a)),
          V3(1.18, .65 * math.cos(q), .10 + .72 * math.sin(q)),
          V3(-1.18, .65 * math.cos(q), .10 + .72 * math.sin(q)),
        ],
        _stone,
        id: id,
      );
    }
    final p = MeshBuilder();
    _vBody(p, id, c: _red);
    _place(b, p, id, -1.02 + 2.04 * t, 0, .09, s: .52);
  }
  return b;
}

String? transportStudyNote(String id) => transportIds.contains(id)
    ? 'Illustrative transport or traffic vocabulary. Traffic rules, sign details, fares and vehicle classes vary by location.'
    : null;

/// Vehicle-part vocabulary and childcare objects, with original study geometry.
const carPartIds = <String>{
  't081_01',
  't081_02',
  't081_03',
  't081_04',
  't081_05',
  't081_06',
  't081_07',
  't081_010',
  't081_011',
  't081_012',
  't081_013',
  't081_014',
  't081_015',
  't081_016',
  't081_019',
  't081_020',
  't081_021',
  't081_022',
  't081_023',
  't081_024',
  't081_025',
  't081_028',
  't081_029',
  't081_030',
  't081_031',
  't081_032',
  't081_033',
  't081_134',
  't081_135',
  't081_136',
  't081_137',
  't081_143',
  't081_144',
  't081_145',
  't081_146',
  't081_148',
  't081_149',
  't081_152',
  't081_153',
  't081_154',
  't081_155',
  't081_156',
  't081_157',
  't081_158',
};
const childcareIds = <String>{
  't069_01',
  't069_02',
  't069_03',
  't069_04',
  't069_05',
  't069_06',
  't069_0A',
  't069_0B',
  't069_0C',
  't069_0D',
  't069_0E',
  't069_0F',
  't069_0G',
  't069_0H',
  't069_17',
  't069_18',
  't069_19',
  't069_110',
  't069_112',
  't069_113',
  't069_118',
  't069_119',
  't069_120',
  't069_121',
  't069_122',
  't069_126',
  't069_127',
  't069_128',
  't069_129',
};
const practicalIds = <String>{...carPartIds, ...childcareIds};
const practicalActionIds = <String>{
  't069_0A',
  't069_0B',
  't069_0C',
  't069_0D',
  't069_0E',
  't069_0F',
  't069_0G',
  't069_0H',
};
bool hasPracticalAction(String id) => practicalActionIds.contains(id);
List<MeshFace> practicalFaces(String id) => practicalIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_practical(id, .35).faces),
      )
    : const [];
List<MeshFace> practicalActionFaces(String id, double phase) =>
    hasPracticalAction(id)
    ? List.unmodifiable(
        _practical(
          id,
          phase.isFinite ? phase.clamp(0.0, 1.0).toDouble() : 0.0,
        ).faces,
      )
    : const [];
void _partGauge(MeshBuilder b, String id, int n) {
  _rod(b, id, const V3(0, 0, .74), const V3(0, .15, .74), .60, _ink);
  _rod(b, id, const V3(0, .153, .74), const V3(0, .18, .74), .51, _white);
  for (var i = 0; i < 12; i++) {
    final a = math.pi * .25 + i * math.pi * 1.5 / 11;
    _rod(
      b,
      id,
      V3(.39 * math.cos(a), .19, .74 + .39 * math.sin(a)),
      V3(.47 * math.cos(a), .19, .74 + .47 * math.sin(a)),
      .013,
      _ink,
    );
  }
  final a = n == 19
      ? .7
      : n == 20
      ? 1.7
      : n == 22
      ? 2.6
      : 3.9;
  _rod(
    b,
    id,
    const V3(0, .21, .74),
    V3(.36 * math.cos(a), .21, .74 + .36 * math.sin(a)),
    .025,
    _red,
  );
  _oval(b, id, 0, .22, .74, .045, .027, .045, _ink);
  if (n == 19) {
    b.box(-.12, .185, .33, .24, .022, .09, _wood, id: id);
    _rod(b, id, const V3(.12, .20, .39), const V3(.21, .20, .44), .022, _wood);
  } else if (n == 22) {
    b.box(-.085, .185, .32, .17, .022, .17, _ink, id: id);
    b.box(-.05, .21, .36, .10, .008, .09, _white, id: id);
  } else if (n == 23) {
    _rod(b, id, const V3(0, .185, .34), const V3(0, .185, .49), .022, _red);
    _oval(b, id, 0, .20, .33, .045, .015, .045, _red);
  } else if (n == 20) {
    for (var i = 0; i < 5; i++) {
      b.box(-.17 + i * .075, .185, .31, .042, .025, .075, _ink, id: id);
    }
  }
}

void _partSeat(MeshBuilder b, String id, {double w = .64, bool belt = false}) {
  b.box(-w / 2, -.35, .12, w, .71, .18, _navy, id: id);
  b.box(-w / 2, -.35, .30, w, .20, .84, _navy, id: id);
  b.box(-w * .24, -.31, 1.17, w * .48, .14, .25, _ink, id: id);
  for (var i = 0; i < 4; i++) {
    b.box(-w * .44 + i * w * .22, -.135, .41, .012, .015, .63, _stone, id: id);
  }
  if (belt) {
    _rod(b, id, V3(-w * .45, -.11, 1.09), V3(w * .40, .21, .36), .040, _gold);
    _rod(b, id, V3(-w * .42, .20, .36), V3(w * .40, .21, .36), .035, _gold);
    b.box(w * .37, .17, .29, .09, .08, .14, _red, id: id);
  }
}

void _partBattery(MeshBuilder b, String id) {
  b.box(-.57, -.33, .05, 1.14, .66, .77, _ink, id: id);
  b.box(-.59, -.35, .82, 1.18, .70, .10, _stone, id: id);
  for (final x in [-.35, .35]) {
    b.cylinder(
      x,
      0,
      .92,
      .095,
      .13,
      x < 0 ? _red : _silverCity,
      id: id,
      sides: 20,
    );
    b.box(x - .12, .337, .36, .24, .018, .05, _white, id: id);
    if (x < 0) b.box(x - .025, .339, .26, .05, .018, .25, _white, id: id);
  }
}

void _partRadio(MeshBuilder b, String id, int n) {
  b.box(-.72, -.21, .05, 1.44, .42, .64, _ink, id: id);
  b.box(-.60, .214, .36, 1.20, .020, .21, _navy, id: id);
  if (n == 30) {
    b.box(-.38, .235, .42, .76, .023, .085, _ink, id: id);
  } else
    for (var i = 0; i < 5; i++) {
      {
        b.box(-.46 + i * .19, .235, .41, .11, .008, .075, _glass, id: id);
      }
    }
  for (final x in [-.52, .52]) {
    _rod(b, id, V3(x, .214, .19), V3(x, .27, .19), .092, _silverCity);
  }
  for (var i = 0; i < 4; i++) {
    b.box(-.26 + i * .17, .22, .13, .11, .025, .07, _stone, id: id);
  }
}

void _partVent(MeshBuilder b, String id, bool heat) {
  b.box(-.63, -.19, .05, 1.26, .38, .79, _ink, id: id);
  for (var i = 0; i < 7; i++) {
    b.box(-.56, .195, .15 + i * .085, 1.12, .03, .038, _stone, id: id);
  }
  for (var i = 0; i < 4; i++)
    for (var j = 0; j < 4; j++) {
      final x = -.48 + i * .30, y = .22 + j * .15, z = .92 + j * .09;
      _rod(
        b,
        id,
        V3(x, y, z),
        V3(x + .04 * math.sin(j), y + .12, z + .07),
        .015,
        heat ? _red : _glass,
      );
    }
}

void _partCan(MeshBuilder b, String id, int n) {
  final c = n == 155
      ? _wood
      : n == 156
      ? _green
      : _red;
  b.box(-.36, -.22, .05, .72, .44, .92, c, id: id);
  b.box(-.19, -.10, .97, .38, .20, .14, _ink, id: id);
  b.box(-.23, .226, .34, .46, .014, .30, _white, id: id);
  if (n == 154) {
    _rod(b, id, const V3(.34, 0, .91), const V3(.59, 0, 1.13), .048, _ink);
  }
  if (n == 155) b.cylinder(0, 0, 1.11, .10, .11, _wood, id: id, sides: 20);
  if (n == 156) b.cylinder(0, 0, 1.11, .12, .075, _white, id: id, sides: 24);
}

void _partHighlight(MeshBuilder b, String id, int n) {
  _vBody(b, id, l: 1.85, w: .83, roof: .87, c: _navy);
  switch (n) {
    case 1:
      b.box(-.27, -.09, .79, .32, .18, .12, _gold, id: id);
      _rod(
        b,
        id,
        const V3(-.11, 0, .78),
        const V3(.01, 0, .87),
        .025,
        _silverCity,
      );
      break;
    case 2:
      b.face(
        [
          const V3(.57, -.35, .46),
          const V3(.57, .35, .46),
          const V3(.39, .35, .87),
          const V3(.39, -.35, .87),
        ],
        _gold,
        id: id,
      );
      break;
    case 3:
      for (final y in [-.21, .21]) {
        _rod(b, id, V3(.56, y, .50), V3(.43, y - .10, .73), .027, _gold);
      }
      break;
    case 4:
      for (final y in [-.27, .27]) {
        b.box(.93, y - .07, .38, .035, .14, .07, _gold, id: id);
      }
      break;
    case 5:
      for (final y in [-.28, .28]) {
        b.box(.927, y - .09, .29, .035, .18, .12, _white, id: id);
      }
      break;
    case 6:
      b.box(.57, -.41, .461, .35, .82, .04, _gold, id: id);
      break;
    case 7:
      b.box(.927, -.43, .19, .08, .86, .09, _gold, id: id);
      break;
    case 13:
      for (final y in [-.28, .28]) {
        b.box(-.965, y - .09, .29, .04, .18, .12, _red, id: id);
      }
      b.box(-.97, -.18, .38, .04, .36, .055, _gold, id: id);
      break;
    case 14:
      for (final y in [-.28, .28]) {
        b.box(-.966, y - .09, .29, .04, .18, .12, _gold, id: id);
      }
      break;
    case 15:
      b.box(-.973, -.24, .19, .045, .48, .14, _white, id: id);
      for (var i = 0; i < 5; i++) {
        b.box(-1.019, -.18 + i * .075, .23, .013, .037, .06, _ink, id: id);
      }
      break;
    case 149:
      b.box(-.93, -.41, .46, .36, .82, .045, _gold, id: id);
      break;
  }
}

void _partTire(MeshBuilder b, String id, bool spare) {
  b.vessel(0, 0, .05, .66, .32, _ink, _ink, id: id, wall: .20, sides: 40);
  if (!spare) {
    b.cylinder(0, 0, .09, .45, .23, _silverCity, id: id, sides: 32);
    for (var i = 0; i < 5; i++) {
      final a = i * math.pi * 2 / 5;
      _rod(
        b,
        id,
        V3(.16 * math.cos(a), .16 * math.sin(a), .33),
        V3(.36 * math.cos(a), .36 * math.sin(a), .33),
        .045,
        _ink,
      );
    }
  } else {
    b.cylinder(0, 0, .09, .45, .21, _stone, id: id, sides: 32);
    b.vessel(0, 0, .31, .16, .03, _ink, _ink, id: id, wall: .07, sides: 24);
  }
  for (var i = 0; i < 24; i++) {
    final a = i * math.pi / 12;
    _rod(
      b,
      id,
      V3(.655 * math.cos(a), .655 * math.sin(a), .07),
      V3(.655 * math.cos(a + .07), .655 * math.sin(a + .07), .34),
      .015,
      _stone,
    );
  }
}

MeshBuilder _carPart(String id) {
  final b = MeshBuilder(), n = int.parse(id.split('_').last);
  if ([1, 2, 3, 4, 5, 6, 7, 13, 14, 15, 149].contains(n)) {
    _partHighlight(b, id, n);
    return b;
  }
  switch (n) {
    case 10:
      _partTire(b, id, false);
      break;
    case 11:
      _rod(
        b,
        id,
        const V3(-.75, 0, .29),
        const V3(-.40, 0, .29),
        .095,
        _silverCity,
      );
      _oval(b, id, 0, 0, .29, .47, .25, .23, _silverCity);
      _rod(
        b,
        id,
        const V3(.40, 0, .29),
        const V3(.89, 0, .29),
        .095,
        _silverCity,
      );
      break;
    case 12:
      b.box(-.60, -.39, .05, 1.20, .78, .53, _stone, id: id);
      for (var i = 0; i < 4; i++) {
        b.box(-.51 + i * .26, -.41, .05, .05, .82, .56, _ink, id: id);
      }
      _rod(
        b,
        id,
        const V3(.45, 0, .58),
        const V3(.79, 0, .89),
        .070,
        _silverCity,
      );
      break;
    case 16:
      _rod(b, id, const V3(0, -.12, .68), const V3(0, .03, .68), .41, _ink);
      for (final q in [-1.0, 1.0]) {
        _rod(b, id, const V3(0, .05, .68), V3(q * .31, .05, .92), .055, _ink);
      }
      _oval(b, id, 0, .17, .76, .54, .26, .46, _white);
      break;
    case 19:
    case 20:
    case 22:
    case 23:
      _partGauge(b, id, n);
      break;
    case 21:
      b.box(-.68, -.15, .05, 1.36, .30, .68, _ink, id: id);
      b.box(-.59, .155, .22, 1.18, .020, .31, _white, id: id);
      for (var i = 0; i < 6; i++) {
        b.box(-.52 + i * .18, .18, .29, .11, .012, .17, _stone, id: id);
      }
      break;
    case 24:
      _rod(b, id, const V3(0, 0, .10), const V3(0, 0, .56), .13, _ink);
      b.cylinder(
        0,
        0,
        .56,
        .14,
        .48,
        _silverCity,
        id: id,
        sides: 24,
        topRadius: .43,
      );
      b.vessel(
        0,
        0,
        1.04,
        .44,
        .10,
        _silverCity,
        _ink,
        id: id,
        wall: .055,
        sides: 32,
      );
      break;
    case 25:
    case 134:
      _rod(b, id, const V3(0, 0, .66), const V3(0, .12, .66), .36, _stone);
      b.box(-.045, .122, .47, .09, .016, .38, _ink, id: id);
      b.box(.31, .03, .57, .57, .085, .13, _silverCity, id: id);
      _oval(b, id, .91, .03, .64, .20, .09, .18, n == 25 ? _navy : _gold);
      break;
    case 28:
    case 29:
      _partVent(b, id, n == 29);
      break;
    case 30:
    case 31:
      _partRadio(b, id, n);
      break;
    case 32:
      b.cylinder(0, 0, .05, .19, .54, _silverCity, id: id, sides: 28);
      b.cylinder(0, 0, .59, .28, .18, _ink, id: id, sides: 24);
      b.cylinder(0, 0, .77, .20, .10, _ink, id: id, sides: 24);
      break;
    case 33:
      b.box(-.65, -.39, .05, 1.30, .78, .57, _navy, id: id);
      b.box(-.57, .395, .16, 1.14, .04, .37, _ink, id: id);
      b.face(
        [
          const V3(-.57, .44, .18),
          const V3(.57, .44, .18),
          const V3(.57, .82, .06),
          const V3(-.57, .82, .06),
        ],
        _stone,
        id: id,
      );
      break;
    case 135:
      _partSeat(b, id);
      break;
    case 136:
      _partSeat(b, id, belt: true);
      break;
    case 137:
      _partSeat(b, id, w: 1.36);
      break;
    case 143:
      _partBattery(b, id);
      break;
    case 144:
      b.box(-.48, -.22, .05, .96, .44, .14, _stone, id: id);
      _rod(b, id, const V3(-.30, 0, .18), const V3(.38, 0, .67), .075, _ink);
      _rod(
        b,
        id,
        const V3(.38, 0, .67),
        const V3(.46, 0, .72),
        .045,
        _silverCity,
      );
      break;
    case 145:
    case 146:
      _rod(
        b,
        id,
        const V3(0, 0, .11),
        const V3(.20, 0, .89),
        .048,
        _silverCity,
      );
      b.box(
        n == 145 ? -.19 : -.35,
        -.10,
        .08,
        n == 145 ? .38 : .70,
        .20,
        .39,
        _ink,
        id: id,
      );
      for (var i = 0; i < 4; i++) {
        b.box(
          n == 145 ? -.17 : -.31,
          .103,
          .12 + i * .08,
          n == 145 ? .34 : .62,
          .012,
          .025,
          _stone,
          id: id,
        );
      }
      break;
    case 148:
      b.vessel(0, 0, .05, .40, .16, _ink, _ink, id: id, wall: .13, sides: 32);
      _rod(
        b,
        id,
        const V3(0, 0, .18),
        const V3(.16, 0, .96),
        .055,
        _silverCity,
      );
      _oval(b, id, .16, 0, 1.03, .20, .17, .17, _ink);
      break;
    case 152:
      for (final q in [-1.0, 1.0]) {
        final c = q < 0 ? _red : _ink;
        for (var i = 0; i < 25; i++) {
          final a = i * math.pi * 2 / 25, k = (i + 1) * math.pi * 2 / 25;
          _rod(
            b,
            id,
            V3(q * .47 + .36 * math.cos(a), .36 * math.sin(a), .10),
            V3(q * .47 + .36 * math.cos(k), .36 * math.sin(k), .10),
            .03,
            c,
          );
        }
        for (final y in [-.055, .055]) {
          _rod(b, id, V3(q * .47, y, .17), V3(q * .47 + .29, y, .34), .06, c);
        }
      }
      break;
    case 153:
      _partTire(b, id, true);
      break;
    case 154:
    case 155:
    case 156:
      final p = MeshBuilder();
      _vBody(p, id, c: _navy);
      _place(b, p, id, -.58, 0, .05, s: .80);
      final v = MeshBuilder();
      _partCan(v, id, n);
      _place(b, v, id, .78, .12, .05, s: .78);
      break;
    case 157:
      final p = MeshBuilder();
      _vBody(p, id, c: _navy);
      _place(b, p, id, -.50, 0, .05, s: .80);
      b.box(.60, -.22, .05, .46, .44, .82, _stone, id: id);
      b.box(.65, .226, .55, .36, .02, .18, _glass, id: id);
      _rod(b, id, const V3(.60, 0, .36), const V3(-1.18, 0, .35), .027, _ink);
      break;
    case 158:
      _partBattery(b, id);
      b.box(.70, -.23, .05, .49, .46, .68, _navy, id: id);
      b.box(.76, .235, .49, .37, .02, .13, _glass, id: id);
      _rod(b, id, const V3(.70, .12, .20), const V3(.35, .12, .98), .033, _red);
      break;
  }
  return b;
}

void _baby(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double s = 1,
  Color c = _pink,
}) {
  _oval(b, id, x, y, z + .26 * s, .19 * s, .13 * s, .27 * s, c);
  _oval(b, id, x, y, z + .57 * s, .17 * s, .16 * s, .17 * s, _skin);
  for (final q in [-1.0, 1.0]) {
    _oval(
      b,
      id,
      x + q * .16 * s,
      y,
      z + .40 * s,
      .068 * s,
      .065 * s,
      .09 * s,
      _skin,
    );
    _oval(
      b,
      id,
      x + q * .085 * s,
      y + .035 * s,
      z + .06 * s,
      .075 * s,
      .10 * s,
      .08 * s,
      c,
    );
  }
}

void _childBottle(
  MeshBuilder b,
  String id, {
  double x = 0,
  double y = 0,
  double z = .05,
  double s = 1,
}) {
  b.cylinder(x, y, z, .22 * s, .61 * s, _white, id: id, sides: 24);
  b.cylinder(x, y, z + .61 * s, .23 * s, .12 * s, _blueCity, id: id, sides: 24);
  _oval(b, id, x, y, z + .82 * s, .11 * s, .11 * s, .13 * s, _skin);
  for (var i = 0; i < 4; i++) {
    b.box(
      x + .08 * s,
      y + .21 * s,
      z + (.15 + i * .11) * s,
      .10 * s,
      .008,
      .016 * s,
      _navy,
      id: id,
    );
  }
}

void _childSeat(MeshBuilder b, String id, int kind) {
  final high = kind == 1, walker = kind == 2;
  final h = high
      ? .86
      : walker
      ? .48
      : .25;
  b.box(-.38, -.30, h, .76, .60, .10, _pink, id: id);
  b.box(-.38, -.32, h + .10, .76, .12, .52, _pink, id: id);
  if (high || walker) {
    for (final x in [-.36, .36])
      for (final y in [-.30, .30]) {
        {
          _rod(b, id, V3(x * 1.3, y * 1.2, .09), V3(x, y, h), .039, _stone);
        }
      }
    b.box(-.48, .10, h + .32, .96, .34, .07, _white, id: id);
    if (walker) {
      b.vessel(
        0,
        0,
        .10,
        .66,
        .09,
        _blueCity,
        _blueCity,
        id: id,
        wall: .09,
        sides: 32,
      );
      for (final x in [-.43, .43])
        for (final y in [-.36, .36]) {
          {
            _vWheel(b, id, x, y, .09, .08);
          }
        }
    }
  } else {
    for (final q in [-1.0, 1.0]) {
      _rod(b, id, V3(q * .30, -.17, h + .57), V3(0, .13, h + .17), .034, _ink);
    }
    b.box(-.065, .13, h + .12, .13, .08, .10, _gold, id: id);
    b.box(-.48, -.35, .05, .96, .70, .13, _ink, id: id);
  }
}

void _childDiaper(MeshBuilder b, String id, bool cloth) {
  final c = cloth ? _blueCity : _white;
  foodPrism(
    b,
    id,
    const [
      Offset(-.50, -.43),
      Offset(.50, -.43),
      Offset(.24, 0),
      Offset(.45, .43),
      Offset(-.45, .43),
      Offset(-.24, 0),
    ],
    .05,
    .075,
    c,
  );
  for (final q in [-1.0, 1.0]) {
    b.box(
      q * .40 - .07,
      -.35,
      .13,
      .14,
      .15,
      .025,
      cloth ? _white : _pink,
      id: id,
    );
  }
  if (cloth)
    for (var i = 0; i < 5; i++) {
      b.box(-.16 + i * .08, -.21, .13, .018, .42, .007, _white, id: id);
    }
}

void _childRocking(MeshBuilder b, String id) {
  for (final x in [-.36, .36]) {
    for (var i = 0; i < 16; i++) {
      final a = -.85 + i * 1.7 / 16, q = a + 1.7 / 16;
      _rod(
        b,
        id,
        V3(x, .69 * math.sin(a), .07 + .26 * (1 - math.cos(a))),
        V3(x, .69 * math.sin(q), .07 + .26 * (1 - math.cos(q))),
        .035,
        _wood,
      );
    }
    for (final y in [-.30, .30]) {
      _rod(b, id, V3(x, y, .14), V3(x, y, .56), .037, _wood);
    }
  }
  b.box(-.42, -.36, .56, .84, .72, .10, _wood, id: id);
  b.box(-.42, -.38, .66, .84, .09, .75, _wood, id: id);
  for (final x in [-.45, .45]) {
    _rod(b, id, V3(x, -.28, .90), V3(x, .31, .90), .035, _wood);
  }
}

void _childStroller(MeshBuilder b, String id) {
  for (final x in [-.37, .37])
    for (final y in [-.42, .42]) {
      {
        _vWheel(b, id, x, y, .14, .13);
      }
    }
  for (final x in [-.37, .37]) {
    _rod(b, id, V3(x, -.42, .14), V3(x, .24, .78), .034, _silverCity);
    _rod(b, id, V3(x, .42, .14), V3(x, -.30, 1.18), .034, _silverCity);
  }
  b.box(-.40, -.30, .55, .80, .62, .12, _navy, id: id);
  b.box(-.40, -.34, .67, .80, .09, .56, _navy, id: id);
  _oval(b, id, 0, -.17, 1.22, .43, .30, .22, _pink);
  _rod(
    b,
    id,
    const V3(-.37, -.30, 1.18),
    const V3(.37, -.30, 1.18),
    .047,
    _ink,
  );
}

void _childTable(MeshBuilder b, String id) {
  b.box(-.72, -.39, .08, 1.44, .78, .74, _wood, id: id);
  b.box(-.76, -.43, .82, 1.52, .86, .10, _white, id: id);
  b.box(-.72, -.39, .92, 1.44, .07, .12, _pink, id: id);
  for (var i = 0; i < 2; i++) {
    b.box(-.64, .395, .18 + i * .26, 1.28, .025, .16, _wall, id: id);
  }
}

void _childToys(MeshBuilder b, String id) {
  for (var i = 0; i < 4; i++) {
    b.box(
      -.61 + i * .29,
      -.22,
      .05,
      .26,
      .26,
      .25,
      [_red, _gold, _green, _blueCity][i],
      id: id,
    );
  }
  _oval(b, id, -.42, .27, .23, .19, .19, .19, _pink);
  _oval(b, id, .45, .26, .25, .20, .12, .20, _wood);
  _oval(b, id, .45, .26, .54, .13, .11, .13, _wood);
  for (final q in [-1.0, 1.0]) {
    _oval(b, id, .45 + q * .10, .26, .63, .065, .055, .068, _wood);
  }
}

void _childPacifier(MeshBuilder b, String id) {
  _oval(b, id, 0, 0, .20, .41, .28, .08, _blueCity);
  _oval(b, id, 0, 0, .36, .12, .12, .18, _skin);
  for (var i = 0; i < 24; i++) {
    final a = i * math.pi / 12, q = (i + 1) * math.pi / 12;
    _rod(
      b,
      id,
      V3(.18 * math.cos(a), 0, .12 + .13 * math.sin(a)),
      V3(.18 * math.cos(q), 0, .12 + .13 * math.sin(q)),
      .029,
      _pink,
    );
  }
}

MeshBuilder _childcare(String id, double t) {
  final b = MeshBuilder(), wave = math.sin(math.pi * t);
  switch (id) {
    case 't069_01':
      _person(b, id, -.35, 0, s: 1.35);
      _baby(b, id, .30, .17, .72, s: .75);
      break;
    case 't069_02':
      _childStroller(b, id);
      break;
    case 't069_03':
      _person(b, id, -.58, 0, s: 1.18, c: _green);
      final p = MeshBuilder();
      _childToys(p, id);
      _place(b, p, id, .49, .24, .05, s: .60);
      break;
    case 't069_04':
      b.box(-.72, -.32, .05, 1.44, .64, 1.23, _wood, id: id);
      for (var i = 0; i < 3; i++)
        for (var j = 0; j < 2; j++) {
          final x = -.66 + i * .45, z = .15 + j * .56;
          b.box(x, .325, z, .39, .025, .48, _ink, id: id);
          b.box(
            x + .07,
            .353,
            z + .09,
            .25,
            .18,
            .24,
            [_pink, _green, _gold][i],
            id: id,
          );
        }
      break;
    case 't069_05':
      _childToys(b, id);
      break;
    case 't069_06':
      _childRocking(b, id);
      break;
    case 't069_0A':
    case 't069_0G':
      _ground(b, id);
      _person(b, id, -.72, 0, s: 1.25);
      _person(b, id, .72, 0, s: 1.20, c: _green);
      final q = id == 't069_0A' ? t : 1 - t;
      _baby(b, id, -.51 + 1.02 * q, .20, .59 + .08 * wave, s: .78);
      break;
    case 't069_0B':
      _person(b, id, 0, 0, s: 1.40);
      _baby(b, id, .20, .22, .68 + .29 * t, s: .83);
      break;
    case 't069_0C':
      // Caregiver and fully clothed, blanket-covered baby, no anatomical exposure.
      _childRocking(b, id);
      _person(b, id, 0, -.10, z: .30, s: .90, c: _green);
      _baby(b, id, .23, .24, .82 + .035 * wave, s: .62);
      _oval(b, id, .23, .34, .93 + .035 * wave, .24, .11, .24, _white);
      break;
    case 't069_0D':
      _childSeat(b, id, 1);
      _baby(b, id, 0, 0, .98, s: .64);
      final x = .85 - .55 * t;
      _childBottle(b, id, x: x, y: .25, z: 1.08 + .13 * wave, s: .42);
      break;
    case 't069_0E':
      _childTable(b, id);
      _oval(b, id, -.31, .04, 1.06, .20, .17, .14, _skin);
      _oval(b, id, .05, .04, 1.03, .26, .16, .10, _pink);
      // Fully clothed infant; diaper held above the changing mat.
      final p = MeshBuilder();
      _childDiaper(p, id, false);
      _place(b, p, id, .47 - .38 * t, .07, 1.16 + .18 * wave, s: .42);
      break;
    case 't069_0F':
      _childRocking(b, id);
      _person(b, id, 0, -.10, z: .30, s: .89, c: _green);
      _baby(b, id, .32, .28, .76, s: .60);
      _openBook(b, id, x: .30, y: .46, z: 1.12 + .045 * wave, s: .40);
      break;
    case 't069_0H':
      final p = MeshBuilder();
      _childRocking(p, id);
      _person(p, id, 0, -.10, z: .30, s: .90, c: _green);
      _baby(p, id, .25, .24, .83, s: .62);
      final a = .10 * math.sin(t * math.pi * 2);
      for (final f in p.faces) {
        b.face(
          f.vertices
              .map(
                (v) => V3(
                  v.x,
                  v.y * math.cos(a) - v.z * math.sin(a),
                  .13 + v.y * math.sin(a) + v.z * math.cos(a),
                ),
              )
              .toList(),
          f.color,
          id: id,
        );
      }
      break;
    case 't069_17':
      _childSeat(b, id, 1);
      break;
    case 't069_18':
      _oval(b, id, 0, 0, .18, .42, .39, .07, _pink);
      b.vessel(
        0,
        -.29,
        .20,
        .24,
        .05,
        _pink,
        _white,
        id: id,
        wall: .045,
        sides: 24,
      );
      _oval(b, id, 0, .10, .26, .09, .08, .022, _gold);
      break;
    case 't069_19':
      _childTable(b, id);
      break;
    case 't069_110':
      b.vessel(
        0,
        0,
        .05,
        .51,
        .28,
        _pink,
        _white,
        id: id,
        wall: .10,
        sides: 32,
      );
      b.vessel(
        0,
        0,
        .33,
        .50,
        .07,
        _white,
        _white,
        id: id,
        wall: .10,
        sides: 32,
      );
      b.box(-.30, -.40, .37, .60, .13, .33, _pink, id: id);
      break;
    case 't069_112':
      _childSeat(b, id, 2);
      break;
    case 't069_113':
      _childSeat(b, id, 3);
      break;
    case 't069_118':
      b.cylinder(0, 0, .05, .32, .85, _white, id: id, sides: 28);
      b.cylinder(0, 0, .90, .32, .12, _pink, id: id, sides: 28);
      for (var i = 0; i < 7; i++) {
        final a = i * 2.4;
        b.cylinder(
          .17 * math.cos(a),
          .17 * math.sin(a),
          1.02,
          .023,
          .013,
          _ink,
          id: id,
          sides: 8,
        );
      }
      break;
    case 't069_119':
      b.box(-.30, -.18, .05, .60, .36, .84, _white, id: id);
      b.cylinder(0, 0, .89, .14, .17, _green, id: id, sides: 20);
      b.box(-.12, -.08, 1.06, .40, .16, .08, _green, id: id);
      _cross(b, id, 0, .185, .51, .42, _green);
      break;
    case 't069_120':
      _childDiaper(b, id, false);
      break;
    case 't069_121':
      _childDiaper(b, id, true);
      break;
    case 't069_122':
      for (final x in [-.30, .30]) {
        for (var i = 0; i < 20; i++) {
          final a = i * math.pi / 10, q = (i + 1) * math.pi / 10;
          _rod(
            b,
            id,
            V3(x + .10 * math.cos(a), 0, .18 + .10 * math.sin(a)),
            V3(x + .10 * math.cos(q), 0, .18 + .10 * math.sin(q)),
            .022,
            _silverCity,
          );
        }
        for (final q in [-1.0, 1.0]) {
          _rod(
            b,
            id,
            V3(x + q * .10, 0, .18),
            V3(x + q * .07, 0, .85),
            .021,
            _silverCity,
          );
        }
        b.box(x - .12, -.05, .81, .24, .10, .14, _pink, id: id);
      }
      break;
    case 't069_126':
      _childBottle(b, id);
      break;
    case 't069_127':
      b.vessel(
        0,
        0,
        .05,
        .36,
        .12,
        _white,
        _white,
        id: id,
        wall: .05,
        sides: 28,
      );
      _oval(b, id, 0, 0, .40, .17, .17, .25, _skin);
      break;
    case 't069_128':
      b.vessel(
        0,
        0,
        .05,
        .37,
        .47,
        _gold,
        _white,
        id: id,
        wall: .05,
        sides: 28,
      );
      b.cylinder(0, 0, .52, .39, .10, _pink, id: id, sides: 28);
      b.box(-.22, .37, .19, .44, .02, .24, _white, id: id);
      break;
    case 't069_129':
      _childPacifier(b, id);
      break;
  }
  return b;
}

MeshBuilder _practical(String id, double t) =>
    id.startsWith('t069_') ? _childcare(id, t) : _carPart(id);
String? practicalStudyNote(String id) => practicalIds.contains(id)
    ? 'Illustrative study model; not instructions for vehicle repair, childcare, feeding or equipment installation.'
    : null;

/// Office and computer vocabulary: original model geometry.
const officeIds = <String>{
  't107_01',
  't107_02',
  't107_03',
  't107_04',
  't107_05',
  't107_06',
  't107_07',
  't107_08',
  't107_09',
  't107_011',
  't107_012',
  't107_013',
  't107_014',
  't107_0A',
  't107_0B',
  't107_0C',
  't107_0D',
  't107_0E',
  't107_0F',
  't107_115',
  't107_116',
  't107_117',
  't107_118',
  't107_119',
  't107_120',
  't107_121',
  't107_122',
  't107_123',
  't107_124',
  't107_125',
  't107_126',
  't107_127',
  't107_128',
  't107_129',
  't107_130',
  't107_131',
  't107_132',
  't107_133',
  't107_134',
  't107_135',
  't107_136',
  't107_137',
  't107_138',
  't107_139',
  't107_140',
  't107_141',
  't107_142',
  't107_143',
  't107_144',
  't107_145',
};
const computerIds = <String>{
  't108_01',
  't108_02',
  't108_03',
  't108_04',
  't108_05',
  't108_06',
  't108_07',
  't108_08',
  't108_09',
  't108_010',
  't108_011',
  't108_012',
  't108_013',
  't108_014',
  't108_015',
  't108_016',
  't108_017',
  't108_018',
  't108_019',
  't108_020',
  't108_021',
  't108_022',
};
const workplaceIds = <String>{...officeIds, ...computerIds};
const workplaceActionIds = <String>{
  't107_0A',
  't107_0B',
  't107_0C',
  't107_0D',
  't107_0E',
  't107_0F',
};
bool hasWorkplaceAction(String id) => workplaceActionIds.contains(id);
List<MeshFace> workplaceFaces(String id) => workplaceIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_workplace(id, .35).faces),
      )
    : const [];
List<MeshFace> workplaceActionFaces(String id, double phase) =>
    hasWorkplaceAction(id)
    ? List.unmodifiable(
        _workplace(
          id,
          phase.isFinite ? phase.clamp(0.0, 1.0).toDouble() : 0.0,
        ).faces,
      )
    : const [];
void _officeKeys(
  MeshBuilder b,
  String id, {
  double x = 0,
  double y = 0,
  double z = .10,
  int cols = 10,
  int rows = 4,
  double s = 1,
}) {
  b.box(
    x - cols * .065 * s,
    y - rows * .065 * s,
    z,
    cols * .13 * s,
    rows * .13 * s,
    .075 * s,
    _ink,
    id: id,
  );
  for (var i = 0; i < cols; i++)
    for (var j = 0; j < rows; j++) {
      {
        b.box(
          x + (i - cols * .5) * .13 * s + .012 * s,
          y + (j - rows * .5) * .13 * s + .012 * s,
          z + .075 * s,
          .103 * s,
          .103 * s,
          .025 * s,
          _white,
          id: id,
        );
      }
    }
}

void _officePage(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double w = .72,
  double d = .99,
  Color c = _white,
  int lines = 7,
}) {
  b.box(x - w / 2, y - d / 2, z, w, d, .025, c, id: id);
  for (var i = 0; i < lines; i++) {
    b.box(
      x - w * .37,
      y - d * .34 + i * d * .70 / lines,
      z + .026,
      w * (i % 3 == 0 ? .50 : .73),
      .014,
      .006,
      _stone,
      id: id,
    );
  }
}

void _officePrinter(MeshBuilder b, String id, int mode, {double phase = .5}) {
  b.box(-.72, -.44, .06, 1.44, .88, mode == 2 ? .91 : .57, _stone, id: id);
  final h = mode == 2 ? .97 : .63;
  b.box(-.67, -.40, h, 1.34, .80, .10, _ink, id: id);
  b.box(-.49, .445, .30, .98, .025, .14, _ink, id: id);
  _officePage(b, id, 0, .51 + phase * .18, .34, w: .76, d: .58);
  for (var i = 0; i < 4; i++) {
    b.box(.38 + i * .061, -.29, h + .10, .045, .09, .019, _green, id: id);
  }
  if (mode == 1) {
    _officeKeys(b, id, x: .43, y: -.05, z: h + .10, cols: 3, rows: 3, s: .65);
  }
  if (mode == 2) b.box(-.60, .45, .09, 1.20, .025, .15, _white, id: id);
}

void _officeLoop(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double rx,
  double ry,
  double r,
  Color c,
) {
  for (var i = 0; i < 32; i++) {
    final a = i * math.pi / 16, q = (i + 1) * math.pi / 16;
    _rod(
      b,
      id,
      V3(x + rx * math.cos(a), y + ry * math.sin(a), z),
      V3(x + rx * math.cos(q), y + ry * math.sin(q), z),
      r,
      c,
    );
  }
}

void _officeRoll(
  MeshBuilder b,
  String id,
  Color c, {
  double r = .53,
  double h = .24,
}) {
  b.vessel(0, 0, .05, r, h, c, _wood, id: id, wall: .15, sides: 36);
  b.box(.25, -.09, .05, .66, .18, .024, c, id: id);
}

void _officeBottle(MeshBuilder b, String id, Color c, {int type = 0}) {
  b.cylinder(0, 0, .05, .26, .70, c, id: id, sides: 28);
  b.cylinder(0, 0, .75, .26, .10, _white, id: id, sides: 24, topRadius: .13);
  b.cylinder(
    0,
    0,
    .85,
    .13,
    .21,
    type == 0 ? _red : _ink,
    id: id,
    sides: 20,
    topRadius: type == 0 ? .055 : .13,
  );
  b.box(-.18, .262, .26, .36, .014, .28, _white, id: id);
}

void _officeType(MeshBuilder b, String id, {double phase = .5}) {
  _officeKeys(b, id, z: .14, cols: 10, rows: 4);
  b.box(-.68, -.62, .08, 1.36, .37, .48, _navy, id: id);
  _rod(b, id, const V3(-.58, -.39, .63), const V3(.58, -.39, .63), .078, _ink);
  _paper(b, id, 0, -.41, .65 + phase * .09, w: .84, h: .67, lines: 4);
}

void _officeChair(MeshBuilder b, String id) {
  b.cylinder(0, 0, .12, .08, .45, _stone, id: id, sides: 16);
  for (var i = 0; i < 5; i++) {
    final a = i * math.pi * 2 / 5;
    _rod(
      b,
      id,
      const V3(0, 0, .13),
      V3(.43 * math.cos(a), .43 * math.sin(a), .09),
      .036,
      _ink,
    );
    _oval(
      b,
      id,
      .43 * math.cos(a),
      .43 * math.sin(a),
      .075,
      .07,
      .065,
      .07,
      _ink,
    );
  }
  b.box(-.38, -.32, .57, .76, .64, .12, _navy, id: id);
  b.box(-.38, -.36, .69, .76, .12, .65, _navy, id: id);
}

void _officeCabinet(MeshBuilder b, String id, {bool drawers = false}) {
  b.box(-.59, -.36, .05, 1.18, .72, 1.58, _stone, id: id);
  for (var i = 0; i < (drawers ? 4 : 2); i++) {
    final z = .11 + i * (drawers ? .37 : .74);
    b.box(-.54, .365, z, 1.08, .035, drawers ? .32 : .68, _navy, id: id);
    b.box(
      -.17,
      .404,
      z + (drawers ? .20 : .35),
      .34,
      .05,
      .06,
      _silverCity,
      id: id,
    );
  }
}

void _officePhone(MeshBuilder b, String id) {
  _officeKeys(b, id, cols: 3, rows: 4, s: 1.15);
  _rod(b, id, const V3(-.43, -.31, .25), const V3(-.43, .31, .25), .09, _navy);
  for (final y in [-.31, .31]) {
    _oval(b, id, -.43, y, .25, .14, .12, .10, _navy);
  }
}

void _officeMouse(MeshBuilder b, String id, bool ball) {
  _oval(b, id, 0, 0, .25, .36, .53, .22, _stone);
  if (ball) {
    _oval(b, id, 0, .12, .47, .20, .20, .18, _red);
  } else {
    _rod(b, id, const V3(0, -.39, .39), const V3(0, .27, .47), .016, _ink);
    _oval(b, id, 0, .19, .49, .049, .08, .035, _ink);
  }
}

void _officeTower(MeshBuilder b, String id, int highlight) {
  b.box(-.40, -.35, .05, .80, .70, 1.65, _ink, id: id);
  for (var i = 0; i < 3; i++) {
    b.box(
      -.31,
      .355,
      1.25 + i * .13,
      .62,
      .022,
      .085,
      highlight == 3 && i == 0 ? _gold : _stone,
      id: id,
    );
  }
  _rod(
    b,
    id,
    const V3(.22, .356, .28),
    const V3(.22, .38, .28),
    .08,
    highlight == 4 ? _gold : _green,
  );
  for (var i = 0; i < 6; i++) {
    b.box(-.30 + i * .10, .354, .58, .042, .020, .32, _stone, id: id);
  }
}

void _officeCircuit(MeshBuilder b, String id, int highlight) {
  b.box(-.75, -.55, .05, 1.50, 1.10, .07, _green, id: id);
  b.box(-.29, -.29, .12, .58, .58, .13, _ink, id: id);
  for (var i = 0; i < 9; i++)
    for (final q in [-1.0, 1.0]) {
      {
        b.box(
          -.27 + i * .062,
          q * .32 - .02,
          .12,
          .031,
          .04,
          .035,
          _gold,
          id: id,
        );
      }
    }
  for (var i = 0; i < 3; i++) {
    final y = .23 + i * .10;
    b.box(
      -.61,
      y,
      .12,
      1.15,
      .064,
      .08,
      highlight == 19 && i == 1 ? _gold : _white,
      id: id,
    );
  }
  for (var i = 0; i < 5; i++) {
    b.cylinder(
      -.63,
      -.42 + i * .13,
      .12,
      .045,
      .16,
      _silverCity,
      id: id,
      sides: 12,
    );
  }
}

MeshBuilder _workplace(String id, double t) {
  final b = MeshBuilder();
  if (workplaceActionIds.contains(id)) {
    final n = id.split('_').last;
    if (n == '0A') {
      _officePhone(b, id);
      _officePage(b, id, .70, 0, .05, w: .62, d: .80);
      _rod(b, id, const V3(.51, .05, .18), V3(.90, .25 * t, .36), .027, _gold);
    } else if (n == '0B' || n == '0E') {
      _officePrinter(b, id, n == '0B' ? 1 : 2, phase: t);
    } else if (n == '0C' || n == '0D') {
      _officeType(b, id, phase: t);
      if (n == '0C') _officePage(b, id, .83, .15, .05, w: .43, d: .61);
    } else {
      for (var i = 0; i < 3; i++) {
        _officePage(
          b,
          id,
          -.58 + i * .56 * (1 - t),
          0,
          .05 + i * .05,
          w: .66,
          d: .91,
          c: [_white, _wall, _pink][i],
        );
      }
    }
    return b;
  }
  final n = int.parse(id.split('_').last);
  if (id.startsWith('t108_')) {
    switch (n) {
      case 1:
      case 3:
      case 4:
        _officeTower(b, id, n);
        break;
      case 2:
        _mediaDisc(b, id, false);
        break;
      case 5:
        b.box(-.55, -.055, .05, 1.10, .11, 1.18, _ink, id: id);
        b.box(-.30, .06, .86, .60, .020, .29, _silverCity, id: id);
        b.box(-.40, .062, .15, .80, .016, .38, _white, id: id);
        break;
      case 6:
        _computer(b, id, 0, 0, .05, s: 1.45);
        break;
      case 7:
        _officeKeys(b, id, cols: 13, rows: 5);
        break;
      case 8:
        _officeMouse(b, id, false);
        break;
      case 9:
        b.box(-.42, -.35, .05, .84, .70, .16, _ink, id: id);
        _rod(b, id, const V3(0, 0, .21), const V3(.10, 0, .93), .075, _navy);
        _oval(b, id, .10, 0, 1.02, .15, .14, .14, _red);
        break;
      case 10:
        b.box(-.75, -.21, .05, 1.50, .42, .15, _white, id: id);
        for (var i = 0; i < 5; i++)
          for (final q in [-1.0, 1.0]) {
            {
              b.box(
                -.62 + i * .26 + q * .045,
                -.05,
                .20,
                .033,
                .10,
                .008,
                _ink,
                id: id,
              );
            }
          }
        break;
      case 11:
        b.box(-.64, -.30, .05, 1.28, .60, .25, _ink, id: id);
        for (var i = 0; i < 6; i++) {
          b.cylinder(
            -.49 + i * .18,
            .22,
            .30,
            .032,
            .015,
            _green,
            id: id,
            sides: 12,
          );
        }
        for (final x in [-.50, .50]) {
          _rod(b, id, V3(x, -.27, .30), V3(x, -.27, .93), .028, _ink);
        }
        break;
      case 12:
        _officePrinter(b, id, 0);
        break;
      case 13:
        b.box(-.75, -.46, .05, 1.50, .92, .18, _stone, id: id);
        b.box(-.63, -.34, .23, 1.26, .68, .022, _glass, id: id);
        b.box(-.75, -.50, .25, 1.50, .10, .93, _ink, id: id);
        _officePage(b, id, 0, 0, .255, w: .83, d: .58);
        break;
      case 14:
        _officeKeys(b, id, cols: 11, rows: 5);
        b.box(-.72, -.39, .19, 1.44, .09, .91, _ink, id: id);
        b.box(-.64, -.295, .27, 1.28, .016, .74, _glass, id: id);
        break;
      case 15:
        _officeMouse(b, id, true);
        break;
      case 16:
        _officeLoop(b, id, 0, 0, .13, .55, .36, .037, _ink);
        for (final x in [-.56, .56]) {
          b.box(x - .12, .30, .09, .24, .23, .12, _navy, id: id);
        }
        break;
      case 17:
        b.box(-.53, -.19, .05, 1.06, .38, .66, _stone, id: id);
        b.box(-.29, .196, .24, .58, .02, .25, _ink, id: id);
        for (var i = 0; i < 5; i++) {
          b.box(-.20 + i * .085, .22, .34, .04, .016, .06, _gold, id: id);
        }
        break;
      case 18:
      case 19:
        _officeCircuit(b, id, n);
        break;
      case 20:
        b.box(-.64, -.43, .05, 1.28, .86, .17, _stone, id: id);
        b.cylinder(-.13, 0, .22, .35, .045, _silverCity, id: id, sides: 36);
        _rod(
          b,
          id,
          const V3(.45, .25, .26),
          const V3(-.05, .08, .27),
          .035,
          _ink,
        );
        break;
      case 21:
        _computer(b, id, 0, 0, .05, s: 1.40);
        for (var i = 0; i < 3; i++)
          for (var j = 0; j < 2; j++) {
            {
              b.box(
                -.40 + i * .30,
                .13,
                .56 + j * .25,
                .20,
                .02,
                .18,
                [_green, _gold, _pink][i],
                id: id,
              );
            }
          }
        break;
      case 22:
        _openBook(b, id, s: 1.1);
        _officeKeys(b, id, x: .78, y: .18, z: .05, cols: 4, rows: 3, s: .55);
        break;
    }
    return b;
  }
  switch (n) {
    case 1:
      _desk(b, id);
      break;
    case 2:
      _officeType(b, id);
      break;
    case 3:
    case 12:
    case 125:
      _desk(b, id, c: n == 125 ? _navy : _wood);
      _person(
        b,
        id,
        0,
        -.36,
        z: .40,
        s: .88,
        c: n == 3
            ? _green
            : n == 12
            ? _pink
            : _navy,
      );
      if (n == 12) {
        _officePage(b, id, .48, .10, .88, w: .52, d: .63, c: _gold);
      } else {
        _computer(b, id, .48, .01, .88, s: n == 125 ? .64 : .47);
      }
      break;
    case 4:
      _officeKeys(b, id, cols: 4, rows: 2);
      _cassette(b, id, false);
      break;
    case 5:
      for (var i = 0; i < 3; i++) {
        final z = .10 + i * .36;
        b.box(-.64, -.37, z, 1.28, .74, .055, _stone, id: id);
        for (final x in [-.64, .58]) {
          b.box(x, -.37, z, .06, .74, .20, _navy, id: id);
        }
      }
      break;
    case 6:
      b.face(
        [
          const V3(-.59, 0, .05),
          const V3(.59, 0, .05),
          const V3(.59, -.22, .91),
          const V3(-.59, -.22, .91),
        ],
        _white,
        id: id,
      );
      b.box(-.59, -.21, .74, 1.18, .045, .17, _red, id: id);
      for (var i = 0; i < 5; i++)
        for (var j = 0; j < 4; j++) {
          {
            b.box(
              -.48 + i * .19,
              -.16,
              .15 + j * .14,
              .10,
              .025,
              .08,
              _stone,
              id: id,
            );
          }
        }
      break;
    case 7:
      b.box(-.76, -.48, .05, 1.52, .96, .045, _navy, id: id);
      _officePage(b, id, 0, 0, .10, w: 1.24, d: .80);
      break;
    case 8:
      _officeKeys(b, id, cols: 4, rows: 5, s: 1.5);
      b.box(-.39, -.62, .18, .78, .21, .10, _glass, id: id);
      break;
    case 9:
      b.box(-.40, -.32, .05, .80, .64, .68, _navy, id: id);
      _rod(b, id, const V3(0, .325, .48), const V3(0, .36, .48), .09, _ink);
      _rod(b, id, const V3(0, .37, .48), const V3(.65, .70, .48), .030, _gold);
      break;
    case 11:
      _officePage(b, id, 0, 0, .05, w: 1.30, d: .90, c: _gold, lines: 0);
      b.box(-.61, -.48, .08, .44, .15, .035, _gold, id: id);
      break;
    case 13:
      _officeCabinet(b, id);
      break;
    case 14:
      _officePrinter(b, id, 2);
      break;
    case 115:
      b.box(-.65, -.45, .05, 1.30, .90, .12, _wood, id: id);
      _officePage(b, id, 0, 0, .17, w: .90, d: .60);
      _rod(
        b,
        id,
        const V3(.57, -.44, .18),
        const V3(.57, .49, .62),
        .038,
        _silverCity,
      );
      break;
    case 116:
      b.box(-.55, -.38, .05, 1.10, .76, .29, _stone, id: id);
      b.box(-.48, -.30, .34, .96, .60, .06, _silverCity, id: id);
      b.box(-.22, .383, .14, .44, .022, .12, _glass, id: id);
      break;
    case 117:
      _rod(b, id, const V3(-.58, 0, .65), const V3(.58, 0, .65), .08, _ink);
      for (var i = 0; i < 14; i++) {
        final a = i * math.pi / 7;
        b.face(
          [
            V3(-.38, .17 * math.cos(a), .65 + .17 * math.sin(a)),
            V3(.38, .17 * math.cos(a), .65 + .17 * math.sin(a)),
            V3(.38, .50 * math.cos(a), .65 + .50 * math.sin(a)),
            V3(-.38, .50 * math.cos(a), .65 + .50 * math.sin(a)),
          ],
          _white,
          id: id,
        );
      }
      break;
    case 118:
      _officePage(b, id, 0, 0, .05, w: .79, d: 1.24, c: _gold, lines: 14);
      break;
    case 119:
      _officePage(b, id, 0, 0, .05, w: .86, d: 1.18, lines: 5);
      b.box(-.31, -.48, .082, .62, .12, .01, _navy, id: id);
      break;
    case 120:
      _envelope(b, id, 0, 0, .05);
      break;
    case 121:
      _desk(b, id);
      _computer(b, id, 0, -.15, .88, s: .84);
      _officeKeys(b, id, z: .88, y: .26, cols: 9, rows: 3, s: .75);
      break;
    case 122:
      _officeChair(b, id);
      break;
    case 123:
      _officePrinter(b, id, 1);
      break;
    case 124:
      b.box(-.59, -.36, .05, 1.18, .72, 1.13, _ink, id: id);
      b.box(-.49, -.20, 1.18, .98, .10, .023, _stone, id: id);
      for (var i = 0; i < 7; i++) {
        b.box(-.43 + i * .13, -.21, 1.20, .085, .023, .42, _white, id: id);
      }
      break;
    case 126:
      _officePage(b, id, 0, 0, .10, w: .91, d: 1.20);
      b.box(-.50, -.65, .05, 1.00, 1.30, .045, _wood, id: id);
      b.box(-.23, -.59, .135, .46, .18, .06, _silverCity, id: id);
      break;
    case 127:
      _openBook(b, id, s: .92, highlight: 1);
      break;
    case 128:
      b.box(-.68, -.15, .05, 1.36, .30, .10, _ink, id: id);
      b.box(-.62, -.14, .32, 1.20, .28, .17, _navy, id: id);
      _rod(
        b,
        id,
        const V3(-.57, 0, .16),
        const V3(-.57, 0, .40),
        .065,
        _silverCity,
      );
      break;
    case 129:
      _rod(
        b,
        id,
        const V3(-.46, 0, .48),
        const V3(.46, 0, .48),
        .033,
        _silverCity,
      );
      for (final x in [-.46, .46]) {
        _rod(b, id, V3(x, 0, .48), V3(x, 0, .05), .033, _silverCity);
      }
      break;
    case 130:
      b.box(-.64, -.40, .05, 1.28, .80, .07, _wood, id: id);
      for (final x in [-.64, 0.0, .57]) {
        b.box(x, -.40, .12, .07, .80, .36, _wood, id: id);
      }
      for (final y in [-.40, .02, .34]) {
        b.box(-.57, y, .12, 1.14, .06, .36, _wood, id: id);
      }
      break;
    case 131:
      for (final x in [-.38, .38]) {
        b.vessel(
          x,
          0,
          .05,
          .30,
          .13,
          _ink,
          _white,
          id: id,
          wall: .12,
          sides: 28,
        );
      }
      b.box(-.36, -.07, .12, .72, .14, .065, _ink, id: id);
      break;
    case 132:
      _envelope(b, id, 0, 0, .05, mode: 6, s: 1.15);
      break;
    case 133:
      _officeBottle(b, id, _white, type: 1);
      break;
    case 134:
      for (var i = 0; i < 8; i++) {
        b.box(-.47, -.47, .05 + i * .023, .94, .94, .020, _gold, id: id);
      }
      break;
    case 135:
      _officePage(b, id, 0, 0, .05, w: 1.24, d: .52, lines: 2);
      b.box(.55, -.26, .08, .20, .52, .014, _stone, id: id);
      break;
    case 136:
      for (var i = 0; i < 6; i++) {
        _officePage(b, id, 0, 0, .05 + i * .025, w: .78, d: 1.01);
      }
      for (var i = 0; i < 8; i++) {
        b.cylinder(
          -.32 + i * .09,
          -.47,
          .21,
          .024,
          .021,
          _ink,
          id: id,
          sides: 10,
        );
      }
      break;
    case 137:
      _officeBottle(b, id, _gold);
      break;
    case 138:
      _officeBottle(b, id, _wood, type: 1);
      break;
    case 139:
      _officeRoll(b, id, _glass, r: .42, h: .19);
      break;
    case 140:
      b.box(-.40, -.27, .05, .80, .54, .13, _ink, id: id);
      b.box(-.36, -.24, .18, .72, .48, .10, _wood, id: id);
      _rod(b, id, const V3(0, 0, .28), const V3(0, 0, .69), .11, _wood);
      _oval(b, id, 0, 0, .79, .22, .18, .13, _wood);
      break;
    case 141:
      b.box(-.61, -.38, .05, 1.22, .76, .12, _navy, id: id);
      b.box(-.53, -.30, .17, 1.06, .60, .045, _ink, id: id);
      break;
    case 142:
      _officeRoll(b, id, _wood, r: .62, h: .48);
      break;
    case 143:
      _rod(b, id, const V3(0, 0, .05), const V3(0, 0, .60), .033, _silverCity);
      b.cylinder(0, 0, .59, .17, .12, _red, id: id, sides: 24);
      b.cylinder(0, 0, .71, .10, .25, _red, id: id, sides: 24);
      break;
    case 144:
      _officeLoop(b, id, 0, 0, .10, .28, .65, .028, _silverCity);
      _officeLoop(b, id, 0, .09, .105, .19, .42, .024, _silverCity);
      break;
    case 145:
      _officeLoop(b, id, 0, 0, .10, .56, .34, .032, _wood);
      break;
  }
  return b;
}

String? workplaceStudyNote(String id) => workplaceIds.contains(id)
    ? 'Illustrative office and computer vocabulary; equipment designs vary by era and manufacturer.'
    : null;

/// Original tool and building material models, not operating instructions.
const toolSupplyIds = <String>{
  't114_01',
  't114_02',
  't114_03',
  't114_04',
  't114_05',
  't114_06',
  't114_07',
  't114_08',
  't114_09',
  't114_010',
  't114_011',
  't114_012',
  't114_021',
  't114_022',
  't114_023',
  't114_024',
  't114_025',
  't114_026',
  't114_027',
  't114_028',
  't114_029',
  't114_030',
  't114_031',
  't114_032',
  't114_033',
  't114_034',
  't114_035',
  't114_036',
  't114_113',
  't114_114',
  't114_115',
  't114_116',
  't114_117',
  't114_118',
  't114_119',
  't114_120',
  't114_137',
  't114_138',
  't114_139',
  't114_140',
  't114_141',
  't114_142',
  't114_143',
  't114_144',
  't114_145',
  't114_146',
  't114_147',
  't114_148',
  't114_149',
  't114_150',
  't114_151',
};
List<MeshFace> toolSupplyFaces(String id) => toolSupplyIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_toolSupply(id).faces),
      )
    : const [];
void _toolHandle(
  MeshBuilder b,
  String id, {
  Color c = _wood,
  double h = 1.05,
  double r = .10,
}) {
  _rod(b, id, const V3(0, 0, .06), V3(0, 0, h), r, c);
  _oval(b, id, 0, 0, .08, r, r, r, c);
}

void _toolThread(
  MeshBuilder b,
  String id, {
  double z = .12,
  double h = 1.02,
  double r = .095,
  Color c = _silverCity,
}) {
  b.cylinder(0, 0, z, r, h, c, id: id, sides: 24);
  final steps = 100;
  for (var i = 0; i < steps; i++) {
    final a = i * math.pi * 12 / steps, q = (i + 1) * math.pi * 12 / steps;
    _rod(
      b,
      id,
      V3(r * math.cos(a), r * math.sin(a), z + h * i / steps),
      V3(r * math.cos(q), r * math.sin(q), z + h * (i + 1) / steps),
      .025,
      c,
    );
  }
}

void _toolSaw(MeshBuilder b, String id, bool hack) {
  b.face(
    [
      const V3(-.65, 0, .16),
      const V3(.57, 0, .16),
      V3(.65, 0, hack ? .31 : .63),
      V3(-.65, 0, hack ? .31 : .47),
    ],
    _silverCity,
    id: id,
  );
  for (var i = 0; i < 21; i++) {
    b.face(
      [
        V3(-.65 + i * .061, 0, .16),
        V3(-.62 + i * .061, 0, .08),
        V3(-.59 + i * .061, 0, .16),
      ],
      _stone,
      id: id,
    );
  }
  if (hack) {
    _rod(b, id, const V3(-.64, 0, .24), const V3(-.64, 0, .86), .045, _red);
    _rod(b, id, const V3(-.64, 0, .86), const V3(.64, 0, .86), .045, _red);
    _rod(b, id, const V3(.64, 0, .86), const V3(.64, 0, .24), .045, _red);
  } else {
    _rod(b, id, const V3(.65, 0, .22), const V3(.95, 0, .38), .09, _wood);
    _rod(b, id, const V3(.95, 0, .38), const V3(.65, 0, .63), .09, _wood);
  }
}

void _toolDisc(MeshBuilder b, String id, double x, double z, double r) {
  _rod(b, id, V3(x, -.025, z), V3(x, .025, z), r, _silverCity);
  for (var i = 0; i < 28; i++) {
    final a = i * math.pi / 14;
    b.face(
      [
        V3(x + r * math.cos(a), .03, z + r * math.sin(a)),
        V3(
          x + (r + .07) * math.cos(a + .10),
          .03,
          z + (r + .07) * math.sin(a + .10),
        ),
        V3(x + r * math.cos(a + .20), .03, z + r * math.sin(a + .20)),
      ],
      _stone,
      id: id,
    );
  }
  _rod(b, id, V3(x, .026, z), V3(x, .045, z), .075, _ink);
}

void _toolPliers(MeshBuilder b, String id, bool stripper) {
  for (final q in [-1.0, 1.0]) {
    _rod(b, id, V3(q * .34, 0, .06), const V3(0, 0, .74), .075, _red);
    _rod(b, id, const V3(0, 0, .74), V3(q * .14, 0, 1.13), .065, _silverCity);
    b.box(q * .12 - .045, -.055, 1.06, .09, .11, .20, _stone, id: id);
    if (stripper)
      for (var i = 0; i < 3; i++) {
        _oval(b, id, q * .11, .06, .94 + i * .09, .045, .018, .035, _ink);
      }
  }
  _rod(b, id, const V3(0, -.09, .74), const V3(0, .09, .74), .13, _stone);
}

void _toolWrench(MeshBuilder b, String id, bool pipe) {
  _toolHandle(b, id, c: pipe ? _red : _silverCity, h: 1.10, r: .078);
  if (pipe) {
    b.box(-.15, -.10, .86, .30, .20, .30, _ink, id: id);
    b.box(-.26, -.10, 1.14, .52, .20, .16, _red, id: id);
    b.box(-.26, -.10, 1.40, .52, .20, .17, _stone, id: id);
    b.box(-.26, -.10, 1.14, .12, .20, .26, _stone, id: id);
  } else {
    for (final q in [-1.0, 1.0]) {
      _rod(b, id, const V3(0, 0, 1.05), V3(q * .22, 0, 1.24), .09, _silverCity);
      _rod(
        b,
        id,
        V3(q * .22, 0, 1.24),
        V3(q * .22, 0, 1.49),
        .075,
        _silverCity,
      );
    }
  }
}

MeshBuilder _toolSupply(String id) {
  final b = MeshBuilder(), n = int.parse(id.split('_').last);
  switch (n) {
    case 1:
    case 2:
    case 3:
      _toolHandle(b, id, h: 1.16);
      if (n == 1) {
        _rod(
          b,
          id,
          const V3(-.48, 0, 1.19),
          const V3(.34, 0, 1.19),
          .16,
          _stone,
        );
        for (final q in [-1.0, 1.0]) {
          _rod(
            b,
            id,
            V3(.32, q * .07, 1.19),
            V3(.59, q * .11, 1.02),
            .055,
            _silverCity,
          );
        }
      }
      if (n == 2) {
        _rod(b, id, const V3(-.42, 0, 1.19), const V3(.42, 0, 1.19), .24, _ink);
      }
      if (n == 3) {
        b.face(
          [
            const V3(-.13, -.06, 1.05),
            const V3(.50, -.06, .97),
            const V3(.60, -.06, 1.48),
            const V3(-.13, -.06, 1.31),
          ],
          _silverCity,
          id: id,
        );
        b.box(-.19, -.10, 1.01, .22, .20, .34, _stone, id: id);
      }
      break;
    case 4:
    case 5:
      _toolSaw(b, id, n == 5);
      break;
    case 6:
      for (var i = 0; i < 24; i++) {
        final a = .65 + i * 4.98 / 24, q = a + 4.98 / 24;
        _rod(
          b,
          id,
          V3(.55 * math.cos(a), 0, .75 + .55 * math.sin(a)),
          V3(.55 * math.cos(q), 0, .75 + .55 * math.sin(q)),
          .10,
          _red,
        );
      }
      _rod(
        b,
        id,
        const V3(.45, 0, .18),
        const V3(.45, 0, .81),
        .045,
        _silverCity,
      );
      _rod(
        b,
        id,
        const V3(.18, 0, .18),
        const V3(.72, 0, .18),
        .04,
        _silverCity,
      );
      break;
    case 7:
    case 137:
      _toolPliers(b, id, n == 137);
      break;
    case 8:
    case 119:
      b.box(-.55, -.18, .83, 1.03, .36, .39, _navy, id: id);
      _rod(b, id, const V3(-.10, 0, .89), const V3(-.29, 0, .26), .14, _ink);
      _rod(b, id, const V3(.48, 0, 1.02), const V3(.70, 0, 1.02), .12, _stone);
      if (n == 8) {
        _rod(
          b,
          id,
          const V3(.70, 0, 1.02),
          const V3(1.09, 0, 1.02),
          .032,
          _silverCity,
        );
      } else {
        b.vessel(
          -.30,
          0,
          1.23,
          .22,
          .37,
          _white,
          _white,
          id: id,
          wall: .04,
          sides: 24,
        );
      }
      break;
    case 9:
      b.box(-.63, -.35, .05, 1.26, .70, .13, _stone, id: id);
      b.box(-.50, -.29, .18, 1.00, .58, .41, _navy, id: id);
      _rod(b, id, const V3(-.35, 0, .58), const V3(.35, 0, .58), .12, _ink);
      break;
    case 10:
      _toolDisc(b, id, 0, .57, .49);
      b.box(-.59, -.38, .66, 1.18, .36, .39, _navy, id: id);
      _rod(
        b,
        id,
        const V3(-.32, -.23, 1.09),
        const V3(.31, -.23, 1.09),
        .10,
        _ink,
      );
      break;
    case 11:
      _toolDisc(b, id, 0, .70, .61);
      break;
    case 12:
      b.cylinder(0, 0, .18, .31, .83, _navy, id: id, sides: 28);
      b.cylinder(0, 0, .05, .55, .13, _stone, id: id, sides: 32);
      for (final q in [-1.0, 1.0]) {
        _rod(b, id, V3(q * .24, 0, .70), V3(q * .57, 0, .70), .10, _ink);
      }
      break;
    case 21:
      b.box(-.65, -.35, .05, 1.30, .70, .16, _stone, id: id);
      b.box(-.52, -.29, .21, 1.04, .58, .45, _navy, id: id);
      for (final x in [-.46, .27]) {
        b.box(x, -.35, .66, .19, .70, .31, _stone, id: id);
      }
      _rod(
        b,
        id,
        const V3(-.68, 0, .42),
        const V3(.69, 0, .42),
        .048,
        _silverCity,
      );
      break;
    case 22:
      b.box(-.45, -.24, .05, .90, .48, .76, _gold, id: id);
      b.box(-.35, .245, .25, .70, .02, .33, _ink, id: id);
      b.box(.36, -.09, .12, .93, .18, .035, _gold, id: id);
      for (var i = 0; i < 11; i++) {
        b.box(.43 + i * .071, -.08, .16, .014, .11, .008, _ink, id: id);
      }
      break;
    case 23:
      _toolThread(b, id, z: .08, h: 1.12, r: .075);
      b.cylinder(
        0,
        0,
        1.20,
        .075,
        .20,
        _stone,
        id: id,
        sides: 20,
        topRadius: .008,
      );
      break;
    case 24:
    case 115:
      b.box(-.86, -.13, .05, 1.72, .26, .24, n == 24 ? _gold : _wood, id: id);
      for (var i = 0; i < 17; i++) {
        b.box(
          -.80 + i * .10,
          .134,
          .07,
          .016,
          .012,
          i % 5 == 0 ? .18 : .10,
          _ink,
          id: id,
        );
      }
      if (n == 24) {
        b.box(-.27, -.08, .296, .54, .16, .09, _glass, id: id);
        _oval(b, id, 0, 0, .39, .10, .055, .035, _green);
      }
      break;
    case 25:
    case 26:
    case 151:
      _toolHandle(b, id, c: _navy, h: .62, r: .14);
      _rod(b, id, const V3(0, 0, .62), const V3(0, 0, 1.39), .055, _silverCity);
      if (n == 26) {
        for (final x in [-.045, .045]) {
          b.box(x - .02, -.035, 1.38, .04, .07, .14, _stone, id: id);
        }
      } else {
        b.box(
          n == 151 ? -.17 : -.09,
          -.025,
          1.36,
          n == 151 ? .34 : .18,
          .05,
          .17,
          _stone,
          id: id,
        );
      }
      break;
    case 27:
    case 28:
    case 30:
      _toolThread(b, id, z: .12, h: 1.06, r: n == 30 ? .13 : .085);
      b.cylinder(
        0,
        0,
        1.18,
        n == 30 ? .23 : .18,
        .12,
        _stone,
        id: id,
        sides: n == 30 ? 6 : 24,
      );
      if (n != 30) b.box(-.12, -.017, 1.30, .24, .034, .009, _ink, id: id);
      if (n == 28) {
        b.cylinder(
          0,
          0,
          .02,
          .085,
          .13,
          _stone,
          id: id,
          sides: 20,
          topRadius: .025,
        );
      }
      break;
    case 29:
      _rod(b, id, const V3(0, 0, .10), const V3(0, 0, 1.23), .05, _silverCity);
      b.cylinder(0, 0, 1.23, .15, .05, _stone, id: id, sides: 20);
      break;
    case 31:
      b.vessel(0, 0, .05, .44, .38, _stone, _ink, id: id, wall: .22, sides: 6);
      break;
    case 32:
      b.vessel(
        0,
        0,
        .05,
        .53,
        .09,
        _silverCity,
        _ink,
        id: id,
        wall: .24,
        sides: 36,
      );
      break;
    case 33:
      _toolThread(b, id, z: .09, h: 1.06);
      for (final q in [-1.0, 1.0]) {
        _rod(b, id, const V3(0, 0, 1.11), V3(q * .42, 0, .89), .10, _stone);
      }
      break;
    case 34:
    case 35:
      _toolThread(b, id, z: .05, h: .61, r: .07);
      for (var i = 0; i < (n == 34 ? 20 : 32); i++) {
        final a = math.pi + i * math.pi / 16, q = a + math.pi / 16;
        _rod(
          b,
          id,
          V3(.23 + .23 * math.cos(a), 0, .85 + .23 * math.sin(a)),
          V3(.23 + .23 * math.cos(q), 0, .85 + .23 * math.sin(q)),
          .052,
          _silverCity,
        );
      }
      break;
    case 36:
      for (var j = 0; j < 5; j++)
        for (var i = 0; i < 24; i++) {
          final a = i * math.pi / 12, q = (i + 1) * math.pi / 12;
          V3 p(double k) => V3(
            -.58 + j * .29 + .20 * math.cos(k),
            j.isEven ? .11 * math.sin(k) : 0,
            .32 + (j.isOdd ? .16 * math.sin(k) : 0),
          );
          _rod(b, id, p(a), p(q), .043, _silverCity);
        }
      break;
    case 113:
    case 114:
      for (var j = 0; j < 3; j++) {
        _officeLoop(
          b,
          id,
          0,
          0,
          .10 + j * .055,
          .57 - j * .035,
          .41 - j * .035,
          n == 113 ? .023 : .04,
          n == 113 ? _wood : _gold,
        );
      }
      if (n == 114) {
        b.box(.54, -.18, .07, .27, .36, .17, _ink, id: id);
        for (final y in [-.10, .10]) {
          b.box(.81, y - .025, .11, .18, .05, .035, _silverCity, id: id);
        }
      }
      break;
    case 116:
      b.vessel(
        0,
        0,
        .05,
        .37,
        1.37,
        _stone,
        _ink,
        id: id,
        wall: .065,
        sides: 32,
      );
      break;
    case 117:
      b.vessel(
        -.41,
        0,
        .05,
        .28,
        .63,
        _stone,
        _ink,
        id: id,
        wall: .075,
        sides: 24,
      );
      b.vessel(
        .35,
        0,
        .05,
        .38,
        .35,
        _stone,
        _ink,
        id: id,
        wall: .08,
        sides: 24,
      );
      b.cylinder(.35, 0, .40, .25, .45, _stone, id: id, sides: 24);
      break;
    case 118:
      for (var i = 0; i < 3; i++) {
        b.box(
          -.71,
          -.26 + i * .15,
          .05 + i * .18,
          1.42,
          .46,
          .16,
          _wood,
          id: id,
        );
        for (var j = 0; j < 4; j++) {
          b.box(
            -.65,
            -.22 + i * .15 + j * .09,
            .213 + i * .18,
            1.27,
            .013,
            .005,
            _gold,
            id: id,
          );
        }
      }
      break;
    case 120:
      b.vessel(
        0,
        0,
        .05,
        .49,
        .82,
        _navy,
        _white,
        id: id,
        wall: .045,
        sides: 36,
      );
      b.cylinder(0, 0, .77, .43, .035, _pink, id: id, sides: 32);
      break;
    case 138:
      _officeRoll(b, id, _ink, r: .43, h: .22);
      break;
    case 139:
      b.cylinder(0, 0, .05, .18, .84, _navy, id: id, sides: 24);
      b.cylinder(0, 0, .89, .31, .24, _stone, id: id, sides: 28);
      b.cylinder(0, 0, 1.13, .28, .035, _gold, id: id, sides: 28);
      break;
    case 140:
      b.cylinder(0, 0, .05, .29, 1.00, _navy, id: id, sides: 28);
      b.cylinder(0, 0, 1.05, .29, .07, _stone, id: id, sides: 28);
      b.cylinder(0, 0, 1.12, .12, .08, _silverCity, id: id, sides: 20);
      break;
    case 141:
      b.box(-.43, -.10, .05, .86, .20, 1.24, _white, id: id);
      for (final z in [.39, .90])
        for (final x in [-.11, .11]) {
          {
            b.box(x - .025, .105, z, .05, .02, .15, _ink, id: id);
          }
        }
      break;
    case 142:
    case 143:
      _toolWrench(b, id, n == 142);
      break;
    case 144:
      _toolHandle(b, id, h: 1.35, r: .075);
      _oval(b, id, 0, 0, .25, .45, .45, .22, _red);
      b.vessel(0, 0, .05, .44, .09, _red, _ink, id: id, wall: .065, sides: 32);
      break;
    case 145:
      b.box(-.65, -.43, .05, 1.30, .86, .09, _stone, id: id);
      for (final x in [-.65, .59]) {
        b.box(x, -.43, .14, .06, .86, .16, _stone, id: id);
      }
      b.box(-.59, -.40, .14, .55, .80, .13, _pink, id: id);
      for (var i = 0; i < 6; i++) {
        b.box(.04 + i * .09, -.36, .15, .035, .72, .05, _stone, id: id);
      }
      break;
    case 146:
      _toolHandle(b, id, c: _navy, h: .73);
      _rod(
        b,
        id,
        const V3(0, 0, .73),
        const V3(.45, 0, .97),
        .036,
        _silverCity,
      );
      _rod(
        b,
        id,
        const V3(.45, 0, .97),
        const V3(.45, 0, 1.24),
        .036,
        _silverCity,
      );
      _rod(b, id, const V3(-.41, 0, 1.24), const V3(.45, 0, 1.24), .14, _white);
      break;
    case 147:
      _toolHandle(b, id, h: .72, r: .085);
      b.box(-.31, -.10, .72, .62, .20, .21, _stone, id: id);
      for (var i = 0; i < 12; i++) {
        _rod(
          b,
          id,
          V3(-.29 + i * .052, 0, .93),
          V3(-.29 + i * .052, 0, 1.26),
          .025,
          _wood,
        );
      }
      break;
    case 148:
      _toolHandle(b, id, c: _navy, h: .77);
      b.face(
        [
          const V3(-.12, 0, .77),
          const V3(.12, 0, .77),
          const V3(.45, 0, 1.27),
          const V3(-.45, 0, 1.27),
        ],
        _silverCity,
        id: id,
      );
      break;
    case 149:
      _officeRoll(b, id, _gold, r: .53, h: .29);
      break;
    case 150:
      b.box(-.63, -.43, .05, 1.26, .86, .05, _wood, id: id);
      for (var i = 0; i < 90; i++) {
        final x = -.57 + (i % 15) * .08, y = -.37 + (i ~/ 15) * .14;
        _oval(b, id, x, y, .106, .014, .014, .009, _stone);
      }
      break;
  }
  return b;
}

String? toolSupplyStudyNote(String id) => toolSupplyIds.contains(id)
    ? 'Illustrative equipment vocabulary, not instructions for using tools or performing repairs.'
    : null;

/// Original mathematical, laboratory and astronomy study models.
const mathematicsIds = <String>{
  't089_01',
  't089_02',
  't089_03',
  't089_04',
  't089_05',
  't089_06',
  't089_07',
  't089_08',
  't089_09',
  't089_010',
  't089_011',
  't089_012',
  't089_013',
  't089_014',
  't089_015',
  't089_016',
  't089_017',
  't089_018',
  't089_019',
  't089_020',
  't089_021',
  't089_022',
  't089_023',
  't089_024',
  't089_025',
  't089_026',
  't089_027',
  't089_028',
};
const scienceIds = <String>{
  't090_01',
  't090_02',
  't090_03',
  't090_04',
  't090_05',
  't090_09',
  't090_010',
  't090_011',
  't090_012',
  't090_013',
  't090_014',
  't090_017',
  't090_018',
  't090_019',
  't090_020',
  't090_021',
};
const universeIds = <String>{
  't096_01',
  't096_02',
  't096_03',
  't096_04',
  't096_05',
  't096_06',
  't096_07',
  't096_08',
  't096_09',
  't096_010',
  't096_011',
  't096_012',
  't096_013',
  't096_014',
  't096_015',
  't096_016',
  't096_017',
  't096_018',
  't096_019',
  't096_020',
  't096_021',
  't096_022',
  't096_023',
  't096_024',
  't096_025',
  't096_026',
};
const academicIds = <String>{...mathematicsIds, ...scienceIds, ...universeIds};
List<MeshFace> academicFaces(String id) => academicIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_academic(id).faces),
      )
    : const [];
void _studyLine(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double xx,
  double yy, {
  Color c = _gold,
  double r = .027,
  double z = .14,
}) => _rod(b, id, V3(x, y, z), V3(xx, yy, z), r, c);
void _studyPolygon(
  MeshBuilder b,
  String id,
  int count, {
  double rx = .68,
  double ry = .68,
  Color c = _navy,
  double angle = 0,
}) {
  foodPrism(
    b,
    id,
    [
      for (var i = 0; i < count; i++)
        Offset(
          rx * math.cos(angle + i * math.pi * 2 / count),
          ry * math.sin(angle + i * math.pi * 2 / count),
        ),
    ],
    .05,
    .08,
    c,
  );
}

void _studyCircle(MeshBuilder b, String id, int mode) {
  b.cylinder(0, 0, .05, .67, .07, _navy, id: id, sides: 48);
  if (mode == 15) _officeLoop(b, id, 0, 0, .13, .67, .67, .03, _gold);
  if (mode == 16 || mode == 17) {
    _studyLine(b, id, mode == 16 ? 0 : -.64, 0, .64, 0);
  }
  _oval(b, id, 0, 0, .14, .036, .036, .022, _white);
}

void _mathModel(MeshBuilder b, String id, int n) {
  if (n <= 4) {
    _ground(b, id, w: 3.1, d: 1.7, c: _wall);
    for (var i = 0; i < 3; i++) {
      b.cylinder(
        -1.12 + i * .28,
        -.18,
        .08,
        .11,
        .11,
        _navy,
        id: id,
        sides: 20,
      );
    }
    if (n == 3) {
      for (var i = 0; i < 3; i++) {
        b.cylinder(
          -1.12 + i * .28,
          .19,
          .08,
          .11,
          .11,
          _green,
          id: id,
          sides: 20,
        );
      }
    } else if (n == 4) {
      for (var i = 0; i < 3; i++) {
        b.cylinder(
          -1.12 + i * .28,
          .19,
          .08,
          .11,
          .11,
          _navy,
          id: id,
          sides: 20,
        );
      }
    } else
      for (var i = 0; i < 2; i++) {
        {
          b.cylinder(
            .17 + i * .28,
            -.18,
            .08,
            .11,
            .11,
            _green,
            id: id,
            sides: 20,
          );
        }
      }
    if (n == 1 || n == 2) _studyLine(b, id, -.37, -.18, -.05, -.18, c: _ink);
    if (n == 1) _studyLine(b, id, -.21, -.34, -.21, -.02, c: _ink);
    if (n == 3) {
      _studyLine(b, id, -.21, -.35, .04, -.10, c: _ink);
      _studyLine(b, id, -.21, -.10, .04, -.35, c: _ink);
    }
    if (n == 4) {
      _studyLine(b, id, -.35, -.18, .02, -.18, c: _ink);
      for (final y in [-.34, -.02]) {
        b.cylinder(-.165, y, .13, .04, .035, _ink, id: id, sides: 12);
      }
    }
    for (final y in [-.25, -.12]) {
      _studyLine(b, id, .72, y, .92, y, c: _ink);
    }
    final count = n == 1
        ? 5
        : n == 2
        ? 1
        : n == 3
        ? 6
        : 3;
    for (var i = 0; i < count; i++) {
      b.cylinder(
        1.06 + (i % 2) * .25,
        -.43 + (i ~/ 2) * .28,
        .08,
        .09,
        .11,
        _gold,
        id: id,
        sides: 20,
      );
    }
    return;
  }
  switch (n) {
    case 5:
      b.cylinder(0, 0, .05, .70, .09, _navy, id: id, sides: 48);
      break;
    case 6:
      _studyPolygon(b, id, 4, angle: math.pi / 4);
      break;
    case 7:
      _studyPolygon(b, id, 3, angle: math.pi / 2);
      break;
    case 8:
      b.box(-.82, -.43, .05, 1.64, .86, .10, _navy, id: id);
      break;
    case 9:
      _studyPolygon(b, id, 48, rx: .83, ry: .47);
      break;
    case 10:
      b.box(-.50, -.50, .05, 1, 1, 1, _navy, id: id);
      break;
    case 11:
      b.cylinder(
        0,
        0,
        .05,
        .60,
        1.23,
        _gold,
        id: id,
        sides: 40,
        topRadius: .004,
      );
      break;
    case 12:
      b.cylinder(0, 0, .05, .52, 1.10, _green, id: id, sides: 40);
      break;
    case 13:
      b.cylinder(0, 0, .05, .77, 1.20, _red, id: id, sides: 4, topRadius: .004);
      break;
    case 14:
      _oval(b, id, 0, 0, .70, .65, .65, .65, _glass);
      break;
    case 15:
    case 16:
    case 17:
      _studyCircle(b, id, n);
      break;
    case 18:
      _studyLine(b, id, -.85, 0, .85, 0, c: _navy, r: .055);
      break;
    case 19:
      for (var i = 0; i < 30; i++) {
        final a = i * math.pi / 30, q = (i + 1) * math.pi / 30;
        _studyLine(
          b,
          id,
          .79 * math.cos(a),
          .55 * math.sin(a),
          .79 * math.cos(q),
          .55 * math.sin(q),
          c: _navy,
          r: .048,
        );
      }
      break;
    case 20:
    case 21:
      _ground(b, id, w: 1.8, d: 1.5, c: _wall);
      _studyLine(b, id, -.74, 0, .74, 0, c: _navy, r: .04);
      if (n == 20) {
        _studyLine(b, id, 0, -.62, 0, .62, c: _gold, r: .04);
        _studyLine(b, id, .13, 0, .13, .13, c: _ink, r: .012);
        _studyLine(b, id, .13, .13, 0, .13, c: _ink, r: .012);
      } else {
        _studyLine(b, id, -.74, .34, .74, .34, c: _gold, r: .04);
      }
      break;
    case 22:
    case 23:
    case 24:
      _studyPolygon(
        b,
        id,
        n == 24 ? 3 : 4,
        angle: n == 24 ? math.pi / 2 : math.pi / 4,
      );
      if (n == 22) _studyLine(b, id, -.48, -.48, .48, -.48);
      if (n == 23) _studyLine(b, id, -.48, -.48, .48, .48);
      if (n == 24) {
        for (var i = 0; i < 10; i++) {
          final a = .1 + i * .12, q = a + .12;
          _studyLine(
            b,
            id,
            -.40 + .24 * math.cos(a),
            -.29 + .24 * math.sin(a),
            -.40 + .24 * math.cos(q),
            -.29 + .24 * math.sin(q),
          );
        }
      }
      break;
    case 25:
      _ground(b, id, w: 2.5, d: 1.7, c: _wall);
      _studyLine(b, id, -1.0, 0, 1.0, 0, c: _ink, r: .04);
      _rod(b, id, const V3(0, 0, .10), const V3(0, 0, .72), .045, _stone);
      for (final x in [-.72, .72]) {
        b.vessel(
          x,
          0,
          .76,
          .39,
          .09,
          _silverCity,
          _white,
          id: id,
          wall: .035,
          sides: 28,
        );
      }
      b.box(-.88, -.14, .85, .30, .28, .30, _navy, id: id);
      for (var i = 0; i < 3; i++) {
        b.cylinder(.49 + i * .23, 0, .85, .095, .16, _gold, id: id, sides: 20);
      }
      break;
    case 26:
      _studyPolygon(b, id, 3, rx: .83, ry: .69, angle: math.pi / 2);
      _studyLine(b, id, -.71, -.34, .71, -.34);
      _studyLine(b, id, 0, .69, 0, -.34, c: _white);
      break;
    case 27:
    case 28:
      _ground(b, id, w: 2.5, d: 1.8, c: _wall);
      _studyLine(b, id, -1.1, 0, 1.1, 0, c: _ink);
      _studyLine(b, id, 0, -.78, 0, .78, c: _ink);
      for (var i = 0; i < 40; i++) {
        final x = -1 + i * .05, q = x + .05;
        double f(double a) =>
            n == 27 ? .62 * math.sin(a * math.pi) : .70 * a * a - .30;
        _studyLine(b, id, x, f(x), q, f(q), c: _navy, r: .03);
      }
      if (n == 28) _studyLine(b, id, -.15, -.58, .80, .36, c: _red);
      break;
  }
}

void _studyScope(MeshBuilder b, String id) {
  b.box(-.59, -.35, .05, 1.18, .70, .14, _ink, id: id);
  _rod(b, id, const V3(.40, 0, .19), const V3(.40, 0, .94), .10, _navy);
  _rod(b, id, const V3(.40, 0, .94), const V3(.06, 0, 1.30), .11, _navy);
  _rod(b, id, const V3(.06, 0, 1.30), const V3(-.14, 0, 1.51), .075, _ink);
  _rod(
    b,
    id,
    const V3(.08, 0, 1.28),
    const V3(-.12, 0, .76),
    .095,
    _silverCity,
  );
  b.box(-.42, -.28, .55, .72, .56, .075, _stone, id: id);
  b.box(-.25, -.12, .63, .37, .24, .018, _glass, id: id);
}

void _labVessel(MeshBuilder b, String id, int n) {
  final r = n == 10 ? .24 : .49, h = n == 10 ? 1.43 : .75;
  b.vessel(0, 0, .05, r, h, _glass, _white, id: id, wall: .035, sides: 32);
  b.cylinder(0, 0, .05 + h * .50, r - .04, .022, _navy, id: id, sides: 32);
  for (var i = 0; i < 8; i++) {
    b.box(
      -.03,
      r + .005,
      .15 + i * (h - .15) / 9,
      .11,
      .014,
      .018,
      _white,
      id: id,
    );
  }
  if (n == 10) b.cylinder(0, 0, .04, .39, .065, _stone, id: id, sides: 32);
}

void _atom(MeshBuilder b, String id) {
  _oval(b, id, 0, 0, .68, .16, .16, .16, _red);
  for (var j = 0; j < 3; j++)
    for (var i = 0; i < 36; i++) {
      final a = i * math.pi / 18, q = (i + 1) * math.pi / 18;
      V3 p(double k) => V3(
        .61 * math.cos(k),
        .61 * math.sin(k) * math.cos(j * math.pi / 3),
        .68 + .61 * math.sin(k) * math.sin(j * math.pi / 3),
      );
      _rod(b, id, p(a), p(q), .013, _stone);
      if (i == j * 9) {
        _oval(b, id, p(a).x, p(a).y, p(a).z, .065, .065, .065, _navy);
      }
    }
}

void _labModel(MeshBuilder b, String id, int n) {
  switch (n) {
    case 1:
      _studyScope(b, id);
      _oval(b, id, -.76, .15, .28, .22, .17, .18, _green);
      break;
    case 2:
      _labVessel(b, id, 13);
      _oval(b, id, .75, 0, .31, .25, .25, .25, _purple);
      _rod(b, id, const V3(.75, 0, .56), const V3(.75, 0, .90), .095, _glass);
      break;
    case 3:
      _ground(b, id);
      b.box(-1.15, -.32, .08, .85, .64, .25, _wood, id: id);
      _oval(b, id, .39, 0, .40, .25, .25, .25, _red);
      _studyLine(b, id, -.26, 0, .13, 0);
      break;
    case 4:
      _studyScope(b, id);
      break;
    case 5:
      b.box(-.71, -.28, .05, 1.42, .56, .065, _glass, id: id);
      _oval(b, id, .10, 0, .13, .12, .10, .02, _purple);
      b.box(-.16, -.17, .13, .34, .34, .015, _white, id: id);
      break;
    case 9:
      b.cylinder(0, 0, .05, .45, .10, _stone, id: id, sides: 32);
      b.cylinder(0, 0, .15, .10, .74, _silverCity, id: id, sides: 24);
      _oval(b, id, 0, 0, 1.07, .10, .10, .23, _glass);
      _oval(b, id, 0, 0, 1.01, .055, .055, .15, _gold);
      break;
    case 10:
    case 13:
      _labVessel(b, id, n);
      break;
    case 11:
      _rod(b, id, const V3(0, 0, .10), const V3(0, 0, 1.05), .055, _stone);
      _rod(b, id, const V3(-.72, 0, .96), const V3(.72, 0, .96), .045, _stone);
      for (final x in [-.66, .66]) {
        for (final q in [-1.0, 1.0]) {
          _rod(b, id, V3(x, 0, .96), V3(x + q * .25, 0, .48), .016, _stone);
        }
        b.vessel(
          x,
          0,
          .43,
          .31,
          .075,
          _gold,
          _white,
          id: id,
          wall: .035,
          sides: 28,
        );
      }
      break;
    case 12:
      b.cylinder(0, 0, .05, .075, .63, _glass, id: id, sides: 24);
      b.cylinder(
        0,
        0,
        .68,
        .075,
        .57,
        _glass,
        id: id,
        sides: 32,
        topRadius: .57,
      );
      b.vessel(
        0,
        0,
        1.25,
        .57,
        .06,
        _glass,
        _white,
        id: id,
        wall: .045,
        sides: 32,
      );
      break;
    case 14:
      _rod(b, id, const V3(0, 0, .13), const V3(0, 0, .90), .048, _glass);
      _oval(b, id, 0, 0, 1.10, .16, .16, .25, _ink);
      _oval(b, id, 0, 0, .05, .045, .045, .055, _glass);
      break;
    case 17:
      _atom(b, id);
      break;
    case 18:
      _oval(b, id, 0, 0, .57, .27, .27, .27, _red);
      for (final x in [-.53, .53]) {
        _rod(b, id, const V3(0, 0, .57), V3(x, 0, .20), .07, _stone);
        _oval(b, id, x, 0, .20, .18, .18, .18, _white);
      }
      break;
    case 19:
      _paper(b, id, 0, 0, .05, lines: 2);
      for (var i = 0; i < 3; i++) {
        _oval(
          b,
          id,
          -.25 + i * .25,
          .058,
          .68,
          .07,
          .022,
          .075,
          i == 0 ? _red : _navy,
        );
        b.box(-.22 + i * .25, .06, .52, .12, .014, .04, _ink, id: id);
      }
      break;
    case 20:
      foodPrism(
        b,
        id,
        const [Offset(-.53, -.35), Offset(.53, -.35), Offset(0, .57)],
        .05,
        .85,
        _glass,
      );
      for (var i = 0; i < 5; i++) {
        _rod(
          b,
          id,
          const V3(0, .10, .49),
          V3(.92, -.42 + i * .20, .49),
          .016,
          [_red, _gold, _green, _glass, _purple][i],
        );
      }
      break;
    case 21:
      for (var i = 0; i < 24; i++) {
        final a = i * math.pi / 24, q = (i + 1) * math.pi / 24;
        _rod(
          b,
          id,
          V3(.47 * math.cos(a), 0, .70 + .47 * math.sin(a)),
          V3(.47 * math.cos(q), 0, .70 + .47 * math.sin(q)),
          .13,
          _red,
        );
      }
      for (final x in [-.47, .47]) {
        b.box(x - .13, -.13, .18, .26, .26, .52, _stone, id: id);
      }
      break;
  }
}

void _planet(
  MeshBuilder b,
  String id,
  int n, {
  double x = 0,
  double y = 0,
  double z = .72,
  double s = 1,
}) {
  final c = [
    _stone,
    _blueCity,
    _glass,
    _gold,
    _wood,
    _red,
    _glass,
    _gold,
    _stone,
    _gold,
  ][n - 1];
  _oval(b, id, x, y, z, .63 * s, .63 * s, .63 * s, c);
  if (n == 4) {
    b.vessel(
      x,
      y,
      z - .035 * s,
      1.02 * s,
      .025 * s,
      _wall,
      _wall,
      id: id,
      wall: .27 * s,
      sides: 48,
    );
    b.vessel(
      x,
      y,
      z - .035 * s,
      .92 * s,
      .027 * s,
      _stone,
      _stone,
      id: id,
      wall: .06 * s,
      sides: 48,
    );
  } else if (n == 5 || n == 8) {
    for (var j = 0; j < 5; j++) {
      final h = (-.42 + j * .21) * s,
          rr = math.sqrt(.63 * .63 - h * h / (s * s)) * s;
      b.vessel(
        x,
        y,
        z + h,
        rr,
        .028 * s,
        n == 5 ? (j.isEven ? _wall : _red) : _white,
        _white,
        id: id,
        wall: .018 * s,
        sides: 40,
      );
    }
    if (n == 5) {
      _oval(
        b,
        id,
        x + .18 * s,
        y + .58 * s,
        z - .12 * s,
        .13 * s,
        .03 * s,
        .07 * s,
        _red,
      );
    }
  } else if (n == 7) {
    for (var i = 0; i < 10; i++) {
      final a = i * 2.4,
          h = (-.43 + i * .09) * s,
          rr = math.sqrt(.63 * .63 - h * h / (s * s)) * s;
      _oval(
        b,
        id,
        x + rr * math.cos(a),
        y + rr * math.sin(a),
        z + h,
        .13 * s,
        .10 * s,
        .07 * s,
        _green,
      );
    }
  } else if (n == 1) {
    // Pluto's pale heart-shaped region, separate from Mercury's cratered surface.
    _oval(
      b,
      id,
      x - .12 * s,
      y + .55 * s,
      z + .15 * s,
      .19 * s,
      .09 * s,
      .16 * s,
      _wall,
    );
    _oval(
      b,
      id,
      x + .13 * s,
      y + .55 * s,
      z + .15 * s,
      .19 * s,
      .09 * s,
      .16 * s,
      _wall,
    );
    b.face(
      [
        V3(x - .29 * s, y + .56 * s, z + .10 * s),
        V3(x + .29 * s, y + .56 * s, z + .10 * s),
        V3(x, y + .63 * s, z - .18 * s),
      ],
      _wall,
      id: id,
    );
  } else if (n == 6 || n == 9) {
    for (var i = 0; i < 8; i++) {
      final a = i * 2.4,
          h = (-.34 + i * .09) * s,
          rr = math.sqrt(.63 * .63 - h * h / (s * s)) * s;
      _oval(
        b,
        id,
        x + rr * math.cos(a),
        y + rr * math.sin(a),
        z + h,
        .075 * s,
        .07 * s,
        .045 * s,
        n == 6 ? _wood : _ink,
      );
    }
  }
  if (n == 10) {
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      _rod(
        b,
        id,
        V3(x + .65 * s * math.cos(a), y, z + .65 * s * math.sin(a)),
        V3(x + .85 * s * math.cos(a), y, z + .85 * s * math.sin(a)),
        .03 * s,
        _gold,
      );
    }
  }
}

void _scopeTube(MeshBuilder b, String id) {
  for (var i = 0; i < 3; i++) {
    final a = i * math.pi * 2 / 3;
    _rod(
      b,
      id,
      const V3(0, 0, .86),
      V3(.58 * math.cos(a), .58 * math.sin(a), .06),
      .042,
      _stone,
    );
  }
  _rod(b, id, const V3(-.53, 0, .71), const V3(.45, 0, 1.41), .20, _navy);
  _rod(b, id, const V3(.45, 0, 1.41), const V3(.51, 0, 1.45), .18, _glass);
  _rod(b, id, const V3(-.53, 0, .71), const V3(-.68, 0, .60), .08, _ink);
}

void _spaceModel(MeshBuilder b, String id, int n) {
  if (n <= 10) {
    _planet(b, id, n);
    return;
  }
  switch (n) {
    case 11:
    case 12:
      _planet(b, id, 10, z: .36, s: .39);
      for (var i = 0; i < 48; i++) {
        final a = i * math.pi / 24, q = (i + 1) * math.pi / 24;
        _studyLine(
          b,
          id,
          1.15 * math.cos(a),
          .76 * math.sin(a),
          1.15 * math.cos(q),
          .76 * math.sin(q),
          c: _stone,
          r: .015,
          z: .36,
        );
        if (n == 12 && i % 2 == 0) {
          _oval(
            b,
            id,
            1.05 * math.cos(a),
            .72 * math.sin(a),
            .36,
            .05,
            .045,
            .04,
            _wood,
          );
        }
      }
      if (n == 11) _planet(b, id, 7, x: .94, y: .43, z: .36, s: .24);
      break;
    case 13:
    case 14:
    case 15:
    case 16:
      _oval(b, id, 0, 0, .70, .63, .63, .63, _ink);
      // Lighting is a schematic surface overlay, not lunar geography.
      for (var i = 0; i < 28; i++)
        for (var j = 0; j < 14; j++) {
          final a = i * math.pi / 14,
              h = -.59 + j * .087,
              rr = math.sqrt(.63 * .63 - h * h);
          final x = rr * math.cos(a), y = rr * math.sin(a);
          if (n == 16 || (n == 15 && x > 0) || (n == 14 && x > .36)) {
            _oval(b, id, x, y, .70 + h, .045, .045, .045, _wall);
          }
        }
      break;
    case 17:
      _person(b, id, 0, 0, s: 1.35, c: _white);
      _oval(b, id, 0, .02, 1.67, .28, .27, .28, _white);
      _oval(b, id, 0, .24, 1.67, .22, .07, .17, _glass);
      b.box(-.28, -.30, .63, .56, .22, .61, _stone, id: id);
      break;
    case 18:
      _rod(b, id, const V3(-.69, 0, .69), const V3(.69, 0, .69), .20, _white);
      for (final x in [-.85, .85])
        for (final q in [-1.0, 1.0]) {
          b.box(x - .44, q * .56 - .20, .65, .88, .40, .045, _navy, id: id);
          for (var i = 0; i < 7; i++) {
            b.box(
              x - .40 + i * .12,
              q * .56 - .19,
              .699,
              .016,
              .38,
              .008,
              _glass,
              id: id,
            );
          }
        }
      _rod(b, id, const V3(0, -.70, .69), const V3(0, .70, .69), .13, _stone);
      break;
    case 19:
      _ground(b, id);
      b.cylinder(0, 0, .08, .75, .68, _wall, id: id, sides: 36);
      _oval(b, id, 0, 0, .85, .76, .76, .53, _stone);
      b.box(-.12, -.80, .08, .24, .08, .59, _navy, id: id);
      break;
    case 20:
      _person(b, id, -.65, 0, s: 1.15);
      final p = MeshBuilder();
      _scopeTube(p, id);
      _place(b, p, id, .57, .10, .05, s: .73);
      break;
    case 21:
      _scopeTube(b, id);
      break;
    case 22:
    case 24:
    case 26:
      for (var i = 0; i < (n == 26 ? 70 : 19); i++) {
        final a = i * 2.399,
            r = (n == 26 ? .13 + i * .012 : .24 + (i % 5) * .17);
        final x = r * math.cos(a), z = .70 + r * math.sin(a);
        _oval(
          b,
          id,
          x,
          .02 * math.sin(i),
          z,
          n == 26 ? .028 : .045,
          n == 26 ? .028 : .045,
          n == 26 ? .028 : .045,
          i % 3 == 0 ? _gold : _white,
        );
        if (n == 24 && i < 7 && i > 0) {
          final p = (i - 1) * 2.399, rr = .24 + ((i - 1) % 5) * .17;
          _rod(
            b,
            id,
            V3(rr * math.cos(p), 0, .70 + rr * math.sin(p)),
            V3(x, 0, z),
            .012,
            _glass,
          );
        }
      }
      if (n == 22) _planet(b, id, 7, x: .26, z: .58, s: .32);
      break;
    case 23:
      _planet(b, id, 10, s: .85);
      break;
    case 25:
      _oval(b, id, .60, 0, .89, .20, .19, .20, _white);
      for (var i = 0; i < 11; i++) {
        _rod(
          b,
          id,
          const V3(.60, 0, .89),
          V3(-.82, .02 * i - .10, .25 + i * .045),
          .012,
          _glass,
        );
      }
      break;
  }
}

MeshBuilder _academic(String id) {
  final b = MeshBuilder(), n = int.parse(id.split('_').last);
  if (id.startsWith('t089_')) {
    _mathModel(b, id, n);
  } else if (id.startsWith('t090_'))
    _labModel(b, id, n);
  else
    _spaceModel(b, id, n);
  return b;
}

String? academicStudyNote(String id) => academicIds.contains(id)
    ? 'Schematic learning model, not to scale. Mathematical marks and astronomical lighting are simplified; laboratory equipment is not an operating guide.'
    : null;

/// Schematic original botanical models; species vary naturally.
const treePlantIds = <String>{
  't097_02',
  't097_04',
  't097_05',
  't097_06',
  't097_07',
  't097_08',
  't097_09',
  't097_010',
  't097_011',
  't097_012',
  't097_013',
  't097_014',
  't097_015',
  't097_016',
  't097_017',
  't097_018',
};
const flowerIds = <String>{
  't098_01',
  't098_02',
  't098_03',
  't098_04',
  't098_05',
  't098_06',
  't098_07',
  't098_08',
  't098_010',
  't098_011',
  't098_012',
  't098_015',
  't098_016',
  't098_017',
  't098_020',
  't098_021',
  't098_022',
  't098_025',
  't098_026',
  't098_027',
};
const botanicalIds = <String>{...treePlantIds, ...flowerIds};
List<MeshFace> botanicalFaces(String id) => botanicalIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_botanical(id).faces),
      )
    : const [];
void _leafShape(
  MeshBuilder b,
  String id,
  V3 a,
  V3 tip,
  double width,
  Color c, {
  int lobes = 0,
}) {
  final dx = tip.x - a.x,
      dy = tip.y - a.y,
      dz = tip.z - a.z,
      len = math.sqrt(dx * dx + dy * dy + dz * dz);
  final wx = dy.abs() + dx.abs() < .001
          ? 1.0
          : -dy / math.sqrt(dx * dx + dy * dy),
      wy = dy.abs() + dx.abs() < .001 ? 0.0 : dx / math.sqrt(dx * dx + dy * dy);
  for (var i = 0; i < 12; i++) {
    final t = i / 12, q = (i + 1) / 12;
    V3 p(double k, double sign) {
      final w =
          width *
          math.sin(k * math.pi) *
          (lobes == 0 ? 1 : .65 + .35 * math.cos(k * math.pi * lobes * 2));
      return V3(
        a.x + dx * k + wx * w * sign,
        a.y + dy * k + wy * w * sign,
        a.z + dz * k + .04 * math.sin(k * math.pi),
      );
    }

    if (len > 0) {
      b.face([p(t, -1), p(q, -1), p(q, 1), p(t, 1)], c, id: id);
      b.face([p(t, 1), p(q, 1), p(q, -1), p(t, -1)], c, id: id);
    }
  }
  _rod(b, id, a, tip, .009, _green);
}

void _plantRoots(MeshBuilder b, String id, double z, {Color c = _wood}) {
  for (var i = 0; i < 7; i++) {
    final a = i * math.pi * 2 / 7;
    final p = V3(.32 * math.cos(a), .32 * math.sin(a), z - .30),
        q = V3(.59 * math.cos(a), .59 * math.sin(a), z - .49);
    _rod(b, id, V3(0, 0, z), p, .049, c);
    _rod(b, id, p, q, .025, c);
    for (final v in [-.32, .32]) {
      _rod(
        b,
        id,
        p,
        V3(.46 * math.cos(a + v), .46 * math.sin(a + v), z - .43),
        .014,
        c,
      );
    }
  }
}

void _plantStem(
  MeshBuilder b,
  String id, {
  double h = 1.08,
  int leaves = 3,
  Color c = _green,
}) {
  _rod(b, id, const V3(0, 0, .05), V3(0, 0, h), .034, c);
  for (var i = 0; i < leaves; i++) {
    final a = i * 2.399, z = .28 + i * .20;
    _leafShape(
      b,
      id,
      V3(0, 0, z),
      V3(.39 * math.cos(a), .39 * math.sin(a), z + .19),
      .11,
      _green,
    );
  }
}

void _treeSpecies(MeshBuilder b, String id, int n) {
  final trunk = n == 8 ? _white : _wood;
  final h = n == 7
      ? 2.40
      : n == 15
      ? 1.90
      : n == 10
      ? 1.82
      : 1.26;
  _rod(b, id, const V3(0, 0, .05), V3(0, 0, h), n == 7 ? .17 : .095, trunk);
  if (n == 8)
    for (var i = 0; i < 8; i++) {
      b.box(-.08, .086, .12 + i * .14, .16, .02, .038, _ink, id: id);
    }
  if (n == 7 || n == 10) {
    for (var i = 0; i < 5; i++) {
      final z = .50 + i * h * .20, r = (.63 - i * .095) * (n == 7 ? .74 : 1.0);
      b.cylinder(0, 0, z, r, .65, _green, id: id, sides: 22, topRadius: .025);
    }
  } else if (n == 15) {
    for (var i = 0; i < 9; i++) {
      final a = i * math.pi * 2 / 9;
      for (var j = 0; j < 5; j++) {
        final d = .18 + j * .16;
        _leafShape(
          b,
          id,
          V3(d * math.cos(a), d * math.sin(a), h + .18 * math.sin(j * .65)),
          V3(
            (d + .29) * math.cos(a + .20),
            (d + .29) * math.sin(a + .20),
            h + .12 - j * .045,
          ),
          .10,
          _green,
        );
      }
    }
  } else if (n == 14) {
    for (var i = 0; i < 9; i++) {
      final a = i * math.pi * 2 / 9;
      _rod(
        b,
        id,
        const V3(0, 0, 1.13),
        V3(.45 * math.cos(a), .45 * math.sin(a), 1.68),
        .038,
        _wood,
      );
      for (var j = 0; j < 5; j++) {
        _leafShape(
          b,
          id,
          V3(.45 * math.cos(a), .45 * math.sin(a), 1.68 - j * .15),
          V3(.60 * math.cos(a), .60 * math.sin(a), 1.49 - j * .17),
          .075,
          _green,
        );
      }
    }
  } else {
    for (var i = 0; i < 7; i++) {
      final a = i * 2.399,
          rr = n == 17
              ? .50
              : n == 18
              ? .66
              : .43,
          zz = h + .19 * math.sin(i);
      _rod(
        b,
        id,
        const V3(0, 0, .84),
        V3(rr * math.cos(a), rr * math.sin(a), zz),
        .048,
        trunk,
      );
      _oval(
        b,
        id,
        rr * math.cos(a),
        rr * math.sin(a),
        zz + .16,
        n == 17 ? .32 : .42,
        n == 18 ? .41 : .32,
        n == 17 ? .47 : .34,
        n == 13 ? _gold : _green,
      );
      if (n == 9 || n == 16) {
        for (var j = 0; j < 3; j++) {
          _oval(
            b,
            id,
            rr * math.cos(a) + .16 * math.cos(j * 2.1),
            rr * math.sin(a) + .16 * math.sin(j * 2.1),
            zz + .42,
            .065,
            .065,
            .045,
            n == 9 ? _pink : _white,
          );
        }
      }
    }
  }
}

void _botFlower(
  MeshBuilder b,
  String id,
  int n, {
  double x = 0,
  double y = 0,
  double z = .95,
  double s = 1,
}) {
  final p = MeshBuilder();
  _plantStem(p, id, h: z, leaves: 2);
  final petals = n == 10
      ? 16
      : n == 11
      ? 6
      : n == 12
      ? 5
      : n == 15
      ? 18
      : n == 16
      ? 9
      : n == 17
      ? 6
      : n == 20
      ? 6
      : n == 21
      ? 5
      : n == 22
      ? 5
      : n == 25
      ? 6
      : n == 26
      ? 6
      : 8;
  final color = n == 10 || n == 26
      ? _gold
      : n == 11 || n == 15 || n == 12
      ? _red
      : n == 16 || n == 21
      ? _white
      : n == 17
      ? _pink
      : _purple;
  for (var i = 0; i < petals; i++) {
    final a = i * math.pi * 2 / petals,
        r = n == 15
            ? .22
            : n == 11
            ? .16
            : .30;
    final h = n == 11
        ? .18
        : n == 25
        ? .12
        : n == 20
        ? .14
        : .01;
    _oval(
      p,
      id,
      r * math.cos(a),
      r * math.sin(a),
      z + h,
      .14,
      .13,
      n == 11
          ? .25
          : n == 25
          ? .20
          : .07,
      color,
    );
    if (n == 15 || n == 16) {
      _oval(
        p,
        id,
        .12 * math.cos(a),
        .12 * math.sin(a),
        z + .12,
        .10,
        .08,
        .08,
        color,
      );
    }
    if (n == 20 && i % 2 == 0) {
      _oval(
        p,
        id,
        .24 * math.cos(a),
        .24 * math.sin(a),
        z + .18,
        .09,
        .09,
        .19,
        _purple,
      );
    }
  }
  _oval(
    p,
    id,
    0,
    0,
    z + .075,
    n == 10 ? .22 : .10,
    n == 10 ? .22 : .10,
    .07,
    n == 10 ? _wood : _gold,
  );
  if (n == 10)
    for (var i = 0; i < 25; i++) {
      final a = i * 2.399, r = .18 * math.sqrt(i / 25);
      _oval(
        p,
        id,
        r * math.cos(a),
        r * math.sin(a),
        z + .14,
        .018,
        .018,
        .016,
        _gold,
      );
    }
  if (n == 12) _rod(p, id, const V3(0, 0, .95), V3(0, 0, z + .40), .025, _gold);

  if (n == 26) {
    b.vessel(
      x,
      y,
      z * s + .09,
      .17 * s,
      .16 * s,
      _gold,
      _gold,
      id: id,
      wall: .025 * s,
      sides: 24,
    );
  }
  _place(b, p, id, x, y, 0, s: s);
}

MeshBuilder _botanical(String id) {
  final b = MeshBuilder(), n = int.parse(id.split('_').last);
  if (id.startsWith('t097_')) {
    switch (n) {
      case 2:
        _rod(
          b,
          id,
          const V3(-.60, 0, .10),
          const V3(.51, 0, 1.23),
          .095,
          _wood,
        );
        for (var i = 0; i < 4; i++) {
          final x = -.40 + i * .24, z = .30 + i * .24;
          _rod(b, id, V3(x, 0, z), V3(x - .22, .20, z + .39), .037, _wood);
          _leafShape(
            b,
            id,
            V3(x - .22, .20, z + .39),
            V3(x - .35, .32, z + .64),
            .13,
            _green,
          );
        }
        break;
      case 4:
        _rod(b, id, const V3(0, 0, .06), const V3(0, 0, 1.42), .32, _wood);
        for (var i = 0; i < 5; i++) {
          b.vessel(
            0,
            0,
            1.43,
            .10 + i * .043,
            .012,
            _gold,
            _wood,
            id: id,
            wall: .012,
            sides: 24,
          );
        }
        break;
      case 5:
        _plantRoots(b, id, .66);
        _rod(b, id, const V3(0, 0, .66), const V3(0, 0, 1.15), .09, _wood);
        break;
      case 6:
        _leafShape(
          b,
          id,
          const V3(0, -.69, .12),
          const V3(0, .69, .12),
          .38,
          _green,
        );
        for (var i = 0; i < 5; i++)
          for (final q in [-1.0, 1.0]) {
            {
              _studyLine(
                b,
                id,
                0,
                -.43 + i * .18,
                q * .27,
                -.26 + i * .18,
                c: _gold,
                r: .009,
                z: .16,
              );
            }
          }
        break;
      case 11:
        for (var j = 0; j < 8; j++)
          for (var i = 0; i < 7; i++) {
            final a = i * math.pi * 2 / 7 + j * .35,
                r = .14 + .23 * math.sin((j + 1) * math.pi / 9);
            _oval(
              b,
              id,
              r * math.cos(a),
              r * math.sin(a),
              .14 + j * .12,
              .13,
              .10,
              .09,
              _wood,
            );
          }
        break;
      case 12:
        for (var i = 0; i < 9; i++) {
          final a = -.6 + i * .15;
          _rod(
            b,
            id,
            const V3(0, 0, .10),
            V3(.65 * math.sin(a), .20 * math.cos(i), 1.25 - .04 * i),
            .014,
            _green,
          );
        }
        break;
      default:
        _treeSpecies(b, id, n);
    }
    return b;
  }
  switch (n) {
    case 1:
      _oval(b, id, 0, 0, .31, .38, .22, .27, _wood);
      _studyLine(b, id, -.26, 0, .26, 0, c: _gold, z: .57, r: .014);
      break;
    case 2:
      _plantStem(b, id, h: .72, leaves: 2);
      b.cylinder(0, 0, .05, .33, .20, _wood, id: id, sides: 24);
      break;
    case 3:
      _plantRoots(b, id, .67, c: _gold);
      _rod(b, id, const V3(0, 0, .67), const V3(0, 0, 1.20), .035, _green);
      break;
    case 4:
      _plantStem(b, id, h: 1.36, leaves: 4, c: _gold);
      break;
    case 5:
      _leafShape(
        b,
        id,
        const V3(0, -.60, .13),
        const V3(.15, .63, .13),
        .38,
        _green,
      );
      break;
    case 6:
      _plantStem(b, id, h: 1.10);
      _oval(b, id, 0, 0, 1.24, .14, .14, .26, _pink);
      break;
    case 7:
      _botFlower(b, id, 7);
      break;
    case 8:
      _oval(b, id, 0, 0, .23, .34, .57, .095, _pink);
      _studyLine(b, id, 0, -.42, 0, .42, c: _red, z: .33, r: .012);
      break;
    case 27:
      for (var i = 0; i < 5; i++) {
        final a = i * math.pi * 2 / 5;
        _botFlower(
          b,
          id,
          [10, 11, 15, 21, 22][i],
          x: .33 * math.cos(a),
          y: .33 * math.sin(a),
          z: 1.18,
          s: .83,
        );
      }
      b.vessel(
        0,
        0,
        .05,
        .27,
        .55,
        _wall,
        _white,
        id: id,
        wall: .04,
        sides: 28,
      );
      break;
    default:
      _botFlower(b, id, n);
  }
  return b;
}

String? botanicalStudyNote(String id) => botanicalIds.contains(id)
    ? 'Simplified botanical study model; colors, sizes and shapes naturally vary by species and cultivar.'
    : null;

/// Original airport, travel, music and school contextual models.
const airportIds = <String>{
  't082_01',
  't082_02',
  't082_03',
  't082_04',
  't082_05',
  't082_06',
  't082_09',
  't082_010',
  't082_011',
  't082_012',
  't082_013',
  't082_014',
  't082_017',
  't082_018',
  't082_019',
  't082_020',
  't082_021',
  't082_022',
};
const planeTripIds = <String>{
  't083_0B',
  't083_0C',
  't083_0D',
  't083_0E',
  't083_0G',
  't083_0H',
  't083_0I',
  't083_0J',
  't083_0K',
  't083_0L',
};
const musicStudyIds = <String>{
  't091_01',
  't091_02',
  't091_03',
  't091_04',
  't091_05',
  't091_08',
  't091_09',
  't091_010',
  't091_013',
  't091_014',
  't091_015',
  't091_018',
  't091_019',
  't091_020',
};
const schoolTypeIds = <String>{
  't084_01',
  't084_02',
  't084_03',
  't084_04',
  't084_05',
  't084_06',
  't084_07',
  't084_08',
  't084_09',
};
const travelStudyIds = <String>{
  ...airportIds,
  ...planeTripIds,
  ...musicStudyIds,
  ...schoolTypeIds,
};
const travelActionIds = <String>{...planeTripIds};
bool hasTravelAction(String id) => travelActionIds.contains(id);
List<MeshFace> travelStudyFaces(String id) => travelStudyIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_travelStudy(id, .35).faces),
      )
    : const [];
List<MeshFace> travelActionFaces(String id, double phase) => hasTravelAction(id)
    ? List.unmodifiable(
        _travelStudy(
          id,
          phase.isFinite ? phase.clamp(0.0, 1.0).toDouble() : 0.0,
        ).faces,
      )
    : const [];
void _travelPlane(MeshBuilder b, String id, {bool runway = false}) {
  _oval(b, id, 0, 0, .58, 1.24, .20, .22, _white);
  _oval(b, id, 1.02, 0, .60, .23, .20, .18, _white);
  for (final q in [-1.0, 1.0]) {
    foodPrism(
      b,
      id,
      [
        const Offset(-.38, 0),
        const Offset(.28, 0),
        Offset(-.55, q * .98),
        Offset(-.81, q * .98),
      ],
      .48,
      .07,
      _silverCity,
    );
    foodPrism(
      b,
      id,
      [
        const Offset(-1.03, 0),
        const Offset(-.66, 0),
        Offset(-1.06, q * .46),
        Offset(-1.18, q * .46),
      ],
      .69,
      .05,
      _silverCity,
    );
    _rod(b, id, V3(-.02, q * .48, .39), V3(.48, q * .48, .39), .10, _navy);
    for (var i = 0; i < 10; i++) {
      b.box(
        -.77 + i * .16,
        q * .195 - .012,
        .64,
        .075,
        .025,
        .064,
        _glass,
        id: id,
      );
    }
  }
  b.face(
    [
      const V3(-1.14, 0, .72),
      const V3(-.69, 0, .72),
      const V3(-1.02, 0, 1.18),
      const V3(-1.20, 0, 1.18),
    ],
    _navy,
    id: id,
  );
  _oval(b, id, 1.10, .13, .67, .16, .07, .08, _navy);
  if (runway)
    for (final x in [-.57, .57]) {
      for (final q in [-1.0, 1.0]) {
        {
          _rod(b, id, V3(x, q * .14, .29), V3(x, q * .14, .38), .075, _ink);
        }
      }
    }
}

void _travelBag(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double s = 1,
  Color c = _navy,
}) {
  b.box(
    x - .32 * s,
    y - .19 * s,
    z + .07 * s,
    .64 * s,
    .38 * s,
    .70 * s,
    c,
    id: id,
  );
  b.box(
    x - .23 * s,
    y + .195 * s,
    z + .17 * s,
    .46 * s,
    .035 * s,
    .45 * s,
    _stone,
    id: id,
  );
  for (final q in [-1.0, 1.0]) {
    _rod(
      b,
      id,
      V3(x + q * .20 * s, y, z + .76 * s),
      V3(x + q * .20 * s, y, z + .89 * s),
      .025 * s,
      _ink,
    );
    _oval(
      b,
      id,
      x + q * .22 * s,
      y,
      z + .06 * s,
      .065 * s,
      .07 * s,
      .06 * s,
      _ink,
    );
  }
  _rod(
    b,
    id,
    V3(x - .20 * s, y, z + .89 * s),
    V3(x + .20 * s, y, z + .89 * s),
    .032 * s,
    _ink,
  );
}

void _travelSeat(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double s = 1,
  bool belt = false,
}) {
  b.box(
    x - .25 * s,
    y - .29 * s,
    z + .24 * s,
    .50 * s,
    .58 * s,
    .13 * s,
    _navy,
    id: id,
  );
  b.box(
    x - .25 * s,
    y - .30 * s,
    z + .37 * s,
    .50 * s,
    .12 * s,
    .78 * s,
    _navy,
    id: id,
  );
  for (final q in [-1.0, 1.0]) {
    _rod(
      b,
      id,
      V3(x + q * .20 * s, y, z + .05 * s),
      V3(x + q * .20 * s, y, z + .24 * s),
      .035 * s,
      _stone,
    );
    _rod(
      b,
      id,
      V3(x + q * .29 * s, y - .19 * s, z + .53 * s),
      V3(x + q * .29 * s, y + .24 * s, z + .53 * s),
      .038 * s,
      _stone,
    );
  }
  if (belt) {
    _rod(
      b,
      id,
      V3(x - .25 * s, y + .04 * s, z + .40 * s),
      V3(x + .25 * s, y + .04 * s, z + .40 * s),
      .03 * s,
      _gold,
    );
    b.box(
      x - .055 * s,
      y + .012 * s,
      z + .39 * s,
      .11 * s,
      .10 * s,
      .06 * s,
      _silverCity,
      id: id,
    );
  }
}

void _travelCounter(MeshBuilder b, String id, {int type = 0}) {
  b.box(-.77, -.35, .08, 1.54, .70, .79, _wall, id: id);
  b.box(-.80, -.38, .87, 1.60, .76, .08, _navy, id: id);
  _computer(b, id, -.46, 0, .95, s: .48);
  if (type == 1) b.box(.15, .355, .37, .46, .03, .30, _gold, id: id);
  if (type == 2) {
    b.box(.20, -.34, .95, .49, .68, .07, _stone, id: id);
    _travelBag(b, id, .45, 0, 1.02, s: .49);
  }
}

void _travelBoard(
  MeshBuilder b,
  String id, {
  double x = 0,
  double z = .15,
  double s = 1,
}) {
  b.box(x - .77 * s, -.055 * s, z, 1.54 * s, .11 * s, .91 * s, _ink, id: id);
  for (var i = 0; i < 5; i++) {
    b.box(
      x - .67 * s,
      .06 * s,
      z + (.13 + i * .14) * s,
      .45 * s,
      .012,
      .05 * s,
      _white,
      id: id,
    );
    b.box(
      x + .22 * s,
      .06 * s,
      z + (.13 + i * .14) * s,
      .39 * s,
      .012,
      .05 * s,
      i.isEven ? _green : _gold,
      id: id,
    );
  }
}

void _travelCarousel(MeshBuilder b, String id, bool hall) {
  b.vessel(0, 0, .12, .81, .27, _stone, _ink, id: id, wall: .30, sides: 40);
  for (var i = 0; i < 24; i++) {
    final a = i * math.pi / 12;
    _rod(
      b,
      id,
      V3(.53 * math.cos(a), .53 * math.sin(a), .40),
      V3(.77 * math.cos(a), .77 * math.sin(a), .40),
      .012,
      _ink,
    );
  }
  _travelBag(b, id, .50, .34, .42, s: .53, c: _red);
  _travelBag(b, id, -.58, -.21, .42, s: .55);
  if (hall) {
    _person(b, id, .89, -.58, s: .74);
    _travelBoard(b, id, x: 0, z: 1.00, s: .66);
  }
}

void _travelCabin(MeshBuilder b, String id, {double t = .35, int mode = 0}) {
  _ground(b, id, w: 2.6, d: 1.9, c: _wall);
  b.box(-1.30, -.94, .08, 2.60, .09, 1.60, _stone, id: id);
  for (var i = 0; i < 3; i++) {
    _oval(b, id, -.79 + i * .79, -.84, 1.10, .23, .02, .29, _glass);
  }
  for (final x in [-.68, 0.0, .68]) {
    _travelSeat(b, id, x, -.12, .08, s: .85, belt: mode == 2);
  }
  if (mode == 1) {
    b.box(-1.12, -.82, 1.38, 2.24, .55, .22, _white, id: id);
    _travelBag(b, id, .62, .03, 1.03 + .48 * t, s: .43, c: _red);
  }
  if (mode == 3) {
    b.box(.93, -.80, .12, .32, .09, 1.39, _green, id: id);
    _vArrow(b, id, 1.08, -.69, 1.38, s: .44);
  }
}

void _airportStudy(MeshBuilder b, String id, int n) {
  switch (n) {
    case 1:
      _ground(b, id, w: 3.4, d: 2.0);
      b.box(-1.24, -.77, .08, 2.48, 1.05, .85, _glass, id: id);
      b.box(-1.31, -.82, .93, 2.62, 1.15, .11, _white, id: id);
      for (var i = 0; i < 6; i++) {
        b.box(-1.20 + i * .46, .283, .08, .035, .035, .84, _stone, id: id);
      }
      final p = MeshBuilder();
      _travelPlane(p, id, runway: true);
      _place(b, p, id, .13, .68, .08, s: .49);
      break;
    case 2:
    case 3:
    case 20:
    case 21:
      _travelCounter(
        b,
        id,
        type: n == 20 || n == 21
            ? 1
            : n == 3
            ? 2
            : 0,
      );
      if (n != 3) _person(b, id, -.15, -.52, s: .86, c: n == 21 ? _ink : _navy);
      if (n == 20) _travelBag(b, id, .84, .54, .08, s: .66, c: _gold);
      break;
    case 4:
      _travelBoard(b, id);
      break;
    case 5:
      _ground(b, id);
      b.box(-.91, -.55, .08, 1.82, .13, 1.41, _glass, id: id);
      b.box(-.35, -.40, .08, .70, .035, 1.02, _ink, id: id);
      _travelBoard(b, id, z: 1.12, s: .64);
      break;
    case 6:
      _ground(b, id);
      for (final x in [-.68, 0.0, .68]) {
        _travelSeat(b, id, x, -.12, .08, s: .85);
      }
      _travelBoard(b, id, z: 1.27, s: .64);
      break;
    case 9:
      _travelPlane(b, id);
      break;
    case 10:
      _travelCabin(b, id, t: .86, mode: 1);
      break;
    case 11:
      _ground(b, id, w: 2.0, d: 1.7);
      for (final x in [-.42, .42]) {
        _travelSeat(b, id, x, -.32, .08, s: .85);
      }
      b.box(-.81, .24, .22, 1.62, .48, .48, _ink, id: id);
      for (var i = 0; i < 5; i++) {
        b.box(-.69 + i * .28, .29, .70, .20, .29, .025, _glass, id: id);
      }
      break;
    case 12:
    case 13:
      _person(b, id, 0, 0, s: 1.27, c: n == 12 ? _navy : _purple);
      if (n == 12) {
        b.cylinder(0, 0, 1.68, .20, .08, _ink, id: id, sides: 24);
        b.box(-.16, .12, 1.64, .32, .14, .045, _ink, id: id);
      } else {
        _travelBag(b, id, .60, .10, .08, s: .72, c: _pink);
        _oval(b, id, 0, .15, .99, .13, .035, .07, _red);
      }
      break;
    case 14:
      _oval(b, id, 0, 0, .49, .31, .23, .29, _gold);
      b.vessel(
        0,
        0,
        .25,
        .25,
        .18,
        _white,
        _glass,
        id: id,
        wall: .03,
        sides: 28,
      );
      _rod(b, id, const V3(0, 0, .25), const V3(.24, 0, .05), .034, _stone);
      break;
    case 17:
    case 18:
      _travelCarousel(b, id, n == 17);
      break;
    case 19:
      _ground(b, id);
      b.box(-.56, -.36, .24, 1.12, .72, .10, _silverCity, id: id);
      for (final x in [-.44, .44])
        for (final y in [-.29, .29]) {
          {
            _vWheel(b, id, x, y, .14, .13);
          }
        }
      _rod(
        b,
        id,
        const V3(-.54, 0, .30),
        const V3(-.71, 0, 1.02),
        .045,
        _stone,
      );
      _travelBag(b, id, .15, 0, .34, s: .73);
      break;
    case 22:
      _officePage(b, id, 0, 0, .05, w: .86, d: 1.24);
      for (var i = 0; i < 5; i++) {
        b.box(-.37, -.43 + i * .17, .083, .08, .08, .012, _navy, id: id);
      }
      break;
  }
}

void _tripStudy(MeshBuilder b, String id, double t) {
  final n = id.split('_').last;
  if (n == '0B' || n == '0D' || n == '0E') {
    _travelCounter(b, id, type: n == '0B' ? 2 : 0);
    _person(b, id, -.12, -.49, s: .83);
    if (n == '0B') {
      _travelBag(b, id, .90 - .52 * t, .49, .08 + .80 * t, s: .55, c: _red);
    } else {
      final p = MeshBuilder();
      _vTicket(p, id);
      _place(b, p, id, .30, .37 + .40 * t, .95, s: .36);
      if (n == '0D') _travelBoard(b, id, z: 1.29, s: .62);
    }
  } else if (n == '0C') {
    _ground(b, id);
    for (final x in [-.50, .50]) {
      b.box(x - .07, -.32, .08, .14, .64, 1.45, _stone, id: id);
    }
    b.box(-.57, -.32, 1.53, 1.14, .64, .12, _stone, id: id);
    _person(b, id, 0, .68 - 1.30 * t, s: .80);
  } else if (n == '0G') {
    _travelCabin(b, id);
    _person(b, id, -.94 + .80 * t, .58, s: .67, c: _pink);
  } else if (n == '0H')
    _travelCabin(b, id, t: t, mode: 1);
  else if (n == '0I') {
    _travelSeat(b, id, 0, 0, .08, s: 1.15);
    _rod(
      b,
      id,
      const V3(-.29, 0, .54),
      V3(-.10 + .10 * t, 0, .54),
      .035,
      _gold,
    );
    _rod(b, id, const V3(.29, 0, .54), V3(.10 - .10 * t, 0, .54), .035, _gold);
  } else if (n == '0J') {
    _travelCabin(b, id, mode: 3);
    _person(b, id, -.95 + 1.55 * t, .59, s: .64);
  } else if (n == '0K') {
    _travelSeat(b, id, 0, 0, .08, s: .90);
    final p = MeshBuilder();
    _vTicket(p, id);
    _place(b, p, id, .64 - .48 * t, .32, 1.16, s: .46);
  } else {
    _ground(b, id, w: 3.2, d: 1.5, c: _road);
    final p = MeshBuilder();
    _travelPlane(p, id, runway: true);
    _place(b, p, id, -.42 + .84 * t, 0, .08 + .67 * t, s: .65);
  }
}

void _musicWind(MeshBuilder b, String id, int n) {
  if (n == 3) {
    _rod(
      b,
      id,
      const V3(-.70, 0, .55),
      const V3(.70, 0, .55),
      .064,
      _silverCity,
    );
    for (var i = 0; i < 9; i++) {
      _oval(b, id, -.51 + i * .12, 0, .62, .047, .042, .025, _stone);
    }
    _oval(b, id, -.60, 0, .61, .065, .05, .024, _ink);
  } else {
    _rod(
      b,
      id,
      const V3(0, 0, .15),
      const V3(0, 0, 1.22),
      n == 4 ? .074 : .055,
      _ink,
    );
    b.cylinder(
      0,
      0,
      .05,
      n == 4 ? .17 : .13,
      .21,
      _ink,
      id: id,
      sides: 24,
      topRadius: .07,
    );
    for (var i = 0; i < 7; i++) {
      _oval(b, id, 0, .07, .29 + i * .13, .045, .028, .034, _silverCity);
    }
    _rod(
      b,
      id,
      const V3(0, 0, 1.22),
      const V3(0, 0, 1.42),
      .027,
      n == 4 ? _ink : _wood,
    );
  }
}

void _musicString(MeshBuilder b, String id, int n) {
  final h = n == 8
          ? 1.15
          : n == 9
          ? 1.49
          : 1.77,
      w = n == 8
          ? .30
          : n == 9
          ? .39
          : .48;
  _oval(b, id, 0, 0, h * .29, w, .12, h * .27, _wood);
  _oval(b, id, 0, 0, h * .52, w * .74, .11, h * .19, _wood);
  _rod(b, id, V3(0, 0, h * .62), V3(0, 0, h), .065, _wood);
  b.box(-.08, .11, h * .40, .16, .035, h * .46, _ink, id: id);
  for (var i = 0; i < 4; i++) {
    final x = -.045 + i * .03;
    _rod(b, id, V3(x, .15, h * .18), V3(x, .12, h * .97), .009, _white);
  }
  for (final q in [-1.0, 1.0]) {
    _rod(
      b,
      id,
      V3(q * .15, .12, h * .32),
      V3(q * .15, .12, h * .45),
      .018,
      _ink,
    );
    for (var i = 0; i < 2; i++) {
      _rod(
        b,
        id,
        V3(0, 0, h * .87 + i * .09),
        V3(q * .12, 0, h * .87 + i * .09),
        .025,
        _ink,
      );
    }
  }
  if (n != 8) _rod(b, id, const V3(0, 0, .05), V3(0, 0, h * .09), .04, _stone);
  _rod(b, id, const V3(.47, 0, .12), V3(.52, 0, h * .92), .025, _wood);
}

void _musicBrass(MeshBuilder b, String id, int n) {
  if (n == 13) {
    _rod(b, id, const V3(-.64, 0, .69), const V3(.45, 0, .69), .057, _gold);
    for (var i = 0; i < 3; i++) {
      _rod(
        b,
        id,
        V3(-.28 + i * .16, 0, .57),
        V3(-.28 + i * .16, 0, .92),
        .045,
        _gold,
      );
      b.cylinder(
        -.28 + i * .16,
        0,
        .92,
        .08,
        .045,
        _silverCity,
        id: id,
        sides: 16,
      );
    }
    _rod(b, id, const V3(-.48, 0, .44), const V3(.38, 0, .44), .055, _gold);
    _rod(b, id, const V3(.38, 0, .44), const V3(.38, 0, .69), .055, _gold);
  } else {
    final rx = n == 14 ? .44 : .48, rz = n == 14 ? .67 : .48;
    for (var i = 0; i < 40; i++) {
      final a = i * math.pi / 20, q = (i + 1) * math.pi / 20;
      _rod(
        b,
        id,
        V3(rx * math.cos(a), 0, .81 + rz * math.sin(a)),
        V3(rx * math.cos(q), 0, .81 + rz * math.sin(q)),
        .066,
        _gold,
      );
    }
    for (var i = 0; i < 3; i++) {
      _rod(
        b,
        id,
        V3(-.16 + i * .15, 0, .59),
        V3(-.16 + i * .15, 0, 1.04),
        .045,
        _gold,
      );
    }
  }
  if (n == 14) {
    b.cylinder(
      .38,
      0,
      1.06,
      .09,
      .42,
      _gold,
      id: id,
      sides: 28,
      topRadius: .31,
    );
    b.vessel(
      .38,
      0,
      1.48,
      .31,
      .055,
      _gold,
      _ink,
      id: id,
      wall: .035,
      sides: 28,
    );
  } else {
    final end = n == 13 ? .72 : .68;
    _rod(b, id, const V3(.45, 0, .69), V3(end, 0, .69), .13, _gold);
    _rod(b, id, V3(end, 0, .69), V3(end + .05, 0, .69), .24, _gold);
    _rod(b, id, V3(end + .051, 0, .69), V3(end + .061, 0, .69), .19, _ink);
  }
}

void _musicDrums(MeshBuilder b, String id) {
  _rod(b, id, const V3(0, -.20, .48), const V3(0, .20, .48), .40, _navy);
  _rod(b, id, const V3(0, .205, .48), const V3(0, .225, .48), .35, _white);
  for (final x in [-.53, .53]) {
    b.cylinder(x, 0, .62, .25, .29, _navy, id: id, sides: 28);
    b.cylinder(x, 0, .91, .25, .035, _white, id: id, sides: 28);
  }
  for (final x in [-.76, .76]) {
    _rod(b, id, V3(x, 0, .08), V3(x, 0, 1.28), .025, _stone);
    b.cylinder(x, 0, 1.28, .29, .028, _gold, id: id, sides: 32);
  }
}

void _musicKeyboard(MeshBuilder b, String id) {
  b.box(-.90, -.31, .05, 1.80, .62, .12, _ink, id: id);
  for (var i = 0; i < 14; i++) {
    b.box(-.85 + i * .12, -.13, .18, .111, .39, .032, _white, id: id);
  }
  for (var i = 0; i < 13; i++) {
    if (i % 7 != 2 && i % 7 != 6) {
      b.box(-.79 + i * .12, -.15, .214, .070, .22, .042, _ink, id: id);
    }
  }
}

void _musicStudy(MeshBuilder b, String id, int n) {
  switch (n) {
    case 1:
    case 2:
      _ground(b, id, w: 3.3, d: 2.0);
      for (var i = 0; i < 3; i++) {
        _person(b, id, -.92 + i * .92, -.38, s: .72, c: n == 1 ? _ink : _navy);
        final p = MeshBuilder();
        if (n == 1) {
          _musicString(p, id, 8 + i % 2);
        } else if (i == 1)
          _musicDrums(p, id);
        else
          _musicKeyboard(p, id);
        _place(b, p, id, -.92 + i * .92, .28, .08, s: .42);
      }
      break;
    case 3:
    case 4:
    case 5:
      _musicWind(b, id, n);
      break;
    case 8:
    case 9:
    case 10:
      _musicString(b, id, n);
      break;
    case 13:
    case 14:
    case 15:
      _musicBrass(b, id, n);
      break;
    case 18:
      _musicDrums(b, id);
      break;
    case 19:
      b.vessel(
        0,
        0,
        .05,
        .63,
        .15,
        _wood,
        _white,
        id: id,
        wall: .065,
        sides: 40,
      );
      for (var i = 0; i < 10; i++) {
        final a = i * math.pi / 5;
        b.cylinder(
          .58 * math.cos(a),
          .58 * math.sin(a),
          .20,
          .075,
          .035,
          _gold,
          id: id,
          sides: 16,
        );
      }
      break;
    case 20:
      _musicKeyboard(b, id);
      break;
  }
}

void _schoolStudy(MeshBuilder b, String id, int n) {
  // Types of school are contextual examples, not architecture-based classifications.
  _ground(b, id, w: 3.0, d: 2.0);
  if (n <= 3) {
    _building(b, id, 127);
    if (n == 1) {
      _person(b, id, -.72, .62, s: .55);
      _person(b, id, .72, .62, s: .55, c: _pink);
    }
    if (n == 2) {
      b.box(-.53, .72, .08, 1.06, .05, .37, _wood, id: id);
      b.box(-.45, .78, .12, .90, .02, .22, _gold, id: id);
    }
    if (n == 3) _cross(b, id, 0, .68, 1.70, .46, _gold);
    return;
  }
  b.box(-1.26, -.77, .08, 2.52, .14, 1.62, _wall, id: id);
  b.box(-.73, -.60, .96, 1.46, .05, .51, _green, id: id);
  if (n == 4) {
    final p = MeshBuilder();
    _childToys(p, id);
    _place(b, p, id, 0, .30, .08, s: .86);
    _person(b, id, -.86, -.20, s: .65);
    return;
  }
  final rows = n == 5
      ? 2
      : n == 6
      ? 3
      : 2;
  for (var i = 0; i < rows; i++) {
    final x = (i - (rows - 1) * .5) * .68;
    _travelSeat(b, id, x, .29, .08, s: n == 5 ? .57 : .71);
    b.box(x - .27, .55, .61, .54, .30, .05, _wood, id: id);
    _person(
      b,
      id,
      x,
      .09,
      s: n == 8 ? .77 : .60,
      c: [_navy, _green, _pink][i % 3],
    );
  }
  if (n == 7) _officePage(b, id, 0, -.38, .14, w: .76, d: .66);
  if (n == 8) _person(b, id, .98, -.34, s: .95, c: _green);
  if (n == 9) {
    final p = MeshBuilder();
    _toolHandle(p, id, c: _wood, h: .74);
    _place(b, p, id, .91, .38, .08, s: .72);
    b.box(.54, -.51, .08, .65, .43, .51, _stone, id: id);
  }
}

MeshBuilder _travelStudy(String id, double t) {
  final b = MeshBuilder();
  if (id.startsWith('t083_')) {
    _tripStudy(b, id, t);
  } else {
    final n = int.parse(id.split('_').last);
    if (id.startsWith('t082_')) {
      _airportStudy(b, id, n);
    } else if (id.startsWith('t091_'))
      _musicStudy(b, id, n);
    else
      _schoolStudy(b, id, n);
  }
  return b;
}

String? travelStudyNote(String id) => travelStudyIds.contains(id)
    ? 'Illustrative vocabulary example. Airport procedures, musical instruments and educational systems vary. School type cannot be inferred from appearance alone.'
    : null;

const terrainIds = <String>{
  't088_01',
  't088_02',
  't088_03',
  't088_04',
  't088_05',
  't088_06',
  't088_07',
  't088_08',
  't088_09',
  't088_010',
  't088_011',
  't088_012',
  't088_013',
  't088_014',
  't088_015',
  't088_016',
  't088_017',
  't088_018',
  't088_019',
  't088_020',
  't088_021',
};
const energyIds = <String>{
  't095_01',
  't095_02',
  't095_03',
  't095_04',
  't095_05',
  't095_06',
  't095_07',
  't095_08',
  't095_09',
  't095_010',
  't095_011',
  't095_012',
  't095_013',
  't095_014',
  't095_015',
};
const hotelIds = <String>{
  't109_01',
  't109_02',
  't109_03',
  't109_04',
  't109_05',
  't109_06',
  't109_07',
  't109_08',
  't109_09',
  't109_010',
  't109_011',
  't109_012',
  't109_013',
  't109_014',
  't109_015',
  't109_016',
  't109_017',
  't109_018',
  't109_019',
  't109_020',
};
const factoryIds = <String>{
  't110_03',
  't110_04',
  't110_06',
  't110_07',
  't110_08',
  't110_09',
  't110_010',
  't110_011',
  't110_012',
  't110_013',
  't110_014',
  't110_015',
  't110_016',
};
const landscapeWorkIds = <String>{
  ...terrainIds,
  ...energyIds,
  ...hotelIds,
  ...factoryIds,
};
List<MeshFace> landscapeWorkFaces(String id) => landscapeWorkIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_landscapeWork(id).faces),
      )
    : const [];
const _sandLand = Color(0xffdfc18e), _waterLand = Color(0xff5496b5);
void _landTerrain(
  MeshBuilder b,
  String id,
  double Function(double, double) h,
  Color c,
) {
  for (var i = 0; i < 16; i++)
    for (var j = 0; j < 12; j++) {
      final x = -1.4 + i * .175, y = -1.0 + j / 6;
      V3 p(double x, double y) => V3(x, y, .08 + h(x, y));
      final z = h(x, y),
          shade = Color.lerp(c, _white, (z * .13).clamp(0.0, .30).toDouble())!;
      b.face(
        [p(x, y), p(x + .175, y), p(x + .175, y + 1 / 6), p(x, y + 1 / 6)],
        shade,
        id: id,
      );
    }
}

double _landHill(
  double x,
  double y,
  double xx,
  double yy,
  double w,
  double h,
) => h * math.exp(-((x - xx) * (x - xx) + (y - yy) * (y - yy)) / (w * w));
void _landWater(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double rx,
  double ry, {
  double z = .10,
}) {
  foodPrism(
    b,
    id,
    [
      for (var i = 0; i < 40; i++)
        Offset(
          x + rx * math.cos(i * math.pi / 20),
          y + ry * math.sin(i * math.pi / 20),
        ),
    ],
    z,
    .025,
    _waterLand,
  );
}

void _landRiver(
  MeshBuilder b,
  String id, {
  double width = .34,
  double z = .13,
}) {
  for (var j = 0; j < 18; j++) {
    final y = -1 + j / 9,
        q = y + 1 / 9,
        x = .44 * math.sin(y * 2.5),
        xx = .44 * math.sin(q * 2.5);
    b.face(
      [
        V3(x - width, y, z),
        V3(x + width, y, z),
        V3(xx + width, q, z),
        V3(xx - width, q, z),
      ],
      _waterLand,
      id: id,
    );
  }
}

void _landForest(MeshBuilder b, String id, bool dense) {
  for (var i = 0; i < (dense ? 18 : 10); i++) {
    final x = -1.03 + (i % 5) * .49, y = -.77 + (i ~/ 5) * .46;
    _tree(b, id, x, y, s: dense ? .48 + (i % 3) * .09 : .57);
  }
}

void _terrainModel(MeshBuilder b, String id, int n) {
  _ground(b, id, w: 2.8, d: 2.0, c: n == 4 || n == 5 ? _sandLand : _green);
  switch (n) {
    case 1:
      _landForest(b, id, true);
      _landRiver(b, id, width: .12);
      break;
    case 2:
      _landTerrain(b, id, (x, y) => y < -.1 ? .68 : 0, _stone);
      b.box(-.31, -.84, .78, .62, .77, .035, _waterLand, id: id);
      b.face(
        [
          const V3(-.31, -.10, .80),
          const V3(.31, -.10, .80),
          const V3(.31, .02, .13),
          const V3(-.31, .02, .13),
        ],
        _waterLand,
        id: id,
      );
      _landWater(b, id, 0, .49, .66, .44);
      break;
    case 3:
      _landRiver(b, id);
      break;
    case 4:
      _landTerrain(
        b,
        id,
        (x, y) => .13 + .08 * math.sin(x * 3 + y * 4),
        _sandLand,
      );
      for (final x in [-.91, .91]) {
        _rod(b, id, V3(x, 0, .18), V3(x, 0, .52), .036, _green);
        _rod(b, id, V3(x, 0, .35), V3(x + .14, 0, .43), .028, _green);
      }
      break;
    case 5:
      _landTerrain(b, id, (x, y) => _landHill(x, y, 0, 0, .75, .84), _sandLand);
      break;
    case 6:
      b.box(-1.4, -1, .08, 2.8, 2, .04, _waterLand, id: id);
      for (var i = 0; i < 7; i++) {
        _studyLine(
          b,
          id,
          -1.17,
          -.80 + i * .25,
          1.15,
          -.66 + i * .25,
          c: _glass,
          r: .018,
          z: .14,
        );
      }
      break;
    case 7:
    case 8:
    case 9:
    case 10:
    case 12:
      b.box(-1.4, -1, .08, 2.8, 2, .04, _waterLand, id: id);
      if (n == 7) {
        foodPrism(
          b,
          id,
          const [
            Offset(-1.4, -1),
            Offset(.90, -1),
            Offset(.57, -.40),
            Offset(.37, .73),
            Offset(-.18, .92),
            Offset(-.60, -.30),
            Offset(-1.4, -.46),
          ],
          .12,
          .10,
          _green,
        );
      }
      if (n == 8) {
        foodPrism(
          b,
          id,
          const [
            Offset(-.82, -.43),
            Offset(-.30, -.71),
            Offset(.64, -.55),
            Offset(.87, .16),
            Offset(.23, .70),
            Offset(-.64, .48),
          ],
          .12,
          .09,
          _sandLand,
        );
        _tree(b, id, 0, 0, s: .72);
      }
      if (n == 9) {
        foodPrism(
          b,
          id,
          const [
            Offset(-1.4, -1),
            Offset(1.4, -1),
            Offset(1.4, .70),
            Offset(.91, .50),
            Offset(.55, -.33),
            Offset(-.43, -.39),
            Offset(-.89, .48),
            Offset(-1.4, .72),
          ],
          .12,
          .10,
          _green,
        );
      }
      if (n == 10 || n == 12) {
        foodPrism(
          b,
          id,
          const [
            Offset(-1.4, -1),
            Offset(1.4, -1),
            Offset(1.4, .14),
            Offset(-1.4, -.08),
          ],
          .12,
          .06,
          n == 10 ? _sandLand : _stone,
        );
        if (n == 10) {
          _tree(b, id, -1.0, -.61, s: .55);
        } else
          for (var i = 0; i < 6; i++) {
            {
              _oval(b, id, -1.2 + i * .45, -.12, .22, .14, .10, .09, _stone);
            }
          }
      }
      break;
    case 11:
      _landForest(b, id, false);
      break;
    case 13:
      _landWater(b, id, 0, 0, 1.06, .70);
      for (final x in [-1.14, 1.14]) {
        _tree(b, id, x, -.43, s: .52);
      }
      break;
    case 14:
    case 15:
    case 16:
    case 17:
    case 18:
    case 19:
    case 20:
      double h(double x, double y) {
        if (n == 14) return _landHill(x, y, 0, 0, .52, 1.75);
        if (n == 15) {
          return _landHill(x, y, -.85, 0, .45, 1.30) +
              _landHill(x, y, 0, .18, .48, 1.62) +
              _landHill(x, y, .84, -.19, .43, 1.13);
        }
        if (n == 16) {
          return _landHill(x, y, -.70, 0, .63, .53) +
              _landHill(x, y, .65, .13, .61, .66);
        }
        if (n == 17) return .82 * (1 - math.exp(-x * x * 15));
        if (n == 18) return .70 * (1 - math.exp(-x * x * 2));
        if (n == 19) return .05 + .02 * math.cos(x * 2);
        return .11 + .10 * math.cos(x * 2) * math.sin(y * 3);
      }
      _landTerrain(b, id, h, n == 14 || n == 15 || n == 17 ? _stone : _green);
      if (n == 14 || n == 15)
        for (final x in n == 14 ? [0.0] : [-.85, 0.0, .84]) {
          _oval(b, id, x, 0, .08 + h(x, 0), .17, .15, .065, _white);
        }
      if (n == 17 || n == 18) _landRiver(b, id, width: n == 17 ? .09 : .20);
      if (n == 20)
        for (var i = 0; i < 15; i++) {
          final x = -1.15 + (i % 5) * .54, y = -.65 + (i ~/ 5) * .55;
          _flower(b, id, x, y, .10 + h(x, y), i.isEven ? _gold : _pink);
        }
      break;
    case 21:
      _landWater(b, id, 0, 0, .57, .38);
      for (var i = 0; i < 7; i++) {
        final a = i * 2.4;
        _rod(
          b,
          id,
          V3(.65 * math.cos(a), .46 * math.sin(a), .11),
          V3(.65 * math.cos(a), .46 * math.sin(a), .36),
          .015,
          _green,
        );
      }
      break;
  }
}

void _energySolar(MeshBuilder b, String id) {
  for (final x in [-.69, .69]) {
    _rod(b, id, V3(x, 0, .08), V3(x, 0, .57), .045, _stone);
    b.face(
      [
        V3(x - .54, -.35, .46),
        V3(x + .54, -.35, .46),
        V3(x + .54, .35, .85),
        V3(x - .54, .35, .85),
      ],
      _navy,
      id: id,
    );
    for (var i = 0; i < 6; i++) {
      _rod(
        b,
        id,
        V3(x - .52 + i * .21, -.35, .47),
        V3(x - .52 + i * .21, .35, .86),
        .012,
        _glass,
      );
    }
    for (var i = 0; i < 4; i++) {
      _rod(
        b,
        id,
        V3(x - .54, -.35 + i * .23, .47 + i * .13),
        V3(x + .54, -.35 + i * .23, .47 + i * .13),
        .012,
        _glass,
      );
    }
  }
}

void _energyTank(MeshBuilder b, String id, Color c) {
  _rod(b, id, const V3(-.65, 0, .61), const V3(.65, 0, .61), .41, c);
  for (final x in [-.48, .48]) {
    b.box(x - .12, -.29, .08, .24, .58, .20, _stone, id: id);
  }
  b.cylinder(0, 0, 1.01, .14, .10, _stone, id: id, sides: 20);
}

void _energyModel(MeshBuilder b, String id, int n) {
  _ground(b, id, w: 2.8, d: 2.0, c: _stone);
  switch (n) {
    case 1:
      _energySolar(b, id);
      break;
    case 2:
      _rod(b, id, const V3(0, 0, .08), const V3(0, 0, 1.60), .065, _white);
      _oval(b, id, 0, .07, 1.60, .12, .10, .12, _stone);
      for (var i = 0; i < 3; i++) {
        final a = i * math.pi * 2 / 3;
        _rod(
          b,
          id,
          const V3(0, .10, 1.60),
          V3(.75 * math.cos(a), .10, 1.60 + .75 * math.sin(a)),
          .045,
          _white,
        );
      }
      break;
    case 3:
      _energyTank(b, id, _white);
      b.box(-.27, .42, .48, .54, .02, .22, _gold, id: id);
      break;
    case 4:
      for (var i = 0; i < 18; i++) {
        final x = -.95 + (i % 6) * .37, y = -.53 + (i ~/ 6) * .43;
        _oval(b, id, x, y, .26 + (i % 3) * .06, .23, .20, .20, _ink);
      }
      break;
    case 5:
      b.box(-1.2, -.38, .08, 2.40, .76, .84, _stone, id: id);
      b.box(-1.4, -1, .08, 2.8, .62, .50, _waterLand, id: id);
      for (var i = 0; i < 4; i++) {
        b.box(-.92 + i * .58, .383, .16, .30, .38, .04, _waterLand, id: id);
      }
      b.box(-1.4, .38, .08, 2.8, .62, .08, _waterLand, id: id);
      break;
    case 6:
      for (final x in [-.57, .57]) {
        b.cylinder(x, 0, .08, .39, .93, _ink, id: id, sides: 28);
        for (final z in [.21, .76]) {
          b.cylinder(x, 0, z, .42, .07, _stone, id: id, sides: 28);
        }
      }
      break;
    case 7:
      _landTerrain(b, id, (x, y) => _landHill(x, y, 0, 0, .79, .52), _wood);
      for (var i = 0; i < 5; i++) {
        _rod(
          b,
          id,
          V3(-.32 + i * .16, 0, .58),
          V3(-.32 + i * .16, .08, 1.25),
          .045,
          _white,
        );
      }
      break;
    case 8:
      for (final x in [-.59, .59]) {
        b.cylinder(
          x,
          0,
          .08,
          .42,
          .48,
          _stone,
          id: id,
          sides: 28,
          topRadius: .28,
        );
        b.cylinder(
          x,
          0,
          .56,
          .28,
          .57,
          _stone,
          id: id,
          sides: 28,
          topRadius: .40,
        );
        for (var j = 0; j < 3; j++) {
          _oval(
            b,
            id,
            x + .08 * math.sin(j),
            0,
            1.20 + j * .14,
            .16,
            .16,
            .10,
            _white,
          );
        }
      }
      break;
    case 9:
      for (final x in [-.55, .55]) {
        b.cylinder(x, 0, .08, .36, .84, _gold, id: id, sides: 28);
        b.box(x - .20, .36, .40, .40, .02, .26, _ink, id: id);
        _cross(b, id, x, .39, .53, .40, _white);
      }
      break;
    case 10:
      for (var i = 0; i < 3; i++) {
        b.box(-1.15 + i * .78, -.45, .08, .64, .90, .65, _stone, id: id);
        b.cylinder(-.87 + i * .78, 0, .73, .12, .55, _ink, id: id, sides: 20);
        for (var j = 0; j < 4; j++) {
          _oval(
            b,
            id,
            -.87 + i * .78 + .08 * j,
            0,
            1.35 + j * .11,
            .21,
            .20,
            .15,
            _stone,
          );
        }
      }
      break;
    case 11:
      for (var i = 0; i < 4; i++) {
        _oval(b, id, -.65 + i * .42, 0, 1.30, .30, .24, .15, _stone);
      }
      for (var i = 0; i < 12; i++) {
        _rod(
          b,
          id,
          V3(-1.0 + i * .18, -.10, 1.14),
          V3(-1.08 + i * .18, .03, .54),
          .017,
          _gold,
        );
      }
      _tree(b, id, 0, 0, s: .45);
      break;
    case 12:
    case 15:
      b.box(-1.4, -1, .08, 2.8, 2, .07, _waterLand, id: id);
      if (n == 15) {
        _landWater(b, id, 0, 0, .75, .47, z: .16);
        _oval(b, id, 0, 0, .20, .77, .43, .032, _ink);
      } else
        for (var i = 0; i < 9; i++) {
          {
            b.box(
              -1.0 + (i % 3) * .77,
              -.64 + (i ~/ 3) * .60,
              .16,
              .18,
              .24,
              .10,
              [_wood, _white, _green][i % 3],
              id: id,
            );
          }
        }
      break;
    case 13:
      for (var i = 0; i < 3; i++) {
        final a = i * math.pi * 2 / 3;
        foodPrism(
          b,
          id,
          [
            Offset(.14 * math.cos(a), .14 * math.sin(a)),
            Offset(.70 * math.cos(a - .36), .70 * math.sin(a - .36)),
            Offset(.70 * math.cos(a + .36), .70 * math.sin(a + .36)),
          ],
          .09,
          .05,
          _ink,
        );
      }
      b.cylinder(0, 0, .09, .11, .06, _ink, id: id, sides: 24);
      break;
    case 14:
      _officeBottle(b, id, _gold, type: 1);
      _leafShape(
        b,
        id,
        const V3(.61, -.43, .10),
        const V3(.61, .43, .10),
        .24,
        _green,
      );
      _cross(b, id, .72, .04, .48, .62, _red);
      break;
  }
}

void _hotelBed(MeshBuilder b, String id, {double x = 0, double y = 0}) {
  b.box(x - .68, y - .42, .13, 1.36, .84, .30, _wood, id: id);
  b.box(x - .68, y - .42, .43, 1.36, .84, .18, _white, id: id);
  b.box(x - .68, y - .42, .61, .19, .84, .09, _white, id: id);
  b.box(x - .15, y - .42, .61, .83, .84, .07, _navy, id: id);
  b.box(x - .72, y - .44, .13, .08, .88, .87, _wood, id: id);
}

void _hotelCart(MeshBuilder b, String id, bool house) {
  b.box(-.67, -.36, .20, 1.34, .72, .09, _stone, id: id);
  for (final x in [-.54, .54])
    for (final y in [-.31, .31]) {
      {
        _vWheel(b, id, x, y, .12, .11);
      }
    }
  for (final x in [-.62, .62]) {
    _rod(b, id, V3(x, -.30, .29), V3(x, -.30, 1.27), .035, _gold);
  }
  _rod(
    b,
    id,
    const V3(-.62, -.30, 1.27),
    const V3(.62, -.30, 1.27),
    .035,
    _gold,
  );
  if (house) {
    for (var i = 0; i < 3; i++) {
      b.box(-.56, -.27, .37 + i * .26, 1.12, .54, .045, _stone, id: id);
      for (var j = 0; j < 3; j++) {
        b.box(
          -.52 + j * .34,
          -.23,
          .42 + i * .26,
          .30,
          .46,
          .09,
          _white,
          id: id,
        );
      }
    }
  } else {
    _travelBag(b, id, -.29, 0, .29, s: .75);
    _travelBag(b, id, .34, 0, .29, s: .62, c: _red);
  }
}

void _hotelPool(MeshBuilder b, String id, bool service) {
  _ground(b, id, w: 3.0, d: 2.0);
  b.box(-1.04, -.69, .08, 2.08, 1.38, .07, _waterLand, id: id);
  for (final x in [-1.09, 1.04]) {
    b.box(x, -.72, .08, .05, 1.44, .10, _white, id: id);
  }
  for (final y in [-.72, .69]) {
    b.box(-1.09, y, .08, 2.18, .05, .10, _white, id: id);
  }
  for (final x in [-.92, -.67]) {
    _rod(b, id, V3(x, .74, .13), V3(x, .74, .61), .027, _silverCity);
  }
  if (service) {
    _person(b, id, 1.22, .37, s: .65);
    _rod(
      b,
      id,
      const V3(1.2, .30, .59),
      const V3(.05, -.25, .17),
      .023,
      _stone,
    );
  }
}

void _hotelModel(MeshBuilder b, String id, int n) {
  switch (n) {
    case 1:
      _ground(b, id);
      final p = MeshBuilder();
      _vBody(p, id, c: _navy);
      _place(b, p, id, .35, .29, .08, s: .90);
      _person(b, id, -.90, .22, s: .85);
      break;
    case 2:
      _ground(b, id);
      _door(b, id, 0, y: 0, h: 1.55, w: .78);
      _person(b, id, .84, .06, s: 1.05, c: _ink);
      break;
    case 3:
      _ground(b, id);
      _bench(b, id, -.62, -.42, s: 1.4);
      _bench(b, id, .66, -.42, s: 1.4);
      b.cylinder(0, .40, .08, .32, .36, _wood, id: id, sides: 24);
      _tree(b, id, -1.13, .70, s: .72);
      break;
    case 4:
    case 5:
      _hotelCart(b, id, false);
      _person(b, id, -.91, 0, s: .82, c: n == 4 ? _ink : _red);
      if (n == 4) _paper(b, id, -.78, .16, .82, w: .27, h: .34, lines: 3);
      break;
    case 6:
      _hotelCart(b, id, false);
      break;
    case 7:
      _shop(b, id, 'cards', _pink);
      break;
    case 8:
    case 9:
      _travelCounter(b, id);
      if (n == 9) _person(b, id, 0, -.55, s: .83, c: _navy);
      break;
    case 10:
      _ground(b, id);
      _hotelBed(b, id, x: -.35, y: -.27);
      _officeChair(b, id);
      b.box(.83, -.71, .08, .52, .58, .88, _wood, id: id);
      break;
    case 11:
      _person(b, id, 0, 0, s: 1.30, c: _pink);
      _travelBag(b, id, .74, .16, .08, s: .83);
      break;
    case 12:
      _ground(b, id);
      b.box(-.70, -.43, .36, 1.40, .86, .08, _stone, id: id);
      for (final x in [-.55, .55]) {
        _rod(b, id, V3(x, 0, .08), V3(x, 0, .36), .045, _stone);
      }
      b.vessel(
        0,
        0,
        .44,
        .40,
        .07,
        _white,
        _white,
        id: id,
        wall: .035,
        sides: 32,
      );
      _oval(b, id, 0, 0, .64, .34, .34, .19, _silverCity);
      _cup(b, id, .52, .23, .44);
      break;
    case 13:
      _ground(b, id, w: 2.0, d: 2.8);
      for (final x in [-1.0, .91]) {
        b.box(x, -1.4, .08, .09, 2.8, 1.48, _wall, id: id);
        for (var j = 0; j < 3; j++) {
          b.box(
            x + (x < 0 ? .09 : -.025),
            -1.20 + j * .88,
            .08,
            .025,
            .46,
            1.12,
            _wood,
            id: id,
          );
        }
      }
      break;
    case 14:
      _hotelCart(b, id, true);
      break;
    case 15:
      _hotelCart(b, id, true);
      _person(b, id, -.90, .05, s: .85, c: _green);
      break;
    case 16:
    case 17:
      _hotelPool(b, id, n == 17);
      break;
    case 18:
      b.box(-.53, -.38, .05, 1.06, .76, 1.52, _stone, id: id);
      b.box(-.43, .385, .53, .86, .03, .49, _ink, id: id);
      for (var i = 0; i < 5; i++) {
        b.box(-.32 + i * .14, .42, .59, .12, .12, .12, _white, id: id);
      }
      break;
    case 19:
    case 20:
      _ground(b, id, w: 3.0, d: 2.0);
      if (n == 19) {
        b.box(-.83, -.40, .55, 1.66, .80, .10, _wood, id: id);
        for (final x in [-.70, 0.0, .70])
          for (final y in [-.68, .68]) {
            {
              _travelSeat(b, id, x, y, .08, s: .55);
            }
          }
      } else
        for (final x in [-.79, .79]) {
          b.cylinder(x, 0, .08, .08, .49, _stone, id: id, sides: 20);
          b.cylinder(x, 0, .57, .49, .08, _white, id: id, sides: 32);
          for (final y in [-.68, .68]) {
            _travelSeat(b, id, x, y, .08, s: .53);
          }
        }
      break;
  }
}

void _factoryBelt(MeshBuilder b, String id, {bool parcels = false}) {
  b.box(-1.20, -.34, .42, 2.40, .68, .13, _ink, id: id);
  for (final x in [-1.04, 0.0, 1.04])
    for (final y in [-.27, .27]) {
      {
        _rod(b, id, V3(x, y, .08), V3(x, y, .42), .034, _stone);
      }
    }
  for (var i = 0; i < 15; i++) {
    _rod(
      b,
      id,
      V3(-1.13 + i * .16, -.32, .56),
      V3(-1.13 + i * .16, .32, .56),
      .025,
      _stone,
    );
  }
  for (var i = 0; i < 3; i++) {
    final x = -.76 + i * .76;
    if (parcels) {
      b.box(x - .21, -.18, .60, .42, .36, .36, _wood, id: id);
    } else {
      b.cylinder(x, 0, .60, .19, .15, _silverCity, id: id, sides: 20);
    }
  }
}

void _factoryModel(MeshBuilder b, String id, int n) {
  switch (n) {
    case 3:
      _desk(b, id);
      _person(b, id, 0, -.40, s: .85);
      _computer(b, id, -.40, 0, .88, s: .58);
      _officePage(b, id, .50, .16, .88, w: .51, d: .50);
      break;
    case 4:
      b.box(-.42, -.22, .05, .84, .44, 1.18, _stone, id: id);
      _rod(b, id, const V3(0, .22, .86), const V3(0, .25, .86), .24, _white);
      _rod(b, id, const V3(0, .26, .86), const V3(.12, .26, .96), .021, _ink);
      b.box(-.27, .224, .28, .54, .025, .12, _ink, id: id);
      break;
    case 6:
      _person(b, id, -.50, 0, s: 1.10, c: _navy);
      _factoryBelt(b, id);
      break;
    case 7:
      for (var i = 0; i < 4; i++) {
        b.vessel(
          -.55 + (i % 2) * 1.1,
          -.34 + (i ~/ 2) * .68,
          .08,
          .27,
          .14,
          _silverCity,
          _ink,
          id: id,
          wall: .12,
          sides: 20,
        );
      }
      break;
    case 8:
      _factoryBelt(b, id);
      for (final x in [-.80, .80]) {
        _person(b, id, x, -.62, s: .77);
      }
      break;
    case 9:
      _ground(b, id);
      _shelf(b, id, w: 2.4);
      for (var j = 0; j < 3; j++)
        for (var i = 0; i < 4; i++) {
          {
            b.box(
              -.98 + i * .49,
              .20,
              .23 + j * .40,
              .39,
              .28,
              .28,
              _wood,
              id: id,
            );
          }
        }
      break;
    case 10:
      _shelf(b, id);
      for (var i = 0; i < 4; i++) {
        b.box(-.75 + i * .40, .20, .23, .32, .28, .27, _wood, id: id);
      }
      _person(b, id, .70, .62, s: .80);
      break;
    case 11:
      for (final x in [-.31, .31]) {
        _rod(b, id, V3(x, 0, .19), V3(x, -.17, 1.34), .035, _silverCity);
      }
      _rod(
        b,
        id,
        const V3(-.31, -.17, 1.34),
        const V3(.31, -.17, 1.34),
        .035,
        _stone,
      );
      b.box(-.35, 0, .18, .70, .48, .07, _stone, id: id);
      for (final x in [-.40, .40]) {
        _vWheel(b, id, x, 0, .17, .17);
      }
      break;
    case 12:
      _factoryBelt(b, id, parcels: true);
      break;
    case 13:
      _factoryBelt(b, id, parcels: true);
      _person(b, id, 0, -.65, s: .85, c: _green);
      break;
    case 14:
      b.box(-.68, -.34, .18, 1.36, .68, .40, _gold, id: id);
      for (final x in [-.43, .43])
        for (final y in [-.37, .37]) {
          {
            _vWheel(b, id, x, y, .19, .19);
          }
        }
      for (final y in [-.30, .30]) {
        _rod(b, id, V3(.47, y, .25), V3(.47, y, 1.54), .045, _ink);
      }
      for (final y in [-.20, .20]) {
        b.box(.48, y - .055, .32, .84, .11, .06, _stone, id: id);
      }
      _travelSeat(b, id, -.24, 0, .58, s: .50);
      break;
    case 15:
      _desk(b, id);
      _person(b, id, 0, -.40, s: .82);
      _parcel(b, id);
      _paper(b, id, .70, .30, .88, w: .34, h: .39, lines: 3);
      break;
    case 16:
      _ground(b, id);
      b.box(-1.30, -.89, .08, 2.6, .80, 1.45, _wall, id: id);
      b.box(-.64, -.085, .30, 1.28, .03, .91, _ink, id: id);
      b.box(-1.26, -.08, .08, 2.52, .55, .23, _stone, id: id);
      final p = MeshBuilder();
      _vTruck(p, id, 3);
      _place(b, p, id, .32, .66, .08, s: .52);
      break;
  }
}

MeshBuilder _landscapeWork(String id) {
  final b = MeshBuilder(), n = int.parse(id.split('_').last);
  if (id.startsWith('t088_')) {
    _terrainModel(b, id, n);
  } else if (id.startsWith('t095_'))
    _energyModel(b, id, n);
  else if (id.startsWith('t109_'))
    _hotelModel(b, id, n);
  else
    _factoryModel(b, id, n);
  return b;
}

String? landscapeWorkStudyNote(String id) => landscapeWorkIds.contains(id)
    ? 'Original illustrative study scene. Geographic and workplace examples are simplified; energy and environmental examples are not operating or safety instructions.'
    : null;

const farmIds = <String>{
  't112_01',
  't112_02',
  't112_03',
  't112_04',
  't112_05',
  't112_08',
  't112_09',
  't112_010',
  't112_011',
  't112_012',
  't112_015',
  't112_016',
  't112_017',
  't112_018',
  't112_019',
  't112_0A',
  't112_0B',
  't112_0C',
  't112_0D',
};
const constructionIds = <String>{
  't113_01',
  't113_02',
  't113_03',
  't113_04',
  't113_05',
  't113_06',
  't113_07',
  't113_08',
  't113_010',
  't113_011',
  't113_012',
  't113_013',
  't113_014',
  't113_015',
  't113_016',
  't113_017',
  't113_019',
  't113_020',
  't113_021',
  't113_022',
};
const fieldWorkIds = <String>{...farmIds, ...constructionIds};
const fieldWorkActionIds = <String>{'t112_0A', 't112_0B', 't112_0C', 't112_0D'};
bool hasFieldWorkAction(String id) => fieldWorkActionIds.contains(id);
List<MeshFace> fieldWorkFaces(String id) => fieldWorkIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_fieldWork(id, .35).faces),
      )
    : const [];
List<MeshFace> fieldWorkActionFaces(String id, double t) =>
    hasFieldWorkAction(id)
    ? List.unmodifiable(
        _fieldWork(id, t.isFinite ? t.clamp(0.0, 1.0).toDouble() : 0.0).faces,
      )
    : const [];
void _farmCrop(
  MeshBuilder b,
  String id,
  int n,
  double x,
  double y, {
  double s = 1,
}) {
  final h = (n == 4 ? 1.13 : .72) * s;
  _rod(b, id, V3(x, y, .08), V3(x, y, .08 + h), .021 * s, _green);
  for (var i = 0; i < 4; i++) {
    final q = i.isEven ? -1.0 : 1.0, z = .17 + i * .14 * s;
    _leafShape(
      b,
      id,
      V3(x, y, z),
      V3(x + q * .23 * s, y + .10 * s, z + .24 * s),
      .065 * s,
      _green,
    );
  }
  if (n == 1 || n == 2) {
    for (var i = 0; i < 8; i++) {
      final q = i.isEven ? -1.0 : 1.0, z = .08 + h - .25 * s + i * .04 * s;
      _oval(
        b,
        id,
        x + q * .05 * s,
        y,
        z,
        .04 * s,
        .032 * s,
        .065 * s,
        n == 1 ? _wall : _gold,
      );
    }
  } else if (n == 3) {
    for (var i = 0; i < 3; i++) {
      _oval(
        b,
        id,
        x + .08 * s,
        y,
        .36 + i * .13 * s,
        .08 * s,
        .045 * s,
        .095 * s,
        _green,
      );
    }
  } else if (n == 4) {
    _oval(b, id, x + .07 * s, y, .70 * s, .10 * s, .095 * s, .25 * s, _gold);
    for (var j = 0; j < 6; j++) {
      _oval(
        b,
        id,
        x + .08 * s,
        y + .09 * s,
        .53 * s + j * .06 * s,
        .038 * s,
        .028 * s,
        .038 * s,
        _gold,
      );
    }
  } else
    for (var i = 0; i < 5; i++) {
      {
        _oval(
          b,
          id,
          x + .13 * s * math.cos(i * 2.4),
          y + .13 * s * math.sin(i * 2.4),
          .08 + h - i * .035 * s,
          .075 * s,
          .07 * s,
          .05 * s,
          _purple,
        );
      }
    }
}

void _farmRows(MeshBuilder b, String id, int n) {
  _ground(b, id, w: 2.7, d: 2.0, c: _wood);
  for (var i = 0; i < 3; i++)
    for (var j = 0; j < 3; j++) {
      {
        _farmCrop(b, id, n, -.81 + i * .81, -.59 + j * .59, s: .77);
      }
    }
}

void _farmTractor(MeshBuilder b, String id, {bool plow = false}) {
  b.box(-.60, -.31, .27, 1.20, .62, .30, _green, id: id);
  b.box(.08, -.31, .57, .58, .62, .37, _green, id: id);
  for (final y in [-.37, .37]) {
    _vWheel(b, id, -.37, y, .35, .33);
    _vWheel(b, id, .52, y, .20, .19);
  }
  _travelSeat(b, id, -.30, 0, .54, s: .48);
  _rod(b, id, const V3(.14, 0, .61), const V3(.14, 0, 1.09), .035, _ink);
  b.box(.67, -.28, .62, .035, .56, .20, _stone, id: id);
  if (plow) {
    _rod(b, id, const V3(-.60, 0, .35), const V3(-1.02, 0, .26), .045, _stone);
    for (final y in [-.27, 0.0, .27]) {
      _rod(b, id, V3(-.95, y, .35), V3(-1.28, y, .09), .04, _stone);
      _oval(b, id, -1.29, y, .12, .13, .075, .05, _silverCity);
    }
  }
}

void _farmFence(MeshBuilder b, String id, bool enclosure) {
  for (var i = 0; i < 5; i++) {
    final x = -1.05 + i * .52;
    b.box(x - .04, -.045, .08, .08, .09, .62, _wood, id: id);
  }
  for (final z in [.25, .53]) {
    b.box(-1.08, -.035, z, 2.16, .07, .075, _wood, id: id);
  }
  if (enclosure) {
    for (final x in [-1.05, 1.03]) {
      for (var j = 1; j < 4; j++) {
        b.box(x - .035, .50 * j - .04, .08, .07, .08, .62, _wood, id: id);
      }
      for (final z in [.25, .53]) {
        b.box(x - .035, 0, z, .07, 1.50, .075, _wood, id: id);
      }
    }
  }
}

void _farmCow(MeshBuilder b, String id) {
  _oval(b, id, 0, 0, .72, .54, .24, .32, _white);
  _oval(b, id, .45, 0, .88, .20, .19, .21, _white);
  _oval(b, id, .63, .04, .79, .14, .17, .10, _pink);
  for (final x in [-.33, .28])
    for (final y in [-.17, .17]) {
      {
        _rod(b, id, V3(x, y, .60), V3(x, y, .09), .07, _white);
      }
    }
  for (final x in [-.23, .18]) {
    _oval(b, id, x, .23, .75, .17, .018, .14, _ink);
  }
  for (final q in [-1.0, 1.0]) {
    _rod(b, id, V3(.45, q * .13, 1.00), V3(.48, q * .25, 1.13), .035, _wood);
  }
  _rod(b, id, const V3(-.51, 0, .83), const V3(-.75, 0, .39), .025, _ink);
}

void _farmModel(MeshBuilder b, String id, double t) {
  final suffix = id.split('_').last;
  if (fieldWorkActionIds.contains(id)) {
    _ground(b, id, w: 2.8, d: 2.0, c: _wood);
    if (suffix == '0A' || suffix == '0B') {
      for (var i = 0; i < 4; i++) {
        _farmCrop(b, id, 2, -.94 + i * .50, -.31, s: .83);
      }
      _person(b, id, -.72 + 1.24 * t, .47, s: .78, c: _navy);
      if (suffix == '0A') {
        _oval(
          b,
          id,
          -.72 + 1.24 * t,
          .23,
          .16 + .32 * (1 - t),
          .045,
          .04,
          .035,
          _gold,
        );
      } else {
        for (var i = 0; i < 4; i++) {
          _rod(
            b,
            id,
            V3(.82 + i * .055, .52, .10),
            V3(.62 + i * .055, .52, .60 - .25 * t),
            .019,
            _gold,
          );
        }
      }
    } else {
      _farmCow(b, id);
      _person(b, id, .91, .40, s: .65);
      if (suffix == '0C') {
        b.vessel(
          .45,
          .47,
          .08,
          .19,
          .27,
          _silverCity,
          _white,
          id: id,
          wall: .03,
          sides: 24,
        );
        _oval(b, id, .45, .47, .12 + .14 * t, .15, .15, .03, _white);
      } else {
        b.box(.67, -.45, .08, .54, .39, .24, _wood, id: id);
        for (var i = 0; i < 5; i++) {
          _rod(
            b,
            id,
            V3(.73 + i * .06, -.37, .34),
            V3(.56 + .37 * t, -.15, .45),
            .015,
            _gold,
          );
        }
      }
    }
    return;
  }
  final n = int.parse(suffix);
  if (n <= 5) {
    _farmRows(b, id, n);
    return;
  }
  switch (n) {
    case 8:
    case 15:
      _farmRows(b, id, n == 8 ? 2 : 4);
      _person(b, id, .93, .66, s: .82, c: n == 8 ? _navy : _wood);
      break;
    case 9:
    case 10:
      _farmTractor(b, id, plow: n == 10);
      break;
    case 11:
      _ground(b, id);
      b.box(-.86, -.55, .08, 1.72, 1.10, 1.12, _red, id: id);
      _roof(b, id, 1.90, 1.28, 1.20, _stone);
      b.box(-.32, .555, .08, .64, .04, .86, _wood, id: id);
      _rod(
        b,
        id,
        const V3(-.30, .60, .14),
        const V3(.30, .60, .90),
        .026,
        _white,
      );
      _rod(
        b,
        id,
        const V3(.30, .60, .14),
        const V3(-.30, .60, .90),
        .026,
        _white,
      );
      break;
    case 12:
      _ground(b, id, c: _wood);
      for (var i = 0; i < 3; i++)
        for (var j = 0; j < 3; j++) {
          final x = -.91 + i * .86, y = -.62 + j * .57;
          for (var k = 0; k < 5; k++) {
            final a = k * 2.4;
            _leafShape(
              b,
              id,
              V3(x, y, .11),
              V3(x + .20 * math.cos(a), y + .20 * math.sin(a), .27),
              .08,
              _green,
            );
          }
        }
      break;
    case 16:
      _ground(b, id);
      for (var i = 0; i < 6; i++) {
        final x = -.91 + (i % 3) * .91, y = -.51 + (i ~/ 3) * 1.02;
        _tree(b, id, x, y, s: .58);
        for (var j = 0; j < 3; j++) {
          _oval(
            b,
            id,
            x + .14 * math.cos(j * 2.1),
            y + .14 * math.sin(j * 2.1),
            .63,
            .052,
            .052,
            .052,
            _red,
          );
        }
      }
      break;
    case 17:
      _ground(b, id);
      _farmFence(b, id, true);
      break;
    case 18:
      for (var i = 0; i < 2; i++) {
        final x = -.52 + i * 1.04;
        b.box(x - .42, -.36, .08, .84, .72, .66, _gold, id: id);
        for (var j = 0; j < 15; j++) {
          _rod(
            b,
            id,
            V3(x - .37 + j * .05, -.37, .11),
            V3(x - .37 + j * .05, -.37, .72),
            .012,
            _wood,
          );
        }
        for (final xx in [-.22, .22]) {
          _rod(
            b,
            id,
            V3(x + xx, -.38, .12),
            V3(x + xx, -.38, .73),
            .025,
            _wood,
          );
        }
      }
      break;
    case 19:
      _farmFence(b, id, false);
      break;
  }
}

void _constructionLadder(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double h,
) {
  for (final q in [-1.0, 1.0]) {
    _rod(
      b,
      id,
      V3(x + q * .22, y, .08),
      V3(x + q * .22, y - .25, h),
      .038,
      _stone,
    );
  }
  for (var j = 1; j < 7; j++) {
    _rod(
      b,
      id,
      V3(x - .22, y - .25 * j / 7, .08 + (h - .08) * j / 7),
      V3(x + .22, y - .25 * j / 7, .08 + (h - .08) * j / 7),
      .032,
      _silverCity,
    );
  }
}

void _constructionMachine(MeshBuilder b, String id, int n) {
  b.box(-.76, -.36, .19, 1.52, .72, .31, _gold, id: id);
  for (final y in [-.40, .40]) {
    b.box(-.77, y - .10, .08, 1.54, .20, .27, _ink, id: id);
    for (var i = 0; i < 5; i++) {
      _vWheel(b, id, -.58 + i * .29, y, .21, .12);
    }
  }
  b.box(-.50, -.29, .50, .53, .58, .60, _navy, id: id);
  b.box(-.43, .294, .66, .39, .025, .35, _glass, id: id);
  if (n == 6) {
    for (final y in [-.35, .35]) {
      _rod(b, id, V3(.40, y, .38), V3(.95, y, .23), .055, _stone);
    }
    b.box(.94, -.51, .08, .16, 1.02, .55, _stone, id: id);
  } else if (n == 8) {
    _rod(b, id, const V3(.25, 0, .52), const V3(.66, 0, 1.38), .095, _gold);
    _rod(b, id, const V3(.66, 0, 1.38), const V3(1.02, 0, .56), .076, _gold);
    b.vessel(
      1.01,
      0,
      .24,
      .28,
      .32,
      _stone,
      _ink,
      id: id,
      wall: .075,
      sides: 16,
    );
  } else {
    _rod(b, id, const V3(.15, 0, .50), const V3(.54, 0, 1.15), .075, _gold);
    _rod(b, id, const V3(.54, 0, 1.15), const V3(1.13, 0, 1.77), .068, _gold);
    b.box(.91, -.27, 1.77, .48, .54, .08, _stone, id: id);
    for (final y in [-.27, .24]) {
      _rod(b, id, V3(.91, y, 2.08), V3(1.39, y, 2.08), .030, _stone);
    }
    for (final x in [.91, 1.39])
      for (final y in [-.27, .24]) {
        {
          _rod(b, id, V3(x, y, 1.77), V3(x, y, 2.08), .025, _stone);
        }
      }
  }
}

void _constructionModel(MeshBuilder b, String id, int n) {
  switch (n) {
    case 1:
      _person(b, id, 0, 0, s: 1.35, c: _gold);
      b.vessel(
        0,
        0,
        1.72,
        .24,
        .12,
        _gold,
        _gold,
        id: id,
        wall: .05,
        sides: 24,
      );
      _oval(b, id, 0, 0, 1.82, .21, .20, .13, _gold);
      break;
    case 2:
      _constructionLadder(b, id, 0, 0, 1.80);
      break;
    case 3:
      for (final z in [.08, 1.18]) {
        b.box(-.48, -.22, z, .96, .44, .11, _stone, id: id);
      }
      b.box(-.09, -.22, .19, .18, .44, .99, _stone, id: id);
      break;
    case 4:
      for (final x in [-.68, .68])
        for (final y in [-.37, .37]) {
          {
            _rod(b, id, V3(x, y, .08), V3(x, y, 1.82), .035, _stone);
          }
        }
      for (final z in [.14, .92, 1.67]) {
        b.box(-.68, -.37, z, 1.36, .74, .065, _wood, id: id);
      }
      for (final y in [-.37, .37]) {
        _rod(b, id, V3(-.68, y, .12), V3(.68, y, 1.75), .025, _stone);
        _rod(b, id, V3(.68, y, .12), V3(-.68, y, 1.75), .025, _stone);
      }
      break;
    case 5:
    case 6:
    case 8:
      _constructionMachine(b, id, n);
      break;
    case 7:
      _ground(b, id);
      for (final x in [-.14, .14])
        for (final y in [-.14, .14]) {
          {
            _rod(b, id, V3(x, y, .08), V3(x, y, 2.02), .028, _gold);
          }
        }
      for (var j = 0; j < 8; j++) {
        _rod(
          b,
          id,
          V3(-.14, .15, .09 + j * .24),
          V3(.14, .15, .33 + j * .24),
          .023,
          _gold,
        );
      }
      _rod(b, id, const V3(-.70, 0, 2.03), const V3(1.14, 0, 2.03), .06, _gold);
      _rod(b, id, const V3(.93, 0, 2.03), const V3(.93, 0, .95), .016, _ink);
      _oval(b, id, .93, 0, .91, .085, .04, .08, _stone);
      break;
    case 10:
      b.box(-.68, -.45, .08, 1.36, .90, .52, _stone, id: id);
      for (var i = 0; i < 30; i++) {
        _oval(
          b,
          id,
          -.61 + (i % 6) * .24,
          -.37 + (i ~/ 6) * .18,
          .61,
          .034,
          .031,
          .018,
          _ink,
        );
      }
      break;
    case 11:
      for (var j = 0; j < 4; j++)
        for (var i = 0; i < 3; i++) {
          {
            b.box(
              -.77 + i * .49 + (j.isOdd ? .16 : 0),
              -.27,
              .08 + j * .22,
              .45,
              .54,
              .19,
              _red,
              id: id,
            );
          }
        }
      break;
    case 12:
      b.face(
        [const V3(-.56, 0, .10), const V3(.56, 0, .10), const V3(0, .06, 1.08)],
        _silverCity,
        id: id,
      );
      _rod(b, id, const V3(0, .08, .50), const V3(0, .28, .72), .075, _wood);
      break;
    case 13:
      for (var j = 0; j < 4; j++)
        for (var i = 0; i < 7; i++) {
          {
            _oval(
              b,
              id,
              -.61 + i * .20,
              0,
              .17 + j * .24,
              .18,
              .37,
              .14,
              _pink,
            );
          }
        }
      break;
    case 14:
      b.box(-.62, -.43, .08, 1.24, .86, .13, _wall, id: id);
      for (var i = 0; i < 40; i++) {
        _oval(
          b,
          id,
          -.57 + (i % 8) * .16,
          -.36 + (i ~/ 8) * .17,
          .22,
          .041,
          .039,
          .021,
          _stone,
        );
      }
      break;
    case 15:
      b.box(-.67, -.05, .08, 1.34, .10, 1.26, _glass, id: id);
      for (final x in [-.72, .64]) {
        b.box(x, -.09, .08, .08, .18, 1.26, _wood, id: id);
      }
      for (final z in [.08, 1.26]) {
        b.box(-.72, -.09, z, 1.44, .18, .08, _wood, id: id);
      }
      break;
    case 16:
      for (var i = 0; i < 7; i++) {
        b.box(
          -.72,
          -.43,
          .08 + i * .045,
          1.44,
          .86,
          .041,
          i.isEven ? _wood : _gold,
          id: id,
        );
      }
      break;
    case 17:
      for (var i = 0; i < 4; i++) {
        b.box(
          -.82,
          -.30 + i * .18,
          .08 + i * .14,
          1.64,
          .23,
          .12,
          _wood,
          id: id,
        );
      }
      break;
    case 19:
      for (var j = 0; j < 3; j++)
        for (var i = 0; i < 4; i++) {
          {
            b.box(
              -.69 + i * .34,
              -.35 + j * .24,
              .08 + j * .09,
              .31,
              .32,
              .065,
              _stone,
              id: id,
            );
          }
        }
      break;
    case 20:
    case 21:
    case 22:
      _toolHandle(b, id, h: 1.20, r: .075);
      if (n == 20)
        for (final q in [-1.0, 1.0]) {
          _rod(b, id, const V3(0, 0, 1.20), V3(q * .65, 0, 1.05), .070, _stone);
        }
      if (n == 21) {
        b.face(
          [
            const V3(-.13, 0, 1.12),
            const V3(.13, 0, 1.12),
            const V3(.34, 0, 1.51),
            const V3(0, 0, 1.66),
            const V3(-.34, 0, 1.51),
          ],
          _silverCity,
          id: id,
        );
      }
      if (n == 22) {
        _rod(
          b,
          id,
          const V3(-.45, 0, 1.20),
          const V3(.45, 0, 1.20),
          .19,
          _stone,
        );
      }
      break;
  }
}

MeshBuilder _fieldWork(String id, double t) {
  final b = MeshBuilder();
  if (id.startsWith('t112_')) {
    _farmModel(b, id, t);
  } else {
    _constructionModel(b, id, int.parse(id.split('_').last));
  }
  return b;
}

String? fieldWorkStudyNote(String id) => fieldWorkIds.contains(id)
    ? 'Simplified vocabulary model; agricultural and construction scenes do not teach equipment operation or procedures.'
    : null;

const parkIds = <String>{
  't116_01',
  't116_02',
  't116_03',
  't116_04',
  't116_05',
  't116_08',
  't116_09',
  't116_010',
  't116_011',
  't116_012',
  't116_0A',
  't116_0B',
  't116_0C',
};
const outdoorIds = <String>{
  't117_01',
  't117_02',
  't117_03',
  't117_04',
  't117_05',
  't117_06',
  't117_07',
  't117_08',
  't117_09',
  't117_010',
  't117_011',
  't117_012',
  't117_015',
  't117_016',
  't117_017',
  't117_020',
  't117_021',
  't117_022',
};
const beachIds = <String>{
  't118_01',
  't118_02',
  't118_03',
  't118_04',
  't118_05',
  't118_06',
  't118_07',
  't118_08',
  't118_09',
  't118_010',
  't118_011',
  't118_012',
  't118_014',
  't118_015',
  't118_016',
  't118_017',
  't118_018',
  't118_019',
  't118_020',
  't118_021',
  't118_022',
  't118_023',
  't118_024',
};
const sportEquipmentIds = <String>{
  't123_01',
  't123_02',
  't123_03',
  't123_04',
  't123_05',
  't123_06',
  't123_07',
  't123_08',
  't123_09',
  't123_010',
  't123_011',
  't123_012',
  't123_013',
  't123_014',
  't123_015',
  't123_016',
  't123_017',
  't123_018',
  't123_019',
  't123_020',
  't123_021',
  't123_022',
  't123_023',
  't123_024',
  't123_025',
  't123_026',
  't123_027',
};
const recreationIds = <String>{
  ...parkIds,
  ...outdoorIds,
  ...beachIds,
  ...sportEquipmentIds,
};
const recreationActionIds = <String>{'t116_0A', 't116_0B', 't116_0C'};
bool hasRecreationAction(String id) => recreationActionIds.contains(id);
List<MeshFace> recreationFaces(String id) => recreationIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_recreation(id, .35).faces),
      )
    : const [];
List<MeshFace> recreationActionFaces(String id, double t) =>
    hasRecreationAction(id)
    ? List.unmodifiable(
        _recreation(id, t.isFinite ? t.clamp(0.0, 1.0).toDouble() : 0.0).faces,
      )
    : const [];
void _recBike(
  MeshBuilder b,
  String id, {
  bool tri = false,
  bool mountain = false,
}) {
  final r = mountain ? .32 : .28;
  for (final x in [-.57, .57]) {
    for (final y in tri && x < 0 ? [-.25, .25] : [0.0]) {
      _vWheel(b, id, x, y, r, r);
      for (var i = 0; i < 10; i++) {
        final a = i * math.pi / 5;
        _rod(
          b,
          id,
          V3(x, y + .05, r),
          V3(x + r * .86 * math.cos(a), y + .05, r + r * .86 * math.sin(a)),
          .012,
          _silverCity,
        );
      }
    }
  }
  final points = [
    const V3(-.57, 0, .28),
    const V3(-.23, 0, .79),
    const V3(.35, 0, .71),
    const V3(.04, 0, .34),
    const V3(-.57, 0, .28),
    const V3(-.23, 0, .79),
    const V3(.04, 0, .34),
    const V3(.35, 0, .71),
    const V3(.57, 0, .28),
  ];
  for (var i = 0; i < points.length - 1; i++) {
    _rod(b, id, points[i], points[i + 1], .038, mountain ? _green : _red);
  }
  _rod(b, id, const V3(-.23, 0, .79), const V3(-.23, 0, .94), .027, _stone);
  b.box(-.38, -.095, .94, .30, .19, .055, _ink, id: id);
  _rod(b, id, const V3(.35, 0, .71), const V3(.42, 0, 1.02), .03, _stone);
  _rod(b, id, const V3(.42, -.27, 1.02), const V3(.42, .27, 1.02), .032, _ink);
  _rod(b, id, const V3(.04, -.20, .34), const V3(.04, .20, .34), .027, _stone);
}

void _recSwing(MeshBuilder b, String id, double t, {bool occupied = false}) {
  for (final x in [-.78, .78])
    for (final y in [-.53, .53]) {
      {
        _rod(b, id, V3(x, y, .08), V3(x, 0, 1.74), .045, _stone);
      }
    }
  _rod(b, id, const V3(-.83, 0, 1.74), const V3(.83, 0, 1.74), .048, _red);
  final y = occupied ? .34 * math.sin(t * math.pi * 2) : 0.0,
      z = .49 + (occupied ? .18 * math.sin(t * math.pi).abs() : 0.0);
  for (final x in [-.24, .24]) {
    _rod(b, id, V3(x, 0, 1.70), V3(x, y, z), .022, _silverCity);
  }
  b.box(-.31, y - .15, z, .62, .30, .07, _wood, id: id);
  if (occupied) _person(b, id, 0, y, z: z + .07, s: .62, c: _pink);
}

void _recTent(MeshBuilder b, String id) {
  final p = [
        const V3(-.77, -.57, .08),
        const V3(.77, -.57, .08),
        const V3(0, -.57, 1.14),
      ],
      q = p.map((v) => V3(v.x, .57, v.z)).toList();
  b.face(p, _green, id: id);
  b.face(q, _green, id: id);
  b.face([p[0], p[2], q[2], q[0]], _gold, id: id);
  b.face([p[1], p[2], q[2], q[1]], _gold, id: id);
  b.face(
    [
      const V3(-.36, -.59, .09),
      const V3(.36, -.59, .09),
      const V3(0, -.59, .69),
    ],
    _ink,
    id: id,
  );
  _rod(b, id, p[2], q[2], .018, _stone);
}

void _recFire(MeshBuilder b, String id) {
  for (var i = 0; i < 6; i++) {
    final a = i * math.pi / 3;
    _rod(
      b,
      id,
      V3(.37 * math.cos(a), .37 * math.sin(a), .15),
      V3(-.37 * math.cos(a), -.37 * math.sin(a), .15),
      .07,
      _wood,
    );
  }
  for (var i = 0; i < 5; i++) {
    final a = i * 2.4;
    _oval(
      b,
      id,
      .15 * math.cos(a),
      .15 * math.sin(a),
      .36,
      .12,
      .10,
      .25,
      _red,
    );
    _oval(
      b,
      id,
      .07 * math.cos(a),
      .07 * math.sin(a),
      .49,
      .09,
      .08,
      .21,
      _gold,
    );
  }
  for (var i = 0; i < 9; i++) {
    final a = i * math.pi * 2 / 9;
    _oval(
      b,
      id,
      .54 * math.cos(a),
      .54 * math.sin(a),
      .14,
      .13,
      .12,
      .08,
      _stone,
    );
  }
}

void _recBoat(MeshBuilder b, String id, int kind) {
  final w = kind == 4
      ? .52
      : kind == 3
      ? .27
      : .40;
  foodPrism(
    b,
    id,
    [
      const Offset(-1.02, 0),
      Offset(-.69, -w),
      Offset(.67, -w),
      const Offset(1.02, 0),
      Offset(.67, w),
      Offset(-.69, w),
    ],
    .09,
    .16,
    kind == 4 ? _gold : _wood,
  );
  for (final x in [-.43, .43]) {
    b.box(x - .08, -w * .78, .25, .16, w * 1.56, .045, _wood, id: id);
  }
  if (kind == 2) {
    _rod(b, id, const V3(0, 0, .25), const V3(0, 0, 1.44), .028, _stone);
    b.face(
      [const V3(0, 0, 1.43), const V3(0, 0, .31), const V3(.76, 0, .31)],
      _white,
      id: id,
    );
  } else {
    for (final q in [-1.0, 1.0]) {
      _rod(b, id, V3(-.23, q * .15, .45), V3(.38, q * .78, .15), .023, _wood);
      _oval(b, id, .39, q * .78, .15, .14, .065, .035, _gold);
    }
  }
}

void _recPack(MeshBuilder b, String id) {
  _oval(b, id, 0, 0, .67, .44, .25, .61, _navy);
  b.box(-.31, .19, .22, .62, .13, .45, _red, id: id);
  for (final x in [-.26, .26]) {
    _rod(b, id, V3(x, -.22, .32), V3(x, -.39, .90), .06, _ink);
    _rod(b, id, V3(x, -.39, .90), V3(x, -.18, 1.08), .06, _ink);
  }
}

void _recUmbrella(
  MeshBuilder b,
  String id, {
  double x = 0,
  double y = 0,
  double h = 1.53,
  double s = 1,
}) {
  _rod(b, id, V3(x, y, .08), V3(x, y, h), .031, _wood);
  for (var i = 0; i < 10; i++) {
    final a = i * math.pi / 5, q = (i + 1) * math.pi / 5;
    b.face(
      [
        V3(x, y, h),
        V3(x + .76 * s * math.cos(a), y + .76 * s * math.sin(a), h - .33 * s),
        V3(x + .76 * s * math.cos(q), y + .76 * s * math.sin(q), h - .33 * s),
      ],
      i.isEven ? _red : _white,
      id: id,
    );
  }
}

void _recChair(MeshBuilder b, String id) {
  for (final x in [-.37, .37]) {
    _rod(b, id, V3(x, -.41, .08), V3(x, .39, .62), .035, _wood);
    _rod(b, id, V3(x, .36, .08), V3(x, -.39, 1.03), .035, _wood);
  }
  b.face(
    [
      const V3(-.36, -.38, 1.02),
      const V3(.36, -.38, 1.02),
      const V3(.36, .08, .36),
      const V3(-.36, .08, .36),
    ],
    _navy,
    id: id,
  );
  b.face(
    [
      const V3(-.36, .08, .36),
      const V3(.36, .08, .36),
      const V3(.36, .39, .62),
      const V3(-.36, .39, .62),
    ],
    _navy,
    id: id,
  );
}

void _recLifeRing(MeshBuilder b, String id) {
  b.vessel(0, 0, .09, .64, .18, _white, _white, id: id, wall: .22, sides: 40);
  for (var i = 0; i < 4; i++) {
    final a = i * math.pi / 2;
    _rod(
      b,
      id,
      V3(.43 * math.cos(a), .43 * math.sin(a), .20),
      V3(.64 * math.cos(a), .64 * math.sin(a), .20),
      .09,
      _red,
    );
  }
}

void _parkModel(MeshBuilder b, String id, double t) {
  final key = id.split('_').last;
  if (recreationActionIds.contains(id)) {
    _ground(b, id, c: _green);
    if (key == '0A') {
      b.box(-.52 + .63 * t, -.30, .22, .82, .60, .29, _red, id: id);
      for (final x in [-.39 + .63 * t, .18 + .63 * t])
        for (final y in [-.34, .34]) {
          {
            _vWheel(b, id, x, y, .14, .13);
          }
        }
      _rod(
        b,
        id,
        V3(.30 + .63 * t, 0, .43),
        V3(.70 + .45 * t, 0, .72),
        .025,
        _stone,
      );
      _person(b, id, .85 + .32 * t, 0, s: .71);
    } else if (key == '0B') {
      _recSwing(b, id, t, occupied: true);
      _person(b, id, .88, .35, s: .73);
    } else {
      for (final x in [-.62, .62])
        for (final y in [-.40, .40]) {
          {
            _rod(b, id, V3(x, y, .08), V3(x, y, 1.56), .035, _stone);
          }
        }
      for (var i = 0; i < 6; i++) {
        _rod(
          b,
          id,
          V3(-.62, -.40 + i * .16, 1.56),
          V3(.62, -.40 + i * .16, 1.56),
          .028,
          _red,
        );
      }
      _person(b, id, -.43 + .86 * t, 0, z: .14 + .32 * t, s: .75);
    }
    return;
  }
  final n = int.parse(key);
  switch (n) {
    case 1:
      _ground(b, id, c: _green);
      _studyLine(b, id, -.99, -.60, .99, -.60, c: _white);
      _studyLine(b, id, -.99, .60, .99, .60, c: _white);
      _studyLine(b, id, -.99, -.60, -.99, .60, c: _white);
      _studyLine(b, id, .99, -.60, .99, .60, c: _white);
      _studyLine(b, id, 0, -.60, 0, .60, c: _white);
      _officeLoop(b, id, 0, 0, .14, .28, .28, .015, _white);
      break;
    case 2:
      _ground(b, id, c: _green);
      b.box(-1.4, -.26, .08, 2.8, .52, .035, _stone, id: id);
      for (var i = 0; i < 6; i++) {
        b.box(-1.26 + i * .45, -.02, .12, .24, .04, .01, _white, id: id);
      }
      _tree(b, id, .74, -.64, s: .55);
      break;
    case 3:
      _recBike(b, id);
      _person(b, id, -.24, 0, z: .48, s: .65);
      break;
    case 4:
      _recBike(b, id);
      break;
    case 5:
      _officeLoop(b, id, 0, 0, .10, .70, .45, .022, _red);
      for (final x in [-.74, .74]) {
        _rod(b, id, V3(x, -.30, .10), V3(x, .01, .10), .055, _wood);
      }
      break;
    case 8:
      b.box(-.72, -.37, .73, 1.44, .74, .08, _wood, id: id);
      for (final x in [-.55, .55]) {
        for (final y in [-.58, .58]) {
          _rod(b, id, V3(x, y, .08), V3(x, y * .50, .73), .038, _wood);
        }
        for (final y in [-.62, .62]) {
          b.box(x - .07, y - .17, .40, .14, .34, .06, _wood, id: id);
        }
      }
      for (final y in [-.62, .62]) {
        b.box(-.72, y - .13, .46, 1.44, .26, .07, _wood, id: id);
      }
      break;
    case 9:
      _recBike(b, id, tri: true);
      break;
    case 10:
      _bench(b, id, 0, 0, s: 1.70);
      break;
    case 11:
      b.cylinder(0, 0, .08, .19, .86, _stone, id: id, sides: 24);
      b.vessel(
        0,
        0,
        .94,
        .43,
        .15,
        _stone,
        _glass,
        id: id,
        wall: .055,
        sides: 32,
      );
      _rod(
        b,
        id,
        const V3(.28, 0, 1.08),
        const V3(.08, 0, 1.26),
        .025,
        _silverCity,
      );
      break;
    case 12:
      _recSwing(b, id, 0);
      break;
  }
}

void _outdoorModel(MeshBuilder b, String id, int n) {
  switch (n) {
    case 1:
      _ground(b, id, c: _green);
      final p = MeshBuilder();
      _recTent(p, id);
      _place(b, p, id, -.55, 0, .08, s: .72);
      final q = MeshBuilder();
      _recFire(q, id);
      _place(b, q, id, .75, .31, .08, s: .52);
      break;
    case 2:
    case 3:
    case 4:
      _ground(b, id, c: _waterLand);
      _recBoat(b, id, n);
      _person(b, id, -.40, 0, z: .25, s: .62, c: _red);
      if (n == 4) _person(b, id, .40, 0, z: .25, s: .62, c: _gold);
      break;
    case 5:
      _ground(b, id, c: _waterLand);
      _person(b, id, -.77, 0, s: .90);
      _rod(
        b,
        id,
        const V3(-.50, .14, .87),
        const V3(.52, .19, 1.48),
        .021,
        _wood,
      );
      _rod(
        b,
        id,
        const V3(.52, .19, 1.48),
        const V3(.67, .20, .12),
        .009,
        _stone,
      );
      _oval(b, id, .67, .20, .13, .13, .065, .04, _red);
      break;
    case 6:
    case 7:
      _ground(b, id, c: _green);
      _landTerrain(
        b,
        id,
        (x, y) => _landHill(x, y, .40, -.50, .82, .55),
        _green,
      );
      _person(b, id, 0, 0, z: .40, s: 1.08);
      if (n == 7) {
        final p = MeshBuilder();
        _recPack(p, id);
        _place(b, p, id, 0, -.17, .80, s: .42);
      } else {
        _rod(
          b,
          id,
          const V3(.32, .14, .50),
          const V3(.50, .12, 1.27),
          .019,
          _wood,
        );
      }
      break;
    case 8:
      _recBike(b, id, mountain: true);
      _person(b, id, -.23, 0, z: .49, s: .70);
      break;
    case 9:
      _oval(b, id, 0, 0, .84, .57, .22, .31, _wood);
      _rod(b, id, const V3(.41, 0, .87), const V3(.62, 0, 1.32), .13, _wood);
      _oval(b, id, .70, 0, 1.30, .25, .14, .15, _wood);
      for (final x in [-.35, .35])
        for (final y in [-.15, .15]) {
          {
            _rod(b, id, V3(x, y, .72), V3(x, y, .09), .055, _wood);
          }
        }
      _person(b, id, 0, 0, z: 1.05, s: .66);
      break;
    case 10:
      _recTent(b, id);
      break;
    case 11:
      _recFire(b, id);
      break;
    case 12:
      _oval(b, id, 0, 0, .22, .40, .83, .16, _navy);
      _oval(b, id, 0, -.60, .35, .35, .23, .13, _stone);
      break;
    case 15:
      _recPack(b, id);
      break;
    case 16:
      b.box(-.59, -.33, .08, 1.18, .66, .20, _green, id: id);
      for (final x in [-.31, .31]) {
        b.vessel(
          x,
          0,
          .29,
          .21,
          .08,
          _ink,
          _stone,
          id: id,
          wall: .07,
          sides: 24,
        );
      }
      break;
    case 17:
      _officeLoop(b, id, 0, 0, .45, .48, .36, .034, _stone);
      _rod(b, id, const V3(.48, 0, .45), const V3(1.01, 0, .12), .045, _wood);
      for (var i = 0; i < 8; i++) {
        final a = i * math.pi / 4;
        _rod(
          b,
          id,
          V3(.48 * math.cos(a), .36 * math.sin(a), .45),
          const V3(0, 0, .08),
          .012,
          _white,
        );
      }
      break;
    case 20:
      b.box(-.55, -.12, .08, 1.10, .24, .16, _red, id: id);
      b.face(
        [const V3(.45, 0, .24), const V3(.91, 0, .57), const V3(.45, 0, .46)],
        _silverCity,
        id: id,
      );
      break;
    case 21:
      b.box(-.54, -.37, .08, 1.08, .74, .17, _wood, id: id);
      b.box(-.50, -.33, .25, .70, .66, .065, _white, id: id);
      for (var i = 0; i < 5; i++) {
        _rod(
          b,
          id,
          V3(.26, -.29 + i * .13, .27),
          V3(.81, -.29 + i * .13, .27),
          .016,
          _wood,
        );
        _oval(b, id, .81, -.29 + i * .13, .27, .04, .034, .03, _red);
      }
      break;
    case 22:
      b.cylinder(0, 0, .08, .34, .17, _navy, id: id, sides: 28);
      b.cylinder(0, 0, .25, .27, .63, _glass, id: id, sides: 28);
      b.cylinder(0, 0, .88, .36, .12, _navy, id: id, sides: 28);
      _oval(b, id, 0, 0, .56, .11, .11, .21, _gold);
      _officeLoop(b, id, 0, 0, 1.18, .27, .18, .028, _stone);
      break;
  }
}

void _beachModel(MeshBuilder b, String id, int n) {
  switch (n) {
    case 1:
      _terrainModel(b, id, 6);
      break;
    case 2:
      for (final x in [-.34, .34]) {
        _oval(b, id, x, -.33, .17, .23, .32, .13, _navy);
        foodPrism(
          b,
          id,
          [
            Offset(x - .15, -.08),
            Offset(x + .15, -.08),
            Offset(x + .29, .65),
            Offset(x - .29, .65),
          ],
          .08,
          .06,
          _gold,
        );
      }
      break;
    case 3:
      for (final x in [-.26, .26]) {
        _oval(b, id, x, 0, .34, .30, .13, .24, _navy);
        _oval(b, id, x, .10, .34, .24, .05, .18, _glass);
      }
      _rod(
        b,
        id,
        const V3(-.12, -.13, .34),
        const V3(.12, -.13, .34),
        .035,
        _ink,
      );
      break;
    case 4:
      _recBoat(b, id, 2);
      break;
    case 5:
      _oval(b, id, 0, 0, .14, .29, .89, .10, _red);
      _studyLine(b, id, 0, -.76, 0, .76, c: _white, r: .015, z: .24);
      break;
    case 6:
      for (var i = 0; i < 25; i++) {
        final a = i * math.pi / 25, q = (i + 1) * math.pi / 25;
        b.face(
          [
            V3(-.95, .70 * math.cos(a), .13 + .79 * math.sin(a)),
            V3(.95, .70 * math.cos(a), .13 + .79 * math.sin(a)),
            V3(.95, .70 * math.cos(q), .13 + .79 * math.sin(q)),
            V3(-.95, .70 * math.cos(q), .13 + .79 * math.sin(q)),
          ],
          i > 18 ? _white : _waterLand,
          id: id,
        );
      }
      break;
    case 7:
      b.box(-.26, -.10, .65, .52, .20, .72, _ink, id: id);
      for (final q in [-1.0, 1.0]) {
        _rod(b, id, V3(q * .24, 0, 1.24), V3(q * .62, 0, .81), .10, _navy);
        _rod(b, id, V3(q * .15, 0, .69), V3(q * .18, 0, .08), .105, _ink);
      }
      break;
    case 8:
      b.cylinder(0, 0, .13, .29, 1.18, _silverCity, id: id, sides: 32);
      _oval(b, id, 0, 0, 1.30, .29, .29, .15, _silverCity);
      b.cylinder(0, 0, 1.44, .12, .13, _ink, id: id, sides: 20);
      _rod(b, id, const V3(.12, 0, 1.53), const V3(.52, 0, .95), .038, _ink);
      break;
    case 9:
      _recUmbrella(b, id);
      break;
    case 10:
      _ground(b, id, c: _sandLand);
      b.box(-.61, -.45, .08, 1.22, .90, .53, _sandLand, id: id);
      for (final x in [-.58, .58])
        for (final y in [-.39, .39]) {
          b.cylinder(x, y, .08, .20, .87, _sandLand, id: id, sides: 20);
          for (var i = 0; i < 6; i++) {
            final a = i * math.pi / 3;
            b.box(
              x + .15 * math.cos(a) - .045,
              y + .15 * math.sin(a) - .045,
              .95,
              .09,
              .09,
              .13,
              _sandLand,
              id: id,
            );
          }
        }
      break;
    case 11:
      b.box(-.61, -.40, .08, 1.22, .80, .70, _navy, id: id);
      b.box(-.64, -.43, .78, 1.28, .86, .14, _white, id: id);
      _rod(b, id, const V3(-.45, 0, .92), const V3(.45, 0, .92), .035, _stone);
      break;
    case 12:
      _ground(b, id, c: _sandLand);
      _recUmbrella(b, id);
      _oval(b, id, 0, 0, .13, .73, .70, .02, _wood);
      break;
    case 14:
      _recChair(b, id);
      break;
    case 15:
      b.box(-.48, -.84, .08, .96, 1.68, .055, _pink, id: id);
      for (var i = 0; i < 9; i++) {
        b.box(-.48, -.79 + i * .18, .136, .96, .065, .006, _white, id: id);
      }
      break;
    case 16:
      _ground(b, id, c: _waterLand);
      for (var j = 0; j < 9; j++) {
        b.box(-.42, -.94 + j * .21, .37, .84, .19, .07, _wood, id: id);
      }
      for (final y in [-.80, .0, .80])
        for (final x in [-.35, .35]) {
          {
            _rod(b, id, V3(x, y, .08), V3(x, y, .37), .045, _wood);
          }
        }
      break;
    case 17:
      _ground(b, id, c: _sandLand);
      b.box(-.54, -.86, .08, 1.08, 1.72, .055, _pink, id: id);
      _oval(b, id, 0, -.55, .29, .15, .15, .14, _skin);
      _oval(b, id, 0, -.18, .22, .22, .32, .10, _navy);
      for (final x in [-.11, .11]) {
        _rod(b, id, V3(x, .07, .21), V3(x, .64, .21), .065, _skin);
      }
      break;
    case 18:
      _person(b, id, 0, 0, s: 1.30, c: _red);
      _rod(
        b,
        id,
        const V3(.25, .10, .91),
        const V3(.54, .10, 1.32),
        .045,
        _red,
      );
      break;
    case 19:
      _recLifeRing(b, id);
      break;
    case 20:
      _ground(b, id, c: _sandLand);
      for (final x in [-.45, .45])
        for (final y in [-.38, .38]) {
          {
            _rod(b, id, V3(x, y, .08), V3(x, y, .81), .045, _wood);
          }
        }
      b.box(-.54, -.44, .81, 1.08, .88, .10, _wood, id: id);
      b.box(-.54, -.44, .91, 1.08, .88, .61, _white, id: id);
      b.box(-.38, .445, 1.05, .76, .025, .37, _glass, id: id);
      _roof(b, id, 1.20, .99, 1.52, _red);
      _constructionLadder(b, id, 0, .72, .84);
      break;
    case 21:
      for (var i = 0; i < 13; i++) {
        final a = -1.08 + i * .18;
        _rod(
          b,
          id,
          const V3(0, -.36, .15),
          V3(.66 * math.sin(a), .44, .24 + .18 * math.cos(a)),
          .045,
          _pink,
        );
      }
      break;
    case 22:
      b.vessel(0, 0, .08, .44, .75, _red, _red, id: id, wall: .05, sides: 32);
      _officeLoop(b, id, 0, 0, .92, .44, .30, .027, _stone);
      break;
    case 23:
      _landTerrain(b, id, (x, y) => _landHill(x, y, 0, 0, .83, .39), _sandLand);
      break;
    case 24:
      for (var i = 0; i < 3; i++) {
        _oval(b, id, -.46 + i * .46, 0, .28, .30, .26, .23, _stone);
      }
      break;
  }
}

void _sportBall(MeshBuilder b, String id, int n) {
  final r = .56;
  _oval(
    b,
    id,
    0,
    0,
    .64,
    r,
    r,
    r,
    n == 4
        ? _gold
        : n == 5
        ? _purple
        : _white,
  );
  if (n == 5) {
    for (var i = 0; i < 3; i++) {
      _oval(b, id, -.16 + i * .16, .29, 1.10, .065, .065, .023, _ink);
    }
    return;
  }
  for (var j = 0; j < (n == 4 ? 4 : 3); j++)
    for (var i = 0; i < 36; i++) {
      final a = i * math.pi / 18, q = (i + 1) * math.pi / 18;
      V3 p(double k) => V3(
        r * math.cos(k),
        r * math.sin(k) * math.cos(j * math.pi / 3),
        .64 + r * math.sin(k) * math.sin(j * math.pi / 3),
      );
      _rod(b, id, p(a), p(q), n == 18 ? .010 : .016, n == 18 ? _red : _ink);
    }
  if (n == 12)
    for (var i = 0; i < 6; i++) {
      final a = i * math.pi / 3;
      _oval(
        b,
        id,
        .47 * math.cos(a),
        .47 * math.sin(a),
        .90,
        .11,
        .11,
        .035,
        _ink,
      );
    }
}

void _sportSkate(MeshBuilder b, String id, int n) {
  for (final x in [-.35, .35]) {
    _oval(b, id, x, .06, .34, .24, .41, .23, _navy);
    b.box(x - .18, -.30, .35, .36, .31, .35, _navy, id: id);
    if (n == 9) {
      _rod(b, id, V3(x, -.37, .13), V3(x, .38, .13), .028, _silverCity);
      for (final y in [-.25, .25]) {
        _rod(b, id, V3(x, y, .13), V3(x, y, .23), .027, _silverCity);
      }
    } else if (n == 10)
      for (var i = 0; i < 4; i++) {
        {
          _rod(
            b,
            id,
            V3(x - .07, -.28 + i * .18, .12),
            V3(x + .07, -.28 + i * .18, .12),
            .10,
            _ink,
          );
        }
      }
    else
      b.box(x - .24, -.43, .08, .48, .86, .12, _ink, id: id);
  }
}

void _sportModel(MeshBuilder b, String id, int n) {
  switch (n) {
    case 1:
      _rod(b, id, const V3(-.18, 0, .08), const V3(.17, 0, 1.46), .025, _stone);
      b.box(-.45, -.12, .08, .35, .24, .15, _ink, id: id);
      _rod(b, id, const V3(.12, 0, 1.24), const V3(.17, 0, 1.46), .055, _ink);
      break;
    case 2:
      _rod(b, id, const V3(0, 0, .08), const V3(0, 0, .62), .064, _wood);
      for (var i = 0; i < 40; i++) {
        final a = i * math.pi / 20, q = (i + 1) * math.pi / 20;
        _rod(
          b,
          id,
          V3(.35 * math.cos(a), 0, 1.06 + .48 * math.sin(a)),
          V3(.35 * math.cos(q), 0, 1.06 + .48 * math.sin(q)),
          .038,
          _red,
        );
      }
      for (var i = 0; i < 7; i++) {
        final x = -.27 + i * .09, zz = .48 * math.sqrt(1 - x * x / (.35 * .35));
        _rod(b, id, V3(x, 0, 1.06 - zz), V3(x, 0, 1.06 + zz), .009, _white);
      }
      for (var i = 0; i < 9; i++) {
        final z = -.40 + i * .10, x = .35 * math.sqrt(1 - z * z / (.48 * .48));
        _rod(b, id, V3(-x, 0, 1.06 + z), V3(x, 0, 1.06 + z), .009, _white);
      }
      break;
    case 3:
    case 4:
    case 5:
    case 12:
    case 18:
      _sportBall(b, id, n);
      break;
    case 6:
      for (var i = 0; i < 32; i++) {
        final a = -1.0 + i * 2 / 32, q = a + 2 / 32;
        _rod(
          b,
          id,
          V3(.63 * math.cos(a), 0, .80 + .85 * math.sin(a)),
          V3(.63 * math.cos(q), 0, .80 + .85 * math.sin(q)),
          .028,
          _wood,
        );
      }
      _rod(
        b,
        id,
        const V3(.34, 0, .085),
        const V3(.34, 0, 1.515),
        .009,
        _stone,
      );
      break;
    case 7:
      _rod(b, id, const V3(0, 0, .08), const V3(0, 0, 1.42), .024, _wood);
      b.face(
        [const V3(-.10, 0, 1.32), const V3(.10, 0, 1.32), const V3(0, 0, 1.53)],
        _stone,
        id: id,
      );
      for (final q in [-1.0, 1.0]) {
        b.face(
          [const V3(0, 0, .08), V3(q * .12, 0, .18), const V3(0, 0, .38)],
          _red,
          id: id,
        );
      }
      break;
    case 8:
      for (var i = 0; i < 5; i++) {
        _rod(
          b,
          id,
          V3(0, .015 * i, .72),
          V3(0, .015 * (i + 1), .72),
          .66 - i * .115,
          [_white, _ink, _glass, _red, _gold][i],
        );
      }
      break;
    case 9:
    case 10:
    case 26:
      _sportSkate(b, id, n);
      break;
    case 11:
      _rod(b, id, const V3(0, 0, .18), const V3(.35, 0, 1.50), .035, _wood);
      b.box(-.42, -.055, .08, .48, .11, .13, _ink, id: id);
      break;
    case 13:
      for (final x in [-.35, .35]) {
        _oval(b, id, x, 0, .62, .23, .13, .54, _navy);
        for (final z in [.35, .81]) {
          _rod(b, id, V3(x - .22, 0, z), V3(x + .22, 0, z), .026, _ink);
        }
      }
      break;
    case 14:
      _rod(b, id, const V3(0, 0, .08), const V3(0, 0, .65), .045, _wood);
      b.cylinder(
        0,
        0,
        .65,
        .045,
        .66,
        _wood,
        id: id,
        sides: 24,
        topRadius: .13,
      );
      b.cylinder(0, 0, 1.31, .13, .21, _wood, id: id, sides: 24);
      break;
    case 15:
      for (var j = 0; j < 5; j++)
        for (var i = 0; i < 20; i++) {
          final a = i * math.pi / 10, q = (i + 1) * math.pi / 10;
          _rod(
            b,
            id,
            V3(.42 * math.cos(a), .18, .32 + j * .17 + .05 * math.sin(a)),
            V3(.42 * math.cos(q), .18, .32 + j * .17 + .05 * math.sin(q)),
            .023,
            _stone,
          );
        }
      for (final x in [-.39, .39]) {
        _rod(b, id, V3(x, .18, .25), V3(x, .18, 1.09), .03, _stone);
      }
      break;
    case 16:
      b.box(-.27, -.11, .68, .54, .22, .60, _navy, id: id);
      for (final q in [-1.0, 1.0]) {
        b.box(q * .42 - .15, -.11, 1.00, .30, .22, .26, _navy, id: id);
        b.box(q * .15 - .13, -.11, .08, .26, .22, .55, _white, id: id);
      }
      b.box(-.15, .115, .95, .30, .02, .15, _gold, id: id);
      break;
    case 17:
      _oval(b, id, 0, 0, .48, .38, .18, .43, _wood);
      for (var i = 0; i < 4; i++) {
        _oval(b, id, -.27 + i * .17, 0, .86, .085, .11, .21, _wood);
      }
      _oval(b, id, -.43, 0, .50, .10, .12, .18, _wood);
      break;
    case 19:
      for (final y in [-.32, .32]) {
        _rod(b, id, V3(-.66, y, .24), V3(.66, y, .24), .045, _stone);
        for (final x in [-.53, .53]) {
          _rod(b, id, V3(x - .09, y, .24), V3(x + .09, y, .24), .23, _ink);
        }
      }
      break;
    case 20:
      _oval(b, id, 0, 0, .78, .44, .38, .46, _navy);
      for (var i = 0; i < 3; i++) {
        _rod(
          b,
          id,
          V3(-.39, .18, .45 + i * .12),
          V3(.39, .18, .45 + i * .12),
          .027,
          _stone,
        );
      }
      break;
    case 21:
      for (final x in [-.40, .40]) {
        _oval(b, id, x, 0, .62, .37, .29, .22, _navy);
        b.box(x - .26, -.18, .10, .52, .36, .47, _ink, id: id);
      }
      break;
    case 22:
      _oval(b, id, 0, 0, .50, .35, .78, .35, _wood);
      for (var i = 0; i < 6; i++) {
        _rod(
          b,
          id,
          V3(-.10, -.30 + i * .12, .82),
          V3(.10, -.30 + i * .12, .82),
          .015,
          _white,
        );
      }
      break;
    case 23:
      _oval(b, id, 0, 0, .14, .32, .92, .07, _navy);
      for (final y in [-.38, .38]) {
        b.box(-.20, y - .08, .21, .40, .16, .12, _ink, id: id);
      }
      break;
    case 24:
      for (final x in [-.22, .22]) {
        b.box(x - .11, -.90, .09, .22, 1.64, .065, _red, id: id);
        _oval(b, id, x, .80, .16, .11, .21, .09, _red);
        b.box(x - .09, -.13, .16, .18, .27, .09, _ink, id: id);
      }
      break;
    case 25:
      for (final x in [-.24, .24]) {
        _rod(b, id, V3(x, 0, .09), V3(x, 0, 1.46), .024, _stone);
        _rod(b, id, V3(x, 0, 1.30), V3(x, 0, 1.47), .045, _ink);
        b.vessel(
          x,
          0,
          .18,
          .13,
          .04,
          _navy,
          _navy,
          id: id,
          wall: .055,
          sides: 20,
        );
      }
      break;
    case 27:
      b.vessel(0, 0, .09, .65, .10, _red, _red, id: id, wall: .085, sides: 40);
      b.cylinder(0, 0, .15, .59, .035, _gold, id: id, sides: 40);
      break;
  }
}

MeshBuilder _recreation(String id, double t) {
  final b = MeshBuilder();
  if (id.startsWith('t116_')) {
    _parkModel(b, id, t);
  } else {
    final n = int.parse(id.split('_').last);
    if (id.startsWith('t117_')) {
      _outdoorModel(b, id, n);
    } else if (id.startsWith('t118_'))
      _beachModel(b, id, n);
    else
      _sportModel(b, id, n);
  }
  return b;
}

String? recreationStudyNote(String id) => recreationIds.contains(id)
    ? 'Simplified recreation vocabulary model; not instructions for operating equipment or participating safely in a sport.'
    : null;

const hobbyIds = <String>{
  't124_01',
  't124_02',
  't124_03',
  't124_04',
  't124_05',
  't124_06',
  't124_07',
  't124_08',
  't124_09',
  't124_010',
  't124_011',
  't124_012',
  't124_013',
  't124_014',
  't124_015',
  't124_016',
  't124_117',
  't124_118',
  't124_119',
  't124_120',
  't124_121',
  't124_122',
  't124_123',
  't124_124',
  't124_125',
  't124_126',
  't124_127',
  't124_128',
  't124_129',
  't124_130',
  't124_131',
  't124_132',
};
const electronicsStudyIds = <String>{
  't125_01',
  't125_02',
  't125_03',
  't125_04',
  't125_05',
  't125_08',
  't125_011',
  't125_012',
  't125_016',
  't125_017',
  't125_018',
  't125_119',
  't125_120',
  't125_121',
  't125_122',
  't125_123',
  't125_124',
  't125_125',
  't125_127',
  't125_128',
  't125_129',
  't125_130',
  't125_131',
  't125_132',
  't125_133',
  't125_1A',
  't125_1B',
  't125_1C',
  't125_1D',
  't125_1E',
  't125_1F',
};
const craftMediaIds = <String>{...hobbyIds, ...electronicsStudyIds};
const craftMediaActionIds = <String>{
  't125_1A',
  't125_1B',
  't125_1C',
  't125_1D',
  't125_1E',
  't125_1F',
};
bool hasCraftMediaAction(String id) => craftMediaActionIds.contains(id);
List<MeshFace> craftMediaFaces(String id) => craftMediaIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_craftMedia(id, .35).faces),
      )
    : const [];
List<MeshFace> craftMediaActionFaces(String id, double t) =>
    hasCraftMediaAction(id)
    ? List.unmodifiable(
        _craftMedia(id, t.isFinite ? t.clamp(0.0, 1.0).toDouble() : 0.0).faces,
      )
    : const [];
void _craftBoard(MeshBuilder b, String id, int n) {
  b.box(-.76, -.76, .08, 1.52, 1.52, .09, _wood, id: id);
  for (var i = 0; i < 8; i++)
    for (var j = 0; j < 8; j++) {
      {
        b.box(
          -.72 + i * .18,
          -.72 + j * .18,
          .17,
          .18,
          .18,
          .017,
          (i + j).isEven ? _wall : _wood,
          id: id,
        );
      }
    }
  if (n == 3) {
    for (var i = 0; i < 4; i++) {
      final x = -.56 + i * .35;
      b.cylinder(
        x,
        -.43,
        .19,
        .066,
        .23,
        [_red, _green, _gold, _navy][i],
        id: id,
        sides: 16,
        topRadius: .035,
      );
      _oval(
        b,
        id,
        x,
        -.43,
        .44,
        .05,
        .05,
        .05,
        [_red, _green, _gold, _navy][i],
      );
    }
    return;
  }
  for (final q in [-1.0, 1.0])
    for (var i = 0; i < 8; i++) {
      final x = -.63 + i * .18, y = q * .58, c = q < 0 ? _ink : _white;
      if (n == 5) {
        b.cylinder(
          x,
          y + (i.isEven ? q * .06 : -q * .06),
          .19,
          .071,
          .035,
          c,
          id: id,
          sides: 20,
        );
        b.cylinder(x, y - q * .20, .19, .071, .035, c, id: id, sides: 20);
      } else {
        b.cylinder(x, y, .19, .069, .055, c, id: id, sides: 16);
        b.cylinder(
          x,
          y,
          .245,
          .055,
          .11,
          c,
          id: id,
          sides: 16,
          topRadius: .034,
        );
        _oval(
          b,
          id,
          x,
          y,
          .38,
          .038,
          .035,
          .04 + (i == 3 || i == 4 ? .045 : 0),
          c,
        );
        b.cylinder(x, y - q * .18, .19, .060, .045, c, id: id, sides: 16);
        _oval(b, id, x, y - q * .18, .28, .048, .048, .060, c);
      }
    }
}

void _craftCard(MeshBuilder b, String id, int n) {
  b.box(-.56, -.055, .08, 1.12, .11, 1.47, _white, id: id);
  final c = n == 127 || n == 129 ? _red : _ink;
  if (n == 127) {
    b.face(
      [
        const V3(0, .058, .45),
        const V3(.35, .058, .84),
        const V3(0, .058, 1.23),
        const V3(-.35, .058, .84),
      ],
      c,
      id: id,
    );
  } else if (n == 126) {
    for (final p in [
      const Offset(-.16, .83),
      const Offset(.16, .83),
      const Offset(0, 1.05),
    ]) {
      _oval(b, id, p.dx, .062, p.dy, .19, .028, .19, c);
    }
    b.face(
      [
        const V3(-.13, .07, .48),
        const V3(.13, .07, .48),
        const V3(0, .07, .86),
      ],
      c,
      id: id,
    );
  } else if (n == 128) {
    b.face(
      [
        const V3(0, .062, 1.25),
        const V3(.35, .062, .83),
        const V3(.15, .062, .65),
        const V3(-.15, .062, .65),
        const V3(-.35, .062, .83),
      ],
      c,
      id: id,
    );
    b.face(
      [
        const V3(-.13, .07, .47),
        const V3(.13, .07, .47),
        const V3(0, .07, .80),
      ],
      c,
      id: id,
    );
  } else {
    for (final x in [-.16, .16]) {
      _oval(b, id, x, .061, .98, .20, .030, .18, c);
    }
    b.face(
      [
        const V3(-.35, .064, .96),
        const V3(.35, .064, .96),
        const V3(0, .064, .46),
      ],
      c,
      id: id,
    );
  }
}

void _craftYarn(MeshBuilder b, String id, {bool project = false}) {
  _oval(b, id, 0, 0, .37, .48, .44, .34, _pink);
  for (var j = 0; j < 9; j++) {
    final a = j * math.pi / 9;
    for (var i = 0; i < 24; i++) {
      final p = i * math.pi / 12, q = (i + 1) * math.pi / 12;
      _rod(
        b,
        id,
        V3(
          .49 * math.cos(p) * math.cos(a),
          .45 * math.cos(p) * math.sin(a),
          .37 + .34 * math.sin(p),
        ),
        V3(
          .49 * math.cos(q) * math.cos(a),
          .45 * math.cos(q) * math.sin(a),
          .37 + .34 * math.sin(q),
        ),
        .011,
        _red,
      );
    }
  }
  if (project) {
    for (var i = 0; i < 7; i++)
      for (var j = 0; j < 5; j++) {
        {
          _officeLoop(
            b,
            id,
            .55 + i * .10,
            -.28 + j * .12,
            .10,
            .055,
            .065,
            .012,
            _pink,
          );
        }
      }
  }
}

void _craftEasel(MeshBuilder b, String id, bool board) {
  for (final x in [-.54, .54]) {
    _rod(b, id, V3(x, .15, .08), const V3(0, 0, 1.73), .038, _wood);
  }
  _rod(b, id, const V3(0, 0, 1.73), const V3(0, -.62, .08), .038, _wood);
  _rod(b, id, const V3(-.54, .15, .60), const V3(.54, .15, .60), .055, _wood);
  if (board) {
    b.box(-.48, .12, .62, .96, .07, .87, _white, id: id);
    b.box(-.42, .194, .70, .84, .02, .23, _glass, id: id);
    for (var i = 0; i < 4; i++) {
      _oval(b, id, -.31 + i * .21, .216, .98, .12, .018, .21, _green);
    }
  }
}

void _hobbyModel(MeshBuilder b, String id, int n) {
  switch (n) {
    case 1:
      b.box(-.70, -.35, .08, 1.40, .70, .26, _ink, id: id);
      b.box(-.47, -.21, .34, .94, .42, .05, _stone, id: id);
      _oval(b, id, 0, .61, .20, .40, .20, .12, _navy);
      _cross(b, id, -.18, .77, .20, .33, _white);
      for (final x in [.12, .25]) {
        _oval(b, id, x, .61, .32, .045, .045, .023, _red);
      }
      break;
    case 2:
      b.box(-.57, -.12, .08, 1.14, .24, 1.09, _ink, id: id);
      b.box(-.44, .124, .59, .88, .02, .46, _green, id: id);
      for (var i = 0; i < 8; i++) {
        b.box(-.37 + i * .10, -.08, .07, .055, .16, .03, _gold, id: id);
      }
      break;
    case 3:
    case 5:
    case 6:
      _craftBoard(b, id, n);
      break;
    case 4:
      b.box(-.43, -.43, .08, .86, .86, .86, _white, id: id);
      for (final x in [-.22, 0.0, .22]) {
        _oval(b, id, x, .434, .51, .064, .018, .064, _ink);
      }
      for (final x in [-.22, .22])
        for (final y in [-.22, .22]) {
          {
            _oval(b, id, x, y, .944, .064, .064, .018, _ink);
          }
        }
      break;
    case 7:
      b.box(-.70, -.44, .08, 1.40, .88, .24, _wall, id: id);
      final p = MeshBuilder();
      _travelPlane(p, id);
      _place(b, p, id, 0, 0, .34, s: .52);
      for (var i = 0; i < 4; i++) {
        b.box(-.59 + i * .32, -.38, .33, .23, .13, .035, _stone, id: id);
      }
      break;
    case 8:
      _officeBottle(b, id, _gold);
      break;
    case 9:
    case 124:
      for (var i = 0; i < 3; i++) {
        final p = MeshBuilder();
        _officeBottle(p, id, [_red, _navy, _gold][i], type: n == 9 ? 0 : 1);
        _place(b, p, id, -.52 + i * .52, 0, .08, s: .76);
      }
      break;
    case 10:
      _person(b, id, 0, 0, s: .95, c: _gold);
      b.cylinder(0, 0, .04, .39, .10, _wood, id: id, sides: 24);
      break;
    case 11:
      b.box(-.55, -.05, .08, 1.10, .10, 1.42, _wall, id: id);
      _person(b, id, 0, .095, z: .23, s: .62, c: _navy);
      b.box(-.45, .06, 1.27, .90, .02, .15, _red, id: id);
      break;
    case 12:
      b.box(-.72, -.51, .08, 1.44, 1.02, .07, _white, id: id);
      for (var i = 0; i < 4; i++)
        for (var j = 0; j < 3; j++) {
          final x = -.62 + i * .32, y = -.42 + j * .32;
          b.box(
            x,
            y,
            .16,
            .27,
            .27,
            .018,
            [_green, _pink, _navy, _gold][i],
            id: id,
          );
          for (var k = 0; k < 4; k++) {
            b.box(
              x + .02 + k * .065,
              y,
              .183,
              .028,
              .025,
              .007,
              _white,
              id: id,
            );
          }
        }
      break;
    case 13:
      b.box(-.72, -.51, .08, 1.44, 1.02, .07, _wood, id: id);
      for (var i = 0; i < 4; i++)
        for (var j = 0; j < 3; j++) {
          {
            b.cylinder(
              -.50 + i * .33,
              -.32 + j * .32,
              .16,
              .13,
              .035,
              (i + j).isEven ? _gold : _stone,
              id: id,
              sides: 24,
            );
          }
        }
      break;
    case 14:
      for (var i = 0; i < 3; i++) {
        _oval(
          b,
          id,
          -.51 + i * .51,
          0,
          .23,
          .28,
          .39,
          .15,
          [_red, _green, _wood][i],
        );
      }
      break;
    case 15:
      _baby(b, id, -.25, 0, .08, s: 1.3);
      _officeLoop(b, id, .60, .10, .18, .23, .29, .035, _pink);
      _rod(b, id, const V3(.41, 0, .12), const V3(.77, 0, .38), .018, _stone);
      break;
    case 16:
      b.box(-.68, -.42, .08, 1.36, .84, .15, _wood, id: id);
      for (final x in [-.39, .25]) {
        final p = MeshBuilder();
        _toolHandle(p, id, h: .68);
        _rod(
          p,
          id,
          const V3(-.28, 0, .68),
          const V3(.28, 0, .68),
          .095,
          _stone,
        );
        _place(b, p, id, x, 0, .25, s: .65);
      }
      break;
    case 117:
      _craftYarn(b, id);
      break;
    case 118:
      for (final x in [-.17, .17]) {
        _rod(b, id, V3(x, -.15, .08), V3(x, .16, 1.43), .025, _stone);
        _oval(b, id, x, -.15, .09, .055, .055, .055, _gold);
      }
      break;
    case 119:
      b.vessel(
        0,
        0,
        .08,
        .65,
        .11,
        _wood,
        _white,
        id: id,
        wall: .05,
        sides: 40,
      );
      b.cylinder(0, 0, .13, .60, .04, _white, id: id, sides: 36);
      for (var i = 0; i < 9; i++) {
        final a = i * math.pi * 2 / 9;
        _rod(
          b,
          id,
          const V3(0, 0, .18),
          V3(.35 * math.cos(a), .35 * math.sin(a), .18),
          .018,
          _green,
        );
        _oval(
          b,
          id,
          .37 * math.cos(a),
          .37 * math.sin(a),
          .18,
          .08,
          .08,
          .019,
          _red,
        );
      }
      break;
    case 120:
      _craftYarn(b, id, project: true);
      _rod(
        b,
        id,
        const V3(.20, .20, .22),
        const V3(1.07, .20, .22),
        .022,
        _stone,
      );
      _rod(
        b,
        id,
        const V3(1.07, .20, .22),
        const V3(1.07, .30, .22),
        .022,
        _stone,
      );
      break;
    case 121:
    case 122:
      _craftEasel(b, id, n == 122);
      break;
    case 123:
      _toolHandle(b, id, h: .73, r: .078);
      b.box(-.25, -.08, .73, .50, .16, .18, _stone, id: id);
      for (var i = 0; i < 11; i++) {
        _rod(
          b,
          id,
          V3(-.23 + i * .046, 0, .91),
          V3(-.23 + i * .046, 0, 1.25),
          .018,
          _wood,
        );
      }
      break;
    case 125:
      b.box(-.70, -.42, .08, 1.40, .84, .12, _white, id: id);
      for (var i = 0; i < 6; i++) {
        b.cylinder(
          -.54 + i * .21,
          -.12,
          .21,
          .084,
          .045,
          [_red, _gold, _green, _navy, _purple, _pink][i],
          id: id,
          sides: 20,
        );
      }
      _rod(
        b,
        id,
        const V3(-.54, .28, .22),
        const V3(.59, .28, .22),
        .026,
        _wood,
      );
      break;
    case 126:
    case 127:
    case 128:
    case 129:
      _craftCard(b, id, n);
      break;
    case 130:
      foodPrism(
        b,
        id,
        const [
          Offset(-.25, -.54),
          Offset(.25, -.54),
          Offset(.18, -.12),
          Offset(.33, .15),
          Offset(.19, .22),
          Offset(.15, .43),
          Offset(-.15, .43),
          Offset(-.19, .22),
          Offset(-.33, .15),
          Offset(-.18, -.12),
        ],
        .08,
        .025,
        _pink,
      );
      _oval(b, id, 0, .55, .105, .15, .14, .027, _skin);
      break;
    case 131:
      _person(b, id, 0, 0, s: 1.30, c: _navy);
      _oval(b, id, 0, 0, 1.65, .22, .20, .17, _red);
      for (final x in [-.23, .23]) {
        b.box(x - .12, -.10, .82, .24, .20, .22, _stone, id: id);
      }
      break;
    case 132:
      _vTrack(b, id);
      final p = MeshBuilder();
      _vTrain(p, id, cars: 3);
      _place(b, p, id, 0, 0, .16, s: .84);
      break;
  }
}

void _mediaSpeaker(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double s = 1,
}) {
  b.box(x - .27 * s, y - .19 * s, z, .54 * s, .38 * s, .93 * s, _ink, id: id);
  for (final zz in [.30, .69]) {
    _rod(
      b,
      id,
      V3(x, y + .19 * s, z + zz * s),
      V3(x, y + .22 * s, z + zz * s),
      .17 * s,
      _stone,
    );
    _rod(
      b,
      id,
      V3(x, y + .224 * s, z + zz * s),
      V3(x, y + .235 * s, z + zz * s),
      .07 * s,
      _ink,
    );
  }
}

void _mediaRadio(MeshBuilder b, String id, int n) {
  b.box(-.73, -.25, .08, 1.46, .50, .76, _navy, id: id);
  if (n == 1) {
    b.box(-.58, .255, .42, 1.16, .035, .29, _ink, id: id);
    for (var i = 0; i < 4; i++) {
      b.box(-.44 + i * .23, .295, .48, .14, .012, .14, _red, id: id);
    }
  } else if (n == 5) {
    b.box(-.58, .255, .44, 1.16, .025, .25, _glass, id: id);
    for (var i = 0; i < 10; i++) {
      b.box(-.51 + i * .105, .284, .47, .015, .012, .16, _ink, id: id);
    }
  } else {
    for (final x in [-.46, .46]) {
      _rod(b, id, V3(x, .25, .46), V3(x, .28, .46), .18, _stone);
    }
    b.box(-.25, .254, .28, .50, .028, .35, _ink, id: id);
    for (final x in [-.13, .13]) {
      _rod(b, id, V3(x, .285, .45), V3(x, .31, .45), .08, _silverCity);
    }
  }
  if (n == 2 || n == 5) {
    _rod(
      b,
      id,
      const V3(.58, -.15, .84),
      const V3(.90, -.15, 1.65),
      .018,
      _silverCity,
    );
  }
  if (n == 3) _officeKeys(b, id, x: 0, y: 0, z: .84, cols: 4, rows: 1, s: .80);
}

void _mediaCamera(MeshBuilder b, String id, int n) {
  final wide = n == 119 || n == 121;
  b.box(-.52, -.26, .08, 1.04, .52, wide ? .64 : .78, _ink, id: id);
  _rod(
    b,
    id,
    const V3(0, .26, .48),
    const V3(0, .63, .48),
    wide ? .21 : .29,
    _stone,
  );
  _rod(
    b,
    id,
    const V3(0, .631, .48),
    const V3(0, .66, .48),
    wide ? .17 : .24,
    _glass,
  );
  b.box(-.37, -.18, wide ? .72 : .86, .22, .19, .10, _stone, id: id);
  if (wide) {
    b.box(.52, -.24, .36, .40, .46, .24, _navy, id: id);
    _rod(
      b,
      id,
      const V3(-.34, -.25, .74),
      const V3(.33, -.25, .74),
      .065,
      _ink,
    );
  }
}

void _mediaTransport(MeshBuilder b, String id, double t) {
  b.box(-.72, -.36, .08, 1.44, .72, .65, _ink, id: id);
  b.box(-.62, .365, .28, 1.24, .024, .34, _glass, id: id);
  final key = id.split('_').last,
      angle = key == '1C'
          ? t * math.pi * 6
          : key == '1D'
          ? -t * math.pi * 6
          : key == '1E'
          ? t * .12
          : t * math.pi * 2;
  for (final x in [-.30, .30]) {
    _rod(b, id, V3(x, .39, .45), V3(x, .42, .45), .14, _stone);
    for (var i = 0; i < 3; i++) {
      final a = angle + i * math.pi * 2 / 3;
      _rod(
        b,
        id,
        V3(x, .425, .45),
        V3(x + .095 * math.cos(a), .425, .45 + .095 * math.sin(a)),
        .015,
        _ink,
      );
    }
  }
  final k = key.codeUnitAt(1) - 65;
  for (var i = 0; i < 6; i++) {
    b.box(
      -.55 + i * .20,
      -.10,
      .74,
      .15,
      .20,
      .045,
      i == k ? (key == '1A' ? _red : _gold) : _stone,
      id: id,
    );
  }
  if (key == '1F') {
    b.box(-.43, -.21, .785, .86, .42, .09 + .19 * t, _navy, id: id);
  }
  if (key == '1A') _oval(b, id, .56, .37, .68, .045, .018, .045, _red);
}

void _electronicsModel(MeshBuilder b, String id, double t) {
  if (craftMediaActionIds.contains(id)) {
    _mediaTransport(b, id, t);
    return;
  }
  final n = int.parse(id.split('_').last);
  switch (n) {
    case 1:
    case 2:
    case 3:
    case 5:
      _mediaRadio(b, id, n);
      break;
    case 4:
      _rod(b, id, const V3(0, 0, .08), const V3(0, 0, 1.05), .085, _ink);
      _oval(b, id, 0, 0, 1.20, .19, .18, .25, _stone);
      for (var i = 0; i < 5; i++) {
        b.vessel(
          0,
          0,
          1.05 + i * .055,
          .17,
          .02,
          _ink,
          _ink,
          id: id,
          wall: .012,
          sides: 24,
        );
      }
      break;
    case 8:
      b.box(-.75, -.36, .08, 1.50, .72, .40, _ink, id: id);
      b.box(-.59, .365, .26, 1.18, .025, .14, _stone, id: id);
      b.box(-.51, .39, .29, 1.02, .014, .08, _ink, id: id);
      break;
    case 11:
      _mediaSpeaker(b, id, -.40, 0, .08);
      _mediaSpeaker(b, id, .40, 0, .08);
      break;
    case 12:
      b.box(-.73, -.52, .08, 1.46, 1.04, .15, _wood, id: id);
      b.cylinder(-.17, 0, .23, .44, .055, _ink, id: id, sides: 40);
      b.cylinder(-.17, 0, .29, .12, .012, _red, id: id, sides: 24);
      _rod(
        b,
        id,
        const V3(.49, -.33, .29),
        const V3(.18, .22, .31),
        .025,
        _stone,
      );
      break;
    case 16:
      for (var i = 0; i < 30; i++) {
        final a = i * math.pi / 30, q = (i + 1) * math.pi / 30;
        _rod(
          b,
          id,
          V3(.54 * math.cos(a), 0, .67 + .62 * math.sin(a)),
          V3(.54 * math.cos(q), 0, .67 + .62 * math.sin(q)),
          .063,
          _ink,
        );
      }
      for (final x in [-.54, .54]) {
        _oval(b, id, x, 0, .54, .14, .24, .25, _navy);
      }
      break;
    case 17:
    case 18:
      b.box(-.42, -.23, .08, .84, .46, .48, n == 17 ? _ink : _white, id: id);
      for (final x in [-.16, .16]) {
        b.box(x - .04, -.075, .56, .08, .15, .32, _stone, id: id);
      }
      if (n == 17) _officeLoop(b, id, .67, 0, .13, .31, .37, .035, _ink);
      break;
    case 119:
    case 121:
    case 124:
      _mediaCamera(b, id, n);
      if (n == 121) b.box(-.64, -.10, .81, .42, .06, .26, _glass, id: id);
      break;
    case 120:
      for (var i = 0; i < 3; i++) {
        final a = i * math.pi * 2 / 3;
        _rod(
          b,
          id,
          const V3(0, 0, 1.30),
          V3(.70 * math.cos(a), .70 * math.sin(a), .08),
          .039,
          _stone,
        );
      }
      b.box(-.24, -.16, 1.30, .48, .32, .09, _ink, id: id);
      break;
    case 122:
    case 123:
      b.box(-.44, -.29, .08, .88, .58, .28, _ink, id: id);
      for (var i = 0; i < 3; i++) {
        b.box(-.27 + i * .19, .294, .17, .11, .025, .07, _gold, id: id);
      }
      if (n == 123) {
        b.box(-.56, -.40, .36, 1.12, .80, .10, _stone, id: id);
        _officeLoop(b, id, .76, 0, .14, .27, .32, .035, _ink);
      }
      break;
    case 125:
      _rod(b, id, const V3(0, 0, .08), const V3(0, 0, 1.14), .29, _ink);
      for (final z in [.30, .61, .90]) {
        b.vessel(
          0,
          0,
          z,
          .32,
          .13,
          _stone,
          _ink,
          id: id,
          wall: .035,
          sides: 32,
        );
      }
      b.cylinder(0, 0, 1.14, .24, .025, _glass, id: id, sides: 32);
      break;
    case 127:
      b.box(-.57, -.38, .08, 1.14, .76, .70, _wood, id: id);
      _rod(b, id, const V3(-.36, 0, .79), const V3(.36, 0, .79), .06, _ink);
      b.box(-.48, .385, .22, .96, .03, .39, _ink, id: id);
      break;
    case 128:
      b.box(-.78, -.05, .28, 1.56, .10, 1.04, _white, id: id);
      for (final x in [-.72, .72]) {
        _rod(b, id, V3(x, 0, .08), V3(x, 0, .28), .025, _stone);
      }
      break;
    case 129:
      b.box(-.64, -.35, .08, 1.28, .70, .43, _stone, id: id);
      b.vessel(0, 0, .51, .46, .19, _ink, _ink, id: id, wall: .14, sides: 32);
      _rod(b, id, const V3(0, .35, .32), const V3(0, .58, .32), .14, _glass);
      break;
    case 130:
      b.vessel(0, 0, .08, .65, .25, _ink, _ink, id: id, wall: .28, sides: 40);
      for (var i = 0; i < 24; i++) {
        final a = i * math.pi / 12;
        _rod(
          b,
          id,
          V3(.37 * math.cos(a), .37 * math.sin(a), .34),
          V3(.64 * math.cos(a), .64 * math.sin(a), .34),
          .015,
          _stone,
        );
      }
      break;
    case 131:
      for (var i = 0; i < 3; i++) {
        final x = -.68 + i * .62;
        b.box(x, -.05, .08, .58, .10, .70, _white, id: id);
        b.box(x + .09, .055, .21, .40, .02, .44, _glass, id: id);
      }
      break;
    case 132:
      _openBook(b, id, s: 1.05);
      for (final x in [-.39, .39])
        for (var i = 0; i < 2; i++) {
          {
            b.box(x - .19, -.32 + i * .36, .18, .38, .28, .025, _glass, id: id);
          }
        }
      break;
    case 133:
      b.box(-.72, -.05, .08, 1.44, .10, 1.10, _wall, id: id);
      for (var i = 0; i < 16; i++) {
        final a = i * 2.4, r = .12 + .025 * i;
        _oval(
          b,
          id,
          r * math.cos(a),
          .061,
          .64 + r * math.sin(a),
          .24,
          .020,
          .19,
          Color.lerp(_green, _glass, i / 16)!,
        );
      }
      break;
  }
}

MeshBuilder _craftMedia(String id, double t) {
  final b = MeshBuilder();
  if (id.startsWith('t124_')) {
    _hobbyModel(b, id, int.parse(id.split('_').last));
  } else {
    _electronicsModel(b, id, t);
  }
  return b;
}

String? craftMediaStudyNote(String id) => craftMediaIds.contains(id)
    ? 'Simplified original learning model; equipment and craft materials vary. The media controls demonstrate vocabulary, not actual device operation.'
    : null;

const compositionIds = <String>{
  't085_01',
  't085_03',
  't085_04',
  't085_05',
  't085_06',
  't085_09',
  't085_012',
  't085_0B',
  't085_0C',
  't085_0D',
};
const schoolSubjectIds = <String>{
  't092_01',
  't092_02',
  't092_03',
  't092_04',
  't092_06',
  't092_07',
  't092_08',
  't092_09',
  't092_010',
  't092_011',
  't092_012',
};
const partyIds = <String>{
  't128_0A',
  't128_0B',
  't128_0C',
  't128_0D',
  't128_0E',
  't128_0F',
  't128_0G',
  't128_0H',
  't128_0I',
  't128_0J',
  't128_0K',
  't128_0L',
};
const learningCelebrationIds = <String>{
  ...compositionIds,
  ...schoolSubjectIds,
  ...partyIds,
};
const learningCelebrationActionIds = <String>{
  't085_0B',
  't085_0C',
  't085_0D',
  't128_0A',
  't128_0B',
  't128_0C',
  't128_0D',
  't128_0E',
  't128_0F',
  't128_0G',
  't128_0H',
  't128_0I',
  't128_0J',
  't128_0K',
  't128_0L',
};
bool hasLearningCelebrationAction(String id) =>
    learningCelebrationActionIds.contains(id);
List<MeshFace> learningCelebrationFaces(String id) =>
    learningCelebrationIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_learningCelebration(id, .35).faces),
      )
    : const [];
List<MeshFace> learningCelebrationActionFaces(String id, double t) =>
    hasLearningCelebrationAction(id)
    ? List.unmodifiable(
        _learningCelebration(
          id,
          t.isFinite ? t.clamp(0.0, 1.0).toDouble() : 0.0,
        ).faces,
      )
    : const [];
void _lessonPencil(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double s = 1,
}) {
  _rod(
    b,
    id,
    V3(x, y, z),
    V3(x + .65 * s, y + .30 * s, z + .09 * s),
    .033 * s,
    _gold,
  );
  _rod(
    b,
    id,
    V3(x + .65 * s, y + .30 * s, z + .09 * s),
    V3(x + .75 * s, y + .35 * s, z + .10 * s),
    .020 * s,
    _wood,
  );
  _oval(
    b,
    id,
    x + .75 * s,
    y + .35 * s,
    z + .10 * s,
    .017 * s,
    .016 * s,
    .016 * s,
    _ink,
  );
}

void _lessonWriting(MeshBuilder b, String id, int n, {double t = .35}) {
  b.box(-.70, -.85, .08, 1.40, 1.70, .06, _white, id: id);
  b.box(-.55, -.72, .14, .015, 1.44, .008, _red, id: id);
  for (var i = 0; i < 8; i++) {
    final y = -.57 + i * .16;
    final w = i == 0
        ? .72
        : i % 3 == 0
        ? .92
        : 1.05;
    b.box(
      -.49 + (i == 3 || i == 6 ? .09 : 0),
      y,
      .15,
      w,
      .038,
      .013,
      (n == 3 && i == 0) || (n == 4 && i == 2) || (n == 5 && i >= 3 && i <= 5)
          ? _gold
          : _stone,
      id: id,
    );
  }
  if (n == 1) _lessonPencil(b, id, -.13, .38, .22, s: 1.0);
  if (n == 13) {
    _studyLine(
      b,
      id,
      -.32 + t * .30,
      -.24,
      .08 + t * .30,
      -.18,
      c: _red,
      r: .014,
      z: .19,
    );
    _lessonPencil(b, id, -.30 + t * .30, -.37, .20, s: .60);
  }
  if (n == 14) {
    _paper(b, id, .92, 0, .20, w: .44, h: .48, lines: 3);
    _studyLine(b, id, -.25, .22, .30, .22, c: _green, z: .19);
    _oval(b, id, .92, .10, .30 + .30 * t, .09, .045, .045, _green);
  }
  if (n == 15) {
    b.box(
      -.68 + t * .50,
      -.82 + t * .34,
      .17,
      1.12,
      1.44,
      .035,
      _white,
      id: id,
    );
    for (var i = 0; i < 7; i++) {
      b.box(
        -.56 + t * .50,
        -.70 + t * .34 + i * .17,
        .21,
        .78,
        .029,
        .009,
        _navy,
        id: id,
      );
    }
    _lessonPencil(b, id, .19 + t * .22, .30, .25, s: .65);
  }
}

void _lessonPunctuation(MeshBuilder b, String id, int n) {
  b.box(-.58, -.56, .08, 1.16, 1.12, .09, _white, id: id);
  if (n == 6) {
    _oval(b, id, 0, 0, .24, .095, .095, .06, _ink);
  } else if (n == 12) {
    for (final y in [-.20, .20]) {
      _oval(b, id, 0, y, .24, .095, .095, .06, _ink);
    }
  } else
    for (final x in [-.23, .18]) {
      _oval(b, id, x, .20, .24, .11, .11, .06, _ink);
      _rod(b, id, V3(x + .07, .17, .24), V3(x - .03, -.08, .24), .048, _ink);
    }
}

void _lessonChart(MeshBuilder b, String id, {bool economy = false}) {
  b.box(-.69, -.05, .20, 1.38, .10, 1.18, _white, id: id);
  for (var i = 0; i < 4; i++) {
    b.box(
      -.51 + i * .25,
      .057,
      .34,
      .16,
      .024,
      .16 + (economy ? (3 - i) * .17 : i * .17),
      [_navy, _green, _gold, _red][i],
      id: id,
    );
  }
  _rod(b, id, const V3(-.57, .09, .31), const V3(.55, .09, .31), .014, _ink);
  _rod(b, id, const V3(-.57, .09, .31), const V3(-.57, .09, 1.20), .014, _ink);
}

void _lessonLetter(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  int n,
) {
  final strokes = n == 0
      ? [
          [0.0, 0.0, .12, .32],
          [.12, .32, .24, 0.0],
          [.05, .14, .19, .14],
        ]
      : n == 1
      ? [
          [0.0, 0.0, 0.0, .32],
          [0.0, .32, .18, .32],
          [.18, .32, .24, .24],
          [.24, .24, 0.0, .16],
          [0.0, .16, .24, .10],
          [.24, .10, .18, 0.0],
          [.18, 0.0, 0.0, 0.0],
        ]
      : [
          [0.0, .32, .24, .32],
          [0.0, .32, 0.0, 0.0],
          [0.0, 0.0, .24, 0.0],
        ];
  for (final s in strokes) {
    _rod(
      b,
      id,
      V3(x + s[0], y, z + s[1]),
      V3(x + s[2], y, z + s[3]),
      .022,
      _navy,
    );
  }
}

void _lessonSubjects(MeshBuilder b, String id, int n) {
  switch (n) {
    case 1:
      _craftEasel(b, id, true);
      _lessonPencil(b, id, -.66, .39, .22, s: .68);
      break;
    case 2:
      _desk(b, id);
      _lessonChart(b, id);
      _officeKeys(b, id, x: .42, y: .48, z: .89, cols: 4, rows: 4, s: .65);
      break;
    case 3:
      _ground(b, id);
      for (var i = 0; i < 3; i++) {
        final x = -.79 + i * .79;
        _person(b, id, x, 0, s: .89, c: _navy);
        b.box(x - .20, .14, .65, .40, .055, .26, _white, id: id);
        _oval(b, id, x, .13, 1.23, .045, .03, .044, _ink);
      }
      break;
    case 4:
      _computer(b, id, 0, 0, .08, s: 1.10);
      _officeKeys(b, id, z: .08, y: .50, cols: 8, rows: 3, s: .85);
      break;
    case 6:
      _lessonChart(b, id, economy: true);
      _cash(b, id, -.64, .30, .09, s: .70);
      break;
    case 7:
    case 8:
      b.box(-.77, -.08, .18, 1.54, .16, 1.13, _white, id: id);
      if (n == 7) {
        for (var i = 0; i < 3; i++) {
          _lessonLetter(b, id, -.53 + i * .40, .095, .80, i);
        }
        _person(b, id, -.91, .44, s: .70, c: _green);
      } else {
        for (var i = 0; i < 3; i++) {
          _lessonLetter(b, id, -.53 + i * .40, .095, .80, 2 - i);
        }
        for (var i = 0; i < 3; i++) {
          final x = -.48 + i * .40;
          _rod(b, id, V3(x, .095, .40), V3(x + .22, .095, .40), .023, _green);
          _rod(
            b,
            id,
            V3(x + .11, .095, .30),
            V3(x + .11, .095, .56),
            .023,
            _green,
          );
        }
        _person(b, id, .95, .38, s: .70, c: _purple);
      }
      break;
    case 9:
      _desk(b, id);
      _cup(b, id, -.42, 0, .89);
      _craftYarn(b, id);
      _officePage(b, id, .42, .16, .89, w: .51, d: .42);
      break;
    case 10:
      _desk(b, id, c: _stone);
      final p = MeshBuilder();
      _toolHandle(p, id, h: .65);
      _rod(p, id, const V3(-.26, 0, .65), const V3(.26, 0, .65), .095, _stone);
      _place(b, p, id, -.42, .20, .89, s: .58);
      b.box(.11, -.19, .89, .60, .48, .11, _wood, id: id);
      break;
    case 11:
      _ground(b, id, c: _green);
      _person(b, id, -.50, 0, s: 1.10, c: _red);
      final p = MeshBuilder();
      _sportBall(p, id, 4);
      _place(b, p, id, .51, .29, .08, s: .43);
      break;
    case 12:
      _ground(b, id);
      b.box(-1.24, -.55, .08, 2.48, .20, 1.52, _red, id: id);
      for (final x in [-1.03, 1.03]) {
        b.box(x - .18, -.39, .08, .36, .22, 1.52, _purple, id: id);
      }
      _person(b, id, 0, 0, s: .95, c: _gold);
      break;
  }
}

void _partyGift(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double s = 1,
  double lift = 0,
  Color c = _navy,
  bool wrap = true,
}) {
  b.box(x - .34 * s, y - .30 * s, z, .68 * s, .60 * s, .55 * s, c, id: id);
  b.box(
    x - .36 * s,
    y - .32 * s,
    z + .55 * s + lift,
    .72 * s,
    .64 * s,
    .08 * s,
    c,
    id: id,
  );
  if (wrap) {
    b.box(
      x - .07 * s,
      y + .304 * s,
      z,
      .14 * s,
      .014 * s,
      .55 * s,
      _gold,
      id: id,
    );
    b.box(
      x - .07 * s,
      y - .32 * s,
      z + .63 * s + lift,
      .14 * s,
      .64 * s,
      .018 * s,
      _gold,
      id: id,
    );
    for (final q in [-1.0, 1.0]) {
      _oval(
        b,
        id,
        x + q * .15 * s,
        y,
        z + .70 * s + lift,
        .15 * s,
        .09 * s,
        .06 * s,
        _gold,
      );
    }
  }
}

void _partyCake(MeshBuilder b, String id, double t, int mode) {
  b.cylinder(0, 0, .08, .58, .065, _white, id: id, sides: 40);
  b.cylinder(0, 0, .145, .49, .39, _wood, id: id, sides: 36);
  b.cylinder(0, 0, .54, .50, .09, _pink, id: id, sides: 36);
  for (var i = 0; i < 5; i++) {
    final a = i * math.pi * 2 / 5, x = .27 * math.cos(a), y = .27 * math.sin(a);
    b.cylinder(
      x,
      y,
      .63,
      .030,
      .24,
      [_gold, _navy, _green, _red, _purple][i],
      id: id,
      sides: 12,
    );
    final flame = mode == 0
        ? i <= t * 5
        : mode == 1
        ? true
        : i >= t * 5;
    if (flame) {
      _oval(
        b,
        id,
        x,
        y,
        .92 + .025 * math.sin(i + t * 6),
        .035,
        .035,
        .070,
        _gold,
      );
    }
  }
}

void _partyBalloon(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  Color c,
) {
  _oval(b, id, x, y, z, .19, .18, .25, c);
  _rod(b, id, V3(x, y, z - .26), V3(x + .09, y, z - .70), .009, _stone);
}

void _partyDoor(MeshBuilder b, String id, double t) {
  b.box(-.75, -.25, .08, 1.50, .15, 1.64, _wall, id: id);
  b.box(-.50, -.08, .08, 1.0, .05, 1.42, _ink, id: id);
  final a = t * math.pi * .37;
  V3 pt(double u, double z) =>
      V3(-.50 + u * math.cos(a), -.02 + u * math.sin(a), z);
  b.face([pt(0, .08), pt(1, .08), pt(1, 1.5), pt(0, 1.5)], _wood, id: id);
  b.face([pt(0, .08), pt(0, 1.5), pt(1, 1.5), pt(1, .08)], _wood, id: id);
  final p = pt(.87, .79);
  _oval(b, id, p.x, p.y + .03, p.z, .045, .045, .045, _gold);
}

void _partyModel(MeshBuilder b, String id, double t) {
  final n = id.codeUnitAt(id.length - 1) - 65;
  switch (n) {
    case 0:
      _desk(b, id);
      _officePage(b, id, 0, .08, .89, w: 1.08, d: .72);
      _lessonPencil(b, id, -.38 + .5 * t, .12, .92, s: .66);
      break;
    case 1:
      _person(b, id, -.60, 0, s: 1.0);
      _person(b, id, .63, 0, s: .91, c: _green);
      final p = MeshBuilder();
      _envelope(p, id, 0, 0, .05);
      _place(b, p, id, -.24 + .49 * t, .20, .82, s: .46);
      break;
    case 2:
      _ground(b, id);
      b.box(-1.24, -.74, .08, 2.48, .15, 1.52, _wall, id: id);
      for (var i = 0; i < 5; i++) {
        final x = -1.0 + i * .50;
        _partyBalloon(
          b,
          id,
          x,
          -.48,
          1.25 + .15 * math.sin(t * 3 + i),
          [_red, _gold, _navy, _pink, _green][i],
        );
      }
      break;
    case 3:
      _partyGift(b, id, 0, 0, .08, wrap: t > .30);
      b.box(
        -.67 + (1 - t) * .36,
        -.49,
        .08,
        .26 + .23 * t,
        .98,
        .025,
        _gold,
        id: id,
      );
      break;
    case 4:
      _ground(b, id);
      _partyDoor(b, id, 0);
      _person(b, id, -.98 + .52 * t, -.38, s: .82, c: _pink);
      break;
    case 5:
      _partyDoor(b, id, t);
      _person(b, id, .94, 0, s: .87, c: _green);
      break;
    case 6:
      _ground(b, id);
      for (var i = 0; i < 3; i++) {
        final x = -.81 + i * .81;
        _person(b, id, x, 0, s: .87, c: [_red, _navy, _green][i]);
        for (final q in [-1.0, 1.0]) {
          _rod(
            b,
            id,
            V3(x + q * .12, .08, .86),
            V3(x + q * (.25 + .11 * t), .08, 1.14 + .23 * t),
            .040,
            [_red, _navy, _green][i],
          );
        }
      }
      break;
    case 7:
      _partyCake(b, id, t, 0);
      break;
    case 8:
      _partyCake(b, id, t, 1);
      for (var i = 0; i < 3; i++) {
        final x = -.88 + i * .88;
        _person(b, id, x, -.66, s: .66, c: _navy);
        _oval(
          b,
          id,
          x,
          .10,
          1.20 + .15 * math.sin(t * 6 + i),
          .05,
          .045,
          .06,
          _gold,
        );
      }
      break;
    case 9:
      _partyCake(b, id, t, 1);
      _person(b, id, 0, -.74, s: .83, c: _pink);
      for (var i = 0; i < 3; i++) {
        _oval(
          b,
          id,
          .35 + i * .12,
          0,
          1.37 + i * .13 + .10 * t,
          .06,
          .045,
          .05,
          _white,
        );
      }
      break;
    case 10:
      _partyCake(b, id, t, 2);
      _person(b, id, 0, -.72, s: .76, c: _green);
      for (var i = 0; i < 3; i++) {
        _rod(
          b,
          id,
          V3(-.12 + i * .12, -.55, 1.04),
          V3(-.12 + i * .12, -.20 + .18 * t, .91),
          .012,
          _glass,
        );
      }
      break;
    case 11:
      _partyGift(b, id, 0, 0, .08, lift: .46 * t, wrap: true, c: _red);
      _oval(b, id, 0, 0, .49 + .20 * t, .16, .14, .18, _gold);
      break;
  }
}

MeshBuilder _learningCelebration(String id, double t) {
  final b = MeshBuilder();
  if (id.startsWith('t128_')) {
    _partyModel(b, id, t);
  } else if (id.startsWith('t092_'))
    _lessonSubjects(b, id, int.parse(id.split('_').last));
  else {
    final suffix = id.split('_').last;
    final n = suffix == '0B'
        ? 13
        : suffix == '0C'
        ? 14
        : suffix == '0D'
        ? 15
        : int.parse(suffix);
    if (n == 6 || n == 9 || n == 12) {
      _lessonPunctuation(b, id, n);
    } else {
      _lessonWriting(b, id, n, t: t);
    }
  }
  return b;
}

String? learningCelebrationStudyNote(String id) =>
    learningCelebrationIds.contains(id)
    ? 'Original contextual vocabulary study model. Writing lines and school examples are schematic; party scenes illustrate the named actions.'
    : null;

const marineAnimalIds = <String>{
  't099_04',
  't099_05',
  't099_010',
  't099_011',
  't099_012',
  't099_013',
  't099_014',
  't099_015',
  't099_016',
  't099_017',
  't099_018',
  't099_019',
  't099_020',
  't099_021',
  't099_022',
  't099_023',
  't099_024',
  't099_129',
  't099_130',
  't099_131',
  't099_132',
  't099_133',
  't099_134',
  't099_135',
};
const birdInsectIds = <String>{
  't100_02',
  't100_03',
  't100_05',
  't100_06',
  't100_07',
  't100_08',
  't100_09',
  't100_010',
  't100_011',
  't100_012',
  't100_013',
  't100_014',
  't100_015',
  't100_016',
  't100_017',
  't100_018',
  't100_019',
  't100_022',
  't100_023',
  't100_026',
  't100_027',
  't100_030',
  't100_031',
};
const domesticAnimalIds = <String>{
  't101_01',
  't101_02',
  't101_03',
  't101_04',
  't101_05',
  't101_06',
  't101_07',
  't101_08',
  't101_09',
  't101_010',
  't101_011',
  't101_012',
  't101_013',
  't101_015',
  't101_016',
  't101_017',
  't101_018',
  't101_019',
  't101_020',
  't101_021',
  't101_022',
};
const wildMammalIds = <String>{
  't102_01',
  't102_02',
  't102_03',
  't102_05',
  't102_06',
  't102_07',
  't102_08',
  't102_09',
  't102_010',
  't102_011',
  't102_012',
  't102_013',
  't102_014',
  't102_015',
  't102_124',
  't102_125',
  't102_126',
  't102_127',
  't102_128',
  't102_129',
  't102_130',
  't102_131',
  't102_132',
  't102_133',
  't102_134',
  't102_135',
  't102_136',
  't102_137',
  't102_138',
  't102_139',
  't102_140',
  't102_141',
  't102_142',
  't102_143',
  't102_144',
  't102_145',
  't102_146',
};
const animalStudyIds = <String>{
  ...marineAnimalIds,
  ...birdInsectIds,
  ...domesticAnimalIds,
  ...wildMammalIds,
};
List<MeshFace> animalStudyFaces(String id) => animalStudyIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_animalStudy(id).faces),
      )
    : const [];
const _fur = Color(0xff96735a),
    _tan = Color(0xffd7ae79),
    _grayAnimal = Color(0xff899299);
void _animalEye(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double s,
) {
  _oval(b, id, x, y, z, .043 * s, .027 * s, .045 * s, _ink);
  _oval(
    b,
    id,
    x + .012 * s,
    y + .024 * s,
    z + .013 * s,
    .011 * s,
    .008 * s,
    .012 * s,
    _white,
  );
}

void _animalFin(MeshBuilder b, String id, List<V3> p, Color c) {
  b.face(p, c, id: id);
  b.face(p.reversed.toList(), c, id: id);
}

void _fishStudy(
  MeshBuilder b,
  String id, {
  double length = .65,
  double depth = .22,
  double tall = .32,
  Color c = _silverCity,
  bool sword = false,
  bool flat = false,
  bool mammal = false,
  bool porpoise = false,
}) {
  _oval(b, id, 0, 0, .60, length, depth, tall, c);
  _oval(b, id, length * .69, 0, .61, length * .32, depth * .80, tall * .66, c);
  _animalEye(b, id, length * .73, depth * .73, .69, .85);
  _animalFin(b, id, [
    V3(-length * .75, 0, .61),
    V3(-length * 1.42, flat ? .38 : 0, .61 + tall),
    V3(-length * 1.23, 0, .61),
    V3(-length * 1.42, flat ? -.38 : 0, .61 - tall),
  ], c);
  if (mammal) {
    _animalFin(b, id, [
      V3(-length * .81, 0, .60),
      V3(-length * 1.31, .44, .63),
      V3(-length * 1.22, 0, .60),
      V3(-length * 1.31, -.44, .63),
    ], c);
  }
  _animalFin(b, id, [
    V3(-.22, 0, .60 + tall * .75),
    V3(-.12, 0, .60 + tall * (porpoise ? 1.20 : 1.70)),
    V3(.20, 0, .60 + tall * .85),
  ], c);
  for (final q in [-1.0, 1.0]) {
    _animalFin(b, id, [
      V3(.17, q * depth * .64, .57),
      V3(-.20, q * (depth + .28), .38),
      V3(-.20, q * depth, .54),
    ], c);
  }
  if (sword) {
    _rod(
      b,
      id,
      V3(length * .95, 0, .61),
      V3(length * 1.67, 0, .61),
      .026,
      _silverCity,
    );
  }
}

void _animalTentacles(MeshBuilder b, String id, int n) {
  final jelly = n == 14,
      squid = n == 10,
      c = jelly
          ? _glass
          : squid
          ? _pink
          : _purple;
  _oval(
    b,
    id,
    0,
    0,
    .97,
    .42,
    .40,
    jelly
        ? .27
        : squid
        ? .56
        : .38,
    c,
  );
  if (!jelly) _animalEye(b, id, .20, .35, .94, 1.3);
  final count = squid ? 10 : 8;
  for (var i = 0; i < count; i++) {
    final a = i * math.pi * 2 / count;
    for (var j = 0; j < 12; j++) {
      V3 p(int k) {
        final t = k / 12, r = .20 + (jelly ? .10 : .63) * t;
        return V3(
          r * math.cos(a + .35 * math.sin(t * 4)),
          r * math.sin(a + .35 * math.sin(t * 4)),
          .75 - (jelly ? .66 : .52) * t,
        );
      }

      _rod(b, id, p(j), p(j + 1), (jelly ? .019 : .078) * (1 - j / 15), c);
    }
  }
}

void _marineStudy(MeshBuilder b, String id, int n) {
  switch (n) {
    case 4:
    case 10:
    case 14:
      _animalTentacles(b, id, n);
      break;
    case 5:
    case 22:
      for (var i = 0; i < 30; i++) {
        V3 p(int k) {
          final t = k / 30;
          return V3(
            -.93 + 1.86 * t,
            .23 * math.sin(t * math.pi * 3),
            .28 + .10 * math.sin(t * math.pi * 2),
          );
        }

        _rod(
          b,
          id,
          p(i),
          p(i + 1),
          n == 5 ? .105 : .055,
          n == 5 ? _grayAnimal : _pink,
        );
      }
      if (n == 5) {
        _animalEye(b, id, .91, .12, .32, .65);
      } else {
        b.vessel(
          0,
          0,
          .23,
          .07,
          .12,
          _tan,
          _pink,
          id: id,
          wall: .018,
          sides: 16,
        );
      }
      break;
    case 11:
    case 12:
    case 13:
      _fishStudy(
        b,
        id,
        length: n == 12 ? .80 : .64,
        depth: n == 13 ? .11 : .24,
        tall: n == 13 ? .22 : .34,
        c: n == 11 ? _green : _silverCity,
        sword: n == 12,
        flat: n == 13,
      );
      break;
    case 15:
      foodPrism(
        b,
        id,
        [
          for (var i = 0; i < 10; i++)
            Offset(
              (i.isEven ? .76 : .28) * math.cos(i * math.pi / 5),
              (i.isEven ? .76 : .28) * math.sin(i * math.pi / 5),
            ),
        ],
        .08,
        .15,
        _red,
      );
      for (var i = 0; i < 5; i++) {
        _oval(
          b,
          id,
          .42 * math.cos(i * math.pi * 2 / 5),
          .42 * math.sin(i * math.pi * 2 / 5),
          .25,
          .046,
          .046,
          .032,
          _gold,
        );
      }
      break;
    case 16:
      _oval(b, id, 0, 0, .39, .43, .32, .22, _red);
      for (final q in [-1.0, 1.0]) {
        for (var i = 0; i < 4; i++) {
          _rod(
            b,
            id,
            V3(q * .28, -.24 + i * .16, .38),
            V3(q * .62, -.35 + i * .20, .13),
            .044,
            _red,
          );
        }
        _rod(b, id, V3(q * .31, .23, .37), V3(q * .65, .45, .42), .06, _red);
        _oval(b, id, q * .70, .49, .42, .18, .12, .10, _red);
        _animalEye(b, id, q * .16, .29, .55, .9);
      }
      break;
    case 17:
    case 18:
      for (final q in [-1.0, 1.0]) {
        _oval(
          b,
          id,
          q * .10,
          0,
          .36,
          n == 17 ? .25 : .43,
          n == 17 ? .59 : .45,
          .17,
          n == 17 ? _ink : _pink,
        );
      }
      for (var i = 0; i < 13; i++) {
        final a = -1.2 + i * .20;
        _rod(
          b,
          id,
          const V3(0, -.32, .34),
          V3(.42 * math.sin(a), .43, .48),
          .021,
          _tan,
        );
      }
      break;
    case 19:
      for (var i = 0; i < 9; i++) {
        final a = i * .24;
        _oval(
          b,
          id,
          .51 * math.sin(a) - .30,
          0,
          .28 + .39 * math.cos(a),
          .13 - i * .006,
          .14 - i * .006,
          .12,
          _pink,
        );
      }
      for (final q in [-1.0, 1.0]) {
        _rod(b, id, const V3(-.30, 0, .66), V3(-.80, q * .21, .96), .012, _red);
      }
      break;
    case 20:
      _oval(b, id, 0, 0, .58, .43, .43, .43, _purple);
      for (var j = 1; j < 7; j++)
        for (var i = 0; i < 12; i++) {
          final a = i * math.pi / 6, h = j * math.pi / 7;
          V3 p(double r) => V3(
            r * math.sin(h) * math.cos(a),
            r * math.sin(h) * math.sin(a),
            .58 + r * math.cos(h),
          );
          _rod(b, id, p(.41), p(.63), .017, _ink);
        }
      break;
    case 21:
      b.cylinder(0, 0, .08, .30, .39, _pink, id: id, sides: 28);
      for (var i = 0; i < 24; i++) {
        final a = i * 2.399, r = .14 + (i % 4) * .07;
        _rod(
          b,
          id,
          V3(r * math.cos(a), r * math.sin(a), .47),
          V3(
            (r + .17) * math.cos(a),
            (r + .17) * math.sin(a),
            .75 + .07 * math.sin(i),
          ),
          .032,
          _pink,
        );
      }
      break;
    case 23:
      for (var i = 0; i < 17; i++) {
        final a = i * .20;
        _oval(
          b,
          id,
          .23 * math.sin(a),
          0,
          .42 + .41 * math.cos(a),
          .10,
          .10,
          .105,
          _gold,
        );
      }
      _oval(b, id, .14, 0, .94, .18, .13, .20, _gold);
      _rod(b, id, const V3(.20, 0, .92), const V3(.48, 0, .88), .075, _gold);
      _animalEye(b, id, .23, .13, 1.00, .8);
      break;
    case 24:
      _oval(b, id, 0, 0, .17, .63, .23, .11, _tan);
      _oval(b, id, -.13, 0, .49, .36, .25, .36, _wood);
      for (var i = 0; i < 35; i++) {
        final a = i * .28, r = .32 * (1 - i / 38);
        _rod(
          b,
          id,
          V3(-.13 + r * math.cos(a), .25, .49 + r * math.sin(a)),
          V3(-.13 + r * math.cos(a + .28), .25, .49 + r * math.sin(a + .28)),
          .014,
          _gold,
        );
      }
      for (final q in [-1.0, 1.0]) {
        _rod(b, id, V3(.47, q * .08, .23), V3(.63, q * .14, .48), .018, _tan);
      }
      break;
    case 129:
    case 130:
    case 131:
      _fishStudy(
        b,
        id,
        length: n == 129 ? .93 : .70,
        depth: n == 129 ? .35 : .21,
        tall: n == 129 ? .43 : .23,
        c: n == 129 ? _navy : _grayAnimal,
        mammal: true,
        porpoise: n == 131,
      );
      if (n == 130) {
        _rod(
          b,
          id,
          const V3(.61, 0, .60),
          const V3(.93, 0, .60),
          .11,
          _grayAnimal,
        );
      }
      break;
    case 132:
    case 133:
    case 134:
    case 135:
      final c = n == 132
          ? _fur
          : n == 135
          ? _wood
          : _grayAnimal;
      _oval(b, id, 0, 0, .46, n == 135 ? .68 : .72, .32, .31, c);
      _oval(b, id, .53, 0, .66, .29, .24, .27, c);
      _animalEye(b, id, .65, .22, .73, 1);
      for (final q in [-1.0, 1.0]) {
        _animalFin(b, id, [
          V3(.20, q * .23, .43),
          V3(-.15, q * .57, .12),
          V3(-.28, q * .27, .43),
        ], c);
      }
      if (n == 132)
        for (final q in [-1.0, 1.0]) {
          _rod(
            b,
            id,
            V3(.73, q * .12, .60),
            V3(.77, q * .12, .15),
            .055,
            _white,
          );
        }
      if (n == 134)
        for (final q in [-1.0, 1.0]) {
          _oval(b, id, .44, q * .22, .77, .065, .06, .10, c);
        }
      if (n == 135) {
        _rod(b, id, const V3(-.55, 0, .43), const V3(-1.04, 0, .19), .11, c);
      } else
        for (final q in [-1.0, 1.0]) {
          {
            _animalFin(b, id, [
              const V3(-.56, 0, .36),
              V3(-1.03, q * .28, .15),
              const V3(-.83, 0, .23),
            ], c);
          }
        }
      break;
  }
}

void _birdStudy(MeshBuilder b, String id, int n, {bool domestic = false}) {
  final c = domestic
      ? (n == 6 ? _red : _tan)
      : n == 7
      ? _navy
      : n == 17
      ? _fur
      : n == 12
      ? _ink
      : n == 15
      ? _green
      : n == 14
      ? _white
      : n == 6
      ? _fur
      : n == 10
      ? _wood
      : n == 11
      ? _green
      : n == 8
      ? _tan
      : n == 13
      ? _white
      : n == 16
      ? _grayAnimal
      : n == 9
      ? _ink
      : _grayAnimal;
  final h = n == 12 ? .69 : .55,
      headZ = n == 14
          ? 1.35
          : n == 12
          ? 1.19
          : .90;
  _oval(b, id, 0, 0, h, .38, .27, .39, c);
  if (n == 12) _oval(b, id, .08, .23, .66, .25, .09, .31, _white);
  if (n == 14) {
    _rod(b, id, const V3(.25, 0, .68), V3(.37, 0, headZ), .10, _white);
  }
  _oval(b, id, .30, 0, headZ, .19, .17, .18, c);
  _animalEye(b, id, .36, .16, headZ + .04, 1);
  if (n == 13 && !domestic) {
    _oval(b, id, .49, 0, headZ - .04, .14, .10, .05, _gold);
    _oval(b, id, .29, 0, headZ, .20, .17, .18, _green);
  }
  if (n == 10 && !domestic) _oval(b, id, .30, 0, headZ, .20, .17, .19, _white);
  if (n == 16 && !domestic) _oval(b, id, .25, .12, .77, .12, .06, .15, _purple);
  if (n == 6 && !domestic) _animalEye(b, id, .39, -.15, headZ + .04, 1.35);
  _animalFin(b, id, [
    V3(.44, -.085, headZ),
    V3(.44, .085, headZ),
    V3(n == 11 ? .94 : .61, 0, headZ - .05),
  ], _gold);
  for (final q in [-1.0, 1.0]) {
    _oval(b, id, -.07, q * .24, h, .29, .065, .22, n == 7 ? _glass : c);
    _rod(b, id, V3(q * .11, 0, .30), V3(q * .11, 0, .10), .028, _gold);
    for (var i = 0; i < 3; i++) {
      _rod(
        b,
        id,
        V3(q * .11, 0, .10),
        V3(q * .11 + .08, .13 + (i - 1) * .055, .08),
        .014,
        _gold,
      );
    }
  }
  if (n == 15) {
    for (var i = 0; i < 11; i++) {
      final a = -1.20 + i * .24;
      _rod(
        b,
        id,
        const V3(-.28, 0, .55),
        V3(-.45, .83 * math.sin(a), .67 + .86 * math.cos(a)),
        .037,
        _green,
      );
      _oval(
        b,
        id,
        -.45,
        .83 * math.sin(a),
        .67 + .86 * math.cos(a),
        .07,
        .07,
        .12,
        _navy,
      );
    }
  } else
    for (var i = 0; i < (domestic && n == 6 ? 5 : 3); i++) {
      {
        _animalFin(b, id, [
          const V3(-.26, 0, .60),
          V3(-.79, (i - 1) * .11, .75 + (domestic && n == 6 ? .14 * i : 0)),
          V3(-.53, (i - 1) * .11, .46),
        ], c);
      }
    }
  if (domestic && n == 5) {
    _oval(b, id, 0, 0, .55, .43, .29, .37, _tan);
    _oval(b, id, .31, 0, headZ + .18, .10, .045, .07, _red);
    _oval(b, id, .44, 0, headZ - .12, .065, .060, .08, _red);
  }
  if (domestic && n == 6)
    for (var i = 0; i < 3; i++) {
      _oval(b, id, .24 + i * .08, 0, headZ + .20, .055, .05, .10, _red);
    }
  if (n == 17 && !domestic) _oval(b, id, .23, .23, .55, .21, .07, .25, _red);
  if (n == 9 && !domestic) {
    _oval(b, id, .30, 0, headZ + .17, .13, .12, .055, _red);
  }
}

void _insectStudy(MeshBuilder b, String id, int n) {
  final spider = n == 30 || n == 31,
      c = n == 27
          ? _red
          : n == 26
          ? _tan
          : n == 18
          ? _gold
          : _ink;
  _oval(b, id, -.22, 0, .38, .31, .23, .22, c);
  _oval(b, id, .14, 0, .37, .19, .16, .17, c);
  _oval(b, id, .35, 0, .40, .12, .12, .11, _ink);
  for (final q in [-1.0, 1.0])
    for (var i = 0; i < (spider ? 4 : 3); i++) {
      final x = -.34 + i * .23;
      _rod(b, id, V3(x, q * .13, .38), V3(x - .07, q * .43, .33), .023, _ink);
      _rod(
        b,
        id,
        V3(x - .07, q * .43, .33),
        V3(x - .16, q * .64, .09),
        .018,
        _ink,
      );
    }
  if ([18, 22, 23, 26].contains(n))
    for (final q in [-1.0, 1.0]) {
      _animalFin(b, id, [
        const V3(.08, 0, .50),
        V3(-.33, q * .65, .55),
        V3(-.63, q * .40, .52),
        const V3(-.14, 0, .44),
      ], n == 22 ? _tan : _glass);
    }
  if (n == 26) {
    _oval(b, id, -.25, 0, .40, .29, .24, .23, _gold);
    for (var i = 0; i < 7; i++) {
      _rod(
        b,
        id,
        V3(-.36 + i * .04, .20, .40),
        V3(-.34 + i * .04, .17, .55),
        .012,
        _tan,
      );
    }
  }
  if (n == 27) {
    for (var i = 0; i < 5; i++) {
      _oval(
        b,
        id,
        -.39 + i * .08,
        (i.isEven ? -.10 : .10),
        .57,
        .036,
        .036,
        .018,
        _ink,
      );
    }
  }
  if (n == 18 || n == 26)
    for (var i = 0; i < 3; i++) {
      b.vessel(
        -.39 + i * .16,
        0,
        .35,
        .21,
        .025,
        _ink,
        _ink,
        id: id,
        wall: .018,
        sides: 20,
      );
    }
  if (n == 31) {
    for (var i = 0; i < 8; i++) {
      final a = i * .24;
      _oval(
        b,
        id,
        -.47 - .30 * math.sin(a),
        0,
        .38 + .55 * (1 - math.cos(a)),
        .09,
        .08,
        .08,
        _wood,
      );
    }
    for (final q in [-1.0, 1.0]) {
      _rod(b, id, V3(.32, q * .10, .40), V3(.60, q * .40, .45), .047, _wood);
      _oval(b, id, .68, q * .41, .45, .14, .08, .07, _wood);
    }
  }
  if (n == 23) {
    _rod(b, id, const V3(.40, 0, .40), const V3(.75, 0, .35), .012, _ink);
  }
}

void _birdInsectStudy(MeshBuilder b, String id, int n) {
  if (n == 2 || n == 5) {
    for (var i = 0; i < (n == 2 ? 9 : 1); i++) {
      final a = -.40 + i * .12;
      _animalFin(b, id, [
        const V3(-.45, 0, .15),
        V3(.70, .47 * math.sin(a), .17 + i * .055),
        V3(.38, .20, .14 + i * .045),
      ], _tan);
    }
    _rod(b, id, const V3(-.45, 0, .15), const V3(.70, 0, .20), .020, _wood);
  } else if (n == 3) {
    for (var i = 0; i < 7; i++) {
      _officeLoop(
        b,
        id,
        0,
        0,
        .09 + i * .038,
        .55 - i * .022,
        .49 - i * .019,
        .029,
        _wood,
      );
    }
    for (final x in [-.14, .14]) {
      _oval(b, id, x, 0, .36, .11, .11, .15, _white);
    }
  } else if (n >= 18)
    _insectStudy(b, id, n);
  else
    _birdStudy(b, id, n);
}

void _quadStudy(
  MeshBuilder b,
  String id, {
  Color c = _fur,
  double body = .62,
  double bulk = .31,
  double leg = .50,
  double neck = .16,
  double head = .23,
  double tail = .36,
  int ears = 0,
  int horn = 0,
  int pattern = 0,
  bool mane = false,
  bool trunk = false,
  bool hump = false,
  bool upright = false,
}) {
  final z = leg + bulk, headZ = z + neck;
  _oval(b, id, 0, 0, z, body, bulk * .72, bulk, c);
  _rod(b, id, V3(body * .70, 0, z), V3(body * .88, 0, headZ), head * .69, c);
  _oval(b, id, body * .91, 0, headZ, head, head * .78, head, c);
  _oval(
    b,
    id,
    body * .91 + head * .65,
    0,
    headZ - head * .22,
    head * .64,
    head * .65,
    head * .45,
    pattern == 3 ? _pink : _tan,
  );
  _animalEye(
    b,
    id,
    body * .91 + head * .22,
    head * .76,
    headZ + .045,
    .75 + head,
  );
  for (final x in [-body * .64, body * .63])
    for (final q in [-1.0, 1.0]) {
      _rod(
        b,
        id,
        V3(x, q * bulk * .48, z - bulk * .46),
        V3(x, q * bulk * .54, .13),
        bulk * .22,
        c,
      );
      _oval(
        b,
        id,
        x + .045,
        q * bulk * .54,
        .10,
        bulk * .24,
        bulk * .20,
        .085,
        _ink,
      );
    }
  for (final q in [-1.0, 1.0]) {
    if (ears == 2) {
      _rod(
        b,
        id,
        V3(body * .91, q * head * .55, headZ + head * .60),
        V3(body * .85, q * head * .67, headZ + head * 2.2),
        head * .30,
        c,
      );
    } else if (ears == 3)
      _oval(
        b,
        id,
        body * .78,
        q * head * .90,
        headZ,
        head * .45,
        head * .48,
        head * .75,
        c,
      );
    else
      _animalFin(b, id, [
        V3(body * .73, q * head * .45, headZ + head * .45),
        V3(body * .89, q * head * .70, headZ + head * (ears == 1 ? 1.55 : 1.0)),
        V3(body * 1.03, q * head * .48, headZ + head * .50),
      ], c);
    if (horn > 0) {
      _rod(
        b,
        id,
        V3(body * .85, q * head * .56, headZ + head * .72),
        V3(body * .77, q * head * (horn == 2 ? 1.7 : .80), headZ + head * 1.65),
        head * .17,
        _tan,
      );
    }
    if (horn == 2) {
      _rod(
        b,
        id,
        V3(body * .77, q * head * 1.50, headZ + head * 1.46),
        V3(body * .56, q * head * 2.1, headZ + head * 1.85),
        head * .13,
        _tan,
      );
    }
  }
  if (tail > 0) {
    _rod(
      b,
      id,
      V3(-body * .90, 0, z),
      V3(-body - tail * .55, 0, z + .12),
      bulk * .15,
      c,
    );
    _rod(
      b,
      id,
      V3(-body - tail * .55, 0, z + .12),
      V3(-body - tail, 0, z - .12),
      bulk * .13,
      c,
    );
  }
  if (mane)
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      _oval(
        b,
        id,
        body * .77,
        head * .95 * math.cos(a),
        headZ + head * .95 * math.sin(a),
        head * .49,
        head * .50,
        head * .50,
        _wood,
      );
    }
  if (hump) {
    _oval(
      b,
      id,
      -.13,
      0,
      z + bulk * .83,
      body * .45,
      bulk * .60,
      bulk * .80,
      c,
    );
  }
  if (trunk) {
    for (var i = 0; i < 8; i++) {
      _oval(
        b,
        id,
        body * .91 + head * .80 + .025 * i,
        0,
        headZ - .075 * i,
        head * .29,
        head * .31,
        head * .35,
        c,
      );
    }
  }
  if (pattern == 1 || pattern == 2 || pattern == 4)
    for (var i = 0; i < 8; i++) {
      final x = -body * .75 + i * body * .21, y = bulk * .66;
      if (pattern == 1) {
        _oval(b, id, x, y, z + .09 * math.sin(i), .07, .018, .07, _ink);
      } else {
        _rod(
          b,
          id,
          V3(x, y, z - .14),
          V3(x + .05, y, z + .15),
          pattern == 2 ? .029 : .043,
          _ink,
        );
      }
    }
  if (pattern == 5) _oval(b, id, 0, bulk * .72, z, .30, .025, .19, _white);
  if (upright) {
    _oval(
      b,
      id,
      body * .80,
      0,
      headZ + .08,
      head * .82,
      head * .70,
      head * .65,
      c,
    );
  }
}

void _rodentStudy(MeshBuilder b, String id, int n) {
  final c = n == 21
      ? _fur
      : n == 20
      ? _tan
      : n == 17
      ? _grayAnimal
      : n == 18
      ? _ink
      : _fur;
  _oval(b, id, 0, 0, .40, .48, .26, .31, c);
  _oval(b, id, .37, 0, .51, .24, .20, .22, c);
  _animalEye(b, id, .48, .19, .56, .85);
  for (final q in [-1.0, 1.0]) {
    _oval(b, id, .29, q * .15, .72, .095, .065, n == 13 ? .28 : .11, c);
    _oval(b, id, .20, q * .19, .12, .16, .12, .085, c);
  }
  if (n == 21 || n == 20) {
    _oval(b, id, -.61, 0, .80, .26, .20, .54, c);
  } else if (n == 17 || n == 18)
    _rod(
      b,
      id,
      const V3(-.44, 0, .26),
      V3(n == 18 ? -1.04 : -.85, .13, .15),
      .028,
      _pink,
    );
  else
    _oval(b, id, -.47, 0, .31, .12, .12, .13, _white);
  if (n == 22) {
    _oval(b, id, .12, 0, .69, .32, .23, .49, _fur);
    _oval(b, id, .34, 0, 1.03, .20, .18, .19, _fur);
    _animalEye(b, id, .43, .16, 1.07, .8);
  }
  if (n == 20)
    for (var i = 0; i < 3; i++) {
      _rod(
        b,
        id,
        V3(-.28 + i * .16, .25, .32),
        V3(-.28 + i * .16, .25, .58),
        .023,
        _ink,
      );
    }
}

void _domesticStudy(MeshBuilder b, String id, int n) {
  switch (n) {
    case 1:
      _quadStudy(b, id, c: _white, horn: 1, neck: .22, tail: .16);
      break;
    case 2:
      _quadStudy(b, id, c: _grayAnimal, leg: .64, ears: 2, neck: .32);
      break;
    case 3:
      _farmCow(b, id);
      break;
    case 4:
      _quadStudy(b, id, c: _wood, leg: .75, neck: .45, mane: true, tail: .55);
      break;
    case 5:
    case 6:
      _birdStudy(b, id, n, domestic: true);
      break;
    case 7:
      _quadStudy(b, id, c: _white, bulk: .37, leg: .35, tail: .12);
      for (var i = 0; i < 10; i++) {
        _oval(
          b,
          id,
          -.43 + i * .095,
          .17,
          .75 + .08 * math.sin(i),
          .14,
          .14,
          .14,
          _white,
        );
      }
      break;
    case 8:
      _quadStudy(
        b,
        id,
        c: _pink,
        bulk: .37,
        leg: .29,
        head: .26,
        pattern: 3,
        tail: .12,
      );
      break;
    case 9:
    case 10:
      _quadStudy(
        b,
        id,
        c: _tan,
        body: n == 9 ? .53 : .34,
        leg: n == 9 ? .35 : .23,
        bulk: n == 9 ? .22 : .19,
        head: n == 9 ? .18 : .20,
        ears: 1,
        tail: .43,
      );
      break;
    case 11:
    case 12:
      _quadStudy(
        b,
        id,
        c: _fur,
        body: n == 11 ? .60 : .36,
        leg: n == 11 ? .52 : .25,
        bulk: .25,
        ears: 3,
        head: n == 11 ? .23 : .21,
        tail: .30,
      );
      break;
    case 15:
      _birdStudy(b, id, 11);
      _oval(b, id, .27, 0, .99, .13, .13, .10, _gold);
      _animalFin(b, id, [
        const V3(-.23, 0, .53),
        const V3(-.98, 0, .26),
        const V3(-.64, .12, .50),
      ], _green);
      break;
    case 16:
      _fishStudy(b, id, length: .50, c: _gold);
      break;
    default:
      _rodentStudy(b, id, n);
  }
}

void _primateStudy(MeshBuilder b, String id, int n) {
  final c = n == 140
      ? _wood
      : n == 128 || n == 130
      ? _ink
      : n == 145
      ? _grayAnimal
      : _fur;
  _oval(b, id, 0, 0, .76, n == 130 ? .40 : .30, .26, .42, c);
  _oval(b, id, 0, 0, 1.31, .23, .21, .25, c);
  _oval(b, id, 0, .18, 1.30, .17, .07, .15, n == 145 ? _white : _tan);
  _animalEye(b, id, .075, .25, 1.35, 1);
  for (final q in [-1.0, 1.0]) {
    _rod(b, id, V3(q * .24, 0, .99), V3(q * .48, .07, .62), .085, c);
    _rod(b, id, V3(q * .48, .07, .62), V3(q * .49, .13, .28), .073, c);
    _rod(b, id, V3(q * .14, 0, .46), V3(q * .19, .13, .10), .10, c);
    _oval(b, id, q * .19, .20, .10, .13, .18, .08, c);
  }
  if (n == 127 || n == 132) {
    _rod(b, id, const V3(0, -.22, .61), const V3(-.48, -.32, .19), .039, c);
  }
  if (n == 145)
    for (final q in [-1.0, 1.0]) {
      _oval(b, id, q * .24, 0, 1.42, .14, .12, .15, c);
    }
  if (n == 132) _oval(b, id, 0, .25, 1.24, .10, .12, .08, _red);
}

void _wildStudy(MeshBuilder b, String id, int n) {
  switch (n) {
    case 1:
      _quadStudy(
        b,
        id,
        c: _fur,
        body: .72,
        leg: .80,
        neck: .42,
        horn: 2,
        head: .28,
      );
      break;
    case 2:
      _quadStudy(b, id, c: _tan, leg: .48, bulk: .27, tail: .57);
      break;
    case 3:
      _quadStudy(b, id, c: _fur, leg: .55, bulk: .20, ears: 1, tail: .43);
      break;
    case 5:
      _quadStudy(
        b,
        id,
        c: _grayAnimal,
        leg: .61,
        bulk: .26,
        ears: 1,
        tail: .37,
      );
      break;
    case 6:
      _quadStudy(
        b,
        id,
        c: _wood,
        bulk: .40,
        leg: .51,
        horn: 1,
        hump: true,
        tail: .19,
      );
      break;
    case 7:
      _oval(b, id, 0, 0, .65, .16, .13, .32, _ink);
      for (final q in [-1.0, 1.0]) {
        _animalFin(b, id, [
          const V3(0, 0, .85),
          V3(q * .90, 0, 1.05),
          V3(q * .76, 0, .52),
          V3(q * .53, 0, .68),
          V3(q * .31, 0, .37),
          const V3(0, 0, .44),
        ], _wood);
      }
      break;
    case 8:
      _quadStudy(
        b,
        id,
        c: _grayAnimal,
        body: .60,
        leg: .22,
        bulk: .27,
        tail: .32,
      );
      for (var i = 0; i < 7; i++) {
        _rod(
          b,
          id,
          V3(-.48 + i * .14, .20, .43),
          V3(-.48 + i * .14, .10, .77),
          .037,
          _stone,
        );
      }
      break;
    case 9:
      _rodentStudy(b, id, 19);
      _oval(b, id, -.73, 0, .17, .37, .18, .06, _wood);
      break;
    case 10:
      _rodentStudy(b, id, 22);
      for (var i = 0; i < 30; i++) {
        final a = i * 2.4;
        _rod(
          b,
          id,
          V3(-.12 + .29 * math.cos(a), .18, .43 + .23 * math.sin(a)),
          V3(-.18 + .49 * math.cos(a), .27, .43 + .40 * math.sin(a)),
          .016,
          _ink,
        );
      }
      break;
    case 11:
      _quadStudy(
        b,
        id,
        c: _wood,
        body: .69,
        bulk: .43,
        leg: .40,
        head: .28,
        tail: .04,
      );
      break;
    case 12:
      _quadStudy(b, id, c: _ink, leg: .27, bulk: .22, pattern: 5, tail: .50);
      break;
    case 13:
      _quadStudy(
        b,
        id,
        c: _grayAnimal,
        leg: .30,
        bulk: .26,
        tail: .48,
        pattern: 4,
      );
      _oval(b, id, .64, .17, .65, .12, .035, .05, _ink);
      break;
    case 14:
      _quadStudy(b, id, c: _tan, leg: .75, neck: .42, horn: 2, tail: .12);
      break;
    case 15:
      _quadStudy(b, id, c: _red, leg: .40, bulk: .23, ears: 1, tail: .64);
      break;
    case 124:
      _quadStudy(
        b,
        id,
        c: _grayAnimal,
        body: .63,
        bulk: .25,
        leg: .34,
        tail: .60,
        pattern: 5,
      );
      _rod(
        b,
        id,
        const V3(.65, 0, .75),
        const V3(1.07, 0, .58),
        .071,
        _grayAnimal,
      );
      break;
    case 125:
      _quadStudy(b, id, c: _gold, leg: .49, tail: .62, pattern: 1);
      break;
    case 126:
      _quadStudy(
        b,
        id,
        c: _white,
        leg: .64,
        neck: .78,
        head: .17,
        ears: 2,
        tail: .14,
      );
      break;
    case 127:
    case 128:
    case 130:
    case 132:
    case 140:
    case 145:
      _primateStudy(b, id, n);
      break;
    case 129:
      _quadStudy(
        b,
        id,
        c: _grayAnimal,
        bulk: .41,
        leg: .36,
        head: .30,
        tail: .13,
      );
      _rod(b, id, const V3(.88, 0, .85), const V3(1.04, 0, 1.24), .065, _tan);
      break;
    case 131:
      _quadStudy(b, id, c: _tan, leg: .54, neck: .30, pattern: 1, tail: .25);
      break;
    case 133:
      _quadStudy(
        b,
        id,
        c: _gold,
        leg: .83,
        neck: 1.10,
        head: .18,
        horn: 1,
        pattern: 1,
        tail: .27,
      );
      break;
    case 134:
      _quadStudy(
        b,
        id,
        c: _white,
        leg: .69,
        neck: .37,
        pattern: 2,
        mane: true,
        tail: .38,
      );
      break;
    case 135:
      _quadStudy(
        b,
        id,
        c: _tan,
        leg: .79,
        neck: .36,
        horn: 1,
        bulk: .22,
        tail: .16,
      );
      break;
    case 136:
      _quadStudy(b, id, c: _gold, leg: .52, mane: true, tail: .57);
      break;
    case 137:
      _quadStudy(b, id, c: _red, leg: .47, pattern: 2, tail: .56);
      break;
    case 138:
      _quadStudy(b, id, c: _tan, leg: .80, neck: .68, hump: true, tail: .23);
      break;
    case 139:
      _quadStudy(b, id, c: _ink, leg: .47, tail: .63);
      break;
    case 141:
      _quadStudy(b, id, c: _white, bulk: .44, leg: .34, head: .30, tail: .04);
      _oval(b, id, .58, .22, 1.02, .12, .04, .11, _ink);
      _oval(b, id, .43, .18, 1.31, .11, .10, .12, _ink);
      break;
    case 142:
      _quadStudy(
        b,
        id,
        c: _grayAnimal,
        body: .75,
        bulk: .48,
        leg: .62,
        head: .35,
        ears: 3,
        trunk: true,
        tail: .25,
      );
      break;
    case 143:
      _quadStudy(
        b,
        id,
        c: _grayAnimal,
        body: .77,
        bulk: .47,
        leg: .25,
        head: .34,
        tail: .09,
      );
      break;
    case 144:
      _primateStudy(b, id, 127);
      _rod(b, id, const V3(0, -.20, .50), const V3(-.85, -.20, .10), .11, _fur);
      _oval(b, id, 0, .15, .43, .23, .17, .20, _tan);
      break;
    case 146:
      _rodentStudy(b, id, 19);
      _oval(b, id, .68, 0, .44, .25, .19, .075, _wood);
      _oval(b, id, -.69, 0, .16, .35, .16, .08, _wood);
      break;
  }
}

MeshBuilder _animalStudy(String id) {
  final b = MeshBuilder(), n = int.parse(id.split('_').last);
  if (id.startsWith('t099_')) {
    _marineStudy(b, id, n);
  } else if (id.startsWith('t100_'))
    _birdInsectStudy(b, id, n);
  else if (id.startsWith('t101_'))
    _domesticStudy(b, id, n);
  else
    _wildStudy(b, id, n);
  return b;
}

String? animalStudyNote(String id) => animalStudyIds.contains(id)
    ? 'Stylized original animal vocabulary model; anatomy, size, markings and colors are simplified, not a species identification guide.'
    : null;

const jobAHIds = <String>{
  't103_01',
  't103_02',
  't103_03',
  't103_04',
  't103_05',
  't103_06',
  't103_07',
  't103_08',
  't103_09',
  't103_011',
  't103_012',
  't103_013',
  't103_014',
  't103_015',
  't103_016',
  't103_117',
  't103_118',
  't103_119',
  't103_120',
  't103_121',
  't103_122',
  't103_123',
  't103_124',
  't103_125',
  't103_126',
  't103_127',
  't103_128',
  't103_129',
  't103_130',
  't103_131',
  't103_132',
};
const jobHWIds = <String>{
  't104_033',
  't104_035',
  't104_036',
  't104_037',
  't104_039',
  't104_040',
  't104_041',
  't104_042',
  't104_043',
  't104_044',
  't104_045',
  't104_046',
  't104_047',
  't104_048',
  't104_149',
  't104_150',
  't104_151',
  't104_152',
  't104_153',
  't104_154',
  't104_155',
  't104_156',
  't104_157',
  't104_159',
  't104_160',
  't104_161',
  't104_162',
  't104_163',
  't104_164',
};
const jobSkillIds = <String>{
  't105_0A',
  't105_0B',
  't105_0C',
  't105_0D',
  't105_0E',
  't105_0F',
  't105_0G',
  't105_0I',
  't105_0J',
  't105_0K',
  't105_0L',
};
const jobSearchIds = <String>{
  't106_0A',
  't106_0B',
  't106_0C',
  't106_0D',
  't106_0E',
  't106_0F',
  't106_0G',
  't106_0H',
};
const jobSafetyIds = <String>{
  't111_01',
  't111_02',
  't111_03',
  't111_04',
  't111_05',
  't111_06',
  't111_07',
  't111_08',
  't111_09',
  't111_010',
  't111_011',
  't111_012',
  't111_013',
  't111_014',
  't111_015',
  't111_016',
  't111_017',
  't111_018',
  't111_019',
  't111_020',
  't111_021',
  't111_022',
  't111_023',
  't111_024',
};
const occupationIds = <String>{
  ...jobAHIds,
  ...jobHWIds,
  ...jobSkillIds,
  ...jobSearchIds,
  ...jobSafetyIds,
};
const occupationActionIds = <String>{
  't105_0A',
  't105_0B',
  't105_0C',
  't105_0D',
  't105_0E',
  't105_0F',
  't105_0G',
  't105_0I',
  't105_0J',
  't105_0K',
  't105_0L',
  't106_0A',
  't106_0B',
  't106_0C',
  't106_0D',
  't106_0E',
  't106_0F',
  't106_0G',
  't106_0H',
};
bool hasOccupationAction(String id) => occupationActionIds.contains(id);
List<MeshFace> occupationFaces(String id) => occupationIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_occupation(id, .35).faces),
      )
    : const [];
List<MeshFace> occupationActionFaces(String id, double t) =>
    hasOccupationAction(id)
    ? List.unmodifiable(
        _occupation(id, t.isFinite ? t.clamp(0.0, 1.0).toDouble() : 0.0).faces,
      )
    : const [];
void _jobTable(MeshBuilder b, String id) {
  b.box(-.61, -.39, .67, 1.22, .78, .09, _wood, id: id);
  for (final x in [-.53, .53])
    for (final y in [-.31, .31]) {
      {
        _rod(b, id, V3(x, y, .08), V3(x, y, .67), .035, _stone);
      }
    }
}

void _jobHelmet(
  MeshBuilder b,
  String id, {
  double x = 0,
  double y = 0,
  double z = .45,
  double s = 1,
  Color c = _gold,
}) {
  _oval(b, id, x, y, z, .41 * s, .38 * s, .30 * s, c);
  b.cylinder(x, y, z - .15 * s, .46 * s, .07 * s, c, id: id, sides: 32);
  _rod(
    b,
    id,
    V3(x - .34 * s, y, z + .10 * s),
    V3(x + .34 * s, y, z + .10 * s),
    .025 * s,
    c,
  );
}

void _jobGlasses(MeshBuilder b, String id, int n) {
  for (final x in [-.29, .29]) {
    _oval(b, id, x, 0, .53, .28, .08, .22, n == 11 ? _glass : _stone);
    _oval(b, id, x, .067, .53, .24, .022, .18, _glass);
    _rod(
      b,
      id,
      V3(x + (x < 0 ? -.27 : .27), 0, .57),
      V3(x + (x < 0 ? -.30 : .30), -.49, .57),
      .028,
      _ink,
    );
  }
  _rod(b, id, const V3(-.06, .01, .57), const V3(.06, .01, .57), .028, _ink);
  if (n == 9) _officeLoop(b, id, 0, -.13, .55, .65, .44, .027, _ink);
  if (n == 11) b.box(-.59, -.04, .20, 1.18, .09, .64, _glass, id: id);
}

void _jobVest(MeshBuilder b, String id, bool back) {
  final c = back ? _ink : _gold;
  b.box(-.36, -.13, .24, .72, .26, .93, c, id: id);
  for (final q in [-1.0, 1.0]) {
    b.box(q * .24 - .09, -.14, 1.17, .18, .28, .27, c, id: id);
  }
  if (!back) {
    for (final x in [-.22, .19]) {
      b.box(x, .14, .25, .075, .025, .92, _silverCity, id: id);
    }
    b.box(-.36, .143, .43, .72, .025, .10, _silverCity, id: id);
  } else {
    for (var j = 0; j < 4; j++) {
      b.box(-.36, .14, .35 + j * .15, .72, .026, .08, _stone, id: id);
    }
  }
}

void _jobHazard(MeshBuilder b, String id, int n) {
  foodPrism(
    b,
    id,
    const [Offset(0, .78), Offset(-.79, -.63), Offset(.79, -.63)],
    .08,
    .07,
    _gold,
  );
  if (n == 1) {
    foodPrism(
      b,
      id,
      const [
        Offset(.14, .48),
        Offset(-.29, -.06),
        Offset(-.04, -.06),
        Offset(-.18, -.48),
        Offset(.33, .10),
        Offset(.07, .10),
      ],
      .16,
      .025,
      _ink,
    );
  }
  if (n == 2) {
    for (var i = 0; i < 3; i++) {
      _oval(b, id, -.15 + i * .15, 0, .24, .17, .31, .08, _red);
    }
    _oval(b, id, 0, .10, .32, .13, .20, .07, _gold);
  }
  if (n == 3) {
    _oval(b, id, 0, .08, .23, .25, .23, .075, _white);
    for (final x in [-.09, .09]) {
      _oval(b, id, x, .13, .31, .055, .055, .023, _ink);
    }
    for (final q in [-1.0, 1.0]) {
      _studyLine(b, id, -.34, q * .27, .34, -q * .27, c: _ink, r: .035, z: .23);
    }
  }
  if (n == 4) {
    for (final x in [-.28, .28]) {
      _rod(b, id, V3(x, -.08, .22), V3(x + .21, .21, .22), .058, _ink);
      _oval(b, id, x + .11, -.25, .23, .05, .06, .026, _red);
    }
    _studyLine(b, id, -.43, -.43, .43, -.43, c: _ink, z: .21);
  }
  if (n == 5 || n == 6) {
    for (var i = 0; i < 3; i++) {
      final a = i * math.pi * 2 / 3;
      if (n == 5) {
        _officeLoop(
          b,
          id,
          .23 * math.cos(a),
          .23 * math.sin(a),
          .21,
          .15,
          .15,
          .029,
          _ink,
        );
      } else {
        foodPrism(
          b,
          id,
          [
            Offset(.12 * math.cos(a), .12 * math.sin(a)),
            Offset(.43 * math.cos(a - .42), .43 * math.sin(a - .42)),
            Offset(.43 * math.cos(a + .42), .43 * math.sin(a + .42)),
          ],
          .16,
          .035,
          _ink,
        );
      }
    }
    b.cylinder(0, 0, .16, .075, .05, _ink, id: id, sides: 24);
  }
  if (n == 7 || n == 8) {
    _studyLine(b, id, 0, .34, 0, -.12, c: _ink, r: .05, z: .22);
    _oval(b, id, 0, -.29, .22, .06, .06, .035, _ink);
    if (n == 7) b.box(-.40, -.42, .21, .80, .075, .025, _red, id: id);
  }
}

void _jobSafety(MeshBuilder b, String id, int n) {
  if (n <= 8) {
    _jobHazard(b, id, n);
    return;
  }
  switch (n) {
    case 9:
    case 10:
    case 11:
      _jobGlasses(b, id, n);
      break;
    case 12:
      _oval(b, id, 0, 0, .58, .39, .24, .34, _white);
      for (final x in [-.27, .27]) {
        _rod(b, id, V3(x, .14, .47), V3(x, .27, .47), .14, _stone);
      }
      _officeLoop(b, id, 0, -.10, .60, .49, .32, .027, _ink);
      break;
    case 13:
      for (final x in [-.26, .26]) {
        b.cylinder(
          x,
          0,
          .08,
          .11,
          .30,
          _gold,
          id: id,
          sides: 24,
          topRadius: .07,
        );
        _oval(b, id, x, 0, .40, .07, .07, .06, _gold);
      }
      break;
    case 14:
      for (var i = 0; i < 30; i++) {
        final a = i * math.pi / 30, q = (i + 1) * math.pi / 30;
        _rod(
          b,
          id,
          V3(.49 * math.cos(a), 0, .56 + .58 * math.sin(a)),
          V3(.49 * math.cos(q), 0, .56 + .58 * math.sin(q)),
          .056,
          _ink,
        );
      }
      for (final x in [-.49, .49]) {
        _oval(b, id, x, 0, .45, .16, .25, .25, _gold);
      }
      break;
    case 15:
    case 16:
      _jobVest(b, id, n == 16);
      break;
    case 17:
      for (final x in [-.32, .32]) {
        _oval(b, id, x, 0, .44, .23, .10, .34, _glass);
        for (var j = 0; j < 4; j++) {
          _rod(
            b,
            id,
            V3(x - .17 + j * .105, 0, .67),
            V3(x - .17 + j * .105, 0, 1.03 - .05 * (j - 1).abs()),
            .043,
            _glass,
          );
        }
        _rod(b, id, V3(x - .19, 0, .48), V3(x - .33, 0, .69), .045, _glass);
      }
      break;
    case 18:
      _oval(b, id, 0, 0, .55, .45, .38, .40, _white);
      for (var i = 0; i < 14; i++) {
        final a = i * math.pi / 7;
        _rod(
          b,
          id,
          V3(.44 * math.cos(a), .37 * math.sin(a), .50),
          const V3(0, 0, .96),
          .011,
          _stone,
        );
      }
      break;
    case 19:
      _jobHelmet(b, id);
      break;
    case 20:
    case 21:
      _oval(b, id, 0, .15, .30, .32, .53, .23, _ink);
      b.box(-.27, -.39, .34, .54, .47, n == 20 ? .59 : .23, _ink, id: id);
      b.box(-.27, -.38, .08, .54, .99, .12, _stone, id: id);
      if (n == 21) _oval(b, id, 0, .44, .37, .33, .26, .14, _silverCity);
      break;
    case 22:
      b.cylinder(0, 0, .08, .29, .92, _red, id: id, sides: 32);
      _oval(b, id, 0, 0, 1.00, .29, .29, .18, _red);
      _rod(b, id, const V3(0, 0, 1.13), const V3(.28, 0, 1.22), .048, _ink);
      _rod(b, id, const V3(.28, 0, 1.22), const V3(.47, 0, .47), .027, _ink);
      b.box(-.18, .29, .48, .36, .021, .26, _white, id: id);
      break;
    case 23:
    case 24:
      _ground(b, id);
      _person(b, id, -.48, 0, s: 1.04, c: _navy);
      if (n == 24) _jobHelmet(b, id, x: -.48, z: 1.42, s: .51);
      b.box(.32, -.25, .08, .68, .50, .62, _wood, id: id);
      if (n == 23) {
        b.box(.18, .39, .08, .72, .09, .09, _red, id: id);
      } else {
        _jobHazard(b, id, 8);
      }
      break;
  }
}

void _jobContext(MeshBuilder p, String id, int key) {
  switch (key) {
    case 1:
      _officeKeys(p, id, cols: 4, rows: 5);
      _officePage(p, id, .70, 0, .08, w: .52, d: .72);
      break;
    case 2:
      _lessonSubjects(p, id, 12);
      break;
    case 3:
      _desk(p, id);
      _officePhone(p, id);
      break;
    case 4:
      _officePage(p, id, 0, 0, .08, w: 1.05, d: .80);
      _studyLine(p, id, -.40, -.30, .41, .30);
      _studyLine(p, id, -.40, .30, .41, -.30);
      break;
    case 5:
      _craftEasel(p, id, true);
      break;
    case 6:
      _factoryBelt(p, id);
      break;
    case 7:
      _vBody(p, id);
      _toolWrench(p, id, false);
      break;
    case 8:
      for (var i = 0; i < 3; i++) {
        _bread(p, id, -.45 + i * .45, 0, .08);
      }
      break;
    case 9:
      _constructionModel(p, id, 11);
      break;
    case 11:
      _oval(p, id, 0, 0, .25, .52, .39, .17, meatRed);
      _oval(p, id, .10, .09, .42, .19, .17, .035, fat);
      break;
    case 12:
      _childStroller(p, id);
      _baby(p, id, 0, 0, .61, s: .60);
      break;
    case 13:
      _constructionModel(p, id, 17);
      _toolHandle(p, id, h: .75);
      break;
    case 14:
      _atm(p, id);
      _cash(p, id, .72, .05, .08);
      break;
    case 15:
      _recBoat(p, id, 3);
      break;
    case 16:
      _computer(p, id, 0, 0, .08);
      _officeKeys(p, id, y: .40, cols: 8, rows: 3, s: .70);
      break;
    case 117:
      break;
    case 118:
      _travelBag(p, id, 0, 0, .08);
      _parcel(p, id);
      break;
    case 119:
    case 120:
      _travelSeat(p, id, 0, 0, .08, s: 1.20);
      _jobGlasses(p, id, 10);
      if (key == 120) {
        _rod(
          p,
          id,
          const V3(.58, 0, .26),
          const V3(.58, 0, 1.22),
          .047,
          _stone,
        );
      }
      break;
    case 121:
      _factoryModel(p, id, 16);
      break;
    case 122:
      _hotelBed(p, id);
      _jobGlasses(p, id, 9);
      break;
    case 123:
      _officeCircuit(p, id, 18);
      _toolWrench(p, id, false);
      break;
    case 124:
      _car(p, id, c: _red, kind: 2, length: 2.10, height: .54);
      _constructionLadder(p, id, -.73, .20, 1.13);
      break;
    case 125:
      for (var i = 0; i < 3; i++) {
        _botFlower(p, id, [10, 11, 15][i], x: -.45 + i * .45, s: .65);
      }
      break;
    case 126:
      _farmRows(p, id, 4);
      break;
    case 127:
      _officeType(p, id);
      _craftYarn(p, id);
      break;
    case 128:
      break;
    case 129:
      _computer(p, id, 0, 0, .08);
      _craftCard(p, id, 129);
      break;
    case 130:
      _shop(p, id, 'hair', _purple);
      break;
    case 131:
      _hotelBed(p, id);
      _cup(p, id, .70, 0, .08);
      break;
    case 132:
      _childTable(p, id);
      _cup(p, id, 0, 0, .93);
      break;
    case 33:
      _hotelCart(p, id, true);
      break;
    case 35:
      _childTable(p, id);
      _toolHandle(p, id, h: 1.35);
      p.vessel(
        .65,
        0,
        .08,
        .32,
        .45,
        _navy,
        _white,
        id: id,
        wall: .04,
        sides: 24,
      );
      break;
    case 36:
      _paper(p, id, 0, 0, .08, lines: 6);
      _lessonChart(p, id);
      break;
    case 37:
      _constructionMachine(p, id, 6);
      break;
    case 39:
      _ground(p, id);
      _person(p, id, 0, 0, s: 1.20, c: _pink);
      break;
    case 40:
      _factoryModel(p, id, 11);
      _parcel(p, id);
      break;
    case 41:
      _musicStudy(p, id, 8);
      break;
    case 42:
      _hotelBed(p, id);
      _jobVest(p, id, false);
      break;
    case 43:
      _craftEasel(p, id, false);
      _toolHandle(p, id, h: .72);
      p.box(-.23, -.10, .72, .46, .20, .31, _white, id: id);
      break;
    case 44:
      _vBody(p, id, c: _navy);
      p.box(-.25, -.12, .83, .50, .24, .09, _red, id: id);
      break;
    case 45:
      _envelope(p, id, 0, 0, .08, mode: 3);
      _travelBag(p, id, .67, .05, .08, s: .65);
      break;
    case 46:
      _officePrinter(p, id, 2);
      break;
    case 47:
      _travelCounter(p, id);
      break;
    case 48:
      _toolWrench(p, id, true);
      _officeTower(p, id, 1);
      break;
    case 149:
      _electronicsModel(p, id, 4);
      _paper(p, id, .60, .03, .08, w: .50, h: .70);
      break;
    case 150:
      _shop(p, id, 'department', _navy);
      break;
    case 151:
      _car(p, id, c: _green, kind: 2, length: 2.12, height: .57);
      p.box(-1.02, -.32, .49, .79, .64, .60, _stone, id: id);
      break;
    case 152:
      _officeType(p, id);
      _officePhone(p, id);
      break;
    case 153:
      p.vessel(
        0,
        0,
        .08,
        .55,
        .10,
        _white,
        _white,
        id: id,
        wall: .04,
        sides: 32,
      );
      _cup(p, id, 0, 0, .19, s: .65);
      break;
    case 154:
      _jobVest(p, id, true);
      _jobHelmet(p, id, z: 1.55, c: _green);
      break;
    case 155:
      _shelf(p, id);
      for (var i = 0; i < 4; i++) {
        p.box(-.70 + i * .38, .20, .23, .31, .28, .29, _wood, id: id);
      }
      break;
    case 156:
      _shop(p, id, 'market', _green);
      break;
    case 157:
      _openBook(p, id);
      _lessonPencil(p, id, .39, .32, .15);
      break;
    case 159:
      _officePhone(p, id);
      _computer(p, id, .62, 0, .08, s: .63);
      break;
    case 160:
      _vRoute(p, id);
      _travelBag(p, id, .66, .17, .08, s: .62);
      break;
    case 161:
      _vTruck(p, id, 0);
      break;
    case 162:
      _farmCow(p, id);
      _jobGlasses(p, id, 10);
      break;
    case 163:
      _jobGlasses(p, id, 11);
      _toolHandle(p, id, h: .83);
      p.box(-.64, -.30, .08, 1.28, .60, .14, _stone, id: id);
      break;
    case 164:
      _lessonWriting(p, id, 1);
      break;
  }
}

void _occupationRole(MeshBuilder b, String id, int n, bool second) {
  _ground(b, id, w: 2.8, d: 2.0);
  _person(b, id, -.79, -.10, s: 1.16, c: second ? _green : _navy);
  final p = MeshBuilder();
  if (!second && n == 117) {
    p.vessel(0, 0, .08, .43, .36, _stone, _wood, id: id, wall: .05, sides: 28);
    _rod(p, id, const V3(.42, 0, .25), const V3(.82, 0, .25), .045, _wood);
  } else if (!second && n == 128) {
    p.box(-.31, -.23, .08, .62, .46, 1.12, _white, id: id);
    p.box(-.23, .24, .71, .46, .02, .23, _glass, id: id);
    _rod(p, id, const V3(.31, 0, .99), const V3(.58, .10, .42), .03, _ink);
  } else
    _jobContext(p, id, n);
  _place(b, p, id, .48, .08, .08, s: .63);
}

void _occupationSkill(MeshBuilder b, String id, double t) {
  final n = id.codeUnitAt(id.length - 1) - 65;
  _ground(b, id, w: 2.8, d: 2.0);
  _person(b, id, -.77 + .13 * t, 0, s: 1.04, c: _green);
  final p = MeshBuilder();
  switch (n) {
    case 0:
      _factoryBelt(p, id);
      break;
    case 1:
      _hotelBed(p, id);
      break;
    case 2:
      p.vessel(
        0,
        0,
        .08,
        .45,
        .32,
        _stone,
        _wood,
        id: id,
        wall: .05,
        sides: 24,
      );
      break;
    case 3:
      _constructionModel(p, id, 11);
      break;
    case 4:
      _vTruck(p, id, 0);
      break;
    case 5:
      _constructionMachine(p, id, 6);
      break;
    case 6:
      _officeTower(p, id, 1);
      _toolWrench(p, id, false);
      break;
    case 8:
      _craftYarn(p, id, project: true);
      break;
    case 9:
      _lessonSubjects(p, id, 8);
      break;
    case 10:
      _person(p, id, 0, 0, s: .92);
      _person(p, id, .67, 0, s: .92, c: _pink);
      break;
    case 11:
      _childStroller(p, id);
      _baby(p, id, 0, 0, .64, s: .62);
      break;
  }
  _place(b, p, id, .49 + .20 * t, .08, .08, s: .65);
  _rod(
    b,
    id,
    V3(-.54 + .13 * t, .12, .91),
    V3(-.25 + .30 * t, .23, .71 + .14 * t),
    .042,
    _skin,
  );
}

void _jobSearch(MeshBuilder b, String id, double t) {
  final n = id.codeUnitAt(id.length - 1) - 65;
  _ground(b, id);
  _person(b, id, -.77 + .19 * t, .16, s: 1.01);
  if (n == 0 || n == 7) {
    _person(b, id, .72, .16, s: 1.0, c: _green);
    if (n == 7) {
      _jobTable(b, id);
      _officePage(b, id, 0, .14, .77, w: .50, d: .55);
    }
  }
  if (n == 1 || n == 2) {
    _travelBoard(b, id, x: .39, z: .48, s: .80);
    if (n == 2) _paper(b, id, .39, .07, .78, w: .57, h: .40, lines: 2);
  }
  if (n == 3 || n == 6) {
    _jobTable(b, id);
    _officePage(b, id, .35, 0, .77, w: .79, d: .66, lines: n == 3 ? 13 : 5);
    if (n == 6) _lessonPencil(b, id, .12 + .23 * t, .18, .83, s: .66);
  }
  if (n == 4) {
    final p = MeshBuilder();
    _officePhone(p, id);
    _place(b, p, id, .41, .11, .63 + .15 * t, s: .65);
  }
  if (n == 5) {
    _jobTable(b, id);
    _vRoute(b, id, schedule: true);
  }
}

MeshBuilder _occupation(String id, double t) {
  final b = MeshBuilder();
  if (id.startsWith('t105_')) {
    _occupationSkill(b, id, t);
  } else if (id.startsWith('t106_'))
    _jobSearch(b, id, t);
  else {
    final n = int.parse(id.split('_').last);
    if (id.startsWith('t111_')) {
      _jobSafety(b, id, n);
    } else {
      _occupationRole(b, id, n, id.startsWith('t104_'));
    }
  }
  return b;
}

String? occupationStudyNote(String id) => occupationIds.contains(id)
    ? 'Original contextual job vocabulary. A person’s occupation cannot be inferred from their appearance; work equipment and hazard symbols are simplified, not safety instructions.'
    : null;

const lawStudyIds = <String>{
  't073_01',
  't073_02',
  't073_03',
  't073_04',
  't073_05',
  't073_06',
  't073_07',
  't073_08',
  't073_09',
  't073_010',
  't073_011',
  't073_012',
  't073_013',
  't073_014',
};
const crimeStudyIds = <String>{
  't074_01',
  't074_02',
  't074_03',
  't074_04',
  't074_05',
  't074_06',
  't074_07',
  't074_08',
  't074_09',
};
const publicSafetyIds = <String>{
  't075_0A',
  't075_0B',
  't075_0C',
  't075_0D',
  't075_0E',
  't075_0F',
  't075_0G',
  't075_0H',
};
const disasterStudyIds = <String>{
  't076_01',
  't076_02',
  't076_03',
  't076_04',
  't076_05',
  't076_06',
  't076_07',
  't076_08',
  't076_09',
  't076_110',
  't076_111',
  't076_112',
  't076_113',
  't076_114',
  't076_115',
  't076_116',
  't076_117',
};
const citizenshipIds = <String>{
  't087_01',
  't087_02',
  't087_03',
  't087_04',
  't087_05',
  't087_06',
  't087_07',
  't087_08',
  't087_09',
  't087_0A',
  't087_0B',
  't087_0C',
  't087_0D',
  't087_0E',
  't087_0F',
  't087_0G',
  't087_0H',
};
const continentStudyIds = <String>{'t094_15', 't094_17'};
const communityStudyIds = <String>{
  ...lawStudyIds,
  ...crimeStudyIds,
  ...publicSafetyIds,
  ...disasterStudyIds,
  ...citizenshipIds,
  ...continentStudyIds,
};
const communityActionIds = <String>{
  't075_0A',
  't075_0B',
  't075_0C',
  't075_0D',
  't075_0E',
  't075_0F',
  't075_0G',
  't075_0H',
  't087_0A',
  't087_0B',
  't087_0C',
  't087_0D',
  't087_0E',
  't087_0F',
  't087_0G',
  't087_0H',
};
bool hasCommunityAction(String id) => communityActionIds.contains(id);
List<MeshFace> communityStudyFaces(String id) => communityStudyIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_communityStudy(id, .35).faces),
      )
    : const [];
List<MeshFace> communityActionFaces(String id, double t) =>
    hasCommunityAction(id)
    ? List.unmodifiable(
        _communityStudy(
          id,
          t.isFinite ? t.clamp(0.0, 1.0).toDouble() : 0.0,
        ).faces,
      )
    : const [];
void _lawScale(MeshBuilder b, String id, {double z = .08}) {
  b.cylinder(0, 0, z, .27, .10, _wood, id: id, sides: 24);
  _rod(b, id, V3(0, 0, z + .10), V3(0, 0, z + .93), .048, _gold);
  _rod(b, id, V3(-.58, 0, z + .85), V3(.58, 0, z + .85), .032, _gold);
  for (final x in [-.53, .53]) {
    for (final q in [-1.0, 1.0]) {
      _rod(b, id, V3(x, 0, z + .85), V3(x + q * .22, 0, z + .40), .015, _stone);
    }
    b.vessel(
      x,
      0,
      z + .35,
      .26,
      .08,
      _gold,
      _white,
      id: id,
      wall: .035,
      sides: 24,
    );
  }
}

void _lawBadge(MeshBuilder b, String id, double x, double y, double z) {
  b.face(
    [
      V3(x - .12, y, z + .13),
      V3(x + .12, y, z + .13),
      V3(x + .10, y, z - .04),
      V3(x, y, z - .15),
      V3(x - .10, y, z - .04),
    ],
    _gold,
    id: id,
  );
}

void _lawCourt(MeshBuilder b, String id, int n) {
  _ground(b, id, w: 3.0, d: 2.2, c: _wall);
  b.box(-.86, -.87, .08, 1.72, .50, .87, _wood, id: id);
  _person(b, id, 0, -.80, z: .36, s: .75, c: _ink);
  for (final x in [-.95, .95]) {
    b.box(x - .30, -.02, .08, .60, .48, .54, _wood, id: id);
    if (n == 7) _person(b, id, x, -.13, s: .71);
  }
  for (var i = 0; i < 3; i++) {
    _bench(b, id, -.82 + i * .82, .74, s: .69);
  }
  if (n == 8)
    for (var i = 0; i < 3; i++) {
      _person(b, id, -.82 + i * .82, .69, s: .62, c: [_navy, _green, _pink][i]);
    }
  if (n == 12) {
    _officeType(b, id);
    _person(b, id, -.83, .40, s: .67, c: _green);
  }
}

void _lawModel(MeshBuilder b, String id, int n) {
  switch (n) {
    case 1:
    case 3:
    case 13:
      _person(b, id, 0, 0, s: 1.35, c: n == 3 ? _ink : _navy);
      _lawBadge(b, id, -.10, .17, 1.16);
      if (n == 1 || n == 13) {
        b.cylinder(0, 0, 1.66, .20, .10, _navy, id: id, sides: 24);
        b.box(-.17, .11, 1.65, .34, .14, .045, _navy, id: id);
      }
      if (n == 13) _lawScale(b, id, z: .08);
      break;
    case 2:
      for (final x in [-.36, .36]) {
        b.vessel(
          x,
          0,
          .08,
          .27,
          .14,
          _silverCity,
          _ink,
          id: id,
          wall: .05,
          sides: 32,
        );
      }
      for (var i = 0; i < 3; i++) {
        _officeLoop(b, id, -.12 + i * .12, 0, .15, .07, .055, .021, _stone);
      }
      break;
    case 4:
    case 5:
    case 6:
    case 10:
    case 11:
    case 14:
      _ground(b, id);
      _person(
        b,
        id,
        -.55,
        0,
        s: 1.16,
        c: n == 6
            ? _ink
            : n == 14
            ? _stone
            : _navy,
      );
      if (n == 4 || n == 10) {
        _jobTable(b, id);
        _paper(b, id, .51, .17, .78, w: .49, h: .60, lines: 4);
        if (n == 10) _lawScale(b, id, z: .79);
      }
      if (n == 5 || n == 11) {
        b.box(.10, -.33, .08, .77, .66, .76, _wood, id: id);
        _paper(b, id, .48, .34, .86, w: .30, h: .38, lines: n == 5 ? 3 : 5);
      }
      if (n == 6) {
        _lawScale(b, id);
        _rod(
          b,
          id,
          const V3(.55, .10, .36),
          const V3(.90, .10, .66),
          .042,
          _wood,
        );
      }
      if (n == 14) {
        for (var i = 0; i < 6; i++) {
          _rod(
            b,
            id,
            V3(-.90 + i * .32, .29, .08),
            V3(-.90 + i * .32, .29, 1.63),
            .028,
            _stone,
          );
        }
      }
      break;
    case 7:
    case 8:
    case 12:
      _lawCourt(b, id, n);
      break;
    case 9:
      _ground(b, id);
      _paper(b, id, -.58, 0, .08, w: .61, h: .87, lines: 6);
      b.box(.04, -.33, .08, .80, .66, .15, _wood, id: id);
      _oval(b, id, .44, 0, .28, .24, .15, .11, _stone);
      break;
  }
}

void _crimeModel(MeshBuilder b, String id, int n) {
  // Non-graphic symbolic aftermath; no tactical depiction of offenses.
  _ground(b, id, w: 2.8, d: 2.0);
  switch (n) {
    case 1:
      b.box(-1.0, -.48, .08, 2.0, .15, 1.35, _wall, id: id);
      for (var i = 0; i < 7; i++) {
        _rod(
          b,
          id,
          V3(-.78 + i * .22, -.31, .40 + .20 * math.sin(i)),
          V3(-.64 + i * .22, -.31, .62 + .10 * math.cos(i)),
          .027,
          _purple,
        );
      }
      break;
    case 2:
    case 7:
    case 8:
      _person(b, id, -.73, -.10, s: 1.05, c: _navy);
      _person(b, id, .71, -.10, s: 1.05, c: _stone);
      if (n == 2) {
        _person(b, id, 0, -.35, s: .99, c: _green);
        _jobHazard(b, id, 8);
      } else if (n == 7)
        _jobHazard(b, id, 8);
      else {
        _lawScale(b, id);
        _flower(b, id, .85, .37, .08, _white);
      }
      break;
    case 3:
      _vBody(b, id, c: _red);
      _rod(
        b,
        id,
        const V3(-.75, .51, .08),
        const V3(-.75, .51, .83),
        .025,
        _stone,
      );
      _rod(
        b,
        id,
        const V3(-.75, .51, .83),
        const V3(-.75, .55, .83),
        .32,
        _red,
      );
      b.box(-.99, .56, .79, .48, .022, .08, _white, id: id);
      break;
    case 4:
      _jobHazard(b, id, 3);
      b.box(-.32, .44, .15, .64, .35, .12, _white, id: id);
      break;
    case 5:
      _travelBag(b, id, 0, 0, .08, s: .95);
      _jobHazard(b, id, 8);
      break;
    case 6:
      _partyDoor(b, id, .60);
      _jobHazard(b, id, 8);
      break;
    case 9:
      // Deliberately nonfunctional silhouette for word recognition only.
      foodPrism(
        b,
        id,
        const [
          Offset(-.65, .16),
          Offset(.61, .16),
          Offset(.61, -.06),
          Offset(.04, -.06),
          Offset(-.12, -.51),
          Offset(-.39, -.51),
          Offset(-.26, -.06),
          Offset(-.65, -.06),
        ],
        .16,
        .10,
        _grayAnimal,
      );
      break;
  }
}

void _safeModel(MeshBuilder b, String id, double t) {
  final n = id.codeUnitAt(id.length - 1) - 65;
  _ground(b, id, w: 2.8, d: 2.0, c: _wall);
  if (n == 0 || n == 1) {
    _person(b, id, -.61 + .40 * t, .16, s: 1.0);
    if (n == 0) {
      _person(b, id, .21 + .40 * t, .16, s: .97, c: _green);
    } else {
      _lamp(b, id, .91, -.45);
    }
  }
  if (n == 2 || n == 3) {
    _person(b, id, 0, 0, s: 1.20);
    if (n == 2) {
      _travelBag(b, id, .23 - .16 * t, .23, .60, s: .43);
    } else {
      _bankCard(b, id, .23 - .12 * t, .21, .83, s: .48);
    }
  }
  if (n == 4 || n == 5) {
    _partyDoor(b, id, n == 4 ? .32 * (1 - t) : 0);
    _person(b, id, n == 5 ? 1.14 - .25 * t : .98, .25, s: .78);
    if (n == 4) _oval(b, id, .23, .14, .81, .08, .04, .08, _gold);
  }
  if (n == 6) {
    final p = MeshBuilder();
    _vBody(p, id);
    _place(b, p, id, .31, 0, .08, s: .83);
    _person(b, id, -.86 - .16 * t, 0, s: .81);
    _jobHazard(b, id, 8);
  }
  if (n == 7) {
    _person(b, id, -.59, 0, s: .98, c: _green);
    _person(b, id, .56, 0, s: 1.02);
    _lawBadge(b, id, .48, .15, .97);
    _paper(b, id, -.17 + .35 * t, .30, .78, w: .27, h: .38, lines: 3);
  }
}

void _disasterCloud(
  MeshBuilder b,
  String id, {
  Color c = _stone,
  double z = 1.35,
}) {
  for (var i = 0; i < 6; i++) {
    _oval(b, id, -.73 + i * .28, 0, z + .09 * math.sin(i), .28, .23, .19, c);
  }
}

void _disasterModel(MeshBuilder b, String id, int n) {
  _ground(
    b,
    id,
    w: 2.8,
    d: 2.0,
    c: n == 110
        ? _sandLand
        : n == 111
        ? _white
        : _green,
  );
  switch (n) {
    case 1:
      _person(b, id, 0, 0, s: .63, c: _pink);
      _person(b, id, .88, -.34, s: 1.05);
      break;
    case 2:
    case 3:
      final p = MeshBuilder();
      if (n == 2) {
        _vBody(p, id, c: _red);
      } else {
        _travelPlane(p, id);
      }
      _place(b, p, id, -.35, -.12, .08, s: .75, yaw: .30);
      if (n == 2) {
        final q = MeshBuilder();
        _vBody(q, id, c: _navy);
        _place(b, q, id, .75, .47, .08, s: .70, yaw: -.70);
      }
      _jobHazard(b, id, 8);
      break;
    case 4:
      for (var i = 0; i < 6; i++) {
        final a = i * 2.4;
        _oval(
          b,
          id,
          .28 * math.cos(a),
          .28 * math.sin(a),
          .49 + i * .14,
          .26,
          .24,
          .26,
          _stone,
        );
      }
      _jobHazard(b, id, 8);
      break;
    case 5:
      for (var i = 0; i < 8; i++) {
        final x = -1.3 + i * .32;
        _rod(
          b,
          id,
          V3(x, .20 * math.sin(i * 2.0), .12),
          V3(x + .32, .20 * math.sin((i + 1) * 2.0), .12),
          .025,
          _ink,
        );
      }
      b.box(-.96, -.62, .08, .61, .50, .86, _wall, id: id);
      b.box(.53, -.50, .08, .59, .51, .72, _stone, id: id);
      break;
    case 6:
      _landTerrain(b, id, (x, y) => _landHill(x, y, 0, -.67, .83, .89), _wood);
      for (var i = 0; i < 11; i++) {
        _oval(
          b,
          id,
          -.64 + (i % 4) * .40,
          -.14 + (i ~/ 4) * .32,
          .15 + (i % 2) * .06,
          .18,
          .15,
          .11,
          _wood,
        );
      }
      break;
    case 7:
      _recFire(b, id);
      break;
    case 8:
      _person(b, id, 0, 0, s: 1.25, c: _navy);
      _jobHelmet(b, id, z: 1.66, s: .52, c: _red);
      break;
    case 9:
      _car(b, id, c: _red, kind: 2, length: 2.30, height: .56);
      _constructionLadder(b, id, -.65, .36, 1.25);
      break;
    case 110:
      for (var i = 0; i < 14; i++) {
        final x = -1.2 + (i % 5) * .48, y = -.75 + (i ~/ 5) * .65;
        _studyLine(b, id, x, y, x + .21, y + .15, c: _wood, r: .012, z: .11);
        _studyLine(
          b,
          id,
          x + .21,
          y + .15,
          x + .34,
          y - .07,
          c: _wood,
          r: .012,
          z: .11,
        );
      }
      break;
    case 111:
      _disasterCloud(b, id, c: _white);
      for (var i = 0; i < 30; i++) {
        _oval(
          b,
          id,
          -1.20 + (i % 7) * .39,
          -.30 + (i % 3) * .30,
          .21 + i * .031,
          .032,
          .032,
          .031,
          _white,
        );
      }
      _tree(b, id, -.93, 0, s: .59);
      break;
    case 112:
      _disasterCloud(b, id);
      for (var j = 0; j < 3; j++)
        for (var i = 0; i < 28; i++) {
          final a = i * math.pi / 14, q = a + math.pi / 14, r = .23 + j * .30;
          _rod(
            b,
            id,
            V3(r * math.cos(a), r * .55 * math.sin(a), .46 + j * .12),
            V3(r * math.cos(q), r * .55 * math.sin(q), .46 + j * .12),
            .025,
            _glass,
          );
        }
      break;
    case 113:
      for (var j = 0; j < 14; j++)
        for (var i = 0; i < 20; i++) {
          final a = i * math.pi / 10 + j * .20,
              q = a + math.pi / 10,
              r = .08 + j * .045;
          _rod(
            b,
            id,
            V3(r * math.cos(a), r * math.sin(a), .13 + j * .10),
            V3(r * math.cos(q), r * math.sin(q), .13 + j * .10),
            .028,
            _stone,
          );
        }
      break;
    case 114:
      _landTerrain(b, id, (x, y) => _landHill(x, y, 0, 0, .66, 1.04), _stone);
      for (var i = 0; i < 5; i++) {
        _oval(
          b,
          id,
          .08 * math.sin(i),
          0,
          1.12 + i * .16,
          .16,
          .16,
          .17,
          _stone,
        );
      }
      _oval(b, id, .17, .10, .94, .12, .14, .06, _red);
      break;
    case 115:
      _beachModel(b, id, 6);
      b.box(-1.29, -.83, .08, .50, .45, .55, _wall, id: id);
      break;
    case 116:
      b.box(-1.4, -1, .08, 2.8, 2, .35, _waterLand, id: id);
      for (final x in [-.76, .76]) {
        b.box(x - .33, -.28, .08, .66, .56, .85, _wall, id: id);
        final p = MeshBuilder();
        _roof(p, id, .75, .65, .95, _red, h: .29);
        _place(b, p, id, x, 0, 0);
      }
      break;
    case 117:
      for (var i = 0; i < 3; i++) {
        final x = -.81 + i * .81;
        _person(b, id, x, 0, s: .90, c: _red);
        _jobHelmet(b, id, x: x, z: 1.23, s: .38, c: _gold);
      }
      break;
  }
}

void _govBuilding(MeshBuilder b, String id, int n) {
  _ground(b, id, w: 3.1, d: 2.1, c: _green);
  b.box(-1.23, -.58, .08, 2.46, 1.16, .77, _white, id: id);
  for (var i = 0; i < 7; i++) {
    final x = -1.05 + i * .35;
    b.cylinder(x, .62, .14, .047, .68, _white, id: id, sides: 16);
    _window(b, id, x, .29, .19, .32, y: .56);
  }
  if (n == 1 || n == 3) {
    b.cylinder(0, 0, .85, .38, .30, _white, id: id, sides: 32);
    _oval(b, id, 0, 0, 1.23, .43, .43, .35, _white);
    if (n == 1) {
      b.box(-1.23, -.58, .85, .72, 1.16, .10, _stone, id: id);
    } else {
      b.box(.51, -.58, .85, .72, 1.16, .10, _stone, id: id);
    }
  } else if (n == 5) {
    b.box(-.43, .59, .12, .86, .22, .71, _white, id: id);
    for (final x in [-.33, .33]) {
      b.cylinder(x, .81, .12, .045, .71, _white, id: id, sides: 16);
    }
    b.box(-.47, .58, .83, .94, .28, .08, _white, id: id);
  } else
    b.face(
      [
        const V3(-1.20, .66, .85),
        const V3(1.20, .66, .85),
        const V3(0, .66, 1.21),
      ],
      _stone,
      id: id,
    );
}

void _govModel(MeshBuilder b, String id, double t) {
  final key = id.split('_').last;
  if (communityActionIds.contains(id)) {
    final n = id.codeUnitAt(id.length - 1) - 65;
    _ground(b, id);
    _person(b, id, -.72 + .15 * t, 0, s: 1.02, c: _navy);
    switch (n) {
      case 0:
        _partyCake(b, id, t, 1);
        break;
      case 1:
        _govBuilding(b, id, 5);
        _vRoute(b, id, schedule: true);
        break;
      case 2:
      case 4:
      case 5:
        _jobTable(b, id);
        _officePage(b, id, .35, 0, .78, w: .65, d: .72, lines: 6);
        _lessonPencil(b, id, .15 + .20 * t, .18, .84, s: .65);
        if (n == 4) _cash(b, id, .61, .34, .79, s: .45);
        if (n == 5) _bankCard(b, id, .62, .25, .80, s: .40);
        break;
      case 3:
        b.box(.04, -.31, .08, .88, .62, .74, _navy, id: id);
        b.box(.18, -.05, .82, .59, .10, .025, _ink, id: id);
        _paper(b, id, .48, 0, .86 + .28 * (1 - t), w: .42, h: .36, lines: 2);
        break;
      case 6:
        _lawCourt(b, id, 8);
        break;
      case 7:
        _lawScale(b, id);
        break;
    }
    return;
  }
  final n = int.parse(key);
  if ([1, 3, 5, 8].contains(n)) {
    _govBuilding(b, id, n);
    return;
  }
  _person(b, id, -.65, 0, s: 1.16, c: _navy);
  if (n == 2 || n == 4) {
    final p = MeshBuilder();
    _govBuilding(p, id, n == 2 ? 1 : 3);
    _place(b, p, id, .60, 0, .08, s: .50);
  } else if (n == 9)
    _lawScale(b, id);
  else {
    b.box(.03, -.29, .08, .81, .58, .86, n == 6 ? _navy : _wood, id: id);
    _lawBadge(b, id, .44, .31, .60);
    if (n == 7) _paper(b, id, .41, .31, .95, w: .43, h: .42, lines: 4);
  }
}

void _continentModel(MeshBuilder b, String id, bool antarctic) {
  final outline = antarctic
      ? <Offset>[
          const Offset(-.98, .12),
          const Offset(-.78, .49),
          const Offset(-.42, .37),
          const Offset(-.11, .67),
          const Offset(.24, .54),
          const Offset(.55, .65),
          const Offset(.89, .27),
          const Offset(.73, -.19),
          const Offset(.35, -.52),
          const Offset(-.22, -.50),
          const Offset(-.54, -.29),
          const Offset(-.91, -.41),
        ]
      : <Offset>[
          const Offset(-.70, .57),
          const Offset(-.37, .83),
          const Offset(.20, .78),
          const Offset(.45, .52),
          const Offset(.51, .23),
          const Offset(.84, .09),
          const Offset(.50, -.20),
          const Offset(.32, -.63),
          const Offset(.09, -.88),
          const Offset(-.12, -.60),
          const Offset(-.26, -.18),
          const Offset(-.62, .02),
          const Offset(-.82, .29),
        ];
  b.cylinder(0, 0, .08, 1.07, .08, _waterLand, id: id, sides: 48);
  foodPrism(b, id, outline, .16, .14, antarctic ? _white : _sandLand);
  if (!antarctic) _oval(b, id, .74, -.60, .22, .08, .17, .06, _green);
}

MeshBuilder _communityStudy(String id, double t) {
  final b = MeshBuilder();
  if (id.startsWith('t075_')) {
    _safeModel(b, id, t);
  } else if (id.startsWith('t087_'))
    _govModel(b, id, t);
  else if (id.startsWith('t094_'))
    _continentModel(b, id, id.endsWith('17'));
  else {
    final n = int.parse(id.split('_').last);
    if (id.startsWith('t073_')) {
      _lawModel(b, id, n);
    } else if (id.startsWith('t074_'))
      _crimeModel(b, id, n);
    else
      _disasterModel(b, id, n);
  }
  return b;
}

String? communityStudyNote(String id) => communityStudyIds.contains(id)
    ? 'Non-graphic illustrative vocabulary scene. Civic roles and laws vary; these are not legal, disaster-response or safety instructions. Geographic outlines are schematic.'
    : null;

const venueIds = <String>{
  't115_01',
  't115_02',
  't115_03',
  't115_04',
  't115_05',
  't115_06',
  't115_07',
  't115_08',
  't115_09',
  't115_010',
  't115_011',
  't115_012',
  't115_013',
  't115_014',
  't115_015',
  't115_016',
  't115_017',
  't115_018',
  't115_019',
  't115_020',
  't115_021',
  't115_022',
  't115_023',
  't115_024',
  't115_025',
  't115_026',
  't115_027',
};
const sportVerbIds = <String>{
  't119_0A',
  't119_0B',
  't119_0C',
  't119_0D',
  't119_0E',
  't119_0F',
  't119_0H',
  't119_0I',
  't119_0J',
  't119_0K',
  't119_0L',
};
const teamSportIds = <String>{
  't120_01',
  't120_02',
  't120_03',
  't120_04',
  't120_05',
  't120_06',
  't120_07',
  't120_08',
  't120_09',
  't120_010',
  't120_011',
  't120_012',
  't120_013',
  't120_014',
  't120_015',
};
const individualSportIds = <String>{
  't121_01',
  't121_02',
  't121_03',
  't121_04',
  't121_05',
  't121_06',
  't121_07',
  't121_08',
  't121_09',
  't121_010',
  't121_012',
  't121_013',
  't121_014',
  't121_015',
  't121_016',
  't121_017',
  't121_018',
};
const winterWaterSportIds = <String>{
  't122_01',
  't122_02',
  't122_03',
  't122_04',
  't122_05',
  't122_06',
  't122_07',
  't122_08',
  't122_09',
  't122_010',
  't122_011',
  't122_012',
};
const sportsVenueIds = <String>{
  ...venueIds,
  ...sportVerbIds,
  ...teamSportIds,
  ...individualSportIds,
  ...winterWaterSportIds,
};
bool hasSportsVenueAction(String id) => sportVerbIds.contains(id);
List<MeshFace> sportsVenueFaces(String id) => sportsVenueIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_sportsVenue(id, .35).faces),
      )
    : const [];
List<MeshFace> sportsVenueActionFaces(String id, double t) =>
    hasSportsVenueAction(id)
    ? List.unmodifiable(
        _sportsVenue(id, t.isFinite ? t.clamp(0.0, 1.0).toDouble() : 0.0).faces,
      )
    : const [];
void _athlete(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double s = 1,
  double stride = 0,
  double arm = 0,
  Color c = _navy,
}) {
  _oval(b, id, x, y, z + 1.02 * s, .14 * s, .13 * s, .16 * s, _skin);
  _oval(b, id, x, y, z + .70 * s, .19 * s, .12 * s, .23 * s, c);
  for (final q in [-1.0, 1.0]) {
    final kx = x + q * .18 * s * stride,
        fx = x + q * .32 * s * stride,
        kz = z + .28 * s + .13 * s * stride.abs(),
        fz = z + .07 * s + .10 * s * math.max(0, q * stride);
    _rod(
      b,
      id,
      V3(x + q * .09 * s, y, z + .53 * s),
      V3(kx, y, kz),
      .060 * s,
      _ink,
    );
    _rod(b, id, V3(kx, y, kz), V3(fx, y, fz), .052 * s, _ink);
    _oval(b, id, fx + .06 * s, y, fz, .115 * s, .07 * s, .055 * s, _stone);
    final ax = x + q * .26 * s, az = z + (.71 + q * .16 * arm) * s;
    _rod(
      b,
      id,
      V3(x + q * .14 * s, y, z + .87 * s),
      V3(ax, y + .04 * s, az),
      .047 * s,
      c,
    );
    _rod(
      b,
      id,
      V3(ax, y + .04 * s, az),
      V3(
        x + q * (.36 + .12 * arm.abs()) * s,
        y + .11 * s,
        z + (.63 + q * .34 * arm) * s,
      ),
      .039 * s,
      _skin,
    );
  }
}

void _sportField(
  MeshBuilder b,
  String id, {
  Color c = _green,
  bool net = false,
  bool hoop = false,
}) {
  _ground(b, id, w: 3.0, d: 2.0, c: c);
  for (final y in [-.77, .77]) {
    _studyLine(b, id, -1.22, y, 1.22, y, c: _white, r: .014, z: .11);
  }
  for (final x in [-1.22, 0.0, 1.22]) {
    _studyLine(b, id, x, -.77, x, .77, c: _white, r: .014, z: .11);
  }
  if (net) {
    for (final y in [-.76, .76]) {
      _rod(b, id, V3(0, y, .08), V3(0, y, 1.16), .025, _stone);
    }
    for (var i = 0; i < 11; i++) {
      _rod(
        b,
        id,
        V3(0, -.76 + i * .152, .61),
        V3(0, -.76 + i * .152, 1.16),
        .009,
        _white,
      );
    }
    for (var j = 0; j < 5; j++) {
      _rod(
        b,
        id,
        V3(0, -.76, .61 + j * .137),
        V3(0, .76, .61 + j * .137),
        .009,
        _white,
      );
    }
  }
  if (hoop) {
    _rod(b, id, const V3(1.22, 0, .08), const V3(1.22, 0, 1.58), .035, _stone);
    b.box(1.18, -.35, 1.29, .08, .70, .43, _white, id: id);
    _officeLoop(b, id, .90, 0, 1.31, .22, .22, .022, _red);
  }
}

void _sportGoal(
  MeshBuilder b,
  String id,
  double x, {
  double h = .68,
  double w = .88,
}) {
  for (final y in [-w / 2, w / 2]) {
    _rod(b, id, V3(x, y, .08), V3(x, y, h), .025, _white);
  }
  _rod(b, id, V3(x, -w / 2, h), V3(x, w / 2, h), .025, _white);
  for (var j = 0; j < 5; j++) {
    _rod(
      b,
      id,
      V3(x, -w / 2 + j * w / 4, h),
      V3(x + .25, -w / 2 + j * w / 4, .08),
      .010,
      _stone,
    );
  }
}

void _smallSportBall(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  int n, {
  double s = .22,
}) {
  final p = MeshBuilder();
  _sportBall(p, id, n);
  _place(b, p, id, x, y, z - .64 * s, s: s);
}

void _sportVerb(MeshBuilder b, String id, double t) {
  final n = id.codeUnitAt(id.length - 1) - 65,
      phase = math.sin(t * math.pi * 2);
  _ground(b, id, w: 3.0, d: 1.6, c: _green);
  if (n <= 2) {
    final speed = [.48, .77, 1.0][n];
    _athlete(
      b,
      id,
      -.73 + 1.46 * t,
      0,
      .08 + (n == 0 ? 0 : .12 * phase.abs()),
      stride: speed * phase,
      arm: phase * speed,
    );
    return;
  }
  if (n == 9) {
    _athlete(
      b,
      id,
      0,
      0,
      .08 + .64 * math.sin(t * math.pi),
      stride: .4 * phase,
      arm: .7 * phase,
    );
    return;
  }
  final x = -.68 + .18 * t;
  _athlete(
    b,
    id,
    x,
    0,
    .08,
    stride: n == 11 ? .74 * phase : .24 * phase,
    arm: n == 4 ? -phase : phase,
  );
  if (n == 4 || n == 7) {
    _athlete(b, id, .82, 0, .08, stride: .12, arm: -phase, c: _green);
  }
  if (n == 8) {
    _sportField(b, id, hoop: true);
    _smallSportBall(
      b,
      id,
      -.26 + 1.25 * t,
      .13,
      .86 + .67 * math.sin(t * math.pi),
      4,
    );
  } else if (n == 10)
    _smallSportBall(
      b,
      id,
      x + .38,
      .19,
      .22 + .67 * math.sin(t * math.pi).abs(),
      4,
    );
  else if (n == 11)
    _smallSportBall(
      b,
      id,
      -.29 + 1.43 * t,
      .16,
      .21 + .14 * math.sin(t * math.pi),
      12,
    );
  else
    _smallSportBall(
      b,
      id,
      n == 4 ? .92 - 1.17 * t : -.35 + 1.24 * t,
      .15,
      .77 + .42 * math.sin(t * math.pi),
      n == 5 ? 18 : 3,
      s: n == 5 ? .12 : .20,
    );
}

void _venueStadium(MeshBuilder b, String id, {bool match = false}) {
  _sportField(b, id);
  for (final y in [-.93, .93])
    for (var j = 0; j < 3; j++) {
      {
        b.box(
          -1.45,
          y + (y < 0 ? -j * .13 : j * .04),
          .11 + j * .18,
          2.90,
          .12,
          .17,
          _stone,
          id: id,
        );
      }
    }
  if (match) {
    _athlete(b, id, -.58, .20, .08, s: .67, arm: .6);
    _athlete(b, id, .72, -.36, .08, s: .67, c: _red);
    _smallSportBall(b, id, .24, .11, .28, 18, s: .10);
  }
}

void _venueRide(MeshBuilder b, String id, int n) {
  _ground(b, id, w: 2.8, d: 2.0);
  if (n == 15) {
    for (var i = 0; i < 28; i++) {
      final x = -1.22 + i * .09,
          q = x + .09,
          z = .54 + .47 * math.sin(i * .25),
          zz = .54 + .47 * math.sin((i + 1) * .25);
      for (final y in [-.18, .18]) {
        _rod(b, id, V3(x, y, z), V3(q, y, zz), .027, _red);
      }
      if (i % 4 == 0) _rod(b, id, V3(x, 0, .08), V3(x, 0, z), .025, _stone);
    }
    b.box(-.35, -.22, 1.02, .48, .44, .19, _gold, id: id);
  } else {
    _rod(b, id, const V3(0, 0, .08), const V3(0, 0, 1.21), .05, _stone);
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6, q = (i + 1) * math.pi / 6;
      _rod(
        b,
        id,
        V3(.78 * math.cos(a), 0, 1.21 + .78 * math.sin(a)),
        V3(.78 * math.cos(q), 0, 1.21 + .78 * math.sin(q)),
        .025,
        _navy,
      );
      _rod(
        b,
        id,
        const V3(0, 0, 1.21),
        V3(.78 * math.cos(a), 0, 1.21 + .78 * math.sin(a)),
        .016,
        _stone,
      );
      if (i % 2 == 0) {
        b.box(
          .78 * math.cos(a) - .11,
          -.10,
          1.21 + .78 * math.sin(a) - .18,
          .22,
          .20,
          .18,
          [_red, _gold, _green][i % 3],
          id: id,
        );
      }
    }
  }
}

void _venueBooth(MeshBuilder b, String id, int n) {
  _ground(b, id);
  for (final x in [-.80, .80])
    for (final y in [-.44, .44]) {
      {
        _rod(b, id, V3(x, y, .08), V3(x, y, 1.36), .036, _wood);
      }
    }
  for (var i = 0; i < 8; i++) {
    b.box(
      -.87 + i * .218,
      -.51,
      1.36,
      .218,
      1.02,
      .09,
      i.isEven ? _red : _white,
      id: id,
    );
  }
  b.box(-.75, -.35, .08, 1.50, .70, .62, _wood, id: id);
  for (var i = 0; i < 4; i++) {
    final x = -.56 + i * .35;
    if (n == 18) {
      _oval(b, id, x, 0, .80, .11, .11, .11, _red);
      _rod(b, id, V3(x, -.25, .70), V3(x, -.25, 1.08), .020, _stone);
    } else {
      b.box(
        x - .13,
        -.10,
        .70,
        .26,
        .25,
        .30,
        [_gold, _green, _pink, _navy][i],
        id: id,
      );
    }
  }
}

void _venueModel(MeshBuilder b, String id, int n) {
  switch (n) {
    case 1:
    case 2:
    case 3:
      _ground(b, id, c: _green);
      _farmFence(b, id, true);
      final p = MeshBuilder();
      _wildStudy(p, id, n == 2 ? 142 : 136);
      _place(b, p, id, -.36, .25, .08, s: .65);
      if (n == 1) _tree(b, id, .92, -.55, s: .67);
      if (n == 3) _person(b, id, .83, -.45, s: .84, c: _green);
      break;
    case 4:
    case 5:
    case 6:
      _ground(b, id, c: _green);
      for (var i = 0; i < 5; i++) {
        final x = -.96 + i * .48;
        _botFlower(b, id, [10, 11, 15, 21, 26][i], x: x, s: .61);
      }
      if (n == 5) {
        for (final x in [-1.1, 1.1])
          for (final y in [-.61, .61]) {
            {
              _rod(b, id, V3(x, y, .08), V3(x, y, 1.20), .026, _stone);
            }
          }
        _roof(b, id, 2.25, 1.28, 1.20, _glass, h: .30);
      }
      if (n == 6) _person(b, id, .81, .58, s: .85);
      break;
    case 7:
      _ground(b, id);
      b.box(-1.3, -.70, .08, 2.6, .15, 1.52, _wall, id: id);
      for (var i = 0; i < 3; i++) {
        final p = MeshBuilder();
        _craftEasel(p, id, true);
        _place(b, p, id, -.83 + i * .83, .12, .08, s: .49);
      }
      break;
    case 8:
      _craftEasel(b, id, true);
      break;
    case 9:
      _person(b, id, 0, 0, z: .25, s: 1.15, c: _stone);
      b.box(-.39, -.34, .08, .78, .68, .18, _stone, id: id);
      break;
    case 10:
    case 11:
    case 12:
      _ground(b, id, c: _road);
      if (n != 11) {
        b.box(-1.18, -.61, .27, 2.36, .10, 1.35, _white, id: id);
        if (n == 10)
          for (var j = 0; j < 2; j++) {
            for (var i = 0; i < 3; i++) {
              {
                _travelSeat(b, id, -.68 + i * .68, -.12 + j * .62, .08, s: .62);
              }
            }
          }
      } else {
        _travelSeat(b, id, 0, 0, .08, s: 1.25);
      }
      break;
    case 13:
    case 15:
    case 16:
    case 17:
      _venueRide(b, id, n == 15 ? 15 : 13);
      if (n == 13 || n == 16) {
        final p = MeshBuilder();
        _venueBooth(p, id, n);
        _place(b, p, id, n == 13 ? -.88 : .89, .36, .08, s: .41);
      }
      if (n == 17) {
        final p = MeshBuilder();
        _venueRide(p, id, 15);
        _place(b, p, id, .45, .52, .08, s: .44);
      }
      break;
    case 14:
      _ground(b, id);
      b.box(-.95, -.38, .08, 1.90, .74, 1.20, _wood, id: id);
      b.box(-.77, .37, .63, 1.54, .025, .50, _ink, id: id);
      for (final x in [-.42, .42]) {
        _person(b, id, x, .42, z: .54, s: .42, c: _pink);
      }
      break;
    case 18:
    case 19:
    case 22:
    case 23:
      _venueBooth(b, id, n);
      if (n == 19) _person(b, id, .89, .48, s: .78);
      if (n == 22) {
        final p = MeshBuilder();
        _venueBooth(p, id, 23);
        _place(b, p, id, .92, .33, .08, s: .55);
      }
      if (n == 23) b.box(-.52, .37, .40, 1.04, .02, .17, _gold, id: id);
      break;
    case 20:
      b.cylinder(0, 0, .08, .32, .14, _wood, id: id, sides: 24);
      b.cylinder(0, 0, .22, .13, .37, _gold, id: id, sides: 24);
      b.vessel(
        0,
        0,
        .59,
        .39,
        .46,
        _gold,
        _gold,
        id: id,
        wall: .055,
        sides: 28,
      );
      for (final x in [-.42, .42]) {
        _officeLoop(b, id, x, 0, .83, .15, .14, .033, _gold);
      }
      break;
    case 21:
      _ground(b, id);
      for (var i = 0; i < 3; i++) {
        b.box(-1.13 + i * .82, -.33, .08, .62, .66, .66, _white, id: id);
        _oval(
          b,
          id,
          -.82 + i * .82,
          0,
          .97,
          .23,
          .18,
          .26,
          [_stone, _gold, _green][i],
        );
      }
      break;
    case 24:
      for (var i = 0; i < 4; i++) {
        b.box(
          -.70 + (i % 2) * .70,
          -.42 + (i ~/ 2) * .58,
          .08,
          .62,
          .51,
          .48,
          [_wood, _navy, _gold, _green][i],
          id: id,
        );
      }
      break;
    case 25:
    case 26:
      _venueStadium(b, id, match: n == 25);
      break;
    case 27:
      _person(b, id, 0, 0, s: 1.16, c: _navy);
      _rod(
        b,
        id,
        const V3(.26, .17, .92),
        const V3(.41, .17, 1.25),
        .045,
        _ink,
      );
      _oval(b, id, .41, .17, 1.26, .09, .08, .10, _stone);
      break;
  }
}

void _teamSport(MeshBuilder b, String id, int n) {
  if (n == 1) {
    _travelBoard(b, id);
    for (var i = 0; i < 4; i++) {
      b.box(-.62 + i * .32, .07, .60, .20, .02, .29, _gold, id: id);
    }
    return;
  }
  if (n <= 6) {
    _ground(b, id, c: _green);
    if (n == 3) {
      for (var i = 0; i < 4; i++) {
        _athlete(b, id, -1.02 + i * .68, 0, .08, s: .79, c: _navy);
      }
    } else {
      _athlete(
        b,
        id,
        0,
        0,
        .08,
        s: 1.12,
        c: n == 6
            ? _ink
            : n == 4
            ? _red
            : _navy,
        arm: n == 4 ? .95 : .25,
      );
      if (n == 2) _paper(b, id, .67, .12, .35, w: .45, h: .65, lines: 4);
      if (n == 4) b.box(.32, .19, 1.18, .55, .04, .31, _gold, id: id);
      if (n == 5) _smallSportBall(b, id, .71, .14, .27, 12);
      if (n == 6) _oval(b, id, .09, .16, 1.14, .06, .03, .04, _stone);
    }
    return;
  }
  _sportField(
    b,
    id,
    c: n == 13
        ? _glass
        : n == 15
        ? _waterLand
        : n == 7 || n == 8
        ? _wood
        : _green,
    net: n == 14,
    hoop: n == 7 || n == 8,
  );
  if (n == 7) return;
  if (n == 9 || n == 10) {
    for (final p in [
      const Offset(-.67, 0),
      const Offset(0, .62),
      const Offset(.67, 0),
      const Offset(0, -.62),
    ]) {
      b.box(p.dx - .08, p.dy - .08, .12, .16, .16, .025, _white, id: id);
    }
  }
  if (n == 12 || n == 13 || n == 15) {
    _sportGoal(b, id, -1.21);
    _sportGoal(b, id, 1.20);
  }
  for (var i = 0; i < 3; i++) {
    _athlete(
      b,
      id,
      -.83 + i * .83,
      (i.isEven ? -.34 : .38),
      n == 15 ? .03 : .08,
      s: n == 15 ? .54 : .73,
      stride: .65,
      arm: .45,
      c: i.isEven ? _navy : _red,
    );
  }
  if (n == 11) {
    final p = MeshBuilder();
    _sportModel(p, id, 22);
    _place(b, p, id, .47, .27, .10, s: .25);
  } else {
    _smallSportBall(
      b,
      id,
      .37,
      .20,
      .26,
      n == 8
          ? 4
          : n == 9 || n == 10
          ? 18
          : n == 12
          ? 12
          : 3,
      s: n == 9
          ? .12
          : n == 10
          ? .17
          : .24,
    );
  }
  if (n == 13) {
    _rod(b, id, const V3(.44, .40, .12), const V3(.68, .40, .77), .021, _wood);
  }
}

void _individualSport(MeshBuilder b, String id, int n) {
  _sportField(
    b,
    id,
    c: n == 2 || n == 3 ? _wood : _green,
    net: n == 13 || n == 14,
  );
  _athlete(
    b,
    id,
    -.63,
    0,
    .08,
    s: .88,
    arm: n == 15 ? .90 : .55,
    stride: n == 8 ? .8 : .26,
  );
  final p = MeshBuilder();
  switch (n) {
    case 1:
      _sportModel(p, id, 8);
      _place(b, p, id, .88, 0, .18, s: .73);
      _sportModel(b, id, 6);
      break;
    case 2:
      b.box(.13, -.55, .64, 1.14, 1.10, .09, _wood, id: id);
      b.box(.20, -.49, .73, 1.0, .98, .025, _green, id: id);
      for (var i = 0; i < 6; i++) {
        _oval(
          b,
          id,
          .41 + (i % 3) * .23,
          -.24 + (i ~/ 3) * .30,
          .80,
          .065,
          .065,
          .065,
          [_red, _gold, _white][i % 3],
        );
      }
      break;
    case 3:
      for (var i = 0; i < 6; i++) {
        _oval(
          b,
          id,
          .67 + (i % 2) * .20,
          -.35 + (i ~/ 2) * .25,
          .36,
          .055,
          .055,
          .24,
          _white,
        );
      }
      _smallSportBall(b, id, -.08, .24, .25, 5, s: .22);
      break;
    case 4:
      _recBike(p, id);
      _place(b, p, id, .48, 0, .08, s: .86);
      break;
    case 5:
      _athlete(b, id, .72, 0, .08, s: .88, c: _white, arm: -.52);
      _rod(
        b,
        id,
        const V3(-.27, .19, .87),
        const V3(.35, .19, 1.12),
        .012,
        _stone,
      );
      break;
    case 6:
      _sportModel(p, id, 27);
      _place(b, p, id, .55, .32, .92, s: .37);
      break;
    case 7:
      _sportModel(p, id, 1);
      _place(b, p, id, -.16, .17, .08, s: .73);
      _smallSportBall(b, id, .36, .13, .14, 18, s: .08);
      break;
    case 8:
      for (final x in [.10, .81]) {
        _rod(b, id, V3(x, 0, .08), V3(x, 0, .75), .032, _stone);
      }
      _rod(b, id, const V3(.10, 0, .75), const V3(.81, 0, .75), .030, _wood);
      break;
    case 9:
      _sportModel(p, id, 10);
      _place(b, p, id, .55, .20, .08, s: .72);
      break;
    case 10:
    case 16:
      _athlete(
        b,
        id,
        .66,
        0,
        .08,
        s: .88,
        arm: -.70,
        stride: .45,
        c: n == 10 ? _white : _red,
      );
      if (n == 16) b.box(-.79, -.54, .12, 1.58, 1.08, .05, _navy, id: id);
      break;
    case 12:
      b.box(.04, -.17, .20, 1.12, .34, .07, _wood, id: id);
      for (final x in [.16, 1.0])
        for (final y in [-.14, .14]) {
          {
            _vWheel(b, id, x, y, .13, .09);
          }
        }
      break;
    case 13:
      b.box(.15, -.45, .61, 1.10, .90, .08, _navy, id: id);
      _smallSportBall(b, id, .51, .21, .75, 3, s: .08);
      break;
    case 14:
      _sportModel(p, id, 2);
      _place(b, p, id, .62, .17, .08, s: .65);
      break;
    case 15:
      _sportModel(p, id, 19);
      _place(b, p, id, .54, 0, .79, s: .73);
      break;
    case 17:
      for (var i = 0; i < 3; i++) {
        _studyLine(
          b,
          id,
          -1.15,
          -.47 + i * .43,
          1.15,
          -.47 + i * .43,
          c: _white,
          z: .14,
        );
      }
      _athlete(b, id, .63, .32, .08, s: .89, stride: .94, c: _red);
      break;
    case 18:
      _quadStudy(p, id, c: _wood, leg: .66, neck: .35, mane: true);
      _place(b, p, id, .40, 0, .08, s: .73);
      _athlete(b, id, .40, 0, .96, s: .53, c: _red);
      break;
  }
}

void _winterSport(MeshBuilder b, String id, int n) {
  _ground(b, id, w: 3.0, d: 2.0, c: n <= 6 ? _white : _waterLand);
  final p = MeshBuilder();
  if (n <= 3) {
    _sportModel(p, id, n == 2 ? 23 : 24);
    _place(b, p, id, 0, 0, .08, s: .91);
    _athlete(b, id, 0, 0, .18, s: .95, stride: n == 3 ? .58 : .25, arm: .57);
    if (n != 2)
      for (final x in [-.41, .41]) {
        _rod(b, id, V3(x, 0, .10), V3(x + .09, 0, .98), .020, _stone);
      }
    if (n == 1) _landTerrain(b, id, (x, y) => .24 + .23 * (y + 1), _white);
  } else if (n == 4 || n == 5) {
    _athlete(
      b,
      id,
      0,
      0,
      .16,
      s: 1.07,
      stride: n == 5 ? .86 : .42,
      arm: n == 5 ? .95 : .27,
    );
    for (final x in [-.23, .23]) {
      _rod(b, id, V3(x, -.15, .12), V3(x, .18, .12), .022, _stone);
    }
  } else if (n == 6) {
    b.box(-.72, -.35, .25, 1.44, .70, .09, _wood, id: id);
    for (final y in [-.33, .33]) {
      _rod(b, id, V3(-.72, y, .12), V3(.72, y, .12), .03, _stone);
    }
    _athlete(b, id, 0, 0, .36, s: .67, stride: .15);
  } else if (n == 7 || n == 9 || n == 10) {
    _sportModel(p, id, n == 7 ? 24 : 23);
    _place(b, p, id, 0, 0, .08, s: .88);
    _athlete(b, id, 0, 0, .18, s: .94, arm: .72);
    if (n == 10) {
      _rod(b, id, const V3(0, 0, .16), const V3(0, 0, 1.63), .027, _stone);
      _animalFin(b, id, [
        const V3(0, 0, 1.60),
        const V3(0, 0, .42),
        const V3(.83, 0, .42),
      ], _gold);
    }
    if (n == 7) {
      _rod(
        b,
        id,
        const V3(.30, .14, .84),
        const V3(1.28, .22, .82),
        .012,
        _white,
      );
    }
  } else if (n == 8)
    _recBoat(b, id, 2);
  else {
    _oval(b, id, 0, 0, .28, .44, .16, .14, _navy);
    _oval(b, id, .55, 0, .30, .17, .15, .14, _skin);
    for (final q in [-1.0, 1.0]) {
      _rod(b, id, V3(-.28, q * .11, .25), V3(-.75, q * .21, .18), .07, _navy);
      _animalFin(b, id, [
        V3(-.73, q * .11, .18),
        V3(-1.12, q * .32, .15),
        V3(-1.06, q * .04, .15),
      ], _gold);
    }
    if (n == 12) {
      _rod(
        b,
        id,
        const V3(-.20, 0, .41),
        const V3(.35, 0, .41),
        .11,
        _silverCity,
      );
    } else {
      _rod(b, id, const V3(.64, .12, .35), const V3(.72, .12, .68), .022, _red);
    }
  }
}

MeshBuilder _sportsVenue(String id, double t) {
  final b = MeshBuilder();
  if (id.startsWith('t119_')) {
    _sportVerb(b, id, t);
  } else {
    final n = int.parse(id.split('_').last);
    if (id.startsWith('t115_')) {
      _venueModel(b, id, n);
    } else if (id.startsWith('t120_'))
      _teamSport(b, id, n);
    else if (id.startsWith('t121_'))
      _individualSport(b, id, n);
    else
      _winterSport(b, id, n);
  }
  return b;
}

String? sportsVenueStudyNote(String id) => sportsVenueIds.contains(id)
    ? 'Original schematic scene for vocabulary recognition. Sports movements and equipment are simplified, not training or safety instructions.'
    : null;

const entertainmentIds = <String>{
  't126_01',
  't126_02',
  't126_03',
  't126_04',
  't126_05',
  't126_06',
  't126_07',
  't126_08',
  't126_09',
  't126_010',
  't126_011',
  't126_012',
  't126_117',
  't126_118',
  't126_119',
  't126_120',
  't126_121',
  't126_123',
  't126_124',
  't126_125',
};
const holidayIds = <String>{
  't127_02',
  't127_03',
  't127_04',
  't127_05',
  't127_08',
  't127_09',
  't127_010',
  't127_011',
  't127_012',
  't127_015',
  't127_016',
  't127_017',
  't127_018',
  't127_019',
};
const celebrationMediaIds = <String>{...entertainmentIds, ...holidayIds};
List<MeshFace> celebrationMediaFaces(String id) =>
    celebrationMediaIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_celebrationMedia(id).faces),
      )
    : const [];
void _showStage(MeshBuilder b, String id, {Color c = _red}) {
  _ground(b, id, w: 2.8, d: 1.9, c: _wood);
  b.box(-1.40, -.88, .08, 2.8, .14, 1.67, _ink, id: id);
  for (final x in [-1.22, 1.22])
    for (var i = 0; i < 5; i++) {
      {
        b.box(x - .15 + i * .06, -.70, .08, .06, .20, 1.67, c, id: id);
      }
    }
  b.box(-1.40, -.73, 1.62, 2.8, .24, .15, c, id: id);
}

void _showScreen(MeshBuilder b, String id, {bool tv = true}) {
  b.box(-1.05, -.15, .24, 2.10, .30, 1.34, _ink, id: id);
  b.box(-.94, .154, .36, 1.88, .025, 1.09, _glass, id: id);
  if (tv) {
    for (final x in [-.70, .70]) {
      _rod(b, id, V3(x, 0, .24), V3(x, .20, .08), .04, _stone);
    }
  }
}

void _showScene(MeshBuilder b, String id, int n) {
  if (n == 1) {
    _showScreen(b, id, tv: false);
    for (var i = 0; i < 3; i++) {
      _travelSeat(b, id, -.67 + i * .67, .66, .08, s: .67);
    }
    return;
  }
  if (n == 3 || n >= 117) {
    _showScreen(b, id);
    final screen = MeshBuilder();
    switch (n) {
      case 3:
        _person(screen, id, 0, 0, s: .83);
        _computer(screen, id, .72, 0, .08, s: .55);
        break;
      case 117:
        _desk(screen, id);
        _person(screen, id, 0, -.37, s: .83);
        _paper(screen, id, .56, .30, .88, w: .38, h: .39, lines: 4);
        break;
      case 118:
      case 121:
        _bench(screen, id, 0, 0, s: 1.5);
        _person(screen, id, -.55, .25, s: .85, c: _pink);
        _person(screen, id, .55, .25, s: .85, c: _navy);
        if (n == 121) {
          _flower(screen, id, 0, .30, .12, _red);
        } else {
          _oval(screen, id, 0, .33, .46, .17, .10, .09, _gold);
        }
        break;
      case 119:
        _person(screen, id, 0, 0, s: .95, c: _gold);
        _oval(screen, id, 0, 0, 1.20, .25, .25, .23, _pink);
        _animalEye(screen, id, .09, .23, 1.24, 1.1);
        break;
      case 120:
        _person(screen, id, -.62, 0, s: .92);
        _person(screen, id, .62, 0, s: .92, c: _green);
        _rod(
          screen,
          id,
          const V3(-.24, .14, .79),
          const V3(.03, .14, 1.09),
          .044,
          _ink,
        );
        break;
      case 123:
        for (final x in [-.65, .65]) {
          screen.box(x - .31, -.19, .08, .62, .38, .73, _navy, id: id);
          _person(screen, id, x, -.33, s: .69, c: _green);
          _oval(screen, id, x, 0, .86, .10, .10, .04, _red);
        }
        break;
      case 124:
        _childToys(screen, id);
        _person(screen, id, .54, -.30, s: .81, c: _purple);
        break;
      case 125:
        _shop(screen, id, 'department', _green);
        break;
    }
    _place(b, screen, id, 0, .21, .39, s: .59);
    return;
  }
  if (n == 4) {
    _mediaRadio(b, id, 5);
    return;
  }
  _showStage(b, id, c: n == 11 ? _purple : _red);
  switch (n) {
    case 2:
      _person(b, id, -.64, .03, s: 1.08);
      _person(b, id, .65, .03, s: 1.08, c: _pink);
      break;
    case 5:
      _person(b, id, 0, .03, s: 1.20);
      _rod(
        b,
        id,
        const V3(.26, .17, .92),
        const V3(.44, .17, 1.23),
        .045,
        _ink,
      );
      _oval(b, id, .44, .17, 1.26, .085, .075, .09, _stone);
      break;
    case 6:
      _person(b, id, -.64, 0, s: 1.05);
      final p = MeshBuilder();
      _musicDrums(p, id);
      _place(b, p, id, .64, .05, .08, s: .64);
      break;
    case 7:
      _athlete(b, id, 0, 0, .08, s: 1.19, stride: .8, arm: 1.0, c: _pink);
      b.cylinder(0, 0, .65, .20, .14, _pink, id: id, sides: 32, topRadius: .49);
      break;
    case 8:
      _person(b, id, -.25, 0, s: 1.25, c: _navy);
      _openBook(b, id, x: .59, y: .37, z: .81, s: .47);
      _rod(
        b,
        id,
        const V3(.72, .20, .08),
        const V3(.72, .20, .81),
        .025,
        _stone,
      );
      break;
    case 9:
      final p = MeshBuilder();
      _quadStudy(p, id, c: _wood, neck: .35, leg: .68, mane: true);
      _place(b, p, id, .42, 0, .08, s: .72);
      _person(b, id, -.82, 0, s: .88, c: _tan);
      break;
    case 10:
    case 11:
      _oval(b, id, 0, .02, .94, .53, .13, .62, _wall);
      for (final x in [-.19, .19]) {
        _oval(b, id, x, .145, 1.12, .070, .020, .085, _ink);
      }
      for (var i = 0; i < 16; i++) {
        final a = i * math.pi / 16, q = (i + 1) * math.pi / 16;
        _rod(
          b,
          id,
          V3(
            .27 * math.cos(a),
            .15,
            .79 + (n == 10 ? -.12 : .12) * math.sin(a),
          ),
          V3(
            .27 * math.cos(q),
            .15,
            .79 + (n == 10 ? -.12 : .12) * math.sin(q),
          ),
          .021,
          _ink,
        );
      }
      break;
    case 12:
      _planet(b, id, 7, x: -.65, z: .75, s: .51);
      _planet(b, id, 4, x: .64, z: 1.04, s: .41);
      _person(b, id, 0, .47, s: .88, c: _white);
      break;
  }
}

void _holidayHeart(
  MeshBuilder b,
  String id, {
  double x = 0,
  double z = .58,
  double s = 1,
}) {
  for (final q in [-1.0, 1.0]) {
    _oval(
      b,
      id,
      x + q * .17 * s,
      0,
      z + .15 * s,
      .22 * s,
      .10 * s,
      .21 * s,
      _red,
    );
  }
  b.face(
    [
      V3(x - .38 * s, 0, z + .12 * s),
      V3(x + .38 * s, 0, z + .12 * s),
      V3(x, 0, z - .39 * s),
    ],
    _red,
    id: id,
  );
  b.face(
    [
      V3(x - .38 * s, .10 * s, z + .12 * s),
      V3(x, .10 * s, z - .39 * s),
      V3(x + .38 * s, .10 * s, z + .12 * s),
    ],
    _red,
    id: id,
  );
}

void _holidayTurkey(MeshBuilder b, String id) {
  _oval(b, id, 0, 0, .48, .59, .37, .31, _wood);
  for (final q in [-1.0, 1.0]) {
    _rod(b, id, V3(.39, q * .25, .47), V3(.69, q * .37, .34), .125, _wood);
    _rod(b, id, V3(.69, q * .37, .34), V3(.84, q * .41, .31), .048, _white);
  }
  b.vessel(0, 0, .08, .80, .08, _white, _white, id: id, wall: .035, sides: 40);
}

void _holidayFeast(MeshBuilder b, String id) {
  _jobTable(b, id);
  final p = MeshBuilder();
  _holidayTurkey(p, id);
  _place(b, p, id, 0, 0, .76, s: .69);
  for (final x in [-.47, .47]) {
    b.vessel(
      x,
      .33,
      .77,
      .20,
      .06,
      _white,
      _white,
      id: id,
      wall: .03,
      sides: 24,
    );
    for (var i = 0; i < 3; i++) {
      _oval(b, id, x - .09 + i * .09, .33, .88, .06, .06, .05, _green);
    }
  }
}

void _holidayModel(MeshBuilder b, String id, int n) {
  switch (n) {
    case 2:
      _ground(b, id, w: 3, d: 1.8, c: _road);
      for (var i = 0; i < 4; i++) {
        final x = -1.02 + i * .68;
        _person(b, id, x, 0, s: .86, c: [_red, _gold, _green, _navy][i]);
        _partyBalloon(b, id, x, .06, 1.48, [_red, _gold, _green, _navy][i]);
      }
      break;
    case 3:
      for (var i = 0; i < 40; i++) {
        final x = 1.02 * math.sin(i * 2.4),
            y = .65 * math.cos(i * 2.4),
            z = .18 + (i % 9) * .13;
        b.box(
          x,
          y,
          z,
          .09,
          .055,
          .035,
          [_red, _gold, _navy, _pink, _green][i % 5],
          id: id,
        );
      }
      break;
    case 4:
      _holidayHeart(b, id);
      _flower(b, id, .75, 0, .10, _red);
      break;
    case 5:
      _paper(b, id, 0, 0, .08, w: 1.10, h: 1.37, lines: 3, c: _pink);
      final p = MeshBuilder();
      _holidayHeart(p, id);
      _place(b, p, id, 0, .08, .90, s: .46);
      break;
    case 8:
      for (var j = 0; j < 3; j++) {
        final x = -.70 + j * .70, z = .70 + j * .24;
        for (var i = 0; i < 15; i++) {
          final a = i * math.pi * 2 / 15;
          _rod(
            b,
            id,
            V3(x, 0, z),
            V3(x + .40 * math.cos(a), .06 * math.sin(a), z + .40 * math.sin(a)),
            .013,
            [_gold, _red, _glass][j],
          );
        }
      }
      break;
    case 9:
      _rod(
        b,
        id,
        const V3(-.55, 0, .08),
        const V3(-.55, 0, 1.60),
        .032,
        _stone,
      );
      for (var i = 0; i < 7; i++) {
        b.box(
          -.52,
          -.04,
          .82 + i * .105,
          1.20,
          .08,
          .105,
          i.isEven ? _red : _white,
          id: id,
        );
      }
      b.box(-.52, .042, 1.15, .51, .022, .40, _navy, id: id);
      for (var i = 0; i < 5; i++)
        for (var j = 0; j < 3; j++) {
          {
            _oval(
              b,
              id,
              -.46 + i * .10,
              .068,
              1.22 + j * .11,
              .021,
              .009,
              .020,
              _white,
            );
          }
        }
      break;
    case 10:
    case 11:
      for (var i = 0; i < 10; i++) {
        final a = i * math.pi / 5;
        _oval(
          b,
          id,
          .22 * math.cos(a),
          .22 * math.sin(a),
          .58,
          .34,
          .34,
          .44,
          _gold,
        );
      }
      _rod(b, id, const V3(0, 0, .97), const V3(.08, 0, 1.18), .063, _green);
      for (final q in [-1.0, 1.0]) {
        b.face(
          [
            V3(q * .23 - .10, .53, .72),
            V3(q * .23 + .10, .53, .72),
            V3(q * .23, .53, .91),
          ],
          _ink,
          id: id,
        );
      }
      b.box(-.29, .54, .38, .58, .025, .10, _ink, id: id);
      if (n == 10) {
        _partyBalloon(b, id, .78, .10, 1.30, _purple);
        _person(b, id, -.79, 0, s: .62, c: _ink);
      }
      break;
    case 12:
      _oval(b, id, 0, 0, .70, .52, .14, .62, _purple);
      for (final q in [-1.0, 1.0]) {
        _oval(b, id, q * .19, .14, .85, .14, .021, .10, _ink);
      }
      b.box(-.18, .15, .40, .36, .025, .08, _ink, id: id);
      break;
    case 15:
      _holidayFeast(b, id);
      _flower(b, id, -.91, .03, .08, _gold);
      break;
    case 16:
      _holidayFeast(b, id);
      break;
    case 17:
      _holidayTurkey(b, id);
      break;
    case 18:
      _rod(b, id, const V3(0, 0, .08), const V3(0, 0, 1.61), .06, _wood);
      for (var i = 0; i < 4; i++) {
        b.cylinder(
          0,
          0,
          .24 + i * .34,
          .69 - i * .14,
          .64,
          _green,
          id: id,
          sides: 28,
          topRadius: .025,
        );
        for (var j = 0; j < 6; j++) {
          final a = j * math.pi / 3, r = .53 - i * .10;
          _oval(
            b,
            id,
            r * math.cos(a),
            r * math.sin(a),
            .45 + i * .34,
            .065,
            .065,
            .065,
            j.isEven ? _red : _gold,
          );
        }
      }
      _partyGift(b, id, .67, .38, .08, s: .56);
      break;
    case 19:
      _oval(b, id, 0, 0, .65, .52, .52, .52, _red);
      b.cylinder(0, 0, 1.17, .12, .10, _gold, id: id, sides: 24);
      _officeLoop(b, id, 0, 0, 1.33, .09, .09, .018, _stone);
      for (var i = 0; i < 8; i++) {
        final a = i * math.pi / 4;
        _oval(
          b,
          id,
          .43 * math.cos(a),
          .43 * math.sin(a),
          .92,
          .07,
          .07,
          .04,
          _gold,
        );
      }
      break;
  }
}

MeshBuilder _celebrationMedia(String id) {
  final b = MeshBuilder(), n = int.parse(id.split('_').last);
  if (id.startsWith('t126_')) {
    _showScene(b, id, n);
  } else {
    _holidayModel(b, id, n);
  }
  return b;
}

String? celebrationMediaStudyNote(String id) => celebrationMediaIds.contains(id)
    ? 'Original contextual vocabulary model. Celebrations and entertainment formats vary across cultures.'
    : null;

const reconciledSourceIds = <String>{
  't002_0B',
  't007_04',
  't010_010',
  't016_026',
  't031_017',
  't031_018',
  't045_03',
  't047_017',
  't052_140',
  't052_141',
  't053_131',
  't053_133',
  't055_05',
  't065_126',
  't067_122',
  't080_012',
  't101_014',
  't125_09',
  't127_01',
};
const provisionalSourceIds = <String>{
  't002_0B',
  't010_010',
  't016_026',
  't031_017',
  't031_018',
};
bool hasReconciledSourceAction(String id) => id == 't002_0B';
List<MeshFace> reconciledSourceFaces(String id) =>
    reconciledSourceIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_reconciledSource(id, .35).faces),
      )
    : const [];
List<MeshFace> reconciledSourceActionFaces(String id, double t) =>
    hasReconciledSourceAction(id)
    ? List.unmodifiable(
        _reconciledSource(
          id,
          t.isFinite ? t.clamp(0.0, 1.0).toDouble() : 0.0,
        ).faces,
      )
    : const [];
void _sourceSurname(MeshBuilder b, String id, double t) {
  // The extracted entry contains only an example surname. Do not infer its missing instruction.
  b.box(-1.30, -.61, .08, 2.60, 1.22, .07, _white, id: id);
  final glyphs = <List<List<double>>>[
    [
      [0, 1, 0, 0],
      [0, 0, .60, 0],
    ],
    [
      [0, 0, .30, 1],
      [.30, 1, .60, 0],
      [.12, .42, .48, .42],
    ],
    [
      [0, 0, 0, 1],
      [0, 1, .45, 1],
      [.45, 1, .60, .80],
      [.60, .80, .45, .53],
      [.45, .53, 0, .53],
      [.23, .53, .60, 0],
    ],
    [
      [.60, 1, .12, 1],
      [.12, 1, 0, .78],
      [0, .78, .60, .26],
      [.60, .26, .48, 0],
      [.48, 0, 0, 0],
    ],
    [
      [.12, 0, .48, 0],
      [.48, 0, .60, .20],
      [.60, .20, .60, .80],
      [.60, .80, .48, 1],
      [.48, 1, .12, 1],
      [.12, 1, 0, .80],
      [0, .80, 0, .20],
      [0, .20, .12, 0],
    ],
    [
      [0, 0, 0, 1],
      [0, 1, .60, 0],
      [.60, 0, .60, 1],
    ],
  ];
  for (var i = 0; i < glyphs.length; i++) {
    final x = -1.07 + i * .38;
    for (final p in glyphs[i]) {
      _studyLine(
        b,
        id,
        x + p[0] * .44,
        -.13 + p[1] * .37,
        x + p[2] * .44,
        -.13 + p[3] * .37,
        c: _navy,
        r: .014,
        z: .16,
      );
    }
  }
  _lessonPencil(b, id, -.88 + 1.75 * t, -.40, .21, s: .57);
}

void _sourceShirt(MeshBuilder b, String id, {bool cuff = false}) {
  b.box(-.34, -.14, .36, .68, .28, 1.0, _navy, id: id);
  for (final q in [-1.0, 1.0]) {
    _rod(b, id, V3(q * .33, 0, 1.23), V3(q * .67, 0, .91), .14, _navy);
    _rod(b, id, V3(q * .67, 0, .91), V3(q * .73, 0, .39), .12, _navy);
    _rod(
      b,
      id,
      V3(q * .73, 0, .39),
      V3(q * .73, 0, .53),
      .128,
      cuff ? _gold : _glass,
    );
  }
  _animalFin(b, id, [
    const V3(-.18, .146, 1.36),
    const V3(0, .146, 1.08),
    const V3(.18, .146, 1.36),
  ], _glass);
  for (var i = 0; i < 5; i++) {
    _oval(b, id, 0, .15, .46 + i * .16, .025, .018, .025, _white);
  }
}

MeshBuilder _reconciledSource(String id, double t) {
  final b = MeshBuilder();
  switch (id) {
    case 't002_0B':
      _sourceSurname(b, id, t);
      break;
    case 't007_04':
      _ground(b, id, c: _white);
      _person(b, id, -.56, 0, s: 1.14, c: _navy);
      _oval(b, id, -.56, 0, .99, .22, .14, .08, _red);
      _rod(b, id, const V3(.57, 0, .29), const V3(.57, 0, 1.32), .09, _white);
      _rod(
        b,
        id,
        const V3(.57, .095, .29),
        const V3(.57, .095, .55),
        .028,
        _red,
      );
      _oval(b, id, .57, .06, .23, .14, .12, .14, _red);
      for (var i = 0; i < 7; i++) {
        b.box(.65, -.01, .35 + i * .13, .08, .025, .014, _stone, id: id);
      }
      break;
    case 't010_010':
      // Show only the recovered spatial relation; neutral third box is explicitly an example.
      _ground(b, id, w: 3, d: 1.6, c: _wall);
      for (var i = 0; i < 3; i++) {
        b.box(
          -1.18 + i * .82,
          -.30,
          .08,
          .72,
          .60,
          .68,
          [_purple, _pink, _stone][i],
          id: id,
        );
      }
      break;
    case 't016_026':
      // Literal sight/vision example, not an inferred diagnosis.
      _oval(b, id, -.44, 0, .71, .53, .16, .33, _white);
      _oval(b, id, -.44, .14, .71, .18, .055, .18, _navy);
      _oval(b, id, -.44, .19, .71, .085, .025, .085, _ink);
      _paper(b, id, .69, 0, .12, w: .62, h: 1.11, lines: 0);
      for (var i = 0; i < 4; i++) {
        final y = .05, z = 1.02 - i * .21, w = .25 - i * .043;
        _rod(b, id, V3(.61, y, z), V3(.61, y, z + w), .017, _ink);
        for (final zz in [z, z + w / 2, z + w]) {
          _rod(b, id, V3(.61, y, zz), V3(.61 + w, y, zz), .013, _ink);
        }
      }
      break;
    case 't031_017':
      // Toilet is a provisional bathroom-context reading; original page must confirm it.
      b.vessel(
        0,
        .13,
        .18,
        .43,
        .25,
        _white,
        _white,
        id: id,
        wall: .07,
        sides: 32,
      );
      b.cylinder(0, .10, .08, .24, .15, _white, id: id, sides: 28);
      b.box(-.43, -.43, .25, .86, .36, .77, _white, id: id);
      b.box(-.45, -.45, 1.02, .90, .40, .08, _stone, id: id);
      b.vessel(
        0,
        .13,
        .43,
        .45,
        .05,
        _white,
        _white,
        id: id,
        wall: .075,
        sides: 32,
      );
      break;
    case 't031_018':
      // Mirror is a provisional bathroom-context reading; original page must confirm it.
      b.box(-.55, -.08, .08, 1.10, .16, 1.46, _wood, id: id);
      b.box(-.47, .083, .16, .94, .025, 1.30, _glass, id: id);
      for (var i = 0; i < 3; i++) {
        _rod(
          b,
          id,
          V3(-.42, .111, .32 + i * .22),
          V3(.41, .111, .83 + i * .22),
          .013,
          _white,
        );
      }
      break;
    case 't045_03':
      b.box(-.65, -.44, .08, 1.30, .88, .12, _glass, id: id);
      for (final x in [-.65, .58]) {
        b.box(x, -.44, .20, .07, .88, .53, _glass, id: id);
      }
      for (final y in [-.44, .37]) {
        b.box(-.58, y, .20, 1.16, .07, .53, _glass, id: id);
      }
      b.box(-.68, -.47, .73, 1.36, .94, .10, _navy, id: id);
      for (final x in [-.68, .58]) {
        b.box(x, -.15, .62, .10, .30, .14, _navy, id: id);
      }
      break;
    case 't047_017':
      foodPlate(b, id, radius: .90);
      foodPrism(
        b,
        id,
        const [
          Offset(-.63, -.29),
          Offset(-.34, -.48),
          Offset(.48, -.37),
          Offset(.64, .02),
          Offset(.38, .44),
          Offset(-.53, .27),
        ],
        .12,
        .15,
        _wood,
      );
      for (var i = 0; i < 35; i++) {
        final x = -.48 + (i % 7) * .15, y = -.29 + (i ~/ 7) * .14;
        _oval(b, id, x, y, .28, .033, .03, .019, _gold);
      }
      _oval(b, id, .62, .35, .17, .17, .12, .08, _gold);
      break;
    case 't052_140':
      for (final q in [-1.0, 1.0]) {
        foodPrism(
          b,
          id,
          [
            const Offset(0, 0),
            Offset(q * .65, -.38),
            Offset(q * .65, .38),
            Offset(q * .15, .12),
          ],
          .10,
          .14,
          _navy,
        );
      }
      b.box(-.14, -.17, .12, .28, .34, .19, _navy, id: id);
      break;
    case 't052_141':
      for (final y in [-.29, .29]) {
        _rod(b, id, V3(-.52, y, .16), V3(.52, y, .16), .072, _gold);
      }
      for (final x in [-.52, .52]) {
        _rod(b, id, V3(x, -.29, .16), V3(x, .29, .16), .072, _gold);
      }
      _rod(b, id, const V3(-.52, 0, .18), const V3(.38, 0, .18), .035, _gold);
      break;
    case 't053_131':
      _sourceShirt(b, id);
      break;
    case 't053_133':
      for (final x in [-.36, .36]) {
        _oval(b, id, x, .12, .29, .25, .55, .22, _fur);
        b.box(x - .22, -.39, .08, .44, .95, .08, _stone, id: id);
        b.box(x - .18, -.32, .30, .36, .32, .28, _wood, id: id);
        for (var i = 0; i < 4; i++) {
          _rod(
            b,
            id,
            V3(x - .13, -.20 + i * .10, .52),
            V3(x + .13, -.16 + i * .10, .52),
            .022,
            _tan,
          );
        }
        for (var i = 0; i < 5; i++) {
          _rod(
            b,
            id,
            V3(x - .16 + i * .07, .28, .43),
            V3(x - .13 + i * .07, .41, .40),
            .012,
            _stone,
          );
        }
      }
      break;
    case 't055_05':
      _sourceShirt(b, id, cuff: true);
      break;
    case 't065_126':
      _ground(b, id);
      _person(b, id, -.62, 0, s: 1.10, c: _navy);
      _lawBadge(b, id, -.73, .17, .98);
      final p = MeshBuilder();
      _car(p, id, c: _white, kind: 2, length: 2.18, height: .56);
      p.box(-.22, -.12, 1.03, .44, .24, .09, _red, id: id);
      _cross(p, id, -.17, .31, .69, .49, _red);
      _place(b, p, id, .57, .14, .08, s: .61);
      break;
    case 't067_122':
      _shop(b, id, 'books', _navy);
      final p = MeshBuilder();
      _officePrinter(p, id, 2);
      _place(b, p, id, .18, .42, .08, s: .66);
      break;
    case 't080_012':
      _rod(b, id, const V3(0, 0, .08), const V3(0, 0, 1.34), .035, _stone);
      _rod(b, id, const V3(0, 0, 1.24), const V3(0, .06, 1.24), .49, _white);
      for (var i = 0; i < 36; i++) {
        final a = i * math.pi / 18, q = (i + 1) * math.pi / 18;
        _rod(
          b,
          id,
          V3(.43 * math.cos(a), .07, 1.24 + .43 * math.sin(a)),
          V3(.43 * math.cos(q), .07, 1.24 + .43 * math.sin(q)),
          .045,
          _red,
        );
      }
      _rod(
        b,
        id,
        const V3(-.16, .08, .91),
        const V3(-.16, .08, 1.51),
        .035,
        _ink,
      );
      _rod(
        b,
        id,
        const V3(-.16, .08, 1.51),
        const V3(.10, .08, 1.51),
        .035,
        _ink,
      );
      _rod(
        b,
        id,
        const V3(.10, .08, 1.51),
        const V3(.18, .08, 1.35),
        .035,
        _ink,
      );
      _rod(
        b,
        id,
        const V3(.18, .08, 1.35),
        const V3(-.16, .08, 1.26),
        .035,
        _ink,
      );
      _rod(
        b,
        id,
        const V3(-.32, .10, 1.55),
        const V3(.32, .10, .93),
        .041,
        _red,
      );
      break;
    case 't101_014':
      _oval(b, id, 0, 0, .43, .62, .35, .34, _tan);
      _oval(b, id, .43, 0, .52, .32, .29, .27, _tan);
      _oval(b, id, -.24, .23, .51, .30, .14, .25, _white);
      _animalEye(b, id, .56, .27, .61, 1);
      for (final q in [-1.0, 1.0]) {
        _oval(b, id, .31, q * .21, .73, .09, .05, .085, _fur);
        _oval(b, id, .36, q * .25, .12, .14, .11, .08, _tan);
      }
      break;
    case 't125_09':
      b.box(-.29, -.10, .08, .58, .20, 1.51, _ink, id: id);
      _oval(b, id, 0, .105, 1.45, .095, .028, .09, _red);
      for (var i = 0; i < 4; i++)
        for (var j = 0; j < 3; j++) {
          {
            b.box(
              -.21 + j * .15,
              .104,
              .43 + i * .17,
              .11,
              .025,
              .11,
              _stone,
              id: id,
            );
          }
        }
      _rod(b, id, const V3(0, .108, .28), const V3(0, .145, .28), .105, _navy);
      break;
    case 't127_01':
      _rod(b, id, const V3(0, 0, .86), const V3(0, .12, .86), .58, _white);
      _rod(b, id, const V3(0, .125, .86), const V3(0, .15, 1.34), .027, _ink);
      _rod(
        b,
        id,
        const V3(0, .15, .86),
        const V3(.025, .15, 1.18),
        .023,
        _navy,
      );
      for (var i = 0; i < 12; i++) {
        final a = i * math.pi / 6;
        _rod(
          b,
          id,
          V3(.43 * math.cos(a), .14, .86 + .43 * math.sin(a)),
          V3(.50 * math.cos(a), .14, .86 + .50 * math.sin(a)),
          .016,
          _ink,
        );
      }
      for (var i = 0; i < 18; i++) {
        b.box(
          .92 * math.sin(i * 2.4),
          .24,
          .15 + i * .073,
          .07,
          .045,
          .036,
          [_red, _gold, _green, _navy][i % 4],
          id: id,
        );
      }
      break;
  }
  return b;
}

String? reconciledSourceStudyNote(String id) => switch (id) {
  't002_0B' => 'Source review required: the extracted label is only an example surname. The original action instruction is unavailable.',
  't010_010' => 'Source review required: the last box color is missing. The gray box is a neutral example of the between relationship, not a recovered source color.',
  't016_026' => 'Source review required: literal sight/vision is shown. The original disability-related wording may be incomplete.',
  't031_017' => 'Source review required: toilet is a provisional bathroom-context interpretation of an unreadable label.',
  't031_018' => 'Source review required: mirror is a provisional bathroom-context interpretation of an unreadable label.',
  't067_122' => 'Copy shop is a contextual expansion of the incomplete street-shop label; original page review remains advisable.',
  't127_01' => 'New Year is a contextual expansion of the incomplete holiday label; no specific day is assumed.',
  _ =>
    reconciledSourceIds.contains(id)
        ? 'Original study geometry for a contextually corrected extraction error. Stable source ID retained; visual approval remains separate.'
        : null,
};
