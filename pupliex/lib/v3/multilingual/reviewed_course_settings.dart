import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/progress_store.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/ui_text.dart';
import '../../widgets/ui_emoji.dart';
import 'course_engine.dart';
import 'course_speech.dart';
import 'tts_locale_voice.dart';

/// Reviewed production settings share only profile and device preferences
/// with the local app. Graded course data remains in the course progress UI.
class ReviewedCourseSettings extends StatefulWidget {
  final MultilingualEngine engine;
  final String courseId;
  final CourseSpeech? speechService;
  final Future<void> Function(int)? onGoalChanged;
  const ReviewedCourseSettings({
    super.key,
    required this.engine,
    required this.courseId,
    this.speechService,
    this.onGoalChanged,
  });

  @override
  State<ReviewedCourseSettings> createState() => _ReviewedSettingsState();
}

class _ReviewedSettingsState extends State<ReviewedCourseSettings>
    with WidgetsBindingObserver {
  late final ProgressStore _store;
  late final TextEditingController _name;
  late final CourseSpeech _speech;
  late double _rate, _pitch;
  bool _playing = false, _saving = false, _changingGoal = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _store = context.read<ProgressStore>();
    _name = TextEditingController(text: _store.name);
    _rate = _store.ttsRate;
    _pitch = _store.ttsPitch;
    _speech = widget.speechService ?? CourseSpeech(TtsLocaleVoice(_store));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) unawaited(_speech.stop());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _name.dispose();
    unawaited(_speech.stop());
    super.dispose();
  }

  Future<void> _preview() async {
    if (_playing) return;
    final target = widget.engine.words(widget.courseId).firstOrNull?.target;
    if (target == null) return;
    _store.updateSettings(rate: _rate, pitch: _pitch);
    setState(() => _playing = true);
    final ok = await _speech.say(target.headword, target.locale);
    if (!mounted) return;
    setState(() => _playing = false);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).voiceUnavailable)),
      );
    }
  }

  Future<void> _setGoal(int goal) async {
    if (_changingGoal) return;
    setState(() => _changingGoal = true);
    try {
      await widget.onGoalChanged?.call(goal);
      _store.updateSettings(goal: goal);
      await _store.flush();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).saveFailed)),
        );
      }
    } finally {
      if (mounted) setState(() => _changingGoal = false);
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    _store.updateSettings(name: _name.text, rate: _rate, pitch: _pitch);
    await _store.flush();
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _store.saveError == null
              ? uiText(context, 'Settings saved.')
              : AppLocalizations.of(context).saveFailed,
        ),
      ),
    );
  }

  String _speed(BuildContext context) =>
      switch (Localizations.localeOf(context).languageCode) {
        'bn' => 'উচ্চারণের গতি',
        'es' => 'Velocidad de pronunciación',
        _ => 'Pronunciation speed',
      };
  String _theme(BuildContext context, ThemeMode mode) =>
      switch ((Localizations.localeOf(context).languageCode, mode)) {
        ('bn', ThemeMode.system) => 'সিস্টেম',
        ('bn', ThemeMode.light) => 'হালকা',
        ('bn', ThemeMode.dark) => 'গাঢ়',
        ('es', ThemeMode.system) => 'Sistema',
        ('es', ThemeMode.light) => 'Claro',
        ('es', ThemeMode.dark) => 'Oscuro',
        (_, ThemeMode.system) => 'System',
        (_, ThemeMode.light) => 'Light',
        (_, ThemeMode.dark) => 'Dark',
      };

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ProgressStore>(),
        l = AppLocalizations.of(context);
    final target = widget.engine.words(widget.courseId).firstOrNull?.target;
    return Scaffold(
      appBar: AppBar(title: const UiText('Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            UiText('Profile', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('reviewed-settings-name'),
              controller: _name,
              maxLength: 40,
              decoration: InputDecoration(labelText: uiText(context, 'Name')),
            ),
            const UiText('Choose your avatar'),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final avatar in UiEmoji.avatarLabels.entries)
                  ChoiceChip(
                    key: ValueKey('reviewed-avatar:${avatar.key}'),
                    label: Semantics(
                      label: uiArgs(context, 'Avatar {a}', [avatar.value]),
                      child: UiEmoji(avatar.key, size: 24),
                    ),
                    selected: store.avatar == avatar.key,
                    onSelected: (_) => store.updateSettings(avatar: avatar.key),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            UiText('Learning', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            const UiText('Daily XP goal'),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final goal in <int>{30, 60, 100, 150, store.dailyGoal})
                  ChoiceChip(
                    key: ValueKey('reviewed-goal:$goal'),
                    label: Text('$goal XP'),
                    selected: store.dailyGoal == goal,
                    onSelected: _changingGoal ? null : (_) => _setGoal(goal),
                  ),
              ],
            ),
            if (_changingGoal) const LinearProgressIndicator(),

            SwitchListTile(
              key: const ValueKey('reviewed-settings-auto-speak'),
              contentPadding: EdgeInsets.zero,
              title: const UiText('Automatic pronunciation'),
              value: store.autoSpeak,
              onChanged: (v) => store.updateSettings(autoSpeak: v),
            ),
            SwitchListTile(
              key: const ValueKey('reviewed-settings-haptics'),
              contentPadding: EdgeInsets.zero,
              title: const UiText('Haptic feedback'),
              value: store.haptics,
              onChanged: (v) => store.updateSettings(haptics: v),
            ),
            const SizedBox(height: 24),
            UiText('Voice', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('${_speed(context)}: ${_rate.toStringAsFixed(2)}'),
            Slider(
              key: const ValueKey('reviewed-settings-rate'),
              min: .1,
              max: ProgressStore.maxSpeechRate,
              divisions: 8,
              value: _rate,
              semanticFormatterCallback: (v) =>
                  '${_speed(context)}: ${v.toStringAsFixed(2)}',
              onChanged: (v) => setState(() => _rate = v),
              onChangeEnd: (v) => store.updateSettings(rate: v),
            ),
            Text(
              uiArgs(context, 'Voice pitch: {a}', [_pitch.toStringAsFixed(2)]),
            ),
            Slider(
              key: const ValueKey('reviewed-settings-pitch'),
              min: .5,
              max: 2,
              divisions: 15,
              value: _pitch,
              semanticFormatterCallback: (v) =>
                  uiArgs(context, 'Voice pitch: {a}', [v.toStringAsFixed(2)]),
              onChanged: (v) => setState(() => _pitch = v),
              onChangeEnd: (v) => store.updateSettings(pitch: v),
            ),
            if (target != null) ...[
              Text(
                target.headword,
                locale: Locale(target.locale.split('-').first),
                style: const TextStyle(
                  fontFamilyFallback: ['Noto Sans Bengali', 'Noto Sans Arabic'],
                ),
              ),
              OutlinedButton.icon(
                key: const ValueKey('reviewed-settings-preview'),
                icon: const Icon(Icons.volume_up),
                label: Text(l.listen),
                onPressed: _playing ? null : _preview,
              ),
            ] else
              Text(l.voiceUnavailable),
            const SizedBox(height: 24),
            UiText('Appearance', style: Theme.of(context).textTheme.titleLarge),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final mode in ThemeMode.values)
                  ChoiceChip(
                    label: Text(_theme(context, mode)),
                    selected: store.themeMode == mode,
                    onSelected: (_) => store.updateSettings(theme: mode),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton(
              key: const ValueKey('reviewed-settings-save'),
              onPressed: _saving ? null : _save,
              child: const UiText('Save settings'),
            ),
            if (_saving) const Center(child: CircularProgressIndicator()),
          ],
        ),
      ),
    );
  }
}
