import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'mesh_world.dart';
import 'food_geometry.dart';

/// Original, simplified educational anatomical models, not clinical references.
const anatomyIds = <String>{
  't056_01',
  't056_02',
  't056_03',
  't056_04',
  't056_05',
  't056_06',
  't056_07',
  't056_08',
  't056_09',
  't056_010',
  't056_011',
  't056_012',
  't056_013',
  't056_014',
  't056_015',
  't056_016',
  't056_017',
  't056_018',
  't056_019',
  't056_020',
  't056_023',
  't056_024',
  't056_025',
  't056_027',
  't056_028',
  't056_029',
  't056_032',
  't056_033',
  't056_034',
  't056_135',
  't056_136',
  't056_137',
  't056_138',
  't056_139',
  't056_140',
  't056_141',
  't056_142',
  't056_143',
  't056_144',
  't056_145',
  't056_146',
  't056_147',
  't056_148',
  't056_149',
  't056_150',
  't056_151',
  't056_152',
  't056_153',
  't056_154',
  't056_155',
  't056_160',
  't056_161',
  't056_164',
};
List<MeshFace> anatomyFaces(String id) => anatomyIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_anatomy(id).faces),
      )
    : const [];
const _body = Color(0xffc8b29f),
    _hair = Color(0xff55473f),
    _mark = Color(0xffdc9f43),
    _cloth = Color(0xff4f7892),
    _bone = Color(0xfff1e8d3),
    _blood = Color(0xffb64f53),
    _vein = Color(0xff608ab0),
    _organ = Color(0xffbf8584),
    _dark = Color(0xff454e59),
    _nerve = Color(0xffe2bc67),
    _gum = Color(0xffce8988),
    _white = Color(0xfff5f5ef);
void _ell(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double rx,
  double ry,
  double rz,
  Color c,
) {
  foodOval(b, id, x, y, z - rz, rx, ry, rz, c);
}

void _rod(MeshBuilder b, String id, V3 a, V3 q, double r, Color c) =>
    foodRod(b, id, a, q, r, c, sides: 12);
Color _on(int target, int part, Color c) => target == part ? _mark : c;
void _region(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double rx,
  double rz,
) {
  // A small raised region patch is placed on the anatomical surface.
  _ell(b, id, x, y, z, rx, .025, rz, _mark);
}

void _head(
  MeshBuilder b,
  String id,
  int n, {
  double x = 0,
  double z = 1.1,
  double s = 1,
}) {
  _ell(b, id, x, 0, z, .42 * s, .35 * s, .53 * s, _on(n, 1, _body));
  _ell(
    b,
    id,
    x,
    -.025 * s,
    z + .38 * s,
    .43 * s,
    .34 * s,
    .20 * s,
    _on(n, 19, _hair),
  );
  for (final q in [-1.0, 1.0]) {
    _ell(
      b,
      id,
      x + q * .40 * s,
      .015,
      z - .03 * s,
      .105 * s,
      .075 * s,
      .17 * s,
      _on(n, 28, _body),
    );
    _ell(
      b,
      id,
      x + q * .16 * s,
      .324 * s,
      z + .10 * s,
      .088 * s,
      .022 * s,
      .062 * s,
      _on(n, 27, _white),
    );
    _ell(
      b,
      id,
      x + q * .16 * s,
      .347 * s,
      z + .10 * s,
      .038 * s,
      .015 * s,
      .041 * s,
      _dark,
    );
    _rod(
      b,
      id,
      V3(x + q * .09 * s, .345 * s, z + .205 * s),
      V3(x + q * .23 * s, .333 * s, z + .22 * s),
      .018 * s,
      _on(n, 32, _hair),
    );
    if (n == 33) {
      _ell(
        b,
        id,
        x + q * .16 * s,
        .349 * s,
        z + .133 * s,
        .091 * s,
        .021 * s,
        .028 * s,
        _mark,
      );
    }
    if (n == 34)
      for (var i = 0; i < 6; i++) {
        final xx = x + (q * .16 - .07 + i * .028) * s;
        _rod(
          b,
          id,
          V3(xx, .35 * s, z + .148 * s),
          V3(xx + q * .014 * s, .365 * s, z + .19 * s),
          .009 * s,
          _mark,
        );
      }
    if (n == 29) {
      _region(
        b,
        id,
        x + q * .235 * s,
        .295 * s,
        z - .12 * s,
        .106 * s,
        .085 * s,
      );
    }
  }
  _ell(b, id, x, .36 * s, z - .025 * s, .073 * s, .09 * s, .11 * s, _body);
  _rod(
    b,
    id,
    V3(x - .105 * s, .30 * s, z - .22 * s),
    V3(x + .105 * s, .30 * s, z - .22 * s),
    .018 * s,
    _gum,
  );
  if (n == 20) _region(b, id, x, .32 * s, z + .30 * s, .235 * s, .102 * s);
  if (n == 23)
    for (final q in [-1.0, 1.0]) {
      _rod(
        b,
        id,
        V3(x + q * .31 * s, .19 * s, z - .26 * s),
        V3(x + q * .10 * s, .22 * s, z - .44 * s),
        .040 * s,
        _mark,
      );
    }
}

void _hand(
  MeshBuilder b,
  String id,
  int n, {
  double x = 0,
  double z = .5,
  double s = 1,
}) {
  _ell(b, id, x, 0, z, .29 * s, .12 * s, .33 * s, _on(n, 8, _body));
  _rod(
    b,
    id,
    V3(x, 0, z - .29 * s),
    V3(x, 0, z - .53 * s),
    .18 * s,
    _on(n, 160, _body),
  );
  for (var i = 0; i < 4; i++) {
    final xx = x + (-.20 + i * .13) * s, h = (.49 - (i - 1.5).abs() * .085) * s;
    final c = _on(n, 141, _on(n, 8, _body));
    _rod(
      b,
      id,
      V3(xx, 0, z + .23 * s),
      V3(xx, 0, z + .23 * s + h),
      .064 * s,
      c,
    );
    _ell(b, id, xx, 0, z + .23 * s + h, .064 * s, .06 * s, .064 * s, c);
  }
  final c = _on(n, 140, _on(n, 8, _body));
  _rod(
    b,
    id,
    V3(x - .23 * s, 0, z),
    V3(x - .43 * s, 0, z + .27 * s),
    .079 * s,
    c,
  );
  _ell(b, id, x - .43 * s, 0, z + .27 * s, .079 * s, .075 * s, .08 * s, c);
}

void _foot(
  MeshBuilder b,
  String id,
  int n, {
  double x = 0,
  double z = .11,
  double s = 1,
}) {
  _ell(
    b,
    id,
    x,
    .18 * s,
    z + .10 * s,
    .22 * s,
    .36 * s,
    .14 * s,
    _on(n, 7, _body),
  );
  _rod(
    b,
    id,
    V3(x, -.07 * s, z + .15 * s),
    V3(x, -.07 * s, z + .48 * s),
    .14 * s,
    _on(n, 161, _body),
  );
  for (var i = 0; i < 5; i++) {
    final xx = x + (-.15 + i * .074) * s,
        yy = (.46 - .035 * i) * s,
        r = (.078 - .008 * i) * s;
    _ell(b, id, xx, yy, z + .06 * s, r, r * 1.3, r, _on(n, 7, _body));
    _ell(
      b,
      id,
      xx,
      yy,
      z + .06 * s + r,
      .041 * s,
      .055 * s,
      .012 * s,
      n == 164 ? _mark : _bone,
    );
  }
}

void _figure(MeshBuilder b, String id, int n) {
  // An intentionally neutral, non-explicit mannequin. Region markers supplement clothing.
  _head(b, id, n, z: 2.55, s: .57);
  _rod(
    b,
    id,
    const V3(0, 0, 2.08),
    const V3(0, 0, 2.30),
    .12,
    _on(n, 2, _body),
  );
  _ell(b, id, 0, 0, 1.79, .37, .22, .43, _cloth);
  _ell(b, id, 0, 0, 1.29, .31, .22, .22, _cloth);
  for (final q in [-1.0, 1.0]) {
    final shoulder = V3(q * .35, 0, 2.03),
        elbow = V3(q * .62, 0, 1.60),
        wrist = V3(q * .78, 0, 1.18);
    _ell(b, id, shoulder.x, 0, shoulder.z, .15, .15, .15, _on(n, 10, _cloth));
    _rod(b, id, shoulder, elbow, .12, _on(n, 9, _body));
    _ell(
      b,
      id,
      elbow.x,
      0,
      elbow.z,
      .115,
      .11,
      .115,
      _on(n, 15, _on(n, 9, _body)),
    );
    _rod(b, id, elbow, wrist, .095, _on(n, 9, _body));
    _ell(b, id, wrist.x, 0, wrist.z - .08, .10, .07, .13, _on(n, 8, _body));
    final hip = V3(q * .16, 0, 1.25),
        knee = V3(q * .21, 0, .70),
        ankle = V3(q * .23, 0, .17);
    _rod(b, id, hip, knee, .15, _on(n, 6, _on(n, 16, _cloth)));
    _ell(
      b,
      id,
      knee.x,
      0,
      knee.z,
      .13,
      .13,
      .12,
      _on(n, 6, _on(n, 17, _cloth)),
    );
    _rod(b, id, knee, ankle, .10, _on(n, 6, _on(n, 18, _cloth)));
    _ell(b, id, ankle.x, .10, .10, .13, .23, .10, _on(n, 6, _cloth));
  }
  if (n == 3) _region(b, id, 0, .222, 1.60, .245, .16);
  if (n == 4) _region(b, id, 0, .222, 1.45, .25, .054);
  if (n == 5)
    for (final q in [-1.0, 1.0]) {
      _ell(b, id, q * .29, 0, 1.30, .07, .14, .13, _mark);
    }
  if (n == 11) _ell(b, id, 0, -.222, 1.80, .25, .027, .26, _mark);
  if (n == 12) _ell(b, id, 0, -.22, 1.26, .26, .025, .13, _mark);
  if (n == 13) _region(b, id, 0, .222, 1.95, .25, .135);
  if (n == 14) _region(b, id, .16, .222, 1.94, .125, .09);
}

void _mouth(MeshBuilder b, String id, int n) {
  for (final row in [-1.0, 1.0]) {
    for (var i = 0; i < 12; i++) {
      final a = .15 + i * math.pi * .89 / 11,
          x = .57 * math.cos(a),
          y = .42 * math.sin(a),
          z = .57 + row * .27;
      _ell(b, id, x, y, z + row * .12, .16, .13, .12, n == 24 ? _mark : _gum);
      _ell(b, id, x, y, z, .087, .09, .125, n == 25 ? _mark : _bone);
    }
  }
}

void _tube(MeshBuilder b, String id, List<V3> p, double r, Color c) {
  for (var i = 0; i < p.length - 1; i++) {
    _rod(b, id, p[i], p[i + 1], r, c);
  }
}

void _brain(MeshBuilder b, String id) {
  for (final s in [-1.0, 1.0]) {
    _ell(b, id, s * .28, 0, .68, .33, .47, .46, _organ);
    for (var j = 0; j < 4; j++)
      for (var i = 0; i < 8; i++) {
        final a = i * math.pi / 4 + j * .23;
        _ell(
          b,
          id,
          s * .28 + .24 * math.cos(a),
          .35 * math.sin(a),
          .38 + j * .18,
          .115,
          .115,
          .095,
          Color.lerp(_organ, _gum, .25)!,
        );
      }
  }
  _rod(b, id, const V3(0, -.20, .29), const V3(0, -.22, .08), .13, _organ);
}

void _lungs(MeshBuilder b, String id) {
  for (final s in [-1.0, 1.0]) {
    _ell(b, id, s * .35, 0, .63, .30, .31, .54, _organ);
    _rod(b, id, V3(s * .10, .04, .95), V3(s * .32, .14, .62), .055, _bone);
    for (var i = 0; i < 3; i++) {
      _rod(
        b,
        id,
        V3(s * .32, .14, .62 + i * .08),
        V3(s * .48, .19, .44 + i * .19),
        .027,
        _bone,
      );
    }
  }
  _rod(b, id, const V3(0, .04, 1.35), const V3(0, .04, .94), .085, _bone);
  for (var i = 0; i < 6; i++) {
    _rod(
      b,
      id,
      V3(-.09, .13, 1.00 + i * .055),
      V3(.09, .13, 1.00 + i * .055),
      .013,
      _grayAnatomy,
    );
  }
}

const _grayAnatomy = Color(0xff88949d);
void _skeletonSpine(
  MeshBuilder b,
  String id, {
  double x = 0,
  double z = .10,
  int count = 18,
  double s = 1,
}) {
  for (var i = 0; i < count; i++) {
    final h = z + i * .09 * s, y = .065 * math.sin(i * .34) * s;
    b.cylinder(x, y, h, .12 * s, .065 * s, _bone, id: id, sides: 20);
    _ell(
      b,
      id,
      x,
      y - .12 * s,
      h + .035 * s,
      .05 * s,
      .07 * s,
      .045 * s,
      _bone,
    );
    if (i < count - 1) {
      b.cylinder(
        x,
        y,
        h + .065 * s,
        .10 * s,
        .025 * s,
        _grayAnatomy,
        id: id,
        sides: 20,
      );
    }
  }
}

MeshBuilder _anatomy(String id) {
  final b = MeshBuilder(), n = int.parse(id.split('_').last);
  if (n <= 20) {
    if (n == 7) {
      _foot(b, id, n, s: 1.7);
    } else if (n == 8)
      _hand(b, id, n, z: .70, s: 1.2);
    else if (n == 1 || n == 19 || n == 20)
      _head(b, id, n);
    else
      _figure(b, id, n);
    return b;
  }
  if (n == 23 ||
      n == 27 ||
      n == 28 ||
      n == 29 ||
      n == 32 ||
      n == 33 ||
      n == 34) {
    _head(b, id, n);
    return b;
  }
  if (n == 24 || n == 25) {
    _mouth(b, id, n);
    return b;
  }
  switch (n) {
    case 135:
      _brain(b, id);
      break;
    case 136:
      _head(b, id, 0, z: 1.65, s: .68);
      _rod(b, id, const V3(0, 0, .38), const V3(0, 0, 1.32), .23, _body);
      _rod(b, id, const V3(0, .23, .39), const V3(0, .23, 1.27), .079, _mark);
      _ell(b, id, 0, .25, 1.01, .12, .05, .10, _mark);
      break;
    case 137:
      _lungs(b, id);
      break;
    case 138:
      _ell(b, id, -.16, 0, .62, .35, .30, .45, _blood);
      _ell(b, id, .20, 0, .79, .30, .28, .31, _blood);
      _ell(b, id, -.05, 0, .36, .27, .25, .35, _blood);
      _tube(
        b,
        id,
        const [
          V3(-.08, 0, .91),
          V3(-.08, 0, 1.28),
          V3(.13, 0, 1.38),
          V3(.35, 0, 1.27),
        ],
        .10,
        _blood,
      );
      _rod(
        b,
        id,
        const V3(.23, -.10, .88),
        const V3(.39, -.10, 1.23),
        .085,
        _vein,
      );
      _tube(
        b,
        id,
        const [V3(0, .28, 1.00), V3(-.06, .31, .70), V3(-.22, .26, .44)],
        .025,
        _bone,
      );
      break;
    case 139:
      _ell(b, id, -.30, 0, .52, .54, .39, .38, const Color(0xff98645d));
      _ell(b, id, .40, 0, .65, .43, .31, .23, const Color(0xff98645d));
      _ell(b, id, -.09, .20, .25, .13, .13, .18, const Color(0xff699469));
      break;
    case 140:
    case 141:
    case 160:
      _hand(b, id, n, z: .75, s: 1.2);
      break;
    case 142:
      final outer = [
        for (var i = 0; i <= 10; i++) V3(-.62 + .124 * i, 0, 1.50),
        const V3(.67, 0, 1.35),
        const V3(.67, 0, .35),
        const V3(.43, 0, .17),
        const V3(.15, 0, .17),
        const V3(0, 0, .04),
      ];
      _tube(b, id, outer, .115, _organ);
      _rod(
        b,
        id,
        const V3(-.62, 0, 1.50),
        const V3(-.62, 0, .30),
        .115,
        _organ,
      );
      for (var j = 0; j < 5; j++) {
        _tube(
          b,
          id,
          [
            for (var i = 0; i <= 12; i++)
              V3(
                -.39 + i * .065,
                .12,
                .39 + j * .20 + .06 * math.sin(i * math.pi / 3),
              ),
          ],
          .06,
          _gum,
        );
      }
      break;
    case 143:
    case 144:
      final c = n == 143 ? _blood : _vein;
      b.vessel(
        0,
        0,
        .10,
        .39,
        .95,
        c,
        _dark,
        id: id,
        wall: n == 143 ? .12 : .055,
        sides: 40,
      );
      for (var i = 0; i < 8; i++) {
        final a = i * math.pi / 4;
        _ell(
          b,
          id,
          .14 * math.cos(a),
          .14 * math.sin(a),
          .28 + (i % 3) * .22,
          .07,
          .055,
          .035,
          _blood,
        );
      }
      if (n == 144)
        for (final q in [-1.0, 1.0]) {
          b.face(
            [
              V3(q * .31, 0, .58),
              const V3(0, .10, .74),
              const V3(0, -.10, .74),
            ],
            _bone,
            id: id,
          );
        }
      break;
    case 145:
      for (final q in [-1.0, 1.0]) {
        _ell(b, id, q * .44, 0, .68, .30, .25, .47, _blood);
        _ell(b, id, q * .25, .015, .73, .12, .14, .17, _bone);
        _tube(
          b,
          id,
          [V3(q * .25, 0, .68), V3(q * .15, 0, .37), V3(q * .11, 0, .08)],
          .038,
          _bone,
        );
      }
      break;
    case 146:
      for (var i = 0; i < 12; i++) {
        _ell(
          b,
          id,
          -.66 + i * .12,
          .06 * math.sin(i * .5),
          .58 + .08 * math.sin(i * .4),
          .13,
          .17,
          .15,
          Color.lerp(_nerve, _organ, .28)!,
        );
      }
      _tube(
        b,
        id,
        const [V3(-.66, .18, .60), V3(0, .20, .63), V3(.65, .18, .54)],
        .022,
        _bone,
      );
      break;
    case 147:
      _ell(b, id, 0, 0, .57, .48, .34, .44, _organ);
      _rod(b, id, const V3(0, 0, .17), const V3(0, 0, .02), .07, _organ);
      for (final q in [-1.0, 1.0]) {
        _tube(
          b,
          id,
          [V3(q * .29, 0, .73), V3(q * .45, 0, .98), V3(q * .50, 0, 1.29)],
          .046,
          _bone,
        );
      }
      break;
    case 148:
      _ell(b, id, 0, 0, .80, .33, .26, .60, _blood);
      _rod(b, id, const V3(0, 0, .12), const V3(0, 0, .29), .10, _bone);
      _rod(b, id, const V3(0, 0, 1.31), const V3(0, 0, 1.54), .10, _bone);
      for (var i = 0; i < 16; i++) {
        final a = i * math.pi / 8;
        _tube(
          b,
          id,
          [
            V3(.12 * math.cos(a), .10 * math.sin(a), .29),
            V3(.33 * math.cos(a), .26 * math.sin(a), .80),
            V3(.12 * math.cos(a), .10 * math.sin(a), 1.31),
          ],
          .012,
          _gum,
        );
      }
      break;
    case 149:
      _rod(b, id, const V3(0, 0, .26), const V3(0, 0, 1.38), .15, _bone);
      for (final z in [.23, 1.42])
        for (final x in [-.15, .15]) {
          {
            _ell(b, id, x, 0, z, .21, .20, .23, _bone);
          }
        }
      break;
    case 150:
      _tube(
        b,
        id,
        const [V3(0, 0, .03), V3(0, 0, .65), V3(0, 0, 1.58)],
        .07,
        _nerve,
      );
      for (final q in [-1.0, 1.0])
        for (var i = 0; i < 4; i++) {
          final z = .34 + i * .32;
          _tube(
            b,
            id,
            [V3(0, 0, z), V3(q * .31, 0, z + .12), V3(q * .61, .03, z + .19)],
            .032,
            _nerve,
          );
        }
      break;
    case 151:
      b.box(-.69, -.42, .04, 1.38, .84, .27, _nerve, id: id);
      b.box(-.69, -.42, .31, 1.38, .84, .34, _gum, id: id);
      b.box(-.69, -.42, .65, 1.38, .84, .10, _body, id: id);
      for (var i = 0; i < 5; i++) {
        final x = -.52 + i * .26;
        _tube(
          b,
          id,
          [V3(x, 0, .45), V3(x + .035, 0, .76), V3(x + .10, 0, 1.01)],
          .019,
          _hair,
        );
      }
      _tube(
        b,
        id,
        const [V3(-.59, .43, .40), V3(0, .43, .49), V3(.59, .43, .40)],
        .025,
        _blood,
      );
      break;
    case 152:
      _ell(b, id, 0, 0, .86, .51, .42, .56, _bone);
      _ell(b, id, 0, .16, .39, .35, .29, .28, _bone);
      for (final q in [-1.0, 1.0]) {
        _ell(b, id, q * .20, .395, .79, .145, .026, .15, _dark);
      }
      _ell(b, id, 0, .44, .61, .073, .035, .10, _dark);
      for (var i = 0; i < 8; i++) {
        b.box(-.28 + i * .07, .37, .30, .055, .08, .11, _white, id: id);
      }
      break;
    case 153:
      _skeletonSpine(b, id, count: 14, s: 1.10);
      for (var j = 0; j < 9; j++)
        for (final q in [-1.0, 1.0]) {
          final z = .35 + j * .105, w = .48 + .11 * math.sin(j * math.pi / 9);
          _tube(
            b,
            id,
            [
              for (var i = 0; i <= 16; i++)
                V3(
                  q * w * math.sin(i * math.pi / 16),
                  .35 * (1 - math.cos(i * math.pi / 16)) - .12,
                  z - .04 * math.sin(i * math.pi / 16),
                ),
            ],
            .030,
            _bone,
          );
        }
      _rod(b, id, const V3(0, .58, .36), const V3(0, .58, 1.21), .065, _bone);
      break;
    case 154:
      _skeletonSpine(b, id, count: 20);
      break;
    case 155:
      for (final q in [-1.0, 1.0]) {
        _ell(b, id, q * .41, 0, .74, .33, .22, .34, _bone);
        for (var i = 0; i < 28; i++) {
          final a = i * math.pi / 14, k = (i + 1) * math.pi / 14;
          _rod(
            b,
            id,
            V3(q * .30 + .23 * math.cos(a), .06, .32 + .25 * math.sin(a)),
            V3(q * .30 + .23 * math.cos(k), .06, .32 + .25 * math.sin(k)),
            .066,
            _bone,
          );
        }
      }
      _ell(b, id, 0, -.17, .65, .20, .12, .28, _bone);
      _rod(
        b,
        id,
        const V3(-.19, .12, .17),
        const V3(.19, .12, .17),
        .08,
        _bone,
      );
      break;
    case 161:
    case 164:
      _foot(b, id, n, s: 1.65);
      break;
  }
  return b;
}

String? anatomyStudyNote(String id) => anatomyIds.contains(id)
    ? 'Simplified anatomy study model. Gold marks the named region where applicable; not a clinical or diagnostic illustration.'
    : null;

/// Original hygiene study objects and contextual animated scenes.
const hygieneIds = <String>{
  't057_01',
  't057_02',
  't057_03',
  't057_04',
  't057_05',
  't057_06',
  't057_07',
  't057_08',
  't057_09',
  't057_010',
  't057_012',
  't057_013',
  't057_015',
  't057_016',
  't057_018',
  't057_019',
  't057_120',
  't057_121',
  't057_122',
  't057_123',
  't057_124',
  't057_125',
  't057_126',
  't057_127',
  't057_128',
  't057_129',
  't057_130',
  't057_131',
  't057_132',
  't057_133',
  't057_134',
  't057_135',
  't057_136',
  't057_137',
  't057_138',
  't057_139',
  't057_140',
  't057_0G',
  't057_1K',
  't057_1L',
};
const hygieneActionIds = <String>{'t057_0G', 't057_1K', 't057_1L'};
bool hasHygieneAction(String id) => hygieneActionIds.contains(id);
List<MeshFace> hygieneFaces(String id) => hygieneIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_hygiene(id, .5).faces),
      )
    : const [];
List<MeshFace> hygieneActionFaces(String id, double phase) =>
    hasHygieneAction(id)
    ? List.unmodifiable(
        _hygiene(
          id,
          phase.isFinite ? phase.clamp(0.0, 1.0).toDouble() : 0.0,
        ).faces,
      )
    : const [];
const _mintH = Color(0xff63a69b),
    _pinkH = Color(0xffd58ca3),
    _blueH = Color(0xff668fbe),
    _purpleH = Color(0xff8f79af),
    _silverH = Color(0xffb5c5cb),
    _goldH = Color(0xffd8b354);
void _hLabel(MeshBuilder b, String id, double r, double z, double h, Color c) {
  b.box(-r * .70, r * .84, z, r * 1.4, .035, h, c, id: id);
  for (var i = 0; i < 3; i++) {
    b.box(
      -r * .53,
      r * .84 + .035,
      z + h * (.22 + i * .21),
      r * 1.06,
      .008,
      .025,
      _dark,
      id: id,
    );
  }
}

void _hBottle(
  MeshBuilder b,
  String id,
  Color c, {
  double r = .33,
  double h = 1.05,
  int cap = 0,
  Color label = _white,
}) {
  b.cylinder(0, 0, .05, r, h * .78, c, id: id, sides: 32, topRadius: r * 1.02);
  b.cylinder(
    0,
    0,
    .05 + h * .78,
    r * 1.02,
    h * .16,
    c,
    id: id,
    sides: 32,
    topRadius: r * .57,
  );
  b.cylinder(0, 0, .05 + h * .94, r * .58, .13, _silverH, id: id, sides: 28);
  if (cap == 1) {
    b.cylinder(0, 0, h + .17, .07, .18, _white, id: id, sides: 20);
    b.box(-.13, -.10, h + .34, .40, .20, .08, _white, id: id);
  } else if (cap == 2) {
    b.cylinder(0, 0, h + .12, r * .62, .15, _dark, id: id, sides: 28);
    b.box(-.045, r * .55, h + .19, .09, .035, .045, _white, id: id);
  } else if (cap == 3) {
    b.cylinder(0, 0, h + .12, r * .74, .35, _dark, id: id, sides: 28);
  } else
    b.cylinder(0, 0, h + .12, r * .62, .13, _white, id: id, sides: 28);
  _hLabel(b, id, r, .22, h * .30, label);
}

void _hTube(
  MeshBuilder b,
  String id,
  Color c, {
  double w = .70,
  double h = 1.20,
  Color label = _white,
}) {
  b.cylinder(0, 0, .05, .17, .18, _white, id: id, sides: 28);
  final p = [
    V3(-w * .29, -.16, .23),
    V3(w * .29, -.16, .23),
    V3(w * .50, -.09, h),
    V3(-w * .50, -.09, h),
  ];
  final q = [
    V3(-w * .29, .16, .23),
    V3(w * .29, .16, .23),
    V3(w * .50, .09, h),
    V3(-w * .50, .09, h),
  ];
  b.face(p.reversed.toList(), c, id: id);
  b.face(q, c, id: id);
  for (var i = 0; i < 4; i++) {
    b.face([p[i], p[(i + 1) % 4], q[(i + 1) % 4], q[i]], c, id: id);
  }
  b.box(-w * .50, -.10, h, w, .20, .055, _silverH, id: id);
  b.box(-w * .28, .165, .40, w * .56, .02, .30, label, id: id);
  for (var i = 0; i < 3; i++) {
    b.box(-w * .22, .186, .45 + i * .065, w * .44, .009, .018, _dark, id: id);
  }
}

void _hComb(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double s = 1,
}) {
  b.box(
    x - .70 * s,
    y - .06 * s,
    z,
    1.40 * s,
    .12 * s,
    .15 * s,
    _purpleH,
    id: id,
  );
  for (var i = 0; i < 19; i++) {
    final xx = x + (-.67 + i * .073) * s;
    _rod(
      b,
      id,
      V3(xx, y, z + .14 * s),
      V3(xx, y, z + .46 * s),
      .019 * s,
      _purpleH,
    );
  }
}

void _hPencil(
  MeshBuilder b,
  String id,
  Color c, {
  bool cap = false,
  double length = 1.50,
}) {
  b.cylinder(0, 0, .04, .078, length, c, id: id, sides: 18);
  b.cylinder(
    0,
    0,
    length + .04,
    .078,
    .16,
    _goldH,
    id: id,
    sides: 18,
    topRadius: .023,
  );
  b.cylinder(
    0,
    0,
    length + .20,
    .024,
    .075,
    _dark,
    id: id,
    sides: 16,
    topRadius: .006,
  );
  for (var i = 0; i < 4; i++) {
    b.cylinder(0, 0, .14 + i * .075, .081, .025, _silverH, id: id, sides: 18);
  }
  if (cap) b.cylinder(.26, 0, .04, .10, .54, _dark, id: id, sides: 20);
}

void _hCompact(MeshBuilder b, String id, int kind) {
  b.vessel(0, 0, .04, .62, .18, _dark, _white, id: id, wall: .045, sides: 36);
  if (kind == 1) {
    for (var i = 0; i < 4; i++) {
      final a = i * math.pi / 2;
      b.cylinder(
        .27 * math.cos(a),
        .27 * math.sin(a),
        .22,
        .19,
        .045,
        [_purpleH, _pinkH, _goldH, _blueH][i],
        id: id,
        sides: 24,
      );
    }
  } else {
    b.cylinder(
      0,
      0,
      .19,
      .56,
      .045,
      kind == 2 ? _pinkH : _body,
      id: id,
      sides: 36,
    );
  }
  _rod(
    b,
    id,
    const V3(-.50, -.45, .20),
    const V3(.50, -.45, .20),
    .045,
    _silverH,
  );
  // Raised open lid with mirror surface.
  _rod(b, id, const V3(0, -.49, .72), const V3(0, -.43, .72), .60, _dark);
  _rod(b, id, const V3(0, -.42, .72), const V3(0, -.39, .72), .53, _silverH);
  if (kind == 3) {
    _ell(b, id, .82, .05, .17, .19, .25, .10, _white);
    b.box(.64, .00, .24, .35, .12, .035, _pinkH, id: id);
  }
}

void _hRazor(MeshBuilder b, String id, {bool electric = false}) {
  _ell(b, id, 0, 0, .62, .20, .13, .55, _dark);
  _ell(b, id, 0, .10, .65, .16, .055, .35, _blueH);
  if (electric) {
    for (var i = 0; i < 3; i++) {
      final a = i * math.pi * 2 / 3;
      final x = .16 * math.cos(a), y = .16 * math.sin(a);
      b.cylinder(x, y, 1.14, .16, .09, _silverH, id: id, sides: 24);
      for (var j = 0; j < 12; j++) {
        final q = j * math.pi / 6;
        b.cylinder(
          x + .105 * math.cos(q),
          y + .105 * math.sin(q),
          1.23,
          .012,
          .012,
          _dark,
          id: id,
          sides: 8,
        );
      }
    }
  } else {
    b.box(-.40, -.10, 1.08, .80, .20, .25, _blueH, id: id);
    for (var i = 0; i < 3; i++) {
      b.box(-.35, .103, 1.13 + i * .062, .70, .025, .025, _silverH, id: id);
    }
  }
}

void _hHand(MeshBuilder b, String id, V3 pos) {
  _rod(b, id, V3(pos.x + .53, pos.y - .28, pos.z - .55), pos, .08, _body);
  _ell(b, id, pos.x, pos.y, pos.z, .12, .095, .12, _body);
}

MeshBuilder _hygiene(String id, double t) {
  final b = MeshBuilder();
  switch (id) {
    case 't057_01':
      _ell(b, id, 0, 0, .61, .66, .59, .47, _pinkH);
      b.vessel(
        0,
        0,
        .17,
        .57,
        .12,
        _pinkH,
        _white,
        id: id,
        wall: .05,
        sides: 36,
      );
      for (var i = 0; i < 32; i++) {
        final a = i * math.pi / 16;
        _rod(
          b,
          id,
          V3(.57 * math.cos(a), .52 * math.sin(a), .18),
          V3(.63 * math.cos(a), .57 * math.sin(a), .46),
          .017,
          _white,
        );
      }
      break;
    case 't057_02':
      _ell(b, id, 0, 0, .21, .66, .42, .20, _mintH);
      for (var i = 0; i < 5; i++) {
        _rod(
          b,
          id,
          V3(-.28, .12 + i * .036, .39),
          V3(.28, .12 + i * .036, .39),
          .012,
          _white,
        );
      }
      break;
    case 't057_03':
      b.cylinder(0, 0, .05, .43, .83, _purpleH, id: id, sides: 32);
      b.cylinder(0, 0, .88, .44, .12, _white, id: id, sides: 32);
      for (var i = 0; i < 7; i++) {
        final a = i * 2.399, r = .25 * math.sqrt(i / 7);
        b.cylinder(
          r * math.cos(a),
          r * math.sin(a),
          1,
          .024,
          .013,
          _dark,
          id: id,
          sides: 10,
        );
      }
      _hLabel(b, id, .43, .30, .32, _white);
      break;
    case 't057_04':
      b.cylinder(0, 0, .05, .32, .84, _blueH, id: id, sides: 32);
      _ell(b, id, 0, 0, .94, .30, .30, .26, _white);
      b.vessel(
        .78,
        0,
        .05,
        .34,
        .54,
        _silverH,
        _white,
        id: id,
        wall: .035,
        sides: 28,
      );
      _hLabel(b, id, .32, .27, .30, _white);
      break;
    case 't057_05':
      b.box(-.47, -.29, .05, .94, .58, .81, const Color(0xffe8c88c), id: id);
      b.box(-.25, -.18, .86, .50, .36, .13, _goldH, id: id);
      b.cylinder(0, 0, .99, .14, .19, _goldH, id: id, sides: 24);
      b.cylinder(0, 0, 1.18, .18, .15, _dark, id: id, sides: 24);
      b.box(-.31, .29, .31, .62, .02, .30, _white, id: id);
      break;
    case 't057_06':
      _hTube(b, id, _goldH, h: 1.28);
      _ell(b, id, 0, .19, .83, .12, .025, .12, _white);
      for (var i = 0; i < 8; i++) {
        final q = i * math.pi / 4;
        _rod(
          b,
          id,
          V3(.13 * math.cos(q), .20, .83 + .13 * math.sin(q)),
          V3(.19 * math.cos(q), .20, .83 + .19 * math.sin(q)),
          .014,
          _white,
        );
      }
      break;
    case 't057_07':
      _hBottle(b, id, _pinkH, r: .36, h: 1.18, cap: 1);
      break;
    case 't057_08':
      b.vessel(
        0,
        0,
        .05,
        .55,
        .48,
        _white,
        _white,
        id: id,
        wall: .055,
        sides: 32,
      );
      b.cylinder(0, 0, .43, .49, .03, _body, id: id, sides: 32);
      b.cylinder(.70, 0, .05, .51, .12, _pinkH, id: id, sides: 32);
      _hLabel(b, id, .55, .20, .20, _pinkH);
      break;
    case 't057_09':
      _hBottle(b, id, _mintH, r: .34, h: 1.42, cap: 0);
      break;
    case 't057_010':
      _hBottle(b, id, _purpleH, r: .39, h: 1.18, cap: 3);
      break;
    case 't057_012':
      b.cylinder(0, 0, .05, .28, 1.36, _silverH, id: id, sides: 32);
      b.cylinder(
        0,
        0,
        1.41,
        .28,
        .12,
        _purpleH,
        id: id,
        sides: 32,
        topRadius: .16,
      );
      b.box(-.09, -.09, 1.53, .18, .18, .17, _dark, id: id);
      _hLabel(b, id, .28, .43, .50, _purpleH);
      break;
    case 't057_013':
      _hComb(b, id, 0, 0, .05, s: 1.22);
      break;
    case 't057_015':
      _rod(b, id, const V3(0, 0, .05), const V3(0, 0, .82), .15, _dark);
      _rod(b, id, const V3(0, 0, .82), const V3(0, 0, 1.70), .10, _silverH);
      _rod(b, id, const V3(.10, 0, .91), const V3(.10, 0, 1.62), .06, _silverH);
      b.box(-.09, .13, .60, .18, .08, .10, _pinkH, id: id);
      break;
    case 't057_016':
      _rod(b, id, const V3(-.68, 0, 1.12), const V3(.25, 0, 1.12), .33, _mintH);
      _rod(b, id, const V3(.25, 0, 1.12), const V3(.73, 0, 1.12), .22, _dark);
      _rod(
        b,
        id,
        const V3(.73, 0, 1.12),
        const V3(.80, 0, 1.12),
        .18,
        _silverH,
      );
      _rod(b, id, const V3(-.35, 0, .92), const V3(-.53, 0, .12), .14, _dark);
      b.box(-.49, .13, .54, .14, .05, .16, _pinkH, id: id);
      break;
    case 't057_018':
      _ell(b, id, 0, 0, .12, .80, .18, .10, _pinkH);
      _rod(
        b,
        id,
        const V3(-.63, 0, .05),
        const V3(.62, 0, .05),
        .042,
        _silverH,
      );
      for (var i = 0; i < 5; i++) {
        _ell(b, id, -.48 + i * .24, 0, .22, .075, .07, .05, _goldH);
      }
      break;
    case 't057_019':
      for (final y in [-.25, .25]) {
        _rod(b, id, V3(-.65, y, .10), V3(.68, y, .10), .035, _dark);
        for (var i = 0; i < 13; i++) {
          _rod(
            b,
            id,
            V3(-.64 + i * .10, y + .04, .19 + .025 * math.sin(i * math.pi)),
            V3(-.54 + i * .10, y + .04, .19 + .025 * math.cos(i * math.pi)),
            .027,
            _dark,
          );
        }
        _ell(b, id, -.65, y, .145, .045, .06, .045, _silverH);
      }
      break;
    case 't057_0G':
      _head(b, id, 0, z: 1.12);
      final x = .45 + .10 * math.sin(t * math.pi), z = 1.59 - .72 * t;
      _hComb(b, id, x, .02, z, s: .50);
      _hHand(b, id, V3(x + .30, .03, z + .03));
      break;
    case 't057_120':
      _rod(b, id, const V3(0, 0, .05), const V3(0, 0, 1.48), .065, _mintH);
      b.box(-.14, -.065, 1.30, .28, .13, .43, _mintH, id: id);
      for (var i = 0; i < 5; i++)
        for (var j = 0; j < 3; j++) {
          {
            _rod(
              b,
              id,
              V3(-.09 + j * .09, .068, 1.34 + i * .08),
              V3(-.09 + j * .09, .24, 1.34 + i * .08),
              .022,
              i.isEven ? _white : _blueH,
            );
          }
        }
      break;
    case 't057_121':
      _hTube(b, id, _mintH, w: .65, h: 1.16, label: _blueH);
      break;
    case 't057_122':
      b.box(-.43, -.26, .05, .86, .52, .78, _white, id: id);
      b.box(-.43, -.26, .83, .86, .52, .14, _blueH, id: id);
      _rod(
        b,
        id,
        const V3(.03, .05, .98),
        const V3(.49, .08, 1.17),
        .014,
        _white,
      );
      _hLabel(b, id, .30, .27, .29, _blueH);
      break;
    case 't057_123':
      _hBottle(b, id, _blueH, r: .44, h: 1.35, cap: 3);
      break;
    case 't057_124':
      _hRazor(b, id, electric: true);
      break;
    case 't057_125':
      _hRazor(b, id);
      break;
    case 't057_126':
      b.box(-.68, -.31, .05, 1.36, .62, .045, _silverH, id: id);
      b.box(-.32, -.08, .096, .64, .16, .018, _dark, id: id);
      for (final x in [-.49, .49]) {
        b.cylinder(x, 0, .096, .072, .018, _dark, id: id, sides: 24);
      }
      for (final y in [-.30, .30]) {
        b.box(-.68, y, .096, 1.36, .012, .012, _white, id: id);
      }
      break;
    case 't057_127':
      b.cylinder(0, 0, .05, .34, 1.08, _blueH, id: id, sides: 32);
      b.cylinder(
        0,
        0,
        1.13,
        .34,
        .15,
        _white,
        id: id,
        sides: 28,
        topRadius: .20,
      );
      b.box(-.14, -.11, 1.28, .28, .22, .19, _white, id: id);
      _hLabel(b, id, .34, .32, .39, _white);
      break;
    case 't057_128':
      _hBottle(b, id, _goldH, r: .37, h: .82, cap: 3, label: _dark);
      break;
    case 't057_129':
      _ell(b, id, 0, 0, .19, .23, .70, .14, _silverH);
      _rod(
        b,
        id,
        const V3(0, -.44, .29),
        const V3(0, .46, .40),
        .105,
        _silverH,
      );
      b.box(-.22, .43, .24, .44, .18, .06, _dark, id: id);
      b.cylinder(0, -.43, .40, .12, .055, _dark, id: id, sides: 20);
      break;
    case 't057_130':
      _ell(b, id, 0, 0, .09, .17, .79, .065, _goldH);
      for (var i = 0; i < 22; i++)
        for (var j = 0; j < 3; j++) {
          {
            b.cylinder(
              -.09 + j * .09,
              -.65 + i * .061,
              .15,
              .012,
              .012,
              _dark,
              id: id,
              sides: 8,
            );
          }
        }
      break;
    case 't057_131':
      b.box(-.34, -.28, .05, .68, .56, .64, _pinkH, id: id);
      b.cylinder(0, 0, .69, .18, .65, _dark, id: id, sides: 24);
      b.box(-.21, .28, .25, .42, .024, .22, _white, id: id);
      break;
    case 't057_132':
      _hBottle(b, id, _purpleH, r: .36, h: .99, cap: 3, label: _white);
      break;
    case 't057_133':
      _hPencil(b, id, _hair);
      break;
    case 't057_134':
      _hCompact(b, id, 1);
      break;
    case 't057_135':
      _hPencil(b, id, _dark, cap: true, length: 1.28);
      break;
    case 't057_136':
      _hCompact(b, id, 2);
      break;
    case 't057_137':
      b.cylinder(0, 0, .05, .22, .64, _dark, id: id, sides: 28);
      b.cylinder(0, 0, .69, .18, .18, _goldH, id: id, sides: 28);
      b.cylinder(
        0,
        0,
        .87,
        .14,
        .44,
        _pinkH,
        id: id,
        sides: 28,
        topRadius: .11,
      );
      b.vessel(
        .54,
        0,
        .05,
        .24,
        .72,
        _dark,
        _white,
        id: id,
        wall: .03,
        sides: 28,
      );
      break;
    case 't057_138':
      b.cylinder(-.35, 0, .05, .18, 1.05, _dark, id: id, sides: 28);
      b.cylinder(.30, 0, .05, .15, .38, _goldH, id: id, sides: 24);
      _rod(b, id, const V3(.30, 0, .43), const V3(.30, 0, 1.36), .032, _dark);
      for (var i = 0; i < 10; i++)
        for (var j = 0; j < 6; j++) {
          final q = j * math.pi / 3;
          _rod(
            b,
            id,
            V3(.30, 0, 1.01 + i * .035),
            V3(.30 + .105 * math.cos(q), .105 * math.sin(q), 1.01 + i * .035),
            .014,
            _dark,
          );
        }
      break;
    case 't057_139':
      _hCompact(b, id, 3);
      break;
    case 't057_140':
      _hBottle(b, id, _body, r: .28, h: .88, cap: 1, label: _goldH);
      break;
    case 't057_1K':
      _mouth(b, id, 0);
      final a = .15 + t * math.pi * .89,
          x = .57 * math.cos(a),
          y = .42 * math.sin(a);
      _tube(
        b,
        id,
        [
          V3(x - .25, y + .14, .95),
          V3(x, y, .62 + .14 * math.sin(t * math.pi)),
          V3(x + .25, y + .14, .95),
        ],
        .013,
        _white,
      );
      _hHand(b, id, V3(x + .25, y + .14, .95));
      break;
    case 't057_1L':
      final p = MeshBuilder();
      _head(p, id, 0, z: 1.10);
      final angle = -.18 - .34 * math.sin(t * math.pi);
      for (final f in p.faces) {
        b.face(
          f.vertices
              .map(
                (v) => V3(
                  v.x,
                  v.y * math.cos(angle) - (v.z - .55) * math.sin(angle),
                  .55 + v.y * math.sin(angle) + (v.z - .55) * math.cos(angle),
                ),
              )
              .toList(),
          f.color,
          id: id,
        );
      }
      final z = .25 + .57 * math.sin(t * math.pi);
      b.vessel(
        .73,
        .24,
        z,
        .20,
        .38,
        _blueH,
        _white,
        id: id,
        wall: .025,
        sides: 28,
      );
      b.cylinder(.73, .24, z + .21, .17, .015, _blueH, id: id, sides: 24);
      _hHand(b, id, V3(.91, .24, z + .18));
      break;
  }
  return b;
}

String? hygieneStudyNote(String id) => switch (id) {
  't057_0G' || 't057_1K' || 't057_1L' =>
    'Contextual vocabulary animation, not a medical or dental instruction.',
  't057_06' ||
  't057_07' ||
  't057_08' ||
  't057_09' ||
  't057_010' ||
  't057_132' ||
  't057_140' =>
    'Illustrative package. Products can look similar; use their actual labels.',
  _ => null,
};

/// Non-graphic vocabulary illustrations, not diagnostic criteria.
const symptomIds = <String>{
  't058_01',
  't058_02',
  't058_03',
  't058_04',
  't058_05',
  't058_06',
  't058_07',
  't058_08',
  't058_09',
  't058_010',
  't058_011',
  't058_012',
  't058_013',
  't058_014',
  't058_015',
  't058_016',
  't058_0A',
  't058_0B',
  't058_0C',
  't058_0D',
  't058_0E',
};
const symptomActionIds = <String>{
  't058_0A',
  't058_0B',
  't058_0C',
  't058_0D',
  't058_0E',
};
bool hasSymptomAction(String id) => symptomActionIds.contains(id);
List<MeshFace> symptomFaces(String id) => symptomIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_symptom(id, .5).faces),
      )
    : const [];
List<MeshFace> symptomActionFaces(String id, double phase) =>
    hasSymptomAction(id)
    ? List.unmodifiable(
        _symptom(
          id,
          phase.isFinite ? phase.clamp(0.0, 1.0).toDouble() : 0.0,
        ).faces,
      )
    : const [];
const _symPink = Color(0xffcd8b85),
    _symPurple = Color(0xff9b7ca2),
    _symTeal = Color(0xff5f9a96);
void _symBust(MeshBuilder b, String id, {double tilt = 0, double yaw = 0}) {
  final p = MeshBuilder();
  _ell(p, id, 0, 0, .38, .64, .28, .37, _cloth);
  _rod(p, id, const V3(0, 0, .57), const V3(0, 0, .88), .14, _body);
  _head(p, id, 0, z: 1.32, s: .85);
  for (final f in p.faces) {
    b.face(
      f.vertices.map((v) {
        final x = v.x * math.cos(yaw) - v.y * math.sin(yaw),
            y = v.x * math.sin(yaw) + v.y * math.cos(yaw);
        return V3(
          x,
          y * math.cos(tilt) - (v.z - .55) * math.sin(tilt),
          .55 + y * math.sin(tilt) + (v.z - .55) * math.cos(tilt),
        );
      }).toList(),
      f.color,
      id: id,
    );
  }
}

void _symArm(MeshBuilder b, String id, V3 shoulder, V3 elbow, V3 hand) {
  _rod(b, id, shoulder, elbow, .10, _cloth);
  _rod(b, id, elbow, hand, .073, _body);
  _ell(b, id, hand.x, hand.y, hand.z, .10, .075, .105, _body);
}

void _symPulse(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double s = 1,
}) {
  for (var i = 0; i < 4; i++) {
    final a = -.72 + i * .48;
    _rod(
      b,
      id,
      V3(x + s * .18 * math.cos(a), y, z + s * .18 * math.sin(a)),
      V3(x + s * .30 * math.cos(a), y, z + s * .30 * math.sin(a)),
      .018 * s,
      _mark,
    );
  }
}

void _symSkin(MeshBuilder b, String id, int type) {
  // Small neutral anatomical patch; visual effects are deliberately schematic.
  b.box(-.66, -.40, .05, 1.32, .80, .10, _cloth, id: id);
  _ell(b, id, 0, 0, .27, .63, .40, .13, _body);
  switch (type) {
    case 0:
      for (var i = 0; i < 18; i++) {
        final a = i * 2.399, r = .34 * math.sqrt(i / 18);
        _ell(
          b,
          id,
          r * math.cos(a),
          r * .7 * math.sin(a),
          .397,
          .038,
          .035,
          .012,
          _symPink,
        );
      }
      break;
    case 1:
      _ell(b, id, .04, 0, .40, .14, .13, .045, _symPink);
      _ell(b, id, .04, 0, .44, .042, .037, .018, _mark);
      break;
    case 2:
      _ell(b, id, 0, 0, .40, .28, .19, .017, _symPurple);
      _ell(b, id, -.08, .02, .417, .16, .12, .012, const Color(0xffa093bd));
      break;
    case 3:
      // Closed stylized cut with a bandage, no blood or open tissue.
      _rod(
        b,
        id,
        const V3(-.20, -.08, .40),
        const V3(.19, .09, .40),
        .019,
        _symPink,
      );
      b.box(-.11, -.16, .414, .22, .32, .025, _bone, id: id);
      b.box(-.09, -.07, .44, .18, .14, .015, _white, id: id);
      break;
    case 4:
      _ell(b, id, 0, 0, .40, .45, .28, .022, _symPink);
      for (var i = 0; i < 8; i++) {
        final a = i * math.pi / 4;
        _rod(
          b,
          id,
          V3(.21 * math.cos(a), .13 * math.sin(a), .43),
          V3(.31 * math.cos(a), .19 * math.sin(a), .43),
          .012,
          _mark,
        );
      }
      break;
    case 5:
      _ell(b, id, .08, 0, .41, .16, .13, .065, const Color(0xffe0c0a0));
      _ell(b, id, .04, .05, .463, .057, .044, .012, _white);
      break;
  }
}

void _symThermometer(MeshBuilder b, String id) {
  _rod(b, id, const V3(.83, .18, .29), const V3(.83, .18, 1.35), .055, _white);
  _ell(b, id, .83, .18, .24, .11, .10, .13, _white);
  _rod(
    b,
    id,
    const V3(.83, .239, .32),
    const V3(.83, .239, 1.13),
    .019,
    _symPink,
  );
  for (var i = 0; i < 9; i++) {
    _rod(
      b,
      id,
      V3(.85, .233, .50 + i * .073),
      V3(.91, .233, .50 + i * .073),
      .008,
      _dark,
    );
  }
}

void _symTissue(MeshBuilder b, String id, double x, double y, double z) {
  b.box(x - .30, y - .21, z, .60, .42, .14, _symTeal, id: id);
  b.box(x - .13, y - .07, z + .14, .26, .14, .014, _dark, id: id);
  b.face(
    [
      V3(x - .12, y, z + .15),
      V3(x + .12, y, z + .15),
      V3(x + .16, y + .05, z + .44),
      V3(x - .10, y + .04, z + .37),
    ],
    _white,
    id: id,
  );
}

MeshBuilder _symptom(String id, double t) {
  final b = MeshBuilder(), wave = math.sin(t * math.pi);
  switch (id) {
    case 't058_01':
      _symBust(b, id);
      _symArm(
        b,
        id,
        const V3(.53, 0, .64),
        const V3(.74, .10, 1.08),
        const V3(.35, .18, 1.52),
      );
      _symPulse(b, id, .50, .31, 1.62);
      break;
    case 't058_02':
      _symBust(b, id);
      _symArm(
        b,
        id,
        const V3(.53, 0, .64),
        const V3(.71, .22, .87),
        const V3(.28, .28, 1.16),
      );
      _symPulse(b, id, .36, .34, 1.13, s: .78);
      break;
    case 't058_03':
      _symBust(b, id, yaw: -.27);
      _symArm(
        b,
        id,
        const V3(.53, 0, .64),
        const V3(.74, .07, .98),
        const V3(.39, .03, 1.31),
      );
      _symPulse(b, id, .47, .21, 1.33, s: .72);
      break;
    case 't058_04':
      _figure(b, id, 0);
      _symArm(
        b,
        id,
        const V3(.35, 0, 2.03),
        const V3(.60, .16, 1.65),
        const V3(.10, .27, 1.59),
      );
      _symPulse(b, id, .14, .30, 1.56, s: .72);
      break;
    case 't058_05':
      final p = MeshBuilder();
      _figure(p, id, 0);
      for (final f in p.faces) {
        b.face(
          f.vertices.map((v) => V3(-v.x, -v.y, v.z)).toList(),
          f.color,
          id: id,
        );
      }
      _symArm(
        b,
        id,
        const V3(.35, 0, 2.03),
        const V3(.62, .20, 1.62),
        const V3(.20, .27, 1.48),
      );
      _symPulse(b, id, .16, .30, 1.50, s: .80);
      break;
    case 't058_06':
      _symBust(b, id);
      _ell(b, id, 0, .145, .79, .13, .025, .10, _symPink);
      _symPulse(b, id, .12, .22, .81, s: .55);
      break;
    case 't058_07':
      _symBust(b, id);
      _symTissue(b, id, .69, .32, .08);
      for (final q in [-1.0, 1.0]) {
        _ell(b, id, q * .055, .34, 1.24, .035, .022, .028, _symPink);
      }
      break;
    case 't058_08':
      _symBust(b, id);
      _symThermometer(b, id);
      break;
    case 't058_09':
      _symBust(b, id);
      _symArm(
        b,
        id,
        const V3(-.48, 0, .58),
        const V3(-.56, .18, .32),
        const V3(.22, .32, .68),
      );
      _symArm(
        b,
        id,
        const V3(.48, 0, .58),
        const V3(.56, .23, .31),
        const V3(-.22, .36, .65),
      );
      for (final side in [-1.0, 1.0])
        for (var i = 0; i < 4; i++) {
          final x = side * (.73 + .035 * (i % 2)), z = .55 + i * .14;
          _rod(
            b,
            id,
            V3(x, .09, z),
            V3(x + side * .09, .09, z + .08),
            .014,
            _blueH,
          );
        }
      break;
    case 't058_010':
      _symSkin(b, id, 0);
      break;
    case 't058_011':
      _symSkin(b, id, 1);
      break;
    case 't058_012':
      _symSkin(b, id, 2);
      break;
    case 't058_013':
      _symSkin(b, id, 3);
      break;
    case 't058_014':
      _symSkin(b, id, 4);
      break;
    case 't058_015':
      _symSkin(b, id, 5);
      break;
    case 't058_016':
      _hand(b, id, 0, z: .70, s: 1.20);
      _ell(b, id, .084, 0, 1.25, .12, .092, .21, _symPink);
      break;
    case 't058_0A':
      _symBust(b, id, tilt: .19 * wave);
      _symArm(
        b,
        id,
        const V3(.50, 0, .64),
        V3(.62, .29, .86 + .08 * wave),
        V3(.13, .45, 1.06 + .07 * wave),
      );
      for (var i = 0; i < 3; i++) {
        _rod(
          b,
          id,
          V3(-.27 - i * .10 * wave, .43, 1.10 + i * .055),
          V3(-.36 - i * .10 * wave, .43, 1.16 + i * .055),
          .014,
          _grayAnatomy,
        );
      }
      break;
    case 't058_0B':
      _symBust(b, id, tilt: .30 * wave);
      final z = 1.02 + .15 * wave;
      b.face(
        [
          V3(-.20, .45, z - .15),
          V3(.20, .45, z - .15),
          V3(.17, .45, z + .18),
          V3(-.18, .45, z + .15),
        ],
        _white,
        id: id,
      );
      _symArm(
        b,
        id,
        const V3(.50, 0, .64),
        const V3(.65, .28, .86),
        V3(.18, .49, z),
      );
      break;
    case 't058_0C':
      _symBust(b, id, tilt: .11 * math.sin(t * math.pi * 2));
      for (var i = 0; i < 5; i++) {
        final a = i * math.pi * 2 / 5 + t * math.pi * 2;
        _ell(
          b,
          id,
          .60 * math.cos(a),
          .18,
          1.95 + .12 * math.sin(a),
          .045,
          .045,
          .045,
          _mark,
        );
      }
      break;
    case 't058_0D':
      _symBust(b, id, tilt: .15 * wave);
      _symArm(
        b,
        id,
        const V3(.50, 0, .64),
        const V3(.62, .18, .39),
        V3(.08, .31, .30 + .08 * wave),
      );
      _ell(b, id, 0, .285, .38, .19, .02, .13, _symPink);
      break;
    case 't058_0E':
      // Non-graphic scene: leaning over a basin, no bodily fluids.
      final p = MeshBuilder();
      _symBust(p, id, tilt: .42 + .25 * wave);
      for (final f in p.faces) {
        b.face(
          f.vertices.map((v) => V3(v.x, v.y + .14, v.z + .28)).toList(),
          f.color,
          id: id,
        );
      }
      b.vessel(
        0,
        .67,
        .04,
        .49,
        .48,
        _symTeal,
        _white,
        id: id,
        wall: .055,
        sides: 32,
      );
      _symArm(
        b,
        id,
        const V3(.47, .13, .90),
        const V3(.56, .41, .64),
        const V3(.36, .69, .53),
      );
      break;
  }
  return b;
}

String? symptomStudyNote(String id) => symptomIds.contains(id)
    ? 'Illustrative vocabulary example only. Symptoms can have many causes and may look different; this is not a diagnostic guide.'
    : null;

/// Schematic medical vocabulary, never a visual diagnosis or clinical model.
const conditionIds = <String>{
  't059_01',
  't059_02',
  't059_03',
  't059_04',
  't059_05',
  't059_06',
  't059_07',
  't059_08',
  't059_09',
  't059_010',
  't059_011',
  't059_012',
  't059_013',
  't059_014',
  't059_015',
};
List<MeshFace> conditionFaces(String id) => conditionIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_condition(id).faces),
      )
    : const [];
void _conditionVirus(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double r,
  Color c, {
  int shape = 0,
}) {
  _ell(b, id, x, y, z, r, r, r, c);
  for (var i = 0; i < 20; i++) {
    final u = -.95 + 1.90 * i / 19, a = i * 2.399963, rr = math.sqrt(1 - u * u);
    final dx = rr * math.cos(a), dy = rr * math.sin(a);
    _rod(
      b,
      id,
      V3(x + r * .90 * dx, y + r * .90 * dy, z + r * .90 * u),
      V3(x + r * 1.35 * dx, y + r * 1.35 * dy, z + r * 1.35 * u),
      r * .075,
      _purpleH,
    );
    if (shape == 1) {
      _ell(
        b,
        id,
        x + r * 1.35 * dx,
        y + r * 1.35 * dy,
        z + r * 1.35 * u,
        r * .12,
        r * .12,
        r * .12,
        _goldH,
      );
    }
  }
}

void _conditionBacterium(MeshBuilder b, String id, V3 start, V3 end, Color c) {
  _rod(b, id, start, end, .065, c);
  _ell(b, id, start.x, start.y, start.z, .065, .065, .065, c);
  _ell(b, id, end.x, end.y, end.z, .065, .065, .065, c);
}

void _conditionGauge(MeshBuilder b, String id, double x, double y, double z) {
  _rod(b, id, V3(x, y, z), V3(x, y + .12, z), .32, _dark);
  _rod(b, id, V3(x, y + .125, z), V3(x, y + .14, z), .27, _white);
  for (var i = 0; i <= 12; i++) {
    final a = i * math.pi * 1.5 / 12 + math.pi * .25;
    _rod(
      b,
      id,
      V3(x + .21 * math.cos(a), y + .15, z + .21 * math.sin(a)),
      V3(x + .26 * math.cos(a), y + .15, z + .26 * math.sin(a)),
      .012,
      _dark,
    );
  }
  _rod(b, id, V3(x, y + .16, z), V3(x + .14, y + .16, z + .17), .018, _symPink);
  _ell(b, id, x, y + .16, z, .033, .026, .033, _dark);
}

void _conditionLungs(MeshBuilder b, String id, {bool tb = false}) {
  _lungs(b, id);
  if (tb) {
    for (var i = 0; i < 5; i++) {
      final a = i * 2.399;
      _ell(
        b,
        id,
        -.38 + .12 * math.cos(a),
        .23,
        .82 + .20 * math.sin(a),
        .055,
        .025,
        .058,
        _goldH,
      );
    }
    for (var i = 0; i < 5; i++) {
      final x = .84 + (i % 2) * .12, z = .45 + i * .14;
      _conditionBacterium(
        b,
        id,
        V3(x, .13, z),
        V3(x + .14, .17, z + .055),
        _symPink,
      );
    }
  } else {
    // Paired airway cross-sections: reference and illustrative narrowing.
    for (final x in [.94, 1.72]) {
      final r = x < 1.2 ? .26 : .12;
      b.vessel(
        x,
        0,
        .10,
        .34,
        .33,
        _organ,
        _dark,
        id: id,
        wall: .34 - r,
        sides: 32,
      );
      b.cylinder(x, 0, .14, r, .025, _dark, id: id, sides: 32);
    }
    _rod(
      b,
      id,
      const V3(.94, 0, .52),
      const V3(1.72, 0, .52),
      .016,
      _grayAnatomy,
    );
  }
}

MeshBuilder _condition(String id) {
  final b = MeshBuilder();
  switch (id) {
    case 't059_01':
      _symBust(b, id);
      _symTissue(b, id, .79, .28, .07);
      _symArm(
        b,
        id,
        const V3(.53, 0, .64),
        const V3(.70, .20, .89),
        const V3(.20, .45, 1.16),
      );
      _conditionVirus(b, id, -.86, .10, .60, .20, _mintH);
      break;
    case 't059_02':
      _symBust(b, id, tilt: .11);
      _symThermometer(b, id);
      _conditionVirus(b, id, -.82, .10, .65, .24, _blueH, shape: 1);
      for (var i = 0; i < 4; i++) {
        _rod(
          b,
          id,
          V3(-.68, .12, 1.10 + i * .13),
          V3(-.80, .12, 1.17 + i * .13),
          .016,
          _blueH,
        );
      }
      break;
    case 't059_03':
      _head(b, id, 28, z: 1.08);
      _ell(b, id, .47, .035, 1.05, .11, .07, .13, _symPink);
      _symPulse(b, id, .57, .15, 1.05, s: .62);
      _conditionBacterium(
        b,
        id,
        const V3(.78, .20, .43),
        const V3(1.00, .20, .54),
        _purpleH,
      );
      break;
    case 't059_04':
      _symBust(b, id);
      _ell(b, id, 0, .15, .79, .15, .04, .14, _symPink);
      for (var i = 0; i < 5; i++) {
        _ell(
          b,
          id,
          .79 + .10 * math.cos(i * 2.4),
          .20,
          .45 + i * .13,
          .048,
          .048,
          .048,
          _purpleH,
        );
      }
      break;
    case 't059_05':
      _figure(b, id, 0);
      for (var i = 0; i < 17; i++) {
        final a = i * 2.399, r = .22 * math.sqrt(i / 17);
        _ell(
          b,
          id,
          r * math.cos(a),
          .22,
          1.77 + r * math.sin(a),
          .031,
          .022,
          .030,
          _symPink,
        );
      }
      for (var i = 0; i < 7; i++) {
        _ell(
          b,
          id,
          -.18 + i * .06,
          .15,
          2.49 + .055 * math.sin(i),
          .027,
          .018,
          .026,
          _symPink,
        );
      }
      _conditionVirus(b, id, 1.03, 0, .64, .21, _pinkH);
      break;
    case 't059_06':
      _figure(b, id, 0);
      for (var i = 0; i < 13; i++) {
        final a = i * 2.399,
            r = .23 * math.sqrt(i / 13),
            x = r * math.cos(a),
            z = 1.76 + r * math.sin(a);
        _ell(b, id, x, .225, z, .043, .035, .042, _symPink);
        _ell(b, id, x, .257, z, .022, .018, .022, _bone);
      }
      _conditionVirus(b, id, 1.02, 0, .64, .24, _purpleH, shape: 1);
      break;
    case 't059_07':
      _head(b, id, 0, z: 1.13);
      for (final q in [-1.0, 1.0]) {
        _ell(b, id, q * .34, .16, .89, .17, .15, .17, _symPink);
      }
      _conditionVirus(b, id, .92, 0, .42, .20, _blueH);
      break;
    case 't059_08':
      _symBust(b, id);
      _symTissue(b, id, .80, .25, .05);
      for (var i = 0; i < 4; i++) {
        final x = -.78 + (i % 2) * .22, z = .40 + i * .22;
        _conditionVirus(b, id, x, .10, z, .07, _goldH);
      }
      break;
    case 't059_09':
      // Meter and drop symbol are learning context, not a test result.
      b.box(-.48, -.20, .08, .96, .40, 1.36, _blueH, id: id);
      b.box(-.35, .205, .78, .70, .035, .47, _white, id: id);
      for (var i = 0; i < 3; i++) {
        b.box(-.25 + i * .18, .245, .92, .11, .012, .025, _grayAnatomy, id: id);
      }
      b.cylinder(0, 0, .04, .13, .04, _white, id: id, sides: 20);
      b.box(-.09, -.03, 1.44, .18, .06, .29, _silverH, id: id);
      _ell(b, id, .72, .18, .42, .15, .12, .19, _blood);
      break;
    case 't059_010':
      // Schematic virus and immune-cell context, without suggesting visual symptoms.
      _conditionVirus(b, id, -.40, 0, .72, .42, _purpleH, shape: 1);
      _ell(b, id, .63, 0, .54, .40, .34, .38, _blueH);
      for (var i = 0; i < 5; i++) {
        _ell(
          b,
          id,
          .63 + .19 * math.cos(i * 1.256),
          .31,
          .54 + .19 * math.sin(i * 1.256),
          .068,
          .035,
          .068,
          _white,
        );
      }
      break;
    case 't059_011':
      _conditionLungs(b, id);
      break;
    case 't059_012':
      _brain(b, id);
      _ell(b, id, .36, .37, .83, .13, .08, .14, _mark);
      for (var i = 0; i < 5; i++) {
        final a = i * math.pi * 2 / 5;
        _ell(
          b,
          id,
          .36 + .085 * math.cos(a),
          .40,
          .83 + .085 * math.sin(a),
          .052,
          .041,
          .05,
          _mark,
        );
      }
      break;
    case 't059_013':
      _conditionLungs(b, id, tb: true);
      break;
    case 't059_014':
      _ell(b, id, -.16, 0, .62, .35, .30, .45, _blood);
      _ell(b, id, .20, 0, .79, .30, .28, .31, _blood);
      _ell(b, id, -.05, 0, .36, .27, .25, .35, _blood);
      _tube(
        b,
        id,
        const [
          V3(-.08, 0, .91),
          V3(-.08, 0, 1.28),
          V3(.13, 0, 1.38),
          V3(.35, 0, 1.27),
        ],
        .10,
        _blood,
      );
      _tube(
        b,
        id,
        const [V3(0, .28, 1.00), V3(-.06, .31, .70), V3(-.22, .26, .44)],
        .025,
        _bone,
      );
      _ell(b, id, -.06, .33, .70, .085, .034, .09, _mark);
      break;
    case 't059_015':
      // Cuff and an unnumbered gauge: no fabricated measurement or threshold.
      _rod(b, id, const V3(-.62, 0, .24), const V3(.58, 0, .24), .18, _body);
      b.box(-.36, -.25, .07, .56, .50, .40, _blueH, id: id);
      _tube(
        b,
        id,
        const [V3(.18, .16, .40), V3(.66, .34, .41), V3(.95, .34, .82)],
        .035,
        _dark,
      );
      _conditionGauge(b, id, .95, .34, .82);
      break;
  }
  return b;
}

String? conditionStudyNote(String id) => switch (id) {
  't059_010' => 'HIV is a virus that affects the immune system. The abstract model is not to scale; HIV status cannot be inferred from appearance.',
  't059_09' || 't059_015' =>
    'The device is a vocabulary cue, not a reading or a diagnostic test.',
  't059_08' => 'The particles are illustrative allergens, not a particular virus or diagnosis.',
  't059_014' => 'Heart disease includes different conditions; this is a broad anatomical cue, not a diagnosis.',
  _ =>
    conditionIds.contains(id)
        ? 'Schematic vocabulary example, not to scale. Appearance alone does not identify the condition; this is not a diagnostic guide.'
        : null,
};

/// Original healthcare study objects and non-instructional contextual actions.
const healthcareIds = <String>{
  't060_01',
  't060_02',
  't060_03',
  't060_04',
  't060_05',
  't060_06',
  't060_07',
  't060_08',
  't060_09',
  't060_010',
  't060_011',
  't060_012',
  't060_013',
  't060_014',
  't060_015',
  't060_116',
  't060_117',
  't060_118',
  't060_119',
  't060_120',
  't060_121',
  't060_122',
  't060_123',
  't060_124',
  't060_125',
  't060_126',
  't060_127',
  't060_128',
  't060_129',
  't060_130',
  't060_131',
  't060_133',
  't060_135',
  't060_136',
  't060_0A',
  't060_0B',
  't060_0C',
  't060_0D',
  't060_0E',
  't060_0F',
};
const healthcareActionIds = <String>{
  't060_0A',
  't060_0B',
  't060_0C',
  't060_0D',
  't060_0E',
  't060_0F',
};
bool hasHealthcareAction(String id) => healthcareActionIds.contains(id);
List<MeshFace> healthcareFaces(String id) => healthcareIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_healthcare(id, .5).faces),
      )
    : const [];
List<MeshFace> healthcareActionFaces(String id, double phase) =>
    hasHealthcareAction(id)
    ? List.unmodifiable(
        _healthcare(
          id,
          phase.isFinite ? phase.clamp(0.0, 1.0).toDouble() : 0.0,
        ).faces,
      )
    : const [];
void _careRing(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double rx,
  double rz,
  double r,
  Color c,
) {
  for (var i = 0; i < 36; i++) {
    V3 p(int j) {
      final a = j * math.pi / 18;
      return V3(x + rx * math.cos(a), y, z + rz * math.sin(a));
    }

    _rod(b, id, p(i), p(i + 1), r, c);
  }
}

void _careCrutch(MeshBuilder b, String id, double x) {
  _rod(b, id, V3(x, 0, .10), V3(x, 0, .73), .041, _silverH);
  for (final q in [-1.0, 1.0]) {
    _rod(b, id, V3(x, 0, .73), V3(x + q * .15, 0, 1.72), .033, _silverH);
  }
  _rod(b, id, V3(x - .13, 0, 1.21), V3(x + .13, 0, 1.21), .047, _dark);
  _ell(b, id, x, 0, 1.75, .24, .08, .07, _dark);
  b.cylinder(x, 0, .04, .074, .11, _dark, id: id, sides: 16);
}

void _careWalker(MeshBuilder b, String id) {
  for (final x in [-.53, .53])
    for (final y in [-.40, .40]) {
      _rod(b, id, V3(x, y, .11), V3(x * .90, y * .85, 1.23), .035, _silverH);
      b.cylinder(x, y, .04, .058, .10, _dark, id: id, sides: 16);
    }
  for (final x in [-.477, .477]) {
    _rod(b, id, V3(x, -.34, 1.23), V3(x, .34, 1.23), .044, _silverH);
    _rod(b, id, V3(x, -.24, 1.23), V3(x, .16, 1.23), .060, _dark);
    _rod(b, id, V3(x, -.40, .64), V3(x, .40, .64), .030, _silverH);
  }
  _rod(
    b,
    id,
    const V3(-.477, -.34, 1.23),
    const V3(.477, -.34, 1.23),
    .038,
    _silverH,
  );
  _rod(
    b,
    id,
    const V3(-.50, -.37, .70),
    const V3(.50, -.37, .70),
    .034,
    _silverH,
  );
}

void _careWheel(MeshBuilder b, String id) {
  b.box(-.43, -.40, .78, .86, .74, .11, _blueH, id: id);
  b.box(-.43, -.47, .88, .86, .12, .75, _blueH, id: id);
  for (final x in [-.50, .50]) {
    _rod(b, id, V3(x, -.43, .37), V3(x, -.43, 1.73), .042, _silverH);
    _rod(b, id, V3(x, -.43, 1.73), V3(x, -.73, 1.73), .052, _dark);
    _rod(b, id, V3(x, -.36, 1.13), V3(x, .34, 1.13), .06, _dark);
    _rod(b, id, V3(x, .34, .42), V3(x, .34, 1.13), .036, _silverH);
    for (var i = 0; i < 32; i++) {
      V3 p(int j) {
        final a = j * math.pi / 16;
        return V3(x, .52 * math.cos(a) - .25, .57 + .52 * math.sin(a));
      }

      _rod(b, id, p(i), p(i + 1), .053, _dark);
      if (i % 4 == 0) _rod(b, id, V3(x, -.25, .57), p(i), .018, _silverH);
    }
    _rod(b, id, V3(x - .04, .46, .18), V3(x + .04, .46, .18), .15, _dark);
    _rod(b, id, V3(x, .30, .81), V3(x, .70, .26), .035, _silverH);
    b.box(x - .17, .60, .22, .32, .29, .06, _dark, id: id);
  }
}

void _carePaper(MeshBuilder b, String id, int kind) {
  b.box(-.62, -.08, .04, 1.24, .16, 1.44, _white, id: id);
  b.box(-.51, .083, 1.20, 1.02, .018, .18, kind == 2 ? _goldH : _blueH, id: id);
  for (var i = 0; i < 7; i++) {
    b.box(
      -.46,
      .084,
      .17 + i * .13,
      (i % 3 == 0 ? .72 : .90),
      .013,
      .027,
      _grayAnatomy,
      id: id,
    );
  }
  if (kind == 2) {
    b.face(
      [
        const V3(-.17, .12, .94),
        const V3(.17, .12, .94),
        const V3(0, .12, 1.22),
      ],
      _dark,
      id: id,
    );
    b.box(-.018, .13, 1.01, .036, .018, .10, _goldH, id: id);
  }
}

void _carePill(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  int shape,
  Color c,
) {
  if (shape == 0) {
    b.cylinder(x, y, z, .15, .075, c, id: id, sides: 24);
    b.box(x - .12, y - .009, z + .075, .24, .018, .008, _grayAnatomy, id: id);
  } else if (shape == 1)
    _ell(b, id, x, y, z + .085, .24, .12, .085, c);
  else {
    _rod(b, id, V3(x - .19, y, z + .10), V3(x, y, z + .10), .10, c);
    _rod(b, id, V3(x, y, z + .10), V3(x + .19, y, z + .10), .10, _white);
    _ell(b, id, x - .19, y, z + .10, .10, .10, .10, c);
    _ell(b, id, x + .19, y, z + .10, .10, .10, .10, _white);
  }
}

void _careMedicine(
  MeshBuilder b,
  String id,
  Color c, {
  int shape = 0,
  int form = 0,
}) {
  if (form == 0) {
    b.box(-.49, -.24, .05, .80, .48, 1.16, c, id: id);
    b.box(-.42, .244, .41, .66, .022, .38, _white, id: id);
    for (var i = 0; i < 3; i++) {
      b.box(-.35, .268, .48 + i * .09, .53, .012, .028, _dark, id: id);
    }
    for (var i = 0; i < 3; i++) {
      _carePill(b, id, .58, .10 - i * .26, .05, shape, _bone);
    }
  } else {
    _hBottle(b, id, c, r: .34, h: 1.10, cap: 3);
    for (var i = 0; i < 3; i++) {
      _carePill(b, id, .67, .10 - i * .26, .05, shape, _white);
    }
  }
}

void _careClinic(MeshBuilder b, String id, {int type = 0}) {
  b.box(-1.18, -.55, .04, 2.36, 1.10, .08, _grayAnatomy, id: id);
  if (type == 0 || type == 1) {
    b.box(-1.08, -.44, .12, 2.16, .15, 1.62, _white, id: id);
    for (var j = 0; j < 3; j++) {
      b.box(-1.04, -.28, .53 + j * .43, 2.08, .34, .06, _blueH, id: id);
      for (var i = 0; i < 6; i++) {
        b.box(
          -.98 + i * .33,
          -.25,
          .59 + j * .43,
          .24,
          .23,
          .28,
          [_mintH, _goldH, _pinkH][(i + j) % 3],
          id: id,
        );
      }
    }
    b.box(-1.05, .33, .12, 2.10, .37, .65, _cloth, id: id);
    b.box(-1.10, .30, .77, 2.20, .43, .08, _white, id: id);
    if (type == 1) {
      final p = MeshBuilder();
      _symBust(p, id);
      for (final f in p.faces) {
        b.face(
          f.vertices
              .map((v) => V3(v.x * .46, v.y * .46 + .09, v.z * .46 + .42))
              .toList(),
          f.color == _cloth ? _white : f.color,
          id: id,
        );
      }
    } else {
      b.box(-.23, -.245, 1.79, .46, .10, .12, _mintH, id: id);
      b.box(-.06, -.245, 1.62, .12, .10, .46, _mintH, id: id);
    }
  } else {
    final p = MeshBuilder();
    _figure(p, id, 0);
    for (final f in p.faces) {
      b.face(
        f.vertices
            .map((v) => V3(v.x * .52 - .55, v.y * .52, v.z * .52 + .12))
            .toList(),
        f.color == _cloth ? _white : f.color,
        id: id,
      );
    }
    b.box(.12, -.37, .12, .91, .73, .40, _silverH, id: id);
    b.box(.08, -.40, .52, .99, .79, .09, _blueH, id: id);
    if (type == 2) {
      _rod(b, id, const V3(.33, .06, .69), const V3(.88, .06, .69), .13, _body);
      _rod(
        b,
        id,
        const V3(.45, .06, .69),
        const V3(.73, .06, .69),
        .145,
        _bone,
      );
    } else {
      _rod(
        b,
        id,
        const V3(.30, .06, .69),
        const V3(.64, .06, 1.02),
        .10,
        _body,
      );
      _rod(
        b,
        id,
        const V3(.64, .06, 1.02),
        const V3(.94, .06, .77),
        .10,
        _body,
      );
      _ell(b, id, .64, .06, 1.02, .12, .12, .12, _mark);
    }
  }
}

void _careBrace(MeshBuilder b, String id, bool cast) {
  _rod(b, id, const V3(0, 0, .15), const V3(0, 0, 1.43), .22, _body);
  if (cast) {
    _rod(b, id, const V3(0, 0, .35), const V3(0, 0, 1.18), .27, _bone);
    for (var i = 0; i < 9; i++) {
      b.vessel(
        0,
        0,
        .37 + i * .085,
        .275,
        .030,
        _white,
        _bone,
        id: id,
        wall: .018,
        sides: 24,
      );
    }
  } else {
    for (final x in [-.25, .25]) {
      _rod(b, id, V3(x, 0, .25), V3(x, 0, 1.35), .047, _silverH);
    }
    for (final z in [.35, .70, 1.04]) {
      b.vessel(0, 0, z, .29, .12, _dark, _blueH, id: id, wall: .045, sides: 28);
    }
  }
}

void _careGlasses(MeshBuilder b, String id) {
  for (final x in [-.39, .39]) {
    _careRing(b, id, x, 0, .58, .31, .24, .035, _dark);
    _rod(
      b,
      id,
      V3(x + (x < 0 ? -.30 : .30), 0, .60),
      V3(x + (x < 0 ? -.34 : .34), -.70, .58),
      .029,
      _dark,
    );
  }
  _rod(b, id, const V3(-.08, 0, .60), const V3(.08, 0, .60), .027, _dark);
}

void _careGlass(MeshBuilder b, String id, double x, double y, double z) {
  b.vessel(x, y, z, .19, .37, _blueH, _white, id: id, wall: .026, sides: 28);
  b.cylinder(x, y, z + .20, .16, .025, _mintH, id: id, sides: 24);
}

MeshBuilder _healthcare(String id, double t) {
  final b = MeshBuilder(), wave = math.sin(t * math.pi);
  switch (id) {
    case 't060_01':
      _careCrutch(b, id, -.38);
      _careCrutch(b, id, .38);
      break;
    case 't060_02':
      b.cylinder(0, 0, .04, .49, .29, _white, id: id, sides: 32);
      _ell(b, id, 0, 0, .69, .45, .45, .39, _blueH);
      b.cylinder(0, 0, 1.02, .17, .10, _white, id: id, sides: 24);
      for (var i = 0; i < 5; i++) {
        _ell(
          b,
          id,
          .045 * math.sin(i),
          0,
          1.20 + i * .095,
          .045,
          .045,
          .045,
          _silverH,
        );
      }
      break;
    case 't060_03':
      b.box(-.67, -.43, .05, 1.34, .86, .12, _pinkH, id: id);
      for (var i = 0; i < 7; i++) {
        _rod(
          b,
          id,
          V3(-.54 + i * .18, -.33, .18),
          V3(-.54 + i * .18, .33, .18),
          .012,
          _white,
        );
      }
      _tube(
        b,
        id,
        const [
          V3(.67, 0, .11),
          V3(.90, 0, .11),
          V3(.98, .37, .11),
          V3(1.24, .42, .11),
        ],
        .025,
        _dark,
      );
      b.box(1.16, .30, .05, .31, .23, .14, _white, id: id);
      break;
    case 't060_04':
      b.box(-.45, -.36, .04, .90, .72, 1.43, _white, id: id);
      for (var i = 0; i < 12; i++) {
        b.box(
          -.36,
          .365,
          .22 + i * .082,
          .72,
          .025,
          .031,
          _grayAnatomy,
          id: id,
        );
      }
      b.box(-.30, -.24, 1.48, .60, .48, .045, _dark, id: id);
      for (var i = 0; i < 7; i++) {
        b.box(-.26 + i * .08, -.22, 1.53, .03, .44, .013, _silverH, id: id);
      }
      break;
    case 't060_05':
      _careWalker(b, id);
      break;
    case 't060_06':
      _careWheel(b, id);
      break;
    case 't060_07':
      _rod(b, id, const V3(0, 0, .06), const V3(0, 0, 1.32), .045, _woodCare);
      for (var i = 0; i < 18; i++) {
        V3 p(int j) {
          final a = math.pi - j * math.pi / 18;
          return V3(.20 + .20 * math.cos(a), 0, 1.32 + .20 * math.sin(a));
        }

        _rod(b, id, p(i), p(i + 1), .049, _woodCare);
      }
      b.cylinder(0, 0, .03, .065, .12, _dark, id: id, sides: 16);
      break;
    case 't060_08':
      _symBust(b, id);
      _rod(b, id, const V3(.47, 0, .60), const V3(.58, .24, .30), .105, _body);
      _rod(
        b,
        id,
        const V3(.58, .24, .30),
        const V3(-.21, .31, .46),
        .10,
        _body,
      );
      b.face(
        [
          const V3(-.32, .38, .42),
          const V3(.63, .38, .27),
          const V3(.43, .38, .64),
        ],
        _white,
        id: id,
      );
      _rod(
        b,
        id,
        const V3(-.32, .38, .42),
        const V3(-.20, .10, .86),
        .045,
        _white,
      );
      _rod(
        b,
        id,
        const V3(-.20, .10, .86),
        const V3(.53, .38, .52),
        .045,
        _white,
      );
      break;
    case 't060_09':
      _careClinic(b, id);
      break;
    case 't060_010':
      _careClinic(b, id, type: 1);
      break;
    case 't060_011':
      _careMedicine(b, id, _goldH, shape: 0, form: 1);
      break;
    case 't060_012':
      _careMedicine(b, id, _blueH, shape: 1);
      break;
    case 't060_013':
      _carePaper(b, id, 0);
      break;
    case 't060_014':
      _hBottle(b, id, _goldH, r: .43, h: 1.18, cap: 3);
      b.box(-.28, .435, .36, .56, .025, .45, _white, id: id);
      for (var i = 0; i < 5; i++) {
        b.box(-.23, .46, .40 + i * .075, .46, .015, .025, _dark, id: id);
      }
      break;
    case 't060_015':
      _carePaper(b, id, 2);
      break;
    case 't060_0A':
      b.box(-.82, -.46, .14, 1.64, .92, .25, _woodCare, id: id);
      b.box(-.80, -.45, .39, 1.60, .90, .16, _white, id: id);
      b.box(-.82, -.47, .14, .11, .94, .91, _woodCare, id: id);
      _ell(b, id, -.57, 0, .62, .22, .31, .07, _white);
      _ell(b, id, -.50, 0, .77, .18, .17, .15, _body);
      b.box(-.29, -.32, .55, .96, .64, .11 + .035 * wave, _blueH, id: id);
      _ell(b, id, -.50, -.02, .90, .16, .15, .065, _hair);
      break;
    case 't060_0B':
      _symBust(b, id);
      final z = .43 + .73 * wave;
      _careGlass(b, id, .28, .44, z);
      _symArm(
        b,
        id,
        const V3(.53, 0, .64),
        const V3(.70, .26, .50),
        V3(.44, .44, z + .15),
      );
      break;
    case 't060_0C':
      b.vessel(
        0,
        0,
        .04,
        .71,
        .11,
        _white,
        _white,
        id: id,
        wall: .04,
        sides: 32,
      );
      for (var i = 0; i < 5; i++) {
        final a = i * math.pi * 2 / 5;
        _ell(
          b,
          id,
          .39 * math.cos(a),
          .39 * math.sin(a),
          .19,
          .17,
          .12,
          .09,
          [_mintH, _goldH, _pinkH][i % 3],
        );
      }
      final x = .97 - .65 * t;
      _ell(b, id, x, .22, .22 + .36 * wave, .17, .14, .10, _mintH);
      _hHand(b, id, V3(x + .15, .23, .31 + .36 * wave));
      break;
    case 't060_0D':
      _symBust(b, id);
      final z = .55 + .45 * wave;
      for (final q in [-1.0, 1.0]) {
        _symArm(
          b,
          id,
          V3(q * .48, 0, .63),
          V3(q * .75, 0, .52),
          V3(q * .90, .04, z),
        );
        _rod(
          b,
          id,
          V3(q * .90 - .12, .04, z),
          V3(q * .90 + .12, .04, z),
          .045,
          _dark,
        );
        for (final s in [-1.0, 1.0]) {
          _ell(b, id, q * .90 + s * .14, .04, z, .09, .10, .10, _blueH);
        }
      }
      break;
    case 't060_0E':
      // Non-instructional clinical encounter: clinician presents covered equipment.
      _careClinic(b, id, type: 2);
      final x = .48 + .14 * wave;
      b.box(x - .13, .34, .76, .26, .14, .08, _white, id: id);
      _ell(b, id, x, .34, .88, .10, .06, .06, _blueH);
      break;
    case 't060_0F':
      // Medicine and glass moved toward the patient, without a dose or instructions.
      _symBust(b, id);
      _careGlass(b, id, -.67, .30, .10);
      final z = .37 + .61 * wave;
      _symArm(
        b,
        id,
        const V3(.50, 0, .64),
        const V3(.66, .26, .50),
        V3(.20, .44, z),
      );
      _carePill(b, id, .18, .50, z + .07, 1, _white);
      break;
    case 't060_116':
      _careMedicine(b, id, _pinkH, shape: 0);
      break;
    case 't060_117':
      _careMedicine(b, id, _purpleH, shape: 0);
      break;
    case 't060_118':
      _careMedicine(b, id, _mintH, shape: 0, form: 1);
      break;
    case 't060_119':
      _careMedicine(b, id, _goldH, shape: 2, form: 1);
      break;
    case 't060_120':
      _hBottle(b, id, _woodCare, r: .36, h: 1.13, cap: 3);
      _careGlass(b, id, .61, 0, .05);
      break;
    case 't060_121':
      _careMedicine(b, id, _goldH, shape: 1);
      break;
    case 't060_122':
      _hBottle(b, id, _white, r: .22, h: .64);
      b.cylinder(
        0,
        0,
        .84,
        .10,
        .24,
        _blueH,
        id: id,
        sides: 20,
        topRadius: .025,
      );
      _ell(b, id, .34, 0, .22, .065, .055, .085, _blueH);
      break;
    case 't060_123':
      _hBottle(b, id, _blueH, r: .24, h: .67, cap: 1);
      b.cylinder(
        .12,
        0,
        1.06,
        .055,
        .28,
        _white,
        id: id,
        sides: 20,
        topRadius: .032,
      );
      break;
    case 't060_124':
      _hTube(b, id, _white, label: _pinkH);
      break;
    case 't060_125':
      _carePill(b, id, 0, 0, .05, 0, _white);
      break;
    case 't060_126':
      _carePill(b, id, 0, 0, .05, 1, _blueH);
      break;
    case 't060_127':
      _carePill(b, id, 0, 0, .05, 2, _pinkH);
      break;
    case 't060_128':
      _careClinic(b, id, type: 2);
      break;
    case 't060_129':
      _careBrace(b, id, true);
      break;
    case 't060_130':
      _careClinic(b, id, type: 3);
      break;
    case 't060_131':
      _careBrace(b, id, false);
      break;
    case 't060_133':
      _ell(b, id, -.30, 0, .63, .20, .12, .33, _body);
      for (var i = 0; i < 18; i++) {
        V3 p(int j) {
          final a = j * math.pi / 18;
          return V3(-.10 + .25 * math.cos(a), 0, .72 + .32 * math.sin(a));
        }

        _rod(b, id, p(i), p(i + 1), .04, _silverH);
      }
      _ell(b, id, .15, 0, .63, .08, .065, .10, _dark);
      break;
    case 't060_135':
      _careGlasses(b, id);
      break;
    case 't060_136':
      for (final x in [-.42, .42]) {
        b.vessel(
          x,
          0,
          .05,
          .32,
          .14,
          _white,
          _white,
          id: id,
          wall: .04,
          sides: 32,
        );
        for (var i = 0; i < 24; i++) {
          final a = i * math.pi / 12, q = (i + 1) * math.pi / 12;
          b.face(
            [
              V3(x + .25 * math.cos(a), .25 * math.sin(a), .22),
              V3(x + .25 * math.cos(q), .25 * math.sin(q), .22),
              V3(x, 0, .12),
            ],
            _blueH,
            id: id,
          );
        }
      }
      break;
  }
  return b;
}

const _woodCare = Color(0xffa97e59);
String? healthcareStudyNote(String id) => switch (id) {
  't060_0E' => 'Illustrative clinical encounter, not an injection technique.',
  't060_0F' ||
  't060_011' ||
  't060_012' ||
  't060_116' ||
  't060_117' ||
  't060_118' ||
  't060_119' ||
  't060_120' ||
  't060_121' => 'Vocabulary example only. Packaging and appearance cannot identify medicine or dose; follow professional advice and actual labels.',
  't060_125' || 't060_126' || 't060_127' =>
    'Pill is a broad term; tablets and capsules can both be called pills.',
  _ =>
    healthcareIds.contains(id)
        ? 'Simplified vocabulary illustration, not instructions for treatment or equipment use.'
        : null,
};

/// Emergency and clinic vocabulary: contextual, non-graphic and non-instructional.
const emergencyIds = <String>{
  't061_0A',
  't061_0B',
  't061_0C',
  't061_0D',
  't061_0E',
  't061_0F',
  't061_0G',
  't061_0H',
  't061_0J',
  't061_0K',
  't061_0L',
};
const firstAidIds = <String>{
  't062_01',
  't062_02',
  't062_03',
  't062_04',
  't062_05',
  't062_06',
  't062_07',
  't062_08',
  't062_09',
  't062_010',
  't062_011',
  't062_012',
  't062_013',
  't062_014',
  't062_015',
  't062_016',
  't062_017',
  't062_018',
};
const clinicIds = <String>{
  't063_01',
  't063_02',
  't063_03',
  't063_04',
  't063_05',
  't063_06',
  't063_07',
  't063_08',
  't063_09',
  't063_010',
  't063_011',
  't063_012',
  't063_013',
  't063_014',
  't063_015',
  't063_016',
  't063_019',
  't063_022',
};
const examIds = <String>{
  't064_0A',
  't064_0C',
  't064_0D',
  't064_0E',
  't064_0F',
  't064_0G',
  't064_0H',
  't064_0J',
  't064_0K',
};
const clinicalIds = <String>{
  ...emergencyIds,
  ...firstAidIds,
  ...clinicIds,
  ...examIds,
};
const clinicalActionIds = <String>{...emergencyIds, ...examIds};
bool hasClinicalAction(String id) => clinicalActionIds.contains(id);
List<MeshFace> clinicalFaces(String id) => clinicalIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_clinical(id, .5).faces),
      )
    : const [];
List<MeshFace> clinicalActionFaces(String id, double phase) =>
    hasClinicalAction(id)
    ? List.unmodifiable(
        _clinical(
          id,
          phase.isFinite ? phase.clamp(0.0, 1.0).toDouble() : 0.0,
        ).faces,
      )
    : const [];
void _clinicalPlace(
  MeshBuilder b,
  MeshBuilder p,
  String id,
  double x,
  double y,
  double z, {
  double s = 1,
  double angle = 0,
}) {
  for (final f in p.faces) {
    b.face(
      f.vertices
          .map(
            (v) => V3(
              x + v.x * s,
              y + (v.y * math.cos(angle) - v.z * math.sin(angle)) * s,
              z + (v.y * math.sin(angle) + v.z * math.cos(angle)) * s,
            ),
          )
          .toList(),
      f.color,
      id: id,
    );
  }
}

void _clinicalCross(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double s,
  Color c,
) {
  b.box(x - .25 * s, y, z - .055 * s, .50 * s, .04 * s, .11 * s, c, id: id);
  b.box(x - .055 * s, y, z - .25 * s, .11 * s, .04 * s, .50 * s, c, id: id);
}

void _clinicalAlert(
  MeshBuilder b,
  String id,
  double t, {
  double x = .94,
  double z = 1.63,
}) {
  final s = .70 + .12 * math.sin(t * math.pi);
  final p = [
    V3(x - .30 * s, .12, z - .22 * s),
    V3(x + .30 * s, .12, z - .22 * s),
    V3(x, .12, z + .32 * s),
  ];
  b.face(p, _goldH, id: id);
  b.face(p.reversed.toList(), _goldH, id: id);
  b.box(x - .021, .13, z - .035, .042, .035, .18, _dark, id: id);
  _ell(b, id, x, .16, z - .13, .028, .015, .028, _dark);
}

void _clinicalBandage(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double s = 1,
}) {
  b.box(
    x - .53 * s,
    y - .17 * s,
    z,
    1.06 * s,
    .34 * s,
    .045 * s,
    _body,
    id: id,
  );
  b.box(
    x - .19 * s,
    y - .15 * s,
    z + .045 * s,
    .38 * s,
    .30 * s,
    .030 * s,
    _white,
    id: id,
  );
  for (final q in [-1.0, 1.0])
    for (var i = 0; i < 4; i++) {
      {
        b.cylinder(
          x + q * (.25 + i * .065) * s,
          y,
          z + .045 * s,
          .012 * s,
          .006 * s,
          _dark,
          id: id,
          sides: 8,
        );
      }
    }
}

void _clinicalKit(MeshBuilder b, String id) {
  b.box(-.76, -.40, .05, 1.52, .80, .81, _white, id: id);
  b.box(-.77, -.41, .81, 1.54, .82, .10, _blueH, id: id);
  _clinicalCross(b, id, 0, .411, .45, 1, _symTeal);
  for (final x in [-.26, .26]) {
    b.box(x - .045, -.06, .91, .09, .12, .17, _dark, id: id);
  }
  b.box(-.30, -.06, 1.08, .60, .12, .075, _dark, id: id);
}

void _clinicalTape(
  MeshBuilder b,
  String id,
  Color c, {
  double r = .51,
  double h = .28,
  double wall = .19,
}) {
  b.vessel(0, 0, .05, r, h, c, _white, id: id, wall: wall, sides: 40);
  b.box(.35, -.09, .05, .68, .18, .035, c, id: id);
}

void _clinicalStethoscope(
  MeshBuilder b,
  String id,
  double x,
  double z, {
  double s = 1,
}) {
  final p = MeshBuilder();
  for (var i = 0; i < 24; i++) {
    V3 pt(int k) {
      final a = math.pi + k * math.pi / 24;
      return V3(.43 * math.cos(a), 0, 1.02 + .46 * math.sin(a));
    }

    _rod(p, id, pt(i), pt(i + 1), .037, _dark);
  }
  for (final q in [-1.0, 1.0]) {
    _rod(p, id, V3(q * .43, 0, 1.02), V3(q * .31, 0, 1.48), .029, _silverH);
    _ell(p, id, q * .31, 0, 1.49, .075, .055, .06, _dark);
  }
  _tube(
    p,
    id,
    const [V3(0, 0, .56), V3(0, 0, .26), V3(.36, 0, .20), V3(.64, 0, .28)],
    .036,
    _dark,
  );
  _rod(p, id, const V3(.64, 0, .28), const V3(.64, .09, .28), .16, _silverH);
  _clinicalPlace(b, p, id, x, 0, z, s: s);
}

void _clinicalTable(MeshBuilder b, String id, {double x = 0, double z = 0}) {
  b.box(x - .78, -.39, z + .11, 1.56, .78, .50, _silverH, id: id);
  b.box(x - .82, -.43, z + .61, 1.64, .86, .13, _blueH, id: id);
  b.box(x - .82, -.43, z + .74, .53, .86, .09, _white, id: id);
}

void _clinicalCard(MeshBuilder b, String id, bool form) {
  b.box(-.59, -.055, .04, 1.18, .11, form ? 1.45 : .76, _white, id: id);
  b.box(-.54, .059, form ? 1.23 : .59, 1.08, .017, .14, _blueH, id: id);
  for (var i = 0; i < (form ? 8 : 3); i++) {
    final z = .15 + i * .12;
    b.box(-.47, .061, z, form ? .88 : .78, .012, .023, _grayAnatomy, id: id);
    if (form) b.box(-.49, .075, z, .06, .012, .06, _silverH, id: id);
  }
}

void _clinicalDoctor(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double s = .62,
  int role = 0,
}) {
  final p = MeshBuilder();
  _symBust(p, id);
  final coat = role == 1
      ? _mintH
      : role == 2
      ? _blueH
      : _white;
  for (final f in p.faces) {
    b.face(
      f.vertices.map((v) => V3(x + v.x * s, y + v.y * s, z + v.z * s)).toList(),
      f.color == _cloth ? coat : f.color,
      id: id,
    );
  }
  b.box(
    x - .22 * s,
    y + .27 * s,
    z + .40 * s,
    .24 * s,
    .025,
    .11 * s,
    _dark,
    id: id,
  );
  if (role == 0) {
    _clinicalStethoscope(b, id, x + .10 * s, z + .18 * s, s: .31 * s);
  }
}

void _clinicalChair(MeshBuilder b, String id, double x, double y) {
  b.box(x - .29, y - .25, .38, .58, .50, .08, _blueH, id: id);
  b.box(x - .29, y - .29, .46, .58, .08, .55, _blueH, id: id);
  for (final q in [-1.0, 1.0])
    for (final r in [-1.0, 1.0]) {
      {
        _rod(
          b,
          id,
          V3(x + q * .24, y + r * .20, .05),
          V3(x + q * .24, y + r * .20, .38),
          .025,
          _silverH,
        );
      }
    }
}

void _clinicalSyringe(
  MeshBuilder b,
  String id, {
  double x = 0,
  double y = 0,
  double z = .05,
  double s = 1,
}) {
  // Capped training-object silhouette; no exposed needle or injection procedure.
  b.cylinder(x, y, z + .19 * s, .13 * s, .76 * s, _silverH, id: id, sides: 24);
  b.cylinder(
    x,
    y,
    z + .95 * s,
    .13 * s,
    .16 * s,
    _blueH,
    id: id,
    sides: 24,
    topRadius: .06 * s,
  );
  b.cylinder(x, y, z + 1.11 * s, .08 * s, .33 * s, _white, id: id, sides: 20);
  b.cylinder(x, y, z + .12 * s, .23 * s, .07 * s, _white, id: id, sides: 24);
  b.cylinder(x, y, z + .04 * s, .065 * s, .10 * s, _dark, id: id, sides: 20);
  for (var i = 0; i < 7; i++) {
    b.box(
      x - .07 * s,
      y + .13 * s,
      z + (.30 + i * .08) * s,
      .12 * s,
      .012 * s,
      .016 * s,
      _dark,
      id: id,
    );
  }
}

void _clinicalTooth(
  MeshBuilder b,
  String id, {
  double x = 0,
  double z = .05,
  double s = 1,
  bool filling = false,
}) {
  _ell(b, id, x, 0, z + .62 * s, .39 * s, .31 * s, .27 * s, _bone);
  for (final q in [-1.0, 1.0]) {
    _rod(
      b,
      id,
      V3(x + q * .17 * s, 0, z + .46 * s),
      V3(x + q * .20 * s, 0, z + .09 * s),
      .11 * s,
      _bone,
    );
  }
  if (filling) {
    _ell(b, id, x, .02, z + .88 * s, .15 * s, .14 * s, .035 * s, _silverH);
  }
}

void _clinicalEmergency(MeshBuilder b, String id, double t) {
  final c = id.split('_').last;
  final p = MeshBuilder();
  if (c == '0B' || c == '0C') {
    _figure(p, id, 0);
    _clinicalPlace(b, p, id, 0, .76, .38, s: .67, angle: math.pi / 2);
    b.box(-.70, -1.36, .05, 1.40, 2.30, .07, _silverH, id: id);
    if (c == '0C') _clinicalDoctor(b, id, .82, .03, .06, s: .53, role: 1);
  } else if (c == '0A') {
    _symBust(b, id);
    _clinicalBandage(b, id, -.30, .30, .30, s: .58);
  } else if (c == '0D') {
    _symBust(b, id);
    _symArm(
      b,
      id,
      const V3(.50, 0, .64),
      const V3(.62, .20, .40),
      const V3(-.12, .30, .60),
    );
    _symPulse(b, id, -.18, .32, .62, s: .70);
  } else if (c == '0E') {
    _head(b, id, 0);
    for (final q in [-1.0, 1.0]) {
      _ell(b, id, q * .25, .28, .98, .10, .05, .09, _symPink);
    }
  } else if (c == '0F') {
    _symBust(b, id);
    b.face(
      [
        const V3(-.92, .10, 1.56),
        const V3(-1.12, .10, 1.04),
        const V3(-.87, .10, 1.04),
        const V3(-.98, .10, .62),
        const V3(-.58, .10, 1.19),
        const V3(-.82, .10, 1.19),
      ],
      _goldH,
      id: id,
    );
  } else if (c == '0G') {
    _hand(b, id, 0, z: .70, s: 1.1);
    for (var i = 0; i < 4; i++) {
      _ell(b, id, -.20 + i * .14, .01, 1.30, .058, .063, .08, _blueH);
    }
  } else if (c == '0H') {
    _symSkin(b, id, 4);
    _clinicalBandage(b, id, .50, .16, .19, s: .43);
  } else if (c == '0J' || c == '0K') {
    _symBust(
      b,
      id,
    ); // Emergency context only: no substance, consumption or dose.
    b.box(-.87, .06, .12, .37, .24, .42, _white, id: id);
    _clinicalCross(b, id, -.685, .31, .32, .51, _symTeal);
    if (c == '0K') _clinicalDoctor(b, id, -.78, -.36, .45, s: .48, role: 1);
  } else if (c == '0L') {
    _symBust(b, id);
    for (final q in [-1.0, 1.0]) {
      _symArm(
        b,
        id,
        V3(q * .50, 0, .64),
        V3(q * .64, .22, .79),
        V3(q * .10, .32, .82),
      );
    }
  }
  _clinicalAlert(b, id, t);
}

MeshBuilder _clinical(String id, double t) {
  final b = MeshBuilder(), wave = math.sin(t * math.pi);
  if (emergencyIds.contains(id)) {
    _clinicalEmergency(b, id, t);
    return b;
  }
  switch (id) {
    case 't062_01':
      _clinicalKit(b, id);
      break;
    case 't062_02':
      for (final q in [-1.0, 1.0]) {
        _rod(b, id, V3(q * .035, 0, .05), V3(q * .15, 0, 1.25), .045, _silverH);
      }
      _rod(
        b,
        id,
        const V3(-.15, 0, 1.25),
        const V3(.15, 0, 1.25),
        .04,
        _silverH,
      );
      break;
    case 't062_03':
      _clinicalBandage(b, id, 0, 0, .05, s: 1.4);
      break;
    case 't062_04':
      b.box(-.53, -.42, .05, 1.06, .84, .065, _white, id: id);
      for (var i = 0; i < 9; i++)
        for (var j = 0; j < 7; j++) {
          {
            b.box(
              -.48 + i * .11,
              -.36 + j * .11,
              .12,
              .065,
              .065,
              .006,
              _silverH,
              id: id,
            );
          }
        }
      b.box(-.63, -.49, .02, 1.26, .98, .025, _blueH, id: id);
      break;
    case 't062_05':
      _clinicalTape(b, id, _white);
      break;
    case 't062_06':
      _clinicalTape(b, id, _bone, r: .42, h: .48, wall: .15);
      for (var i = 0; i < 7; i++) {
        b.box(-.40 + i * .11, -.29, .54, .055, .58, .015, _white, id: id);
      }
      break;
    case 't062_07':
      _carePaper(b, id, 0);
      _clinicalCross(b, id, 0, .12, .98, .65, _symTeal);
      break;
    case 't062_08':
      _hBottle(b, id, _woodCare, r: .35, h: 1.06, cap: 3);
      break;
    case 't062_09':
      _hTube(b, id, _white, label: _mintH);
      break;
    case 't062_010':
      _hTube(b, id, _blueH, label: _white);
      break;
    case 't062_011':
      _rod(b, id, const V3(0, 0, .10), const V3(0, 0, 1.35), .17, _body);
      for (final x in [-.23, .23]) {
        b.box(x - .05, -.16, .15, .10, .32, 1.18, _woodCare, id: id);
      }
      for (final z in [.30, .68, 1.07]) {
        b.vessel(
          0,
          0,
          z,
          .27,
          .10,
          _white,
          _white,
          id: id,
          wall: .045,
          sides: 24,
        );
      }
      break;
    case 't062_012':
      _clinicalTape(b, id, _body, r: .47, h: .52, wall: .19);
      break;
    case 't062_013':
      _ell(b, id, 0, 0, .22, .62, .45, .20, _blueH);
      b.cylinder(0, -.06, .40, .16, .13, _white, id: id, sides: 24);
      for (var i = 0; i < 6; i++) {
        _rod(
          b,
          id,
          V3(-.43 + i * .15, .22, .35),
          V3(-.43 + i * .15, .34, .30),
          .015,
          _white,
        );
      }
      break;
    case 't062_014':
      _careRing(b, id, 0, 0, .57, .50, .48, .063, _silverH);
      b.box(-.26, .06, .93, .52, .10, .20, _white, id: id);
      _clinicalCross(b, id, 0, .17, 1.03, .32, _symTeal);
      break;
    case 't062_015':
      _ell(b, id, 0, 0, .24, .62, .35, .15, _body);
      for (var i = 0; i < 5; i++) {
        final x = -.28 + i * .14;
        _rod(b, id, V3(x, -.09, .39), V3(x + .06, .09, .39), .019, _dark);
      }
      break;
    case 't062_016':
    case 't062_017':
    case 't062_018':
      // Training mannequin and aid-related context, no procedural steps.
      final p = MeshBuilder();
      _symBust(p, id);
      _clinicalPlace(b, p, id, 0, .55, .45, s: .76, angle: math.pi / 2);
      b.box(-.67, -.90, .04, 1.34, 1.68, .10, _blueH, id: id);
      if (id == 't062_016') {
        b.vessel(
          .65,
          .05,
          .14,
          .23,
          .11,
          _white,
          _white,
          id: id,
          wall: .04,
          sides: 28,
        );
      }
      if (id == 't062_017') {
        b.box(.67, -.35, .05, .61, .50, .25, _white, id: id);
        _clinicalCross(b, id, .975, .151, .18, .40, _symTeal);
      }
      if (id == 't062_018') {
        _clinicalDoctor(b, id, .85, -.04, .10, s: .57, role: 1);
        _clinicalAlert(b, id, .5, x: .88, z: 1.48);
      }
      break;
    case 't063_01':
      for (final x in [-.70, 0.0, .70]) {
        _clinicalChair(b, id, x, 0);
      }
      b.box(-.97, -.58, .05, 1.94, .12, 1.45, _white, id: id);
      b.box(-.31, -.45, 1.11, .62, .025, .17, _blueH, id: id);
      break;
    case 't063_02':
      b.box(-.83, .10, .04, 1.66, .61, .73, _cloth, id: id);
      b.box(-.86, .06, .77, 1.72, .69, .08, _white, id: id);
      _clinicalDoctor(b, id, 0, -.30, .39, s: .62, role: 2);
      b.box(.38, .23, .85, .38, .20, .29, _dark, id: id);
      break;
    case 't063_03':
      _clinicalChair(b, id, 0, 0);
      _clinicalDoctor(b, id, 0, .07, .40, s: .74, role: 2);
      break;
    case 't063_04':
      _clinicalCard(b, id, false);
      break;
    case 't063_05':
      _clinicalCard(b, id, true);
      break;
    case 't063_06':
      _clinicalDoctor(b, id, 0, 0, .04, s: 1.0);
      break;
    case 't063_07':
      b.box(-.44, -.35, .04, .88, .70, .12, _silverH, id: id);
      _rod(
        b,
        id,
        const V3(0, -.25, .15),
        const V3(0, -.25, 1.32),
        .055,
        _silverH,
      );
      _conditionGauge(b, id, 0, -.25, 1.38);
      break;
    case 't063_08':
      _clinicalStethoscope(b, id, 0, .05);
      break;
    case 't063_09':
      _clinicalTable(b, id, x: .32);
      b.box(-.95, -.36, .04, .46, .60, 1.22, _white, id: id);
      _clinicalStethoscope(b, id, -.72, .62, s: .34);
      break;
    case 't063_010':
      _clinicalDoctor(b, id, 0, 0, .04, s: 1.0, role: 1);
      break;
    case 't063_011':
      b.box(-.55, -.055, .04, 1.10, .11, 1.62, _white, id: id);
      for (var row = 0; row < 5; row++)
        for (var k = 0; k <= row; k++) {
          final s = .19 / (1 + row * .27),
              x = (k - row * .5) * s * 2.0,
              z = 1.39 - row * .25;
          b.box(x - s * .40, .058, z, s * .18, .018, s, _dark, id: id);
          for (var j = 0; j < 3; j++) {
            b.box(
              x - s * .40,
              .058,
              z + j * s * .42,
              s * .80,
              .018,
              s * .16,
              _dark,
              id: id,
            );
          }
        }
      break;
    case 't063_012':
      _conditionGauge(b, id, .35, 0, .86);
      b.box(-.60, -.24, .04, .56, .48, .24, _blueH, id: id);
      _tube(
        b,
        id,
        const [V3(-.04, .06, .22), V3(.35, .10, .22), V3(.35, .10, .54)],
        .032,
        _dark,
      );
      break;
    case 't063_013':
      _clinicalTable(b, id);
      break;
    case 't063_014':
      _clinicalSyringe(b, id);
      break;
    case 't063_015':
      _symThermometer(b, id);
      break;
    case 't063_016':
      _clinicalDoctor(b, id, -.63, 0, .04, s: .73, role: 1);
      _clinicalTooth(b, id, x: .54, s: .73);
      _rod(
        b,
        id,
        const V3(.27, .25, .18),
        const V3(.80, .25, .86),
        .033,
        _silverH,
      );
      break;
    case 't063_019':
      _clinicalDoctor(b, id, -.63, 0, .04, s: .73, role: 2);
      b.box(.10, -.30, .35, .86, .60, .07, _silverH, id: id);
      _clinicalSyringe(b, id, x: .36, y: .10, z: .42, s: .40);
      _clinicalTooth(b, id, x: .75, z: .42, s: .40);
      break;
    case 't063_022':
      _clinicalTooth(b, id, filling: true);
      break;
    case 't064_0A':
      _clinicalCard(b, id, true);
      _ell(b, id, .86, .11, .64 + .13 * wave, .22, .14, .31, _dark);
      _hHand(b, id, V3(.86, .18, .61 + .13 * wave));
      break;
    case 't064_0C':
      _symBust(b, id);
      _symThermometer(b, id);
      _clinicalDoctor(b, id, -.80, -.30, .05, s: .58, role: 1);
      _clinicalAlert(b, id, t, x: .85, z: 1.60);
      break;
    case 't064_0D':
      _symBust(b, id);
      _clinicalStethoscope(b, id, .86, .08, s: .75);
      _clinicalDoctor(b, id, -.82, -.35, .08, s: .58);
      _clinicalAlert(b, id, t, x: .86, z: 1.63);
      break;
    case 't064_0E':
    case 't064_0F':
      _head(b, id, id == 't064_0F' ? 27 : 0, z: 1.18);
      _clinicalDoctor(b, id, -.83, -.25, .05, s: .58);
      final z = id == 't064_0F' ? 1.28 : .95;
      _ell(b, id, .53, .39, z, .10 + .02 * wave, .06, .08, _goldH);
      break;
    case 't064_0G':
    case 't064_0J':
      _clinicalDoctor(b, id, -.72, 0, .05, s: .70, role: 1);
      _clinicalTable(b, id, x: .42);
      _clinicalSyringe(b, id, x: .70, y: .18, z: .74, s: .48);
      if (id == 't064_0G') {
        b.cylinder(.35, .12, .75, .09, .35, _blueH, id: id, sides: 24);
      } else {
        _clinicalTooth(b, id, x: .20, z: .74, s: .36);
      }
      _clinicalAlert(b, id, t, x: .85, z: 1.65);
      break;
    case 't064_0H':
      _clinicalTable(b, id);
      b.box(-.47, -.48, 1.15, .94, .14, .70, _dark, id: id);
      final p = MeshBuilder();
      _skeletonSpine(p, id, count: 9, s: .70);
      _clinicalPlace(b, p, id, 0, -.31, 1.19, s: .62);
      _clinicalAlert(b, id, t, x: .86, z: 1.60);
      break;
    case 't064_0K':
      _clinicalTooth(b, id, x: .35, filling: true);
      _clinicalDoctor(b, id, -.75, -.22, .06, s: .68, role: 2);
      _ell(b, id, .90, .16, .58 + .09 * wave, .12, .12, .20, _silverH);
      break;
  }
  return b;
}

String? clinicalStudyNote(String id) => clinicalIds.contains(id)
    ? 'Vocabulary context only, not first-aid, diagnostic or treatment instructions. In a medical emergency seek local emergency assistance.'
    : null;

/// Original hospital vocabulary. Roles are illustrated by contextual equipment,
/// not inferred from a person's appearance, uniform or gender.
const hospitalIds = <String>{
  't065_01',
  't065_02',
  't065_03',
  't065_04',
  't065_05',
  't065_06',
  't065_07',
  't065_08',
  't065_09',
  't065_010',
  't065_011',
  't065_012',
  't065_013',
  't065_014',
  't065_015',
  't065_016',
  't065_017',
  't065_118',
  't065_119',
  't065_120',
  't065_121',
  't065_122',
  't065_123',
  't065_124',
  't065_125',
  't065_127',
  't065_129',
  't065_131',
  't065_132',
  't065_133',
  't065_134',
  't065_135',
};
List<MeshFace> hospitalFaces(String id) => hospitalIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_hospital(id).faces),
      )
    : const [];
void _hospitalBed(MeshBuilder b, String id, {bool operating = false}) {
  for (final x in [-.74, .74])
    for (final y in [-.38, .38]) {
      _rod(b, id, V3(x, y, .15), V3(x, y, .62), .05, _silverH);
      _rod(b, id, V3(x - .04, y, .10), V3(x + .04, y, .10), .08, _dark);
    }
  b.box(-.90, -.45, .59, 1.80, .90, .10, _silverH, id: id);
  b.box(-.87, -.42, .69, 1.74, .84, .15, operating ? _blueH : _white, id: id);
  if (!operating) {
    _ell(b, id, -.57, 0, .89, .26, .34, .09, _white);
    b.box(-.28, -.40, .84, 1.12, .80, .045, _blueH, id: id);
    for (final y in [-.46, .46]) {
      for (final x in [-.35, .65]) {
        _rod(b, id, V3(x, y, .69), V3(x, y, 1.13), .030, _silverH);
      }
      _rod(b, id, V3(-.35, y, 1.13), V3(.65, y, 1.13), .033, _silverH);
    }
    b.box(-.94, -.46, .61, .08, .92, .62, _white, id: id);
  } else {
    b.box(-.23, -.27, .15, .46, .54, .44, _grayAnatomy, id: id);
    b.box(-.82, -.40, .85, .51, .80, .08, _mintH, id: id);
  }
}

void _hospitalMonitor(
  MeshBuilder b,
  String id, {
  double x = 0,
  double z = .05,
  double s = 1,
}) {
  b.box(x - .60 * s, -.23 * s, z, 1.20 * s, .46 * s, .90 * s, _dark, id: id);
  b.box(
    x - .51 * s,
    .235 * s,
    z + .13 * s,
    1.02 * s,
    .022 * s,
    .66 * s,
    _grayAnatomy,
    id: id,
  );
  final pts = [
    for (final (dx, h) in [
      (-.44, .35),
      (-.27, .35),
      (-.19, .47),
      (-.11, .26),
      (-.02, .65),
      (.07, .35),
      (.24, .35),
      (.31, .43),
      (.40, .35),
    ])
      V3(x + dx * s, .265 * s, z + h * s),
  ];
  _tube(b, id, pts, .013 * s, _mintH);
  for (var i = 0; i < 3; i++) {
    b.cylinder(
      x + (-.18 + i * .18) * s,
      0,
      z + .90 * s,
      .043 * s,
      .025 * s,
      _goldH,
      id: id,
      sides: 16,
    );
  }
}

void _hospitalIV(
  MeshBuilder b,
  String id, {
  double x = 0,
  double z = 0,
  double s = 1,
}) {
  _rod(
    b,
    id,
    V3(x, 0, z + .14 * s),
    V3(x, 0, z + 1.86 * s),
    .033 * s,
    _silverH,
  );
  for (var i = 0; i < 4; i++) {
    final a = i * math.pi / 2;
    _rod(
      b,
      id,
      V3(x, 0, z + .14 * s),
      V3(x + .39 * s * math.cos(a), .39 * s * math.sin(a), z + .07 * s),
      .034 * s,
      _silverH,
    );
  }
  _rod(
    b,
    id,
    V3(x - .28 * s, 0, z + 1.85 * s),
    V3(x + .28 * s, 0, z + 1.85 * s),
    .027 * s,
    _silverH,
  );
  _ell(b, id, x + .19 * s, 0, z + 1.49 * s, .15 * s, .08 * s, .29 * s, _blueH);
  b.box(
    x + .10 * s,
    .08 * s,
    z + 1.39 * s,
    .18 * s,
    .015 * s,
    .15 * s,
    _white,
    id: id,
  );
  _tube(
    b,
    id,
    [
      V3(x + .19 * s, 0, z + 1.20 * s),
      V3(x + .32 * s, 0, z + .88 * s),
      V3(x + .55 * s, .12 * s, z + .55 * s),
    ],
    .016 * s,
    _silverH,
  );
}

void _hospitalTray(MeshBuilder b, String id) {
  b.box(-.64, -.38, .05, 1.28, .76, .06, _silverH, id: id);
  for (final x in [-.64, .59]) {
    b.box(x, -.38, .11, .05, .76, .10, _grayAnatomy, id: id);
  }
  for (final y in [-.38, .33]) {
    b.box(-.59, y, .11, 1.18, .05, .10, _grayAnatomy, id: id);
  }
  for (var i = 0; i < 3; i++) {
    final x = -.39 + i * .36;
    b.vessel(
      x,
      0,
      .11,
      .13,
      .20,
      _white,
      _white,
      id: id,
      wall: .025,
      sides: 20,
    );
  }
}

void _hospitalGown(MeshBuilder b, String id, bool surgery) {
  final c = surgery ? _mintH : _blueH;
  final outline = [
    const Offset(-.56, .04),
    const Offset(.56, .04),
    const Offset(.50, 1.03),
    const Offset(.80, .91),
    const Offset(.91, 1.22),
    const Offset(.40, 1.52),
    const Offset(.19, 1.50),
    const Offset(.10, 1.37),
    const Offset(-.10, 1.37),
    const Offset(-.19, 1.50),
    const Offset(-.40, 1.52),
    const Offset(-.91, 1.22),
    const Offset(-.80, .91),
    const Offset(-.50, 1.03),
  ];
  // Panels with garment depth; original silhouette rendered unoccupied.
  final low = outline.map((p) => V3(p.dx, -.10, p.dy)).toList(),
      high = outline.map((p) => V3(p.dx, .10, p.dy)).toList();
  b.face(low.reversed.toList(), c, id: id);
  b.face(high, c, id: id);
  for (var i = 0; i < low.length; i++) {
    final j = (i + 1) % low.length;
    b.face([low[i], low[j], high[j], high[i]], c, id: id);
  }
  for (var i = 0; i < 5; i++) {
    _rod(
      b,
      id,
      V3(-.39 + i * .19, .108, .08),
      V3(-.39 + i * .19, .108, .89),
      .009,
      _white,
    );
  }
  if (surgery) {
    _rod(
      b,
      id,
      const V3(-.55, .14, .81),
      const V3(.55, .14, .81),
      .027,
      _white,
    );
  } else
    for (final z in [.65, 1.02]) {
      {
        _rod(b, id, V3(-.11, -.13, z), V3(.11, -.13, z), .024, _white);
      }
    }
}

void _hospitalBlood(MeshBuilder b, String id, {bool lab = false}) {
  b.box(-.49, -.30, .05, .98, .60, .12, _white, id: id);
  for (var i = 0; i < 3; i++) {
    final x = -.29 + i * .29;
    b.cylinder(x, 0, .18, .105, .53, _silverH, id: id, sides: 24);
    b.cylinder(
      x,
      0,
      .71,
      .115,
      .12,
      [_blueH, _purpleH, _goldH][i],
      id: id,
      sides: 24,
    );
    b.box(x - .075, .11, .28, .15, .014, .24, _white, id: id);
  }
  if (lab) {
    _rod(b, id, const V3(.78, 0, .12), const V3(.78, 0, .91), .10, _dark);
    _rod(b, id, const V3(.78, 0, .91), const V3(.57, 0, 1.15), .12, _blueH);
    _rod(b, id, const V3(.57, 0, 1.15), const V3(.48, 0, 1.31), .06, _dark);
    b.box(.45, -.23, .52, .55, .46, .09, _silverH, id: id);
    b.box(.39, -.30, .05, .70, .60, .10, _dark, id: id);
  }
}

void _hospitalRole(MeshBuilder b, String id, int n) {
  _clinicalDoctor(
    b,
    id,
    -.65,
    0,
    .06,
    s: .76,
    role: (n == 8 || n == 16 || n == 129) ? 1 : 0,
  );
  final p = MeshBuilder();
  switch (n) {
    case 1: // Obstetric context: stylized prenatal scan display.
      b.box(.17, -.19, .46, .95, .38, .70, _dark, id: id);
      b.box(.25, .20, .55, .79, .018, .51, _grayAnatomy, id: id);
      _ell(b, id, .62, .226, .82, .19, .016, .17, _white);
      _ell(b, id, .69, .24, .66, .12, .012, .08, _white);
      break;
    case 2:
      _clinicalStethoscope(b, id, .64, .10, s: .72);
      _conditionGauge(b, id, .64, .10, 1.38);
      break;
    case 3:
      _hospitalMonitor(b, id, x: .65, z: .09, s: .85);
      _ell(b, id, .61, 0, 1.25, .24, .20, .28, _blood);
      break;
    case 4:
      _clinicalChair(b, id, .66, 0);
      _clinicalDoctor(b, id, .66, .02, .40, s: .46, role: 2);
      _ell(b, id, .92, .23, .54, .13, .12, .13, _goldH);
      break;
    case 5:
    case 8:
      b.box(.14, -.20, .35, 1.04, .40, .94, _dark, id: id);
      _skeletonSpine(p, id, count: n == 5 ? 10 : 7, s: .62);
      _clinicalPlace(b, p, id, .66, .24, .47, s: .66);
      if (n == 8) b.box(.20, -.31, .05, .92, .62, .21, _silverH, id: id);
      break;
    case 6:
      _clinicalChair(b, id, .66, 0);
      _clinicalDoctor(b, id, .66, .05, .40, s: .64, role: 2);
      b.box(-.05, .25, .45, .36, .26, .08, _woodCare, id: id);
      break;
    case 7:
      _careGlasses(p, id);
      _clinicalPlace(b, p, id, .66, .06, .46, s: .65);
      b.box(.28, -.20, .04, .76, .40, .17, _white, id: id);
      break;
    case 16:
      _hospitalBlood(p, id, lab: true);
      _clinicalPlace(b, p, id, .43, .06, .09, s: .64);
      break;
    case 118:
      _hospitalBed(p, id);
      _clinicalPlace(b, p, id, .64, .08, .06, s: .64);
      break;
    case 119:
      b.box(.30, -.15, .05, .60, .30, .90, _pinkH, id: id);
      _clinicalCross(b, id, .60, .16, .62, .60, _white);
      break;
    case 122:
      _clinicalStethoscope(b, id, .66, .08, s: .70);
      b.box(.34, .16, .04, .64, .22, .14, _blueH, id: id);
      break;
    case 124:
      _hospitalTray(p, id);
      _clinicalPlace(b, p, id, .62, 0, .16, s: .66);
      _symThermometer(p, id);
      break;
    case 125:
      b.vessel(
        .65,
        0,
        .08,
        .47,
        .13,
        _white,
        _white,
        id: id,
        wall: .04,
        sides: 28,
      );
      for (var i = 0; i < 5; i++) {
        final a = i * math.pi * 2 / 5;
        _ell(
          b,
          id,
          .65 + .24 * math.cos(a),
          .24 * math.sin(a),
          .25,
          .11,
          .11,
          .07,
          [_mintH, _goldH, _pinkH][i % 3],
        );
      }
      break;
    case 129:
      _hospitalTray(p, id);
      _clinicalPlace(b, p, id, .67, .04, .34, s: .64);
      _clinicalSyringe(b, id, x: .78, z: .45, s: .38);
      break;
    case 135:
      _hospitalMonitor(b, id, x: .68, z: .09, s: .70);
      _ell(b, id, .70, .05, 1.05, .23, .13, .19, _silverH);
      _tube(
        b,
        id,
        const [V3(.70, 0, .88), V3(.95, 0, .57), V3(1.02, .12, .22)],
        .043,
        _dark,
      );
      break;
  }
}

MeshBuilder _hospital(String id) {
  final b = MeshBuilder(), n = int.parse(id.split('_').last);
  if (n <= 8 || [16, 118, 119, 122, 124, 125, 129, 135].contains(n)) {
    _hospitalRole(b, id, n);
    return b;
  }
  switch (n) {
    case 9:
      _rod(
        b,
        id,
        const V3(-.48, 0, .10),
        const V3(-.48, 0, 1.11),
        .055,
        _silverH,
      );
      b.box(-.57, -.42, 1.10, 1.29, .84, .10, _woodCare, id: id);
      b.box(-.56, -.37, .05, 1.10, .12, .10, _silverH, id: id);
      for (final x in [-.47, .46]) {
        _rod(b, id, V3(x, -.36, .10), V3(x, .34, .10), .04, _silverH);
      }
      break;
    case 10:
      b.box(-.29, -.16, .05, .58, .32, .89, _white, id: id);
      _rod(b, id, const V3(0, .162, .58), const V3(0, .20, .58), .18, _goldH);
      _tube(
        b,
        id,
        const [
          V3(0, 0, .05),
          V3(.03, 0, .01),
          V3(.49, .15, .03),
          V3(.62, .24, .40),
        ],
        .024,
        _dark,
      );
      break;
    case 11:
      _hospitalBed(b, id);
      break;
    case 12:
      b.box(-.27, -.12, .05, .54, .24, 1.32, _white, id: id);
      for (var j = 0; j < 4; j++)
        for (final x in [-.12, .12]) {
          {
            _rod(
              b,
              id,
              V3(x, .12, .30 + j * .23),
              V3(x, .15, .30 + j * .23),
              .085,
              _blueH,
            );
          }
        }
      _tube(
        b,
        id,
        const [V3(0, 0, .05), V3(.15, 0, .01), V3(.53, .12, .04)],
        .021,
        _dark,
      );
      break;
    case 13:
      _ell(b, id, 0, 0, .19, .66, .46, .16, _silverH);
      b.vessel(
        0,
        .07,
        .26,
        .36,
        .12,
        _silverH,
        _dark,
        id: id,
        wall: .04,
        sides: 32,
      );
      b.box(-.25, -.48, .08, .50, .27, .11, _silverH, id: id);
      break;
    case 14:
      b.box(-.45, -.36, .05, .90, .72, 1.03, _goldH, id: id);
      b.box(-.48, -.39, 1.08, .96, .78, .13, _dark, id: id);
      b.box(-.25, -.17, 1.21, .50, .34, .06, _grayAnatomy, id: id);
      _clinicalCross(b, id, 0, .37, .62, .65, _dark);
      break;
    case 15:
      _hospitalGown(b, id, false);
      break;
    case 17:
      _hospitalBlood(b, id);
      break;
    case 120:
      _clinicalCard(b, id, true);
      b.box(-.62, -.12, .02, 1.24, .08, 1.48, _blueH, id: id);
      b.box(-.18, .08, 1.49, .36, .08, .10, _silverH, id: id);
      break;
    case 121:
      _hospitalMonitor(b, id);
      break;
    case 123:
      _hospitalTray(b, id);
      break;
    case 127:
      _hospitalIV(b, id);
      break;
    case 131:
      _ell(b, id, 0, 0, .49, .58, .51, .38, _mintH);
      b.vessel(
        0,
        0,
        .14,
        .52,
        .10,
        _mintH,
        _white,
        id: id,
        wall: .045,
        sides: 32,
      );
      for (var i = 0; i < 24; i++) {
        final q = i * math.pi / 12;
        _rod(
          b,
          id,
          V3(.52 * math.cos(q), .47 * math.sin(q), .17),
          V3(.55 * math.cos(q), .49 * math.sin(q), .40),
          .012,
          _white,
        );
      }
      break;
    case 132:
      _hospitalGown(b, id, true);
      break;
    case 133:
      final p = MeshBuilder();
      _hand(p, id, 0, z: .65, s: .90);
      for (final x in [-.52, .52])
        for (final f in p.faces) {
          {
            b.face(
              f.vertices
                  .map(
                    (v) => V3(
                      x + (x < 0 ? v.x : -v.x) * .75,
                      v.y * .75,
                      v.z * .75,
                    ),
                  )
                  .toList(),
              _blueH,
              id: id,
            );
          }
        }
      break;
    case 134:
      _hospitalBed(b, id, operating: true);
      break;
  }
  return b;
}

String? hospitalStudyNote(String id) => hospitalIds.contains(id)
    ? 'Illustrative hospital vocabulary. Equipment and roles vary; this is not a clinical or procedural guide.'
    : null;
