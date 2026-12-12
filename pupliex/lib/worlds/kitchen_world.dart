import 'package:flutter/material.dart';

import 'mesh_world.dart';

const kitchenTopicId = 't028';

/// Stable source IDs. Hidden components are intentionally not represented by
/// unrelated visible objects. The original vocabulary remains local.
const kitchenObjectIds = <String>{
  't028_01',
  't028_02',
  't028_03',
  't028_04',
  't028_06',
  't028_07',
  't028_08',
  't028_09',
  't028_010',
  't028_011',
  't028_012',
  't028_013',
  't028_015',
  't028_016',
  't028_017',
  't028_018',
  't028_019',
  't028_020',
  't028_022',
  't028_023',
  't028_024',
  't028_025',
  't028_026',
  't028_027',
};
final MeshWorld kitchenWorld = MeshWorld(_buildKitchen().faces);
const _ocean = Color(0xff28768c),
    _trim = Color(0xff16465c),
    _panel = Color(0xff37899c),
    _wall = Color(0xff7cb6bc),
    _ivory = Color(0xfff8edcf),
    _steel = Color(0xffb7c3c6),
    _dark = Color(0xff243740),
    _glass = Color(0xff628d9d),
    _oak = Color(0xffcb9b62),
    _brass = Color(0xffd9b46c),
    _porcelain = Color(0xfff6f4e8),
    _leaf = Color(0xff4f8065);
MeshBuilder _buildKitchen() {
  final b = MeshBuilder();
  // Base and floor tiles are a shared physical plane.
  b.box(-.18, -.18, -.29, 8.36, 6.56, .29, _trim, layer: 0);
  for (var x = 0; x < 16; x++) {
    for (var y = 0; y < 12; y++) {
      b.box(
        x * .5,
        y * .5,
        0,
        .493,
        .493,
        .022,
        (x + y).isEven ? const Color(0xffeee3c8) : const Color(0xffe6d9bb),
        layer: 0,
      );
    }
  }
  // Two cutaway walls. Each is behind the furniture in this fixed camera.
  b.box(-.15, -.13, 0, .15, 6.13, 4.3, _wall, layer: 0);
  b.box(0, -.15, 0, 8, .15, 4.3, _wall, layer: 0);
  b.box(-.15, -.15, 4.3, .19, 6.15, .085, _ocean, layer: 0);
  b.box(0, -.15, 4.3, 8, .19, .085, _ocean, layer: 0);
  // Backsplash and window (glass, deep frame, sill, muntins).
  b.box(.02, .08, 1.35, .035, 4.45, 1.16, const Color(0xffb7d7d4), layer: 0);
  for (var j = 0; j < 4; j++) {
    for (var i = 0; i < 15; i++) {
      b.box(
        .059,
        .10 + i * .29,
        1.36 + j * .28,
        .012,
        .28,
        .27,
        const Color(0xffb0d2d1),
        layer: 0,
      );
    }
  }
  b.box(.017, 1.70, 2.22, .07, 1.95, 1.60, _trim, layer: 0);
  b.box(.091, 1.78, 2.30, .015, 1.79, 1.44, const Color(0xffd9eef0), layer: 0);
  for (final y in [1.8, 2.68, 3.55]) {
    b.box(.112, y, 2.31, .045, .045, 1.42, _porcelain, layer: 0);
  }
  b.box(.112, 1.79, 3.01, .04, 1.78, .055, _porcelain, layer: 0);
  b.box(.012, 1.65, 2.17, .21, 2.05, .07, _oak, layer: 0);
  // L-shaped base cabinetry: inset panels, woodwork and handles.
  void baseX(double y, double d, String? id) {
    b.box(.05, y, .07, 1.13, d, .90, _ocean, id: id);
    b.box(1.10, y, .97, .08, d, .28, _ocean, id: id);
    b.box(.07, y, .025, 1.0, d, .10, _trim);
    b.box(1.185, y + .06, .18, .045, d - .12, .86, _panel, id: id);
    b.box(1.234, y + .115, .24, .012, d - .23, .74, _ocean, id: id);
    for (var k = 1; k < 5; k++) {
      b.box(
        1.25,
        y + .12 + k * (d - .24) / 5,
        .27,
        .011,
        .012,
        .65,
        _panel,
        id: id,
      );
    }
    b.box(1.27, y + d * .72, 1.03, .045, .16, .045, _brass, id: id);
  }

  void baseY(double x, double w, String? id) {
    b.box(x, .05, .07, w, 1.13, 1.18, _ocean, id: id);
    b.box(x, .07, .025, w, 1, .1, _trim);
    b.box(x + .055, 1.185, .18, w - .11, .045, .86, _panel, id: id);
    b.box(x + .115, 1.236, .24, w - .23, .012, .74, _ocean, id: id);
    for (var k = 1; k < 5; k++) {
      b.box(
        x + .12 + k * (w - .24) / 5,
        1.25,
        .27,
        .012,
        .011,
        .65,
        _panel,
        id: id,
      );
    }
    b.box(x + w * .64, 1.27, 1.03, .18, .045, .045, _brass, id: id);
  }

  baseX(1.24, 1.31, 't028_01');
  baseX(2.58, 1.12, 't028_01');
  baseX(4.88, .94, 't028_01');
  baseY(1.27, 1.28, 't028_01');
  baseY(2.59, 1.05, 't028_023');
  baseY(4.90, .86, 't028_01');
  // Countertop with real opening for a sink. Avoid covering the basin.
  b.box(.02, .02, 1.24, 1.35, 1.94, .13, _ivory, id: 't028_022');
  b.box(.02, 1.94, 1.24, .24, 1.17, .13, _ivory, id: 't028_022');
  b.box(1.04, 1.94, 1.24, .33, 1.17, .13, _ivory, id: 't028_022');
  b.box(.02, 3.11, 1.24, 1.35, 2.76, .13, _ivory, id: 't028_022');
  b.box(1.36, .02, 1.24, 2.29, 1.35, .13, _ivory, id: 't028_022');
  b.box(4.88, .02, 1.24, .94, 1.35, .13, _ivory, id: 't028_022');
  // Stainless sink with open bowl, lowered bottom, separate rim and faucet.
  const sink = 't028_06';
  b.box(.25, 1.94, 1.03, .80, 1.18, .05, _steel, id: sink);
  b.box(.25, 1.94, 1.08, .05, 1.18, .29, _steel, id: sink);
  b.box(1.0, 1.94, 1.08, .05, 1.18, .29, _steel, id: sink);
  b.box(.30, 1.94, 1.08, .70, .05, .29, _steel, id: sink);
  b.box(.30, 3.07, 1.08, .70, .05, .29, _steel, id: sink);
  b.cylinder(.67, 2.53, 1.082, .088, .015, _dark, id: sink);
  b.cylinder(.15, 2.52, 1.37, .057, .47, _steel, id: sink, sides: 12);
  b.box(.13, 2.49, 1.82, .31, .075, .075, _steel, id: sink);
  b.cylinder(.43, 2.53, 1.72, .05, .14, _steel, id: sink, sides: 12);
  // Dishwasher, inset door and control strip.
  const dw = 't028_04';
  b.box(.05, 3.73, .08, 1.16, 1.12, 1.17, _steel, id: dw);
  b.box(1.22, 3.78, .19, .055, 1.02, .90, const Color(0xffaabdc4), id: dw);
  b.box(1.28, 3.79, 1.07, .036, 1.0, .12, _dark, id: dw);
  b.box(1.32, 3.92, .98, .07, .74, .045, _trim, id: dw);
  b.cylinder(1.285, 3.88, 1.2, .025, .016, _brass, id: dw);
  // High cabinet and shelves.
  b.box(.035, .13, 2.58, .64, 1.40, 1.26, _ocean, id: 't028_01');
  for (final y in [.17, .87]) {
    b.box(.69, y, 2.64, .05, .64, 1.14, _panel, id: 't028_01');
    b.box(.745, y + .07, 2.71, .015, .50, 1.0, _ocean, id: 't028_01');
    b.box(.77, y + .48, 3.02, .04, .045, .22, _brass, id: 't028_01');
  }
  for (final z in [2.38, 3.03, 3.68]) {
    b.box(1.5, .04, z, 2.03, .65, .09, _oak, id: 't028_08');
    for (final x in [1.64, 3.3]) {
      b.box(x, .035, z - .15, .065, .38, .15, _trim, id: 't028_08');
    }
  }
  // Shelf contents: unscored decor, not substitutes for source words.
  for (final x in [1.80, 2.12, 2.44]) {
    b.vessel(x, .30, 3.12, .12, .23, _porcelain, _dark);
  }
  for (var i = 0; i < 3; i++) {
    b.cylinder(2.88, .31, 3.12 + i * .055, .21, .047, _porcelain);
  }
  for (final x in [1.76, 2.13, 2.5]) {
    b.vessel(
      x,
      .31,
      2.47,
      .115,
      .24,
      Color.lerp(_porcelain, _oak, (x - 1.5) / 2)!,
      _dark,
    );
  }
  // Stove, independent oven, burner rings and pot. Separate actual faces pick
  // the part touched, rather than a rectangular overlay over the appliance.
  const stove = 't028_018', oven = 't028_020', burner = 't028_019';
  b.box(3.66, .055, .08, 1.19, 1.24, 1.23, _steel, id: stove);
  b.box(3.66, .075, 1.31, 1.19, 1.22, .065, _dark, id: stove);
  b.box(3.74, 1.305, .23, 1.03, .06, .79, _dark, id: oven);
  b.box(3.83, 1.37, .38, .85, .025, .50, _glass, id: oven);
  b.box(3.84, 1.40, .96, .82, .065, .05, _steel, id: oven);
  b.box(3.70, 1.31, 1.08, 1.11, .05, .18, _steel, id: stove);
  for (var i = 0; i < 4; i++) {
    b.box(3.79 + i * .25, 1.372, 1.13, .10, .045, .08, _dark, id: stove);
  }
  for (final x in [3.95, 4.56]) {
    for (final y in [.33, .93]) {
      b.cylinder(x, y, 1.38, .216, .028, _steel, id: burner);
      b.cylinder(x, y, 1.41, .185, .028, _dark, id: burner);
      b.cylinder(x, y, 1.44, .105, .011, const Color(0xff465459), id: burner);
    }
  }
  // Oven-top cookware.
  b.vessel(3.95, .33, 1.46, .205, .36, _steel, _dark, id: 't028_016');
  b.box(3.63, .30, 1.69, .13, .08, .05, _dark, id: 't028_016');
  b.box(4.13, .30, 1.69, .13, .08, .05, _dark, id: 't028_016');
  b.cylinder(
    3.95,
    .33,
    1.83,
    .22,
    .045,
    _steel,
    id: 't028_016',
    topRadius: .17,
  );
  b.cylinder(3.95, .33, 1.88, .055, .06, _dark, id: 't028_016');
  // Kettle: tapered metal body, spout and handle.
  b.cylinder(
    4.55,
    .92,
    1.46,
    .206,
    .28,
    const Color(0xffd4a454),
    id: 't028_017',
    topRadius: .16,
  );
  b.cylinder(4.55, .92, 1.74, .16, .07, _steel, id: 't028_017', topRadius: .1);
  b.box(4.67, 1.03, 1.57, .20, .08, .10, _steel, id: 't028_017');
  b.box(4.86, 1.03, 1.63, .065, .08, .10, _steel, id: 't028_017');
  b.box(4.41, .89, 1.70, .045, .07, .27, _dark, id: 't028_017');
  b.box(4.65, .89, 1.70, .045, .07, .27, _dark, id: 't028_017');
  b.box(4.41, .89, 1.95, .28, .07, .05, _dark, id: 't028_017');
  // Over-stove microwave and its readable separate door and controls.
  const mw = 't028_013';
  b.box(3.65, .035, 2.71, 1.30, .68, .66, _steel, id: mw);
  b.box(3.72, .72, 2.79, .83, .035, .48, _dark, id: mw);
  b.box(3.80, .758, 2.84, .67, .012, .36, _glass, id: mw);
  b.box(4.59, .72, 2.79, .28, .04, .48, _porcelain, id: mw);
  b.box(4.64, .765, 3.14, .18, .01, .07, _dark, id: mw);
  for (var j = 0; j < 3; j++)
    for (var i = 0; i < 2; i++) {
      {
        b.box(
          4.64 + i * .09,
          .765,
          2.85 + j * .08,
          .05,
          .015,
          .045,
          _steel,
          id: mw,
        );
      }
    }
  // Refrigerator and separate freezer door.
  const fridge = 't028_09', freezer = 't028_010';
  b.box(6.1, .11, .08, 1.72, 1.61, 3.12, _porcelain, id: fridge);
  b.box(6.13, 1.73, .17, 1.66, .10, 1.97, _ivory, id: fridge);
  b.box(6.13, 1.73, 2.19, 1.66, .10, .92, _ivory, id: freezer);
  b.box(6.26, 1.85, 1.48, .07, .08, .52, _steel, id: fridge);
  b.box(6.26, 1.85, 2.33, .07, .08, .52, _steel, id: freezer);
  b.box(6.66, 1.85, 1.26, .58, .03, .44, _dark, id: fridge);
  b.box(6.75, 1.887, 1.33, .40, .02, .25, _glass, id: fridge);
  // Drawer faces replace the middle base doors.
  for (var i = 0; i < 3; i++) {
    b.box(2.64, 1.26, .24 + i * .29, .95, .045, .25, _panel, id: 't028_023');
    b.box(2.96, 1.32, .36 + i * .29, .30, .045, .045, _brass, id: 't028_023');
  }
  // Coffee maker and glass carafe.
  const coffee = 't028_011';
  b.box(1.46, .20, 1.37, .60, .64, .09, _dark, id: coffee);
  b.box(1.46, .20, 1.46, .19, .64, .72, _dark, id: coffee);
  b.box(1.46, .20, 2.14, .60, .64, .16, _dark, id: coffee);
  b.cylinder(1.82, .51, 1.46, .20, .42, _glass, id: coffee, topRadius: .15);
  b.cylinder(1.82, .51, 1.47, .18, .21, const Color(0xff79543d), id: coffee);
  b.box(2.0, .47, 1.64, .11, .08, .18, _dark, id: coffee);
  // Blender and toaster oven.
  const blender = 't028_012';
  b.cylinder(2.42, .50, 1.37, .25, .20, _steel, id: blender);
  b.cylinder(
    2.42,
    .50,
    1.57,
    .18,
    .49,
    _glass,
    id: blender,
    topRadius: .23,
    sides: 12,
  );
  b.cylinder(2.42, .50, 2.06, .24, .065, _dark, id: blender);
  b.box(2.64, .47, 1.68, .09, .07, .33, _steel, id: blender);
  const toasterOven = 't028_015';
  b.box(2.80, .19, 1.37, .73, .67, .51, _steel, id: toasterOven);
  b.box(2.86, .87, 1.45, .51, .025, .33, _dark, id: toasterOven);
  b.box(2.91, .90, 1.49, .41, .015, .24, _glass, id: toasterOven);
  b.box(2.91, .93, 1.81, .41, .05, .04, _steel, id: toasterOven);
  b.box(3.40, .88, 1.50, .06, .045, .12, _dark, id: toasterOven);
  // Paper towels, dish drainer, and toaster on long work surface.
  const towels = 't028_02';
  b.cylinder(.52, 1.49, 1.37, .18, .54, _porcelain, id: towels);
  b.cylinder(.52, 1.49, 1.91, .059, .015, _oak, id: towels);
  b.box(.51, 1.61, 1.40, .27, .035, .47, _porcelain, id: towels);
  const drainer = 't028_03';
  b.box(.17, 3.25, 1.37, .91, .79, .055, _steel, id: drainer);
  for (var i = 0; i < 6; i++) {
    b.box(.22, 3.29 + i * .12, 1.43, .80, .025, .15, _steel, id: drainer);
  }
  for (var i = 0; i < 4; i++) {
    b.box(.31, 3.31 + i * .17, 1.47, .59, .07, .40, _porcelain, id: drainer);
    b.box(.34, 3.30 + i * .17, 1.86, .53, .09, .02, _porcelain, id: drainer);
  }
  const toaster = 't028_07';
  b.box(.22, 4.39, 1.37, .70, .46, .37, _steel, id: toaster);
  for (var i = 0; i < 2; i++) {
    b.box(.30, 4.47 + i * .17, 1.745, .53, .055, .007, _dark, id: toaster);
  }
  b.box(.94, 4.52, 1.53, .045, .10, .045, _dark, id: toaster);
  // Island, wood top, inset panels, independent cutting board and pan.
  b.box(3.14, 3.15, .06, 2.10, 1.60, 1.13, _ocean, id: 't028_01');
  for (var i = 0; i < 5; i++) {
    b.box(3.25 + i * .39, 4.76, .18, .32, .045, .87, _panel, id: 't028_01');
  }
  b.box(3.00, 2.98, 1.18, 2.40, 1.92, .15, _oak, id: 't028_022');
  b.box(3.22, 3.18, 1.33, .91, .68, .045, _ivory, id: 't028_027');
  b.box(
    3.29,
    3.24,
    1.38,
    .77,
    .56,
    .018,
    const Color(0xffd3ac79),
    id: 't028_027',
  );
  const pan = 't028_024';
  b.vessel(
    4.71,
    3.52,
    1.33,
    .34,
    .11,
    _dark,
    const Color(0xff4d626b),
    id: pan,
    wall: .025,
  );
  b.box(4.69, 3.82, 1.39, .13, .49, .07, _dark, id: pan);
  // Stand mixer, bowl and food processor are actual distinct volumes.
  const mixer = 't028_025';
  b.box(3.25, 4.18, 1.33, .78, .54, .065, _porcelain, id: mixer);
  b.box(3.25, 4.18, 1.40, .23, .54, .65, _porcelain, id: mixer);
  b.box(3.25, 4.18, 1.99, .78, .54, .22, _porcelain, id: mixer);
  b.vessel(3.79, 4.44, 1.40, .23, .37, _steel, _dark, id: mixer);
  b.cylinder(3.79, 4.44, 1.77, .035, .22, _steel, id: mixer, sides: 12);
  const processor = 't028_026';
  b.box(4.43, 4.13, 1.33, .66, .56, .18, _steel, id: processor);
  b.cylinder(4.75, 4.40, 1.51, .26, .42, _glass, id: processor, topRadius: .28);
  b.cylinder(4.75, 4.40, 1.93, .28, .055, _dark, id: processor);
  b.cylinder(4.75, 4.40, 1.98, .085, .18, _glass, id: processor);
  b.box(5.01, 4.38, 1.59, .10, .09, .27, _steel, id: processor);
  // Decorative plants and small wood accents make the scene lived-in.
  void plant(double x, double y, double z) {
    b.cylinder(x, y, z, .14, .26, const Color(0xffbb805f), topRadius: .20);
    b.cylinder(x, y, z + .25, .18, .025, const Color(0xff69513b));
    for (var i = 0; i < 5; i++) {
      final dx = [-.12, .10, -.05, .14, 0.0][i],
          dy = [.03, -.13, .14, .09, 0.0][i];
      b.face([
        V3(x, y, z + .26),
        V3(x + dx - .05, y + dy, z + .49),
        V3(x + dx, y + dy, z + .69),
        V3(x + dx + .05, y + dy, z + .47),
      ], _leaf);
      b.face([
        V3(x + dx + .05, y + dy, z + .47),
        V3(x + dx, y + dy, z + .69),
        V3(x + dx - .05, y + dy, z + .49),
        V3(x, y, z + .26),
      ], _leaf);
    }
  }

  plant(.37, 5.45, 1.37);
  plant(5.42, .37, 1.37);
  plant(3.24, .31, 3.77);
  return b;
}
