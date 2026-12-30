import '../widgets/ui_emoji.dart';
import '../l10n/ui_text.dart';
import 'dart:async';
import 'dart:convert';

import 'package:file_picker/file_picker.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart' show kDebugMode;

import '../v3/preview/study_course_picker.dart';
import '../v3/transition/reviewed_bindings.dart';
import '../v3/transition/generated_word_images.dart';
import '../v3/pilot/pilot_preview.dart';
import '../v3/data/foundation.dart';
import '../v3/multilingual/course_screen.dart';
import '../l10n/ui_locale.dart';
import '../l10n/generated/app_localizations.dart';

import 'package:provider/provider.dart';

import '../core/audio.dart';
import '../core/progress_store.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import '../theme/tokens.dart';
import '../theme/px_text.dart';
import '../widgets/pip_mascot.dart';
import '../widgets/px_sheet.dart';
import '../widgets/px_tile.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController name;
  late final Speaker speaker;
  late double rate, pitch;
  static const avatars = UiEmoji.avatarLabels;
  bool saving = false, resetting = false, exporting = false;
  @override
  void initState() {
    super.initState();
    final p = context.read<ProgressStore>();
    name = TextEditingController(text: p.name);
    rate = p.ttsRate;
    pitch = p.ttsPitch;
    speaker = context.read<Speaker>();
  }

  @override
  void dispose() {
    name.dispose();
    unawaited(speaker.stop());
    super.dispose();
  }

  Future<void> _save() async {
    if (saving) return;
    setState(() => saving = true);
    final p = context.read<ProgressStore>();
    p.updateSettings(
      name: name.text.trim().isEmpty ? 'Explorer' : name.text,
      rate: rate,
      pitch: pitch,
    );
    await p.flush();
    if (!mounted) return;
    setState(() => saving = false);
    PxToast.show(
      context,
      p.saveError == null
          ? 'Settings saved.'
          : 'Settings could not be confirmed saved.',
    );
  }

  Future<void> _export() async {
    if (exporting || resetting) return;
    final p = context.read<ProgressStore>();
    setState(() => exporting = true);
    try {
      final path = await FilePicker.platform.saveFile(
        dialogTitle: uiText(context, 'Export English dictionary data'),
        fileName: 'pupilex-english-local-data.json',
        bytes: const Utf8Encoder().convert(p.exportLocalData()),
      );
      if (mounted && path != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: UiText('Learning history saved.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: UiText('Learning history could not be saved.')),
        );
      }
    } finally {
      if (mounted) setState(() => exporting = false);
    }
  }

  Future<void> _reset() async {
    if (resetting || exporting) return;
    setState(() => resetting = true);
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          scrollable: true,
          title: const UiText("Reset English dictionary progress?"),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PipMascot(size: 72, mood: PipMood.encourage, animate: false),
              UiText("Permanently clear English dictionary XP, mastery, saved words, streaks and achievements. Your profile, settings and language courses remain."),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const UiText('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(ctx).colorScheme.error,
                foregroundColor: Theme.of(ctx).colorScheme.onError,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const UiText('Reset progress'),
            ),
          ],
        ),
      );
      if (!mounted || confirmed != true) return;
      final p = context.read<ProgressStore>();
      await p.resetAll();
      if (!mounted) return;
      showSnack(
        context,
        p.saveError == null
            ? 'Learning progress reset.'
            : 'Reset could not be confirmed saved.',
      );
    } finally {
      if (mounted) setState(() => resetting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ProgressStore>();
    final study = context.watch<GeneratedWordImages?>()?.glossary != null &&
        context.watch<Reviewed2DTransition?>() == null;
    final b = Theme.of(context).brightness, surface = PxTokens.surface(b);
    return Scaffold(
      backgroundColor: surface,
      appBar: AppBar(
        title: const UiText('Settings'),
        backgroundColor: PxTokens.indigo,
        foregroundColor: Colors.white,
        titleTextStyle: PxText.titleM.copyWith(color: Colors.white),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            ColoredBox(
              color: PxTokens.indigo,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(PxTokens.s20),
                    child: Row(
                      children: [
                        Semantics(
                          label:
                              uiArgs(context,'Current avatar: {a}',[avatars[p.avatar]??p.avatar]),
                          child: ExcludeSemantics(
                            child: UiEmoji(p.avatar, size: 40),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            p.name.isEmpty ? 'Explorer' : p.name,
                            style: PxText.titleL.copyWith(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: 28,
                    decoration: BoxDecoration(
                      color: surface,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(32),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                PxTokens.s20,
                0,
                PxTokens.s20,
                PxTokens.s24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SettingsGroup(
                    title: 'Profile',
                    icon: Icons.person_outline_rounded,
                    children: [
                      TextField(
                        controller: name,
                        maxLength: 40,
                        decoration: const InputDecoration(labelText: 'Name'),
                      ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final a in avatars.entries)
                            Semantics(
                              label: '${a.value} avatar',
                              selected: p.avatar == a.key,
                              child: ChoiceChip(
                                label: UiEmoji(a.key, size: 24),
                                selected: p.avatar == a.key,
                                materialTapTargetSize:
                                    MaterialTapTargetSize.padded,
                                visualDensity: VisualDensity.standard,
                                onSelected: (_) =>
                                    p.updateSettings(avatar: a.key),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                  _SettingsGroup(
                    title: 'Learning',
                    icon: Icons.school_outlined,
                    children: [
                      if (context.watch<UiLocaleController?>() case final locale?)
                        Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                          Text(Localizations.of<AppLocalizations>(context,AppLocalizations)?.appInterfaceLanguage??'Interface language'),
                          DropdownButton<String>(
                            key:const ValueKey('app-interface-language'),
                            isExpanded:true,
                            value:locale.locale.languageCode,
                            items:[for(final lang in UiLocaleController.supported) DropdownMenuItem(value:lang,child:Text(languageName(lang)))],
                            onChanged:locale.saving?null:(code) async {
                              if(code==null) return;
                              final saved=await locale.choose(code);
                              if(!saved&&context.mounted) showSnack(context,uiText(context,'Language preference could not be saved.'));
                            },
                          ),
                        ]),
                      if (study) ...[
                        const StudyCoursePicker(),
                        const SizedBox(height: 16),
                      ],
                      if (context.read<V3Foundation?>() != null && (!study || signedCourseConfigured))
                        OutlinedButton.icon(
                          onPressed: () => openLanguageCourses(context),
                          icon: const Icon(Icons.language),
                          label: const UiText('Language courses'),
                        ),
                      if (study)
                        Text(AppLocalizations.of(context).offlinePracticeGoal, style: PxText.titleM)
                      else
                        const UiText('Daily XP goal', style: PxText.titleM),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final g in <int>{30, 60, 100, 150, p.dailyGoal})
                            PxChip(
                              label: study ? uiArgs(context, '{a} words', [(g / 10).ceil()]) : '$g XP',
                              selected: p.dailyGoal == g,
                              onSelected: (_) => p.updateSettings(goal: g),
                            ),
                        ],
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const UiText('Automatic pronunciation'),
                        value: p.autoSpeak,
                        onChanged: (v) => p.updateSettings(autoSpeak: v),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const UiText('Learning sound effects'),
                        subtitle: const UiText(
                          'Gentle taps and answer sounds. Android touch sounds are controlled by your device.',
                        ),
                        value: p.soundEffects,
                        onChanged: (v) => p.updateSettings(soundEffects: v),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const UiText('Haptic feedback'),
                        value: p.haptics,
                        onChanged: (v) => p.updateSettings(haptics: v),
                      ),
                    ],
                  ),
                  _SettingsGroup(
                    title: 'Voice',
                    icon: Icons.record_voice_over_outlined,
                    children: [
                      Text(
                        'Pronunciation speed: ${rate <= .2
                            ? 'Slow'
                            : rate <= .35
                            ? 'Clear and steady'
                            : 'Faster'}',
                      ),
                      const UiText(
                        'Adjust the voice, then listen to the preview.',
                      ),
                      Slider(
                        semanticFormatterCallback: (v) =>
                            'Pronunciation speed ${v.toStringAsFixed(2)}',
                        value: rate,
                        min: .1,
                        max: ProgressStore.maxSpeechRate,
                        divisions: 8,
                        onChanged: (v) => setState(() => rate = v),
                        onChangeEnd: (v) => p.updateSettings(rate: v),
                      ),
                      Text(uiArgs(context,'Voice pitch: {a}',[pitch.toStringAsFixed(2)])),
                      Slider(
                        semanticFormatterCallback: (v) =>
                            'Voice pitch ${v.toStringAsFixed(2)}',
                        value: pitch,
                        min: .5,
                        max: 2,
                        divisions: 15,
                        onChanged: (v) => setState(() => pitch = v),
                        onChangeEnd: (v) => p.updateSettings(pitch: v),
                      ),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.volume_up),
                        label: const UiText('Preview English voice'),
                        onPressed: () async {
                          p.updateSettings(rate: rate, pitch: pitch);
                          await speaker.say('Hello, this is Pupilex');
                          if (!context.mounted) return;
                          if (!speaker.available) {
                            showSnack(context, 'English voice unavailable.');
                          }
                        },
                      ),
                    ],
                  ),
                  _SettingsGroup(
                    title: 'Appearance',
                    icon: Icons.palette_outlined,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final t in ThemeMode.values)
                            PxChip(
                              label: t.name,
                              selected: p.themeMode == t,
                              onSelected: (_) => p.updateSettings(theme: t),
                            ),
                        ],
                      ),
                    ],
                  ),
                  PxButton(
                    label: saving ? 'Saving…' : 'Save settings',
                    onTap: saving ? null : () => unawaited(_save()),
                  ),
                  const SizedBox(height: PxTokens.s16),
                  _SettingsGroup(
                    title: 'Data',
                    icon: Icons.storage_rounded,
                    children: [
                      if (kDebugMode)
                        OutlinedButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => const PilotPreviewScreen(),
                            ),
                          ),
                          child: const UiText('Review local 2D pilot'),
                        ),
                      const UiText(
                        'Vocabulary resources and learning progress are stored locally. Android supplies speech recognition and text-to-speech.',
                      ),
                      const SizedBox(height: PxTokens.s12),
                      const UiText("Save a local copy of your English dictionary profile, preferences and learning history. This file may contain your name; it is not an in-app restore file."),
                      OutlinedButton.icon(
                        onPressed: exporting || resetting ? null : () => unawaited(_export()),
                        icon: const Icon(Icons.save_alt),
                        label: const UiText("Export English dictionary data"),
                      ),
                      OutlinedButton.icon(
                        onPressed: resetting || exporting ? null : () => unawaited(_reset()),
                        icon: const Icon(Icons.delete_outline, color: PX.bad),
                        label: const UiText("Reset English dictionary progress"),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;
  const _SettingsGroup({
    required this.title,
    required this.icon,
    required this.children,
  });
  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    return Padding(
      padding: const EdgeInsets.only(bottom: PxTokens.s16),
      child: Material(
        key: ValueKey('settings:group:$title'),
        color: PxTokens.surface(b),
        borderRadius: BorderRadius.circular(PxTokens.md),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(PxTokens.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(icon, color: PxTokens.ink(b)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: UiText(
                        title,
                        style: PxText.titleM.copyWith(color: PxTokens.ink(b)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: PxTokens.s12),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}


