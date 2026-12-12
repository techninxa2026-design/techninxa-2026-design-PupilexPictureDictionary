import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'mesh_world.dart';

/// Original study-only objects for the hair-care collection.
const hairToolMeshIds = <String>{
  't017_018',
  't017_019',
  't017_020',
  't017_021',
};

/// Hair shape and color concepts share a neutral bust so that the target
/// attribute, rather than unrelated clothing or facial traits, varies.
const hairStyleMeshIds = <String>{
  't017_04',
  't017_05',
  't017_07',
  't017_08',
  't017_09',
  't017_010',
  't017_011',
  't017_012',
  't017_013',
  't017_014',
  't017_015',
  't017_016',
  't017_017',
};
const hairActionMeshIds = <String>{'t017_0A', 't017_0B', 't017_0C', 't017_0D'};
const hairStudyMeshIds = <String>{
  ...hairToolMeshIds,
  ...hairStyleMeshIds,
  ...hairActionMeshIds,
};
bool hasHairAction(String id) => hairActionMeshIds.contains(id);
List<MeshFace> hairActionFaces(String id, double phase) {
  if (!hasHairAction(id)) return const [];
  final b = MeshBuilder();
  _hairAction(b, id, phase.isFinite ? phase.clamp(0.0, 1.0).toDouble() : 0.0);
  return List.unmodifiable(b.faces);
}

const _teal = Color(0xff398c86),
    _dark = Color(0xff354750),
    _steel = Color(0xffbacbd0),
    _wood = Color(0xffbe8964),
    _pink = Color(0xffdc8093),
    _gold = Color(0xffedbd65);

List<MeshFace> hairToolFaces(String id) => hairStudyMeshIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_build(id).faces),
      )
    : const [];

/// Extrude a convex outline counterclockwise in the xy plane.
void _plate(
  MeshBuilder b,
  String id,
  List<V3> outline,
  double z,
  double h,
  Color c,
) {
  final low = outline.map((p) => V3(p.x, p.y, z)).toList();
  final high = outline.map((p) => V3(p.x, p.y, z + h)).toList();
  b.face(low.reversed.toList(), c, id: id);
  b.face(high, c, id: id);
  for (var i = 0; i < low.length; i++) {
    final j = (i + 1) % low.length;
    b.face([low[i], low[j], high[j], high[i]], c, id: id);
  }
}

void _oval(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double rx,
  double ry,
  double z,
  double h,
  Color c,
) {
  _plate(
    b,
    id,
    [
      for (var i = 0; i < 24; i++)
        V3(
          x + rx * math.cos(i * math.pi / 12),
          y + ry * math.sin(i * math.pi / 12),
          0,
        ),
    ],
    z,
    h,
    c,
  );
}

/// A genuinely open elliptical finger grip, not a solid disc.
void _ring(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double rx,
  double ry,
  double z,
  double h,
  Color c,
) {
  const n = 24;
  List<V3> circle(double scale, double height) => [
    for (var i = 0; i < n; i++)
      V3(
        x + rx * scale * math.cos(i * 2 * math.pi / n),
        y + ry * scale * math.sin(i * 2 * math.pi / n),
        height,
      ),
  ];
  final a = circle(1, z),
      q = circle(1, z + h),
      u = circle(.67, z),
      v = circle(.67, z + h);
  for (var i = 0; i < n; i++) {
    final j = (i + 1) % n;
    b.face([a[i], a[j], q[j], q[i]], c, id: id);
    b.face([q[i], q[j], v[j], v[i]], c, id: id);
    b.face([u[j], u[i], v[i], v[j]], c, id: id);
    b.face([a[j], a[i], u[i], u[j]], c, id: id);
  }
}

/// Horizontal tapered tube with a dark outlet facing the viewer.
void _barrel(
  MeshBuilder b,
  String id,
  double x0,
  double x1,
  double z,
  double r0,
  double r1,
  Color c,
) {
  const n = 24;
  List<V3> ring(double x, double radius) => [
    for (var i = 0; i < n; i++)
      V3(
        x,
        radius * math.cos(i * 2 * math.pi / n),
        z + radius * math.sin(i * 2 * math.pi / n),
      ),
  ];
  final a = ring(x0, r0), q = ring(x1, r1);
  b.face(a.reversed.toList(), c, id: id);
  b.face(q, c, id: id);
  for (var i = 0; i < n; i++) {
    final j = (i + 1) % n;
    b.face([a[i], a[j], q[j], q[i]], c, id: id);
  }
}

MeshBuilder _build(String id) {
  final b = MeshBuilder();
  if (hasHairAction(id)) {
    _hairAction(b, id, .55);
    return b;
  }
  if (hairStyleMeshIds.contains(id)) {
    _portrait(b, id);
    return b;
  }
  switch (id) {
    case 't017_018':
      // Paddle brush, molded handle, cushion and individually raised bristles.
      _oval(b, id, -.68, 0, .79, .16, 0, .16, _wood);
      _oval(b, id, .43, 0, .72, .51, 0, .20, _wood);
      _oval(b, id, .43, 0, .63, .43, .20, .06, _dark);
      for (var i = -3; i <= 3; i++) {
        for (var j = -2; j <= 2; j++) {
          if (i * i / 10 + j * j / 5 > 1) continue;
          final x = .43 + i * .17, y = j * .16;
          b.cylinder(x, y, .26, .026, .23, _dark, id: id, sides: 8);
          b.cylinder(x, y, .49, .043, .035, _gold, id: id, sides: 8);
        }
      }
      break;
    case 't017_019':
      // Two open finger loops, crossing tapering blades and raised pivot.
      _ring(b, id, -.81, -.30, .43, .29, .05, .14, _teal);
      _ring(b, id, -.81, .36, .43, .29, .05, .14, _teal);
      _plate(
        b,
        id,
        [
          const V3(-.65, -.18, 0),
          const V3(1.18, .62, 0),
          const V3(-.67, .02, 0),
        ],
        .15,
        .07,
        _steel,
      );
      _plate(
        b,
        id,
        [
          const V3(-.67, .16, 0),
          const V3(1.18, -.62, 0),
          const V3(-.65, .32, 0),
        ],
        .24,
        .07,
        _steel,
      );
      b.cylinder(0, 0, .31, .12, .035, _dark, id: id, sides: 20);
      b.box(-.065, -.014, .345, .13, .028, .012, _steel, id: id);
      break;
    case 't017_020':
      // Handheld dryer: rear intake, body, narrowing nozzle and angled grip.
      _barrel(b, id, -.80, .34, 1.24, .44, .39, _teal);
      _barrel(b, id, .34, 1.02, 1.24, .39, .22, _dark);
      _barrel(b, id, 1.02, 1.09, 1.24, .22, .22, _steel);
      _barrel(b, id, 1.09, 1.10, 1.24, .17, .17, _dark);
      b.box(-.42, -.17, .12, .30, .34, .86, _dark, id: id);
      b.box(-.43, -.19, .17, .32, .38, .13, _teal, id: id);
      b.box(-.36, .17, .69, .16, .03, .13, _pink, id: id);
      for (var i = -2; i <= 2; i++) {
        b.box(-.815, -.25, 1.22 + i * .105, .02, .50, .033, _dark, id: id);
      }
      break;
    case 't017_021':
      // Three hollow ribbed rollers, varied diameters and open centers.
      final sizes = [
        (-.60, -.32, .33, .96, _pink),
        (.46, -.28, .39, 1.14, _teal),
        (-.03, .52, .29, .79, _gold),
      ];
      for (final (x, y, r, h, c) in sizes) {
        _ring(b, id, x, y, r, r, 0, h, c);
        for (var i = 0; i < 16; i++) {
          final a = i * math.pi / 8;
          b.cylinder(
            x + r * math.cos(a),
            y + r * math.sin(a),
            .04,
            .023,
            h - .08,
            c,
            id: id,
            sides: 8,
          );
        }
        _ring(b, id, x, y, r + .028, r + .028, h - .07, .09, c);
      }
      break;
  }
  return b;
}

const _skin = Color(0xffbf8f71),
    _shirt = Color(0xff668e9a),
    _brown = Color(0xff684233),
    _black = Color(0xff302c2a);

void _ellipsoid(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double rx,
  double ry,
  double rz,
  Color c, {
  int sides = 16,
  int bands = 8,
}) {
  final rings = [
    for (var j = 0; j <= bands; j++)
      [
        for (var i = 0; i < sides; i++)
          V3(
            x +
                rx *
                    math.max(.015, math.sin(j * math.pi / bands)) *
                    math.cos(i * 2 * math.pi / sides),
            y +
                ry *
                    math.max(.015, math.sin(j * math.pi / bands)) *
                    math.sin(i * 2 * math.pi / sides),
            z - rz * math.cos(j * math.pi / bands),
          ),
      ],
  ];
  b.face(rings.first.reversed.toList(), c, id: id);
  b.face(rings.last, c, id: id);
  for (var j = 0; j < bands; j++) {
    for (var i = 0; i < sides; i++) {
      final k = (i + 1) % sides;
      b.face(
        [rings[j][i], rings[j][k], rings[j + 1][k], rings[j + 1][i]],
        c,
        id: id,
      );
    }
  }
}

/// Continuous scalp shell; the front hairline is higher than the nape.
/// Angles are measured from the crown; the open lower edge follows the head.
void _scalp(
  MeshBuilder b,
  String id,
  Color hair, {
  double fullness = 1,
  double backDepth = 1.88,
}) {
  const n = 28, m = 10;
  final rings = [
    for (var j = 0; j <= m; j++)
      [
        for (var i = 0; i < n; i++)
          () {
            final phi = i * 2 * math.pi / n;
            final front = math.max(0.0, math.sin(phi));
            final theta = (backDepth - (backDepth - 1.04) * front) * j / m;
            final radial = math.max(.015, math.sin(theta));
            return V3(
              .57 * fullness * radial * math.cos(phi),
              .48 * fullness * radial * math.sin(phi),
              1.58 + .65 * fullness * math.cos(theta),
            );
          }(),
      ],
  ];
  b.face(rings.first, hair, id: id);
  for (var j = 0; j < m; j++) {
    for (var i = 0; i < n; i++) {
      final k = (i + 1) % n;
      b.face(
        [rings[j][i], rings[j + 1][i], rings[j + 1][k], rings[j][k]],
        hair,
        id: id,
      );
    }
  }
}

void _portrait(MeshBuilder b, String id, {bool bare = false}) {
  const hairColors = <String, Color>{
    't017_013': Color(0xffb4b7b8),
    't017_014': Color(0xffab492b),
    't017_015': _black,
    't017_016': Color(0xffe0b95e),
    't017_017': _brown,
  };
  final hair = hairColors[id] ?? _brown;
  // Shared neutral bust and face, with distinct anatomical volumes.
  _ellipsoid(b, id, 0, 0, .36, .78, .34, .36, _shirt);
  b.cylinder(0, 0, .55, .21, .48, _skin, id: id, sides: 20);
  _ellipsoid(b, id, 0, 0, 1.57, .52, .43, .63, _skin, sides: 24, bands: 12);
  for (final side in [-1.0, 1.0]) {
    _ellipsoid(
      b,
      id,
      side * .51,
      .005,
      1.53,
      .095,
      .12,
      .17,
      _skin,
      sides: 12,
      bands: 6,
    );
    _ellipsoid(
      b,
      id,
      side * .19,
      .395,
      1.65,
      .086,
      .046,
      .034,
      const Color(0xfffaf4e9),
      sides: 12,
      bands: 6,
    );
    _ellipsoid(
      b,
      id,
      side * .19,
      .435,
      1.65,
      .034,
      .014,
      .029,
      _black,
      sides: 10,
      bands: 6,
    );
    _ellipsoid(
      b,
      id,
      side * .19,
      .386,
      1.77,
      .093,
      .025,
      .020,
      _dark,
      sides: 10,
      bands: 6,
    );
  }
  _ellipsoid(b, id, 0, .424, 1.50, .075, .087, .12, _skin, sides: 12, bands: 6);
  _ellipsoid(
    b,
    id,
    0,
    .375,
    1.30,
    .13,
    .027,
    .026,
    const Color(0xff975f54),
    sides: 12,
    bands: 6,
  );
  if (bare || id == 't017_012') return; // Bald: no hair volume.
  final short = id == 't017_04';
  _scalp(
    b,
    id,
    hair,
    fullness: short ? 1.0 : 1.06,
    backDepth: short ? 1.52 : 1.92,
  );
  switch (id) {
    case 't017_05': // Shoulder length bob, including back mass.
      _ellipsoid(b, id, 0, -.29, 1.29, .53, .25, .73, hair);
      for (final side in [-1.0, 1.0]) {
        _ellipsoid(b, id, side * .49, .03, 1.36, .18, .24, .77, hair);
      }
      break;
    case 't017_07': // Sideburns descend just in front of the ears.
      for (final side in [-1.0, 1.0]) {
        _ellipsoid(
          b,
          id,
          side * .47,
          .22,
          1.55,
          .081,
          .075,
          .27,
          hair,
          sides: 12,
          bands: 8,
        );
      }
      break;
    case 't017_08': // Straight bangs across the forehead.
      for (var i = -4; i <= 4; i++) {
        _ellipsoid(
          b,
          id,
          i * .099,
          .37,
          1.91,
          .087,
          .115,
          .18,
          hair,
          sides: 12,
          bands: 6,
        );
      }
      break;
    case 't017_09': // Long straight locks with uninterrupted vertical lengths.
      _ellipsoid(b, id, 0, -.30, 1.19, .53, .22, .85, hair);
      for (final side in [-1.0, 1.0]) {
        for (var i = 0; i < 3; i++) {
          _ellipsoid(
            b,
            id,
            side * (.42 + i * .066),
            .02 - i * .06,
            1.19,
            .105,
            .20,
            .85,
            hair,
            sides: 12,
            bands: 8,
          );
        }
      }
      break;
    case 't017_010': // Flowing waves: connected, alternating S-shaped lobes.
      for (final side in [-1.0, 1.0]) {
        for (var j = 0; j < 6; j++) {
          _ellipsoid(
            b,
            id,
            side * (.49 + .075 * math.sin(j * math.pi / 2)),
            -.055,
            1.85 - j * .22,
            .18,
            .25,
            .24,
            hair,
            sides: 12,
            bands: 6,
          );
        }
      }
      _ellipsoid(b, id, 0, -.31, 1.31, .52, .21, .62, hair);
      break;
    case 't017_011': // Clustered tight ringlets with a clear textured silhouette.
      for (var j = 0; j < 4; j++) {
        final latitude = j * .39;
        for (var i = 0; i < 12; i++) {
          final a = i * math.pi / 6;
          if (j == 3 && math.sin(a) > .15) continue;
          final radius = .48 * math.sin(latitude + .43);
          _ellipsoid(
            b,
            id,
            radius * math.cos(a),
            radius * math.sin(a),
            2.16 - .20 * j,
            .15,
            .15,
            .15,
            hair,
            sides: 10,
            bands: 6,
          );
        }
      }
      break;
    default:
      // A single swept lock is shared for the five color comparison models;
      // those concepts intentionally vary hue and not the style.
      _ellipsoid(
        b,
        id,
        -.13,
        .13,
        2.12,
        .39,
        .33,
        short ? .10 : .16,
        hair,
        sides: 16,
        bands: 8,
      );
      break;
  }
}

// Articulated demonstrations use separate moving geometry, not rotation of
// the entire portrait. All are illustrative study content, not quiz assets.
void _hairAction(MeshBuilder b, String id, double t) {
  _portrait(b, id, bare: true);
  final dye = Color.lerp(_brown, const Color(0xffab492b), t)!;
  _scalp(b, id, id == 't017_0D' ? dye : _brown, fullness: 1.06);
  switch (id) {
    case 't017_0A':
      // A side lock is shortened as the two scissor halves close at the pivot.
      final cut = ((t - .35) / .30).clamp(0.0, 1.0).toDouble();
      _ellipsoid(
        b,
        id,
        .49,
        .09,
        1.37 + .23 * cut,
        .15,
        .20,
        .60 - .23 * cut,
        _brown,
        sides: 12,
        bands: 8,
      );
      _ellipsoid(
        b,
        id,
        -.49,
        .09,
        1.37,
        .15,
        .20,
        .60,
        _brown,
        sides: 12,
        bands: 8,
      );
      final opening = .40 - .33 * math.sin(t * math.pi);
      for (final side in [-1.0, 1.0]) {
        final half = MeshBuilder();
        _ring(half, id, -.48, 0, .27, .16, 0, .075, _teal);
        _plate(
          half,
          id,
          [
            const V3(-.27, -.055, 0),
            const V3(.58, 0, 0),
            const V3(-.27, .055, 0),
          ],
          .065,
          .045,
          _steel,
        );
        final a = side * opening;
        for (final face in half.faces) {
          b.face(
            face.vertices
                .map(
                  (v) => V3(
                    .99 - v.x * math.cos(a) + v.y * math.sin(a),
                    .33 + v.z,
                    1.02 + v.x * math.sin(a) + v.y * math.cos(a),
                  ),
                )
                .toList(),
            face.color,
            id: id,
          );
        }
      }
      _ellipsoid(
        b,
        id,
        .99,
        .43,
        1.02,
        .065,
        .04,
        .065,
        _steel,
        sides: 12,
        bands: 6,
      );
      if (cut > .05) {
        _ellipsoid(
          b,
          id,
          .61 + .09 * cut,
          .22,
          .82 - .48 * cut,
          .095,
          .10,
          .18,
          _brown,
          sides: 12,
          bands: 6,
        );
      }
      break;
    case 't017_0B':
      // Small permanent-wave rods with a tightening helix of hair.
      for (final side in [-1.0, 1.0]) {
        for (var j = 0; j < 2; j++) {
          final x = side * .49, y = .05 - j * .24, z = 1.66 - j * .30;
          _ring(b, id, x, y, .085, .085, z - .14, .28, _pink);
          for (var k = 0; k < 20; k++) {
            final a = k * math.pi / 4 + t * math.pi * 2;
            final radius = .115 + .055 * (1 - t);
            _ellipsoid(
              b,
              id,
              x + radius * math.cos(a),
              y + radius * math.sin(a),
              z - .15 + k * .016,
              .047,
              .047,
              .038,
              _brown,
              sides: 8,
              bands: 4,
            );
          }
        }
      }
      b.vessel(.87, .54, .08, .17, .27, _teal, _steel, id: id, sides: 16);
      b.cylinder(
        .87,
        .54,
        .36,
        .075,
        .12,
        _steel,
        id: id,
        sides: 12,
        topRadius: .035,
      );
      break;
    case 't017_0C':
      // Broad setting rollers move into place in sequence along the crown.
      for (var i = 0; i < 3; i++) {
        final p = (t * 3 - i).clamp(0.0, 1.0).toDouble();
        final x = (i - 1) * .29,
            y = .08 + .44 * (1 - p),
            z = 2.12 + .30 * (1 - p);
        _ring(b, id, x, y, .125, .125, z - .09, .22, _gold);
        for (var j = 0; j < 12; j++) {
          final a = j * math.pi / 6;
          b.cylinder(
            x + .135 * math.cos(a),
            y + .135 * math.sin(a),
            z - .075,
            .017,
            .19,
            _pink,
            id: id,
            sides: 6,
          );
        }
        _ellipsoid(
          b,
          id,
          x,
          y - .08,
          z,
          .14,
          .085,
          .14,
          _brown,
          sides: 12,
          bands: 6,
        );
        b.box(x - .15, y - .025, z + .14, .30, .05, .04, _steel, id: id);
      }
      break;
    case 't017_0D':
      // An applicator sweeps across the crown as the hair changes hue.
      b.vessel(.84, .55, .04, .27, .19, _teal, _steel, id: id, sides: 20);
      b.cylinder(.84, .55, .12, .205, .028, dye, id: id, sides: 20);
      final x = -.31 + .62 * t, z = 2.11 + .12 * math.sin(t * math.pi);
      _ellipsoid(
        b,
        id,
        x,
        .51,
        z + .32,
        .065,
        .045,
        .32,
        _dark,
        sides: 12,
        bands: 8,
      );
      b.box(x - .14, .47, z - .06, .28, .09, .15, _steel, id: id);
      for (var i = 0; i < 8; i++) {
        b.box(x - .13 + i * .034, .45, z - .19, .026, .11, .14, dye, id: id);
      }
      break;
  }
}
