import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/progress_store.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/ui_text.dart';
import '../guided/guided_screen.dart';
import 'course_engine.dart';
import 'course_speech.dart';
import 'tts_locale_voice.dart';
import 'language_rules.dart';

/// Stable local-calendar rotation through the actual approved course order.
/// No protected or unreviewed fallback vocabulary is synthesized.
CourseWord? dailyReviewedWord(
  MultilingualEngine engine,
  String courseId,
  DateTime now,
) {
  if (!engine.courses.containsKey(courseId)) return null;
  final words = engine.words(courseId);
  if (words.isEmpty) return null;
  final local = now.toLocal();
  final day =
      DateTime.utc(local.year, local.month, local.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
  final offset = sha256
      .convert(utf8.encode(courseId))
      .bytes
      .take(4)
      .fold<int>(0, (n, b) => n * 256 + b);
  return words[(day + offset) % words.length];
}

class CourseDailyWordCard extends StatefulWidget {
  final MultilingualEngine engine;
  final String courseId;
  final DateTime now;
  final CourseSpeech? speechService;
  final Future<void> Function(BuildContext, CourseWord) onOpenWord;
  const CourseDailyWordCard({
    super.key,
    required this.engine,
    required this.courseId,
    required this.now,
    required this.onOpenWord,
    this.speechService,
  });

  @override
  State<CourseDailyWordCard> createState() => _DailyWordCardState();
}

class _DailyWordCardState extends State<CourseDailyWordCard>
    with WidgetsBindingObserver {
  CourseSpeech? _speech;
  bool _busy = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _speech = widget.speechService;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _speech != null) {
      unawaited(_speech!.stop());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_speech != null) unawaited(_speech!.stop());
    super.dispose();
  }

  Future<void> _say(CourseWord word) async {
    if (_busy) return;
    setState(() => _busy = true);
    final voice = _speech ??= CourseSpeech(
      TtsLocaleVoice(context.read<ProgressStore?>()),
    );
    final ok = await voice.say(word.target.headword, word.target.locale);
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).voiceUnavailable)),
      );
    }
  }

  Future<void> _open(CourseWord word) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      if (_speech != null) await _speech!.stop();
      if (mounted) await widget.onOpenWord(context, word);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _term(String value, String locale, {TextStyle? style}) => Text(
    value,
    locale: Locale(locale.split('-').first),
    textDirection: localeIsRtl(locale) ? TextDirection.rtl : TextDirection.ltr,
    style: (style ?? const TextStyle()).copyWith(
      fontFamilyFallback: const ['Noto Sans Bengali', 'Noto Sans Arabic'],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final word = dailyReviewedWord(widget.engine, widget.courseId, widget.now);
    if (word == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final picture = widget.engine.pictures[widget.courseId]?[word.senseId];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            UiText('Word of the day', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (picture != null) ...[
                  SizedBox(
                    width: 64,
                    height: 64,
                    child: VerifiedCoursePicture(
                      picture: picture,
                      onReady: (_) {},
                      height: 64,
                      cacheWidth: 160,
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _term(
                        word.target.headword,
                        word.target.locale,
                        style: theme.textTheme.titleLarge,
                      ),
                      _term(word.source.headword, word.source.locale),
                    ],
                  ),
                ),
                IconButton(
                  key: const ValueKey('reviewed-daily-word-speaker'),
                  icon: const Icon(Icons.volume_up),
                  tooltip: uiText(context, 'Hear word of the day'),
                  onPressed: _busy ? null : () => _say(word),
                ),
              ],
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const ValueKey('reviewed-daily-word-open'),
              icon: const Icon(Icons.menu_book),
              label: Text(switch (Localizations.localeOf(context)
                  .languageCode) {
                'bn' => 'শব্দ কার্ড খুলুন',
                'es' => 'Abrir ficha de palabra',
                _ => 'Open word card',
              }),
              onPressed: _busy ? null : () => _open(word),
            ),
          ],
        ),
      ),
    );
  }
}
