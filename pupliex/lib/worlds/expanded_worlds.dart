import 'package:flutter/material.dart';

import 'mesh_world.dart';

const bedroomTopicId = 't032',
    bathroomTopicId = 't031',
    classroomTopicId = 't001',
    diningTopicId = 't029';
const _navy = Color(0xff284e65),
    _teal = Color(0xff4f909a),
    _wall = Color(0xffc7dfdf),
    _oak = Color(0xffc39869),
    _wood = Color(0xff916747),
    _cream = Color(0xfff5ebd8),
    _white = Color(0xfff8f8f3),
    _dark = Color(0xff334652),
    _glass = Color(0xff9dc4d2),
    _coral = Color(0xffcf8574),
    _steel = Color(0xffaebdc5),
    _green = Color(0xff508472);

MeshBuilder _room({
  Color floor = _oak,
  Color wall = _wall,
  bool tiled = false,
}) {
  final b = MeshBuilder();
  b.box(-.15, -.15, -.24, 8.3, 6.3, .24, _navy, layer: 0);
  for (var x = 0; x < 16; x++) {
    for (var y = 0; y < 12; y++) {
      b.box(
        x * .5,
        y * .5,
        0,
        .49,
        .49,
        .025,
        (x + y).isEven ? floor : Color.lerp(floor, _cream, .2)!,
        layer: 0,
      );
    }
  }
  b.box(-.14, -.14, 0, .14, 6.14, 4.1, wall, layer: 0);
  b.box(0, -.14, 0, 8, .14, 4.1, wall, layer: 0);
  b.box(-.14, -.14, 4.1, .2, 6.14, .09, _navy, layer: 0);
  b.box(0, -.14, 4.1, 8, .2, .09, _navy, layer: 0);
  if (tiled) {
    for (var i = 0; i < 16; i++) {
      for (var j = 0; j < 5; j++) {
        b.box(i * .5, .002, j * .4, .49, .025, .39, _white, layer: 0);
      }
    }
  }
  return b;
}

void _window(
  MeshBuilder b,
  double y, {
  String? id,
  String? curtain,
  String? shade,
}) {
  b.box(.012, y, 1.55, .07, 2.05, 1.85, _navy, id: id);
  b.box(.085, y + .10, 1.65, .03, 1.85, 1.65, _glass, id: id);
  b.box(.12, y + 1, 1.65, .04, .065, 1.65, _white, id: id);
  b.box(.12, y + .10, 2.45, .04, 1.85, .065, _white, id: id);
  b.box(.02, y - .08, 1.48, .28, 2.21, .08, _oak, id: id);
  if (shade != null) {
    b.box(.15, y + .08, 3.19, .10, 1.89, .10, _wood, id: shade);
    b.box(.15, y + .08, 2.72, .035, 1.89, .47, _cream, id: shade);
  }
  if (curtain != null) {
    b.box(.22, y - .12, 3.50, .10, 2.30, .08, _wood, id: curtain);
    for (var i = 0; i < 5; i++) {
      b.box(
        .23 + (i.isEven ? .025 : 0),
        y - .08 + i * .075,
        1.05,
        .15,
        .075,
        2.45,
        _teal,
        id: curtain,
      );
      b.box(
        .23 + (i.isEven ? .025 : 0),
        y + 1.80 + i * .075,
        1.05,
        .15,
        .075,
        2.45,
        _teal,
        id: curtain,
      );
    }
  }
}

void _table(
  MeshBuilder b,
  double x,
  double y,
  double w,
  double d,
  double h,
  String id,
) {
  for (final xx in [x + .10, x + w - .22])
    for (final yy in [y + .10, y + d - .22]) {
      b.box(xx, yy, .03, .12, .12, h - .03, _wood, id: id);
    }
  b.box(x, y, h, w, d, .13, _oak, id: id);
}

void _chair(
  MeshBuilder b,
  double x,
  double y,
  String id, {
  bool backAtFront = false,
}) {
  for (final xx in [x + .05, x + .70])
    for (final yy in [y + .05, y + .70]) {
      {
        b.box(xx, yy, .03, .10, .10, .61, _wood, id: id);
      }
    }
  b.box(x, y, .64, .85, .85, .14, _oak, id: id);
  final by = backAtFront ? y + .72 : y;
  b.box(x, by, .78, .12, .13, .85, _wood, id: id);
  b.box(x + .73, by, .78, .12, .13, .85, _wood, id: id);
  b.box(x, by, 1.28, .85, .13, .34, _teal, id: id);
}

void _lamp(
  MeshBuilder b,
  double x,
  double y,
  double z,
  String id, {
  String? shade,
}) {
  b.cylinder(x, y, z, .19, .055, _steel, id: id);
  b.cylinder(x, y, z + .055, .037, .55, _wood, id: id, sides: 12);
  b.cylinder(x, y, z + .48, .30, .39, _cream, id: shade ?? id, topRadius: .19);
}

void _cabinet(
  MeshBuilder b,
  double x,
  double y,
  double w,
  double d,
  double h,
  String id, {
  String? drawer,
}) {
  b.box(x, y, .06, w, d, h, _oak, id: id);
  for (var i = 0; i < 2; i++) {
    b.box(
      x + .06 + i * (w / 2),
      y + d,
      .16,
      w / 2 - .09,
      .045,
      h - .22,
      _teal,
      id: id,
    );
    b.box(
      x + .15 + i * (w / 2),
      y + d + .055,
      h * .54,
      .07,
      .06,
      .25,
      _wood,
      id: id,
    );
  }
  if (drawer != null) {
    b.box(x + .045, y + d + .06, h - .29, w - .09, .05, .27, _oak, id: drawer);
    b.box(
      x + w * .38,
      y + d + .12,
      h - .20,
      w * .24,
      .05,
      .05,
      _steel,
      id: drawer,
    );
  }
}

final MeshWorld bedroomWorld = MeshWorld(_bedroom().faces);
MeshBuilder _bedroom() {
  final b = _room(wall: const Color(0xffd7dce7));
  _window(b, 2.4, curtain: 't032_05', shade: 't032_06');
  // Bed, raised mattress, separate headboard and folded textiles.
  const bed = 't032_08', head = 't032_015', pillow = 't032_09';
  b.box(1.15, .23, .08, 2.80, 4.20, .38, _wood, id: bed);
  b.box(1.20, .24, .46, 2.70, 4.06, .25, _cream, id: 't032_025');
  b.box(1.15, .22, .70, 2.80, .22, 1.08, _teal, id: head);
  for (var i = 0; i < 6; i++) {
    b.box(1.22 + i * .44, .45, .78, .39, .055, .90, _navy, id: head);
  }
  b.box(1.24, 1.35, .71, 2.62, 2.87, .15, _teal, id: 't032_011');
  b.box(1.24, 3.27, .87, 2.62, .87, .12, _coral, id: 't032_012');
  for (final x in [1.46, 2.83]) {
    b.box(x, .57, .72, .92, .66, .22, _white, id: pillow);
  }
  for (final x in [1.25, 3.70]) {
    b.box(x, 4.20, .04, .16, .16, .19, _wood, id: bed);
  }
  _table(b, 4.13, .32, 1.0, .95, .79, 't032_021');
  _lamp(b, 4.65, .76, .92, 't032_017', shade: 't032_018');
  b.box(4.25, .89, .92, .46, .28, .23, _dark, id: 't032_016');
  b.box(4.29, 1.18, .97, .38, .025, .12, _glass, id: 't032_016');
  _cabinet(b, 5.45, .10, 2.20, 1.16, 3.20, 't032_04', drawer: 't032_03');
  b.box(5.67, 1.28, 1.40, .86, .055, 1.45, _wood, id: 't032_01');
  b.box(5.73, 1.34, 1.47, .74, .02, 1.31, _glass, id: 't032_01');
  b.box(4.14, .02, 2.31, .86, .07, .70, _wood, id: 't032_07');
  b.box(4.21, .10, 2.38, .72, .018, .56, _glass, id: 't032_07');
  b.box(4.36, .12, 2.44, .39, .012, .39, _coral, id: 't032_07');
  b.box(4.35, 2.00, .028, 2.55, 3.24, .045, _teal, id: 't032_023');
  b.box(4.48, 2.13, .075, 2.29, 2.98, .012, _cream, id: 't032_023');
  b.box(4.63, 2.28, .088, 1.99, 2.68, .012, _teal, id: 't032_023');
  b.box(7.66, .025, 1.45, .20, .035, .28, _white, id: 't032_019');
  b.box(7.73, .065, 1.51, .065, .035, .14, _dark, id: 't032_019');
  b.box(7.66, .025, .27, .21, .035, .16, _white, id: 't032_020');
  for (final x in [7.70, 7.78]) {
    b.box(x, .065, .30, .025, .015, .07, _dark, id: 't032_020');
  }
  return b;
}

final MeshWorld bathroomWorld = MeshWorld(_bathroom().faces);
MeshBuilder _bathroom() {
  final b = _room(floor: const Color(0xffa8c6cf), tiled: true);
  _window(b, 2.55, shade: 't031_011');
  // Open bathtub basin, rim, drain and faucet.
  const tub = 't031_02', faucet = 't031_06';
  b.box(.32, .35, .10, 1.7, 2.95, .18, _white, id: tub);
  b.box(.32, .35, .28, .18, 2.95, .66, _white, id: tub);
  b.box(1.84, .35, .28, .18, 2.95, .66, _white, id: tub);
  b.box(.50, .35, .28, 1.34, .18, .66, _white, id: tub);
  b.box(.50, 3.12, .28, 1.34, .18, .66, _white, id: tub);
  b.box(.50, .53, .29, 1.34, 2.59, .045, _glass, id: tub);
  b.cylinder(1.12, .85, .335, .11, .016, _steel, id: 't031_04');
  b.box(.55, .40, .94, 1.20, .16, .075, _white, id: tub);
  b.cylinder(1.10, .47, 1.02, .055, .31, _steel, id: faucet);
  b.box(1.07, .48, 1.28, .065, .38, .065, _steel, id: faucet);
  b.box(1.06, .82, 1.20, .085, .09, .10, _steel, id: faucet);
  b.cylinder(.38, .62, .95, .045, 2.07, _steel, id: 't031_010', sides: 12);
  b.box(.35, .62, 3.0, .075, .46, .075, _steel, id: 't031_010');
  b.cylinder(.39, 1.06, 2.92, .20, .09, _steel, id: 't031_010');
  // Vanity, real open sink, toothbrush and soap.
  b.box(3.10, .08, .08, 2.17, 1.23, .94, _teal);
  b.box(3.10, .08, 1.02, 2.17, .28, .12, _white, id: 't031_022');
  b.box(3.10, 1.04, 1.02, 2.17, .27, .12, _white, id: 't031_022');
  b.box(3.10, .36, 1.02, .55, .68, .12, _white, id: 't031_022');
  b.box(4.70, .36, 1.02, .57, .68, .12, _white, id: 't031_022');
  b.box(3.65, .36, .85, 1.05, .68, .08, _white, id: 't031_022');
  b.cylinder(4.15, .70, .94, .07, .025, _steel, id: 't031_022');
  b.cylinder(4.15, .24, 1.14, .05, .27, _steel, id: faucet);
  b.box(4.12, .24, 1.36, .06, .29, .06, _steel, id: faucet);
  b.vessel(
    3.39,
    .58,
    1.14,
    .15,
    .28,
    _glass,
    _white,
    id: 't031_021',
    wall: .025,
  );
  b.box(3.37, .56, 1.38, .055, .055, .48, _teal, id: 't031_020');
  b.box(3.35, .56, 1.77, .10, .065, .14, _white, id: 't031_020');
  b.box(4.85, .53, 1.14, .31, .21, .045, _steel, id: 't031_024');
  b.box(4.89, .56, 1.19, .24, .15, .08, _coral, id: 't031_023');
  b.box(3.28, .02, 1.90, 1.78, .27, 1.19, _white, id: 't031_019');
  b.box(3.38, .30, 2.00, 1.58, .035, .99, _glass, id: 't031_019');
  b.box(4.81, .35, 2.37, .065, .05, .23, _steel, id: 't031_019');
  // Towel rack and towels of intentionally separate size.
  b.box(5.54, .08, 2.04, 1.56, .07, .07, _steel, id: 't031_08');
  for (final x in [5.55, 7.02]) {
    b.box(x, .02, 2.03, .07, .12, .07, _steel, id: 't031_08');
  }
  b.box(5.68, .14, 1.17, .86, .065, .87, _teal, id: 't031_012');
  b.box(6.65, .14, 1.54, .36, .065, .50, _coral, id: 't031_013');
  b.vessel(6.78, 1.05, .03, .47, .92, _oak, _wood, id: 't031_01', wall: .055);
  b.cylinder(6.78, 1.05, .95, .49, .10, _cream, id: 't031_01');
  b.vessel(
    7.22,
    2.57,
    .03,
    .27,
    .53,
    _steel,
    _dark,
    id: 't031_025',
    wall: .035,
  );
  b.box(2.42, 2.97, .028, 2.06, 1.33, .06, _teal, id: 't031_027');
  b.box(5.72, 3.70, .028, .91, .83, .11, _white, id: 't031_026');
  b.box(5.92, 3.80, .145, .51, .18, .03, _dark, id: 't031_026');
  b.box(.69, 1.44, .35, 1.02, 1.14, .035, _teal, id: 't031_03');
  return b;
}

final MeshWorld classroomWorld = MeshWorld(_classroom().faces);
MeshBuilder _classroom() {
  final b = _room(floor: const Color(0xffd5c29c));
  _window(b, 3.05);
  b.box(1.12, .025, 1.54, 3.48, .10, 1.78, _wood, id: 't001_01');
  b.box(1.23, .135, 1.65, 3.26, .025, 1.56, _green, id: 't001_01');
  b.box(1.18, .17, 1.50, 3.37, .20, .075, _wood, id: 't001_01');
  b.box(1.44, .24, 1.58, .27, .055, .05, _white, id: 't001_116');
  b.box(3.75, .24, 1.58, .31, .12, .075, _dark, id: 't001_117');
  b.box(5.05, .025, 1.68, 1.99, .055, 1.59, _wood, id: 't001_114');
  b.box(5.14, .085, 1.77, 1.81, .02, 1.41, _oak, id: 't001_114');
  for (var i = 0; i < 3; i++) {
    b.box(
      5.30 + i * .47,
      .11,
      2.15,
      .34,
      .018,
      .62,
      [_white, _glass, _cream][i],
      id: 't001_114',
    );
  }
  // Wall clock has an inset face and separate hands facing the classroom.
  b.box(3.07, .025, 3.49, .66, .095, .60, _navy, id: 't001_110');
  b.box(3.14, .125, 3.55, .52, .025, .48, _white, id: 't001_110');
  b.box(3.38, .155, 3.78, .035, .02, .17, _dark, id: 't001_110');
  b.box(3.27, .155, 3.76, .14, .02, .035, _dark, id: 't001_110');
  _table(b, 4.42, .73, 2.20, 1.03, 1.12, 't001_06');
  _chair(b, 5.0, .13, 't001_07');
  b.box(5.57, .90, 1.25, .63, .16, .48, _dark, id: 't001_115');
  b.box(5.62, 1.07, 1.31, .53, .025, .36, _glass, id: 't001_115');
  b.box(5.77, .95, 1.24, .24, .36, .055, _dark, id: 't001_115');
  for (final x in [1.37, 3.35, 5.40]) {
    for (final y in [2.55, 4.10]) {
      _table(b, x, y, 1.42, .91, .96, 't001_06');
      _chair(b, x + .28, y + .99, 't001_07', backAtFront: true);
      b.box(x + .13, y + .16, 1.09, .54, .43, .075, _teal, id: 't001_122');
      b.box(x + .15, y + .18, 1.165, .50, .39, .02, _white, id: 't001_122');
      b.box(x + .79, y + .17, 1.09, .48, .39, .045, _cream, id: 't001_126');
      b.box(x + .83, y + .29, 1.14, .32, .035, .035, _coral, id: 't001_120');
    }
  }
  b.box(.05, .20, .08, .65, 1.65, 2.65, _oak, id: 't001_18');
  for (var j = 0; j < 4; j++) {
    b.box(.71, .28, .19 + j * .61, .10, 1.48, .075, _wood, id: 't001_18');
    for (var i = 0; i < 6; i++) {
      b.box(
        .65,
        .34 + i * .21,
        .27 + j * .61,
        .18,
        .14,
        .42,
        [_teal, _coral, _cream][i % 3],
        id: 't001_18',
      );
    }
  }
  b.box(.68, .67, 2.73, .31, .43, .06, _dark, id: 't001_19');
  b.cylinder(.83, .88, 2.79, .045, .19, _steel, id: 't001_19');
  // Layered latitudes create a faceted spherical globe.
  for (var i = 0; i < 8; i++) {
    final radii = [.13, .24, .31, .34, .34, .31, .24, .13];
    b.cylinder(
      .83,
      .88,
      2.98 + i * .075,
      radii[i],
      .075,
      i.isEven ? _teal : _glass,
      id: 't001_19',
      topRadius: i == 7 ? .04 : radii[i],
      sides: 16,
    );
  }
  return b;
}

final MeshWorld diningWorld = MeshWorld(_dining().faces);
MeshBuilder _dining() {
  final b = _room(wall: const Color(0xffd5dfcf));
  _window(b, 2.62);
  _cabinet(b, 1.12, .08, 2.63, .83, 2.85, 't029_01');
  b.box(1.25, .94, 1.45, 2.35, .04, 1.22, _glass, id: 't029_01');
  for (final x in [1.48, 2.16, 2.84]) {
    b.vessel(x, 1.03, 1.75, .23, .06, _white, _cream, id: 't029_02', wall: .03);
  }
  b.box(1.20, .99, 1.65, 2.47, .22, .055, _oak, id: 't029_01');
  _table(b, 2.25, 2.15, 3.50, 2.35, 1.27, 't029_017');
  for (final x in [2.57, 4.51]) {
    _chair(b, x, 1.10, 't029_016');
    _chair(b, x, 4.63, 't029_016', backAtFront: true);
  }
  // Two placemats with independent plate and cutlery targets.
  for (final x in [2.96, 5.03]) {
    b.box(x - .51, 2.38, 1.40, 1.02, .85, .028, _teal, id: 't029_020');
    b.vessel(
      x,
      2.79,
      1.43,
      .34,
      .065,
      _white,
      _cream,
      id: 't029_024',
      wall: .04,
    );
    b.box(x - .45, 2.45, 1.435, .06, .51, .035, _steel, id: 't029_021');
    for (var i = 0; i < 3; i++) {
      b.box(
        x - .48 + i * .035,
        2.92,
        1.435,
        .022,
        .15,
        .035,
        _steel,
        id: 't029_021',
      );
    }
    b.box(x + .39, 2.46, 1.435, .06, .54, .035, _steel, id: 't029_022');
    b.box(x + .36, 2.78, 1.435, .10, .24, .04, _steel, id: 't029_022');
    b.vessel(
      x + .38,
      3.20,
      1.43,
      .13,
      .33,
      _glass,
      _white,
      id: 't029_026',
      wall: .025,
    );
  }
  b.vessel(
    3.06,
    3.81,
    1.40,
    .26,
    .15,
    _white,
    _cream,
    id: 't029_025',
    wall: .035,
  );
  b.vessel(
    4.76,
    3.87,
    1.40,
    .18,
    .25,
    _teal,
    _dark,
    id: 't029_028',
    wall: .035,
  );
  b.box(4.93, 3.82, 1.50, .11, .09, .12, _teal, id: 't029_028');
  b.cylinder(3.96, 3.25, 1.40, .17, .57, _coral, id: 't029_09', topRadius: .12);
  for (var i = 0; i < 4; i++) {
    b.box(3.88 + i * .055, 3.23, 1.97, .035, .035, .38, _green, id: 't029_09');
    b.cylinder(
      3.90 + i * .055,
      3.25,
      2.31,
      .10,
      .085,
      _cream,
      id: 't029_09',
      sides: 10,
    );
  }
  b.cylinder(3.78, 4.08, 1.40, .15, .055, _steel, id: 't029_08');
  b.cylinder(3.78, 4.08, 1.455, .06, .28, _steel, id: 't029_08');
  b.cylinder(3.78, 4.08, 1.735, .075, .25, _cream, id: 't029_08');
  b.cylinder(4.30, 4.05, 1.40, .09, .25, _white, id: 't029_014');
  b.cylinder(4.30, 4.05, 1.65, .09, .045, _steel, id: 't029_014');
  b.cylinder(4.55, 4.05, 1.40, .09, .25, _wood, id: 't029_015');
  b.cylinder(4.55, 4.05, 1.65, .09, .045, _steel, id: 't029_015');
  // Ceiling fan hangs from a short cutaway beam, without occluding room.
  b.box(6.3, .08, 3.82, 1.28, .15, .15, _wood);
  b.box(6.91, .08, 3.80, .12, .77, .12, _wood);
  b.cylinder(6.97, .85, 3.49, .06, .34, _steel, id: 't029_04');
  b.cylinder(6.97, .85, 3.40, .20, .13, _navy, id: 't029_04');
  b.box(6.12, .76, 3.39, 1.70, .18, .045, _oak, id: 't029_04');
  b.box(6.88, .12, 3.39, .18, 1.45, .045, _oak, id: 't029_04');
  return b;
}
