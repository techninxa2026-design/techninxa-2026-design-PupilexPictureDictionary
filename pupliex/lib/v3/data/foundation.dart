import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart' as mobile;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'database.dart';

/// Lazy, independent V3 store. The v1 UI remains authoritative until the
/// explicit course cutover; never snapshot a still-changing v1 profile on launch.
final class V3Foundation {
  Future<V3Database>? _opening;
  Future<V3Database> get database => _opening ??= _open();
  Future<V3Database> _open() async {
    final directory = await getApplicationSupportDirectory();
    await directory.create(recursive: true);
    final DatabaseFactory factory;
    if (Platform.isAndroid || Platform.isIOS || Platform.isMacOS) {
      factory = mobile.databaseFactory;
    } else if (Platform.isWindows || Platform.isLinux) {
      sqfliteFfiInit();
      factory = databaseFactoryFfi;
    } else {
      throw UnsupportedError(
        'V3 indexed store requires a supported native platform',
      );
    }
    return V3Database.open(
      factory,
      '${directory.path}${Platform.pathSeparator}pupilex-v3.sqlite',
    );
  }

  /// Invoke only when v1 writes are stopped, flushed and the catalog is ready.
  Future<bool> importLegacyAtCutover(
    String profileId, {
    required int timestamp,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final raw = prefs.getString('pupilex.v1.state');
    if (raw == null) {
      return false;
    }
    return (await database).migrateLegacy(
      profileId: profileId,
      raw: raw,
      recovery: prefs.getString('pupilex.v1.state.recovery'),
      importedAt: timestamp,
    );
  }

  Future<void> close() async {
    final opening = _opening;
    if (opening != null) {
      await (await opening).close();
    }
  }
}
