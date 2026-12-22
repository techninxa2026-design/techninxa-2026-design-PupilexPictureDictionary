import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'models.dart';
import 'packs.dart';

/// PXPK1: 8-byte magic, uint32 big-endian signed manifest size, UTF-8 manifest,
/// then the exact payload bytes in signed manifest file order. No ZIP paths,
/// compression, implicit entries, or unsigned metadata.
const packMagic = <int>[80, 88, 80, 75, 49, 13, 10, 0];
const maxPackManifestBytes = 8 * 1024 * 1024;

class PackTransport {
  final StreamIterator<List<int>> _stream;
  List<int> _chunk = const [];
  int _offset = 0;
  bool _ended = false, _closed = false, _entriesOpened = false;
  late final PackManifest manifest;
  final bool Function()? cancelled;

  PackTransport._(Stream<List<int>> stream, this.cancelled)
    : _stream = StreamIterator(stream);

  void _check() => requireData(
    !_closed && !(cancelled?.call() ?? false), 'Pack import cancelled',
  );

  static Future<PackTransport> open(
    Stream<List<int>> stream, {
    bool Function()? cancelled,
  }) async {
    final reader = PackTransport._(stream, cancelled);
    try {
      final prefix = await reader._readExact(12);
      requireData(
        List.generate(8, (i) => prefix[i] == packMagic[i]).every((v) => v),
        'Invalid pack transport',
      );
      final length = ByteData.sublistView(prefix).getUint32(8);
      requireData(length > 0 && length <= maxPackManifestBytes,
          'Manifest size out of bounds');
      final raw = await reader._readExact(length);
      final text = utf8.decode(raw);
      reader.manifest = PackManifest.parse(jsonMap(jsonDecode(text)));
      return reader;
    } catch (_) {
      await reader.close();
      rethrow;
    }
  }

  Future<bool> _advance() async {
    _check();
    while (_offset >= _chunk.length && !_ended) {
      if (!await _stream.moveNext()) {
        _ended = true;
        break;
      }
      _check();
      _chunk = _stream.current;
      _offset = 0;
    }
    return !_ended;
  }

  Stream<List<int>> _take(int count) async* {
    var remaining = count;
    while (remaining > 0) {
      requireData(await _advance(), 'Truncated package');
      final available = _chunk.length - _offset;
      var n = remaining < available ? remaining : available;
      if (n > 65536) n = 65536;
      final bytes = _chunk.sublist(_offset, _offset + n);
      _offset += n;
      remaining -= n;
      yield bytes;
    }
  }

  Future<Uint8List> _readExact(int count) async {
    final out = BytesBuilder(copy: false);
    await for (final part in _take(count)) {
      out.add(part);
    }
    return out.takeBytes();
  }

  Stream<PackEntry> entries() async* {
    requireData(!_entriesOpened, 'Pack transport already consumed');
    _entriesOpened = true;
    for (final file in manifest.files) {
      _check();
      yield PackEntry(file.path, _take(file.bytes));
    }
    // Checked before PackInstaller may publish an active pointer.
    requireData(!await _advance(), 'Trailing unsigned package bytes');
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    await _stream.cancel();
  }
}
