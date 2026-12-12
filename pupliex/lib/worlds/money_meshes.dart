import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'mesh_world.dart';

/// Stylized fictional financial objects for study. No bank names, real
/// account identifiers, currency reproductions or usable payment documents.
const moneyMeshIds = <String>{
  't014_013',
  't014_014',
  't014_015',
  't014_016',
  't014_017',
};
const _green = Color(0xff679777),
    _lightGreen = Color(0xffc5dfc1),
    _paper = Color(0xfff8f1dd),
    _ink = Color(0xff425c6d),
    _blue = Color(0xff497bb4),
    _teal = Color(0xff318e89),
    _gold = Color(0xffe7b950),
    _silver = Color(0xffb9c7ce),
    _rose = Color(0xffd58f83),
    _white = Color(0xfff6f8f8);

List<MeshFace> moneyMeshFaces(String id) => moneyMeshIds.contains(id)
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
  double z,
  double w,
  Color c,
) {
  b.box(x, y, z, w, .022, .005, c, id: id);
}

void _paperForm(
  MeshBuilder b,
  String id, {
  required double x,
  required double y,
  required double z,
  required Color accent,
  required Color paper,
  required int style,
}) {
  const w = 1.85, d = .85;
  b.box(x, y, z, w, d, .035, paper, id: id);
  b.box(x + .04, y + .04, z + .035, w - .08, .10, .006, accent, id: id);
  b.box(x + .10, y + .22, z + .035, .30, .21, .006, accent, id: id);
  _line(b, id, x + .49, y + .25, z + .035, .66, _ink);
  _line(b, id, x + .49, y + .39, z + .035, 1.12, _ink);
  b.box(x + 1.39, y + .19, z + .035, .36, .23, .007, _white, id: id);
  _line(b, id, x + 1.43, y + .29, z + .043, .23, _ink);
  if (style == 0) {
    _line(b, id, x + .15, y + .68, z + .035, 1.53, _ink);
    // Fictional signature strokes, deliberately not a real name.
    for (var i = 0; i < 5; i++) {
      b.box(
        x + 1.22 + i * .07,
        y + .51 + (i % 2) * .05,
        z + .04,
        .055,
        .025,
        .008,
        accent,
        id: id,
      );
    }
  } else if (style == 1) {
    // Money order: distinctive detachable stub, perforation and receipt stamp.
    b.box(x + w + .06, y, z, .45, d, .035, paper, id: id);
    b.box(x + w + .10, y + .08, z + .035, .36, .12, .006, accent, id: id);
    for (var i = 0; i < 7; i++) {
      b.box(
        x + w - .06,
        y + .10 + i * .10,
        z + .035,
        .018,
        .055,
        .007,
        _ink,
        id: id,
      );
    }
    for (var i = 0; i < 4; i++) {
      _line(b, id, x + w + .12, y + .27 + i * .105, z + .035, .27, _ink);
    }
    b.cylinder(
      x + .28,
      y + .61,
      z + .035,
      .10,
      .015,
      accent,
      id: id,
      sides: 20,
    );
  } else {
    // Traveler's check: paired signature lines plus a globe-style emblem.
    _line(b, id, x + .17, y + .58, z + .035, .66, _ink);
    _line(b, id, x + 1.00, y + .58, z + .035, .66, _ink);
    b.cylinder(x + .30, y + .34, z + .044, .13, .014, _blue, id: id, sides: 20);
    b.box(x + .19, y + .325, z + .060, .22, .028, .006, _white, id: id);
    b.box(x + .286, y + .23, z + .060, .028, .22, .006, _white, id: id);
  }
}

MeshBuilder _build(String id) {
  final b = MeshBuilder();
  switch (id) {
    case 't014_013':
      // Abstract green notes and coins, not a reproduction of any currency.
      for (var j = 0; j < 5; j++) {
        final z = j * .035;
        b.box(-.94 + j * .03, -.37, z, 1.68, .74, .032, _green, id: id);
        b.box(
          -.83 + j * .03,
          -.28,
          z + .032,
          1.46,
          .56,
          .004,
          _lightGreen,
          id: id,
        );
        b.cylinder(
          -.13 + j * .03,
          0,
          z + .037,
          .19,
          .008,
          _green,
          id: id,
          sides: 16,
        );
      }
      for (var j = 0; j < 3; j++) {
        b.cylinder(
          .77,
          .47,
          .03 + j * .07,
          .26,
          .065,
          _gold,
          id: id,
          sides: 24,
        );
      }
      b.cylinder(.18, .63, .03, .22, .06, _silver, id: id, sides: 24);
      b.cylinder(.74, -.47, .03, .18, .06, _gold, id: id, sides: 24);
      break;
    case 't014_014':
      _paperForm(
        b,
        id,
        x: -.92,
        y: -.42,
        z: .02,
        accent: _teal,
        paper: _paper,
        style: 0,
      );
      break;
    case 't014_015':
      // Chip card with a contactless symbol, no printed card number.
      b.box(-.84, -.53, .04, 1.68, 1.06, .10, _blue, id: id);
      b.box(-.84, -.53, .14, 1.68, .27, .008, _teal, id: id);
      b.box(-.66, -.06, .14, .34, .28, .009, _gold, id: id);
      for (var i = 0; i < 3; i++) {
        b.box(-.62 + i * .095, -.02, .15, .018, .20, .005, _ink, id: id);
      }
      for (var j = 0; j < 3; j++) {
        final radius = .09 + j * .065;
        for (var i = 0; i < 6; i++) {
          final a = -math.pi / 3 + i * math.pi / 9;
          b.cylinder(
            .44 + radius * math.cos(a),
            .07 + radius * math.sin(a),
            .14,
            .013,
            .01,
            _white,
            id: id,
            sides: 8,
          );
        }
      }
      b.cylinder(.47, -.32, .15, .15, .01, _gold, id: id, sides: 20);
      b.cylinder(.62, -.32, .16, .15, .01, _rose, id: id, sides: 20);
      break;
    case 't014_016':
      _paperForm(
        b,
        id,
        x: -1.12,
        y: -.42,
        z: .02,
        accent: _rose,
        paper: _paper,
        style: 1,
      );
      break;
    case 't014_017':
      _paperForm(
        b,
        id,
        x: -.92,
        y: -.57,
        z: .02,
        accent: _blue,
        paper: _white,
        style: 2,
      );
      _paperForm(
        b,
        id,
        x: -.78,
        y: -.19,
        z: .08,
        accent: _blue,
        paper: _white,
        style: 2,
      );
      break;
  }
  return b;
}
