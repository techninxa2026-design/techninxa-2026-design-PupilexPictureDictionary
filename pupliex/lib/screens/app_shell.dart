import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/physics.dart';

import '../theme/haptic_prefs.dart';

import 'package:provider/provider.dart';

import '../v3/transition/generated_word_images.dart';
import '../v3/transition/reviewed_bindings.dart';
import '../core/progress_store.dart';
import '../l10n/generated/app_localizations.dart';
import '../theme/tokens.dart';
import '../theme/px_text.dart';
import '../theme/motion_prefs.dart';
import '../core/repository.dart';
import 'guided_lesson_screen.dart';
import 'home_screen.dart';
import 'library_screen.dart';
import 'practice_hub_screen.dart';
import 'progress_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  int tab = 0, requested = 0;
  final visited = <int>{0};
  bool changing = false;
  Timer? refresh;
  late final AnimationController fade = AnimationController(
    vsync: this,
    value: 1,
  );
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    refresh = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      refresh ??= Timer.periodic(const Duration(minutes: 1), (_) {
        if (mounted) setState(() {});
      });
      setState(() {});
    } else {
      refresh?.cancel();
      refresh = null;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) && changing) {
      fade.stop();
      fade.value = 1;
      tab = requested;
      visited.add(tab);
    }
  }

  @override
  void dispose() {
    refresh?.cancel();
    fade.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> select(int i) async {
    if (i == requested) return;
    requested = i;
    HapticPrefs.play(context, PxHaptic.selection);
    if (MediaQuery.disableAnimationsOf(context)) {
      fade.stop();
      fade.value = 1;
      setState(() {
        tab = i;
        visited.add(i);
      });
      return;
    }
    if (changing) return;
    changing = true;
    try {
      while (mounted && tab != requested) {
        await fade
            .animateTo(
              0,
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeIn,
            )
            .orCancel;
        if (!mounted) return;
        setState(() {
          tab = requested;
          visited.add(tab);
        });
        await fade
            .animateTo(1, duration: PxTokens.short, curve: Curves.easeOut)
            .orCancel;
      }
    } on TickerCanceled {
      if (mounted) fade.value = 1;
    } finally {
      changing = false;
    }
  }

  static const labels = ['Home', 'Library', 'Practice', 'Progress'];
  static const icons = [
    Icons.home_outlined,
    Icons.auto_stories_outlined,
    Icons.sports_esports_outlined,
    Icons.insights_outlined,
  ];
  static const filled = [
    Icons.home_rounded,
    Icons.auto_stories_rounded,
    Icons.sports_esports_rounded,
    Icons.insights_rounded,
  ];
  @override
  Widget build(BuildContext context) {
    final screens = IndexedStack(
      index: tab,
      children: [
        TickerMode(
          enabled: tab == 0,
          child: HomeScreen(
            onLibrary: () => unawaited(select(1)),
            onProgress: () => unawaited(select(3)),
          ),
        ),
        TickerMode(
          enabled: tab == 1,
          child: visited.contains(1)
              ? const LibraryScreen()
              : const SizedBox.shrink(),
        ),
        TickerMode(
          enabled: tab == 2,
          child: visited.contains(2)
              ? const PracticeHubScreen()
              : const SizedBox.shrink(),
        ),
        TickerMode(
          enabled: tab == 3,
          child: visited.contains(3)
              ? ProgressScreen(asOf: DateTime.now())
              : const SizedBox.shrink(),
        ),
      ],
    );
    final largeText = MediaQuery.textScalerOf(context).scale(12) > 18;
    final bg = Theme.of(context).brightness == Brightness.dark
        ? PxTokens.indigoDeep
        : PxTokens.indigo;
    final repo = context.read<Repository>(),
        store = context.watch<ProgressStore>();
    final study = context.watch<GeneratedWordImages?>()?.glossary != null &&
        context.watch<Reviewed2DTransition?>() == null;
    final topic = study ? recommendedStudyWorld(repo, store) : recommendedWorld(repo, store);
    final wide = MediaQuery.sizeOf(context).width >= PxTokens.tablet;
    void learn() {
      HapticPrefs.play(context, PxHaptic.selection);
      if (topic != null) {
        openGuidedLesson(context, topic);
      } else {
        unawaited(select(1));
      }
    }
    return PopScope(
      canPop: tab == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && tab != 0) unawaited(select(0));
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          top: tab != 0,
          child: wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SafeArea(
                      top: tab == 0,
                      child: SizedBox(
                        key: const ValueKey('adaptive-navigation-rail'),
                        width: largeText ? 144 : 116,
                        child: Material(
                          color: bg,
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Column(children: [
                              for (var i = 0; i < labels.length; i++)
                                _railDestination(i),
                              const SizedBox(height: 12),
                              FloatingActionButton(
                                key: const ValueKey('nav:Learn'),
                                heroTag: 'pupilex-learn',
                                tooltip: 'Start learning',
                                backgroundColor: PxTokens.mint,
                                foregroundColor: PxTokens.inkLight,
                                onPressed: learn,
                                child: const Icon(Icons.play_arrow_rounded),
                              ),
                            ]),
                          ),
                        ),
                      ),
                    ),
                    Expanded(child: FadeTransition(opacity: fade, child: screens)),
                  ],
                )
              : FadeTransition(opacity: fade, child: screens),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: wide || largeText ? null : FloatingActionButton(
          key: const ValueKey('nav:Learn'),
          heroTag: 'pupilex-learn',
          tooltip: 'Start learning',
          shape: const CircleBorder(),
          backgroundColor: PxTokens.mint,
          foregroundColor: PxTokens.inkLight,
          elevation: 3,
          onPressed: learn,
          child: const Icon(Icons.play_arrow_rounded, size: 32),
        ),
        bottomNavigationBar: wide ? null : largeText ? _largeNavigation(bg, learn) : BottomAppBar(
          key: const ValueKey('curved-bottom-navigation'),
          color: bg,
          elevation: 5,
          surfaceTintColor: Colors.transparent,
          shape: const _CurvedNavShape(),
          notchMargin: 7,
          height: largeText ? 100 : 78,
          padding: const EdgeInsets.fromLTRB(
            PxTokens.s4,
            PxTokens.s8,
            PxTokens.s4,
            PxTokens.s4,
          ),
          child: LayoutBuilder(
            builder: (context, c) {
              final cell = (c.maxWidth - 76) / 4;
              final pillWidth = (tab == 0 ? 48.0 : 56.0)
                  .clamp(0.0, cell)
                  .toDouble();
              final left =
                  cell * tab + (tab >= 2 ? 76 : 0) + (cell - pillWidth) / 2;
              return Stack(
                children: [
                  AnimatedPositioned(
                    key: const ValueKey('nav:indicator'),
                    duration: MotionPrefs.movement(
                      context,
                      MotionPrefs.navChange,
                    ),
                    curve: const _NavSpring(),
                    left: Directionality.of(context)==TextDirection.ltr?left:null,
                    right: Directionality.of(context)==TextDirection.rtl?left:null,
                    top: 4,
                    width: pillWidth,
                    height: 30,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .20),
                          borderRadius: BorderRadius.circular(PxTokens.md),
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: Row(
                      children: [
                        _destination(0),
                        _destination(1),
                        const SizedBox(width: 76),
                        _destination(2),
                        _destination(3),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _largeNavigation(Color background, VoidCallback learn) {
    return Material(
      key: const ValueKey('large-text-navigation'),
      color: background,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(children: [Expanded(child: _largeDestination(0)), Expanded(child: _largeDestination(1))]),
              Row(children: [Expanded(child: _largeDestination(2)), Expanded(child: _largeDestination(3))]),
              TextButton.icon(
                key: const ValueKey('nav:Learn'),
                onPressed: learn,
                style: TextButton.styleFrom(foregroundColor: Colors.white,
                  minimumSize: const Size(48, 48)),
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Start learning'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _largeDestination(int i) {
    final selected = tab == i;
    final l = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final label = l == null ? labels[i] : [l.navHome, l.navLibrary, l.navPractice, l.navProgress][i];
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      child: InkWell(
        key: ValueKey('nav:${labels[i]}'),
        borderRadius: BorderRadius.circular(PxTokens.md),
        onTap: () => unawaited(select(i)),
        child: Ink(
          decoration: BoxDecoration(
            color: selected ? Colors.white.withValues(alpha: .20) : Colors.transparent,
            borderRadius: BorderRadius.circular(PxTokens.md),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(children: [
                Icon(selected ? filled[i] : icons[i], color: Colors.white),
                const SizedBox(width: 6),
                Expanded(child: ExcludeSemantics(
                  child: Text(label, style: PxText.label.copyWith(color: Colors.white)),
                )),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _railDestination(int i) {
    final selected = tab == i;
    final l = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final label = l == null ? labels[i] : [l.navHome, l.navLibrary, l.navPractice, l.navProgress][i];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Semantics(
        selected: selected,
        button: true,
        label: label,
        child: InkWell(
          key: ValueKey('nav:${labels[i]}'),
          borderRadius: BorderRadius.circular(PxTokens.md),
          onTap: () => unawaited(select(i)),
          child: Ink(
            decoration: BoxDecoration(
              color: selected ? Colors.white.withValues(alpha: .20) : Colors.transparent,
              borderRadius: BorderRadius.circular(PxTokens.md),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64, minWidth: 48),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(children: [
                  Icon(selected ? filled[i] : icons[i], color: Colors.white),
                  const SizedBox(height: 4),
                  ExcludeSemantics(child: Text(label, textAlign: TextAlign.center,
                    style: PxText.label.copyWith(color: Colors.white))),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _destination(int i) {
    final selected = tab == i;
    final l=Localizations.of<AppLocalizations>(context,AppLocalizations);
    final label=l==null?labels[i]:[l.navHome,l.navLibrary,l.navPractice,l.navProgress][i];
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: Tooltip(
          message: label,
          child: InkWell(
            key: ValueKey('nav:${labels[i]}'),
            borderRadius: BorderRadius.circular(22),
            enableFeedback: false,
            onTap: () => unawaited(select(i)),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  const SizedBox(height: PxTokens.s4),
                  SizedBox(
                    width: 48,
                    height: 30,
                    child: Icon(
                      selected ? filled[i] : icons[i],
                      size: 26,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Flexible(
                    child: ExcludeSemantics(
                      child: AnimatedOpacity(
                        opacity: 1,
                        duration: MotionPrefs.fade(context, PxTokens.short),
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          softWrap: true,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: PxText.label.copyWith(
                            fontSize: 12,
                            color: Colors.white,
                            fontWeight: selected ? FontWeight.w900 : FontWeight.w600,
                            fontVariations: [FontVariation('wght', selected ? 900 : 600)],
                          ),
                        ),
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

/// Native circular cradle with softly rounded outer shoulders, instead of a
/// painted fake cutout. Scaffold supplies the actual floating button geometry.
class _CurvedNavShape extends NotchedShape {
  const _CurvedNavShape();
  @override
  Path getOuterPath(Rect host, Rect? guest) {
    final cradle = const CircularNotchedRectangle().getOuterPath(host, guest);
    final rounded = Path()
      ..addRRect(
        RRect.fromRectAndCorners(
          host,
          topLeft: const Radius.circular(26),
          topRight: const Radius.circular(26),
        ),
      );
    return Path.combine(PathOperation.intersect, cradle, rounded);
  }
}

/// A duration-bounded, normalized soft spring for the shared indicator.
class _NavSpring extends Curve {
  const _NavSpring();
  static final _simulation = SpringSimulation(PxTokens.springSoft, 0, 1, 0);
  @override
  double transformInternal(double t) =>
      _simulation.x(t * .32) / _simulation.x(.32);
}
