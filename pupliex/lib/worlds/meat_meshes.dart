import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'mesh_world.dart';
import 'food_geometry.dart';

const meatMeshIds = <String>{
  't039_01',
  't039_02',
  't039_03',
  't039_04',
  't039_05',
  't039_06',
  't039_07',
  't039_08',
  't039_09',
  't039_010',
  't039_011',
  't039_012',
  't039_013',
  't039_014',
  't039_015',
  't039_016',
  't039_017',
  't039_018',
  't039_019',
  't039_020',
  't039_021',
  't039_022',
  't039_023',
  't039_024',
  't039_025',
};

List<MeshFace> meatMeshFaces(String id) => meatMeshIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_build(id).faces),
      )
    : const [];
const _pink = Color(0xffd98a80),
    _deep = Color(0xff8e4546),
    _bone = Color(0xfff5e9d6);
void _cut(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double w,
  double d,
  double h,
  Color col, {
  bool bone = false,
}) {
  final points = [
    Offset(x - w * .43, y - d * .38),
    Offset(x + w * .18, y - d * .5),
    Offset(x + w * .48, y - d * .18),
    Offset(x + w * .46, y + d * .22),
    Offset(x + w * .1, y + d * .48),
    Offset(x - w * .38, y + d * .36),
    Offset(x - w * .5, y),
  ];
  foodPrism(b, id, points, z, h, col, edge: rind);
  for (var i = 0; i < 3; i++) {
    final xx = x - w * .24 + i * w * .22;
    foodRod(
      b,
      id,
      V3(xx, y - d * .15, z + h + .005),
      V3(xx + w * .10, y + d * .16, z + h + .008),
      .013,
      fat,
      sides: 6,
    );
  }
  if (bone) {
    b.cylinder(
      x + w * .18,
      y + .03,
      z + h,
      .13,
      .025,
      _bone,
      id: id,
      sides: 14,
    );
  }
}

void _drum(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  Color col, {
  double scale = 1,
}) {
  foodOval(b, id, x, y, z, .30 * scale, .43 * scale, .24 * scale, col);
  foodRod(
    b,
    id,
    V3(x, y + .20 * scale, z + .20 * scale),
    V3(x, y + .72 * scale, z + .15 * scale),
    .087 * scale,
    _bone,
  );
  for (final d in [-.065, .065]) {
    foodOval(
      b,
      id,
      x + d * scale,
      y + .72 * scale,
      z + .09 * scale,
      .10 * scale,
      .10 * scale,
      .09 * scale,
      _bone,
      sides: 10,
    );
  }
}

void _bird(
  MeshBuilder b,
  String id,
  Color col, {
  double scale = 1,
  bool duck = false,
  bool turkey = false,
}) {
  foodOval(
    b,
    id,
    0,
    0,
    .12,
    .62 * scale,
    .78 * scale,
    .46 * scale,
    col,
    tint: (j, i) => Color.lerp(col, roast, (j + i) % 6 == 0 ? .12 : 0)!,
  );
  for (final s in [-1, 1]) {
    foodOval(
      b,
      id,
      s * .50 * scale,
      -.04,
      .19,
      .22 * scale,
      .47 * scale,
      .23 * scale,
      col,
    );
    _drum(b, id, s * .38 * scale, .33 * scale, .13, col, scale: .82 * scale);
  }
  if (duck) {
    foodOval(
      b,
      id,
      0,
      -.66 * scale,
      .13,
      .23 * scale,
      .34 * scale,
      .22 * scale,
      col,
    );
  }
  if (turkey) {
    foodOval(
      b,
      id,
      0,
      .62 * scale,
      .20,
      .32 * scale,
      .26 * scale,
      .18 * scale,
      col,
    );
  }
}

MeshBuilder _build(String id) {
  final b = MeshBuilder();
  switch (id) {
    case 't039_01':
      foodOval(b, id, -.28, 0, 0, .69, .51, .44, rind);
      foodSlice(b, id, .21, 0, .10, .47, .45, .36, meatRed);
      for (var i = 0; i < 3; i++) {
        foodSlice(
          b,
          id,
          .45 + i * .16,
          .28 + i * .15,
          .025 + i * .07,
          .34,
          .27,
          .06,
          meatRed,
        );
      }
      break;
    case 't039_02':
      _cut(b, id, 0, 0, .04, 1.50, .96, .29, meatRed);
      break;
    case 't039_03':
      for (var i = 0; i < 7; i++) {
        _cut(
          b,
          id,
          (i % 3 - 1) * .48,
          (i ~/ 3 - 1) * .46,
          .02,
          .43,
          .42,
          .35 + (i % 2) * .08,
          meatRed,
        );
      }
      break;
    case 't039_04':
      for (var i = 0; i < 30; i++) {
        final a = i * 2.399,
            r = .57 * math.sqrt(i / 30),
            x = r * math.cos(a),
            y = r * math.sin(a);
        foodOval(
          b,
          id,
          x,
          y,
          .02 + (1 - r) * .16,
          .17,
          .12,
          .12,
          i % 4 == 0 ? _pink : meatRed,
          sides: 10,
          rows: 5,
        );
      }
      break;
    case 't039_05':
      for (var i = 0; i < 5; i++) {
        final x = (i - 2) * .29;
        foodRod(b, id, V3(x, -.55, .09), V3(x, .69, .17), .075, _bone);
        foodOval(b, id, x, -.08, .07, .20, .52, .22, meatRed, sides: 12);
      }
      break;
    case 't039_06':
      _cut(b, id, -.38, -.19, .025, .85, .75, .12, _pink);
      _cut(b, id, .36, .21, .09, .85, .72, .12, _pink);
      break;
    case 't039_07':
      foodOval(b, id, -.37, 0, .025, .53, .39, .15, _deep);
      foodOval(b, id, .40, .12, .03, .51, .32, .15, const Color(0xff783a40));
      break;
    case 't039_08':
      foodPrism(
        b,
        id,
        const [
          Offset(-.7, -.40),
          Offset(.52, -.48),
          Offset(.72, .25),
          Offset(.38, .48),
          Offset(-.62, .42),
        ],
        .04,
        .12,
        cream,
      );
      for (var j = 0; j < 6; j++)
        for (var i = 0; i < 8; i++) {
          final x = -.51 + i * .14, y = -.32 + j * .13;
          b.vessel(
            x,
            y,
            .16,
            .078,
            .075,
            fat,
            _bone,
            id: id,
            wall: .018,
            sides: 6,
          );
        }
      break;
    case 't039_09':
      foodOval(b, id, -.28, 0, 0, .70, .59, .48, roast);
      foodSlice(b, id, .27, .09, .10, .48, .45, .39, _pink, edge: fat);
      b.cylinder(.27, .09, .49, .13, .035, _bone, id: id);
      break;
    case 't039_010':
      _cut(b, id, -.36, -.08, .04, .93, .72, .23, _pink, bone: true);
      _cut(b, id, .39, .20, .13, .90, .73, .23, _pink, bone: true);
      break;
    case 't039_011':
      for (var j = 0; j < 3; j++) {
        final y = (j - 1) * .34;
        for (var i = 0; i < 8; i++) {
          final x = -.85 + i * .22, z = .07 + .045 * math.sin(i * 1.8);
          b.box(x, y, z, .23, .29, .05, _pink, id: id);
          b.box(x, y + .07, z + .05, .23, .06, .018, fat, id: id);
          b.box(x, y + .20, z + .05, .23, .045, .018, _deep, id: id);
        }
      }
      break;
    case 't039_012':
      for (var i = 0; i < 3; i++) {
        final y = (i - 1) * .34;
        for (var j = 0; j < 7; j++) {
          final x = -.68 + j * .225;
          foodOval(
            b,
            id,
            x,
            y + .08 * math.sin(j * math.pi / 6),
            .04,
            .19,
            .16,
            .15,
            const Color(0xffad6651),
            sides: 12,
            rows: 7,
          );
        }
      }
      break;
    case 't039_013':
      _drum(b, id, -.38, -.10, .05, meatRed, scale: 1.12);
      _drum(b, id, .38, -.10, .05, meatRed, scale: 1.12);
      break;
    case 't039_014':
      foodOval(b, id, 0, -.20, .02, .58, .68, .36, meatRed);
      foodRod(b, id, const V3(0, .24, .29), const V3(0, .98, .20), .16, _bone);
      foodOval(b, id, 0, .98, .10, .22, .16, .13, _bone);
      break;
    case 't039_015':
      for (var i = 0; i < 3; i++) {
        final x = (i - 1) * .52;
        foodRod(b, id, V3(x, .04, .12), V3(x, .75, .12), .065, _bone);
        _cut(b, id, x, -.20, .05, .52, .60, .20, meatRed, bone: true);
      }
      break;
    case 't039_016':
      _bird(b, id, skin);
      break;
    case 't039_017':
      _bird(b, id, const Color(0xffcfa582), scale: 1.3, turkey: true);
      break;
    case 't039_018':
      _bird(b, id, const Color(0xffceb398), scale: .92, duck: true);
      break;
    case 't039_019':
      for (final x in [-.43, .43]) {
        foodOval(b, id, x, 0, .03, .44, .57, .22, _pink);
      }
      break;
    case 't039_020':
      for (final x in [-.46, .46]) {
        foodOval(b, id, x, -.20, .025, .21, .42, .15, skin);
        foodRod(b, id, V3(x, -.02, .12), V3(x + .26, .50, .12), .115, skin);
        foodOval(b, id, x + .27, .52, .06, .13, .18, .085, skin);
      }
      break;
    case 't039_021':
      for (final x in [-.43, .43]) {
        foodOval(b, id, x, 0, .03, .42, .40, .27, skin);
        foodSlice(b, id, x, .03, .46, .17, .18, .035, _pink, edge: _bone);
      }
      break;
    case 't039_022':
      _drum(b, id, -.42, -.23, .03, skin);
      _drum(b, id, .42, -.23, .03, skin);
      break;
    case 't039_023':
      for (var i = 0; i < 4; i++) {
        final x = (i % 2 - .5) * .60, y = (i ~/ 2 - .5) * .55;
        foodOval(b, id, x, y, .03, .30, .24, .20, _deep);
        foodOval(b, id, x + .12, y, .18, .14, .13, .07, _pink);
      }
      break;
    case 't039_024':
      foodPlate(b, id, radius: 1.12);
      _bird(b, id, const Color(0xffe7ada4), scale: .80);
      break;
    case 't039_025':
      foodPlate(b, id, radius: 1.12);
      _bird(b, id, roast, scale: .80);
      break;
  }
  return b;
}
