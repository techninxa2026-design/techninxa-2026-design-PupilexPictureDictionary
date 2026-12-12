import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'mesh_world.dart';

/// Synthetic examples only: no personal information, usable government
/// identifiers, actual merchant data or copied reference artwork.
const personalMeshIds = <String>{
  't002_01',
  't002_02',
  't002_03',
  't002_04',
  't002_05',
  't002_06',
  't002_07',
  't002_08',
  't002_010',
  't002_011',
  't002_012',
  't002_013',
  't002_015',
  't002_016',
  't002_017',
  't002_018',
  't002_0A',
  't002_0C',
  't002_0D',
};
const shoppingMeshIds = <String>{
  't015_02',
  't015_03',
  't015_04',
  't015_05',
  't015_06',
  't015_07',
  't015_08',
  't015_09',
  't015_0F',
  't015_0G',
};
const _actions = {'t002_0A', 't002_0C', 't002_0D', 't015_0F', 't015_0G'};
bool hasRecordModel(String id) =>
    personalMeshIds.contains(id) || shoppingMeshIds.contains(id);
bool hasRecordAction(String id) => _actions.contains(id);
const _paper = Color(0xfff9f2df),
    _ink = Color(0xff364655),
    _teal = Color(0xff40978d),
    _blue = Color(0xff5087b9),
    _red = Color(0xffd1725d),
    _gold = Color(0xffe8bc58),
    _green = Color(0xff679665),
    _wood = Color(0xffb28a61),
    _steel = Color(0xffb2c3c9),
    _white = Color(0xfff4f5ef),
    _glass = Color(0xffa7d4de);
List<MeshFace> recordMeshFaces(String id, {double? phase}) {
  if (!hasRecordModel(id)) {
    return const [];
  }
  if (phase != null && hasRecordAction(id)) {
    return _build(id, phase.clamp(0.0, 1.0).toDouble()).faces;
  }
  return studyGeometryCache.putIfAbsent(
    id,
    () => List.unmodifiable(_build(id, 1).faces),
  );
}

const _glyphs = <String, List<String>>{
  'A': ['010', '101', '111', '101', '101'],
  'B': ['110', '101', '110', '101', '110'],
  'C': ['011', '100', '100', '100', '011'],
  'D': ['110', '101', '101', '101', '110'],
  'E': ['111', '100', '110', '100', '111'],
  'F': ['111', '100', '110', '100', '100'],
  'G': ['011', '100', '101', '101', '011'],
  'H': ['101', '101', '111', '101', '101'],
  'I': ['111', '010', '010', '010', '111'],
  'J': ['001', '001', '001', '101', '010'],
  'K': ['101', '101', '110', '101', '101'],
  'L': ['100', '100', '100', '100', '111'],
  'M': ['101', '111', '111', '101', '101'],
  'N': ['101', '111', '111', '111', '101'],
  'O': ['010', '101', '101', '101', '010'],
  'P': ['110', '101', '110', '100', '100'],
  'Q': ['010', '101', '101', '111', '011'],
  'R': ['110', '101', '110', '101', '101'],
  'S': ['011', '100', '010', '001', '110'],
  'T': ['111', '010', '010', '010', '010'],
  'U': ['101', '101', '101', '101', '111'],
  'V': ['101', '101', '101', '101', '010'],
  'W': ['101', '101', '111', '111', '101'],
  'X': ['101', '101', '010', '101', '101'],
  'Y': ['101', '101', '010', '010', '010'],
  'Z': ['111', '001', '010', '100', '111'],
  '0': ['111', '101', '101', '101', '111'],
  '1': ['010', '110', '010', '010', '111'],
  '2': ['110', '001', '010', '100', '111'],
  '3': ['110', '001', '010', '001', '110'],
  '4': ['101', '101', '111', '001', '001'],
  '5': ['111', '100', '110', '001', '110'],
  '6': ['011', '100', '110', '101', '010'],
  '7': ['111', '001', '010', '010', '010'],
  '8': ['111', '101', '111', '101', '111'],
  '9': ['111', '101', '111', '001', '110'],
  '-': ['000', '000', '111', '000', '000'],
  '.': ['000', '000', '000', '000', '010'],
  '/': ['001', '001', '010', '100', '100'],
  '%': ['101', '001', '010', '100', '101'],
  '+': ['000', '010', '111', '010', '000'],
  '=': ['000', '111', '000', '111', '000'],
  '*': ['000', '101', '010', '101', '000'],
};
void _text(
  MeshBuilder b,
  String id,
  String value,
  double x,
  double y,
  double z,
  double cell,
  Color c,
) {
  for (var k = 0; k < value.length; k++) {
    final p = _glyphs[value[k]];
    if (p == null) {
      continue;
    }
    for (var j = 0; j < p.length; j++) {
      for (var i = 0; i < p[j].length; i++) {
        if (p[j][i] == '1') {
          b.box(
            x + k * cell * 4 + i * cell,
            y + (p.length - 1 - j) * cell,
            z,
            cell * .89,
            cell * .89,
            .009,
            c,
            id: id,
          );
        }
      }
    }
  }
}

void _rod(
  MeshBuilder b,
  String id,
  V3 a,
  V3 z,
  double radius,
  Color c, {
  int sides = 8,
}) {
  final axis = (z - a).normal;
  if (axis.dot(axis) == 0) {
    return;
  }
  final u = axis
          .cross(axis.z.abs() > .8 ? const V3(1, 0, 0) : const V3(0, 0, 1))
          .normal,
      v = axis.cross(u).normal;
  List<V3> ring(V3 p) => [
    for (var i = 0; i < sides; i++)
      V3(
        p.x +
            radius *
                (u.x * math.cos(i * 2 * math.pi / sides) +
                    v.x * math.sin(i * 2 * math.pi / sides)),
        p.y +
            radius *
                (u.y * math.cos(i * 2 * math.pi / sides) +
                    v.y * math.sin(i * 2 * math.pi / sides)),
        p.z +
            radius *
                (u.z * math.cos(i * 2 * math.pi / sides) +
                    v.z * math.sin(i * 2 * math.pi / sides)),
      ),
  ];
  final p = ring(a), q = ring(z);
  b.face(p.reversed.toList(), c, id: id);
  b.face(q, c, id: id);
  for (var i = 0; i < sides; i++) {
    final j = (i + 1) % sides;
    b.face([p[i], p[j], q[j], q[i]], c, id: id);
  }
}

void _line(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double w,
  Color c,
) {
  b.box(x, y, z, w, .018, .009, c, id: id);
}

void _card(
  MeshBuilder b,
  String id, {
  String title = 'EXAMPLE',
  double w = 2.8,
  double d = 1.65,
}) {
  b.box(-w / 2, -d / 2, .04, w, d, .075, _paper, id: id);
  b.box(-w / 2, d / 2 - .29, .115, w, .29, .028, _teal, id: id);
  _text(b, id, title, -w / 2 + .10, d / 2 - .23, .145, .036, _white);
}

void _field(
  MeshBuilder b,
  String id,
  String label,
  String value,
  double x,
  double y, {
  double w = 2.55,
  bool focus = true,
}) {
  b.box(x, y, .118, w, .29, .018, focus ? _gold : _white, id: id);
  _text(b, id, label, x + .04, y + .19, .139, .016, _ink);
  _text(b, id, value, x + .04, y + .045, .139, .024, _ink);
}

void _form(MeshBuilder b, String id, String focus) {
  _card(b, id, title: 'SAMPLE FORM', d: 2.60);
  final fields = [
    ('FIRST', 'ALEX'),
    ('MIDDLE', 'Q'),
    ('LAST', 'EXAMPLE'),
    ('ADDRESS', 'DEMO STREET'),
    ('APT', 'B'),
    ('CITY', 'DEMO CITY'),
    ('STATE', 'DEMO REGION'),
  ];
  for (var i = 0; i < fields.length; i++) {
    final (k, v) = fields[i];
    _field(
      b,
      id,
      k,
      v,
      -1.27,
      .66 - i * .31,
      w: 2.54,
      focus: focus == k || focus == 'NAME' && i < 3,
    );
  }
}

void _pen(MeshBuilder b, String id, double x, double y, double z) {
  _rod(
    b,
    id,
    V3(x, y, z),
    V3(x + .42, y + .28, z + .42),
    .055,
    _blue,
    sides: 12,
  );
  _rod(b, id, V3(x - .07, y - .04, z - .06), V3(x, y, z), .022, _ink);
  _rod(
    b,
    id,
    V3(x + .42, y + .28, z + .42),
    V3(x + .47, y + .31, z + .48),
    .06,
    _steel,
  );
}

void _signature(MeshBuilder b, String id, double t) {
  const pts = [
    (-.82, -.03),
    (-.71, .12),
    (-.59, -.04),
    (-.48, .07),
    (-.35, -.05),
    (-.24, .04),
    (-.13, -.02),
    (-.03, .08),
    (.10, -.06),
    (.26, .03),
    (.43, -.02),
    (.66, .06),
  ];
  final segments = (t * (pts.length - 1)).floor();
  for (var i = 0; i < segments; i++) {
    final a = pts[i], z = pts[i + 1];
    _rod(b, id, V3(a.$1, a.$2, .158), V3(z.$1, z.$2, .158), .014, _ink);
  }
  if (t < 1 && segments < pts.length - 1) {
    final p = pts[segments];
    _pen(b, id, p.$1, p.$2, .23);
  }
}

void _phone(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double s = 1,
}) {
  b.box(x - .40 * s, y - .66 * s, z, .80 * s, 1.32 * s, .13 * s, _ink, id: id);
  b.box(
    x - .34 * s,
    y - .57 * s,
    z + .13 * s,
    .68 * s,
    1.14 * s,
    .022 * s,
    _glass,
    id: id,
  );
  for (var j = 0; j < 4; j++) {
    for (var i = 0; i < 3; i++) {
      b.box(
        x - .25 * s + i * .19 * s,
        y - .46 * s + j * .17 * s,
        z + .152 * s,
        .14 * s,
        .12 * s,
        .017 * s,
        _white,
        id: id,
      );
    }
  }
  b.box(
    x - .26 * s,
    y + .34 * s,
    z + .152 * s,
    .52 * s,
    .14 * s,
    .015 * s,
    _teal,
    id: id,
  );
}

void _personal(MeshBuilder b, String id, double t) {
  final n = int.tryParse(id.split('_').last);
  if (n != null && n >= 1 && n <= 8) {
    _form(
      b,
      id,
      ['NAME', 'FIRST', 'MIDDLE', 'LAST', 'ADDRESS', 'APT', 'CITY', 'STATE'][n -
          1],
    );
  } else if (n == 10 || n == 11) {
    _card(b, id, title: 'SAMPLE PHONE', d: 1.65);
    _phone(b, id, -.72, 0, .15, s: .80);
    _field(b, id, 'AREA CODE', 'XXX', -.18, .12, w: 1.43, focus: n == 10);
    _field(b, id, 'PHONE', 'XXX-XXXX', -.18, -.30, w: 1.43, focus: n == 11);
  } else if (n == 12 || n == 13) {
    _card(b, id, title: 'SAMPLE FORM');
    _text(b, id, 'SEX', -1.10, .30, .15, .060, _ink);
    for (var i = 0; i < 2; i++) {
      final y = -.04 - i * .34;
      b.box(
        -1.05,
        y,
        .14,
        .20,
        .20,
        .035,
        i == 0 && n == 13 ? _gold : _white,
        id: id,
      );
      _text(b, id, i == 0 ? 'MALE' : 'FEMALE', -.71, y, .15, .036, _ink);
      if (i == 0 && n == 13) {
        _text(b, id, 'X', -1.02, y + .025, .18, .034, _ink);
      }
    }
  } else if (n == 15) {
    _card(b, id, title: 'NOT A VALID ID');
    _field(b, id, 'SOCIAL SECURITY NO', 'XXX-XX-XXXX', -1.27, -.10);
    for (var i = 0; i < 3; i++) {
      _line(b, id, -1.12, -.25 - i * .12, .125, 1.80, _steel);
    }
  } else if (n == 16 || n == 17) {
    _card(b, id, title: 'SAMPLE BIRTH RECORD', d: 1.80);
    _field(b, id, 'DATE OF BIRTH', 'YYYY-MM-DD', -1.27, .10, focus: n == 16);
    _field(b, id, 'PLACE OF BIRTH', 'DEMO CITY', -1.27, -.34, focus: n == 17);
    if (n == 16) {
      b.box(.73, -.15, .155, .53, .72, .06, _white, id: id);
      b.box(.73, .41, .215, .53, .16, .023, _red, id: id);
      for (var i = 0; i < 9; i++) {
        b.box(
          .78 + (i % 3) * .14,
          -.06 + (i ~/ 3) * .14,
          .218,
          .10,
          .10,
          .013,
          _steel,
          id: id,
        );
      }
    } else {
      for (var i = 0; i < 3; i++) {
        final x = .67 + i * .20, h = .25 + (i % 2) * .25;
        b.box(x, -.22, .15, .16, .30, h, _blue, id: id);
        b.box(x + .035, .082, .23, .09, .012, .10, _glass, id: id);
      }
    }
  } else if (n == 18 || id == 't002_0D') {
    _card(b, id, title: 'SAMPLE SIGNATURE');
    _line(b, id, -1.10, -.16, .14, 2.20, _steel);
    _signature(b, id, n == 18 ? 1 : t);
    if (id == 't002_0D' && t == 1) {
      _pen(b, id, .70, -.58, .22);
    }
  } else if (id == 't002_0A') {
    _card(b, id, title: 'SPELL YOUR NAME');
    const letters = 'ALEX';
    for (var i = 0; i < letters.length; i++) {
      final x = -1.12 + i * .59;
      b.box(
        x,
        -.26,
        .14,
        .46,
        .51,
        .09,
        i < (t * 4).ceil() ? _gold : _white,
        id: id,
      );
      if (i < (t * 4).ceil()) {
        _text(b, id, letters[i], x + .11, -.16, .235, .064, _ink);
      }
    }
  } else if (id == 't002_0C') {
    _card(b, id, title: 'PRINT YOUR NAME');
    _line(b, id, -1.10, -.23, .14, 2.20, _steel);
    const value = 'ALEX';
    final count = (t * value.length).ceil().clamp(0, value.length).toInt();
    _text(b, id, value.substring(0, count), -.91, -.14, .15, .09, _ink);
    if (t < 1) {
      _pen(b, id, -.91 + count * .36, -.14, .24);
    }
  }
}

void _tag(
  MeshBuilder b,
  String id,
  String value, {
  double x = 0,
  double y = 0,
  double z = .15,
  Color c = _gold,
}) {
  b.box(x - .64, y - .32, z, 1.28, .64, .06, c, id: id);
  _text(b, id, value, x - .54, y - .15, z + .065, .063, _ink);
  b.cylinder(x + .53, y + .20, z + .065, .055, .018, _steel, id: id, sides: 12);
}

void _parcel(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  Color c = _wood,
}) {
  b.box(x - .42, y - .32, z, .84, .64, .68, c, id: id);
  b.box(x - .075, y - .32, z + .68, .15, .64, .025, _cream, id: id);
}

const _cream = Color(0xffe7d9bf);
void _barcode(MeshBuilder b, String id, double x, double y, double z) {
  b.box(x, y, z, 1.34, .64, .025, _white, id: id);
  // Stylized, intentionally invalid barcode; not usable for payment or stock.
  const bars = [1, 2, 1, 3, 1, 1, 2, 3, 2, 1, 2, 1, 3, 2, 1];
  var cursor = x + .07;
  for (final w in bars) {
    b.box(cursor, y + .13, z + .026, w * .025, .43, .012, _ink, id: id);
    cursor += (w + 1) * .025;
  }
  _text(b, id, 'DEMO', x + .40, y + .035, z + .026, .017, _ink);
}

void _receipt(MeshBuilder b, String id, int focus) {
  b.box(-.83, -1.02, .04, 1.66, 2.04, .045, _paper, id: id);
  _text(b, id, 'SAMPLE', -.62, .72, .09, .05, _ink);
  final rows = [
    ('ITEM', '20.00'),
    ('TAX', '2.00'),
    ('TOTAL', '22.00'),
    ('PAID', '30.00'),
    ('CHANGE', '8.00'),
  ];
  for (var i = 0; i < rows.length; i++) {
    final (k, v) = rows[i];
    final y = .38 - i * .27;
    if (i == focus) {
      b.box(-.76, y - .03, .086, 1.52, .24, .009, _gold, id: id);
    }
    _text(b, id, k, -.70, y, .10, .032, _ink);
    _text(b, id, v, .10, y, .10, .032, _ink);
  }
  _line(b, id, -.72, -.90, .09, 1.44, _steel);
}

void _cash(MeshBuilder b, String id, double x, double y, double z) {
  for (var i = 0; i < 3; i++) {
    b.box(
      x - .56 + i * .025,
      y - .26,
      z + i * .028,
      1.12,
      .52,
      .025,
      _green,
      id: id,
    );
    b.box(
      x - .49 + i * .025,
      y - .20,
      z + .025 + i * .028,
      .98,
      .40,
      .009,
      _cream,
      id: id,
    );
    b.cylinder(
      x + i * .025,
      y,
      z + .035 + i * .028,
      .12,
      .012,
      _teal,
      id: id,
      sides: 16,
    );
  }
  for (var i = 0; i < 3; i++) {
    b.cylinder(
      x + .43,
      y + .32,
      z + i * .05,
      .13,
      .045,
      _gold,
      id: id,
      sides: 20,
    );
  }
}

void _counter(MeshBuilder b, String id, double t, bool exchange) {
  b.box(-1.45, -.82, .04, 2.9, 1.64, .13, _steel, id: id);
  b.box(-1.37, -.20, .17, 2.74, .42, .85, _wood, id: id);
  b.box(-1.42, -.78, 1.02, 2.84, 1.56, .09, _paper, id: id);
  // Returning one parcel across the counter; exchange adds a different parcel
  // moving in the opposite direction. No rigid generic movement substitution.
  _parcel(b, id, -.70, -.63 + 1.16 * t, 1.12, c: _red);
  if (exchange) {
    _parcel(b, id, .72, .53 - 1.16 * t, 1.12, c: _blue);
  } else {
    _cash(b, id, .72, .49 - 1.12 * t, 1.12);
  }
  for (final x in [-.71, .71]) {
    final direction = x < 0 ? 1.0 : -1.0;
    for (var i = 0; i < 4; i++) {
      b.box(
        x - .045,
        -.64 + i * .35,
        .19,
        .09,
        .15,
        .025,
        x < 0 ? _red : _teal,
        id: id,
      );
    }
    final y = direction * .78;
    b.face(
      [
        V3(x - .13, y - direction * .17, .22),
        V3(x + .13, y - direction * .17, .22),
        V3(x, y, .22),
      ],
      x < 0 ? _red : _teal,
      id: id,
    );
  }
}

void _shopping(MeshBuilder b, String id, double t) {
  final n = int.tryParse(id.split('_').last);
  if (n == 2 || n == 3 || n == 6) {
    _parcel(b, id, -.56, .16, .05, c: _blue);
    _tag(
      b,
      id,
      n == 3 ? '12.00' : '20.00',
      x: .64,
      y: -.24,
      z: .06,
      c: n == 3 ? _red : _gold,
    );
    if (n == 3) {
      _tag(b, id, '20.00', x: .66, y: .46, z: .06, c: _steel);
    }
    if (n == 6) {
      _cash(b, id, .55, .44, .08);
    }
  } else if (n == 4) {
    _parcel(b, id, 0, 0, .04, c: _teal);
    _barcode(b, id, -.65, -.31, .75);
  } else if (n == 5 || n == 7 || n == 8 || n == 9) {
    _receipt(
      b,
      id,
      n == 7
          ? 1
          : n == 8
          ? 2
          : n == 9
          ? 4
          : -1,
    );
    if (n == 9) {
      _cash(b, id, 1.03, -.22, .05);
    }
  } else {
    _counter(b, id, t, id == 't015_0G');
  }
}

MeshBuilder _build(String id, double t) {
  final b = MeshBuilder();
  if (personalMeshIds.contains(id)) {
    _personal(b, id, t);
  } else if (shoppingMeshIds.contains(id)) {
    _shopping(b, id, t);
  }
  return b;
}
