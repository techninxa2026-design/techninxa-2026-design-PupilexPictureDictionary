import '../v3/preview/study_course_picker.dart';
import '../widgets/ui_emoji.dart';
import '../l10n/ui_text.dart';
import '../widgets/interface_language_picker.dart';
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/haptic_prefs.dart';

import 'package:provider/provider.dart';

import '../core/audio.dart';
import '../core/progress_store.dart';
import '../core/repository.dart';
import '../theme/tokens.dart';
import '../theme/px_text.dart';
import '../core/models.dart';
import '../v3/transition/generated_word_images.dart';
import '../widgets/opening_brand.dart';
import '../widgets/px_button.dart';
import '../widgets/px_sheet.dart';
import '../v3/transition/reviewed_bindings.dart';
import '../v3/pilot/pilot_widgets.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const avatars = [
    '🦊',
    '🐼',
    '🐱',
    '🐸',
    '🐯',
    '🦉',
    '🐶',
    '🐨',
    '🐰',
    '🐧',
    '🦁',
    '🐻',
  ];
  static const goals = [
    ('Casual', 30, 'About 3 min'),
    ('Regular', 60, 'About 6 min'),
    ('Serious', 100, 'About 10 min'),
    ('Intense', 150, 'About 15 min'),
  ];
  final name = TextEditingController();
  final pages = PageController();
  int page = 0, goal = 60, nod = 0;
  String avatar = '🦊';
  bool saving = false;
  String? course;
  bool get multilingual => context.read<GeneratedWordImages?>()?.glossary != null &&
      context.read<Reviewed2DTransition?>() == null;
  @override
  void dispose() {
    name.dispose();
    pages.dispose();
    super.dispose();
  }

  void move(int i) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (MediaQuery.disableAnimationsOf(context)) {
      pages.jumpToPage(i);
    } else {
      unawaited(
        pages.animateToPage(
          i,
          duration: PxTokens.standard,
          curve: PxTokens.curveEnter,
        ),
      );
    }
  }

  Future<void> finish() async {
    if (saving) return;
    setState(() => saving = true);
    final p = context.read<ProgressStore>();
    if (multilingual && !await p.selectStudyCourse(course ?? p.studyCourse)) {
      if (!mounted) return;
      setState(() => saving = false);
      PxToast.show(context, 'Profile could not be confirmed saved.');
      return;
    }
    if (!mounted) return;
    p.completeOnboarding(
      name: name.text.trim().isEmpty ? 'Explorer' : name.text,
      avatar: avatar,
      goal: goal,
    );
    await p.flush();
    if (!mounted) return;
    if (p.saveError != null) {
      PxToast.show(context, 'Profile could not be confirmed saved.');
    }
    setState(() => saving = false);
  }

  void chooseGoal(int v) {
    HapticPrefs.play(context, PxHaptic.selection);
    setState(() {
      goal = v;
      nod++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    final small = MediaQuery.sizeOf(context).width < 320 ||
        MediaQuery.textScalerOf(context).scale(16) > 21;
    return PopScope(
      canPop: page == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && page > 0) move(page - 1);
      },
      child: Scaffold(
        body: OpeningCanvas(
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: LayoutBuilder(builder: (context, bounds) {
                  final short = bounds.maxHeight < 330;
                  return Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(16, short ? 0 : 8, 16, 4),
                        child: Row(
                          children: [
                            if (page > 0)
                              IconButton(
                                tooltip: uiText(context, 'Previous onboarding page'),
                                onPressed: saving ? null : () => move(page - 1),
                                icon: const Icon(Icons.arrow_back_rounded),
                              ),
                            const Expanded(
                              child: Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: FittedBox(fit: BoxFit.scaleDown, child: PupilexWordmark()),
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (small)
                              const InterfaceLanguagePicker()
                            else
                              const Flexible(
                                child: Align(
                                  alignment: AlignmentDirectional.centerEnd,
                                  child: InterfaceLanguagePicker(showName: true),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: PageView(
                          controller: pages,
                          onPageChanged: (i) {
                            FocusManager.instance.primaryFocus?.unfocus();
                            if (page == 0) {
                              unawaited(context.read<Speaker>().stop());
                            }
                            setState(() => page = i);
                          },
                          physics: saving ? const NeverScrollableScrollPhysics() : null,
                          children: [
                            for (var i = 0; i < 3; i++)
                              TickerMode(enabled: page == i, child: _page(i)),
                          ],
                        ),
                      ),
                      if (!short)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Semantics(
                            label: uiArgs(context, 'Page {a} of {b}', [page + 1, 3]),
                            child: ExcludeSemantics(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  for (var i = 0; i < 3; i++)
                                    AnimatedContainer(
                                      duration: PxTokens.motion(context, PxTokens.standard),
                                      margin: const EdgeInsets.symmetric(horizontal: 4),
                                      height: 8,
                                      width: i == page ? 28 : 8,
                                      decoration: BoxDecoration(
                                        color: i == page ? PxTokens.accent(b) : PxTokens.outline(b),
                                        borderRadius: BorderRadius.circular(PxTokens.pill),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(24, 8, 24, short ? 4 : 16),
                        child: SizedBox(
                          width: double.infinity,
                          child: PxButton(
                            label: page == 2 ? (saving ? 'Saving…' : 'Start learning') : 'Continue',
                            icon: Icons.arrow_forward_rounded,
                            onTap: saving
                                ? null
                                : page == 2
                                ? () => unawaited(finish())
                                : () => move(page + 1),
                          ),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _page(int i) {
    final ink = PxTokens.ink(Theme.of(context).brightness);
    return LayoutBuilder(builder: (context, size) {
      final compact = size.maxHeight < 500;
      return SingleChildScrollView(
        key: PageStorageKey('onboarding-$i'),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: size.maxHeight),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: compact ? 8 : 16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (i == 0)
                  WelcomeArt(
                    key: const ValueKey('welcome-art'),
                    height: (size.maxHeight * .414).clamp(112.0, 285.0),
                  )
                else if (!compact && i == 1)
                  Center(child: UiEmoji(avatar, size: 76))
                else if (!compact && i == 2)
                  Center(
                    child: TweenAnimationBuilder<double>(
                      key: ValueKey(nod),
                      tween: Tween(begin: 1, end: 0),
                      duration: PxTokens.motion(context, PxTokens.short),
                      builder: (context, v, child) => Transform.rotate(angle: .15 * v, child: child),
                      child: const WelcomeArt(height: 92),
                    ),
                  ),
                SizedBox(height: compact ? 8 : 20),
                UiText(
                  ['See it. Hear it. Own it.', 'Make it yours', 'Set your daily goal'][i],
                  textAlign: TextAlign.center,
                  style: PxText.display.copyWith(
                    fontSize: size.maxWidth < 380 ? 27 : 31,
                    letterSpacing: -.6,
                    color: ink,
                  ),
                ),
                SizedBox(height: compact ? 10 : 18),
                if (i == 0) const _WelcomeScene(),
                if (i == 1) ..._profile(),
                if (i == 2) ..._goals(),
              ],
            ),
          ),
        ),
      );
    });
  }

  List<Widget> _profile() {
    final b = Theme.of(context).brightness, ink = PxTokens.ink(b);
    return [
      if (multilingual) ...[
        StudyCoursePicker(
          selected: course ?? context.read<ProgressStore>().studyCourse,
          onSelected: (name) => setState(() => course = name),
        ),
        const SizedBox(height: PxTokens.s12),
      ],
      TextField(
        controller: name,
        maxLength: 40,
        textCapitalization:
            TextCapitalization.words,
        decoration: InputDecoration(
          labelText: uiText(context,'Your name (optional)'),
          prefixIcon: const Icon(
            Icons.person_outline,
          ),
          filled: true,
          constraints: const BoxConstraints(
            minHeight: 56,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(
              PxTokens.md,
            ),
          ),
        ),
      ),
      const SizedBox(height: PxTokens.s12),
      UiText(
        'Choose your avatar',
        style: PxText.titleM.copyWith(color: ink),
      ),
      const SizedBox(height: PxTokens.s12),
      LayoutBuilder(
        builder: (context, c) {
          final columns = c.maxWidth >= 280 ? 4 : 3;
          final width =
              (c.maxWidth -
                  (columns - 1) * PxTokens.s8) /
              columns;
          final circle = width
              .clamp(48.0, 64.0)
              .toDouble();
          return Wrap(
            spacing: 8,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              for (final a in avatars)
                SizedBox(
                  width: width,
                  child: Semantics(
                    button: true,
                    selected: avatar == a,
                    label: uiArgs(context,'Avatar {a}',[UiEmoji.avatarLabels[a] ?? a]),
                    child: InkWell(
                      borderRadius:
                          BorderRadius.circular(40),
                      onTap: saving
                          ? null
                          : () {
                              HapticPrefs.play(
                                context,
                                PxHaptic.selection,
                              );
                              setState(
                                () => avatar = a,
                              );
                            },
                      child: Center(
                        child: AnimatedScale(
                          scale:
                              avatar == a &&
                                  !MediaQuery.disableAnimationsOf(
                                    context,
                                  )
                              ? 1.1
                              : 1,
                          duration: PxTokens.motion(
                            context,
                            PxTokens.short,
                          ),
                          curve: PxTokens
                              .releaseSpring,
                          child: AnimatedContainer(
                            duration:
                                PxTokens.motion(
                                  context,
                                  PxTokens.short,
                                ),
                            width: circle,
                            height: circle,
                            alignment:
                                Alignment.center,
                            decoration: BoxDecoration(
                              shape:
                                  BoxShape.circle,
                              color: PxTokens.tonal(
                                b,
                              ),
                              border: Border.all(
                                color: avatar == a
                                    ? PxTokens
                                          .indigo
                                    : PxTokens.outline(
                                        b,
                                      ),
                                width: avatar == a
                                    ? 3
                                    : 1,
                              ),
                            ),
                            child: UiEmoji(a, size: 30),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    ];
  }

  List<Widget> _goals() {
    final b = Theme.of(context).brightness, ink = PxTokens.ink(b);
    return [
      for (final g in goals)
        Padding(
          padding: const EdgeInsets.only(
            bottom: PxTokens.s8,
          ),
          child: Semantics(
            selected: goal == g.$2,
            button: true,
            child: Material(
              color: goal == g.$2 ? PxTokens.tonal(b) : PxTokens.surface(b),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  PxTokens.md,
                ),
                side: BorderSide(
                  color: goal == g.$2
                      ? PxTokens.accent(b)
                      : PxTokens.outline(b),
                  width: goal == g.$2 ? 2 : 1,
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(
                  PxTokens.md,
                ),
                onTap: saving
                    ? null
                    : () => chooseGoal(g.$2),
                child: Padding(
                  padding: const EdgeInsets.all(
                    PxTokens.s12,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        goal == g.$2
                            ? Icons
                                  .check_circle_rounded
                            : Icons
                                  .radio_button_unchecked,
                        color: ink,
                      ),
                      const SizedBox(
                        width: PxTokens.s12,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,
                          children: [
                            UiText(
                              g.$1,
                              style: PxText.titleM
                                  .copyWith(
                                    color: ink,
                                  ),
                            ),
                            Text(
                              multilingual
                                  ? uiArgs(context,'{a} words', [g.$2 ~/ 10])
                                  : uiArgs(context,'{a} XP · {b}',[g.$2,uiText(context,g.$3)]),
                              style: PxText.bodyM
                                  .copyWith(
                                    color:
                                        PxTokens.secondary(
                                          b,
                                        ),
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      const SizedBox(height: PxTokens.s8),
      UiText(
        'No account required. Your learning data stays on your device.',
        textAlign: TextAlign.center,
        style: PxText.bodyM.copyWith(
          color: PxTokens.secondary(b),
        ),
      ),
    ];
  }
}

/// Prefer the reviewed interactive scene when available. Ordinary picture
/// samples are strictly unscored and use the same data as the dictionary.
class _WelcomeScene extends StatelessWidget {
  const _WelcomeScene();

  @override
  Widget build(BuildContext context) {
    final repo = context.read<Repository>();
    final reviewed=context.watch<Reviewed2DTransition?>();
    if(reviewed!=null) {
      final preferred=repo.topicOrNull('t028');
      final ordered=[if(preferred!=null) preferred,...repo.learnableTopics.where((t)=>t.id!=preferred?.id)];
      for(final topic in ordered) {
        for(var i=0;i<topic.pages.length;i++) {
          final scene=reviewed.pageScene(topic.id,i);
          final mapping=reviewed.bindings.pages['${topic.id}:$i'];
          if(scene==null||mapping==null||scene.regions.isEmpty) {continue;}
          return PilotSceneExplorer(catalog:reviewed.catalog,pages:[scene],regionLimit:3,requireDecoded:true,
            onRegionSelected:(region) {
              for(final id in mapping.wordSenses.keys) {
                if(mapping.wordSenses[id]==region.senseId) {
                  final word=repo.word(id);
                  if(word!=null) {unawaited(context.read<Speaker>().say(word.speech));}
                  break;
                }
              }
            });
        }
      }
      return const UiText('Explore vocabulary by listening to words.');
    }
    final catalog = context.watch<GeneratedWordImages?>();
    final examples = <Word>[];
    if (catalog != null) {
      for (final label in ['cat', 'clock', 'guitar']) {
        final sample = repo.allWords.where(
          (w) => normalizedText(w.text) == label && catalog.contains(w.id),
        ).firstOrNull;
        if (sample != null) examples.add(sample);
      }
    }
    for (final word in repo.learnableTopics.expand((t) => t.words)) {
      if (examples.length == 3) break;
      if (!examples.any((e) => normalizedText(e.text) == normalizedText(word.text))) {
        examples.add(word);
      }
    }
    if (examples.isEmpty) {
      return const UiText('Explore vocabulary by listening to words.', textAlign: TextAlign.center);
    }
    final b = Theme.of(context).brightness;
    return Column(
      children: [
        UiText('Tap a word to hear it.',
          textAlign: TextAlign.center,
          style: PxText.bodyL.copyWith(color: PxTokens.secondary(b))),
        const SizedBox(height: 18),
        LayoutBuilder(builder: (context, c) {
          final stacked = c.maxWidth < 270 || MediaQuery.textScalerOf(context).scale(15) > 21;
          final cards = [
            for (final word in examples)
              _ListenCard(word: word, catalog: catalog, stacked: stacked),
          ];
          if (stacked) return Column(spacing: 10, children: cards);
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [for (final card in cards) Expanded(child: card)],
          );
        }),
      ],
    );
  }
}

class _ListenCard extends StatelessWidget {
  final Word word;
  final GeneratedWordImages? catalog;
  final bool stacked;
  const _ListenCard({required this.word, required this.catalog, required this.stacked});

  Future<void> _play(BuildContext context) async {
    final voice = context.read<Speaker>();
    await voice.say(word.speech);
    if (!context.mounted || voice.available || !TickerMode.valuesOf(context).enabled) {
      return;
    }
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.clearSnackBars();
    messenger?.showSnackBar(const SnackBar(content: UiText('Voice unavailable. Tap to retry.')));
  }

  @override
  Widget build(BuildContext context) {
    final b = Theme.of(context).brightness;
    final library = catalog;
    final art = library != null && library.contains(word.id)
        ? ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox.square(
              dimension: stacked ? 54 : 72,
              child: GeneratedWordImage(catalog: library, word: word, cacheWidth: 216),
            ),
          )
        : null;
    final label = Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.volume_up_rounded, size: 19, color: PxTokens.accent(b)),
      const SizedBox(width: 4),
      Flexible(child: Text(word.display, style: PxText.titleM.copyWith(
        fontSize: 16, color: PxTokens.ink(b)))),
    ]);
    return Semantics(
      button: true,
      label: "${uiText(context, 'Hear pronunciation')}, ${word.display}",
      onTap: () => unawaited(_play(context)),
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: PxTokens.elevation(b, 2),
          ),
          child: Material(
            color: PxTokens.surface(b),
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: PxTokens.outline(b).withValues(alpha: .65)),
            ),
            child: InkWell(
              key: ValueKey('welcome-word-${word.id}'),
              onTap: () => unawaited(_play(context)),
              child: Container(
                constraints: const BoxConstraints(minHeight: 56),
                padding: EdgeInsets.symmetric(horizontal: stacked ? 14 : 6, vertical: 12),
                child: stacked
                    ? Row(spacing: 12, children: [?art, Expanded(child: label)])
                    : Column(spacing: 10, mainAxisAlignment: MainAxisAlignment.center,
                        children: [?art, label]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
