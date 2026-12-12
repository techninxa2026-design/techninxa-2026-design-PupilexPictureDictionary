import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'mesh_world.dart';

/// Independently authored fruit meshes, not scaled copies of one image.
/// IDs follow the existing fruit registry; ripeness explicitly uses bananas.
const fruitMeshIds = <String>{
  't037_01',
  't037_02',
  't037_03',
  't037_04',
  't037_05',
  't037_06',
  't037_07',
  't037_09',
  't037_010',
  't037_011',
  't037_012',
  't037_013',
  't037_014',
  't037_015',
  't037_016',
  't037_018',
  't037_019',
  't037_020',
  't037_021',
  't037_022',
  't037_023',
  't037_024',
  't037_025',
  't037_026',
  't037_028',
  't037_029',
  't037_030',
};

List<MeshFace> fruitMeshFaces(String id) => fruitMeshIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_fruit(id).faces),
      )
    : const [];
const _leaf = Color(0xff39734a),
    _stem = Color(0xff80583e),
    _yellow = Color(0xffedc95e),
    _orange = Color(0xffeea14a),
    _green = Color(0xff6b9d4c),
    _red = Color(0xffcf514f),
    _purple = Color(0xff765482),
    _cream = Color(0xfff2e4ba),
    _dark = Color(0xff534149);

/// Closed polygonal lathe. Small end radii avoid degenerate pole faces.
void _profile(
  MeshBuilder b,
  double x,
  double y,
  double z,
  double sx,
  double sy,
  List<({double z, double r})> profile,
  Color color,
  String id, {
  int sides = 20,
  Color Function(int ring, int side)? surface,
}) {
  final rings = <List<V3>>[];
  for (final p in profile) {
    rings.add([
      for (var i = 0; i < sides; i++)
        V3(
          x + sx * p.r * math.cos(i * 2 * math.pi / sides),
          y + sy * p.r * math.sin(i * 2 * math.pi / sides),
          z + p.z,
        ),
    ]);
  }
  b.face(rings.first.reversed.toList(), color, id: id);
  b.face(rings.last, color, id: id);
  for (var k = 0; k < rings.length - 1; k++) {
    for (var i = 0; i < sides; i++) {
      final j = (i + 1) % sides;
      b.face(
        [rings[k][i], rings[k][j], rings[k + 1][j], rings[k + 1][i]],
        surface?.call(k, i) ?? color,
        id: id,
      );
    }
  }
}

void _ellipsoid(
  MeshBuilder b,
  double x,
  double y,
  double z,
  double rx,
  double ry,
  double rz,
  Color color,
  String id, {
  int sides = 18,
  int levels = 10,
  Color Function(int ring, int side)? surface,
}) {
  _profile(
    b,
    x,
    y,
    z,
    rx,
    ry,
    [
      for (var i = 0; i <= levels; i++)
        (
          z: rz * (1 - math.cos(i * math.pi / levels)),
          r: math.max(.01, math.sin(i * math.pi / levels)),
        ),
    ],
    color,
    id,
    sides: sides,
    surface: surface,
  );
}

void _leafAt(
  MeshBuilder b,
  double x,
  double y,
  double z,
  String id, {
  double dx = .42,
  double dy = .17,
}) {
  final a = V3(x, y, z),
      p = V3(x + dx * .42, y + dy - .13, z + .15),
      q = V3(x + dx, y + dy, z + .08),
      r = V3(x + dx * .48, y + dy + .13, z + .12);
  b.face([a, p, q, r], _leaf, id: id);
  b.face([r, q, p, a], _leaf, id: id);
}

void _stalk(MeshBuilder b, double x, double y, double z, String id) {
  b.cylinder(x, y, z, .05, .21, _stem, id: id, sides: 10, topRadius: .035);
  _leafAt(b, x, y, z + .12, id);
}

void _banana(
  MeshBuilder b,
  double y,
  Color color,
  String id, {
  bool bruised = false,
}) {
  final rings = <List<V3>>[];
  const sides = 14, steps = 20;
  for (var k = 0; k <= steps; k++) {
    final u = k / steps, theta = math.pi * (.16 + .68 * u);
    final x = 1.08 * math.cos(theta), z = .22 + 1.0 * (1 - math.sin(theta));
    final radius = .055 + .19 * math.pow(math.sin(math.pi * u), .48);
    // The ring plane follows the curved centerline tangent.
    for (var i = 0; i < sides; i++) {
      final a = i * 2 * math.pi / sides;
      if (i == 0) rings.add([]);
      rings[k].add(
        V3(
          x + radius * math.cos(a) * math.cos(theta),
          y + radius * math.sin(a),
          z - radius * math.cos(a) * math.sin(theta),
        ),
      );
    }
  }
  b.face(rings.first.reversed.toList(), _stem, id: id);
  b.face(rings.last, _stem, id: id);
  for (var k = 0; k < steps; k++)
    for (var i = 0; i < sides; i++) {
      final j = (i + 1) % sides;
      final c = bruised && (k * 7 + i * 5) % 19 < 4
          ? const Color(0xff634a36)
          : color;
      // Both normal orientations are available for this closed curved mesh.
      final f = [rings[k][i], rings[k][j], rings[k + 1][j], rings[k + 1][i]];
      b.face(f, c, id: id);
      b.face(f.reversed.toList(), c, id: id);
    }
}

MeshBuilder _fruit(String id) {
  final b = MeshBuilder();
  switch (id) {
    case 't037_01': // grape bunch
      for (var row = 0; row < 4; row++) {
        final n = 4 - row;
        for (var i = 0; i < n; i++) {
          _ellipsoid(
            b,
            (i - (n - 1) / 2) * .39,
            0,
            .22 + row * .34,
            .24,
            .23,
            .24,
            Color.lerp(_purple, const Color(0xff9b76ac), (row + i) % 3 * .18)!,
            id,
            sides: 14,
            levels: 8,
          );
        }
      }
      for (final x in [-.31, .12, .49]) {
        _ellipsoid(
          b,
          x,
          .26,
          .54,
          .23,
          .22,
          .23,
          _purple,
          id,
          sides: 14,
          levels: 8,
        );
      }
      _stalk(b, 0, 0, 1.65, id);
      break;
    case 't037_02': // pineapple with patterned body and pointed crown
      _profile(
        b,
        0,
        0,
        0,
        .70,
        .67,
        [
          (z: 0, r: .25),
          (z: .12, r: .73),
          (z: .42, r: .97),
          (z: .89, r: 1),
          (z: 1.34, r: .81),
          (z: 1.49, r: .42),
        ],
        _yellow,
        id,
        sides: 24,
        surface: (k, i) => (k + i) % 2 == 0
            ? const Color(0xffc58e36)
            : const Color(0xffe7ad42),
      );
      for (var i = 0; i < 12; i++) {
        final a = i * math.pi / 6,
            dx = .42 * math.cos(a),
            dy = .42 * math.sin(a);
        final p = V3(dx * .25, dy * .25, 1.37),
            l = V3(dx - .07, dy + .09, 1.68),
            tip = V3(dx * 1.3, dy * 1.3, 2.12 + (i % 3) * .17),
            r = V3(dx + .07, dy - .09, 1.66);
        b.face([p, l, tip, r], _leaf, id: id);
        b.face([r, tip, l, p], _leaf, id: id);
      }
      break;
    case 't037_03':
      for (final y in [-.29, 0.0, .29]) {
        _banana(b, y, _yellow, id);
      }
      break;
    case 't037_04': // apple shoulders and top indentation
      _profile(
        b,
        0,
        0,
        0,
        .74,
        .70,
        [
          (z: 0, r: .33),
          (z: .13, r: .68),
          (z: .38, r: .96),
          (z: .75, r: 1),
          (z: 1.08, r: .90),
          (z: 1.23, r: .63),
          (z: 1.15, r: .13),
        ],
        _red,
        id,
        surface: (k, i) =>
            Color.lerp(_red, const Color(0xffed9d57), ((i + 3) % 20) / 55)!,
      );
      _stalk(b, 0, 0, 1.15, id);
      break;
    case 't037_05':
      _ellipsoid(
        b,
        0,
        0,
        0,
        .70,
        .62,
        .64,
        const Color(0xffed9878),
        id,
        surface: (k, i) =>
            i % 8 == 0 ? const Color(0xffcf6d64) : const Color(0xffed9878),
      );
      _leafAt(b, 0, 0, 1.24, id);
      break;
    case 't037_06':
      _profile(
        b,
        0,
        0,
        0,
        .76,
        .68,
        [
          (z: 0, r: .18),
          (z: .14, r: .73),
          (z: .42, r: 1),
          (z: .69, r: .91),
          (z: .95, r: .57),
          (z: 1.25, r: .40),
          (z: 1.52, r: .22),
          (z: 1.60, r: .07),
        ],
        _green,
        id,
      );
      _stalk(b, 0, 0, 1.60, id);
      break;
    case 't037_07':
      for (final x in [-.42, .42]) {
        _ellipsoid(
          b,
          x,
          0,
          0,
          .42,
          .40,
          .40,
          const Color(0xffeeaf60),
          id,
          surface: (k, i) =>
              i == 0 ? const Color(0xffc78049) : const Color(0xffeeaf60),
        );
      }
      break;
    case 't037_09':
      _ellipsoid(
        b,
        0,
        0,
        0,
        .84,
        .79,
        .72,
        const Color(0xffedc072),
        id,
        surface: (k, i) => (k * 7 + i * 3) % 11 == 0
            ? const Color(0xffdca764)
            : const Color(0xffedc072),
      );
      break;
    case 't037_010':
      _ellipsoid(
        b,
        0,
        0,
        0,
        .70,
        .67,
        .69,
        _orange,
        id,
        surface: (k, i) =>
            (k + i * 3) % 7 == 0 ? const Color(0xffe3943c) : _orange,
      );
      _stalk(b, 0, 0, 1.37, id);
      break;
    case 't037_011':
    case 't037_012':
      final lemon = id == 't037_011', color = lemon ? _yellow : _green;
      _profile(
        b,
        0,
        0,
        0,
        .54,
        .51,
        [
          (z: 0, r: .12),
          (z: .12, r: .34),
          (z: .32, r: .79),
          (z: .65, r: 1),
          (z: 1.0, r: .77),
          (z: 1.20, r: .36),
          (z: 1.31, r: .12),
        ],
        color,
        id,
      );
      break;
    case 't037_013':
      _ellipsoid(b, 0, 0, 0, .73, .69, .48, const Color(0xffed8a3e), id);
      _leafAt(b, 0, 0, .96, id);
      break;
    case 't037_014': // avocado with pear-shaped dark skin and visible cut half
      _profile(
        b,
        -.48,
        0,
        0,
        .53,
        .48,
        [
          (z: 0, r: .15),
          (z: .15, r: .80),
          (z: .42, r: 1),
          (z: .72, r: .75),
          (z: 1.05, r: .44),
          (z: 1.23, r: .12),
        ],
        const Color(0xff41664a),
        id,
      );
      _profile(
        b,
        .47,
        0,
        0,
        .50,
        .43,
        [(z: 0, r: .18), (z: .17, r: .85), (z: .36, r: 1), (z: .45, r: .99)],
        _green,
        id,
      );
      _ellipsoid(b, .47, 0, .42, .43, .35, .065, const Color(0xffd5db86), id);
      _ellipsoid(b, .47, 0, .52, .22, .21, .19, _stem, id);
      break;
    case 't037_015':
      _ellipsoid(
        b,
        -.48,
        0,
        0,
        .65,
        .61,
        .64,
        const Color(0xffc8ac75),
        id,
        surface: (k, i) => (k + i) % 4 == 0
            ? const Color(0xffe0c79a)
            : const Color(0xffb99e68),
      );
      _profile(
        b,
        .61,
        0,
        0,
        .57,
        .49,
        [(z: 0, r: .12), (z: .18, r: .77), (z: .40, r: 1)],
        _green,
        id,
      );
      _ellipsoid(b, .61, 0, .40, .53, .45, .065, _orange, id);
      _ellipsoid(b, .61, 0, .48, .24, .20, .035, _cream, id);
      break;
    case 't037_016':
      for (final x in [-.42, .42]) {
        _ellipsoid(b, x, 0, 0, .40, .38, .39, const Color(0xffaa3548), id);
        b.cylinder(
          x,
          0,
          .75,
          .035,
          .47,
          _leaf,
          id: id,
          sides: 10,
          topRadius: .024,
        );
      }
      b.box(-.40, -.025, 1.20, .80, .05, .045, _leaf, id: id);
      break;
    case 't037_018':
      for (var k = 0; k < 3; k++) {
        final n = 8 - k * 2;
        for (var i = 0; i < n; i++) {
          final a = i * 2 * math.pi / n, r = .37 - k * .08;
          _ellipsoid(
            b,
            r * math.cos(a),
            r * math.sin(a),
            k * .29,
            .20,
            .20,
            .20,
            const Color(0xffbd4563),
            id,
            sides: 10,
            levels: 6,
          );
        }
      }
      _ellipsoid(b, 0, 0, .83, .20, .20, .18, _red, id, sides: 12, levels: 6);
      break;
    case 't037_019':
      for (final x in [-.41, .41])
        for (final y in [-.33, .33]) {
          _ellipsoid(
            b,
            x,
            y,
            0,
            .36,
            .34,
            .33,
            const Color(0xff617ca5),
            id,
            sides: 16,
            levels: 8,
          );
          b.cylinder(
            x,
            y,
            .65,
            .12,
            .025,
            const Color(0xff384d6c),
            id: id,
            sides: 5,
          );
        }
      break;
    case 't037_020': // papaya cut surface and seeds
      _profile(
        b,
        0,
        0,
        0,
        .84,
        .53,
        [(z: 0, r: .10), (z: .18, r: .68), (z: .36, r: 1)],
        _green,
        id,
      );
      _ellipsoid(b, 0, 0, .36, .80, .49, .065, _orange, id);
      _ellipsoid(b, 0, 0, .43, .40, .23, .035, const Color(0xffb66d45), id);
      for (var i = 0; i < 10; i++) {
        _ellipsoid(
          b,
          -.31 + i * .065,
          (i.isEven ? .06 : -.06),
          .47,
          .065,
          .06,
          .05,
          _dark,
          id,
          sides: 8,
          levels: 5,
        );
      }
      break;
    case 't037_021':
      _profile(
        b,
        0,
        0,
        0,
        .72,
        .55,
        [
          (z: 0, r: .13),
          (z: .14, r: .55),
          (z: .43, r: .95),
          (z: .82, r: 1),
          (z: 1.13, r: .79),
          (z: 1.31, r: .42),
          (z: 1.38, r: .07),
        ],
        _yellow,
        id,
        surface: (k, i) => Color.lerp(_yellow, _red, ((i + 5) % 20) / 25)!,
      );
      break;
    case 't037_022':
      _ellipsoid(
        b,
        -.47,
        0,
        0,
        .63,
        .60,
        .61,
        _stem,
        id,
        surface: (k, i) => i % 3 == 0 ? const Color(0xff956c4b) : _stem,
      );
      b.vessel(.56, 0, .0, .59, .57, _stem, _cream, id: id, wall: .11);
      b.vessel(.56, 0, .50, .48, .07, _cream, _cream, id: id, wall: .06);
      break;
    case 't037_023':
      for (var i = 0; i < 3; i++) {
        final x = (i - 1) * .46;
        _ellipsoid(
          b,
          x,
          i.isEven ? 0 : .30,
          0,
          .32,
          .24,
          .37,
          const Color(0xffb58756),
          id,
          surface: (k, j) => j % 4 == 0 ? _stem : const Color(0xffb58756),
        );
      }
      break;
    case 't037_024':
      _ellipsoid(
        b,
        0,
        0,
        0,
        1.00,
        .69,
        .63,
        _green,
        id,
        sides: 24,
        surface: (k, i) =>
            i % 4 < 2 ? const Color(0xff39754b) : const Color(0xff82ac56),
      );
      break;
    case 't037_025':
    case 't037_026':
      final date = id == 't037_025';
      for (var i = 0; i < 3; i++) {
        _ellipsoid(
          b,
          (i - 1) * .52,
          i.isEven ? 0 : .27,
          0,
          .29,
          .24,
          date ? .49 : .33,
          date ? _stem : _purple,
          id,
          surface: (k, j) =>
              (k + j) % 4 == 0 ? _dark : (date ? _stem : _purple),
        );
      }
      break;
    case 't037_028':
      _banana(b, 0, const Color(0xff87ad55), id);
      break;
    case 't037_029':
      _banana(b, 0, _yellow, id);
      break;
    case 't037_030':
      _banana(b, 0, const Color(0xffb29a54), id, bruised: true);
      break;
  }
  return b;
}
