import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';

import '../data/models.dart';
import 'course_scene.dart';

Future<Uint8List> readVerifiedCourseSceneBytes(CourseSceneAsset asset) async {
  final file = File(asset.path);
  requireData(
    asset.width > 0 &&
        asset.width <= 1600 &&
        asset.height > 0 &&
        asset.height <= 1600 &&
        asset.bytes > 0 &&
        asset.bytes <= 4 * 1024 * 1024 &&
        await FileSystemEntity.type(file.path, followLinks: false) ==
            FileSystemEntityType.file &&
        await file.length() == asset.bytes,
    'Missing reviewed scene',
  );
  final data = await file.readAsBytes();
  requireData(
    data.length == asset.bytes &&
        sha256.convert(data).toString() == asset.sha256,
    'Reviewed scene digest mismatch',
  );
  // Verify actual decoded geometry rather than trusting the index's labels.
  final codec = await ui.instantiateImageCodec(data);
  try {
    requireData(codec.frameCount == 1, 'Animated scenes are not supported');
    final frame = await codec.getNextFrame();
    try {
      requireData(
        frame.image.width == asset.width && frame.image.height == asset.height,
        'Reviewed scene dimensions mismatch',
      );
    } finally {
      frame.image.dispose();
    }
  } finally {
    codec.dispose();
  }
  return data;
}
