import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'mesh_world.dart';

/// Offline study models for time, calendars and measurements. All dates and
/// clock readings are illustrative examples, not the current time.
const timeMeshIds = <String>{
  't012_01',
  't012_02',
  't012_03',
  't012_116',
  't012_117',
  't012_118',
  't012_119',
  't012_120',
  't012_121',
  't012_122',
  't012_123',
  't012_124',
  't012_125',
  't012_126',
  't012_127',
  't012_128',
  't012_129',
  't012_130',
  't012_131',
  't012_132',
  't012_133',
};
const calendarMeshIds = <String>{
  't013_02',
  't013_08',
  't013_09',
  't013_011',
  't013_012',
  't013_013',
  't013_014',
  't013_015',
  't013_019',
  't013_023',
  't013_024',
  't013_125',
  't013_126',
  't013_127',
  't013_130',
  't013_131',
  't013_132',
  't013_133',
  't013_134',
  't013_135',
  't013_136',
  't013_137',
  't013_138',
  't013_139',
  't013_140',
  't013_141',
  't013_142',
  't013_143',
  't013_144',
  't013_145',
  't013_146',
};
const measurementMeshIds = <String>{
  't011_11',
  't011_12',
  't011_17',
  't011_110',
  't011_111',
  't011_112',
  't011_113',
  't011_114',
  't011_115',
  't011_116',
  't011_117',
};
const _paper = Color(0xfffaf4e8),
    _ink = Color(0xff344657),
    _teal = Color(0xff398e89),
    _blue = Color(0xff5286bc),
    _red = Color(0xffcb725f),
    _yellow = Color(0xffedc15b),
    _green = Color(0xff528b61),
    _violet = Color(0xff8269ad),
    _wood = Color(0xffb88a5b),
    _steel = Color(0xffb4c4ca),
    _white = Color(0xfff4f7f3),
    _sky = Color(0xffa4d1dc),
    _night = Color(0xff263550);

bool hasTimeCalendarModel(String id) =>
    timeMeshIds.contains(id) ||
    calendarMeshIds.contains(id) ||
    measurementMeshIds.contains(id);
List<MeshFace> timeCalendarFaces(String id) => hasTimeCalendarModel(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_build(id).faces),
      )
    : const [];

void _line(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double a,
  double z,
  double length,
  Color c, {
  double w = .035,
}) {
  final dx = math.cos(a), dy = math.sin(a);
  final p = V3(x - dy * w / 2, y + dx * w / 2, z),
      q = V3(x + dy * w / 2, y - dx * w / 2, z);
  final r = V3(q.x + dx * length, q.y + dy * length, z),
      s = V3(p.x + dx * length, p.y + dy * length, z);
  b.face([q, r, s, p], c, id: id);
  b.face([p, s, r, q], c, id: id);
  b.face(
    [
      V3(p.x, p.y, z + .018),
      V3(q.x, q.y, z + .018),
      V3(r.x, r.y, z + .018),
      V3(s.x, s.y, z + .018),
    ],
    c,
    id: id,
  );
}

const _digits = <List<String>>[
  ['111', '101', '101', '101', '111'],
  ['010', '110', '010', '010', '111'],
  ['110', '001', '010', '100', '111'],
  ['110', '001', '010', '001', '110'],
  ['101', '101', '111', '001', '001'],
  ['111', '100', '110', '001', '110'],
  ['011', '100', '110', '101', '010'],
  ['111', '001', '010', '010', '010'],
  ['111', '101', '111', '101', '111'],
  ['111', '101', '111', '001', '110'],
];
const _letters = <String, List<String>>{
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
  '+': ['000', '010', '111', '010', '000'],
  '-': ['000', '000', '111', '000', '000'],
  ':': ['000', '010', '000', '010', '000'],
  '%': ['101', '001', '010', '100', '101'],
};
void _text(
  MeshBuilder b,
  String id,
  String text,
  double x,
  double y,
  double z,
  double cell,
  Color c,
) {
  final chars = text.split('');
  for (var k = 0; k < chars.length; k++) {
    final ch = chars[k], n = int.tryParse(ch);
    final p = n == null ? _letters[ch] : _digits[n];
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
            cell * .88,
            cell * .88,
            .012,
            c,
            id: id,
          );
        }
      }
    }
  }
}

void _clock(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double radius, {
  int hour = 12,
  int minute = 0,
  int second = 0,
  int? emphasize,
}) {
  b.cylinder(x, y, z, radius, .10, _ink, id: id, sides: 40);
  b.cylinder(x, y, z + .10, radius * .91, .045, _paper, id: id, sides: 40);
  for (var i = 0; i < 60; i++) {
    final a = math.pi / 2 - i * math.pi / 30, major = i % 5 == 0;
    _line(
      b,
      id,
      x + math.cos(a) * radius * .77,
      y + math.sin(a) * radius * .77,
      a,
      z + .15,
      radius * (major ? .10 : .05),
      _ink,
      w: major ? .035 : .013,
    );
  }
  for (final h in [
    (hour + minute / 60) * math.pi / 6,
    minute * math.pi / 30,
    second * math.pi / 30,
  ].asMap().entries) {
    final a = math.pi / 2 - h.value;
    final c = emphasize == h.key
        ? _red
        : h.key == 2
        ? _steel
        : _ink;
    _line(
      b,
      id,
      x,
      y,
      a,
      z + .17 + h.key * .01,
      radius * [.48, .70, .79][h.key],
      c,
      w: [.07, .04, .018][h.key] * radius,
    );
  }
  b.cylinder(x, y, z + .22, radius * .055, .018, _red, id: id, sides: 12);
}

void _card(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double w,
  double d, {
  Color band = _teal,
}) {
  b.box(x, y, z, w, d, .07, _paper, id: id);
  b.box(x, y + d - .19, z + .07, w, .19, .025, band, id: id);
}

void _calendar(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  int month = 0,
  int days = 31,
  int first = 0,
  Set<int> highlights = const {},
  String header = 'MONTH',
  double s = 1,
}) {
  final w = 2.35 * s, d = 1.78 * s;
  b.box(x, y, z, w, d, .075 * s, _paper, id: id);
  b.box(x, y + d - .27 * s, z + .075 * s, w, .27 * s, .025 * s, _teal, id: id);
  _text(
    b,
    id,
    month == 0 ? header : month.toString().padLeft(2, '0'),
    x + .12 * s,
    y + d - .21 * s,
    z + .105 * s,
    .039 * s,
    _white,
  );
  for (var i = 0; i < 7; i++) {
    _text(
      b,
      id,
      ['M', 'T', 'W', 'T', 'F', 'S', 'S'][i],
      x + .12 * s + i * .31 * s,
      y + d - .51 * s,
      z + .08 * s,
      .031 * s,
      _ink,
    );
  }
  for (var i = 0; i < days; i++) {
    final at = first + i, col = at % 7, row = at ~/ 7;
    final xx = x + .085 * s + col * .31 * s,
        yy = y + d - .79 * s - row * .186 * s;
    final marked = highlights.contains(i + 1);
    b.box(
      xx,
      yy,
      z + .076 * s,
      .275 * s,
      .156 * s,
      .018 * s,
      marked ? _yellow : _white,
      id: id,
    );
    _text(
      b,
      id,
      (i + 1).toString(),
      xx + .025 * s,
      yy + .03 * s,
      z + .096 * s,
      .022 * s,
      marked ? _ink : _teal,
    );
  }
  for (final xx in [x + .28 * s, x + w - .28 * s]) {
    b.cylinder(
      xx,
      y + d - .06 * s,
      z + .10 * s,
      .038 * s,
      .08 * s,
      _steel,
      id: id,
      sides: 12,
    );
  }
}

void _land(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z, {
  double w = 2.2,
  double d = 1.2,
  Color color = _green,
}) {
  b.box(x - w / 2, y - d / 2, z, w, d, .11, _wood, id: id);
  b.box(x - w / 2, y - d / 2, z + .11, w, d, .035, color, id: id);
}

void _tree(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  Color c, {
  double s = 1,
}) {
  b.cylinder(x, y, z, .065 * s, .45 * s, _wood, id: id, sides: 10);
  b.cylinder(
    x,
    y,
    z + .37 * s,
    .26 * s,
    .34 * s,
    c,
    id: id,
    sides: 12,
    topRadius: .10 * s,
  );
  b.cylinder(
    x,
    y,
    z + .60 * s,
    .21 * s,
    .29 * s,
    c,
    id: id,
    sides: 12,
    topRadius: .025 * s,
  );
}

void _house(MeshBuilder b, String id, double x, double y, double z) {
  b.box(x - .29, y - .23, z, .58, .46, .46, _paper, id: id);
  b.box(x - .08, y + .23, z, .16, .035, .29, _wood, id: id);
  b.box(x + .10, y + .232, z + .25, .13, .025, .12, _yellow, id: id);
  final a = V3(x - .33, y - .26, z + .46),
      d = V3(x + .33, y - .26, z + .46),
      e = V3(x - .33, y + .26, z + .46),
      f = V3(x + .33, y + .26, z + .46),
      p = V3(x, y - .26, z + .74),
      q = V3(x, y + .26, z + .74);
  b.face([a, p, q, e], _red, id: id);
  b.face([d, f, q, p], _red, id: id);
  b.face([a, d, p], _paper, id: id);
  b.face([e, q, f], _paper, id: id);
}

void _day(MeshBuilder b, String id, int n) {
  final night = n >= 120;
  _land(b, id, 0, -.22, 0, color: night ? _night : _green);
  _house(b, id, -.45, -.20, .145);
  _tree(b, id, .66, -.25, .145, night ? _blue : _green);
  final xx = n == 116
      ? -.85
      : n == 117
      ? 0.0
      : n == 118
      ? .4
      : .85;
  final height = n == 117
      ? 1.60
      : n == 118
      ? 1.34
      : n == 116 || n == 119
      ? .89
      : 1.22;
  b.box(-1.12, .38, .145, 2.24, .10, 1.75, night ? _night : _sky, id: id);
  b.cylinder(
    xx,
    .22,
    height,
    night ? .24 : .22,
    .10,
    night ? _white : _yellow,
    id: id,
    sides: 24,
  );
  if (night) {
    for (var i = 0; i < 7; i++) {
      b.box(
        -.91 + i * .28,
        .20,
        1.12 + (i % 3) * .23,
        .04,
        .04,
        .04,
        _white,
        id: id,
      );
    }
  }
}

void _zone(MeshBuilder b, String id, int n) {
  // Illustrative standard-time offsets, not real-time zones or a geographic map.
  final offsets = [-10.0, -9.0, -8.0, -7.0, -6.0, -5.0, -4.0, -3.5];
  final names = ['HST', 'AKST', 'PST', 'MST', 'CST', 'EST', 'AST', 'NST'];
  final i = n - 124, offset = offsets[i];
  _card(b, id, -1.38, -.82, 0, 2.76, 1.64, band: _blue);
  _clock(b, id, -.66, .04, .10, .58, hour: 12);
  final total = (12 + offset) * 60;
  _clock(
    b,
    id,
    .66,
    .04,
    .10,
    .58,
    hour: (total / 60).floor(),
    minute: total.toInt() % 60,
  );
  _text(b, id, 'UTC', -.94, .66, .105, .038, _white);
  _text(b, id, names[i], .25, .66, .105, .038, _white);
  _text(
    b,
    id,
    offset == -3.5 ? '-3:30' : offset.toInt().toString(),
    .23,
    -.71,
    .105,
    .045,
    _ink,
  );
}

void _time(MeshBuilder b, String id, int n) {
  if (n <= 3) {
    _clock(
      b,
      id,
      0,
      0,
      .05,
      .94,
      hour: n == 3 ? 1 : 12,
      minute: n == 2 ? 1 : 0,
      second: n == 1 ? 1 : 0,
      emphasize: 3 - n,
    );
    _text(
      b,
      id,
      n == 1
          ? '1 SEC'
          : n == 2
          ? '1 MIN'
          : '1 HR',
      -.58,
      -1.18,
      .05,
      .052,
      _teal,
    );
  } else if (n <= 121) {
    _day(b, id, n);
    _clock(
      b,
      id,
      .50,
      -.48,
      .17,
      .42,
      hour: {116: 7, 117: 12, 118: 3, 119: 6, 120: 9, 121: 12}[n]!,
    );
  } else if (n <= 123) {
    _card(b, id, -1.32, -.85, 0, 2.64, 1.70);
    _clock(b, id, -.65, 0, .10, .57, hour: 9);
    _clock(b, id, .65, 0, .10, .57, hour: n == 122 ? 8 : 10, minute: 30);
    _text(b, id, 'PLAN', -.99, .64, .105, .04, _white);
    _text(b, id, 'ACTUAL', .10, .64, .105, .04, _white);
  } else if (n <= 131) {
    _zone(b, id, n);
  } else {
    _card(b, id, -1.32, -.85, 0, 2.64, 1.70);
    _clock(b, id, -.65, 0, .10, .57, hour: 2);
    _clock(b, id, .65, 0, .10, .57, hour: n == 132 ? 2 : 3);
    _text(b, id, 'STD', -.96, .64, .105, .04, _white);
    _text(b, id, n == 132 ? 'STD' : 'DST', .35, .64, .105, .04, _white);
    _text(b, id, n == 132 ? '0 HR' : '+1 HR', .15, -.74, .10, .045, _ink);
  }
}

void _season(MeshBuilder b, String id, int n) {
  _land(
    b,
    id,
    0,
    0,
    0,
    color: n == 140
        ? _white
        : n == 139
        ? _wood
        : _green,
  );
  _tree(
    b,
    id,
    -.57,
    -.14,
    .145,
    n == 140
        ? _steel
        : n == 139
        ? _red
        : _green,
  );
  _house(b, id, .48, .12, .145);
  if (n == 137) {
    for (var i = 0; i < 7; i++) {
      final x = -.88 + i * .27, y = .38 + (i % 2) * .12;
      b.cylinder(x, y, .145, .018, .24, _green, id: id, sides: 8);
      b.cylinder(
        x,
        y,
        .37,
        .072,
        .07,
        i.isEven ? _red : _yellow,
        id: id,
        sides: 12,
      );
    }
  } else if (n == 138) {
    b.cylinder(.85, -.37, .145, .24, .045, _yellow, id: id);
    b.cylinder(.85, -.37, .19, .025, .65, _steel, id: id);
    b.cylinder(
      .85,
      -.37,
      .84,
      .37,
      .14,
      _red,
      id: id,
      sides: 20,
      topRadius: .02,
    );
  } else if (n == 139) {
    for (var i = 0; i < 12; i++) {
      b.box(
        -.95 + (i % 6) * .31,
        .24 + (i ~/ 6) * .22,
        .145,
        .11,
        .08,
        .022,
        i.isEven ? _yellow : _red,
        id: id,
      );
    }
  } else {
    b.cylinder(
      .63,
      -.42,
      .145,
      .23,
      .34,
      _white,
      id: id,
      sides: 20,
      topRadius: .17,
    );
    b.cylinder(
      .63,
      -.42,
      .485,
      .15,
      .24,
      _white,
      id: id,
      sides: 20,
      topRadius: .08,
    );
    b.cylinder(.63, -.42, .725, .16, .06, _ink, id: id);
  }
}

void _occasion(MeshBuilder b, String id, int n) {
  _calendar(
    b,
    id,
    -1.17,
    -.90,
    0,
    month: 6,
    days: 30,
    first: 0,
    highlights: {15},
  );
  if (n == 141) {
    b.cylinder(.35, -.30, .15, .48, .30, _paper, id: id, sides: 24);
    b.cylinder(.35, -.30, .45, .48, .045, _red, id: id, sides: 24);
    for (var i = 0; i < 3; i++) {
      b.cylinder(
        .14 + i * .21,
        -.30,
        .495,
        .035,
        .18,
        _teal,
        id: id,
        sides: 10,
      );
      b.cylinder(
        .14 + i * .21,
        -.30,
        .675,
        .04,
        .10,
        _yellow,
        id: id,
        sides: 10,
        topRadius: .005,
      );
    }
  } else if (n == 142) {
    for (final x in [-.12, .38]) {
      b.vessel(
        x,
        -.27,
        .15,
        .24,
        .10,
        _yellow,
        _paper,
        id: id,
        wall: .055,
        sides: 24,
      );
    }
  } else if (n == 143 || n == 144) {
    _card(b, id, -.72, -.55, .15, 1.44, .88, band: n == 143 ? _blue : _violet);
    _text(b, id, n == 143 ? 'CIVIC' : 'FAITH', -.56, -.08, .245, .052, _white);
    b.box(-.48, -.37, .245, .96, .12, .025, _yellow, id: id);
  } else if (n == 145) {
    _clock(b, id, .52, -.35, .15, .41, hour: 10, minute: 30);
  } else {
    b.box(-.48, -.56, .15, .96, .64, .53, _teal, id: id);
    b.box(-.19, -.35, .68, .38, .20, .10, _ink, id: id);
    for (final x in [-.37, .31]) {
      b.box(x, -.57, .17, .08, .66, .50, _yellow, id: id);
    }
  }
}

void _calendarEntry(MeshBuilder b, String id, int n) {
  if (n == 8) {
    for (var m = 1; m <= 12; m++) {
      final col = (m - 1) % 4, row = (m - 1) ~/ 4;
      _calendar(
        b,
        id,
        -1.36 + col * .69,
        .52 - row * .55,
        0,
        month: m,
        days: DateTime.utc(2026, m + 1, 0).day,
        first: DateTime.utc(2026, m, 1).weekday - 1,
        s: .28,
      );
    }
  } else if (n >= 125 && n <= 136) {
    final month = n - 124, year = 2026;
    final start = DateTime.utc(year, month, 1),
        days = DateTime.utc(year, month + 1, 0).day;
    _calendar(
      b,
      id,
      -1.175,
      -.89,
      0,
      month: month,
      days: days,
      first: start.weekday - 1,
    );
  } else if (n >= 137 && n <= 140) {
    _season(b, id, n);
  } else if (n >= 141) {
    _occasion(b, id, n);
  } else {
    final marked = switch (n) {
      2 => {1},
      11 => {1, 2, 3, 4, 5, 6, 7},
      12 => {1, 2, 3, 4, 5},
      13 => {6, 7},
      14 => {15},
      15 => {16},
      19 => {15, 16, 17, 18, 19, 20, 21},
      23 => {2, 5},
      24 => {1, 3, 5},
      _ => <int>{},
    };
    _calendar(
      b,
      id,
      -1.175,
      -.89,
      0,
      month: n == 9 ? 0 : 6,
      days: 30,
      first: 0,
      highlights: marked,
    );
    if (n == 14 || n == 15) {
      _text(b, id, n == 14 ? 'DATE' : 'TODAY', -.52, -1.10, 0, .045, _teal);
    }
  }
}

void _measure(MeshBuilder b, String id, int n) {
  if (n == 17 || n == 110 || n == 111) {
    final count = n == 17
        ? 10
        : n == 110
        ? 80
        : 100;
    b.box(-1.14, -1.14, 0, 2.28, 2.28, .075, _paper, id: id);
    for (var i = 0; i < 100; i++) {
      b.box(
        -1.08 + (i % 10) * .218,
        -1.08 + (i ~/ 10) * .218,
        .075,
        .194,
        .194,
        .08,
        i < count ? _teal : _steel,
        id: id,
      );
    }
    _text(b, id, '$count%', -.46, -1.40, 0, .055, _teal);
  } else if (n == 11 || n == 112 || n == 113) {
    final divisions = n == 112 ? 10 : 12, feet = n == 113 ? 3 : 1;
    b.box(-1.30, -.30, 0, 2.60, .60, .10, _wood, id: id);
    for (var i = 0; i <= divisions * feet; i++) {
      final x = -1.24 + i * 2.48 / (divisions * feet),
          major = i % divisions == 0;
      b.box(
        x,
        .29 - (major ? .25 : .13),
        .10,
        .017,
        major ? .25 : .13,
        .012,
        _ink,
        id: id,
      );
    }
    _text(
      b,
      id,
      n == 112
          ? 'CM'
          : n == 113
          ? '3 FT'
          : '1 FT',
      -.45,
      -.22,
      .11,
      .047,
      _ink,
    );
  } else if (n == 12) {
    _land(b, id, 0, 0, 0, w: 2.8, d: 1.30);
    b.box(-1.30, -.14, .145, 2.60, .28, .04, _steel, id: id);
    for (var i = 0; i < 8; i++) {
      b.box(-1.23 + i * .32, -.02, .185, .16, .025, .01, _white, id: id);
    }
    for (final x in [-1.23, 1.23]) {
      b.box(x - .035, .22, .145, .07, .07, .70, _ink, id: id);
    }
    _text(b, id, '1 MI', -.42, .36, .16, .055, _ink);
  } else {
    final depth = n == 115, vertical = n == 114, width = n == 117;
    if (depth) {
      b.box(-.65, -.39, .05, 1.3, .78, .08, _teal, id: id);
      for (final x in [-.65, .57]) {
        b.box(x, -.39, .13, .08, .78, .67, _teal, id: id);
      }
      b.box(-.57, -.39, .13, 1.14, .08, .67, _teal, id: id);
      b.box(-.57, .31, .13, 1.14, .08, .67, _teal, id: id);
    } else {
      b.box(-.65, -.39, .05, 1.3, .78, .75, _teal, id: id);
    }
    final x = vertical ? -.86 : -.65, y = n == 117 ? .56 : -.56, z = .83;
    if (vertical) {
      b.box(x, y, .05, .045, .045, .75, _red, id: id);
      for (final h in [.05, .76]) {
        b.box(x - .09, y - .07, h, .23, .18, .035, _red, id: id);
      }
    } else if (depth) {
      b.box(0, 0, .13, .035, .035, .67, _red, id: id);
      for (final h in [.13, .76]) {
        b.box(-.10, -.06, h, .23, .15, .035, _red, id: id);
      }
    } else if (width) {
      b.box(.88, -.39, z, .035, .78, .035, _red, id: id);
      for (final yy in [-.39, .39]) {
        b.box(.78, yy - .02, z, .23, .04, .045, _red, id: id);
      }
    } else {
      b.box(-.65, y, z, 1.30, .035, .035, _red, id: id);
      for (final xx in [-.65, .65]) {
        b.box(xx - .02, y - .09, z, .04, .21, .04, _red, id: id);
      }
    }
    _text(
      b,
      id,
      n == 114
          ? 'H'
          : n == 115
          ? 'D'
          : n == 116
          ? 'L'
          : 'W',
      -.12,
      -.12,
      depth ? .14 : .80,
      .09,
      _white,
    );
  }
}

MeshBuilder _build(String id) {
  final b = MeshBuilder(), n = int.parse(id.split('_').last);
  if (timeMeshIds.contains(id)) {
    _time(b, id, n);
  } else if (calendarMeshIds.contains(id)) {
    _calendarEntry(b, id, n);
  } else {
    _measure(b, id, n);
  }
  return b;
}
