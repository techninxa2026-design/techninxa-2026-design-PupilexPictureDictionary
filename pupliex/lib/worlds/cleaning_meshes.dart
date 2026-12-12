import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'mesh_world.dart';

/// Original polygonal cleaning supplies, keyed to the existing study vocabulary.
/// No scanned artwork and no generic substitute for an unknown word.
const cleaningMeshIds = <String>{
  't035_01',
  't035_02',
  't035_03',
  't035_04',
  't035_05',
  't035_06',
  't035_07',
  't035_08',
  't035_09',
  't035_010',
  't035_011',
  't035_012',
  't035_013',
  't035_014',
  't035_015',
  't035_016',
  't035_017',
  't035_018',
  't035_019',
  't035_020',
  't035_021',
  't035_022',
  't035_023',
  't035_024',
};

List<MeshFace> cleaningMeshFaces(String id) => cleaningMeshIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_build(id).faces),
      )
    : const [];
const _teal = Color(0xff39958f),
    _blue = Color(0xff5d93c7),
    _yellow = Color(0xffe8bf56),
    _coral = Color(0xffd66c59),
    _dark = Color(0xff374653),
    _steel = Color(0xffb7c5c9),
    _cream = Color(0xffefe4cc),
    _green = Color(0xff5c8b50),
    _wood = Color(0xffb88c5f),
    _white = Color(0xfff6f4ec),
    _black = Color(0xff28313a);

void _rod(
  MeshBuilder b,
  V3 a,
  V3 z,
  double radius,
  Color color,
  String id, {
  int sides = 10,
}) {
  final axis = (z - a).normal;
  final base = axis
      .cross(axis.z.abs() > .8 ? const V3(1, 0, 0) : const V3(0, 0, 1))
      .normal;
  final other = axis.cross(base).normal;
  List<V3> ring(V3 p) => [
    for (var i = 0; i < sides; i++)
      V3(
        p.x +
            radius *
                (base.x * math.cos(i * 2 * math.pi / sides) +
                    other.x * math.sin(i * 2 * math.pi / sides)),
        p.y +
            radius *
                (base.y * math.cos(i * 2 * math.pi / sides) +
                    other.y * math.sin(i * 2 * math.pi / sides)),
        p.z +
            radius *
                (base.z * math.cos(i * 2 * math.pi / sides) +
                    other.z * math.sin(i * 2 * math.pi / sides)),
      ),
  ];
  final p = ring(a), q = ring(z);
  b.face(p.reversed.toList(), color, id: id);
  b.face(q, color, id: id);
  for (var i = 0; i < sides; i++) {
    final j = (i + 1) % sides;
    b.face([p[i], p[j], q[j], q[i]], color, id: id);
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
  Color color, {
  int sides = 16,
}) {
  final rings = <List<V3>>[];
  for (var j = 0; j <= 8; j++) {
    final t = j * math.pi / 8, r = math.max(.025, math.sin(t));
    rings.add([
      for (var i = 0; i < sides; i++)
        V3(
          x + rx * r * math.cos(i * 2 * math.pi / sides),
          y + ry * r * math.sin(i * 2 * math.pi / sides),
          z + h * (1 - math.cos(t)) / 2,
        ),
    ]);
  }
  b.face(rings.first.reversed.toList(), color, id: id);
  b.face(rings.last, color, id: id);
  for (var j = 0; j < rings.length - 1; j++)
    for (var i = 0; i < sides; i++) {
      final k = (i + 1) % sides;
      b.face(
        [rings[j][i], rings[j][k], rings[j + 1][k], rings[j + 1][i]],
        color,
        id: id,
      );
    }
}

void _handle(
  MeshBuilder b,
  String id,
  double z,
  double x,
  double y,
  double radius,
  Color c,
) {
  for (var i = 0; i < 16; i++) {
    final a = i * math.pi / 16, d = (i + 1) * math.pi / 16;
    _rod(
      b,
      V3(x + radius * math.cos(a), y, z + radius * math.sin(a)),
      V3(x + radius * math.cos(d), y, z + radius * math.sin(d)),
      .035,
      c,
      id,
    );
  }
}

void _trigger(MeshBuilder b, String id, Color body, {bool tall = false}) {
  final h = tall ? 1.45 : 1.05;
  b.cylinder(0, 0, 0, .37, h * .72, body, id: id, sides: 20, topRadius: .30);
  b.cylinder(0, 0, h * .72, .30, h * .15, body, id: id, topRadius: .13);
  b.cylinder(0, 0, h * .87, .13, .12, _white, id: id);
  b.box(-.16, -.15, h * .87 + .12, .48, .30, .16, _dark, id: id);
  b.box(.29, -.095, h * .87 + .15, .14, .19, .10, _coral, id: id);
  _rod(b, const V3(.16, 0, 1), V3(.24, 0, h * .87 + .12), .04, _dark, id);
  b.box(-.20, .28, .28, .40, .055, .39, _cream, id: id);
}

void _glove(MeshBuilder b, String id, double x, double y, Color color) {
  b.box(x - .27, y - .12, .15, .54, .24, .70, color, id: id);
  for (var i = 0; i < 4; i++) {
    final fx = x - .21 + i * .14, h = .42 + (i == 1 || i == 2 ? .10 : 0);
    b.cylinder(fx, y, .81, .075, h, color, id: id, sides: 10);
    _oval(b, id, fx, y, .81 + h - .05, .075, .075, .12, color, sides: 10);
  }
  _rod(b, V3(x - .25, y, .45), V3(x - .53, y, .74), .10, color, id);
  b.box(x - .29, y - .15, 0, .58, .30, .18, _cream, id: id);
}

void _bottle(MeshBuilder b, String id, Color color, {bool squeeze = false}) {
  b.cylinder(0, 0, 0, .36, .75, color, id: id, sides: 20, topRadius: .32);
  b.cylinder(
    0,
    0,
    .75,
    .32,
    .26,
    color,
    id: id,
    sides: 20,
    topRadius: squeeze ? .12 : .28,
  );
  b.cylinder(0, 0, 1.01, squeeze ? .14 : .29, .15, _white, id: id, sides: 18);
  b.box(-.20, .29, .25, .40, .055, .38, _cream, id: id);
  if (squeeze) b.cylinder(0, 0, 1.16, .08, .10, _coral, id: id);
}

MeshBuilder _build(String id) {
  final b = MeshBuilder();
  switch (id) {
    case 't035_01': // feather duster
      _rod(b, const V3(0, 0, 0), const V3(0, 0, 1.30), .075, _wood, id);
      for (var i = 0; i < 24; i++) {
        final a = i * math.pi / 5, z = 1.20 + (i % 6) * .15;
        _oval(
          b,
          id,
          .28 * math.cos(a),
          .28 * math.sin(a),
          z,
          .20,
          .20,
          .45,
          i % 2 == 0 ? _cream : _blue,
          sides: 10,
        );
      }
      break;
    case 't035_02': // recycling station with differentiated openings
      for (var i = 0; i < 3; i++) {
        final x = (i - 1) * .78, c = [_blue, _green, _yellow][i];
        b.box(x - .33, -.34, 0, .66, .68, .90, c, id: id);
        b.box(x - .37, -.38, .90, .74, .76, .10, _dark, id: id);
        b.box(x - .22, -.10, 1.00, .44, .20, .025, _black, id: id);
        b.box(x - .16, .35, .32, .32, .025, .31, _white, id: id);
        b.box(x - .12, .38, .40, .24, .025, .08, c, id: id);
      }
      break;
    case 't035_03': // aerosol oven-cleaner can
      b.cylinder(0, 0, 0, .35, 1.26, _coral, id: id, sides: 24);
      b.cylinder(0, 0, 1.26, .35, .10, _steel, id: id, topRadius: .27);
      b.cylinder(0, 0, 1.36, .27, .27, _yellow, id: id);
      b.box(-.23, .28, .32, .46, .07, .50, _cream, id: id);
      b.box(-.16, .355, .43, .32, .025, .22, _dark, id: id);
      break;
    case 't035_04':
      _glove(b, id, -.48, 0, _yellow);
      _glove(b, id, .48, .10, _coral);
      break;
    case 't035_05': // tangled steel wool pad
      _oval(b, id, 0, 0, 0, .66, .52, .42, _steel, sides: 20);
      for (var j = 0; j < 8; j++)
        for (var i = 0; i < 15; i++) {
          final a = i * math.pi * 2 / 15,
              d = (i + 1) * math.pi * 2 / 15,
              r = .43 + .09 * math.sin(i * 3 + j);
          _rod(
            b,
            V3(
              r * math.cos(a),
              r * math.sin(a) * .72,
              .20 + .13 * math.sin(a * 3 + j),
            ),
            V3(
              r * math.cos(d),
              r * math.sin(d) * .72,
              .20 + .13 * math.sin(d * 3 + j),
            ),
            .022,
            j % 2 == 0 ? _dark : _white,
            id,
            sides: 6,
          );
        }
      break;
    case 't035_06': // uneven folded cleaning rags
      for (var j = 0; j < 3; j++) {
        final z = j * .10, x = (j - 1) * .09;
        b.box(
          -.62 + x,
          -.42,
          z,
          1.18,
          .84,
          .10,
          [_blue, _cream, _coral][j],
          id: id,
        );
        for (var i = 0; i < 4; i++) {
          b.box(
            -.52 + x + i * .27,
            -.43,
            z + .101,
            .13,
            .84,
            .015,
            _white,
            id: id,
          );
        }
      }
      break;
    case 't035_07': // open A-frame step ladder
      for (final x in [-.46, .46]) {
        _rod(b, V3(x, -.51, 0), V3(x, 0, 1.90), .065, _steel, id);
        _rod(b, V3(x, .57, 0), V3(x, 0, 1.90), .055, _steel, id);
      }
      for (var i = 1; i <= 5; i++) {
        final z = i * .31, y = -.51 * (1 - z / 1.90);
        b.box(-.47, y - .10, z, .94, .22, .075, _dark, id: id);
      }
      b.box(-.53, -.16, 1.87, 1.06, .32, .10, _coral, id: id);
      break;
    case 't035_08':
      _trigger(b, id, _blue, tall: true);
      break;
    case 't035_09': // window squeegee with rubber blade
      _rod(b, const V3(0, 0, 0), const V3(0, 0, 1.24), .07, _teal, id);
      b.box(-.56, -.075, 1.22, 1.12, .15, .15, _steel, id: id);
      b.box(-.61, -.025, 1.37, 1.22, .05, .13, _black, id: id);
      break;
    case 't035_010': // broom, flared bristles
      _rod(b, const V3(0, 0, .65), const V3(0, 0, 2.10), .058, _wood, id);
      b.box(-.42, -.13, .55, .84, .26, .16, _coral, id: id);
      for (var i = 0; i < 17; i++)
        for (var j = 0; j < 3; j++) {
          final x = -.39 + i * .047, y = -.09 + j * .09;
          _rod(
            b,
            V3(x * 1.28, y, 0),
            V3(x, y, .60),
            .019,
            _yellow,
            id,
            sides: 6,
          );
        }
      break;
    case 't035_011': // dustpan with lip and angled handle
      b.box(-.62, -.45, 0, 1.24, .90, .06, _teal, id: id);
      b.box(-.62, -.45, .06, .06, .90, .18, _teal, id: id);
      b.box(.56, -.45, .06, .06, .90, .18, _teal, id: id);
      b.box(-.56, .39, .06, 1.12, .06, .18, _teal, id: id);
      _rod(b, const V3(0, .42, .18), const V3(0, 1.20, .64), .07, _dark, id);
      break;
    case 't035_012': // tied refuse bags
      for (final x in [-.45, .45]) {
        _oval(b, id, x, 0, 0, .46, .39, 1.0, _black);
        b.cylinder(x, 0, .92, .13, .13, _dark, id: id);
        _rod(b, V3(x - .11, 0, 1.03), V3(x + .11, .04, 1.12), .045, _steel, id);
      }
      break;
    case 't035_013': // canister vacuum, hose and floor head
      _oval(b, id, 0, 0, .12, .66, .42, .54, _coral);
      for (final x in [-.53, .53]) {
        _rod(b, V3(x, -.31, .23), V3(x, -.46, .23), .19, _black, id, sides: 20);
      }
      for (var i = 0; i < 18; i++) {
        V3 p(int j) {
          final a = j * math.pi / 18;
          return V3(.53 + .49 * math.sin(a), 0, .38 + .75 * math.sin(a / 2));
        }

        _rod(b, p(i), p(i + 1), .075, _dark, id);
      }
      _rod(b, const V3(.53, 0, 1.13), const V3(1.20, 0, .11), .055, _steel, id);
      b.box(.85, -.24, .02, .68, .48, .12, _dark, id: id);
      break;
    case 't035_014': // separate vacuum nozzles
      b.box(-.80, -.30, 0, .60, .60, .12, _dark, id: id);
      b.cylinder(-.50, 0, .12, .15, .34, _steel, id: id);
      b.cylinder(.25, 0, 0, .18, .83, _dark, id: id, topRadius: .075);
      b.vessel(.85, 0, 0, .26, .25, _dark, _steel, id: id);
      for (var i = 0; i < 16; i++) {
        final a = i * math.pi / 8;
        b.cylinder(
          .85 + .23 * math.cos(a),
          .23 * math.sin(a),
          .25,
          .026,
          .16,
          _cream,
          id: id,
          sides: 6,
        );
      }
      break;
    case 't035_015': // paper dust bag and cardboard collar
      _oval(b, id, 0, 0, 0, .54, .25, 1.03, _cream);
      b.box(-.36, -.11, .92, .72, .22, .10, _wood, id: id);
      b.vessel(0, 0, 1.02, .22, .08, _steel, _black, id: id, wall: .05);
      break;
    case 't035_016': // string mop
      _rod(b, const V3(0, 0, .45), const V3(0, 0, 2.08), .055, _wood, id);
      b.cylinder(0, 0, .38, .23, .19, _teal, id: id);
      for (var i = 0; i < 25; i++) {
        final a = i * math.pi * 2 / 25;
        _rod(
          b,
          V3(.47 * math.cos(a), .47 * math.sin(a), 0),
          V3(.16 * math.cos(a), .16 * math.sin(a), .44),
          .038,
          _cream,
          id,
          sides: 8,
        );
      }
      break;
    case 't035_017': // flat dust mop, long pole and fringes
      b.box(-.66, -.28, .09, 1.32, .56, .12, _blue, id: id);
      for (var i = 0; i < 12; i++)
        for (final sign in [-1, 1]) {
          _rod(
            b,
            V3(-.59 + i * .107, sign * .27, .10),
            V3(-.62 + i * .11, sign * .43, .035),
            .035,
            _cream,
            id,
            sides: 6,
          );
        }
      _rod(b, const V3(0, 0, .20), const V3(.32, 0, 1.97), .06, _steel, id);
      break;
    case 't035_018': // furniture polish, aerosol and buffing cloth
      b.cylinder(-.28, 0, 0, .32, 1.10, _cream, id: id, sides: 22);
      b.cylinder(-.28, 0, 1.10, .29, .22, _coral, id: id);
      b.box(-.49, .25, .35, .42, .065, .42, _wood, id: id);
      b.box(.20, -.38, .0, .74, .76, .10, _blue, id: id);
      b.box(.27, -.31, .10, .64, .67, .08, _cream, id: id);
      break;
    case 't035_019': // hand scrub brush, arched handle and bristle bed
      b.box(-.62, -.32, .24, 1.24, .64, .16, _wood, id: id);
      for (var i = 0; i < 10; i++)
        for (var j = 0; j < 5; j++) {
          {
            b.cylinder(
              -.54 + i * .12,
              -.25 + j * .12,
              0,
              .032,
              .24,
              _cream,
              id: id,
              sides: 6,
            );
          }
        }
      _rod(b, const V3(-.43, 0, .40), const V3(-.28, 0, .75), .085, _teal, id);
      _rod(b, const V3(-.28, 0, .75), const V3(.28, 0, .75), .085, _teal, id);
      _rod(b, const V3(.28, 0, .75), const V3(.43, 0, .40), .085, _teal, id);
      break;
    case 't035_020':
      b.vessel(0, 0, 0, .58, .70, _blue, _steel, id: id, wall: .055);
      _handle(b, id, .59, 0, 0, .59, _steel);
      break;
    case 't035_021':
      _bottle(b, id, _green, squeeze: true);
      break;
    case 't035_022': // dish towel, hanging over a rail
      _rod(b, const V3(-.62, 0, 1.45), const V3(.62, 0, 1.45), .05, _steel, id);
      for (var i = 0; i < 8; i++) {
        final x = -.53 + i * .15, y = .11 + (i % 2) * .035;
        b.box(x, y, .30, .15, .065, 1.12, i % 3 == 0 ? _blue : _cream, id: id);
        b.box(
          x,
          -y - .065,
          .55,
          .15,
          .065,
          .87,
          i % 3 == 0 ? _blue : _cream,
          id: id,
        );
      }
      break;
    case 't035_023': // shaker-top powdered cleanser
      b.cylinder(0, 0, 0, .39, 1.10, _green, id: id, sides: 24);
      b.cylinder(0, 0, 1.10, .39, .11, _white, id: id);
      for (var i = 0; i < 6; i++) {
        final a = i * math.pi / 3;
        b.cylinder(
          .19 * math.cos(a),
          .19 * math.sin(a),
          1.21,
          .038,
          .012,
          _dark,
          id: id,
          sides: 8,
        );
      }
      b.box(-.24, .30, .36, .48, .06, .40, _cream, id: id);
      break;
    case 't035_024': // yellow sponge with abrasive green backing and pores
      b.box(-.66, -.42, 0, 1.32, .84, .32, _yellow, id: id);
      b.box(-.66, -.42, .32, 1.32, .84, .075, _green, id: id);
      for (var i = 0; i < 15; i++) {
        final x = -.56 + (i % 5) * .24, y = -.32 + (i ~/ 5) * .25;
        b.cylinder(
          x,
          y,
          .396,
          .035 + (i % 3) * .009,
          .008,
          _dark,
          id: id,
          sides: 8,
        );
      }
      break;
  }
  return b;
}
