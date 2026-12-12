import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'mesh_world.dart';

/// Independently authored kitchen tools. No model for the truncated t045_03.
const utensilMeshIds = <String>{
  't045_01',
  't045_02',
  't045_04',
  't045_05',
  't045_06',
  't045_07',
  't045_08',
  't045_09',
  't045_010',
  't045_011',
  't045_012',
  't045_013',
  't045_014',
  't045_015',
  't045_016',
  't045_017',
  't045_018',
  't045_019',
  't045_020',
  't045_021',
  't045_022',
  't045_023',
  't045_024',
  't045_025',
  't045_026',
  't045_027',
  't045_028',
  't045_029',
  't045_030',
  't045_031',
};

List<MeshFace> utensilMeshFaces(String id) => utensilMeshIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_build(id).faces),
      )
    : const [];
const _steel = Color(0xffb9c7cd),
    _dark = Color(0xff374853),
    _black = Color(0xff283741),
    _wood = Color(0xffb58b57),
    _teal = Color(0xff4a8d96),
    _cream = Color(0xffeee0c5),
    _red = Color(0xffc67761);

/// A solid cylindrical rod between arbitrary 3D points.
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
  if (axis.dot(axis) == 0) return;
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

void _hollowTray(
  MeshBuilder b,
  double w,
  double d,
  double h,
  String id, {
  Color color = _steel,
}) {
  b.box(-w / 2, -d / 2, 0, w, d, .07, color, id: id);
  b.box(-w / 2, -d / 2, .07, .07, d, h, color, id: id);
  b.box(w / 2 - .07, -d / 2, .07, .07, d, h, color, id: id);
  b.box(-w / 2 + .07, -d / 2, .07, w - .14, .07, h, color, id: id);
  b.box(-w / 2 + .07, d / 2 - .07, .07, w - .14, .07, h, color, id: id);
}

void _pot(
  MeshBuilder b,
  String id, {
  double radius = .65,
  double height = .62,
  bool long = false,
  bool lid = false,
  Color color = _steel,
}) {
  b.vessel(0, 0, 0, radius, height, color, _dark, id: id, wall: .045);
  if (long) {
    _rod(
      b,
      V3(radius - .03, 0, height * .63),
      V3(radius + .85, 0, height * .66),
      .09,
      _black,
      id,
    );
  } else {
    for (final sign in [-1, 1]) {
      b.box(
        sign * radius - (sign < 0 ? .18 : 0),
        -.16,
        height * .65,
        .18,
        .32,
        .07,
        _black,
        id: id,
      );
    }
  }
  if (lid) {
    b.cylinder(
      0,
      0,
      height,
      radius + .035,
      .06,
      color,
      id: id,
      topRadius: radius * .84,
    );
    b.cylinder(0, 0, height + .06, .12, .13, _black, id: id, topRadius: .10);
  }
}

void _wireLoop(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double width,
  double length,
  Color color,
) {
  const n = 18;
  for (var i = 0; i < n; i++) {
    V3 pt(int j) {
      final a = j * 2 * math.pi / n;
      return V3(
        x + width * math.sin(a),
        y + length * math.cos(a),
        z + .20 * math.sin(a) * math.sin(a),
      );
    }

    _rod(b, pt(i), pt(i + 1), .025, color, id, sides: 6);
  }
}

void _knife(
  MeshBuilder b,
  String id, {
  double length = 1.55,
  double width = .30,
}) {
  b.box(-.9, -.10, .02, .78, .20, .16, _wood, id: id);
  final p = [
    V3(-.12, -width / 2, .06),
    V3(length - .92, -width / 2, .06),
    V3(length - .66, .01, .06),
    V3(length - .82, width / 2, .06),
    V3(-.12, width / 2, .06),
  ];
  final q = p.map((v) => V3(v.x, v.y, v.z + .055)).toList();
  b.face(p.reversed.toList(), _steel, id: id);
  b.face(q, _steel, id: id);
  for (var i = 0; i < p.length; i++) {
    final j = (i + 1) % p.length;
    b.face([p[i], p[j], q[j], q[i]], _steel, id: id);
  }
  for (final x in [-.72, -.42]) {
    b.cylinder(x, 0, .18, .035, .013, _steel, id: id, sides: 10);
  }
}

MeshBuilder _build(String id) {
  final b = MeshBuilder();
  switch (id) {
    case 't045_01': // hand-crank can opener, cutting wheel and two grips
      _rod(b, const V3(-.85, -.32, .10), const V3(.43, 0, .10), .10, _teal, id);
      _rod(b, const V3(-.85, .32, .10), const V3(.43, 0, .10), .10, _teal, id);
      b.cylinder(.43, 0, .08, .24, .12, _steel, id: id, sides: 18);
      b.cylinder(.61, .16, .20, .17, .07, _dark, id: id, sides: 18);
      b.cylinder(.43, 0, .20, .06, .29, _steel, id: id);
      b.box(.18, -.07, .47, .50, .14, .08, _black, id: id);
      break;
    case 't045_02': // perforated four-sided box grater with open handle
      b.box(-.45, -.34, 0, .90, .68, .06, _steel, id: id);
      for (var j = 0; j < 7; j++)
        for (var i = 0; i < 5; i++) {
          final x = -.45 + i * .18, z = .08 + j * .17;
          b.box(x, -.34, z, .075, .065, .16, _steel, id: id);
          b.box(x, -.34, z, .18, .065, .055, _steel, id: id);
          b.box(x, .275, z, .075, .065, .16, _steel, id: id);
          b.box(x, .275, z, .18, .065, .055, _steel, id: id);
        }
      b.box(-.45, -.34, .05, .065, .68, 1.20, _steel, id: id);
      b.box(.385, -.34, .05, .065, .68, 1.20, _steel, id: id);
      b.box(-.45, -.34, 1.25, .90, .68, .08, _steel, id: id);
      b.box(-.28, -.08, 1.33, .09, .16, .28, _black, id: id);
      b.box(.19, -.08, 1.33, .09, .16, .28, _black, id: id);
      b.box(-.28, -.08, 1.60, .56, .16, .09, _black, id: id);
      break;
    case 't045_04': // steamer insert with wire bottom and perforated wall
      for (var i = 0; i < 12; i++) {
        final a = i * math.pi / 6;
        _rod(
          b,
          V3(.55 * math.cos(a), .55 * math.sin(a), .10),
          V3(.69 * math.cos(a), .69 * math.sin(a), .55),
          .047,
          _steel,
          id,
        );
      }
      for (var i = 0; i < 24; i++) {
        final a = i * math.pi / 12, c = (i + 1) * math.pi / 12;
        _rod(
          b,
          V3(.69 * math.cos(a), .69 * math.sin(a), .55),
          V3(.69 * math.cos(c), .69 * math.sin(c), .55),
          .045,
          _steel,
          id,
        );
        _rod(
          b,
          const V3(0, 0, .10),
          V3(.55 * math.cos(a), .55 * math.sin(a), .10),
          .025,
          _steel,
          id,
        );
      }
      _rod(
        b,
        const V3(-.55, 0, .55),
        const V3(-.28, 0, 1.05),
        .055,
        _steel,
        id,
      );
      _rod(
        b,
        const V3(-.28, 0, 1.05),
        const V3(.28, 0, 1.05),
        .055,
        _steel,
        id,
      );
      _rod(b, const V3(.28, 0, 1.05), const V3(.55, 0, .55), .055, _steel, id);
      break;
    case 't045_05':
      _pot(b, id, radius: .78, height: .19, long: true, color: _black);
      break;
    case 't045_06':
      _pot(b, id, radius: .68, height: .78, lid: true);
      break;
    case 't045_07': // deep ladle bowl and long shaft
      b.vessel(0, 0, 0, .34, .30, _steel, _dark, id: id, wall: .035);
      _rod(b, const V3(.31, 0, .25), const V3(1.52, 0, .48), .055, _steel, id);
      _rod(b, const V3(1.23, 0, .43), const V3(1.65, 0, .51), .083, _black, id);
      break;
    case 't045_08':
      _pot(b, id, radius: .65, height: .57);
      b.vessel(0, 0, .57, .59, .49, _steel, _dark, id: id, wall: .05);
      _rod(b, const V3(.57, 0, .91), const V3(1.39, 0, .92), .08, _black, id);
      b.cylinder(0, 0, 1.06, .63, .055, _steel, id: id);
      b.cylinder(0, 0, 1.115, .11, .13, _black, id: id);
      break;
    case 't045_09':
      b.vessel(0, 0, 0, .32, .13, _wood, _cream, id: id, wall: .045);
      _rod(b, const V3(.31, 0, .11), const V3(1.46, 0, .17), .070, _wood, id);
      break;
    case 't045_010':
      b.vessel(.55, 0, .03, .23, .23, _steel, _dark, id: id, wall: .035);
      _rod(b, const V3(.55, 0, .24), const V3(-.82, 0, .48), .083, _teal, id);
      _rod(b, const V3(.55, 0, .07), const V3(-.82, 0, .05), .083, _teal, id);
      b.cylinder(.55, 0, .27, .18, .065, _steel, id: id);
      break;
    case 't045_011':
      _hollowTray(b, 1.65, 1.02, .34, id, color: _cream);
      b.box(-1.01, -.21, .19, .19, .42, .08, _cream, id: id);
      b.box(.82, -.21, .19, .19, .42, .08, _cream, id: id);
      break;
    case 't045_012':
      _knife(b, id, length: 2.15, width: .32);
      break;
    case 't045_013':
      _hollowTray(b, 1.95, 1.28, .38, id, color: _dark);
      b.box(-1.14, -.20, .30, .18, .40, .065, _steel, id: id);
      b.box(.97, -.20, .30, .18, .40, .065, _steel, id: id);
      break;
    case 't045_014':
      for (final x in [-.82, .82]) {
        _rod(b, V3(x, -.55, .25), V3(x, .55, .25), .045, _steel, id);
      }
      for (final y in [-.55, .55]) {
        _rod(b, V3(-.82, y, .25), V3(.82, y, .25), .045, _steel, id);
      }
      for (var i = 0; i < 9; i++) {
        _rod(
          b,
          V3(-.72 + i * .18, -.55, .25),
          V3(-.72 + i * .18, .55, .25),
          .033,
          _steel,
          id,
        );
      }
      for (final x in [-.82, .82])
        for (final y in [-.55, .55]) {
          {
            _rod(b, V3(x, y, 0), V3(x, y, .25), .043, _steel, id);
          }
        }
      break;
    case 't045_015':
      _rod(b, const V3(-.81, 0, .10), const V3(.22, 0, .10), .10, _teal, id);
      for (final y in [-.28, .28]) {
        _rod(b, const V3(.18, 0, .10), V3(.54, y, .10), .045, _steel, id);
        _rod(b, V3(.54, y, .10), V3(.84, y, .10), .045, _steel, id);
      }
      b.box(.78, -.28, .08, .09, .56, .05, _steel, id: id);
      b.box(.65, -.24, .09, .055, .48, .04, _steel, id: id);
      break;
    case 't045_016':
      _knife(b, id, length: 1.35, width: .19);
      break;
    case 't045_017': // open perforated colander bowl, independent handles
      for (var i = 0; i < 28; i++) {
        final a = i * 2 * math.pi / 28, c = (i + 1) * 2 * math.pi / 28;
        _rod(
          b,
          V3(.35 * math.cos(a), .35 * math.sin(a), .05),
          V3(.65 * math.cos(a), .65 * math.sin(a), .52),
          .042,
          _steel,
          id,
          sides: 8,
        );
        _rod(
          b,
          V3(.65 * math.cos(a), .65 * math.sin(a), .52),
          V3(.65 * math.cos(c), .65 * math.sin(c), .52),
          .05,
          _steel,
          id,
          sides: 8,
        );
      }
      b.cylinder(0, 0, 0, .35, .08, _steel, id: id);
      b.box(-.82, -.13, .42, .22, .26, .07, _black, id: id);
      b.box(.60, -.13, .42, .22, .26, .07, _black, id: id);
      break;
    case 't045_018':
      b.cylinder(0, 0, 0, .52, .36, _cream, id: id, topRadius: .47);
      b.cylinder(0, 0, .36, .45, .07, _steel, id: id);
      b.box(-.045, -.05, .43, .09, .33, .06, _red, id: id);
      for (var i = 0; i < 12; i++) {
        final a = i * math.pi / 6, x = .38 * math.cos(a), y = .38 * math.sin(a);
        b.cylinder(x, y, .43, .025, .02, _dark, id: id, sides: 8);
      }
      break;
    case 't045_019':
      _rod(b, const V3(-1.07, 0, .10), const V3(.04, 0, .10), .08, _black, id);
      b.box(.02, -.31, .05, .78, .62, .075, _teal, id: id);
      for (var i = 0; i < 3; i++) {
        b.box(.09, -.21 + i * .21, .126, .55, .055, .008, _dark, id: id);
      }
      break;
    case 't045_020':
      b.box(-.37, -.19, .82, .74, .38, .39, _teal, id: id);
      b.box(-.29, -.10, 1.20, .58, .20, .10, _black, id: id);
      b.cylinder(.46, 0, .84, .15, .11, _steel, id: id);
      _rod(b, const V3(.46, 0, .93), const V3(.77, 0, .93), .045, _steel, id);
      b.cylinder(.77, 0, .87, .085, .16, _black, id: id);
      for (final x in [-.23, .23]) {
        _rod(b, V3(x, 0, .80), V3(x, 0, .36), .035, _steel, id);
        _wireLoop(b, id, x, 0, .13, .17, .26, _steel);
      }
      break;
    case 't045_021':
      _rod(b, const V3(-1.15, 0, .10), const V3(-.28, 0, .10), .10, _wood, id);
      for (var i = 0; i < 5; i++) {
        final angle = i * math.pi / 5;
        for (var j = 0; j < 18; j++) {
          V3 p(int k) {
            final a = k * 2 * math.pi / 18;
            return V3(
              .33 + .65 * math.cos(a),
              .25 * math.sin(a) * math.cos(angle),
              .35 + .25 * math.sin(a) * math.sin(angle),
            );
          }

          _rod(b, p(j), p(j + 1), .023, _steel, id, sides: 6);
        }
      }
      break;
    case 't045_022':
      for (var i = 0; i < 24; i++) {
        final a = i * math.pi / 12, c = (i + 1) * math.pi / 12;
        _rod(
          b,
          V3(.55 * math.cos(a), .55 * math.sin(a), .32),
          V3(.55 * math.cos(c), .55 * math.sin(c), .32),
          .035,
          _steel,
          id,
          sides: 8,
        );
        _rod(
          b,
          V3(.55 * math.cos(a), .55 * math.sin(a), .32),
          const V3(0, 0, .02),
          .016,
          _steel,
          id,
          sides: 6,
        );
      }
      for (var j = 1; j < 5; j++)
        for (var i = 0; i < 24; i++) {
          final radius = .55 * j / 5,
              z = .02 + .30 * j / 5,
              a = i * math.pi / 12,
              c = (i + 1) * math.pi / 12;
          _rod(
            b,
            V3(radius * math.cos(a), radius * math.sin(a), z),
            V3(radius * math.cos(c), radius * math.sin(c), z),
            .015,
            _steel,
            id,
            sides: 6,
          );
        }
      _rod(b, const V3(.55, 0, .32), const V3(1.55, 0, .32), .052, _black, id);
      break;
    case 't045_023':
      for (final sign in [-1, 1]) {
        _rod(
          b,
          const V3(-.75, 0, .10),
          V3(.75, sign * .28, .10),
          .065,
          _steel,
          id,
        );
        b.box(.58, sign * .28 - .12, .05, .42, .24, .09, _black, id: id);
      }
      b.cylinder(-.75, 0, .06, .14, .13, _steel, id: id);
      break;
    case 't045_024':
      b.cylinder(0, 0, 0, .70, .095, _steel, id: id, topRadius: .60);
      b.cylinder(0, 0, .095, .12, .16, _black, id: id);
      break;
    case 't045_025':
      _pot(b, id, radius: .54, height: .52, long: true);
      break;
    case 't045_026':
      b.vessel(0, 0, 0, .72, .31, _steel, _dark, id: id, wall: .035);
      break;
    case 't045_027':
      _hollowTray(b, 1.90, 1.24, .06, id);
      break;
    case 't045_028':
      // Low fluted rim and shallow center.
      b.vessel(0, 0, 0, .72, .18, _steel, _dark, id: id, wall: .04, sides: 36);
      for (var i = 0; i < 24; i++) {
        final a = i * math.pi / 12;
        b.cylinder(
          .72 * math.cos(a),
          .72 * math.sin(a),
          .07,
          .034,
          .11,
          _steel,
          id: id,
          sides: 8,
        );
      }
      break;
    case 't045_029':
      for (final x in [-.54, .54]) {
        b.box(x - .46, -.45, 0, .92, .90, .14, _red, id: id);
        for (var j = 0; j < 4; j++)
          for (var i = 0; i < 4; i++) {
            b.box(
              x - .41 + i * .22,
              -.40 + j * .22,
              .14,
              .19,
              .19,
              .025,
              _cream,
              id: id,
            );
          }
        _wireLoop(b, id, x, -.51, .06, .10, .15, _red);
      }
      break;
    case 't045_030':
      _rod(
        b,
        const V3(-.77, 0, .27),
        const V3(.77, 0, .27),
        .27,
        _wood,
        id,
        sides: 24,
      );
      _rod(b, const V3(-1.17, 0, .27), const V3(-.77, 0, .27), .093, _wood, id);
      _rod(b, const V3(.77, 0, .27), const V3(1.17, 0, .27), .093, _wood, id);
      break;
    case 't045_031':
      b.vessel(0, 0, 0, .71, .64, _teal, _cream, id: id, wall: .055);
      b.cylinder(0, 0, 0, .44, .075, _dark, id: id);
      break;
  }
  return b;
}
