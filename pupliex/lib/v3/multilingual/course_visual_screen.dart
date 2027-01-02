import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../l10n/ui_text.dart';
import '../../theme/haptic_prefs.dart';
import '../guided/guided_screen.dart';
import 'course_engine.dart';
import 'course_visual_question.dart';
import 'language_rules.dart';

class CourseVisualQuestionScreen extends StatefulWidget {
  final CourseVisualQuestion question;
  final Map<String, CoursePicture> pictures;
  final Future<bool> Function(String, bool) onRecord;
  final Future<void> Function()? onListen;
  final ValueChanged<bool>? onReadyChanged;
  final VoidCallback? onResolved, onExit;
  final Widget? header, title;
  const CourseVisualQuestionScreen({
    super.key,
    required this.question,
    required this.pictures,
    required this.onRecord,
    this.onListen,
    this.onReadyChanged,
    this.onResolved,
    this.onExit,
    this.header,
    this.title,
  });
  @override
  State<CourseVisualQuestionScreen> createState() =>
      _CourseVisualQuestionState();
}

class _CourseVisualQuestionState extends State<CourseVisualQuestionScreen> {
  late final _required =
      widget.question.mode == ReviewedVisualMode.pictureToWord
      ? {widget.question.word.senseId}
      : {for (final word in widget.question.options) word.senseId};
  final Map<String, bool> _decoded = {};
  bool _busy = false, _resolved = false, _retry = false, _recorded = false;
  String? _selected;
  bool get _ready => _required.every((id) => _decoded[id] == true);
  bool get _unavailable => _required.any(
    (id) => widget.pictures[id] == null || _decoded[id] == false,
  );

  void _readyCue(String id, bool ready) {
    if (mounted && _decoded[id] != ready) {
      final before = _ready;
      setState(() => _decoded[id] = ready);
      if (before != _ready) widget.onReadyChanged?.call(_ready);
    }
  }

  Future<void> _answer(String selected) async {
    if (!_ready || _busy || _resolved || (_selected != null && !_retry)) return;
    _selected ??= selected;
    setState(() {
      _busy = true;
      _retry = false;
    });
    try {
      final recorded = await widget.onRecord(_selected!, _ready);
      if (mounted) {
        HapticPrefs.play(
          context,
          _selected == widget.question.word.senseId
              ? PxHaptic.light
              : PxHaptic.medium,
        );
        setState(() {
          _recorded = recorded;
          _resolved = true;
        });
        widget.onResolved?.call();
      }
    } catch (_) {
      if (mounted) setState(() => _retry = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _term(CourseWord word) => Text(
    word.target.headword,
    locale: Locale(word.target.locale.split('-').first),
    textDirection: localeIsRtl(word.target.locale)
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

  Widget _cue(String id, double height) {
    final picture = widget.pictures[id];
    if (picture == null) {
      return SizedBox(
        height: height,
        child: const UiText('Reviewed picture unavailable.'),
      );
    }
    return SizedBox(
      height: height,
      child: VerifiedCoursePicture(
        key: ValueKey((id, picture.sha256)),
        picture: picture,
        height: height,
        onReady: (value) => _readyCue(id, value),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.question, l = AppLocalizations.of(context);
    final isWord = q.mode == ReviewedVisualMode.wordToPicture;
    final enabled = _ready && !_busy && !_resolved && _selected == null;
    return Scaffold(
      appBar: AppBar(
        title:
            widget.title ??
            UiText(isWord ? 'Find the picture' : 'Picture quiz'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (widget.header != null) widget.header!,
            if (isWord) ...[
              Row(
                children: [
                  Expanded(child: _term(q.word)),
                  if (widget.onListen != null)
                    IconButton(
                      icon: const Icon(Icons.volume_up),
                      tooltip: l.listen,
                      onPressed: widget.onListen,
                    ),
                ],
              ),
              const UiText('Choose the matching picture'),
              const SizedBox(height: 8),
              LayoutBuilder(
                builder: (context, constraints) {
                  final width = (constraints.maxWidth - 12) / 2;
                  final height = math.min(120.0, width * .62);
                  return Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      for (var i = 0; i < q.options.length; i++)
                        SizedBox(
                          width: width,
                          child: OutlinedButton(
                            key: ValueKey(
                              'visual-answer:${q.options[i].senseId}',
                            ),
                            onPressed: enabled
                                ? () => _answer(q.options[i].senseId)
                                : null,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _cue(q.options[i].senseId, height),
                                Text('${i + 1}'),
                                if (_resolved &&
                                    q.options[i].senseId == q.word.senseId)
                                  const Icon(
                                    Icons.check_circle,
                                    color: Color(0xff087c53),
                                  ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ] else ...[
              _cue(
                q.word.senseId,
                math.min(180, MediaQuery.sizeOf(context).height * .28),
              ),
              const SizedBox(height: 8),
              for (final option in q.options)
                OutlinedButton(
                  key: ValueKey('visual-answer:${option.senseId}'),
                  onPressed: enabled ? () => _answer(option.senseId) : null,
                  child: _term(option),
                ),
            ],
            if (_ready)
              const SizedBox.shrink(key: ValueKey('visual-cues-ready')),
            if (_unavailable)
              const UiText(
                'Picture unavailable — skip without penalty',
                key: ValueKey('visual-cue-unavailable'),
              ),
            if (_busy) const LinearProgressIndicator(),
            if (_retry) ...[
              Text(l.saveFailed),
              OutlinedButton(
                onPressed: _ready ? () => _answer(_selected!) : null,
                child: Text(l.retry),
              ),
            ],
            if (_resolved) ...[
              Text(
                _selected == q.word.senseId ? l.correctAnswer : l.wrongAnswer,
              ),
              if (_selected != q.word.senseId) _term(q.word),
              if (!_recorded)
                const UiText('Self-check only: no automatic grade or XP.'),
            ],
            TextButton(
              key: const ValueKey('visual-skip'),
              onPressed: _busy
                  ? null
                  : widget.onExit ?? () => Navigator.of(context).maybePop(),
              child: _resolved
                  ? Text(widget.onExit == null ? l.guidedBack : l.studyNext)
                  : const UiText('Skip without penalty'),
            ),
          ],
        ),
      ),
    );
  }
}
