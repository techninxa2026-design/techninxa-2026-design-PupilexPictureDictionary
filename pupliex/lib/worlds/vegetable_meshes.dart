import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'mesh_world.dart';

/// Complete 29-entry vegetable registry. Authored surfaces use stable IDs.
const vegetableMeshIds = <String>{
  't038_01',
  't038_02',
  't038_03',
  't038_04',
  't038_05',
  't038_06',
  't038_07',
  't038_08',
  't038_09',
  't038_010',
  't038_011',
  't038_012',
  't038_013',
  't038_014',
  't038_015',
  't038_016',
  't038_017',
  't038_018',
  't038_019',
  't038_020',
  't038_021',
  't038_022',
  't038_023',
  't038_024',
  't038_025',
  't038_026',
  't038_027',
  't038_028',
  't038_029',
};

List<MeshFace> vegetableMeshFaces(String id) => vegetableMeshIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_build(id).faces),
      )
    : const [];
const _green = Color(0xff4b8247),
    _light = Color(0xff91b862),
    _dark = Color(0xff2e6742),
    _pale = Color(0xffdbe3ad),
    _white = Color(0xfff0e8d2),
    _orange = Color(0xffed8a3f),
    _red = Color(0xffcc4841),
    _purple = Color(0xff713f70),
    _brown = Color(0xff98734f);

void _profile(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double rx,
  double ry,
  List<({double h, double r})> profile,
  Color color, {
  int sides = 16,
  Color Function(int, int)? tint,
}) {
  final rings = [
    for (final p in profile)
      [
        for (var i = 0; i < sides; i++)
          V3(
            x + rx * p.r * math.cos(i * math.pi * 2 / sides),
            y + ry * p.r * math.sin(i * math.pi * 2 / sides),
            z + p.h,
          ),
      ],
  ];
  b.face(rings.first.reversed.toList(), color, id: id);
  b.face(rings.last, color, id: id);
  for (var k = 0; k < rings.length - 1; k++)
    for (var i = 0; i < sides; i++) {
      final j = (i + 1) % sides;
      b.face(
        [rings[k][i], rings[k][j], rings[k + 1][j], rings[k + 1][i]],
        tint?.call(k, i) ?? color,
        id: id,
      );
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
  double rz,
  Color color, {
  int sides = 14,
  int rows = 8,
  Color Function(int, int)? tint,
}) {
  _profile(
    b,
    id,
    x,
    y,
    z,
    rx,
    ry,
    [
      for (var i = 0; i <= rows; i++)
        (
          h: rz * (1 - math.cos(i * math.pi / rows)),
          r: math.max(.012, math.sin(i * math.pi / rows)),
        ),
    ],
    color,
    sides: sides,
    tint: tint,
  );
}

/// Curved, ribbed leaf: a strip of independently oriented surface quads.
void _leaf(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double angle,
  double length,
  double width,
  Color color, {
  double rise = .65,
  bool fold = false,
}) {
  const count = 7;
  final rows = <List<V3>>[];
  for (var i = 0; i <= count; i++) {
    final t = i / count, w = width * math.sin(math.pi * t);
    final d = t * length, h = z + rise * math.sin(t * math.pi * .60);
    final cx = x + d * math.cos(angle), cy = y + d * math.sin(angle);
    final edge = fold ? .10 * math.sin(t * math.pi) : -.035;
    rows.add([
      V3(cx - w * math.sin(angle), cy + w * math.cos(angle), h + edge),
      V3(cx, cy, h + .04 * math.sin(t * math.pi)),
      V3(cx + w * math.sin(angle), cy - w * math.cos(angle), h + edge),
    ]);
  }
  for (var i = 0; i < count; i++)
    for (var j = 0; j < 2; j++) {
      final q = [
        rows[i][j],
        rows[i][j + 1],
        rows[i + 1][j + 1],
        rows[i + 1][j],
      ];
      b.face(q, color, id: id);
      b.face(q.reversed.toList(), color, id: id);
    }
}

void _greens(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  int n = 6,
  double scale = 1,
}) {
  for (var i = 0; i < n; i++) {
    _leaf(
      b,
      id,
      x,
      y,
      z,
      i * math.pi * 2 / n,
      .48 * scale,
      .12 * scale,
      i.isEven ? _green : _light,
      rise: .69 * scale,
      fold: true,
    );
  }
}

void _root(
  MeshBuilder b,
  String id,
  double x,
  double y,
  Color color, {
  bool long = false,
  bool whiteTip = false,
}) {
  if (long) {
    _profile(
      b,
      id,
      x,
      y,
      0,
      .29,
      .29,
      [
        (h: 0, r: .04),
        (h: .20, r: .32),
        (h: .60, r: .71),
        (h: 1.08, r: 1),
        (h: 1.15, r: .68),
      ],
      color,
      tint: (k, i) => Color.lerp(color, _brown, (k + i) % 5 == 0 ? .14 : 0)!,
    );
    _greens(b, id, x, y, 1.11, n: 5, scale: .72);
  } else {
    _oval(
      b,
      id,
      x,
      y,
      .07,
      .38,
      .36,
      .39,
      color,
      tint: (k, i) => whiteTip && k < 3 ? _white : color,
    );
    b.cylinder(x, y, 0, .036, .16, color, id: id, topRadius: .018);
    _greens(b, id, x, y, .81, n: 5, scale: .7);
  }
}

void _head(MeshBuilder b, String id, {required bool lettuce}) {
  _oval(b, id, 0, 0, .06, .56, .54, .48, lettuce ? _light : _pale);
  for (var layer = 0; layer < 3; layer++) {
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4 + layer * .31;
      _leaf(
        b,
        id,
        .15 * math.cos(angle),
        .15 * math.sin(angle),
        .12 + layer * .20,
        angle,
        .66 - layer * .13,
        .29 - layer * .045,
        lettuce
            ? Color.lerp(_dark, _light, layer * .42)!
            : Color.lerp(_green, _pale, layer * .37)!,
        rise: .56 - layer * .04,
        fold: lettuce,
      );
    }
  }
}

void _florets(MeshBuilder b, String id, {bool cauliflower = false}) {
  final col = cauliflower ? _white : _dark;
  b.cylinder(0, 0, 0, .23, .72, _pale, id: id, topRadius: .32);
  for (var j = 0; j < 3; j++) {
    final n = j == 2 ? 1 : 7;
    for (var i = 0; i < n; i++) {
      final a = i * math.pi * 2 / n + j * .3, r = j == 2 ? 0.0 : .43 - j * .11;
      final x = r * math.cos(a), y = r * math.sin(a), z = .61 + j * .17;
      _oval(b, id, x, y, z, .30, .28, .25, col, sides: 12, rows: 6);
      for (var k = 0; k < 3; k++) {
        _oval(
          b,
          id,
          x + .14 * math.cos(k * 2.1),
          y + .14 * math.sin(k * 2.1),
          z + .23,
          .13,
          .13,
          .12,
          Color.lerp(col, _light, cauliflower ? 0 : .25)!,
          sides: 8,
          rows: 5,
        );
      }
    }
  }
  if (cauliflower)
    for (var i = 0; i < 6; i++) {
      _leaf(b, id, 0, 0, .12, i * math.pi / 3, .63, .22, _green, rise: .65);
    }
}

void _pod(MeshBuilder b, String id, double y, {bool peas = false}) {
  final col = peas ? _light : _green;
  for (var i = 0; i < 7; i++) {
    final x = -.78 + i * .26, z = .12 + .18 * math.sin(i * math.pi / 6);
    _oval(b, id, x, y, z, .20, .17, .11, col, sides: 12, rows: 6);
    if (peas) {
      _oval(b, id, x, y, z + .15, .12, .12, .12, _green, sides: 10, rows: 6);
    }
  }
}

MeshBuilder _build(String id) {
  final b = MeshBuilder();
  switch (id) {
    case 't038_01':
      _head(b, id, lettuce: true);
      break;
    case 't038_02':
      _head(b, id, lettuce: false);
      break;
    case 't038_03':
      for (final x in [-.48, .28]) {
        _root(b, id, x, 0, _orange, long: true);
      }
      break;
    case 't038_04':
    case 't038_012':
      final zucchini = id == 't038_04', color = zucchini ? _dark : _green;
      for (final x in [-.38, .38]) {
        _profile(
          b,
          id,
          x,
          0,
          0,
          zucchini ? .32 : .26,
          .27,
          [
            (h: 0, r: .12),
            (h: .16, r: .80),
            (h: .48, r: 1),
            (h: 1.26, r: .97),
            (h: 1.50, r: .63),
            (h: 1.58, r: .12),
          ],
          color,
          tint: (k, i) => Color.lerp(color, _light, (i % 4 == 0 ? .28 : .05))!,
        );
        b.cylinder(x, 0, 1.58, .095, .15, _dark, id: id);
      }
      break;
    case 't038_05':
      _root(b, id, -.42, 0, _red, whiteTip: true);
      _root(b, id, .42, 0, _red, whiteTip: true);
      break;
    case 't038_06':
      _root(b, id, -.42, 0, const Color(0xff963c5b));
      _root(b, id, .42, 0, const Color(0xff963c5b));
      break;
    case 't038_07':
      for (var i = 0; i < 2; i++) {
        final x = i * .94 - .47, col = i == 0 ? _green : _red;
        _profile(
          b,
          id,
          x,
          0,
          0,
          .42,
          .39,
          [
            (h: 0, r: .28),
            (h: .14, r: .84),
            (h: .54, r: 1),
            (h: .91, r: .89),
            (h: 1.00, r: .38),
          ],
          col,
          sides: 24,
          tint: (k, j) => Color.lerp(col, _orange, j % 6 == 0 ? .12 : 0)!,
        );
        for (var j = 0; j < 3; j++) {
          _oval(
            b,
            id,
            x + .19 * math.cos(j * 2.1),
            .18 * math.sin(j * 2.1),
            .09,
            .24,
            .23,
            .41,
            col,
            sides: 12,
            rows: 7,
          );
        }
        b.cylinder(x, 0, .99, .085, .23, _dark, id: id, topRadius: .055);
      }
      break;
    case 't038_08':
      for (var i = 0; i < 3; i++) {
        final x = (i - 1) * .40;
        _profile(b, id, x, 0, 0, .18, .16, [
          (h: 0, r: .03),
          (h: .22, r: .27),
          (h: .65, r: .80),
          (h: 1.05, r: 1),
          (h: 1.15, r: .62),
        ], i.isEven ? _red : _green);
        b.cylinder(x, 0, 1.15, .05, .21, _dark, id: id);
      }
      break;
    case 't038_09':
      for (var i = 0; i < 5; i++) {
        final x = (i - 2) * .19;
        b.box(x - .08, -.08, .04, .16, .18, 1.12 + i * .10, _pale, id: id);
        b.box(x - .075, -.085, .16, .15, .04, 1.02 + i * .10, _light, id: id);
        _greens(b, id, x, 0, 1.14 + i * .10, n: 3, scale: .60);
      }
      break;
    case 't038_010':
      for (var i = 0; i < 9; i++) {
        final a = i * 2.4, x = .21 * math.cos(a), y = .21 * math.sin(a);
        b.cylinder(x, y, 0, .025, .80 + i % 3 * .10, _green, id: id, sides: 8);
        for (var j = 0; j < 5; j++) {
          _leaf(
            b,
            id,
            x,
            y,
            .65 + i % 3 * .10,
            a + j * 1.25,
            .26,
            .095,
            _dark,
            rise: .32,
          );
        }
      }
      break;
    case 't038_011':
      for (var i = 0; i < 9; i++) {
        _leaf(
          b,
          id,
          0,
          0,
          .06,
          i * 2.4,
          .82 - (i % 3) * .12,
          .23,
          _green,
          rise: .55 + (i % 2) * .13,
          fold: true,
        );
      }
      break;
    case 't038_013':
      _profile(b, id, 0, 0, 0, .60, .55, [
        (h: 0, r: .25),
        (h: .14, r: .82),
        (h: .45, r: 1),
        (h: .76, r: .79),
        (h: 1.12, r: .53),
        (h: 1.28, r: .36),
        (h: 1.34, r: .12),
      ], const Color(0xffdca65d));
      b.cylinder(0, 0, 1.34, .08, .15, _brown, id: id);
      break;
    case 't038_014':
      _root(b, id, 0, 0, const Color(0xffb58bc0), whiteTip: true);
      break;
    case 't038_015':
      _florets(b, id);
      break;
    case 't038_016':
      _florets(b, id, cauliflower: true);
      break;
    case 't038_017':
      for (var i = 0; i < 4; i++) {
        final x = (i - 1.5) * .27;
        _oval(b, id, x, 0, 0, .13, .12, .21, _white);
        b.cylinder(
          x,
          0,
          .34,
          .075,
          1.21 + i * .09,
          _light,
          id: id,
          topRadius: .04,
        );
        _leaf(b, id, x, 0, 1.15, i * 1.1, .26, .045, _dark, rise: .46);
      }
      break;
    case 't038_018':
      _profile(b, id, 0, 0, 0, .53, .48, [
        (h: 0, r: .17),
        (h: .15, r: .82),
        (h: .49, r: 1),
        (h: .84, r: .76),
        (h: 1.23, r: .43),
        (h: 1.36, r: .20),
      ], _purple);
      for (var i = 0; i < 5; i++) {
        _leaf(b, id, 0, 0, 1.20, i * 1.26, .32, .075, _green, rise: .12);
      }
      b.cylinder(0, 0, 1.32, .09, .24, _dark, id: id);
      break;
    case 't038_019':
      _pod(b, id, -.25, peas: true);
      _pod(b, id, .27, peas: true);
      break;
    case 't038_020':
      _oval(b, id, 0, 0, .10, .45, .44, .50, _light);
      for (var ring = 0; ring < 4; ring++) {
        final n = 9 - ring;
        for (var i = 0; i < n; i++) {
          final a = i * 2 * math.pi / n + ring * .23;
          _leaf(
            b,
            id,
            .16 * math.cos(a),
            .16 * math.sin(a),
            .16 + ring * .19,
            a,
            .44 - ring * .055,
            .15 - ring * .02,
            Color.lerp(_dark, _light, ring * .23)!,
            rise: .55 - ring * .05,
            fold: true,
          );
        }
      }
      break;
    case 't038_021':
      for (var i = 0; i < 3; i++) {
        _oval(
          b,
          id,
          (i - 1) * .66,
          i % 2 * .33,
          0,
          .43,
          .34,
          .30,
          const Color(0xffb4996d),
          tint: (k, j) =>
              (k * 7 + j * 3) % 17 == 0 ? _brown : const Color(0xffb4996d),
        );
      }
      break;
    case 't038_022':
      for (final x in [-.37, .37]) {
        _profile(
          b,
          id,
          x,
          0,
          0,
          .34,
          .31,
          [
            (h: 0, r: .06),
            (h: .22, r: .68),
            (h: .65, r: 1),
            (h: 1.05, r: .66),
            (h: 1.23, r: .08),
          ],
          const Color(0xffaf6e54),
          tint: (k, i) => i % 6 == 0 ? _brown : const Color(0xffaf6e54),
        );
      }
      break;
    case 't038_023':
      for (final x in [-.45, .45]) {
        _oval(b, id, x, 0, 0, .44, .42, .36, _red);
        for (var i = 0; i < 5; i++) {
          _leaf(b, id, x, 0, .68, i * 1.26, .22, .055, _dark, rise: .045);
        }
        b.cylinder(x, 0, .70, .038, .09, _green, id: id);
      }
      break;
    case 't038_024':
      for (var i = 0; i < 5; i++) {
        final x = (i - 2) * .22, y = i % 2 * .17, h = 1.15 + i % 3 * .16;
        b.cylinder(x, y, 0, .09, h, _green, id: id, topRadius: .075);
        _profile(b, id, x, y, h, .105, .105, [
          (h: 0, r: 1),
          (h: .13, r: .86),
          (h: .24, r: .51),
          (h: .32, r: .04),
        ], _dark);
        for (var j = 0; j < 4; j++) {
          _leaf(
            b,
            id,
            x,
            y,
            h + j * .045,
            j * 1.57,
            .095,
            .045,
            _light,
            rise: .09,
          );
        }
      }
      break;
    case 't038_025':
      _pod(b, id, -.28);
      _pod(b, id, .07);
      _pod(b, id, .42);
      break;
    case 't038_026':
      for (var i = 0; i < 3; i++) {
        final x = (i - 1) * .62, y = i % 2 * .22;
        b.cylinder(x, y, 0, .14, .44, _white, id: id, topRadius: .10);
        _profile(b, id, x, y, .39, .39, .37, [
          (h: 0, r: .76),
          (h: .06, r: 1),
          (h: .20, r: .87),
          (h: .31, r: .48),
          (h: .34, r: .03),
        ], _brown);
        for (var j = 0; j < 12; j++) {
          b.face(
            [
              V3(x, y, .40),
              V3(
                x + .30 * math.cos(j * .524),
                y + .30 * math.sin(j * .524),
                .40,
              ),
              V3(
                x + .30 * math.cos((j + 1) * .524),
                y + .30 * math.sin((j + 1) * .524),
                .42,
              ),
            ],
            _white,
            id: id,
          );
        }
      }
      break;
    case 't038_027':
      b.cylinder(0, 0, .11, .25, 1.24, _orange, id: id, topRadius: .17);
      for (var row = 0; row < 10; row++)
        for (var j = 0; j < 10; j++) {
          final a = j * math.pi / 5 + row * .12, r = .26 - row * .006;
          _oval(
            b,
            id,
            r * math.cos(a),
            r * math.sin(a),
            .16 + row * .12,
            .075,
            .075,
            .07,
            const Color(0xffebc44c),
            sides: 8,
            rows: 5,
          );
        }
      for (var i = 0; i < 4; i++) {
        _leaf(
          b,
          id,
          0,
          0,
          .04,
          i * math.pi / 2,
          .42,
          .16,
          _green,
          rise: .96,
          fold: true,
        );
      }
      break;
    case 't038_028':
      for (final x in [-.45, .45]) {
        _profile(
          b,
          id,
          x,
          0,
          0,
          .43,
          .40,
          [
            (h: 0, r: .16),
            (h: .12, r: .76),
            (h: .38, r: 1),
            (h: .66, r: .81),
            (h: .90, r: .27),
            (h: .98, r: .06),
          ],
          const Color(0xffc9a16b),
          tint: (k, j) => j % 5 == 0 ? _brown : const Color(0xffc9a16b),
        );
        b.cylinder(x, 0, .97, .035, .17, _brown, id: id, topRadius: .015);
      }
      break;
    case 't038_029':
      for (var i = 0; i < 7; i++) {
        final a = i * math.pi * 2 / 7;
        _oval(
          b,
          id,
          .23 * math.cos(a),
          .23 * math.sin(a),
          .03,
          .25,
          .24,
          .36,
          _white,
          sides: 14,
          rows: 8,
        );
      }
      b.cylinder(0, 0, .69, .10, .25, _white, id: id, topRadius: .06);
      break;
  }
  return b;
}
