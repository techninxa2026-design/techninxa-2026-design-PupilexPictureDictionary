import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pupliex/v3/data/models.dart';
import 'package:pupliex/v3/preview/private_glossary.dart';
import 'package:pupliex/v3/preview/private_scenes.dart';
import 'package:pupliex/v3/preview/study_file.dart';
import 'package:pupliex/v3/preview/study_start.dart';
import 'package:shared_preferences/shared_preferences.dart';

const illustration = [6, 7, 8, 9];
final hash = sha256.convert(illustration).toString();

List<int> sample({
  bool graded = false,
  String format = 'webp',
  bool duplicate = false,
}) {
  final row = {'bytes': 4, 'format': format, 'sha256': hash};
  final strings = [
    '{}',
    'বাংলা',
    jsonEncode({
      'version': 1,
      'mode': 'development-preview',
      'gradedEligibility': graded,
      'pages': [row, if (duplicate) row],
    }),
  ].map(utf8.encode).toList();
  final header = ByteData(20);
  header.buffer.asUint8List().setAll(0, ascii.encode('PXSTUDY1'));
  for (var i = 0; i < 3; i++) {
    header.setUint32(8 + 4 * i, strings[i].length);
  }
  return [
    ...header.buffer.asUint8List(),
    ...strings.expand((s) => s),
    ...illustration,
    if (duplicate) ...illustration,
  ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('Bounded study bundle', () {
    late Directory directory;
    late File file;
    setUp(() async {
      directory = await Directory.systemTemp.createTemp('pupilex-test-');
      file = File('${directory.path}/owner-study.pxstudy');
    });
    tearDown(() => directory.delete(recursive: true));
    Future<StudyFile> read(List<int> bytes) async => StudyFile.open(
      await file.writeAsBytes(bytes),
      expected: sha256.convert(bytes).toString(),
    );

    test(
      'Reads exact UTF-8 and lazy image slices, rejects unpinned files',
      () async {
        final data = await read(sample());
        expect(await data.loadString('assets/data/pupilex.json'), '{}');
        expect(await data.loadString(PrivateGlossary.path), 'বাংলা');
        final key = '${PrivateScenes.directory}private-$hash.webp';
        expect(Uint8List.sublistView(await data.load(key)), illustration);
        await expectLater(StudyFile.open(file), throwsA(isA<DataViolation>()));
        await file.writeAsBytes([1]);
        await expectLater(data.load(key), throwsA(isA<DataViolation>()));
      },
    );
    test('Rejects invalid magic, section length, duplicates, tails, paths and grading flags', () async {
      for (final input in [
        sample()..[0] = 0,
        sample()..[8] = 255,
        sample()..removeLast(),
        [...sample(), 3],
        sample(graded: true),
        sample(duplicate: true),
        sample(format: '../foo'),
      ]) {
        await expectLater(read(input), throwsA(isA<DataViolation>()));
      }
    });
    test('Cancellation, I/O errors and size mismatches preserve the previous installation', () async {
      await file.writeAsString('keep');
      final store = StudyStore(directory);
      var cancelled = false;
      await expectLater(
        store.install(
          Stream.fromIterable([
            [1],
            [2],
          ]),
          size: 100,
          cancelled: () => cancelled,
          onBytes: (_) => cancelled = true,
        ),
        throwsA(isA<StudyCancelled>()),
      );
      for (final size in [0, 21, 1000, 200 * 1024 * 1024]) {
        await expectLater(
          store.install(
            Stream.value(sample()),
            size: size,
            cancelled: () => false,
          ),
          throwsA(isA<DataViolation>()),
        );
      }
      await expectLater(
        store.install(
          Stream.error(const FileSystemException('test')),
          size: 1024,
          cancelled: () => false,
        ),
        throwsA(isA<FileSystemException>()),
      );
      expect(await file.readAsString(), 'keep');
      expect(directory.listSync(), hasLength(1));
    });
  });

  testWidgets(
    'The Spanish entry screen cancels cleanly and reports a bad file',
    (t) async {
      SharedPreferences.setMockInitialValues({});
      await t.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => t.binding.setSurfaceSize(null));
      t.platformDispatcher.textScaleFactorTestValue = 1.7;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      t.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
      var calls = 0;
      await t.pumpWidget(
        StudyStart(
          language: 'es',
          open: (_) async => fail('Invalid data activated'),
          directory: () async => Directory.systemTemp,
          pick: () async => calls++ == 0
              ? null
              : PlatformFile(
                  name: 'bad',
                  size: 3,
                  readStream: Stream.value([1, 2, 3]),
                ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('Aprende con imágenes'), findsOneWidget);
      expect(
        find.byKey(const ValueKey('explore-sample-lessons')),
        findsOneWidget,
      );
      final import = find.byKey(const ValueKey('import-study'));
      await t.scrollUntilVisible(
        import,
        180,
        scrollable: find.byType(Scrollable).first,
      );
      Future<void> tap() async {
        await t.ensureVisible(import);
        await t.pumpAndSettle();
        await t.tap(import);
        await t.pumpAndSettle();
      }

      await tap();
      expect(find.textContaining('No se pudo abrir'), findsNothing);
      await tap();
      expect(calls, 2);
      expect(find.textContaining('No se pudo abrir'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );
}
