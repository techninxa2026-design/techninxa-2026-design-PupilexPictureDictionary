import 'package:flutter/material.dart';

import 'mesh_world.dart';

const livingRoomTopicId = 't030';

/// Stable IDs checked against the existing livingArt vocabulary registry.
/// Concealed or ambiguous items are deliberately left to audio/text study.
const livingRoomObjectIds = <String>{
  't030_01',
  't030_02',
  't030_08',
  't030_09',
  't030_012',
  't030_014',
  't030_015',
  't030_016',
  't030_017',
  't030_018',
  't030_019',
  't030_020',
  't030_021',
  't030_023',
  't030_024',
  't030_026',
  't030_027',
};
final MeshWorld livingRoomWorld = MeshWorld(_buildLivingRoom().faces);
const _navy = Color(0xff244e65),
    _teal = Color(0xff488e99),
    _wall = Color(0xffc1d9da),
    _oak = Color(0xffc69865),
    _wood = Color(0xff936b47),
    _cream = Color(0xfff5e5ce),
    _dark = Color(0xff293c48),
    _glass = Color(0xff789da9),
    _coral = Color(0xffc78265),
    _leaf = Color(0xff538467);
MeshBuilder _buildLivingRoom() {
  final b = MeshBuilder();
  b.box(-.15, -.15, -.26, 8.3, 6.3, .26, _navy, layer: 0);
  for (var x = 0; x < 16; x++) {
    for (var y = 0; y < 6; y++) {
      b.box(
        x * .5,
        y.toDouble(),
        0,
        .493,
        .991,
        .025,
        (x + y).isEven ? const Color(0xffe4cda8) : const Color(0xffd9be96),
        layer: 0,
      );
    }
  }
  b.box(-.14, -.12, 0, .14, 6.12, 4.1, _wall, layer: 0);
  b.box(0, -.14, 0, 8, .14, 4.1, _wall, layer: 0);
  b.box(-.14, -.14, 4.1, .20, 6.14, .08, _navy, layer: 0);
  b.box(0, -.14, 4.1, 8, .20, .08, _navy, layer: 0);
  b.box(.01, 0, .04, .08, 6, .14, _cream, layer: 0);
  b.box(0, .01, .04, 8, .08, .14, _cream, layer: 0);
  // Broad window and separate drapes, with inset frame and sill.
  const window = 't030_017', drapes = 't030_016';
  b.box(.02, 2.3, 1.45, .07, 2.70, 2.04, _navy, id: window);
  b.box(
    .095,
    2.40,
    1.55,
    .025,
    2.50,
    1.84,
    const Color(0xffbce1e8),
    id: window,
  );
  for (final y in [2.43, 3.65, 4.87]) {
    b.box(.125, y, 1.55, .045, .055, 1.84, _cream, id: window);
  }
  b.box(.13, 2.40, 2.46, .04, 2.50, .055, _cream, id: window);
  b.box(.02, 2.22, 1.39, .26, 2.86, .07, _oak, id: window);
  b.box(.17, 2.15, 3.60, .09, 3, .07, _wood, id: drapes);
  for (var i = 0; i < 6; i++) {
    final y = 2.19 + i * .065, z = 4.76 + i * .065;
    b.box(
      .17 + (i.isEven ? .025 : 0),
      y,
      .95,
      .12,
      .07,
      2.63,
      _teal,
      id: drapes,
    );
    b.box(
      .17 + (i.isEven ? .025 : 0),
      z,
      .95,
      .12,
      .07,
      2.63,
      _teal,
      id: drapes,
    );
  }
  // Open-backed bookcase, visible individual shelves and decorative books.
  const bookcase = 't030_01';
  b.box(.05, .30, .12, .60, 1.63, .12, _wood, id: bookcase);
  b.box(.05, .30, .24, .60, .10, 2.95, _oak, id: bookcase);
  b.box(.05, 1.83, .24, .60, .10, 2.95, _oak, id: bookcase);
  b.box(.05, .30, .24, .065, 1.63, 2.95, _wood, id: bookcase);
  for (final z in [.92, 1.66, 2.40, 3.19]) {
    b.box(.05, .30, z, .60, 1.63, .09, _oak, id: bookcase);
  }
  for (var row = 0; row < 3; row++) {
    for (var i = 0; i < 7; i++) {
      b.box(
        .31,
        .45 + i * .16,
        .26 + row * .74,
        .28,
        .12,
        .42 + (i % 3) * .065,
        [_teal, _coral, _cream, _navy][(i + row) % 4],
        id: bookcase,
      );
    }
  }
  // Fireplace: clear opening, masonry sides, separate mantel and logs.
  const hearth = 't030_09', mantel = 't030_08', logs = 't030_012';
  b.box(1.65, .05, .03, 2.14, .94, .12, _oak, id: hearth);
  b.box(1.78, .08, .15, .38, .71, 1.74, _cream, id: hearth);
  b.box(3.27, .08, .15, .38, .71, 1.74, _cream, id: hearth);
  b.box(2.16, .08, 1.44, 1.11, .71, .45, _cream, id: hearth);
  b.box(2.16, .09, .15, 1.11, .15, 1.29, _dark, id: hearth);
  b.box(1.64, .02, 1.89, 2.14, .97, .15, _wood, id: mantel);
  for (var i = 0; i < 3; i++) {
    b.box(2.24 + i * .28, .44, .19, .23, .26, .16, _wood, id: logs);
    b.box(2.24 + i * .28, .705, .20, .23, .035, .12, _oak, id: logs);
  }
  b.box(2.39, .47, .35, .55, .18, .14, _wood, id: logs);
  // Television and stereo on a console. Furniture itself is decor only.
  b.box(4.37, .08, .10, 2.72, .82, .66, _wood);
  b.box(4.37, .08, .76, 2.72, .85, .10, _oak);
  const tv = 't030_026', stereo = 't030_014';
  b.box(5.17, .25, .86, .95, .48, .075, _dark, id: tv);
  b.box(5.56, .37, .94, .17, .22, .23, _dark, id: tv);
  b.box(4.57, .26, 1.14, 2.15, .16, 1.34, _dark, id: tv);
  b.box(4.65, .43, 1.22, 1.99, .025, 1.18, _glass, id: tv);
  b.box(6.61, .46, 1.16, .045, .025, .045, _cream, id: tv);
  b.box(6.40, .38, .86, .54, .38, .38, _navy, id: stereo);
  b.box(6.45, .77, .93, .44, .025, .23, _dark, id: stereo);
  for (var i = 0; i < 3; i++) {
    b.box(6.48 + i * .13, .798, 1.00, .075, .018, .045, _glass, id: stereo);
  }
  // Low, large rug; layered border identifies the whole carpet.
  const carpet = 't030_027';
  b.box(1.60, 1.65, .028, 5.75, 3.96, .035, _teal, id: carpet);
  b.box(1.78, 1.83, .064, 5.39, 3.60, .012, _cream, id: carpet);
  b.box(
    1.91,
    1.96,
    .077,
    5.13,
    3.34,
    .012,
    const Color(0xffa7c4c5),
    id: carpet,
  );
  for (var i = 0; i < 7; i++) {
    b.box(2.00 + i * .73, 2.04, .09, .31, .09, .004, _teal, id: carpet);
    b.box(2.00 + i * .73, 5.11, .09, .31, .09, .004, _teal, id: carpet);
  }
  // Sofa faces into the room from the window wall. Three distinct cushions.
  const sofa = 't030_019', pillow = 't030_020';
  b.box(.35, 2.30, .18, 1.48, 3.05, .43, _navy, id: sofa);
  b.box(.35, 2.30, .61, .36, 3.05, .91, _teal, id: sofa);
  b.box(.67, 2.30, .58, 1.18, .28, .52, _teal, id: sofa);
  b.box(.67, 5.07, .58, 1.18, .28, .52, _teal, id: sofa);
  for (var i = 0; i < 3; i++) {
    b.box(.72, 2.62 + i * .81, .62, 1.05, .76, .18, _teal, id: sofa);
    b.box(.70, 2.62 + i * .81, .80, .22, .76, .64, _teal, id: sofa);
  }
  for (final y in [2.77, 4.48]) {
    b.box(.96, y, .83, .30, .52, .47, _coral, id: pillow);
  }
  for (final y in [2.45, 5.10]) {
    b.box(.43, y, .04, .18, .17, .16, _wood, id: sofa);
  }
  // Armchair faces the fireplace, with separate arms and seat.
  const armchair = 't030_024';
  b.box(5.84, 4.10, .22, 1.48, 1.38, .42, _navy, id: armchair);
  b.box(5.84, 5.12, .58, 1.48, .36, .99, _teal, id: armchair);
  b.box(5.84, 4.12, .62, .29, 1.00, .51, _teal, id: armchair);
  b.box(7.03, 4.12, .62, .29, 1.00, .51, _teal, id: armchair);
  b.box(6.15, 4.16, .65, .85, .91, .20, _teal, id: armchair);
  for (final x in [5.94, 7.06])
    for (final y in [4.20, 5.23]) {
      {
        b.box(x, y, .04, .15, .15, .20, _wood, id: armchair);
      }
    }
  // Coffee table with an unmistakable low tabletop and legs.
  const coffee = 't030_023';
  for (final x in [3.05, 4.84])
    for (final y in [2.79, 3.86]) {
      {
        b.box(x, y, .09, .14, .14, .65, _wood, id: coffee);
      }
    }
  b.box(2.90, 2.65, .74, 2.23, 1.45, .14, _oak, id: coffee);
  b.box(3.51, 2.88, .88, .54, .37, .06, _cream);
  // End table and freestanding floor lamp in front corner.
  const end = 't030_021', lamp = 't030_015';
  for (final x in [.42, 1.12])
    for (final y in [1.37, 2.00]) {
      {
        b.box(x, y, .035, .10, .10, .87, _wood, id: end);
      }
    }
  b.box(.34, 1.27, .90, .97, .93, .11, _oak, id: end);
  b.cylinder(1.18, 5.72, .025, .29, .08, _dark, id: lamp);
  b.cylinder(1.18, 5.72, .105, .042, 2.35, _wood, id: lamp, sides: 12);
  b.cylinder(1.18, 5.72, 2.31, .44, .61, _cream, id: lamp, topRadius: .29);
  // Basket on the floor and plant in a separate ceramic pot.
  const basket = 't030_02', plant = 't030_018';
  b.vessel(7.43, 2.26, .04, .37, .49, _oak, _wood, id: basket, wall: .055);
  for (var i = 0; i < 3; i++) {
    b.vessel(
      7.43,
      2.26,
      .10 + i * .12,
      .379,
      .04,
      _wood,
      _oak,
      id: basket,
      wall: .025,
    );
  }
  b.cylinder(7.43, 3.38, .04, .27, .46, _coral, id: plant, topRadius: .35);
  b.cylinder(7.43, 3.38, .50, .31, .025, _wood, id: plant);
  for (var i = 0; i < 6; i++) {
    final dx = [-.32, .31, -.12, .14, .28, -.28][i],
        dy = [.11, -.22, .29, -.28, .22, -.25][i];
    final a = const V3(7.43, 3.38, .53),
        c = V3(7.43 + dx, 3.38 + dy, 1.45 + (i % 3) * .14);
    final l = V3(7.43 + dx - .12, 3.38 + dy, .98),
        rr = V3(7.43 + dx + .12, 3.38 + dy, .98);
    b.face([a, l, c, rr], _leaf, id: plant);
    b.face([rr, c, l, a], _leaf, id: plant);
  }
  return b;
}
