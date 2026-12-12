import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'mesh_world.dart';

/// Small modeling primitives shared by the three food collections.
const meatRed = Color(0xffb95d55),
    fat = Color(0xfff2d6b2),
    skin = Color(0xffe7ba94),
    roast = Color(0xffb76b39),
    rind = Color(0xff80503b),
    sea = Color(0xff829fab),
    cream = Color(0xfff2e5c9),
    green = Color(0xff528451),
    dark = Color(0xff344653),
    orange = Color(0xffe9955e),
    red = Color(0xffc65e53),
    blue = Color(0xff5488ae);

/// Ellipsoid with optional deterministic material variation.
void foodOval(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double rx,
  double ry,
  double rz,
  Color col, {
  int sides = 16,
  int rows = 8,
  Color Function(int, int)? tint,
}) {
  final rings = [
    for (var j = 0; j <= rows; j++)
      [
        for (var i = 0; i < sides; i++)
          V3(
            x +
                rx *
                    math.max(.01, math.sin(j * math.pi / rows)) *
                    math.cos(i * 2 * math.pi / sides),
            y +
                ry *
                    math.max(.01, math.sin(j * math.pi / rows)) *
                    math.sin(i * 2 * math.pi / sides),
            z + rz * (1 - math.cos(j * math.pi / rows)),
          ),
      ],
  ];
  b.face(rings.first.reversed.toList(), col, id: id);
  b.face(rings.last, col, id: id);
  for (var j = 0; j < rows; j++)
    for (var i = 0; i < sides; i++) {
      final k = (i + 1) % sides;
      b.face(
        [rings[j][i], rings[j][k], rings[j + 1][k], rings[j + 1][i]],
        tint?.call(j, i) ?? col,
        id: id,
      );
    }
}

/// Extruded convex outline, expressed in xy plane with thickness in z.
void foodPrism(
  MeshBuilder b,
  String id,
  List<Offset> outline,
  double z,
  double h,
  Color top, {
  Color? edge,
}) {
  final p = outline.map((v) => V3(v.dx, v.dy, z)).toList(),
      q = outline.map((v) => V3(v.dx, v.dy, z + h)).toList();
  b.face(p.reversed.toList(), edge ?? top, id: id);
  b.face(q, top, id: id);
  for (var i = 0; i < p.length; i++) {
    final j = (i + 1) % p.length;
    b.face([p[i], p[j], q[j], q[i]], edge ?? top, id: id);
  }
}

/// Round rod along an arbitrary 3D axis, with capped ends.
void foodRod(
  MeshBuilder b,
  String id,
  V3 a,
  V3 z,
  double radius,
  Color col, {
  int sides = 10,
}) {
  final axis = (z - a).normal,
      base = axis
          .cross(axis.z.abs() > .8 ? const V3(1, 0, 0) : const V3(0, 0, 1))
          .normal,
      other = axis.cross(base).normal;
  List<V3> ring(V3 v) => [
    for (var i = 0; i < sides; i++)
      V3(
        v.x +
            radius *
                (base.x * math.cos(i * 2 * math.pi / sides) +
                    other.x * math.sin(i * 2 * math.pi / sides)),
        v.y +
            radius *
                (base.y * math.cos(i * 2 * math.pi / sides) +
                    other.y * math.sin(i * 2 * math.pi / sides)),
        v.z +
            radius *
                (base.z * math.cos(i * 2 * math.pi / sides) +
                    other.z * math.sin(i * 2 * math.pi / sides)),
      ),
  ];
  final p = ring(a), q = ring(z);
  b.face(p.reversed.toList(), col, id: id);
  b.face(q, col, id: id);
  for (var i = 0; i < sides; i++) {
    final j = (i + 1) % sides;
    b.face([p[i], p[j], q[j], q[i]], col, id: id);
  }
}

void foodPlate(MeshBuilder b, String id, {double radius = .86}) {
  b.vessel(
    0,
    0,
    0,
    radius,
    .09,
    const Color(0xffe2e9e8),
    cream,
    id: id,
    wall: .04,
  );
}

void foodSlice(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double rx,
  double ry,
  double h,
  Color col, {
  Color edge = rind,
  int sides = 24,
}) {
  final outline = [
    for (var i = 0; i < sides; i++)
      Offset(
        x + rx * math.cos(i * 2 * math.pi / sides),
        y + ry * math.sin(i * 2 * math.pi / sides),
      ),
  ];
  foodPrism(b, id, outline, z, h, col, edge: edge);
}
