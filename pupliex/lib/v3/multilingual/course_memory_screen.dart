import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../l10n/ui_text.dart';
import '../../theme/haptic_prefs.dart';
import '../data/models.dart';
import 'course_engine.dart';
import 'course_visual_question.dart';
import 'course_session_exit.dart';
import 'course_result_celebration.dart';
import 'language_rules.dart';

class CourseMemoryScreen extends StatefulWidget {
  final CourseMemoryDeck deck;
  final Map<String, CoursePicture> pictures;
  final Future<bool> Function(int, int, bool) onMatch;
  final Future<void> Function(int)? onCompleted;
  final Future<CourseRoundDetails> Function()? onDetails;
  const CourseMemoryScreen({
    super.key,
    required this.deck,
    required this.pictures,
    required this.onMatch,
    this.onCompleted,
    this.onDetails,
  });
  @override
  State<CourseMemoryScreen> createState() => _CourseMemoryState();
}

class _CourseMemoryState extends State<CourseMemoryScreen>
    with WidgetsBindingObserver {
  late final Future<Map<String, Uint8List>> _images = _read();
  final _watch = Stopwatch();
  Timer? _flip, _tick;
  final _matched = <int>{};
  int? _first, _second;
  int _moves = 0, _xp = 0;
  bool _busy = false, _retry = false, _started = false, _assetError = false;
  bool _completionSaved = false, _completionRetry = false;
  bool _confirming = false, _active = true;
  Future<CourseRoundDetails>? _details;
  void _loadDetails() {
    final load = widget.onDetails;
    if (load != null) _details = CourseRoundDetails.observe(load());
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _active = state == AppLifecycleState.resumed;
    if (_active) {
      if (_started && !_assetError && _matched.length < 12 && !_confirming) {
        _watch.start();
      }
    } else {
      _watch.stop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _watch.stop();
    _tick?.cancel();
    _flip?.cancel();
    super.dispose();
  }

  Future<Map<String, Uint8List>> _read() async {
    final result = <String, Uint8List>{};
    for (final tile in widget.deck.tiles.where((t) => t.picture)) {
      final picture = widget.pictures[tile.word.senseId];
      requireData(picture != null, 'Missing reviewed memory picture');
      final file = File(picture!.path);
      requireData(
        picture.bytes > 0 &&
            picture.bytes <= 4 * 1024 * 1024 &&
            await FileSystemEntity.type(file.path, followLinks: false) ==
                FileSystemEntityType.file &&
            await file.length() == picture.bytes,
        'Missing memory asset bytes',
      );
      final raw = await file.readAsBytes();
      requireData(
        raw.length == picture.bytes &&
            sha256.convert(raw).toString() == picture.sha256,
        'Memory asset digest mismatch',
      );
      // Bound the native decode before reading the frame.
      final buffer = await ui.ImmutableBuffer.fromUint8List(raw);
      try {
        final descriptor = await ui.ImageDescriptor.encoded(buffer);
        try {
          requireData(
            descriptor.width > 0 &&
                descriptor.height > 0 &&
                descriptor.width <= 1024 &&
                descriptor.height <= 1024,
            'Memory asset dimensions out of bounds',
          );
          final codec = await descriptor.instantiateCodec();
          try {
            requireData(
              codec.frameCount == 1,
              'Animated assets cannot be graded',
            );
            final frame = await codec.getNextFrame();
            frame.image.dispose();
          } finally {
            codec.dispose();
          }
        } finally {
          descriptor.dispose();
        }
      } finally {
        buffer.dispose();
      }
      result[tile.word.senseId] = raw;
    }
    requireData(result.length == 6, 'Incomplete reviewed memory deck');
    return result;
  }

  void _pick(int index) {
    if (_busy ||
        _confirming ||
        _assetError ||
        _retry ||
        _second != null ||
        _matched.contains(index) ||
        _first == index) {
      return;
    }
    HapticPrefs.play(context, PxHaptic.selection);
    if (!_started) {
      _started = true;
      _watch.start();
      _tick = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted && _watch.isRunning) setState(() {});
      });
    }
    if (_first == null) {
      setState(() => _first = index);
      return;
    }
    setState(() {
      _second = index;
      _moves++;
    });
    if (widget.deck.tiles[_first!].matches(widget.deck.tiles[index])) {
      unawaited(_commit());
    } else {
      HapticPrefs.play(context, PxHaptic.medium);
      _flip = Timer(const Duration(milliseconds: 750), () {
        if (mounted) {
          setState(() {
            _first = null;
            _second = null;
          });
        }
      });
    }
  }

  Future<void> _commit() async {
    if (_busy || _assetError || _first == null || _second == null) return;
    setState(() {
      _busy = true;
      _retry = false;
    });
    try {
      final recorded = await widget.onMatch(_first!, _second!, true);
      if (mounted) {
        HapticPrefs.play(context, PxHaptic.light);
        setState(() {
          _matched.addAll([_first!, _second!]);
          _first = null;
          _second = null;
          if (recorded) _xp += 10;
        });
        if (_matched.length == 12) {
          _watch.stop();
          _tick?.cancel();
          await _saveCompletion();
        }
      }
    } catch (_) {
      if (mounted) setState(() => _retry = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _saveCompletion() async {
    if (_matched.length != 12 || _completionSaved || _assetError) return;
    if (mounted) {
      setState(() {
        _busy = true;
        _completionRetry = false;
      });
    }
    try {
      await widget.onCompleted?.call(_moves);
      if (mounted) {
        setState(() {
          _completionSaved = true;
          _loadDetails();
        });
      }
    } catch (_) {
      if (mounted) setState(() => _completionRetry = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _face(int index, Map<String, Uint8List> bytes) {
    final tile = widget.deck.tiles[index];
    if (!_matched.contains(index) && _first != index && _second != index) {
      return Text('${index + 1}');
    }
    if (tile.picture) {
      return Image.memory(
        bytes[tile.word.senseId]!,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
        cacheWidth: 384,
        errorBuilder: (context, error, stack) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && !_assetError) {
              setState(() => _assetError = true);
              _watch.stop();
              _tick?.cancel();
            }
          });
          return const UiText('Reviewed picture unavailable.');
        },
      );
    }
    return Text(
      tile.word.target.headword,
      textAlign: TextAlign.center,
      locale: Locale(tile.word.target.locale.split('-').first),
      textDirection: localeIsRtl(tile.word.target.locale)
          ? TextDirection.rtl
          : TextDirection.ltr,
      style: const TextStyle(
        fontFamilyFallback: [
          'Noto Sans Bengali',
          'Noto Sans Arabic',
          'sans-serif',
        ],
      ),
    );
  }

  Future<void> _leave() async {
    if (_busy || _confirming) return;
    _watch.stop();
    setState(() => _confirming = true);
    final leave = await confirmReviewedSessionExit(context);
    if (!mounted) return;
    setState(() => _confirming = false);
    if (leave) {
      Navigator.of(context).pop();
      return;
    }
    if (_active && _started && !_assetError && _matched.length < 12) {
      _watch.start();
    }
  }

  @override
  Widget build(BuildContext context) => PopScope<void>(
    canPop: !_busy && (!_started || _completionSaved),
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) unawaited(_leave());
    },
    child: _content(context),
  );

  Widget _content(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: const UiText('Memory match')),
      body: SafeArea(
        child: FutureBuilder(
          future: _images,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const UiText(
                      'Memory match needs six distinct approved illustrations.',
                      key: ValueKey('course-memory-unavailable'),
                      textAlign: TextAlign.center,
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      child: const UiText('Skip without penalty'),
                    ),
                  ],
                ),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final bytes = snapshot.data!;
            return ListView(
              padding: const EdgeInsets.all(12),
              children: [
                const Center(
                  child: UiText(
                    'Match six picture-word pairs',
                    key: ValueKey('course-memory-ready'),
                  ),
                ),
                Wrap(
                  alignment: WrapAlignment.spaceEvenly,
                  spacing: 8,
                  children: [
                    Text('${l.ui334}: $_moves'),
                    Text('${l.ui335}: ${_watch.elapsed.inSeconds}s'),
                    Text('${l.ui336}: ${_matched.length ~/ 2}/6'),
                  ],
                ),
                const SizedBox(height: 8),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final width = (constraints.maxWidth - 16) / 3;
                    final height = math.min(98.0, width * .82);
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (var i = 0; i < 12; i++)
                          SizedBox(
                            width: width,
                            height: height,
                            child: OutlinedButton(
                              key: ValueKey('course-memory-card:$i'),
                              onPressed:
                                  (_busy ||
                                      _assetError ||
                                      _retry ||
                                      _second != null ||
                                      _matched.contains(i) ||
                                      _first == i)
                                  ? null
                                  : () => _pick(i),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.all(4),
                              ),
                              child: _face(i, bytes),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                if (_assetError)
                  const UiText('Picture unavailable — skip without penalty'),
                if (_busy) const LinearProgressIndicator(),
                if (_retry) ...[
                  Text(l.saveFailed),
                  OutlinedButton(
                    onPressed: _assetError ? null : _commit,
                    child: Text(l.retry),
                  ),
                ],
                if (_matched.length == 12) ...[
                  const Center(child: UiText('All six pairs matched!')),
                  if (_completionRetry) ...[
                    Text(l.saveFailed),
                    OutlinedButton(
                      onPressed: _saveCompletion,
                      child: Text(l.retry),
                    ),
                  ],
                  Center(child: Text('XP: $_xp')),
                  if (_completionSaved)
                    CourseRoundDetailsPanel(
                      correct: 0,
                      attempted: 0,
                      memoryCompleted: true,
                      details: _details,
                      retry: () => setState(_loadDetails),
                    ),
                ],
                TextButton(
                  onPressed:
                      _busy || (_matched.length == 12 && !_completionSaved)
                      ? null
                      : () => Navigator.of(context).maybePop(),
                  child: _matched.length == 12
                      ? Text(l.guidedBack)
                      : const UiText('Skip without penalty'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
