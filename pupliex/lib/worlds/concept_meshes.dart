import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'mesh_world.dart';

/// Original, meaning-specific geometry for colors, spatial relationships and
/// cardinal quantities. Study artwork does not automatically authorize quizzes.
const colorMeshIds = <String>{
  't009_01',
  't009_02',
  't009_03',
  't009_04',
  't009_05',
  't009_06',
  't009_07',
  't009_08',
  't009_09',
  't009_010',
  't009_011',
  't009_012',
  't009_013',
  't009_014',
  't009_015',
};
const positionMeshIds = <String>{
  't010_01',
  't010_02',
  't010_03',
  't010_04',
  't010_05',
  't010_06',
  't010_07',
  't010_08',
  't010_09',
};
const quantityMeshIds = <String>{
  't011_01',
  't011_02',
  't011_03',
  't011_04',
  't011_05',
  't011_06',
  't011_07',
  't011_08',
  't011_09',
  't011_010',
  't011_011',
  't011_012',
  't011_013',
  't011_014',
  't011_015',
  't011_016',
  't011_017',
  't011_018',
  't011_019',
  't011_020',
  't011_021',
  't011_030',
  't011_040',
  't011_060',
  't011_070',
  't011_080',
  't011_090',
  't011_0100',
};
const _colors = <Color>[
  Color(0xff286bd1),
  Color(0xff192c71),
  Color(0xff8dc8f3),
  Color(0xff30bdb6),
  Color(0xff8f959d),
  Color(0xfff18c35),
  Color(0xff8a55c7),
  Color(0xff369957),
  Color(0xffdfcba6),
  Color(0xffeb93bd),
  Color(0xff855237),
  Color(0xfff4ca3d),
  Color(0xffd84948),
  Color(0xfffaf9f4),
  Color(0xff171a20),
];
const _red = Color(0xffd84948),
    _yellow = Color(0xfff4ca3d),
    _turquoise = Color(0xff30bdb6),
    _gray = Color(0xff8f959d),
    _blue = Color(0xff192c71),
    _beige = Color(0xffdfcba6),
    _green = Color(0xff369957),
    _orange = Color(0xfff18c35),
    _white = Color(0xfffaf9f4),
    _black = Color(0xff171a20),
    _base = Color(0xffdad7cc);

List<MeshFace> conceptMeshFaces(String id) {
  if (!colorMeshIds.contains(id) &&
      !positionMeshIds.contains(id) &&
      !quantityMeshIds.contains(id)) {
    return const [];
  }
  return studyGeometryCache.putIfAbsent(
    id,
    () => List.unmodifiable(_build(id).faces),
  );
}

MeshBuilder _build(String id) {
  final b = MeshBuilder(), n = int.parse(id.split('_').last);
  if (colorMeshIds.contains(id)) {
    // The shape stays constant so the color itself is the learning cue.
    final c = _colors[n - 1];
    b.cylinder(0, 0, 0, .72, .15, c, id: id, sides: 32);
    b.cylinder(0, 0, .15, .72, .55, c, id: id, sides: 32, topRadius: .62);
    b.cylinder(0, 0, .70, .62, .12, c, id: id, sides: 32, topRadius: .49);
  } else if (positionMeshIds.contains(id)) {
    void block(double x, double y, double z, Color c) {
      b.box(x, y, z, .72, .72, .72, c, id: id);
    }

    switch (n) {
      case 1:
      case 2:
        // x increases toward the right of the isometric view.
        block(-.84, 0, 0, _red);
        block(.30, 0, 0, _yellow);
        break;
      case 3:
      case 4:
        // The positive y position is closer to the camera.
        block(0, -.75, 0, _turquoise);
        block(0, .48, 0, _gray);
        break;
      case 5:
        b.box(-.78, -.78, 0, 1.56, 1.56, .12, _beige, id: id);
        for (final x in [-.78, .66]) {
          b.box(x, -.78, .12, .12, 1.56, .52, _beige, id: id);
        }
        for (final y in [-.78, .66]) {
          b.box(-.66, y, .12, 1.32, .12, .52, _beige, id: id);
        }
        block(-.36, -.36, .12, _blue);
        break;
      case 6:
      case 7:
        b.box(-.64, -.62, 0, 1.28, 1.24, .08, _base, id: id);
        block(-.36, -.36, .08, _orange);
        for (final x in [-.62, .54]) {
          b.box(x, -.60, .08, .08, .08, 1.68, _base, id: id);
        }
        b.box(-.64, -.62, 1.76, 1.28, 1.24, .08, _base, id: id);
        block(-.36, -.36, 1.84, _green);
        break;
      case 8:
      case 9:
        block(-.36, -.36, 0, _black);
        block(-.36, -.36, .72, _white);
        break;
    }
  } else {
    // A visible count, not a text label or a random decorative shape.
    // Every ten objects are grouped in a row; the remainder stays countable.
    final columns = math.min(n, 10), rows = (n / 10).ceil();
    const gap = .29;
    b.box(
      -columns * gap / 2 - .10,
      -rows * gap / 2 - .10,
      0,
      columns * gap + .20,
      rows * gap + .20,
      .07,
      _base,
      id: id,
    );
    for (var i = 0; i < n; i++) {
      final x = (i % 10 - (columns - 1) / 2) * gap,
          y = (i ~/ 10 - (rows - 1) / 2) * gap;
      final c = (i ~/ 10).isEven ? _turquoise : _blue;
      b.cylinder(x, y, .07, .105, .17, c, id: id, sides: 10);
    }
  }
  return b;
}
