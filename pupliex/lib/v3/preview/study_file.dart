import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../core/repository.dart';
import '../data/models.dart' show requireData, jsonMap, records;
import '../transition/generated_word_images.dart';
import 'private_glossary.dart';
import 'private_scenes.dart';

/// Only an exact developer-selected revision can augment the local preview.
/// A .pxstudy file cannot authorize release, supply trust keys or grant XP.
const studyRevision = String.fromEnvironment(
  'PUPILEX_STUDY_SHA256',
  defaultValue:
      '8f92fe9cfedebeb9bb8fee12ad13aef29a7a8a1c0da27be725379c407aebdc72',
);
const _limit = 192 * 1024 * 1024;
const _source = 'assets/data/pupilex.json';
typedef _Slice = ({int offset, int length});

typedef StudyContent = ({Repository repo, GeneratedWordImages images});

/// Fixed-order, bounded slices in one file. Never extracts a supplied path.
/// The ordinary Flutter asset bundle retains every non-study asset.
final class StudyFile extends CachingAssetBundle {
  final AssetBundle _base;
  File _file;
  final Map<String, _Slice> _sections = {};
  StudyFile._(this._base, this._file);

  // Keep the first frame and cancel action responsive on slower phones.
  static Future<String> _hash(String path) async =>
      (await sha256.bind(File(path).openRead()).first).toString();

  static Future<StudyFile> open(
    File file, {
    AssetBundle? base,
    String expected = studyRevision,
  }) async {
    requireData(kDebugMode, 'Development only');
    final size = await file.length();
    requireData(
      size > 20 &&
          size <= _limit &&
          RegExp(r'^[a-f0-9]{64}$').hasMatch(expected),
      'Invalid study file',
    );
    final actual = await compute(_hash, file.path);
    requireData(actual == expected, 'Study file does not match this build');
    final bundle = StudyFile._(base ?? rootBundle, file);
    final header = await bundle._read((offset: 0, length: 20));
    requireData(
      ascii.decode(Uint8List.sublistView(header, 0, 8)) == 'PXSTUDY1',
      'Invalid format',
    );
    var position = 20;
    void section(String name, int count, int max) {
      requireData(
        count > 0 &&
            count <= max &&
            position + count <= size &&
            !bundle._sections.containsKey(name),
        'Invalid section',
      );
      bundle._sections[name] = (offset: position, length: count);
      position += count;
    }

    section(_source, header.getUint32(8), 8388608);
    section(PrivateGlossary.path, header.getUint32(12), 2097152);
    section(PrivateScenes.index, header.getUint32(16), 4194304);
    final index = jsonMap(
      jsonDecode(await bundle.loadString(PrivateScenes.index, cache: false)),
    );
    final rows = records(index, 'pages');
    requireData(
      index['version'] == 1 &&
          index['mode'] == 'development-preview' &&
          index['gradedEligibility'] == false &&
          rows.isNotEmpty &&
          rows.length <= 512,
      'Invalid study index',
    );
    for (final row in rows) {
      final hash = row['sha256'] as String;
      final format = row['format'] as String;
      requireData(
        RegExp(r'^[a-f0-9]{64}$').hasMatch(hash) &&
            {'png', 'webp'}.contains(format),
        'Invalid image name',
      );
      section(
        '${PrivateScenes.directory}private-$hash.$format',
        row['bytes'] as int,
        33554432,
      );
    }
    requireData(position == size, 'Unexpected trailing data');
    return bundle;
  }

  Future<ByteData> _read(_Slice slice) async {
    final reader = await _file.open();
    try {
      await reader.setPosition(slice.offset);
      final bytes = await reader.read(slice.length);
      requireData(bytes.length == slice.length, 'Study data missing');
      return ByteData.sublistView(bytes);
    } finally {
      await reader.close();
    }
  }

  @override
  Future<ByteData> load(String key) {
    final section = _sections[key];
    return section == null ? _base.load(key) : _read(section);
  }

  Future<StudyContent> content() async {
    final repo = await Repository.load(bundle: this);
    final images = await GeneratedWordImages.load(
      repo,
      bundle: this,
      studyAssets: _sections.keys,
    );
    requireData(
      images != null &&
          images.count == repo.wordCount &&
          images.glossary?.count == repo.wordCount,
      'Incomplete study library',
    );
    final scenes = await images!.scenes;
    requireData(
      scenes != null && scenes.pages.length == _sections.length - 3,
      'Incomplete study pages',
    );
    return (repo: repo, images: images);
  }
}

final class StudyCancelled implements Exception {
  const StudyCancelled();
}

/// A failed file selection leaves the previous dictionary and progress intact.
final class StudyStore {
  StudyStore(this.directory);
  final Directory directory;
  File get _active => File('${directory.path}/owner-study.pxstudy');
  bool _busy = false;

  Future<StudyContent?> installed({VoidCallback? onReading}) async {
    if (!kDebugMode || !await _active.exists()) return null;
    onReading?.call();
    return (await StudyFile.open(_active)).content();
  }

  Future<StudyContent> install(
    Stream<List<int>> input, {
    required int size,
    required bool Function() cancelled,
    void Function(int)? onBytes,
  }) async {
    requireData(
      kDebugMode && !_busy && size > 20 && size <= _limit,
      'Invalid study import',
    );
    _busy = true;
    Directory? staging;
    void check() {
      if (cancelled()) throw const StudyCancelled();
    }

    try {
      check();
      await directory.create(recursive: true);
      staging = await directory.createTemp('incoming-');
      final temp = File('${staging.path}/candidate');
      final writer = await temp.open(mode: FileMode.writeOnly);
      var written = 0;
      try {
        await for (final chunk in input) {
          check();
          written += chunk.length;
          requireData(written <= size, 'File grew during import');
          await writer.writeFrom(chunk);
          onBytes?.call(written);
        }
        requireData(written == size, 'Truncated import');
        await writer.flush();
      } finally {
        await writer.close();
      }
      check();
      final bundle = await StudyFile.open(temp);
      check();
      final content = await bundle.content();
      check();
      // Both paths are on the same filesystem. This is the only commit.
      bundle._file = await temp.rename(_active.path);
      return content;
    } finally {
      _busy = false;
      if (staging != null) {
        try {
          await staging.delete(recursive: true);
        } on FileSystemException {
          /* Keep active data intact. */
        }
      }
    }
  }
}
