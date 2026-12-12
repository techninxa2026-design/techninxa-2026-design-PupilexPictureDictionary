import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// A small, offline orthographic mesh renderer. Geometry is authored in world
/// units, with lighting, face visibility and picking using the same projection.
/// No texture downloads, book scans, external 3D engine or platform channel.
class V3 {
  final double x, y, z;
  const V3(this.x, this.y, this.z);
  V3 operator -(V3 b) => V3(x - b.x, y - b.y, z - b.z);
  V3 cross(V3 b) => V3(y * b.z - z * b.y, z * b.x - x * b.z, x * b.y - y * b.x);
  double dot(V3 b) => x * b.x + y * b.y + z * b.z;
  V3 get normal {
    final n = math.sqrt(dot(this));
    return n == 0 ? this : V3(x / n, y / n, z / n);
  }
}

class MeshFace {
  final List<V3> vertices;
  final Color color;
  final String? wordId;
  final int layer;
  MeshFace(this.vertices, this.color, {this.wordId, this.layer = 1});
}

/// Shared LRU for immutable study geometry. Bound both entry count and face
/// count so browsing the full dictionary does not retain thousands of meshes.
/// Active painters keep their own references; eviction never invalidates them.
class MeshGeometryCache {
  final int maxEntries, maxFaces;
  final _entries = <String, List<MeshFace>>{};
  int _faces = 0;
  MeshGeometryCache({this.maxEntries = 128, this.maxFaces = 90000})
    : assert(maxEntries > 0),
      assert(maxFaces > 0);
  int get entries => _entries.length;
  int get faceCount => _faces;
  List<MeshFace> putIfAbsent(String id, List<MeshFace> Function() build) {
    final hit = _entries.remove(id);
    if (hit != null) {
      _entries[id] = hit;
      return hit;
    }
    final value = build();
    if (value.length > maxFaces) {
      return value;
    }
    while (_entries.isNotEmpty &&
        (_entries.length >= maxEntries || _faces + value.length > maxFaces)) {
      final oldest = _entries.keys.first;
      _faces -= _entries.remove(oldest)!.length;
    }
    _entries[id] = value;
    _faces += value.length;
    return value;
  }
}

final studyGeometryCache = MeshGeometryCache();

class MeshBuilder {
  final faces = <MeshFace>[];
  void face(List<V3> v, Color c, {String? id, int layer = 1}) =>
      faces.add(MeshFace(v, c, wordId: id, layer: layer));
  void box(
    double x,
    double y,
    double z,
    double w,
    double d,
    double h,
    Color c, {
    String? id,
    int layer = 1,
  }) {
    final a = V3(x, y, z),
        b = V3(x + w, y, z),
        e = V3(x, y + d, z),
        f = V3(x + w, y + d, z);
    final A = V3(x, y, z + h),
        B = V3(x + w, y, z + h),
        E = V3(x, y + d, z + h),
        F = V3(x + w, y + d, z + h);
    face([a, e, f, b], c, id: id, layer: layer);
    face([A, B, F, E], c, id: id, layer: layer);
    face([b, f, F, B], c, id: id, layer: layer);
    face([e, E, F, f], c, id: id, layer: layer);
    face([a, b, B, A], c, id: id, layer: layer);
    face([a, A, E, e], c, id: id, layer: layer);
  }

  void cylinder(
    double x,
    double y,
    double z,
    double radius,
    double height,
    Color c, {
    String? id,
    int sides = 20,
    double? topRadius,
    int layer = 1,
  }) {
    final tr = topRadius ?? radius;
    final base = <V3>[], top = <V3>[];
    for (var i = 0; i < sides; i++) {
      final a = i * 2 * math.pi / sides;
      base.add(V3(x + radius * math.cos(a), y + radius * math.sin(a), z));
      top.add(V3(x + tr * math.cos(a), y + tr * math.sin(a), z + height));
    }
    face(top, c, id: id, layer: layer);
    for (var i = 0; i < sides; i++) {
      final j = (i + 1) % sides;
      face([base[i], base[j], top[j], top[i]], c, id: id, layer: layer);
    }
  }

  /// Hollow container, including rim, interior and base. Open tops remain open.
  void vessel(
    double x,
    double y,
    double z,
    double radius,
    double height,
    Color c,
    Color inside, {
    String? id,
    double wall = .045,
    int sides = 24,
  }) {
    final outer = <V3>[], inner = <V3>[], base = <V3>[], bottom = <V3>[];
    for (var i = 0; i < sides; i++) {
      final a = i * 2 * math.pi / sides, dx = math.cos(a), dy = math.sin(a);
      outer.add(V3(x + radius * dx, y + radius * dy, z + height));
      inner.add(
        V3(x + (radius - wall) * dx, y + (radius - wall) * dy, z + height),
      );
      base.add(V3(x + radius * dx, y + radius * dy, z));
      bottom.add(
        V3(x + (radius - wall) * dx, y + (radius - wall) * dy, z + wall),
      );
    }
    face(bottom, inside, id: id);
    for (var i = 0; i < sides; i++) {
      final j = (i + 1) % sides;
      face([base[i], base[j], outer[j], outer[i]], c, id: id);
      face([outer[i], outer[j], inner[j], inner[i]], c, id: id);
      face([bottom[j], bottom[i], inner[i], inner[j]], inside, id: id);
    }
  }
}

/// Fixed camera, genuine per-pixel depth testing. The image and picking
/// buffer are constructed together from the original geometry once.
/// Cached vector runs avoid asynchronous asset decode and repeated mesh work.
class MeshWorld {
  static const rasterWidth = 800, rasterHeight = 780;
  static const canvasSize = Size(800, 780);
  final Set<String> ids, visibleIds;
  final List<MeshFace> sourceFaces;
  final List<String> _names;
  final Int32List _owner;
  final ui.Picture _picture;
  final Map<String, Path> _selectionPaths;
  final Map<String, Offset> _visiblePoints;
  MeshWorld._(
    this.ids,
    this.visibleIds,
    this.sourceFaces,
    this._names,
    this._owner,
    this._picture,
    this._selectionPaths,
    this._visiblePoints,
  );
  factory MeshWorld(List<MeshFace> mesh) {
    const camera = V3(1, 1, 1), light = V3(-.4, .65, 1.8);
    Offset raw(V3 v) => Offset((v.x - v.y) * .8660254, (v.x + v.y) * .5 - v.z);
    final points = mesh.expand((f) => f.vertices).map(raw);
    var bounds = Rect.fromPoints(points.first, points.first);
    for (final p in points) {
      bounds = bounds.expandToInclude(Rect.fromPoints(p, p));
    }
    final scale = math.min(724 / bounds.width, 704 / bounds.height);
    Offset screen(V3 v) {
      final p = raw(v);
      return Offset(
        400 + (p.dx - bounds.center.dx) * scale,
        382 + (p.dy - bounds.center.dy) * scale,
      );
    }

    final names = mesh
        .map((f) => f.wordId)
        .whereType<String>()
        .toSet()
        .toList(growable: false);
    final indexes = {for (var i = 0; i < names.length; i++) names[i]: i + 1};
    final length = rasterWidth * rasterHeight;
    final depth = Float32List(length)..fillRange(0, length, -double.infinity);
    final owner = Int32List(length), pixels = Uint32List(length);
    // All authored faces are convex. Triangulation uses a fan; interpolate
    // camera depth inside the projected triangle, including the floor/walls.
    void triangle(
      Offset a,
      Offset b,
      Offset c,
      double za,
      double zb,
      double zc,
      int color,
      int id,
    ) {
      final denominator =
          (b.dy - c.dy) * (a.dx - c.dx) + (c.dx - b.dx) * (a.dy - c.dy);
      if (denominator.abs() < .00001) return;
      final l = math.max(0, math.min(a.dx, math.min(b.dx, c.dx)).floor());
      final r = math.min(
        rasterWidth - 1,
        math.max(a.dx, math.max(b.dx, c.dx)).ceil(),
      );
      final t = math.max(0, math.min(a.dy, math.min(b.dy, c.dy)).floor());
      final bottom = math.min(
        rasterHeight - 1,
        math.max(a.dy, math.max(b.dy, c.dy)).ceil(),
      );
      for (var y = t; y <= bottom; y++) {
        final py = y + .5, row = y * rasterWidth;
        for (var x = l; x <= r; x++) {
          final px = x + .5;
          final u =
              ((b.dy - c.dy) * (px - c.dx) + (c.dx - b.dx) * (py - c.dy)) /
              denominator;
          final v =
              ((c.dy - a.dy) * (px - c.dx) + (a.dx - c.dx) * (py - c.dy)) /
              denominator;
          final w = 1 - u - v;
          if (u < -.00001 || v < -.00001 || w < -.00001) continue;
          final z = u * za + v * zb + w * zc, i = row + x;
          if (z >= depth[i]) {
            depth[i] = z;
            pixels[i] = color;
            owner[i] = id;
          }
        }
      }
    }

    for (final f in mesh) {
      final n = (f.vertices[1] - f.vertices[0])
          .cross(f.vertices[2] - f.vertices[0])
          .normal;
      if (n.dot(camera) <= .0001) continue;
      final illumination = .68 + .32 * math.max(0.0, n.dot(light.normal));
      final color = Color.lerp(
        const Color(0xff29434e),
        f.color,
        illumination,
      )!.toARGB32();
      final p = f.vertices.map(screen).toList(growable: false);
      final z = f.vertices.map((v) => v.dot(camera)).toList(growable: false);
      final id = indexes[f.wordId] ?? 0;
      for (var i = 1; i < p.length - 1; i++) {
        triangle(p[0], p[i], p[i + 1], z[0], z[i], z[i + 1], color, id);
      }
    }
    // Build a compact cached drawing and a precise visible silhouette for
    // each selectable object. Group scanline runs by color rather than draw
    // one rectangle per pixel.
    final colored = <int, Path>{}, selection = <String, Path>{};
    final visible = <String>{},
        pointsById = <String, Offset>{},
        longest = <String, int>{};
    for (var y = 0; y < rasterHeight; y++) {
      final row = y * rasterWidth;
      var x = 0;
      while (x < rasterWidth) {
        final color = pixels[row + x];
        var end = x + 1;
        while (end < rasterWidth && pixels[row + end] == color) {
          end++;
        }
        if (color != 0) {
          (colored[color] ??= Path()).addRect(
            Rect.fromLTRB(x.toDouble(), y.toDouble(), end.toDouble(), y + 1.0),
          );
        }
        x = end;
      }
      x = 0;
      while (x < rasterWidth) {
        final id = owner[row + x];
        var end = x + 1;
        while (end < rasterWidth && owner[row + end] == id) {
          end++;
        }
        if (id > 0) {
          final name = names[id - 1];
          visible.add(name);
          (selection[name] ??= Path()).addRect(
            Rect.fromLTRB(x.toDouble(), y.toDouble(), end.toDouble(), y + 1.0),
          );
          if (end - x > (longest[name] ?? 0)) {
            longest[name] = end - x;
            pointsById[name] = Offset((x + end) / 2, y + .5);
          }
        }
        x = end;
      }
    }
    final recorder = ui.PictureRecorder(), canvas = Canvas(recorder);
    final paint = Paint()..isAntiAlias = false;
    for (final e in colored.entries) {
      paint.color = Color(e.key);
      canvas.drawPath(e.value, paint);
    }
    return MeshWorld._(
      Set.unmodifiable(names),
      Set.unmodifiable(visible),
      List.unmodifiable(mesh),
      List.unmodifiable(names),
      owner,
      recorder.endRecording(),
      Map.unmodifiable(selection),
      Map.unmodifiable(pointsById),
    );
  }
  String? pick(Offset p) {
    if (!p.dx.isFinite ||
        !p.dy.isFinite ||
        !(Offset.zero & canvasSize).contains(p)) {
      return null;
    }
    final id = _owner[p.dy.floor() * rasterWidth + p.dx.floor()];
    return id == 0 ? null : _names[id - 1];
  }

  Offset? visiblePoint(String id) => _visiblePoints[id];
  Rect? boundsOf(String id) => _selectionPaths[id]?.getBounds();
  void paint(Canvas canvas, {String? selected, double pulse = 0}) {
    canvas.drawPicture(_picture);
    final shape = _selectionPaths[selected];
    if (shape != null) {
      canvas.drawPath(
        shape,
        Paint()
          ..isAntiAlias = false
          ..color = const Color(0xffffd880)
              .withValues(alpha: .24 + .14 * pulse),
      );
    }
  }
}

class WorldMeshPainter extends CustomPainter {
  final MeshWorld world;
  final String? selected;
  final double pulse;
  const WorldMeshPainter(this.world, {this.selected, this.pulse = 0});
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(
      size.width / MeshWorld.canvasSize.width,
      size.height / MeshWorld.canvasSize.height,
    );
    final shadow = const Rect.fromLTWH(66, 594, 667, 138);
    canvas.drawOval(
      shadow,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x35415b69), Color(0x00415b69)],
        ).createShader(shadow),
    );
    world.paint(canvas, selected: selected, pulse: pulse);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant WorldMeshPainter old) =>
      old.world != world || old.selected != selected || old.pulse != pulse;
}
