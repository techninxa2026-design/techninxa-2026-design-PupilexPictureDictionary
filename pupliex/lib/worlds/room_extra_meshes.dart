import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'mesh_world.dart';

/// Standalone room study objects complement the existing interactive worlds.
const kitchenExtraIds = <String>{'t028_05', 't028_021'};
const diningExtraIds = <String>{
  't029_03',
  't029_05',
  't029_06',
  't029_010',
  't029_011',
  't029_012',
  't029_013',
  't029_018',
  't029_019',
  't029_023',
  't029_027',
};
const livingExtraIds = <String>{
  't030_03',
  't030_04',
  't030_05',
  't030_010',
  't030_011',
  't030_013',
  't030_022',
  't030_025',
};
const bathExtraIds = <String>{'t031_05', 't031_07', 't031_09', 't031_014'};
const bedExtraIds = <String>{
  't032_010',
  't032_013',
  't032_014',
  't032_022',
  't032_024',
  't032_026',
  't032_027',
};
const childrenExtraIds = <String>{
  't033_01',
  't033_02',
  't033_03',
  't033_04',
  't033_05',
  't033_06',
  't033_07',
  't033_08',
  't033_09',
  't033_010',
  't033_011',
  't033_012',
  't033_013',
  't033_014',
  't033_015',
  't033_016',
  't033_017',
  't033_018',
  't033_019',
  't033_020',
  't033_021',
  't033_022',
  't033_023',
  't033_024',
};
const roomExtraIds = <String>{
  ...kitchenExtraIds,
  ...diningExtraIds,
  ...livingExtraIds,
  ...bathExtraIds,
  ...bedExtraIds,
  ...childrenExtraIds,
};
List<MeshFace> roomExtraFaces(String id) => roomExtraIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_build(id).faces),
      )
    : const [];
const _steel = Color(0xffa9bfc6),
    _ink = Color(0xff40535d),
    _cream = Color(0xfff2e8d7),
    _teal = Color(0xff528e89),
    _blue = Color(0xff679bbb),
    _wood = Color(0xffab815c),
    _gold = Color(0xffdfbb71),
    _red = Color(0xffc97860),
    _white = Color(0xfffaf7f0);

void _rod(MeshBuilder b, String id, V3 a, V3 c, double radius, Color color) {
  final axis = (c - a).normal;
  if (axis.dot(axis) == 0) return;
  final u = axis
      .cross(axis.z.abs() > .8 ? const V3(1, 0, 0) : const V3(0, 0, 1))
      .normal;
  final v = axis.cross(u).normal;
  List<V3> ring(V3 p) => [
    for (var i = 0; i < 12; i++)
      V3(
        p.x +
            radius *
                (u.x * math.cos(i * math.pi / 6) +
                    v.x * math.sin(i * math.pi / 6)),
        p.y +
            radius *
                (u.y * math.cos(i * math.pi / 6) +
                    v.y * math.sin(i * math.pi / 6)),
        p.z +
            radius *
                (u.z * math.cos(i * math.pi / 6) +
                    v.z * math.sin(i * math.pi / 6)),
      ),
  ];
  final lo = ring(a), hi = ring(c);
  b.face(lo.reversed.toList(), color, id: id);
  b.face(hi, color, id: id);
  for (var i = 0; i < 12; i++) {
    final j = (i + 1) % 12;
    b.face([lo[i], lo[j], hi[j], hi[i]], color, id: id);
  }
}

void _bowl(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double rx,
  double ry,
  double h,
  Color color, {
  double wall = .045,
}) {
  const n = 32;
  final outer = [
    for (var j = 0; j <= 6; j++)
      [
        for (var i = 0; i < n; i++)
          V3(
            x +
                rx *
                    (.36 + .64 * math.sin(j * math.pi / 12)) *
                    math.cos(i * 2 * math.pi / n),
            y +
                ry *
                    (.36 + .64 * math.sin(j * math.pi / 12)) *
                    math.sin(i * 2 * math.pi / n),
            z + h * j / 6,
          ),
      ],
  ];
  final inner = [
    for (var j = 0; j <= 6; j++)
      [
        for (var i = 0; i < n; i++)
          V3(
            x +
                (rx - wall) *
                    (.36 + .64 * math.sin(j * math.pi / 12)) *
                    math.cos(i * 2 * math.pi / n),
            y +
                (ry - wall) *
                    (.36 + .64 * math.sin(j * math.pi / 12)) *
                    math.sin(i * 2 * math.pi / n),
            z + wall + (h - wall) * j / 6,
          ),
      ],
  ];
  b.face(outer.first.reversed.toList(), color, id: id);
  b.face(inner.first, color, id: id);
  for (var i = 0; i < n; i++) {
    final k = (i + 1) % n;
    b.face(
      [outer.last[i], outer.last[k], inner.last[k], inner.last[i]],
      color,
      id: id,
    );
    for (var j = 0; j < 6; j++) {
      b.face(
        [outer[j][i], outer[j][k], outer[j + 1][k], outer[j + 1][i]],
        color,
        id: id,
      );
      b.face(
        [inner[j][k], inner[j][i], inner[j + 1][i], inner[j + 1][k]],
        color,
        id: id,
      );
    }
  }
}

void _handle(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double rx,
  double rz,
  Color c,
) {
  for (var i = 0; i < 18; i++) {
    V3 p(int i) {
      final a = -math.pi / 2 + i * math.pi / 18;
      return V3(x + rx * math.cos(a), y, z + rz * math.sin(a));
    }

    _rod(b, id, p(i), p(i + 1), .049, c);
  }
}

void _table(MeshBuilder b, String id) {
  for (final x in [-.82, .82])
    for (final y in [-.58, .58]) {
      {
        b.box(x - .045, y - .045, 0, .09, .09, .83, _wood, id: id);
      }
    }
  b.box(-1, -.76, .83, 2, 1.52, .11, _wood, id: id);
}

void _orb(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double rx,
  double ry,
  double rz,
  Color color,
) {
  const n = 16, m = 8;
  V3 p(int i, int j) {
    final a = i * 2 * math.pi / n, t = j * math.pi / m;
    return V3(
      x + rx * math.cos(a) * math.sin(t),
      y + ry * math.sin(a) * math.sin(t),
      z - rz * math.cos(t),
    );
  }

  for (var j = 0; j < m; j++)
    for (var i = 0; i < n; i++) {
      final k = (i + 1) % n;
      if (j == 0) {
        b.face([p(i, j), p(k, j + 1), p(i, j + 1)], color, id: id);
      } else if (j == m - 1) {
        b.face([p(i, j), p(k, j), p(i, j + 1)], color, id: id);
      } else {
        b.face([p(i, j), p(k, j), p(k, j + 1), p(i, j + 1)], color, id: id);
      }
    }
}

void _bear(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double s,
  Color c,
) {
  _orb(b, id, x, y, z + .48 * s, .34 * s, .25 * s, .42 * s, c);
  _orb(b, id, x, y, z + .99 * s, .33 * s, .28 * s, .31 * s, c);
  for (final d in [-1.0, 1.0]) {
    _orb(b, id, x + d * .25 * s, y, z + 1.23 * s, .13 * s, .10 * s, .15 * s, c);
    _orb(b, id, x + d * .36 * s, y, z + .57 * s, .16 * s, .16 * s, .23 * s, c);
    _orb(
      b,
      id,
      x + d * .23 * s,
      y + .15 * s,
      z + .17 * s,
      .20 * s,
      .23 * s,
      .17 * s,
      c,
    );
    _orb(
      b,
      id,
      x + d * .12 * s,
      y + .25 * s,
      z + 1.05 * s,
      .035 * s,
      .025 * s,
      .035 * s,
      _ink,
    );
  }
  _orb(b, id, x, y + .26 * s, z + .93 * s, .15 * s, .10 * s, .12 * s, _cream);
  _orb(b, id, x, y + .35 * s, z + .97 * s, .06 * s, .035 * s, .043 * s, _ink);
}

void _crib(MeshBuilder b, String id) {
  for (final x in [-.66, .66])
    for (final y in [-.97, .97]) {
      {
        b.box(x - .05, y - .05, 0, .10, .10, 1.18, _wood, id: id);
      }
    }
  b.box(-.64, -.96, .30, 1.28, 1.92, .12, _wood, id: id);
  b.box(-.59, -.91, .42, 1.18, 1.82, .14, _cream, id: id);
  for (final x in [-.65, .59]) {
    b.box(x, -.97, 1.10, .06, 1.94, .07, _wood, id: id);
    for (var i = 0; i < 11; i++) {
      b.box(x, -.90 + i * .18, .56, .055, .045, .54, _wood, id: id);
    }
  }
  for (final y in [-.97, .91]) {
    b.box(-.65, y, 1.10, 1.30, .06, .07, _wood, id: id);
    for (var i = 0; i < 7; i++) {
      b.box(-.60 + i * .19, y, .56, .05, .055, .54, _wood, id: id);
    }
  }
}

void _book(MeshBuilder b, String id, Color cover) {
  b.box(-.80, -.61, .06, 1.60, 1.22, .06, cover, id: id);
  b.box(-.75, -.56, .12, 1.50, 1.12, .10, _cream, id: id);
  b.box(-.80, -.61, .22, 1.60, 1.22, .045, cover, id: id);
  b.box(-.80, -.61, .06, .065, 1.22, .20, cover, id: id);
  for (var i = 0; i < 5; i++) {
    b.box(-.71, -.567, .13 + i * .015, 1.40, .012, .004, _white, id: id);
  }
}

MeshBuilder _build(String id) {
  final b = MeshBuilder();
  switch (id) {
    case 't028_05':
      // Cutaway under-sink unit, cylindrical disposal, drain connection and outlet pipe.
      b.box(-1.08, -.60, 1.62, .65, 1.20, .10, _cream, id: id);
      b.box(.43, -.60, 1.62, .65, 1.20, .10, _cream, id: id);
      b.box(-.43, -.60, 1.62, .86, .18, .10, _cream, id: id);
      b.box(-.43, .42, 1.62, .86, .18, .10, _cream, id: id);
      _bowl(b, id, 0, 0, 1.35, .44, .45, .36, _steel);
      _rod(b, id, const V3(0, 0, 1.35), const V3(0, 0, 1.18), .13, _steel);
      b.cylinder(0, 0, .49, .34, .69, _ink, id: id, sides: 24, topRadius: .28);
      b.cylinder(0, 0, 1.18, .31, .12, _steel, id: id, sides: 24);
      b.cylinder(0, 0, .45, .30, .08, _teal, id: id, sides: 24);
      _rod(b, id, const V3(.30, 0, .86), const V3(.68, 0, .86), .09, _steel);
      _rod(b, id, const V3(.68, 0, .86), const V3(.68, 0, .44), .09, _steel);
      _rod(b, id, const V3(.68, 0, .44), const V3(.94, 0, .44), .09, _steel);
      b.box(-.12, .33, .70, .24, .075, .19, _cream, id: id);
      break;
    case 't028_021':
      // Open broiler compartment with top heating element and rack.
      b.box(-.80, -.59, 0, 1.60, 1.18, .15, _steel, id: id);
      b.box(-.80, -.59, .15, .16, 1.18, 1.25, _cream, id: id);
      b.box(.64, -.59, .15, .16, 1.18, 1.25, _cream, id: id);
      b.box(-.64, -.59, .15, 1.28, .11, 1.25, _ink, id: id);
      b.box(-.80, -.59, 1.40, 1.60, 1.18, .18, _steel, id: id);
      for (var i = 0; i < 6; i++) {
        final x = -.48 + i * .19;
        _rod(b, id, V3(x, -.39, 1.32), V3(x, .39, 1.32), .034, _red);
        if (i < 5) {
          _rod(
            b,
            id,
            V3(x, i.isEven ? .39 : -.39, 1.32),
            V3(x + .19, i.isEven ? .39 : -.39, 1.32),
            .034,
            _red,
          );
        }
      }
      for (var i = 0; i < 11; i++) {
        _rod(
          b,
          id,
          V3(-.57 + i * .11, -.40, .78),
          V3(-.57 + i * .11, .46, .78),
          .014,
          _steel,
        );
      }
      b.box(-.62, .57, .12, 1.24, .72, .09, _ink, id: id);
      b.box(-.51, .67, .21, 1.02, .52, .025, _blue, id: id);
      b.box(-.40, 1.20, .22, .80, .075, .09, _steel, id: id);
      break;
    case 't029_03':
      _bowl(b, id, 0, 0, .10, 1.12, .63, .15, _white);
      _bowl(b, id, 0, 0, .265, 1.02, .54, .065, _teal, wall: .026);
      break;
    case 't029_05':
      b.box(-.37, -.37, 1.65, .74, .74, .12, _cream, id: id);
      for (final x in [-.24, .24]) {
        _rod(b, id, V3(x, 0, 1.65), V3(x, 0, 1.18), .027, _steel);
      }
      b.cylinder(0, 0, .85, .67, .33, _teal, id: id, sides: 32, topRadius: .30);
      b.cylinder(0, 0, .82, .60, .06, _gold, id: id, sides: 32);
      b.cylinder(0, 0, .66, .16, .16, _white, id: id, sides: 20);
      break;
    case 't029_06':
      _bowl(b, id, 0, 0, .12, .69, .69, .44, _cream);
      for (final x in [-.74, .74]) {
        b.box(x - .17, -.12, .39, .34, .24, .12, _teal, id: id);
      }
      b.cylinder(0, 0, .56, .68, .10, _teal, id: id, sides: 32, topRadius: .54);
      b.cylinder(0, 0, .66, .13, .12, _gold, id: id, sides: 16);
      break;
    case 't029_010':
      b.box(-1.04, -.64, .08, 2.08, 1.28, .09, _wood, id: id);
      for (final x in [-1.04, .94]) {
        b.box(x, -.64, .17, .10, 1.28, .14, _wood, id: id);
      }
      for (final y in [-.64, .54]) {
        b.box(-.94, y, .17, 1.88, .10, .14, _wood, id: id);
      }
      for (final x in [-1.16, 1.16]) {
        for (final y in [-.24, .24]) {
          _rod(b, id, V3(x * .84, y, .23), V3(x, y, .23), .05, _steel);
        }
        _rod(b, id, V3(x, -.24, .23), V3(x, .24, .23), .05, _steel);
      }
      break;
    case 't029_011':
      _bowl(b, id, 0, 0, .10, .49, .49, .67, _teal);
      b.cylinder(
        0,
        0,
        .77,
        .48,
        .095,
        _teal,
        id: id,
        sides: 32,
        topRadius: .35,
      );
      b.cylinder(0, 0, .865, .095, .11, _gold, id: id, sides: 16);
      _handle(b, id, .43, 0, .46, .34, .27, _teal);
      _rod(b, id, const V3(-.39, 0, .30), const V3(-.69, 0, .56), .12, _teal);
      _rod(b, id, const V3(-.69, 0, .56), const V3(-.92, 0, .82), .075, _teal);
      break;
    case 't029_012':
      _bowl(b, id, 0, 0, .10, .47, .43, .42, _cream);
      b.cylinder(0, 0, .52, .47, .10, _blue, id: id, sides: 28, topRadius: .35);
      b.cylinder(0, 0, .62, .11, .12, _gold, id: id, sides: 16);
      for (final x in [-.49, .49]) {
        b.box(x - .10, -.10, .32, .20, .20, .09, _blue, id: id);
      }
      break;
    case 't029_013':
      _bowl(b, id, 0, 0, .10, .39, .31, .60, _cream);
      _handle(b, id, .34, 0, .42, .27, .22, _teal);
      b.face(
        [
          const V3(-.32, -.15, .66),
          const V3(-.60, 0, .72),
          const V3(-.32, .15, .66),
          const V3(-.28, 0, .57),
        ],
        _cream,
        id: id,
      );
      break;
    case 't029_018':
      _table(b, id);
      b.box(-1.05, -.80, .94, 2.10, 1.60, .035, _blue, id: id);
      for (final s in [-1.0, 1.0]) {
        for (var i = 0; i < 12; i++) {
          final x = -1.05 + i * .175;
          final a = .60 + (i.isEven ? .04 : 0), c = .60 + (i.isEven ? 0 : .04);
          b.face(
            [
              V3(x, s * .80, .94),
              V3(x + .175, s * .80, .94),
              V3(x + .175, s * .83, c),
              V3(x, s * .83, a),
            ],
            _blue,
            id: id,
          );
        }
        b.face(
          [
            V3(s * 1.05, -.80, .94),
            V3(s * 1.05, .80, .94),
            V3(s * 1.08, .80, .60),
            V3(s * 1.08, -.80, .60),
          ],
          _blue,
          id: id,
        );
      }
      break;
    case 't029_019':
      // Folded cloth napkin with layered triangular folds and stitched edging.
      b.box(-.85, -.58, .08, 1.70, 1.16, .045, _teal, id: id);
      b.face(
        [
          const V3(-.85, -.58, .125),
          const V3(.85, -.58, .125),
          const V3(-.85, .58, .125),
        ],
        _cream,
        id: id,
      );
      b.face(
        [
          const V3(.85, -.58, .125),
          const V3(.85, .58, .17),
          const V3(-.85, .58, .125),
        ],
        _blue,
        id: id,
      );
      for (var i = 0; i < 12; i++) {
        b.box(-.79 + i * .13, -.54, .128, .075, .018, .008, _white, id: id);
      }
      break;
    case 't029_023':
      _bowl(b, id, -.56, 0, .08, .49, .32, .14, _steel, wall: .027);
      b.box(-.08, -.065, .12, 1.17, .13, .045, _steel, id: id);
      b.cylinder(1.09, 0, .12, .085, .045, _steel, id: id, sides: 16);
      break;
    case 't029_027':
      _bowl(b, id, 0, 0, .07, .70, .70, .12, _white, wall: .03);
      b.vessel(
        0,
        0,
        .19,
        .37,
        .57,
        _cream,
        _white,
        id: id,
        wall: .055,
        sides: 32,
      );
      _handle(b, id, .34, 0, .47, .28, .21, _cream);
      break;

    case 't030_03':
      b.box(-1.1, -.13, 1.75, 2.2, .26, .10, _ink, id: id);
      for (final x in [-.78, 0.0, .78]) {
        b.cylinder(x, 0, 1.55, .11, .20, _steel, id: id, sides: 16);
        b.cylinder(
          x,
          0,
          1.23,
          .21,
          .34,
          _ink,
          id: id,
          sides: 24,
          topRadius: .13,
        );
        b.cylinder(x, 0, 1.20, .19, .04, _gold, id: id, sides: 24);
      }
      break;
    case 't030_04':
      b.cylinder(0, 0, .08, .24, .32, _steel, id: id, sides: 24);
      for (var i = 0; i < 6; i++) {
        b.cylinder(0, 0, .10 + i * .046, .255, .025, _ink, id: id, sides: 24);
      }
      b.cylinder(
        0,
        0,
        .40,
        .24,
        .25,
        _cream,
        id: id,
        sides: 32,
        topRadius: .46,
      );
      b.cylinder(
        0,
        0,
        .65,
        .46,
        .42,
        _cream,
        id: id,
        sides: 32,
        topRadius: .50,
      );
      b.cylinder(
        0,
        0,
        1.07,
        .50,
        .27,
        _cream,
        id: id,
        sides: 32,
        topRadius: .35,
      );
      b.cylinder(
        0,
        0,
        1.34,
        .35,
        .10,
        _cream,
        id: id,
        sides: 32,
        topRadius: .06,
      );
      break;
    case 't030_05':
      // A cutaway room emphasizing its upper horizontal surface.
      b.box(-1, -.75, 0, 2, 1.5, .09, _wood, id: id);
      b.box(-1, -.75, .09, 2, .10, 1.65, _cream, id: id);
      b.box(-1, -.65, .09, .10, 1.40, 1.65, _cream, id: id);
      b.box(-1.08, -.80, 1.74, 2.16, 1.60, .13, _teal, id: id);
      b.cylinder(0, 0, 1.56, .24, .18, _gold, id: id, sides: 24);
      break;
    case 't030_010':
      for (final x in [-.46, 0.0, .46]) {
        _rod(b, id, V3(x, -.46, .12), V3(x, .46, .12), .12, _wood);
      }
      for (var i = 0; i < 5; i++) {
        final x = -.60 + i * .30;
        final h = [.68, 1.04, 1.40, .98, .61][i];
        final tip = V3(x + .13, 0, h);
        for (var j = 0; j < 12; j++) {
          final a = j * math.pi / 6, c = (j + 1) * math.pi / 6;
          b.face(
            [
              V3(x + .20 * math.cos(a), .16 * math.sin(a), .18),
              V3(x + .20 * math.cos(c), .16 * math.sin(c), .18),
              tip,
            ],
            i.isEven ? _red : _gold,
            id: id,
          );
        }
      }
      break;
    case 't030_011':
      for (final x in [-.91, .91]) {
        b.box(x - .035, -.22, .05, .07, .44, .10, _ink, id: id);
      }
      for (final x in [-.93, .93]) {
        b.box(x - .035, 0, .13, .07, .07, 1.30, _steel, id: id);
      }
      for (final z in [.13, 1.43]) {
        b.box(-.93, 0, z, 1.93, .07, .07, _steel, id: id);
      }
      for (var i = 0; i < 19; i++) {
        b.box(-.88 + i * .10, .02, .20, .018, .018, 1.23, _ink, id: id);
      }
      for (var i = 0; i < 13; i++) {
        b.box(-.88, .015, .20 + i * .10, 1.80, .018, .018, _ink, id: id);
      }
      break;
    case 't030_013':
      b.box(-1.15, -.42, 0, 2.30, .84, .12, _wood, id: id);
      b.box(-1.15, -.42, .12, 2.30, .08, 1.68, _wood, id: id);
      for (final x in [-1.15, -.42, .34, 1.06]) {
        b.box(x, -.34, .12, .09, .76, 1.68, _wood, id: id);
      }
      for (final z in [.65, 1.25, 1.75]) {
        b.box(-1.06, -.34, z, 2.12, .76, .09, _wood, id: id);
      }
      for (final x in [-1.02, .38]) {
        b.box(x, .40, .14, .65, .06, .48, _cream, id: id);
        b.box(x + .25, .46, .35, .14, .055, .045, _steel, id: id);
      }
      for (var i = 0; i < 5; i++) {
        b.box(
          -.98 + i * .105,
          -.15,
          .74,
          .085,
          .28,
          .41,
          i.isEven ? _blue : _teal,
          id: id,
        );
      }
      break;
    case 't030_022':
      b.box(-.65, -.38, .08, 1.30, .76, .09, _wood, id: id);
      for (final x in [-.65, .58]) {
        b.box(x, -.38, .17, .07, .76, .46, _wood, id: id);
      }
      for (final y in [-.38, .31]) {
        b.box(-.58, y, .17, 1.16, .07, .25, _wood, id: id);
      }
      for (var i = 0; i < 5; i++) {
        final x = -.45 + i * .20;
        b.box(
          x,
          -.24,
          .18,
          .06,
          .48,
          .83 - i * .045,
          i.isEven ? _blue : _cream,
          id: id,
        );
        b.box(x + .06, -.19, .60 - i * .045, .012, .28, .12, _red, id: id);
      }
      break;
    case 't030_025':
      // Two-seat upholstered love seat, not a full-length sofa.
      for (final x in [-.78, .78])
        for (final y in [-.39, .39]) {
          {
            b.box(x - .05, y - .05, 0, .10, .10, .15, _wood, id: id);
          }
        }
      b.box(-.98, -.52, .15, 1.96, 1.04, .30, _teal, id: id);
      b.box(-.98, -.52, .45, 1.96, .21, .88, _teal, id: id);
      for (final x in [-.98, .78]) {
        b.box(x, -.31, .45, .20, .83, .46, _teal, id: id);
      }
      for (final x in [-.76, .025]) {
        b.box(x, -.28, .45, .74, .73, .18, _cream, id: id);
        b.box(x, -.29, .64, .74, .15, .59, _blue, id: id);
      }
      break;
    case 't031_05':
    case 't031_07':
      final hot = id == 't031_05';
      final tint = hot ? _red : _blue;
      b.box(-.65, -.50, .04, 1.30, 1, .10, _cream, id: id);
      b.cylinder(0, -.18, .14, .22, .14, _steel, id: id, sides: 20);
      _rod(b, id, const V3(0, -.18, .28), const V3(0, -.18, .99), .10, _steel);
      _rod(b, id, const V3(0, -.18, .99), const V3(0, .34, .99), .09, _steel);
      _rod(b, id, const V3(0, .34, .99), const V3(0, .34, .88), .09, _steel);
      b.cylinder(0, -.18, 1.07, .19, .10, tint, id: id, sides: 24);
      for (var i = 0; i < 6; i++) {
        b.cylinder(0, .34, .20 + i * .105, .047, .072, tint, id: id, sides: 12);
      }
      if (hot) {
        for (final x in [-.23, .23])
          for (var i = 0; i < 4; i++) {
            {
              _rod(
                b,
                id,
                V3(x + .04 * math.sin(i * 1.5), .37, .30 + i * .12),
                V3(x + .04 * math.sin((i + 1) * 1.5), .37, .42 + i * .12),
                .022,
                _steel,
              );
            }
          }
      } else {
        for (final x in [-.23, .23])
          for (var i = 0; i < 3; i++) {
            final a = i * math.pi / 3;
            _rod(
              b,
              id,
              V3(x - .13 * math.cos(a), .36 - .13 * math.sin(a), .32),
              V3(x + .13 * math.cos(a), .36 + .13 * math.sin(a), .32),
              .018,
              _blue,
            );
          }
      }
      break;
    case 't031_09':
      b.box(-.93, -.08, .06, 1.86, .10, 1.86, _cream, id: id);
      for (var i = 0; i < 3; i++)
        for (var j = 0; j < 3; j++) {
          b.box(
            -.90 + i * .61,
            .025,
            .09 + j * .61,
            .58,
            .07,
            .58,
            (i + j).isEven ? _blue : _white,
            id: id,
          );
        }
      break;
    case 't031_014':
      // Small square folded washcloth, ribbed border and textile loops.
      b.box(-.55, -.55, .06, 1.10, 1.10, .08, _teal, id: id);
      b.box(-.55, -.55, .14, 1.10, .56, .08, _blue, id: id);
      for (var i = 0; i < 12; i++) {
        b.box(-.52 + i * .09, -.52, .22, .045, .46, .012, _teal, id: id);
        b.box(-.52 + i * .09, .45, .14, .045, .065, .012, _white, id: id);
      }
      break;
    case 't032_010':
      // Empty pillowcase with a contrasting open cuff.
      b.box(-.90, -.54, .06, 1.58, 1.08, .065, _blue, id: id);
      b.box(-.90, -.54, .25, 1.58, 1.08, .065, _blue, id: id);
      for (final y in [-.54, .48]) {
        b.box(-.90, y, .125, 1.58, .06, .125, _blue, id: id);
      }
      b.box(-.90, -.54, .125, .06, 1.08, .125, _blue, id: id);
      b.box(.68, -.54, .06, .23, 1.08, .065, _cream, id: id);
      b.box(.68, -.54, .25, .23, 1.08, .065, _cream, id: id);
      for (final y in [-.54, .48]) {
        b.box(.68, y, .125, .23, .06, .125, _cream, id: id);
      }
      break;
    case 't032_013':
      // Flat sheet lying on a mattress with loose hanging edges.
      b.box(-.76, -1.05, .18, 1.52, 2.10, .30, _cream, id: id);
      b.box(-.83, -1.13, .48, 1.66, 2.26, .025, _blue, id: id);
      for (final x in [-.83, .83])
        for (var i = 0; i < 12; i++) {
          final y = -1.13 + i * .188;
          b.face(
            [
              V3(x, y, .50),
              V3(x, y + .188, .50),
              V3(x * 1.06, y + .188, .16),
              V3(x * 1.06, y, .16 + (i.isEven ? .04 : 0)),
            ],
            _blue,
            id: id,
          );
        }
      b.box(-.83, -1.13, .15, 1.66, .025, .35, _blue, id: id);
      break;
    case 't032_014':
      b.box(-.76, -1.05, .18, 1.52, 2.10, .28, _cream, id: id);
      b.box(-.78, -1.07, .46, 1.56, 2.14, .035, _teal, id: id);
      for (final x in [-.78, .74]) {
        b.box(x, -1.07, .23, .04, 2.14, .23, _teal, id: id);
      }
      for (final y in [-1.07, 1.03]) {
        b.box(-.74, y, .23, 1.48, .04, .23, _teal, id: id);
      }
      for (final x in [-.78, .78])
        for (var i = 0; i < 16; i++) {
          {
            b.box(
              x - .012,
              -1.01 + i * .125,
              .22,
              .024,
              .056,
              .035,
              _white,
              id: id,
            );
          }
        }
      break;
    case 't032_022':
      for (final x in [-.65, .65])
        for (final y in [-.98, .98]) {
          {
            b.box(x - .045, y - .045, 0, .09, .09, .50, _wood, id: id);
          }
        }
      b.box(-.76, -1.10, .50, 1.52, 2.20, .23, _cream, id: id);
      for (final x in [-.77, .77])
        for (var i = 0; i < 16; i++) {
          final y = -1.1 + i * .1375;
          b.face(
            [
              V3(x, y, .50),
              V3(x, y + .1375, .50),
              V3(x * 1.04, y + .1375, .07),
              V3(x * 1.12, y, .07),
            ],
            i.isEven ? _teal : _blue,
            id: id,
          );
        }
      for (var i = 0; i < 12; i++) {
        final x = -.76 + i * .1267;
        b.face(
          [
            V3(x, 1.1, .50),
            V3(x + .1267, 1.1, .50),
            V3(x + .1267, 1.14, .07),
            V3(x, 1.19, .07),
          ],
          i.isEven ? _teal : _blue,
          id: id,
        );
      }
      break;
    case 't032_024':
      b.box(-1, -1, 0, 2, 2, .12, _wood, id: id);
      for (var i = 0; i < 8; i++)
        for (var j = 0; j < 4; j++) {
          b.box(
            -.98 + i * .247,
            -.98 + j * .495,
            .12,
            .239,
            .487,
            .035,
            (i + j).isEven ? _wood : _gold,
            id: id,
          );
        }
      b.box(-1, -1, .15, .08, 2, .62, _cream, id: id);
      b.box(-.92, -1, .15, 1.92, .08, .62, _cream, id: id);
      break;
    case 't032_026':
      // Cutaway foundation showing spring coils rather than mattress padding.
      b.box(-.78, -1.10, .12, 1.56, 2.20, .10, _wood, id: id);
      b.box(-.78, -1.10, .22, .09, 2.20, .37, _cream, id: id);
      b.box(.69, -1.10, .22, .09, 2.20, .37, _cream, id: id);
      b.box(-.69, -1.10, .22, 1.38, .09, .37, _cream, id: id);
      for (final x in [-.46, 0.0, .46])
        for (final y in [-.72, 0.0, .72]) {
          for (var i = 0; i < 16; i++) {
            V3 p(int n) {
              final a = n * math.pi / 4;
              return V3(
                x + .13 * math.cos(a),
                y + .13 * math.sin(a),
                .23 + n * .02,
              );
            }

            _rod(b, id, p(i), p(i + 1), .018, _steel);
          }
        }
      b.box(-.78, -1.10, .56, 1.56, 1.05, .08, _cream, id: id);
      break;
    case 't032_027':
      // Empty frame with rails and mattress support slats.
      for (final x in [-.75, .75])
        for (final y in [-1.02, 1.02]) {
          {
            b.box(x - .055, y - .055, 0, .11, .11, .64, _wood, id: id);
          }
        }
      for (final x in [-.81, .69]) {
        b.box(x, -1.08, .38, .12, 2.16, .18, _wood, id: id);
      }
      for (final y in [-1.08, .96]) {
        b.box(-.69, y, .38, 1.38, .12, .18, _wood, id: id);
      }
      for (var i = 0; i < 11; i++) {
        b.box(-.69, -.90 + i * .175, .47, 1.38, .10, .06, _gold, id: id);
      }
      b.box(-.80, -1.08, .56, 1.60, .12, .68, _wood, id: id);
      break;

    case 't033_01':
      for (final x in [-.70, .70])
        for (final y in [-1.02, 1.02]) {
          {
            b.box(x - .06, y - .06, 0, .12, .12, 2.12, _wood, id: id);
          }
        }
      for (final z in [.37, 1.40]) {
        b.box(-.70, -1.02, z, 1.40, 2.04, .12, _wood, id: id);
        b.box(-.64, -.96, z + .12, 1.28, 1.92, .17, _cream, id: id);
        b.box(-.62, -.94, z + .29, 1.24, 1.16, .055, _teal, id: id);
        b.box(-.45, .52, z + .29, .90, .40, .13, _white, id: id);
      }
      for (final x in [-.70, .62]) {
        b.box(x, -1.02, 1.94, .08, 2.04, .09, _wood, id: id);
      }
      for (final y in [-.64, -.24]) {
        b.box(.76, y, .10, .07, .07, 1.93, _wood, id: id);
      }
      for (var i = 0; i < 6; i++) {
        b.box(.76, -.64, .24 + i * .29, .08, .47, .055, _gold, id: id);
      }
      break;
    case 't033_02':
      // Puffy quilt with individual raised stitched panels.
      b.box(-.86, -1.04, .06, 1.72, 2.08, .06, _teal, id: id);
      for (var i = 0; i < 4; i++)
        for (var j = 0; j < 5; j++) {
          _orb(
            b,
            id,
            -.64 + i * .43,
            -.83 + j * .416,
            .15,
            .215,
            .208,
            .13,
            (i + j).isEven ? _blue : _teal,
          );
        }
      break;
    case 't033_03':
      b.box(-.65, -.20, .04, 1.30, .30, 1.62, _cream, id: id);
      b.box(-.38, .10, .32, .76, .20, .75, _white, id: id);
      b.box(-.26, .30, .22, .52, .16, .19, _steel, id: id);
      _orb(b, id, 0, .34, .75, .43, .28, .44, _gold);
      b.box(-.08, .50, .38, .16, .07, .11, _ink, id: id);
      break;
    case 't033_04':
      b.box(-.68, -.15, 0, 1.36, .30, .10, _wood, id: id);
      _rod(b, id, const V3(0, 0, .10), const V3(0, 0, 1.96), .045, _steel);
      for (final s in [-1.0, 1.0]) {
        _rod(b, id, const V3(0, 0, 1.96), V3(s * .74, 0, 1.96), .035, _wood);
        _rod(b, id, V3(s * .74, 0, 1.96), V3(s * .74, 0, 1.26), .012, _steel);
        _orb(b, id, s * .74, 0, 1.10, .19, .19, .19, s > 0 ? _red : _gold);
      }
      _rod(b, id, const V3(0, 0, 1.96), const V3(0, .62, 1.96), .035, _wood);
      _rod(b, id, const V3(0, .62, 1.96), const V3(0, .62, 1.03), .012, _steel);
      _orb(b, id, 0, .62, .90, .22, .17, .14, _blue);
      break;
    case 't033_05':
      b.box(-.94, -.10, .06, 1.88, .12, 1.88, _cream, id: id);
      for (var i = 0; i < 4; i++)
        for (var j = 0; j < 4; j++) {
          final x = -.70 + i * .46, z = .28 + j * .46;
          _orb(b, id, x, .032, z, .09, .025, .09, _gold);
          for (var k = 0; k < 5; k++) {
            final a = k * 2 * math.pi / 5;
            _orb(
              b,
              id,
              x + .12 * math.cos(a),
              .035,
              z + .12 * math.sin(a),
              .06,
              .02,
              .06,
              _blue,
            );
          }
        }
      break;
    case 't033_06':
      _crib(b, id);
      break;
    case 't033_07':
      // Isolated padded liner, not an infant sleep setup or safety recommendation.
      for (final x in [-.73, .64])
        for (var j = 0; j < 7; j++) {
          _orb(b, id, x, -.85 + j * .28, .30, .095, .16, .28, _blue);
        }
      for (final y in [-.85, .83])
        for (var i = 0; i < 5; i++) {
          _orb(b, id, -.58 + i * .29, y, .30, .16, .095, .28, _teal);
        }
      for (final x in [-.73, .64])
        for (final y in [-.85, .83]) {
          b.box(x - .025, y - .025, .49, .05, .05, .21, _cream, id: id);
        }
      break;
    case 't033_08':
      b.box(-.75, -.48, .10, 1.50, .96, 1.54, _wood, id: id);
      for (var i = 0; i < 4; i++) {
        final z = .15 + i * .365;
        b.box(-.68, .48, z, 1.36, .065, .32, _cream, id: id);
        b.box(-.15, .55, z + .13, .30, .07, .05, _steel, id: id);
      }
      b.box(-.80, -.52, 1.64, 1.60, 1.04, .09, _wood, id: id);
      for (final x in [-.65, .65])
        for (final y in [-.37, .37]) {
          {
            b.box(x - .045, y - .045, 0, .09, .09, .10, _wood, id: id);
          }
        }
      break;
    case 't033_09':
      for (final x in [-.60, .60]) {
        b.box(x - .34, -.20, .05, .68, .40, 1.10, _cream, id: id);
        b.cylinder(x + .22, 0, 1.15, .035, .34, _ink, id: id, sides: 12);
        b.box(x - .24, .20, .70, .48, .035, .29, _blue, id: id);
        for (var i = 0; i < 5; i++) {
          b.box(x - .20, .23, .29 + i * .055, .40, .015, .018, _ink, id: id);
        }
        b.cylinder(x, .26, .12, .06, .05, _gold, id: id, sides: 16);
      }
      break;
    case 't033_010':
      _bear(b, id, 0, 0, .04, 1.35, _wood);
      break;
    case 't033_011':
      b.cylinder(0, 0, .10, .72, .13, _cream, id: id, sides: 40);
      b.cylinder(
        0,
        0,
        .23,
        .64,
        .22,
        _white,
        id: id,
        sides: 40,
        topRadius: .58,
      );
      for (var i = 0; i < 20; i++) {
        final a = i * math.pi / 10;
        b.cylinder(
          .46 * math.cos(a),
          .46 * math.sin(a),
          .45,
          .024,
          .012,
          _ink,
          id: id,
          sides: 8,
        );
      }
      b.cylinder(0, 0, .45, .15, .055, _cream, id: id, sides: 24);
      b.cylinder(.21, 0, .46, .04, .025, _red, id: id, sides: 12);
      break;
    case 't033_012':
      for (final x in [-.60, .60])
        for (final y in [-.91, .91]) {
          {
            b.box(x - .05, y - .05, 0, .10, .10, 1.32, _wood, id: id);
          }
        }
      for (final z in [.28, .70, 1.30]) {
        b.box(-.64, -.95, z, 1.28, 1.90, .08, _wood, id: id);
      }
      b.box(-.56, -.87, 1.38, 1.12, 1.74, .11, _blue, id: id);
      for (final x in [-.64, .53]) {
        b.box(x, -.95, 1.38, .11, 1.90, .22, _cream, id: id);
      }
      for (final y in [-.95, .84]) {
        b.box(-.53, y, 1.38, 1.06, .11, .16, _cream, id: id);
      }
      b.box(-.48, -.70, .78, .46, .65, .30, _teal, id: id);
      break;
    case 't033_013':
      b.vessel(0, 0, .08, .48, 1.16, _cream, _ink, id: id, sides: 32);
      b.cylinder(
        0,
        0,
        1.24,
        .51,
        .12,
        _teal,
        id: id,
        sides: 32,
        topRadius: .43,
      );
      b.box(-.13, -.16, 1.36, .26, .32, .07, _steel, id: id);
      b.box(-.19, .36, .08, .38, .28, .07, _steel, id: id);
      break;
    case 't033_014':
      b.box(-.95, -.38, .05, 1.90, .76, .12, _wood, id: id);
      b.box(-.95, -.38, .17, 1.90, .08, 1.40, _cream, id: id);
      for (final x in [-.95, -.04, .87]) {
        b.box(x, -.30, .17, .08, .68, 1.40, _cream, id: id);
      }
      b.box(-.95, -.30, .83, 1.90, .68, .08, _wood, id: id);
      b.face(
        [
          const V3(-1.02, -.43, 1.57),
          const V3(0, -.43, 2.15),
          const V3(0, .44, 2.15),
          const V3(-1.02, .44, 1.57),
        ],
        _red,
        id: id,
      );
      b.face(
        [
          const V3(0, -.43, 2.15),
          const V3(1.02, -.43, 1.57),
          const V3(1.02, .44, 1.57),
          const V3(0, .44, 2.15),
        ],
        _red,
        id: id,
      );
      for (final x in [-.75, .18]) {
        b.box(x, -.18, .19, .55, .34, .17, _teal, id: id);
        b.box(x, -.18, .93, .50, .34, .12, _blue, id: id);
      }
      break;
    case 't033_015':
      b.box(-.79, -.51, .08, .62, .62, .62, _red, id: id);
      b.box(-.13, -.51, .08, .62, .62, .62, _gold, id: id);
      b.box(-.46, -.51, .70, .62, .62, .62, _blue, id: id);
      b.cylinder(.71, .43, .08, .27, .61, _teal, id: id, sides: 24);
      b.box(-.65, .22, .08, .57, .57, .32, _wood, id: id);
      break;
    case 't033_016':
      // Alternating spherical panels distinguish a toy ball from a plain globe.
      for (var j = 0; j < 10; j++)
        for (var i = 0; i < 24; i++) {
          V3 p(int k, int l) {
            final a = k * math.pi / 12, t = l * math.pi / 10;
            return V3(
              .70 * math.cos(a) * math.sin(t),
              .70 * math.sin(a) * math.sin(t),
              .72 - .70 * math.cos(t),
            );
          }

          final c = (i ~/ 4).isEven ? _red : _gold;
          if (j == 0) {
            b.face([p(i, j), p(i + 1, j + 1), p(i, j + 1)], c, id: id);
          } else if (j == 9)
            b.face([p(i, j), p(i + 1, j), p(i, j + 1)], c, id: id);
          else
            b.face(
              [p(i, j), p(i + 1, j), p(i + 1, j + 1), p(i, j + 1)],
              c,
              id: id,
            );
        }
      break;
    case 't033_017':
      _book(b, id, _blue);
      b.box(-.58, -.40, .265, 1.16, .80, .012, _cream, id: id);
      b.cylinder(.33, .22, .277, .13, .015, _gold, id: id, sides: 24);
      b.face(
        [
          const V3(-.55, -.35, .29),
          const V3(-.15, .25, .29),
          const V3(.20, -.35, .29),
        ],
        _teal,
        id: id,
      );
      b.face(
        [
          const V3(-.12, -.35, .30),
          const V3(.27, .09, .30),
          const V3(.55, -.35, .30),
        ],
        _blue,
        id: id,
      );
      break;
    case 't033_018':
      _orb(b, id, 0, 0, 1.28, .28, .23, .28, _gold);
      _orb(b, id, 0, -.07, 1.36, .29, .19, .26, _wood);
      b.cylinder(0, 0, .48, .38, .51, _red, id: id, sides: 24, topRadius: .19);
      for (final d in [-1.0, 1.0]) {
        _rod(b, id, V3(d * .19, 0, .95), V3(d * .42, 0, .67), .065, _gold);
        _rod(b, id, V3(d * .14, 0, .49), V3(d * .14, 0, .12), .075, _gold);
        _orb(b, id, d * .14, .06, .09, .12, .18, .07, _ink);
        _orb(b, id, d * .10, .21, 1.33, .028, .02, .029, _ink);
      }
      break;
    case 't033_019':
      // Rocking cradle with two curved rocker rails and open basket.
      for (final y in [-.65, .65])
        for (var i = 0; i < 16; i++) {
          V3 p(int k) {
            final a = -.80 + k * .10;
            return V3(.88 * math.sin(a), y, .10 + .88 * (1 - math.cos(a)));
          }

          _rod(b, id, p(i), p(i + 1), .06, _wood);
        }
      for (final x in [-.40, .40])
        for (final y in [-.65, .65]) {
          {
            b.box(x - .045, y - .045, .16, .09, .09, .45, _wood, id: id);
          }
        }
      b.box(-.51, -.76, .61, 1.02, 1.52, .10, _wood, id: id);
      for (final x in [-.51, .44]) {
        b.box(x, -.76, .71, .07, 1.52, .32, _cream, id: id);
      }
      for (final y in [-.76, .69]) {
        b.box(-.44, y, .71, .88, .07, .42, _wood, id: id);
      }
      break;
    case 't033_020':
      _book(b, id, _gold);
      b.box(-.69, -.51, .265, 1.39, 1.02, .012, _white, id: id);
      for (var i = 0; i < 16; i++) {
        V3 p(int k) {
          final a = k * math.pi / 8;
          return V3(.28 * math.cos(a), .28 * math.sin(a), .30);
        }

        _rod(b, id, p(i), p(i + 1), .012, _ink);
      }
      for (var i = 0; i < 5; i++) {
        b.box(-.53 + i * .14, -.38, .29, .10, .035, .009, _teal, id: id);
      }
      break;
    case 't033_021':
      for (var i = 0; i < 6; i++) {
        final x = -.65 + i * .26,
            c = [_red, _gold, _blue, _teal, _wood, _ink][i];
        b.cylinder(x, 0, .09, .105, .95, c, id: id, sides: 20);
        b.cylinder(
          x,
          0,
          1.04,
          .105,
          .26,
          c,
          id: id,
          sides: 20,
          topRadius: .016,
        );
        b.cylinder(x, 0, .24, .11, .58, _cream, id: id, sides: 20);
      }
      break;
    case 't033_022':
      b.box(-.92, -.72, .06, 1.84, 1.44, .10, _wood, id: id);
      for (var i = 0; i < 4; i++)
        for (var j = 0; j < 3; j++) {
          if (i == 3 && j == 2) continue;
          final x = -.87 + i * .44,
              y = -.67 + j * .44,
              c = (i + j).isEven ? _blue : _gold;
          b.box(x, y, .16, .41, .41, .06, c, id: id);
          b.cylinder(x + .41, y + .205, .16, .085, .06, c, id: id, sides: 16);
        }
      b.box(.67, .78, .27, .41, .41, .06, _teal, id: id);
      b.cylinder(.67, .985, .27, .085, .06, _teal, id: id, sides: 16);
      break;
    case 't033_023':
      _bear(b, id, -.58, 0, .04, .83, _wood);
      _orb(b, id, .52, 0, .39, .30, .24, .33, _blue);
      _orb(b, id, .52, 0, .80, .25, .23, .23, _blue);
      for (final d in [-1.0, 1.0]) {
        _orb(b, id, .52 + d * .13, 0, 1.10, .085, .09, .26, _blue);
        _orb(b, id, .52 + d * .13, .20, .84, .025, .022, .029, _ink);
        _orb(b, id, .52 + d * .17, .15, .15, .15, .18, .11, _cream);
      }
      break;
    case 't033_024':
      b.box(-.81, -.54, .08, 1.62, 1.08, .11, _wood, id: id);
      for (final x in [-.81, .71]) {
        b.box(x, -.54, .19, .10, 1.08, .70, _wood, id: id);
      }
      for (final y in [-.54, .44]) {
        b.box(-.71, y, .19, 1.42, .10, .70, _wood, id: id);
      }
      b.box(-.81, -.59, .89, 1.62, .12, .92, _teal, id: id);
      b.box(-.25, .54, .57, .50, .065, .09, _steel, id: id);
      b.box(-.55, -.28, .20, .45, .45, .45, _red, id: id);
      _orb(b, id, .32, 0, .42, .29, .29, .29, _gold);
      break;
  }
  return b;
}
