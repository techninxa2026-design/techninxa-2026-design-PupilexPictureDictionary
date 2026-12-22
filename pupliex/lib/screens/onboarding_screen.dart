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
import '../widgets/pip_mascot.dart';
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
    final b = Theme.of(context).brightness, ink = PxTokens.ink(b);
    final moods = [PipMood.happy, PipMood.think, PipMood.cheer];
    return PopScope(
      canPop: page == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && page > 0) move(page - 1);
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: PxTokens.column),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      PxTokens.s16,
                      PxTokens.s8,
                      PxTokens.s16,
                      PxTokens.s4,
                    ),
                    child: Row(
                      children: [
                        if (page > 0)
                          IconButton(
                            tooltip: uiText(context,'Previous onboarding page'),
                            onPressed: saving ? null : () => move(page - 1),
                            icon: const Icon(Icons.arrow_back_rounded),
                          )
                        else
                          const SizedBox(width: 48),
                        Expanded(
                          child: Semantics(
                            label: uiArgs(context,'Page {a} of {b}',[page+1,3]),
                            child: ExcludeSemantics(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  for (var i = 0; i < 3; i++)
                                    AnimatedContainer(
                                      duration: PxTokens.motion(
                                        context,
                                        PxTokens.standard,
                                      ),
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: PxTokens.s4,
                                      ),
                                      height: 8,
                                      width: i == page ? 28 : 8,
                                      decoration: BoxDecoration(
                                        color: i == page
                                            ? PxTokens.indigo
                                            : PxTokens.outline(b),
                                        borderRadius: BorderRadius.circular(
                                          PxTokens.pill,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const InterfaceLanguagePicker(),
                      ],
                    ),
                  ),
                  Expanded(
                    child: PageView(
                      controller: pages,
                      onPageChanged: (i) => setState(() => page = i),
                      physics: saving
                          ? const NeverScrollableScrollPhysics()
                          : null,
                      children: [
                        for (var i = 0; i < 3; i++)
                          TickerMode(
                            enabled: page == i,
                            child: ListView(
                              key: PageStorageKey('onboarding-$i'),
                              padding: const EdgeInsets.fromLTRB(
                                PxTokens.s24,
                                PxTokens.s12,
                                PxTokens.s24,
                                PxTokens.s20,
                              ),
                              children: [
                                Center(
                                  child: TweenAnimationBuilder<double>(
                                    key: ValueKey((i, i == 2 ? nod : 0)),
                                    tween: Tween(begin: 1, end: 0),
                                    duration: PxTokens.motion(
                                      context,
                                      PxTokens.short,
                                    ),
                                    builder: (context, v, c) =>
                                        Transform.rotate(
                                          angle: i == 2 ? .15 * v : 0,
                                          child: c,
                                        ),
                                    child: PipMascot(
                                      size: 100,
                                      mood: moods[i],
                                      animate: page == i,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: PxTokens.s12),
                                UiText(
                                  [
                                    'See it. Hear it. Own it.',
                                    'Make it yours',
                                    'Set your daily goal',
                                  ][i],
                                  textAlign: TextAlign.center,
                                  style: PxText.display.copyWith(color: ink),
                                ),
                                const SizedBox(height: PxTokens.s12),
                                if (i == 0) ...[
                                  UiText(
                                    'Explore pictures, hear the words and remember what you learn.',
                                    textAlign: TextAlign.center,
                                    style: PxText.bodyL.copyWith(
                                      color: PxTokens.secondary(b),
                                    ),
                                  ),
                                  const SizedBox(height: PxTokens.s20),
                                  const _WelcomeScene(),
                                ],
                                if (i == 1) ...[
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
                                                label: uiArgs(context,'Avatar {a}',[a]),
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
                                                        child: Text(
                                                          a,
                                                          style:
                                                              const TextStyle(
                                                                fontSize: 30,
                                                              ),
                                                          textScaler: TextScaler
                                                              .noScaling,
                                                        ),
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
                                ],
                                if (i == 2) ...[
                                  for (final g in goals)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: PxTokens.s8,
                                      ),
                                      child: Semantics(
                                        selected: goal == g.$2,
                                        button: true,
                                        child: Material(
                                          color: PxTokens.tonal(b),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              PxTokens.md,
                                            ),
                                            side: BorderSide(
                                              color: goal == g.$2
                                                  ? PxTokens.indigo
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
                                                          uiArgs(context,'{a} XP · {b}',[g.$2,uiText(context,g.$3)]),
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
                                ],
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      PxTokens.s24,
                      PxTokens.s8,
                      PxTokens.s24,
                      PxTokens.s16,
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: PxButton(
                        label: page == 2
                            ? (saving ? 'Saving…' : 'Start learning')
                            : 'Continue',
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
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Demonstrates actual object locations in the independently authored kitchen.
/// No private book page is copied into the public repository.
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
    final examples = repo.learnableTopics.expand((t) => t.words).take(3);
    return Column(
      children: [
        const UiText('Listen to a sample word. Pictures appear when reviewed content is installed.'),
        for (final word in examples)
          ListTile(
            title: Text(word.display),
            leading: const Icon(Icons.volume_up_outlined),
            onTap: () => unawaited(context.read<Speaker>().say(word.speech)),
          ),
      ],
    );
  }
}
