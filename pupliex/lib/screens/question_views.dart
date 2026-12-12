import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/audio.dart';
import '../core/models.dart';
import '../core/quiz.dart';
import '../core/repository.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import '../theme/tokens.dart';
import '../theme/motion_prefs.dart';
import '../widgets/picture_crop.dart';
import '../v3/pilot/pilot_widgets.dart';
import '../v3/transition/reviewed_cues.dart';
import '../illustrations/vector_art.dart';
import '../worlds/mesh_world.dart';
import '../worlds/world_registry.dart';

typedef AnswerCallback = void Function(bool correct);

/// The session owner must supply a fresh attemptKey for each retry and treat
/// onUnavailable as an ungraded skip or replacement, not a wrong answer.
Widget buildQuestionView(
  Question q,
  AnswerCallback onDone, {
  required SessionBuilder builder,
  required VoidCallback onUnavailable,
  required Object attemptKey,
  bool enabled = true,
}) => QuestionView(
  key: ValueKey(attemptKey),
  q: q,
  builder: builder,
  onDone: onDone,
  onUnavailable: onUnavailable,
  enabled: enabled,
);

enum OptState { idle, correct, wrong, dim }

class OptionTile extends StatelessWidget {
  final Widget child;
  final OptState state;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final String? semanticLabel;
  final bool correctionPulse;
  const OptionTile({
    super.key,
    required this.child,
    this.state = OptState.idle,
    this.onTap,
    this.padding = const EdgeInsets.all(14),
    this.semanticLabel,
    this.correctionPulse = false,
  });
  @override
  Widget build(BuildContext context) {
    final color = switch (state) {
      OptState.correct => PX.good,
      OptState.wrong => PX.bad,
      _ => Theme.of(context).colorScheme.outlineVariant,
    };
    final fill = state == OptState.correct || state == OptState.wrong
        ? PxTokens.feedback(
            Theme.of(context).brightness,
            state == OptState.correct,
          )
        : context.cardColor;
    return Semantics(
      value: switch (state) {
        OptState.correct => 'Correct answer',
        OptState.wrong => 'Incorrect answer',
        OptState.dim => 'Not selected',
        OptState.idle => null,
      },
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: correctionPulse ? 1 : 0),
        duration: MotionPrefs.movement(context, MotionPrefs.wrongShake),
        builder: (context, v, child) => Transform.scale(
          scale: correctionPulse && !MotionPrefs.reduced(context)
              ? 1 + .045 * math.sin(math.pi * v)
              : 1,
          child: child,
        ),
        child: AnimatedOpacity(
          opacity: state == OptState.dim ? .45 : 1,
          duration: PxTokens.motion(context, PxTokens.short),
          child: WrongShake(
            active: state == OptState.wrong,
            child: BouncyTap(
              onTap: onTap,
              semanticLabel: semanticLabel,
              scale: .97,
              child: AnimatedContainer(
                duration: MotionPrefs.fade(
                  context,
                  state == OptState.correct
                      ? MotionPrefs.optionCorrect
                      : state == OptState.wrong
                      ? MotionPrefs.wrongShake
                      : PxTokens.short,
                ),
                padding: padding,
                decoration: BoxDecoration(
                  color: fill,
                  borderRadius: BorderRadius.circular(PxTokens.md),
                  boxShadow: state == OptState.idle
                      ? [BoxShadow(color: color, offset: const Offset(0, 4))]
                      : const [],
                  border: Border.all(
                    color: color,
                    width: state == OptState.idle ? 1.3 : 2,
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(
                        right:
                            state == OptState.correct || state == OptState.wrong
                            ? 24
                            : 0,
                      ),
                      child: child,
                    ),
                    if (state == OptState.correct || state == OptState.wrong)
                      Positioned(
                        right: 0,
                        child: TweenAnimationBuilder<double>(
                          key: ValueKey(state),
                          tween: Tween(
                            begin: MotionPrefs.reduced(context) ? 1 : 0,
                            end: 1,
                          ),
                          duration: MotionPrefs.movement(
                            context,
                            MotionPrefs.optionCorrect,
                          ),
                          curve: Curves.easeOutBack,
                          builder: (context, v, child) =>
                              Transform.scale(scale: v, child: child),
                          child: Icon(
                            state == OptState.correct
                                ? Icons.check_circle
                                : Icons.cancel,
                            color: color,
                            size: 20,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SpeakerButton extends StatelessWidget {
  final String text;
  final bool big;
  final Color color;
  final VoidCallback? onUnavailable;
  const SpeakerButton({
    super.key,
    required this.text,
    this.big = false,
    this.color = PX.primary,
    this.onUnavailable,
  });
  @override
  Widget build(BuildContext context) {
    final sp = context.read<Speaker>();
    return IconButton.filled(
      tooltip: 'Play pronunciation',
      style: IconButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        minimumSize: Size.square(big ? 72 : 48),
      ),
      icon: Icon(Icons.volume_up_rounded, size: big ? 36 : 24),
      onPressed: () async {
        await sp.say(text);
        if (!context.mounted) return;
        if (!sp.available) {
          showSnack(
            context,
            'English voice unavailable. Check your Android voice settings.',
          );
          onUnavailable?.call();
        }
      },
    );
  }
}

/// One state machine for all seven views. Submission and unavailable events
/// are mutually exclusive; presentation never directly changes learning state.
class QuestionView extends StatefulWidget {
  final Question q;
  final SessionBuilder builder;
  final AnswerCallback onDone;
  final VoidCallback onUnavailable;
  final bool enabled;
  const QuestionView({
    super.key,
    required this.q,
    required this.builder,
    required this.onDone,
    required this.onUnavailable,
    this.enabled = true,
  });
  @override
  State<QuestionView> createState() => _QuestionViewState();
}

class _QuestionViewState extends State<QuestionView> {
  final input = TextEditingController();
  final inputFocus = FocusNode();
  final inputKey = GlobalKey();
  final transform = TransformationController();
  final Map<String, bool> images = {};
  late final List<String> tiles;
  final List<int> selectedTiles = [];
  late final List<GlobalKey> _trayKeys, _slotKeys;
  final Map<int, Offset> _flightOffsets = {};
  String? picked;
  bool? result;
  Offset? sceneTap;
  bool terminal = false, audioFailed = false, audioPlayed = false;
  Question get q => widget.q;
  SessionBuilder get builder => widget.builder;
  bool get active => widget.enabled && !terminal;
  bool get pictured => builder.visual(q.word);
  bool get visualRequired =>
      [
        QType.pictureQuiz,
        QType.wordToPicture,
        QType.sceneHunt,
        QType.trueFalse,
      ].contains(q.type) ||
      ([QType.spell, QType.typeIt].contains(q.type) &&
          pictured &&
          !builder.audioAvailable);
  Set<String> get requiredImages {
    if ((builder.reviewed2D != null || builder.nativeArt || builder.meshArt) && q.type == QType.sceneHunt) {
      return {};
    }
    if (q.type == QType.wordToPicture) {
      return q.options.map((w) => w.id).toSet();
    }
    if (visualRequired) return {q.word.id};
    return {};
  }

  bool get ready => requiredImages.every((id) => images[id] == true);
  bool get broken => requiredImages.any((id) => images[id] == false);
  @override
  void initState() {
    super.initState();
    inputFocus.addListener(_revealInput);
    tiles = q.type == QType.spell ? builder.scramble(q.word.letters) : [];
    _trayKeys = List.generate(tiles.length, (_) => GlobalKey());
    _slotKeys = List.generate(tiles.length, (_) => GlobalKey());
    if (q.type == QType.listenPick ||
        ([QType.spell, QType.typeIt].contains(q.type) &&
            builder.audioAvailable &&
            !pictured)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && active && context.read<Speaker>().store.autoSpeak) {
          unawaited(_speak());
        }
      });
    }
  }

  void _revealInput() {
    if (!inputFocus.hasFocus) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = inputKey.currentContext;
      if (mounted && inputFocus.hasFocus && target != null) {
        unawaited(
          Scrollable.ensureVisible(
            target,
            alignment: .35,
            duration: MotionPrefs.movement(
              context,
              const Duration(milliseconds: 180),
            ),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    inputFocus.removeListener(_revealInput);
    inputFocus.dispose();
    input.dispose();
    transform.dispose();
    super.dispose();
  }

  Future<void> _speak() async {
    final sp = context.read<Speaker>();
    await sp.say(q.word.speech);
    if (!mounted || terminal) return;
    setState(() {
      audioFailed = !sp.available;
      if (sp.available) audioPlayed = true;
    });
    // Inline voice error leaves the skip control unobstructed.
  }

  void _image(String id, bool ok) {
    if (!mounted || images[id] == ok) return;
    setState(() => images[id] = ok);
  }

  void _submit(bool ok, {String? choice, Offset? point}) {
    if (!canAnswer) return;
    setState(() {
      terminal = true;
      result = ok;
      picked = choice;
      sceneTap = point;
    });
    FocusManager.instance.primaryFocus?.unfocus();
    final sp = context.read<Speaker>();
    if (ok) {
      sp.good();
    } else {
      sp.bad();
    }
    widget.onDone(ok);
  }

  void _skip() {
    if (!active) return;
    setState(() => terminal = true);
    widget.onUnavailable();
  }

  OptState _option(String id, bool correct) {
    if (result == null) return OptState.idle;
    if (correct) return OptState.correct;
    if (picked == id) return OptState.wrong;
    return OptState.dim;
  }

  Widget _picture(
    Word w, {
    double aspect = 1.5,
    double zoom = .36,
    bool ring = false,
  }) {
    if (!builder.visual(w)) return const Text('Illustration not approved');
    final reviewed = builder.reviewed2D;
    final Widget crop = reviewed != null
        ? AspectRatio(aspectRatio: aspect, child: ReviewedWordCue(transition: reviewed, wordId: w.id, capability: 'recognition', onStateChanged: (state) {
            if (state != PilotImageState.loading) {_image(w.id,state == PilotImageState.ready);}
          }))
        : PictureCrop(
      key: ValueKey('crop:${w.id}'),
      topic: builder.repo.topicOfWord(w),
      word: w,
      aspect: aspect,
      zoom: zoom,
      ring: ring,
      radius: 24,
      meshOnly: builder.meshArt,
      onReady: (ok) => _image(w.id, ok),
    );
    if (!ring) return crop;
    return Stack(
      children: [
        crop,
        Positioned.fill(
          child: IgnorePointer(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: MotionPrefs.movement(context, MotionPrefs.hotspotPulse),
              builder: (context, v, _) => DecoratedBox(
                key: const ValueKey('picture:target-ring'),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: PxTokens.coral.withValues(
                      alpha: .72 + .28 * math.sin(math.pi * v),
                    ),
                    width: 3,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _audio({bool big = true}) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.filled(
          tooltip: 'Play pronunciation',
          style: IconButton.styleFrom(minimumSize: Size.square(big ? 76 : 48)),
          onPressed: active ? () => unawaited(_speak()) : null,
          icon: Icon(Icons.volume_up_rounded, size: big ? 38 : 24),
        ),
        if (audioFailed)
          const Padding(
            padding: EdgeInsets.only(top: PxTokens.s8),
            child: Text(
              'Voice unavailable. Tap to retry.',
              textAlign: TextAlign.center,
            ),
          ),
      ],
    ),
  );
  bool get _valid {
    final choices = [
      QType.pictureQuiz,
      QType.wordToPicture,
      QType.listenPick,
    ].contains(q.type);
    if (choices &&
        (q.options.length != 4 ||
            q.options.map((o) => normalizedText(o.text)).toSet().length != 4 ||
            q.options.where((o) => o.id == q.word.id).length != 1)) {
      return false;
    }
    if (visualRequired && q.type != QType.sceneHunt && !pictured) return false;
    if (q.type == QType.sceneHunt && builder.reviewed2D == null && !pictured) return false;
    if (q.type == QType.wordToPicture && !q.options.every(builder.visual)) {
      return false;
    }
    if (q.type == QType.sceneHunt && !builder.sceneEligible(q.word)) {
      return false;
    }
    if (q.type == QType.trueFalse && q.shown == null) return false;
    if ([QType.spell, QType.typeIt].contains(q.type) && !q.word.spellable) {
      return false;
    }
    if (q.type == QType.listenPick && !builder.audioAvailable) return false;
    if ([QType.spell, QType.typeIt].contains(q.type) &&
        !pictured &&
        !builder.audioAvailable) {
      return false;
    }
    return true;
  }

  bool get spelling => q.type == QType.spell || q.type == QType.typeIt;
  bool get cueReady => q.type == QType.listenPick
      ? audioPlayed
      : spelling
      ? (audioPlayed || (pictured && images[q.word.id] == true))
      : true;
  bool get canAnswer => active && ready && !broken && cueReady;
  @override
  Widget build(BuildContext context) {
    if (!_valid) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const EmptyState(
            emoji: '📘',
            title: 'Question unavailable',
            message: 'This item does not have the required learning resource.',
          ),
          PxButton(
            label: 'Skip without penalty',
            outlined: true,
            onTap: active ? _skip : null,
          ),
        ],
      );
    }
    final body = switch (q.type) {
      QType.pictureQuiz => _pictureQuiz(),
      QType.wordToPicture => _wordToPicture(),
      QType.listenPick => _listenPick(),
      QType.spell => _spell(),
      QType.typeIt => _typeIt(),
      QType.sceneHunt => _scene(),
      QType.trueFalse => _trueFalse(),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          q.type.title.toUpperCase(),
          style: TextStyle(
            color: context.subtle,
            fontSize: 12,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(switch (q.type) {
          QType.pictureQuiz => 'What can you see?',
          QType.wordToPicture => 'Find the matching picture',
          QType.listenPick => 'What did you hear?',
          QType.spell => 'Build the word',
          QType.typeIt => 'Write the word',
          QType.sceneHunt => 'Explore the scene',
          QType.trueFalse => 'Is this correct?',
        }, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 14),
        body,
        if (broken ||
            (active && (!ready || !cueReady) && q.type != QType.sceneHunt)) ...[
          const SizedBox(height: PxTokens.s12),
          PxButton(
            label: 'Skip without penalty',
            outlined: true,
            onTap: active ? _skip : null,
          ),
        ],
        if (result != null)
          Padding(
            padding: const EdgeInsets.only(top: PxTokens.s12),
            child: Semantics(
              liveRegion: true,
              child: Text(
                result!
                    ? 'Correct!'
                    : 'Not quite. The answer is ${q.word.display}.',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: context.textColor,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _textChoices() => Column(
    children: [
      for (final o in q.options)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: OptionTile(
            key: ValueKey('option:${o.id}'),
            state: _option(o.id, o.id == q.word.id),
            correctionPulse: result == false && o.id == q.word.id,
            onTap: canAnswer
                ? () => _submit(o.id == q.word.id, choice: o.id)
                : null,
            child: Center(
              child: Text(
                o.display,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
    ],
  );
  Widget _pictureQuiz() => Column(
    children: [
      _picture(q.word, ring: true),
      const SizedBox(height: PxTokens.s16),
      _textChoices(),
    ],
  );
  Widget _listenPick() => Column(
    children: [
      _audio(),
      const SizedBox(height: PxTokens.s16),
      const Text(
        'Listen, then choose the written word.',
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: PxTokens.s16),
      _textChoices(),
    ],
  );
  Widget _wordToPicture() => Column(
    children: [
      Text(
        q.word.display,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      if (builder.audioAvailable) _audio(big: false),
      const SizedBox(height: PxTokens.s12),
      LayoutBuilder(
        builder: (context, c) {
          final cols = c.maxWidth >= 260 ? 2 : 1;
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: q.options.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: cols,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1,
            ),
            itemBuilder: (context, i) {
              final o = q.options[i];
              return OptionTile(
                key: ValueKey('option:${o.id}'),
                semanticLabel: 'Picture option ${i + 1}',
                state: _option(o.id, o.id == q.word.id),
                correctionPulse: result == false && o.id == q.word.id,
                padding: const EdgeInsets.all(6),
                onTap: canAnswer
                    ? () => _submit(o.id == q.word.id, choice: o.id)
                    : null,
                child: _picture(o, aspect: 1),
              );
            },
          );
        },
      ),
    ],
  );
  Widget _spellingPrompt() => Column(
    children: [
      if (pictured) _picture(q.word, ring: true),
      if (builder.audioAvailable) ...[
        const SizedBox(height: PxTokens.s12),
        _audio(big: !pictured),
      ],
      const SizedBox(height: PxTokens.s12),
    ],
  );
  String get _assembled => selectedTiles.map((i) => tiles[i]).join();
  Offset? _center(GlobalKey key) {
    final box = key.currentContext?.findRenderObject();
    return box is RenderBox && box.attached && box.hasSize
        ? box.localToGlobal(box.size.center(Offset.zero))
        : null;
  }

  void _selectLetter(int i) {
    if (!active ||
        selectedTiles.contains(i) ||
        selectedTiles.length >= tiles.length) {
      return;
    }
    final source = _center(_trayKeys[i]),
        target = _center(_slotKeys[selectedTiles.length]);
    if (builder.store.haptics) {
      unawaited(HapticFeedback.selectionClick().catchError((Object _) {}));
    }
    setState(() {
      _flightOffsets.remove(i);
      if (!MotionPrefs.reduced(context) && source != null && target != null) {
        _flightOffsets[i] = source - target;
      }
      selectedTiles.add(i);
    });
  }

  void _undoLetter(int slot) {
    if (!active || slot >= selectedTiles.length) return;
    setState(() {
      selectedTiles.removeAt(slot);
      _flightOffsets.clear();
    });
  }

  Widget _slotLetter(int slot) {
    if (slot >= selectedTiles.length) {
      return const Text(
        '_',
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
      );
    }
    final tile = selectedTiles[slot], offset = _flightOffsets[tile];
    final text = Text(
      tiles[tile].toUpperCase(),
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
    );
    if (MotionPrefs.reduced(context) || result == false) return text;
    if (result == true) {
      return TweenAnimationBuilder<double>(
        key: ValueKey(('correct', slot)),
        tween: Tween(begin: 0, end: 1),
        duration: MotionPrefs.letterFlight + Duration(milliseconds: slot * 30),
        curve: Interval(slot * 30 / (220 + slot * 30), 1),
        builder: (context, v, child) => Transform.scale(
          scale: 1 + .12 * math.sin(math.pi * v),
          child: child,
        ),
        child: text,
      );
    }
    if (offset == null) return text;
    return TweenAnimationBuilder<double>(
      key: ValueKey(('flight', tile, slot)),
      tween: Tween(begin: 0, end: 1),
      duration: MotionPrefs.letterFlight,
      builder: (context, v, child) {
        final arc = Offset(0, -32 * math.sin(math.pi * v));
        if (v >= 1) return child!;
        final b = Theme.of(context).brightness;
        return Transform.translate(
          offset: offset * (1 - v) + arc,
          transformHitTests: false,
          child: OverflowBox(
            maxWidth: PxTokens.target,
            maxHeight: PxTokens.buttonHeight,
            child: SizedBox(
              key: const ValueKey('spelling:flying-keycap'),
              width: PxTokens.target,
              height: 54,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: PxTokens.outline(b),
                  borderRadius: BorderRadius.circular(PxTokens.sm),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: PxTokens.keycap),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: PxTokens.surface(b),
                      border: Border.all(color: PxTokens.outline(b)),
                      borderRadius: BorderRadius.circular(PxTokens.sm),
                    ),
                    child: Center(child: child),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      child: text,
    );
  }

  Widget _spell() => Column(
    children: [
      _spellingPrompt(),
      WrongShake(
        active: result == false,
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: 6,
          runSpacing: 6,
          children: [
            for (var i = 0; i < tiles.length; i++)
              SizedBox(
                key: _slotKeys[i],
                width: 48,
                height: 54,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    backgroundColor: result == null
                        ? null
                        : PxTokens.feedback(
                            Theme.of(context).brightness,
                            result!,
                          ),
                    side: BorderSide(
                      color: result == null
                          ? Theme.of(context).colorScheme.outline
                          : result!
                          ? PxTokens.correct
                          : PxTokens.wrong,
                    ),
                  ),
                  onPressed: active && i < selectedTiles.length
                      ? () => _undoLetter(i)
                      : null,
                  child: Semantics(
                    label: i < selectedTiles.length
                        ? 'Slot ${i + 1}, ${tiles[selectedTiles[i]].toUpperCase()}, remove letter'
                        : 'Empty slot ${i + 1}',
                    excludeSemantics: true,
                    child: _slotLetter(i),
                  ),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: PxTokens.s16),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          for (var i = 0; i < tiles.length; i++)
            SizedBox(
              key: _trayKeys[i],
              width: 48,
              height: 54,
              child: OptionTile(
                key: ValueKey('letter:$i'),
                padding: EdgeInsets.zero,
                semanticLabel: selectedTiles.contains(i)
                    ? 'Letter ${i + 1}, used'
                    : 'Letter ${tiles[i].toUpperCase()}, tile ${i + 1}',
                onTap: active && !selectedTiles.contains(i)
                    ? () => _selectLetter(i)
                    : null,
                child: Center(
                  child: Text(
                    selectedTiles.contains(i) ? '' : tiles[i].toUpperCase(),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      const SizedBox(height: PxTokens.s16),
      PxButton(
        label: 'Check spelling',
        onTap: canAnswer && selectedTiles.length == tiles.length
            ? () => _submit(_assembled == q.word.letters)
            : null,
      ),
      TextButton(
        onPressed: active && selectedTiles.isNotEmpty
            ? () => setState(() {
                selectedTiles.clear();
                _flightOffsets.clear();
              })
            : null,
        child: const Text('Clear letters'),
      ),
    ],
  );
  Widget _typeIt() => Column(
    children: [
      _spellingPrompt(),
      WrongShake(
        active: result == false,
        child: TextField(
          key: inputKey,
          focusNode: inputFocus,
          controller: input,
          enabled: active,
          scrollPadding: const EdgeInsets.all(32),
          autocorrect: false,
          enableSuggestions: false,
          textCapitalization: TextCapitalization.none,
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _checkTyped(),
          decoration: InputDecoration(
            labelText: 'Type your answer',
            helperText: 'Starts with ${q.word.letters[0].toUpperCase()}',
          ),
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
      ),
      const SizedBox(height: PxTokens.s16),
      PxButton(
        label: 'Check answer',
        onTap: canAnswer && input.text.trim().isNotEmpty ? _checkTyped : null,
      ),
    ],
  );
  void _checkTyped() {
    if (canAnswer && input.text.trim().isNotEmpty) {
      _submit(normalizedText(input.text) == normalizedText(q.word.text));
    }
  }

  Widget _scene() {
    final reviewed = builder.reviewed2D;
    if (reviewed != null) {
      return Column(children: [
        Text(q.word.display,textAlign: TextAlign.center,style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: PxTokens.s12),
        ReviewedSceneQuestion(transition:reviewed,wordId:q.word.id,topicId:q.word.topicId,page:q.word.page,enabled:active,onAnswer:_submit,onSkip:_skip),
      ]);
    }
    if (builder.meshArt) return _meshScene();
    if (builder.nativeArt) return _nativeScene();
    final page = builder.repo.topicOfWord(q.word).pages[q.word.page];
    return Column(
      children: [
        Text(
          q.word.display,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: PxTokens.s8),
        const Text(
          'Pinch to zoom. Tap the matching object.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: PxTokens.s12),
        ClipRRect(
          borderRadius: BorderRadius.circular(PxTokens.md),
          child: AspectRatio(
            aspectRatio: page.aspect,
            child: LayoutBuilder(
              builder: (context, c) {
                final w = c.maxWidth, h = c.maxHeight;
                return InteractiveViewer(
                  transformationController: transform,
                  maxScale: 4,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: canAnswer
                        ? (d) {
                            final n = Offset(
                              d.localPosition.dx / w,
                              d.localPosition.dy / h,
                            );
                            if (n.dx >= 0 &&
                                n.dx <= 1 &&
                                n.dy >= 0 &&
                                n.dy <= 1) {
                              _submit(
                                builder.sceneHit(q.word, n.dx, n.dy),
                                point: n,
                              );
                            }
                          }
                        : null,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ReadyArtwork(
                          page: page,
                          cacheWidth: page.w,
                          onReady: (ok) => _image(q.word.id, ok),
                        ),
                        if (result != null)
                          Positioned(
                            left: q.word.hx! * w - 19,
                            top: q.word.hy! * h - 19,
                            child: const IgnorePointer(
                              child: PulseDot(size: 20, color: PX.good),
                            ),
                          ),
                        if (result == false && sceneTap != null)
                          Positioned(
                            left: sceneTap!.dx * w - 12,
                            top: sceneTap!.dy * h - 12,
                            child: const IgnorePointer(
                              child: Icon(
                                Icons.cancel,
                                color: PX.bad,
                                size: 24,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        TextButton.icon(
          onPressed: () => transform.value = Matrix4.identity(),
          icon: const Icon(Icons.zoom_out_map),
          label: const Text('Reset zoom'),
        ),
        if (!broken)
          TextButton(
            onPressed: active ? _skip : null,
            child: const Text('Skip without penalty'),
          ),
      ],
    );
  }

  Widget _meshScene() {
    final mesh = meshForTopic(q.word.topicId);
    if (mesh == null) {
      return TextButton(
        onPressed: active ? _skip : null,
        child: const Text('Skip without penalty'),
      );
    }
    return Column(
      children: [
        Text(
          q.word.display,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: PxTokens.s8),
        const Text(
          'Tap the matching 3D object. Pinch to zoom.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: PxTokens.s12),
        ClipRRect(
          borderRadius: BorderRadius.circular(PxTokens.md),
          child: ColoredBox(
            color: const Color(0xffeaf1f3),
            child: AspectRatio(
              aspectRatio: MeshWorld.canvasSize.aspectRatio,
              child: InteractiveViewer(
                transformationController: transform,
                maxScale: 4,
                child: Semantics(
                  image: true,
                  label: '3D scene. Locate the requested object, or use Skip without penalty.',
                  child: LayoutBuilder(
                    builder: (context, c) => GestureDetector(
                      key: const ValueKey('scene:mesh-target'),
                      excludeFromSemantics: true,
                      behavior: HitTestBehavior.opaque,
                      onTapUp: canAnswer
                          ? (d) {
                              final point = Offset(
                                d.localPosition.dx / c.maxWidth,
                                d.localPosition.dy / c.maxHeight,
                              );
                              final id = mesh.pick(
                                Offset(
                                  point.dx * MeshWorld.canvasSize.width,
                                  point.dy * MeshWorld.canvasSize.height,
                                ),
                              );
                              if (id != null && builder.repo.word(id) != null) {
                                _submit(
                                  id == q.word.id,
                                  choice: id,
                                  point: point,
                                );
                              }
                            }
                          : null,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          RepaintBoundary(
                            child: CustomPaint(
                              painter: WorldMeshPainter(
                                mesh,
                                selected: result == null ? null : q.word.id,
                              ),
                              child: const SizedBox.expand(),
                            ),
                          ),
                          if (result != null &&
                              mesh.visiblePoint(q.word.id) != null)
                            Positioned(
                              left:
                                  mesh.visiblePoint(q.word.id)!.dx /
                                      MeshWorld.canvasSize.width *
                                      c.maxWidth -
                                  20,
                              top:
                                  mesh.visiblePoint(q.word.id)!.dy /
                                      MeshWorld.canvasSize.height *
                                      c.maxHeight -
                                  20,
                              child: const IgnorePointer(
                                child: _SceneAnswerRing(),
                              ),
                            ),
                          if (result == false && sceneTap != null)
                            Positioned(
                              left: sceneTap!.dx * c.maxWidth - 12,
                              top: sceneTap!.dy * c.maxHeight - 12,
                              child: const IgnorePointer(
                                child: Icon(
                                  Icons.cancel,
                                  key: ValueKey('scene:wrong-tap'),
                                  color: PxTokens.wrong,
                                  size: 24,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        TextButton.icon(
          onPressed: () => transform.value = Matrix4.identity(),
          icon: const Icon(Icons.zoom_out_map),
          label: const Text('Reset zoom'),
        ),
        TextButton(
          onPressed: active ? _skip : null,
          child: const Text('Skip without penalty'),
        ),
      ],
    );
  }

  Widget _nativeScene() => Column(
    children: [
      Text(
        q.word.display,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      const SizedBox(height: PxTokens.s8),
      const Text(
        'Tap the matching object. Pinch to zoom.',
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: PxTokens.s12),
      AspectRatio(
        aspectRatio: 1.6,
        child: InteractiveViewer(
          transformationController: transform,
          maxScale: 4,
          child: VectorRoom(
            topic: builder.repo.topicOfWord(q.word),
            selectedId: result == null ? null : q.word.id,
            revealLabels: false,
            onSelect: canAnswer
                ? (word) => _submit(word.id == q.word.id, choice: word.id)
                : null,
          ),
        ),
      ),
      TextButton.icon(
        onPressed: () => transform.value = Matrix4.identity(),
        icon: const Icon(Icons.zoom_out_map),
        label: const Text('Reset zoom'),
      ),
      TextButton(
        onPressed: active ? _skip : null,
        child: const Text('Skip without penalty'),
      ),
    ],
  );
  Widget _trueFalse() => Column(
    children: [
      _picture(q.word, ring: true),
      const SizedBox(height: PxTokens.s16),
      Text(
        'This is “${q.shown!.text}”',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      const SizedBox(height: PxTokens.s16),
      Row(
        children: [
          for (final v in [false, true])
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: PxTokens.s4),
                child: OptionTile(
                  state: _option(v.toString(), v == q.statementTrue),
                  correctionPulse: result == false && v == q.statementTrue,
                  onTap: canAnswer
                      ? () =>
                            _submit(v == q.statementTrue, choice: v.toString())
                      : null,
                  child: Center(
                    child: Text(
                      v ? 'True' : 'False',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ],
  );
}

/// A finite correction cue; no repeating ticker can block a session transition.
class _SceneAnswerRing extends StatelessWidget {
  const _SceneAnswerRing();
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: MotionPrefs.movement(context, MotionPrefs.hotspotPulse),
    builder: (context, v, _) => SizedBox.square(
      dimension: 40,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (!MotionPrefs.reduced(context) && v < 1)
            Container(
              width: 24 + 16 * v,
              height: 24 + 16 * v,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: PxTokens.correct.withValues(alpha: 1 - v),
                  width: 3,
                ),
              ),
            ),
          Container(
            key: const ValueKey('scene:correct-ring'),
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: PxTokens.correct, width: 3),
            ),
          ),
        ],
      ),
    ),
  );
}
