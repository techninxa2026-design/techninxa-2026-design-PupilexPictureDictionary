import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../l10n/ui_text.dart';
import '../data/models.dart';
import 'course_scene.dart';
import 'language_rules.dart';

class CourseScenePracticeScreen extends StatefulWidget {
  final CourseScenePrompt prompt;
  final Future<bool> Function(Offset) onRecord;
  final Future<void> Function()? onListen;
  const CourseScenePracticeScreen({
    super.key,
    required this.prompt,
    required this.onRecord,
    this.onListen,
  });
  @override
  State<CourseScenePracticeScreen> createState() => _CourseScenePracticeState();
}

class _CourseScenePracticeState extends State<CourseScenePracticeScreen> {
  final _transform = TransformationController();
  late final Future<Uint8List> _image = _read();
  bool _frameReady = false, _busy = false, _recorded = false, _retry = false;
  bool _ambiguous = false;
  Offset? _pending;
  Outcome? _outcome;

  Future<Uint8List> _read() async {
    final asset = widget.prompt.asset;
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
      requireData(codec.frameCount == 1, 'Animated scenes cannot be graded');
      final frame = await codec.getNextFrame();
      try {
        requireData(
          frame.image.width == asset.width &&
              frame.image.height == asset.height,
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

  Future<void> _submit(Offset point) async {
    if (!_frameReady ||
        _busy ||
        _outcome != null ||
        (_pending != null && !_retry)) {
      return;
    }
    final grade = gradeScenePoint(
      widget.prompt.asset.scene,
      widget.prompt.target.senseId,
      point,
    );
    if (grade == Outcome.ungraded) {
      setState(() => _ambiguous = true);
      return;
    }
    _pending ??= point;
    setState(() {
      _busy = true;
      _retry = false;
      _ambiguous = false;
    });
    try {
      final recorded = await widget.onRecord(_pending!);
      if (mounted) {
        setState(() {
          _recorded = recorded;
          _outcome = grade;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _retry = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context), asset = widget.prompt.asset;
    final term = widget.prompt.target;
    final region = asset.scene.regions.firstWhere(
      (r) => r.senseId == term.senseId,
    );
    return Scaffold(
      appBar: AppBar(title: Text(l.courseScene)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const UiText('Tap the matching object. Pinch to zoom.'),
            Row(
              children: [
                Expanded(
                  child: Text(
                    term.headword,
                    textDirection: localeIsRtl(term.locale)
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                    locale: Locale(term.locale.split('-').first),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontFamilyFallback: const [
                        'Noto Sans Bengali',
                        'Noto Sans Arabic',
                        'sans-serif',
                      ],
                    ),
                  ),
                ),
                if (widget.onListen != null)
                  IconButton(
                    tooltip: l.listen,
                    onPressed: widget.onListen,
                    icon: const Icon(Icons.volume_up),
                  ),
                IconButton(
                  tooltip: l.ui344,
                  onPressed: () => _transform.value = Matrix4.identity(),
                  icon: const Icon(Icons.zoom_out_map),
                ),
              ],
            ),
            FutureBuilder(
              future: _image,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const UiText(
                    'Reviewed scene unavailable. Skip without penalty.',
                    key: ValueKey('course-scene-unavailable'),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                return LayoutBuilder(
                  builder: (context, constraints) {
                    final w = math.min(
                      constraints.maxWidth,
                      MediaQuery.sizeOf(context).height *
                          .52 *
                          asset.width /
                          asset.height,
                    );
                    final h = w * asset.height / asset.width;
                    return Center(
                      child: SizedBox(
                        width: w,
                        height: h,
                        child: InteractiveViewer(
                          transformationController: _transform,
                          minScale: 1,
                          maxScale: 4,
                          child: GestureDetector(
                            key: _frameReady
                                ? const ValueKey('course-scene-hit-region')
                                : null,
                            behavior: HitTestBehavior.opaque,
                            excludeFromSemantics: true,
                            onTapUp:
                                (_frameReady &&
                                    !_busy &&
                                    _pending == null &&
                                    _outcome == null)
                                ? (event) => _submit(
                                    Offset(
                                      event.localPosition.dx / w,
                                      event.localPosition.dy / h,
                                    ),
                                  )
                                : null,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.memory(
                                  snapshot.data!,
                                  fit: BoxFit.fill,
                                  excludeFromSemantics: true,
                                  frameBuilder:
                                      (context, child, frame, synchronous) {
                                        if ((synchronous || frame != null) &&
                                            !_frameReady) {
                                          WidgetsBinding.instance
                                              .addPostFrameCallback((_) {
                                                if (mounted && !_frameReady) {
                                                  setState(
                                                    () => _frameReady = true,
                                                  );
                                                }
                                              });
                                        }
                                        return child;
                                      },
                                  errorBuilder: (context, error, stack) {
                                    if (_frameReady) {
                                      WidgetsBinding.instance
                                          .addPostFrameCallback((_) {
                                            if (mounted) {
                                              setState(
                                                () => _frameReady = false,
                                              );
                                            }
                                          });
                                    }
                                    return const UiText(
                                      'Reviewed scene unavailable. Skip without penalty.',
                                    );
                                  },
                                ),
                                if (_outcome != null)
                                  Positioned(
                                    left: (region.bounds.center.dx * w - 14)
                                        .clamp(0.0, (w - 28).clamp(0.0, w)),
                                    top: (region.bounds.center.dy * h - 14)
                                        .clamp(0.0, (h - 28).clamp(0.0, h)),
                                    child: const IgnorePointer(
                                      child: Icon(
                                        Icons.check_circle,
                                        size: 28,
                                        color: Color(0xff087c53),
                                        key: ValueKey(
                                          'course-scene-answer-marker',
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            if (_ambiguous) Text(l.guidedRetry),
            if (_busy) const LinearProgressIndicator(),
            if (_retry) ...[
              Text(l.saveFailed),
              OutlinedButton(
                onPressed: () => _submit(_pending!),
                child: Text(l.retry),
              ),
            ],
            if (_outcome != null) ...[
              Text(
                _outcome == Outcome.correct ? l.correctAnswer : l.wrongAnswer,
              ),
              if (!_recorded)
                const UiText('Self-check only: no automatic grade or XP.'),
            ],
            TextButton(
              key: const ValueKey('course-scene-skip'),
              onPressed: _busy ? null : () => Navigator.of(context).maybePop(),
              child: _outcome == null
                  ? const UiText('Skip without penalty')
                  : Text(l.guidedBack),
            ),
          ],
        ),
      ),
    );
  }
}
