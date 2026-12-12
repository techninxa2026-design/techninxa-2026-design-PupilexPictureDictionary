import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pupliex/worlds/mesh_world.dart';

List<MeshFace> _faces(int n) => List.unmodifiable(
  List.generate(
    n,
    (i) => MeshFace([
      V3(i.toDouble(), 0, 0),
      V3(i.toDouble() + 1, 0, 0),
      V3(i.toDouble(), 1, 0),
    ], Colors.blue),
  ),
);
void main() {
  test(
    'LRU respects entry and face budgets and keeps recently accessed geometry',
    () {
      final cache = MeshGeometryCache(maxEntries: 3, maxFaces: 10);
      final a = cache.putIfAbsent('a', () => _faces(3));
      cache.putIfAbsent('b', () => _faces(3));
      expect(
        cache.putIfAbsent('a', () => throw StateError('cache miss')),
        same(a),
      );
      cache.putIfAbsent('c', () => _faces(4));
      cache.putIfAbsent('d', () => _faces(3));
      expect(cache.entries, 3);
      expect(cache.faceCount, 10);
      expect(
        cache.putIfAbsent('a', () => throw StateError('a evicted')),
        same(a),
      );
      final fresh = cache.putIfAbsent('b', () => _faces(3));
      expect(fresh.length, 3);
      expect(cache.faceCount, lessThanOrEqualTo(10));
      expect(cache.entries, lessThanOrEqualTo(3));
      expect(a.length, 3); // active references survive eviction
    },
  );
  test('Over-budget geometry is usable but not retained', () {
    final cache = MeshGeometryCache(maxEntries: 2, maxFaces: 4);
    final big = cache.putIfAbsent('big', () => _faces(5));
    expect(big.length, 5);
    expect(cache.entries, 0);
    expect(cache.faceCount, 0);
    expect(cache.putIfAbsent('big', () => _faces(6)), hasLength(6));
    expect(cache.entries, 0);
  });
}
