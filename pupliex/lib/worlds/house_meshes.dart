import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'mesh_world.dart';

/// Distinct original study models for the housing exterior vocabulary.
const houseMeshIds = <String>{
  't026_01',
  't026_02',
  't026_03',
  't026_04',
  't026_05',
  't026_06',
  't026_07',
  't026_08',
  't026_09',
  't026_010',
  't026_011',
  't026_012',
  't026_013',
  't026_014',
  't026_015',
  't026_016',
  't026_017',
  't026_018',
  't026_019',
  't026_020',
  't026_021',
  't026_022',
};

List<MeshFace> houseMeshFaces(String id) => houseMeshIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_build(id).faces),
      )
    : const [];
const _wood = Color(0xffa98256),
    _cream = Color(0xffeee0c3),
    _roof = Color(0xffa95543),
    _stone = Color(0xffa9b4b7),
    _glass = Color(0xff80b4c9),
    _dark = Color(0xff3a4b55),
    _grass = Color(0xff6b9a56),
    _soil = Color(0xff926a4d),
    _teal = Color(0xff3a8b87),
    _light = Color(0xfff2d57e),
    _white = Color(0xfff7f4ea);
void _floor(MeshBuilder b, String id, double w, double d, Color c) {
  b.box(-w / 2, -d / 2, 0, w, d, .10, _soil, id: id);
  b.box(-w / 2, -d / 2, .10, w, d, .04, c, id: id);
}

void _fence(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double length, {
  bool alongX = true,
}) {
  final n = math.max(2, (length / .25).floor());
  for (var i = 0; i <= n; i++) {
    final a = i * length / n;
    b.box(
      x + (alongX ? a : 0),
      y + (alongX ? 0 : a),
      .14,
      .09,
      .09,
      .90,
      _wood,
      id: id,
    );
  }
  for (final z in [.35, .77]) {
    b.box(
      x,
      y,
      z,
      alongX ? length + .09 : .08,
      alongX ? .08 : length + .09,
      .09,
      _cream,
      id: id,
    );
  }
}

void _gable(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double w,
  double d,
  double rise,
) {
  final a = V3(x, y, z),
      c = V3(x + w, y, z),
      e = V3(x, y + d, z),
      f = V3(x + w, y + d, z);
  final p = V3(x + w / 2, y, z + rise), q = V3(x + w / 2, y + d, z + rise);
  b.face([a, p, q, e], _roof, id: id);
  b.face([c, f, q, p], _roof, id: id);
  b.face([a, c, p], _cream, id: id);
  b.face([e, q, f], _cream, id: id);
  b.face([e, f, c, a], _dark, id: id);
  for (var i = 1; i < 8; i++) {
    final t = i / 8;
    b.box(
      x + w * t - .018,
      y - .025,
      z + rise * (1 - (2 * t - 1).abs()),
      .036,
      d + .05,
      .025,
      _roof,
      id: id,
    );
  }
}

void _door(
  MeshBuilder b,
  String id, {
  double x = 0,
  double y = 0,
  double z = 0,
  Color color = _teal,
  bool mesh = false,
  bool storm = false,
}) {
  b.box(x - .51, y - .13, z, 1.02, .23, 1.90, _cream, id: id);
  b.box(x - .42, y + .105, z + .06, .84, .075, 1.76, color, id: id);
  if (mesh || storm) {
    b.box(
      x - .34,
      y + .188,
      z + .40,
      .68,
      .018,
      1.30,
      storm ? _glass : _dark,
      id: id,
    );
    if (mesh) {
      for (var i = 1; i < 8; i++) {
        b.box(
          x - .34 + i * .085,
          y + .21,
          z + .40,
          .008,
          .012,
          1.30,
          _stone,
          id: id,
        );
      }
      for (var i = 1; i < 14; i++) {
        b.box(
          x - .34,
          y + .21,
          z + .40 + i * .09,
          .68,
          .012,
          .008,
          _stone,
          id: id,
        );
      }
    } else {
      b.box(x - .34, y + .21, z + 1.05, .68, .018, .045, _cream, id: id);
    }
  } else {
    for (var j = 0; j < 2; j++) {
      for (var i = 0; i < 2; i++) {
        b.box(
          x - .33 + i * .35,
          y + .188,
          z + .20 + j * .73,
          .30,
          .018,
          .61,
          _wood,
          id: id,
        );
      }
    }
  }
  b.box(x + .30, y + .23, z + .92, .07, .08, .08, _light, id: id);
}

void _window(MeshBuilder b, String id) {
  b.box(-.68, -.13, .20, 1.36, .25, 1.44, _cream, id: id);
  b.box(-.55, .13, .32, 1.10, .055, 1.20, _glass, id: id);
  b.box(-.035, .19, .32, .07, .035, 1.20, _white, id: id);
  b.box(-.55, .19, .89, 1.10, .035, .07, _white, id: id);
  b.box(-.78, .10, .10, 1.56, .28, .10, _wood, id: id);
}

void _bush(MeshBuilder b, String id, double x, double y, double z) {
  for (var i = 0; i < 7; i++) {
    final a = i * math.pi * 2 / 7;
    b.cylinder(
      x + .13 * math.cos(a),
      y + .13 * math.sin(a),
      z,
      .16,
      .28 + (i % 3) * .06,
      _grass,
      id: id,
      sides: 10,
      topRadius: .08,
    );
  }
}

MeshBuilder _build(String id) {
  final b = MeshBuilder();
  switch (id) {
    case 't026_01': // three-dimensional cutaway floor plan
      _floor(b, id, 2.8, 2.2, _cream);
      for (final x in [-1.4, 1.3]) {
        b.box(x, -1.1, .14, .10, 2.2, .48, _stone, id: id);
      }
      b.box(-1.4, -1.1, .14, 2.8, .10, .48, _stone, id: id);
      b.box(-.05, -1.0, .14, .10, .85, .48, _stone, id: id);
      b.box(-.05, .38, .14, .10, .72, .48, _stone, id: id);
      b.box(-1.3, .35, .14, .94, .10, .48, _stone, id: id);
      b.box(.48, -.80, .14, .60, .92, .18, _wood, id: id);
      b.box(.48, -.80, .32, .60, .20, .12, _white, id: id);
      b.box(-1.18, -.74, .14, .67, .28, .34, _teal, id: id);
      b.box(-1.18, -.74, .48, .67, .10, .24, _teal, id: id);
      b.box(.30, .66, .14, .75, .31, .24, _wood, id: id);
      break;
    case 't026_02': // fenced back yard behind a house
      _floor(b, id, 3.0, 2.4, _grass);
      b.box(-1.45, -1.15, .14, 2.90, .67, .96, _cream, id: id);
      _gable(b, id, -1.50, -1.20, 1.10, 3, .78, .36);
      _fence(b, id, -1.46, -.40, 1.60, alongX: false);
      _fence(b, id, -1.46, 1.11, 2.82);
      _bush(b, id, 1.10, .72, .14);
      b.box(-.34, .19, .14, .68, .54, .06, _stone, id: id);
      break;
    case 't026_03':
      _floor(b, id, 2.6, .65, _grass);
      _fence(b, id, -1.21, 0, 2.35);
      break;
    case 't026_04': // rounded mailbox and flag
      b.box(-.085, -.085, 0, .17, .17, 1.18, _wood, id: id);
      b.box(-.40, -.27, 1.16, .80, .54, .33, _teal, id: id);
      for (var i = 0; i < 12; i++) {
        V3 p(int j, double x) {
          final a = j * math.pi / 12;
          return V3(x, .27 * math.cos(a), 1.49 + .27 * math.sin(a));
        }

        b.face(
          [p(i, -.40), p(i, .40), p(i + 1, .40), p(i + 1, -.40)],
          _teal,
          id: id,
        );
      }
      b.box(.40, -.28, 1.16, .045, .56, .34, _cream, id: id);
      b.box(-.12, .29, 1.35, .045, .045, .47, _roof, id: id);
      b.box(-.12, .29, 1.73, .25, .045, .09, _roof, id: id);
      break;
    case 't026_05': // driveway with expansion joints and a car
      _floor(b, id, 2.35, 3.0, _grass);
      b.box(-.77, -1.5, .14, 1.54, 3.0, .045, _stone, id: id);
      for (var i = 0; i < 5; i++) {
        b.box(-.76, -1.30 + i * .64, .19, 1.52, .019, .008, _dark, id: id);
      }
      b.box(-.46, -.86, .27, .92, 1.55, .28, _teal, id: id);
      b.box(-.38, -.39, .55, .76, .76, .30, _glass, id: id);
      b.box(-.39, -.40, .85, .78, .78, .08, _teal, id: id);
      for (final x in [-.49, .49]) {
        for (final y in [-.52, .40]) {
          b.box(x - .08, y - .19, .16, .16, .38, .28, _dark, id: id);
        }
      }
      break;
    case 't026_06':
      b.box(-1.15, -.95, 0, 2.3, 1.90, .12, _stone, id: id);
      b.box(-1.15, -.95, .12, .13, 1.9, 1.55, _cream, id: id);
      b.box(1.02, -.95, .12, .13, 1.9, 1.55, _cream, id: id);
      b.box(-1.02, -.95, .12, 2.04, .13, 1.55, _cream, id: id);
      b.box(-1.02, .78, 1.36, 2.04, .17, .31, _cream, id: id);
      _gable(b, id, -1.2, -1.0, 1.67, 2.40, 2, .56);
      break;
    case 't026_07':
      b.box(-1.02, -.16, 0, 2.04, .22, 1.60, _cream, id: id);
      b.box(-.88, .075, .12, 1.76, .065, 1.35, _wood, id: id);
      for (var i = 0; i < 6; i++) {
        b.box(-.88, .15, .14 + i * .22, 1.76, .023, .033, _cream, id: id);
      }
      for (var i = 0; i < 3; i++) {
        b.box(-.72 + i * .52, .18, 1.13, .38, .018, .20, _glass, id: id);
      }
      break;
    case 't026_08':
      _door(b, id, color: _wood, mesh: true);
      break;
    case 't026_09':
      b.box(-.18, -.12, .46, .36, .16, .82, _dark, id: id);
      b.box(-.25, .06, .37, .50, .42, .10, _dark, id: id);
      b.box(-.21, .10, .47, .42, .34, .63, _light, id: id);
      for (final x in [-.22, .19]) {
        b.box(x, .09, .46, .035, .36, .66, _dark, id: id);
      }
      b.box(-.25, .06, 1.10, .50, .42, .09, _dark, id: id);
      b.cylinder(
        0,
        .25,
        1.19,
        .28,
        .20,
        _dark,
        id: id,
        topRadius: .07,
        sides: 12,
      );
      break;
    case 't026_010':
      b.box(-.28, -.11, .15, .56, .22, .97, _cream, id: id);
      b.box(-.20, .12, .23, .40, .04, .81, _dark, id: id);
      b.box(-.13, .17, .78, .26, .05, .15, _glass, id: id);
      b.box(-.09, .17, .40, .18, .07, .18, _light, id: id);
      break;
    case 't026_011':
      _door(b, id, color: _teal);
      break;
    case 't026_012':
      _door(b, id, color: _cream, storm: true);
      break;
    case 't026_013':
      for (var i = 0; i < 4; i++) {
        b.box(
          -.70,
          -.75 + i * .30,
          0,
          1.40,
          1.20 - i * .23,
          .20 * (i + 1),
          _stone,
          id: id,
        );
      }
      for (var i = 0; i < 4; i++) {
        b.box(
          -.74,
          -.72 + i * .30,
          .20 * (i + 1),
          .06,
          .06,
          .67,
          _wood,
          id: id,
        );
      }
      b.face(
        [
          const V3(-.76, -.75, .88),
          const V3(-.69, -.75, .88),
          const V3(-.69, .18, 1.48),
          const V3(-.76, .18, 1.48),
        ],
        _wood,
        id: id,
      );
      break;
    case 't026_014':
      _floor(b, id, 1.9, 2.9, _grass);
      for (var i = 0; i < 6; i++) {
        b.box(
          -.49 + .09 * math.sin(i),
          -1.37 + i * .46,
          .14,
          .98,
          .40,
          .07,
          _stone,
          id: id,
        );
      }
      break;
    case 't026_015':
      _floor(b, id, 2.7, 2.4, _grass);
      b.box(-1.31, -1.16, .14, 2.62, .70, 1.04, _cream, id: id);
      _gable(b, id, -1.37, -1.20, 1.18, 2.74, .82, .46);
      b.box(-.28, -.45, .14, .56, 1.65, .045, _stone, id: id);
      _bush(b, id, -1, .48, .14);
      _bush(b, id, 1, .48, .14);
      for (var i = 0; i < 6; i++) {
        b.cylinder(
          -.92 + i * .36,
          1.04,
          .14,
          .065,
          .20,
          _roof,
          id: id,
          sides: 8,
        );
      }
      break;
    case 't026_016':
      for (final x in [-.92, .92]) {
        for (final y in [-.65, .65]) {
          b.box(x - .07, y - .07, 0, .14, .14, .45, _wood, id: id);
        }
      }
      for (var i = 0; i < 12; i++) {
        b.box(-1 + i * .168, -.78, .45, .155, 1.56, .10, _wood, id: id);
      }
      _fence(b, id, -1, .69, 1.91);
      b.box(-.43, -1.10, .0, .86, .34, .23, _wood, id: id);
      b.box(-.43, -.94, .23, .86, .18, .22, _wood, id: id);
      break;
    case 't026_017':
      _window(b, id);
      break;
    case 't026_018':
      _window(b, id);
      for (final x in [-1.20, .70]) {
        b.box(x, -.03, .20, .50, .20, 1.44, _teal, id: id);
        for (var i = 0; i < 11; i++) {
          b.box(x + .045, .18, .29 + i * .118, .41, .033, .07, _wood, id: id);
        }
      }
      break;
    case 't026_019':
      b.box(-1.10, -.08, .75, 2.2, .16, .60, _cream, id: id);
      _gable(b, id, -1.16, -.57, 1.35, 2.32, 1.18, .48);
      for (var i = 0; i < 14; i++) {
        b.vessel(
          -1.02 + i * .15,
          .65,
          1.24,
          .11,
          .10,
          _stone,
          _dark,
          id: id,
          wall: .022,
          sides: 12,
        );
      }
      b.cylinder(1.06, .65, .12, .095, 1.15, _stone, id: id, sides: 12);
      b.box(.96, .55, .02, .20, .55, .16, _stone, id: id);
      break;
    case 't026_020':
      _gable(b, id, -1.15, -.85, .15, 2.30, 1.70, .83);
      break;
    case 't026_021':
      b.box(-.36, -.36, 0, .72, .72, 1.45, _roof, id: id);
      for (var j = 0; j < 7; j++) {
        b.box(-.36, .365, .12 + j * .19, .72, .012, .024, _cream, id: id);
      }
      b.box(-.43, -.43, 1.45, .86, .86, .13, _stone, id: id);
      b.vessel(
        0,
        0,
        1.58,
        .26,
        .18,
        _roof,
        _dark,
        id: id,
        wall: .06,
        sides: 12,
      );
      break;
    case 't026_022':
      b.cylinder(0, 0, 0, .22, .08, _stone, id: id);
      b.cylinder(0, 0, .08, .045, 1.80, _stone, id: id, sides: 10);
      b.box(-.70, -.035, 1.70, 1.40, .07, .07, _dark, id: id);
      for (var i = 0; i < 6; i++) {
        final x = -.56 + i * .22, length = .24 + i * .085;
        b.box(x - .025, -length / 2, 1.74, .05, length, .045, _stone, id: id);
      }
      b.box(-.04, -.42, 1.06, .08, .84, .05, _dark, id: id);
      break;
  }
  return b;
}
