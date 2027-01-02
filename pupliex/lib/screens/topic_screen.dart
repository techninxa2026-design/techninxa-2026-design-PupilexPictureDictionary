import '../v3/preview/study_coverage.dart';
import '../v3/preview/preview_explorer.dart';
import '../v3/preview/study_games.dart';
import '../v3/preview/study_listening.dart';
import '../v3/preview/study_production.dart';
import '../v3/preview/study_speaking.dart';
import '../v3/preview/study_round.dart';
import '../v3/preview/study_round_screen.dart';
import '../v3/preview/study_review.dart';
import '../v3/preview/study_review_stats.dart';
import '../l10n/generated/app_localizations.dart';
import '../v3/transition/generated_word_images.dart';
import '../l10n/ui_text.dart';
import 'dart:async';

import 'package:material_ui/material_ui.dart';


import 'package:provider/provider.dart';

import '../core/audio.dart';
import '../core/models.dart';
import '../core/progress_store.dart';
import '../core/quiz.dart';
import '../core/repository.dart';
import '../widgets/common.dart';
import '../widgets/picture_crop.dart';
import '../v3/transition/reviewed_bindings.dart';
import '../v3/pilot/pilot_catalog.dart';
import '../v3/pilot/pilot_widgets.dart';

import '../theme/tokens.dart';
import '../theme/px_text.dart';
import '../widgets/px_progress.dart';
import 'word_card.dart';
import 'guided_lesson_screen.dart';
import '../widgets/pip_mascot.dart';
import 'reference_gallery_screen.dart';
import 'session_screen.dart';
import 'flashcards_screen.dart';
import 'memory_match_screen.dart';
import 'speak_screen.dart';
import 'text_study_screen.dart';
import '../v3/preview/picture_study.dart' show StudyDirection;

/// Local editorial approval, not automatic hotspot detection. Each approved ID
/// must have an accurate crop AND answer-free full scene at the displayed scale.
class PictureApprovals {
  final Set<String> ids;
  final bool invalid;
  const PictureApprovals.empty() : ids = const {}, invalid = false;
  PictureApprovals._(Set<String> ids)
    : ids = Set.unmodifiable(ids),
      invalid = false;
  factory PictureApprovals.fromJson(Object? value, Repository repo) {
    if (value is! Map<String, dynamic> ||
        value['version'] != 1 ||
        value['approvedWordIds'] is! List) {
      throw const FormatException('Invalid picture approval manifest');
    }
    final ids = <String>{};
    for (final id in value['approvedWordIds'] as List) {
      if (id is! String || repo.word(id)?.hasPic != true) {
        throw const FormatException('Unknown or unlocated approved word');
      }
      ids.add(id);
    }
    return PictureApprovals._(ids);
  }

  /// The old crop approval manifest is intentionally ignored. This registry
  /// describes independently drawn art, never coordinates from the book.
  static Future<PictureApprovals> load(
    Repository repo, {
    AssetBundle? bundle,
  }) async => const PictureApprovals.empty();
}

enum PracticeKind {
  mixed,
  review,
  daily,
  picture,
  find,
  listen,
  tiles,
  typing,
  scene,
  lightning,
  flashcards,
  memory,
  speak,
}

extension PracticeKindInfo on PracticeKind {
  String get title => switch (this) {
    PracticeKind.mixed => 'Mixed practice',
    PracticeKind.review => 'Smart review',
    PracticeKind.daily => 'Daily challenge',
    PracticeKind.picture => 'Picture quiz',
    PracticeKind.find => 'Find the picture',
    PracticeKind.listen => 'Listen & pick',
    PracticeKind.tiles => 'Letter tiles',
    PracticeKind.typing => 'Type it',
    PracticeKind.scene => 'Scene hunt',
    PracticeKind.lightning => 'True/false lightning',
    PracticeKind.flashcards => 'Flashcards',
    PracticeKind.memory => 'Memory match',
    PracticeKind.speak => 'Speak it',
  };
  IconData get icon => switch (this) {
    PracticeKind.mixed => Icons.shuffle_rounded,
    PracticeKind.review => Icons.refresh_rounded,
    PracticeKind.daily => Icons.bolt_rounded,
    PracticeKind.picture => Icons.image_outlined,
    PracticeKind.find => Icons.grid_view_rounded,
    PracticeKind.listen => Icons.headphones_rounded,
    PracticeKind.tiles => Icons.abc_rounded,
    PracticeKind.typing => Icons.keyboard_outlined,
    PracticeKind.scene => Icons.travel_explore_rounded,
    PracticeKind.lightning => Icons.timer_outlined,
    PracticeKind.flashcards => Icons.style_outlined,
    PracticeKind.memory => Icons.extension_outlined,
    PracticeKind.speak => Icons.mic_none_rounded,
  };
  StudyGame? get previewGame => switch (this) {
    PracticeKind.picture => StudyGame.picture,
    PracticeKind.find => StudyGame.find,
    PracticeKind.scene => StudyGame.scene,
    PracticeKind.lightning => StudyGame.lightning,
    PracticeKind.memory => StudyGame.memory,
    _ => null,
  };
  bool get hasPrivatePreview => previewGame != null || this == PracticeKind.listen || this == PracticeKind.tiles || this == PracticeKind.typing || this == PracticeKind.speak;
  bool get needsPictures => [
    PracticeKind.picture,
    PracticeKind.find,
    PracticeKind.scene,
    PracticeKind.lightning,
    PracticeKind.memory,
  ].contains(this);
  List<Question> questions(SessionBuilder e, List<Word> pool) => switch (this) {
    PracticeKind.mixed => e.fromWords(
      pool,
      QType.values,
      count: 10,
      allowFallback: true,
    ),
    PracticeKind.review => e.review(),
    PracticeKind.daily => e.dailyChallenge(),
    PracticeKind.picture => e.fromWords(pool, [QType.pictureQuiz]),
    PracticeKind.find => e.fromWords(pool, [QType.wordToPicture]),
    PracticeKind.listen => e.fromWords(pool, [QType.listenPick]),
    PracticeKind.tiles => e.fromWords(pool, [QType.spell], count: 8),
    PracticeKind.typing => e.fromWords(pool, [QType.typeIt], count: 8),
    PracticeKind.scene => e.fromWords(pool, [QType.sceneHunt], count: 8),
    PracticeKind.lightning => e.lightning(pool, count: 20),
    PracticeKind.flashcards ||
    PracticeKind.memory ||
    PracticeKind.speak => const [],
  };
}

final Set<NavigatorState> _launching = {};
Future<void> launchPractice(
  BuildContext context,
  PracticeKind kind, {
  Topic? topic,
  List<Word>? words,
  bool legacyReview = false,
}) async {
  final nav = Navigator.of(context);
  if (!_launching.add(nav)) return;
  try {
    final repo = context.read<Repository>(),
        store = context.read<ProgressStore>(),
        speaker = context.read<Speaker>();
    final approvals = context.read<PictureApprovals>();
    final reviewed = context.read<Reviewed2DTransition?>();
    final preview = context.read<GeneratedWordImages?>();
    void practiced(StudyDirection direction, String id) {
      // Deliberately store only participation, never an answer or a grade.
      final history = store.studyHistory(direction.name);
      unawaited(history.save(day: dayKey(DateTime.now()), word: id).then((ok) {
        if (!ok && context.mounted) {
          showSnack(context, AppLocalizations.of(context).saveFailed);
        }
      }));
    }
    final game = kind.previewGame;
    if (reviewed == null && preview?.glossary != null &&
        (kind == PracticeKind.flashcards || kind == PracticeKind.daily || kind == PracticeKind.mixed)) {
      final direction = draftCourseDirection(store.studyCourse);
      final pool = words ?? topic?.words ?? repo.allWords;
      final mode = switch (kind) {
        PracticeKind.daily => StudyRoundKind.daily,
        PracticeKind.flashcards => StudyRoundKind.cards,
        _ => StudyRoundKind.mixed,
      };
      await speaker.stop();
      final textOnly = kind == PracticeKind.mixed && !speaker.available &&
          !await speaker.hasStudyVoice(direction.target!);
      if (!context.mounted) return;
      // Keep the explicit weak/saved order, including its ten distinct
      // entries. An unfiltered pool can still rotate across the dictionary.
      final labels = <String>{};
      final fallbackPool = textOnly && words != null
          ? pool.where((w) => labels.add(normalizedText(w.text))).take(10).toList()
          : pool;
      await nav.push(MaterialPageRoute<void>(
        builder: (_) => textOnly
          ? StudyProduction(images: preview!, pool: fallbackPool, tiles: false,
              initialDirection: direction.name, onPracticed: practiced, fallback: true)
          : StudyRoundScreen(kind: mode, images: preview!, pool: pool, topic: topic),
      ));
      return;
    }
    if (reviewed == null && preview?.glossary != null &&
        kind == PracticeKind.review && !legacyReview) {
      final pool = words ?? topic?.words ?? repo.allWords;
      await speaker.stop();
      if (!context.mounted) return;
      await nav.push(MaterialPageRoute<void>(
        builder: (_) => StudyReview(
          images: preview!,
          pool: pool,
          voice: speaker,
          initialDirection: store.studyCourse,
          onPracticed: practiced,
        ),
      ));
      return;
    }
    if (reviewed == null && preview?.glossary != null && kind == PracticeKind.listen) {
      final pool = words ?? topic?.words ?? repo.allWords;
      if (pool.isEmpty) {
        showSnack(context, 'No words available in this topic.');
        return;
      }
      await speaker.stop();
      if (!context.mounted) return;
      await nav.push(MaterialPageRoute<void>(
        builder: (_) => StudyListening(
          images: preview!,
          repo: repo,
          pool: pool,
          voice: speaker,
          autoSpeak: store.autoSpeak,
          initialDirection: store.studyCourse,
          onPracticed: practiced,
        ),
      ));
      return;
    }
    if (reviewed == null && preview?.glossary != null &&
        (kind == PracticeKind.tiles || kind == PracticeKind.typing)) {
      final pool = words ?? topic?.words ?? repo.allWords;
      if (pool.isEmpty) {
        showSnack(context, 'No words available in this topic.');
        return;
      }
      await speaker.stop();
      if (!context.mounted) return;
      await nav.push(MaterialPageRoute<void>(
        builder: (_) => StudyProduction(
          images: preview!,
          pool: pool,
          tiles: kind == PracticeKind.tiles,
          initialDirection: store.studyCourse,
          onPracticed: practiced,
        ),
      ));
      return;
    }
    if (reviewed == null && preview?.glossary != null && kind == PracticeKind.speak) {
      final pool = words ?? topic?.words ?? repo.allWords;
      if (pool.isEmpty) {
        showSnack(context, 'No words available in this topic.');
        return;
      }
      final recognition = context.read<SpeechRecognition?>();
      await speaker.stop();
      if (!context.mounted) return;
      await nav.push(MaterialPageRoute<void>(
        builder: (_) => StudySpeaking(
          images: preview!,
          pool: pool,
          voice: speaker,
          recognition: recognition,
          initialDirection: store.studyCourse,
          onPracticed: practiced,
        ),
      ));
      return;
    }
    if (reviewed == null && preview?.glossary != null && game != null) {
      final pool = words ?? topic?.words ?? repo.allWords;
      if (pool.isEmpty) {
        showSnack(context, 'No words available in this topic.');
        return;
      }
      await speaker.stop();
      if (!context.mounted) return;
      await nav.push(MaterialPageRoute<void>(
        builder: (_) => StudyGames(
          game: game,
          title: kind.title,
          images: preview!,
          pool: pool,
          repo: repo,
          voice: speaker,
          initialDirection: store.studyCourse,
          onPracticed: practiced,
        ),
      ));
      return;
    }
    if (!speaker.available) await speaker.init();
    await speaker.stop();
    if (!context.mounted) return;
    final engine = SessionBuilder(
      repo,
      store,
      approvedPictures: approvals.ids,
      audioAvailable: speaker.available,
      reviewed2D:reviewed,
    );
    final pool = List<Word>.unmodifiable(
      words ?? topic?.words ?? repo.allWords,
    );
    if (kind == PracticeKind.flashcards ||
        kind == PracticeKind.memory ||
        kind == PracticeKind.speak) {
      if (pool.isEmpty) {
        showSnack(context, 'No words available in this topic.');
        return;
      }
      if (kind == PracticeKind.memory &&
          memoryDeck(pool, approvals.ids, reviewed2D:reviewed).isEmpty) {
        showSnack(
          context,
          'Memory match needs six distinct approved illustrations.',
        );
        return;
      }
      final screen = switch (kind) {
        PracticeKind.flashcards => FlashcardsScreen(
          words: pool,
          approved: approvals.ids,

        ),
        PracticeKind.memory => MemoryMatchScreen(
          words: pool,
          approved: approvals.ids,

        ),
        _ => SpeakScreen(words: pool),
      };
      await nav.push(MaterialPageRoute<void>(builder: (_) => screen));
      return;
    }
    final initial = kind.questions(engine, pool);
    if (initial.isEmpty) {
      // No usable cue may ever become a guessed or scored question.
      // Give the learner an explicit self-study route instead, preserving
      // the original scope and any existing due-review schedule.
      const textKinds = {
        PracticeKind.mixed, PracticeKind.daily, PracticeKind.review,
        PracticeKind.listen, PracticeKind.tiles, PracticeKind.typing,
      };
      if (!engine.audioAvailable && textKinds.contains(kind)) {
        final due = store.dueWords(repo, limit: repo.wordCount);
        final weak = store.weakWords(repo, limit: repo.wordCount);
        final fresh = repo.allWords.where((w) => (store.progressOf(w.id)?.seen ?? 0) == 0);
        final fallback = <Word>[], ids = <String>{}, labels = <String>{};
        final cap = kind == PracticeKind.tiles || kind == PracticeKind.typing ? 8 : 10;
        void add(Iterable<Word> words, int quota) {
          var added = 0;
          for (final w in words) {
            if (fallback.length >= cap || added >= quota) break;
            final label = normalizedText(w.text);
            if (ids.contains(w.id) || labels.contains(label)) continue;
            ids.add(w.id);
            labels.add(label);
            fallback.add(w);
            added++;
          }
        }
        if (kind == PracticeKind.review) {
          add(due, cap);
        } else if (kind == PracticeKind.daily) {
          add(due, 5);
          add(weak, 2);
          add(fresh, 3);
          add([...due, ...weak, ...fresh], cap);
        } else {
          add(pool, cap);
        }
        if (fallback.isNotEmpty && !fallback.any(engine.visual)) {
          final direction = StudyDirection.values.firstWhere(
            (d) => d.target != null && d.name == store.studyCourse,
            orElse: () => StudyDirection.englishBengali,
          );
          final privateProduction = reviewed == null && preview?.glossary != null &&
              StudyProductionCatalog.build(fallback, preview!.glossary!, direction, tiles: false).isNotEmpty;
          await nav.push(MaterialPageRoute<void>(builder: (_) => privateProduction
            ? StudyProduction(images: preview, pool: fallback, tiles: false,
                initialDirection: direction.name, onPracticed: practiced, fallback: true)
            : TextStudyScreen(words: fallback)));
          return;
        }
      }
      showSnack(
        context,
        kind == PracticeKind.review && store.dueWords(repo, limit: 1).isEmpty
            ? 'No words are due for review right now.'
            : kind.needsPictures
            ? 'No eligible reviewed 2D pictures for this activity yet.'
            : 'No eligible questions. Try a different activity or check the English voice settings.',
      );
      return;
    }
    var first = true;
    List<Question> factory() {
      if (first) {
        first = false;
        return initial;
      }
      return kind.questions(engine, pool);
    }

    await nav.push(
      MaterialPageRoute<void>(
        builder: (_) => SessionScreen(
          builder: engine,
          questions: factory,
          title: kind.title,
          timed: kind == PracticeKind.lightning,
          requestedQuestions: kind == PracticeKind.mixed ? 10 : null,
        ),
      ),
    );
  } finally {
    _launching.remove(nav);
  }
}

void openTopic(BuildContext context, Topic topic, {Word? word}) {
  final p = context.read<ProgressStore>();
  p.openTopic(topic.id);
  if (word != null) p.markSeen(word);
  if (hasReferenceGallery(topic)) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReferenceGalleryScreen(topic: topic),
      ),
    );
    return;
  }
  // Expanded source topics may now have words AND an existing gallery.
  // Keep the vocabulary route primary; the gallery stays independently reachable.
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) =>
          TopicScreen(topic: topic, initialWord: word),
    ),
  );
}

/// Matrix for a hotspot in viewport coordinates, constrained to the scene bounds.
Matrix4 sceneFocusTransform(
  Size viewport,
  Rect artRect,
  double hx,
  double hy, {
  double scale = 2.5,
}) {
  if (viewport.isEmpty || artRect.isEmpty) return Matrix4.identity();
  final pos = Offset(
    artRect.left + hx * artRect.width,
    artRect.top + hy * artRect.height,
  );
  final s = scale.clamp(1.0, 4.0).toDouble();
  final dx = (viewport.width / 2 - pos.dx * s)
      .clamp(viewport.width * (1 - s), 0.0)
      .toDouble();
  final dy = (viewport.height / 2 - pos.dy * s)
      .clamp(viewport.height * (1 - s), 0.0)
      .toDouble();
  return Matrix4.identity()
    ..setEntry(0, 0, s)
    ..setEntry(1, 1, s)
    ..setEntry(0, 3, dx)
    ..setEntry(1, 3, dy);
}

class TopicScreen extends StatefulWidget {
  final Topic topic;
  final Word? initialWord;

  const TopicScreen({
    super.key,
    required this.topic,
    this.initialWord,

  });
  @override
  State<TopicScreen> createState() => _TopicScreenState();
}

class _TopicScreenState extends State<TopicScreen> {
  final transform = TransformationController();
  late final Speaker speaker;
  int tab = 0, page = 0;
  final _pageTransforms = <int, Matrix4>{};
  final _pageSelections = <int, Word>{};
  Word? selected;
  int _speechTicket = 0;
  int _previewFocusRequest = 0;
  String? _previewFocusWordId;
  Future<StudyReviewOverview>? _draftReminders;
  StudyDirection? _reminderDirection;

  Topic get topic => widget.topic;
  @override
  void initState() {
    super.initState();
    speaker = context.read<Speaker>();
    if (context.read<Reviewed2DTransition?>() == null &&
        context.read<GeneratedWordImages?>()?.hasPagePreviews == true) {
      tab = 4;
    }
    final initial = widget.initialWord;
    selected = initial != null && initial.topicId == topic.id ? initial : null;
    if (selected != null) {
      tab = 2;
      final word = selected!;
      page = word.page;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            selected?.id == word.id &&
            _speechTicket == 0 &&
            context.read<ProgressStore>().autoSpeak) {
          unawaited(_speak(word));
        }
      });
    }
  }

  @override
  void dispose() {
    transform.dispose();
    unawaited(speaker.stop());
    super.dispose();
  }

  void _choose(Word word, {bool cards = false}) {
    ++_previewFocusRequest;
    _previewFocusWordId = null;
    final store = context.read<ProgressStore>();
    store.markSeen(word);
    // Start pronunciation before replaying art; Speaker cancels stale taps.
    if (store.autoSpeak) unawaited(_speak(word));
    if (page != word.page) {
      _pageTransforms[page] = Matrix4.copy(transform.value);
      transform.value = Matrix4.copy(
        _pageTransforms[word.page] ?? Matrix4.identity(),
      );
    }
    setState(() {
      selected = word;
      page = word.page;
      _pageSelections[page] = word;
      if (cards) tab = 2;
    });
  }

  /// If a private page has the exact mapped word, keep the learner in the
  /// picture explorer. Otherwise preserve the ordinary word-detail route.
  Future<void> _openVocabularyRow(Word word) async {
    final request = ++_previewFocusRequest;
    final images = context.read<GeneratedWordImages?>();
    if (context.read<Reviewed2DTransition?>() == null &&
        images?.hasPagePreviews == true) {
      final scenes = await images!.scenes;
      if (!mounted || request != _previewFocusRequest || tab != 1) return;
      final draft = scenes?.page(topic.id, word.page);
      if (draft?.geometry.regions.any((r) => r.senseId == word.id) == true) {
        ++_speechTicket;
        unawaited(speaker.stop());
        setState(() {
          selected = word;
          page = word.page;
          tab = 4;
          _previewFocusWordId = word.id;
        });
        return;
      }
    }
    if (mounted && request == _previewFocusRequest) {
      _choose(word, cards: true);
    }
  }

  Future<void> _speak(Word w, {bool slow = false}) async {
    final ticket = ++_speechTicket;
    context.read<ProgressStore>().markSeen(w);
    await speaker.say(w.speech, slow: slow);
    if (!mounted || ticket != _speechTicket) return;
    if (!speaker.available) {
      showSnack(
        context,
        'English voice unavailable. Check Android voice settings.',
      );
    }
  }

  void _switchPage(int value) {
    if (value == page) return;
    ++_previewFocusRequest;
    _previewFocusWordId = null;
    _pageTransforms[page] = Matrix4.copy(transform.value);
    transform.value = Matrix4.copy(
      _pageTransforms[value] ?? Matrix4.identity(),
    );
    setState(() {
      final previous = selected;
      if (previous != null && previous.page == page) {
        _pageSelections[page] = previous;
      }
      selected = _pageSelections[value];
      page = value;
    });
  }

  void _setTab(int value) {
    ++_previewFocusRequest;
    _previewFocusWordId = null;
    transform.value = Matrix4.identity();
    setState(() {
      tab = value;
      if (tab == 1) _draftReminders = null;
      if (tab == 2 && selected == null && topic.words.isNotEmpty) {
        selected = topic.words.first;
      }
    });
    if (tab == 2 && selected != null) {
      final store = context.read<ProgressStore>();
      store.markSeen(selected!);
      if (store.autoSpeak) unawaited(_speak(selected!));
    }
  }

  @override
  Widget build(BuildContext context) {
    final reviewed = context.watch<Reviewed2DTransition?>();
    final generated = context.watch<GeneratedWordImages?>();
    final coverage = reviewed == null && generated?.glossary != null
        ? StudyCoverage(context.watch<ProgressStore>().studyHistory(), topic.words)
        : null;
    final p = context.watch<ProgressStore>(),
        stats = p.topicStats(topic),
        count = topic.words.where((w) => reviewed?.wordImage(w.id) != null || generated?.contains(w.id)==true).length;
    final b = Theme.of(context).brightness,
        ink = PxTokens.ink(b),
        surface = PxTokens.surface(b);
    return Scaffold(
      backgroundColor: surface,
      appBar: AppBar(
        title: Text(topic.title),
        backgroundColor: PxTokens.indigo,
        foregroundColor: Colors.white,
        titleTextStyle: PxText.titleM.copyWith(color: Colors.white),
        surfaceTintColor: Colors.transparent,
        actions: [
          if (topic.words.isNotEmpty && hasSupplementaryGallery(topic))
            IconButton(
              tooltip: uiText(context,'Supplementary reference gallery'),
              icon: const Icon(Icons.collections_bookmark_outlined),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ReferenceGalleryScreen(topic: topic))),
            ),
          if (topic.pages.length > 1)
            PopupMenuButton<int>(
              tooltip: uiText(context,'Vocabulary page'),
              onSelected: _switchPage,
              itemBuilder: (_) => [
                for (var i = 0; i < topic.pages.length; i++)
                  PopupMenuItem(
                    value: i,
                    child: Text(uiArgs(context,'Vocabulary page {a}',[i+1])),
                  ),
              ],
              child: SizedBox(
                width: 56,
                height: 48,
                child: Center(child: Text('${page + 1}/${topic.pages.length}')),
              ),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            ColoredBox(
              color: PxTokens.indigo,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      PxTokens.s20,
                      PxTokens.s8,
                      PxTokens.s20,
                      PxTokens.s16,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          coverage?.label(context) ?? uiArgs(context,'{a}/{b} explored · {c} illustrated',[stats.seen,stats.total,count]),
                          style: PxText.bodyM.copyWith(color: Colors.white),
                        ),
                        const SizedBox(height: 10),
                        PxProgressBar(
                          value: coverage?.fraction ?? p.topicFraction(topic),
                          color: PxTokens.mint,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: 22,
                    decoration: BoxDecoration(
                      color: surface,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(PxTokens.lg),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: PxTokens.s16),
              child: Row(
                children: [
                  for (final entry in [
                    if (reviewed == null && generated?.hasPagePreviews == true)
                      (4, 'Page preview', Icons.panorama_outlined),
                    (0, reviewed == null && generated != null ? 'Pictures' : 'Scene', Icons.image_outlined),
                    (1, 'Words', Icons.list_rounded),
                    (2, 'Cards', Icons.style_outlined),
                    (3, 'Practice', Icons.play_arrow_rounded),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: PxTokens.s8),
                      child: Semantics(
                        selected: tab == entry.$1,
                        button: true,
                        child: TextButton.icon(
                          onPressed: () => _setTab(entry.$1),
                          icon: Icon(entry.$3),
                          label: UiText(entry.$2),
                          style: TextButton.styleFrom(
                            foregroundColor: tab == entry.$1
                                ? Colors.white
                                : ink,
                            backgroundColor: tab == entry.$1
                                ? PxTokens.indigo
                                : Colors.transparent,
                            minimumSize: const Size(48, 48),
                            shape: const StadiumBorder(),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const Divider(height: 12),
            Expanded(
              child: switch (tab) {
                4 when reviewed == null && generated?.hasPagePreviews == true =>
                  ListView(
                    key: ValueKey('preview-page:$page'),
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    children: [
                      PreviewExplorer(images: generated!, topic: topic, page: page,
                        focusWordId: _previewFocusWordId,
                        onOpenWord: (word) => _choose(word, cards: true)),
                    ],
                  ),
                4 || 0 => _sceneContent(),
                1 => _wordList(),
                2 => _cards(),
                _ => ListView(
                  padding: const EdgeInsets.fromLTRB(
                    PxTokens.s20,
                    PxTokens.s12,
                    PxTokens.s20,
                    PxTokens.s24,
                  ),
                  children: [
                    UiText(
                      'Practice your vocabulary',
                      style: PxText.titleL.copyWith(color: ink),
                    ),
                    const SizedBox(height: PxTokens.s12),
                    _activities(),
                  ],
                ),
              },
            ),
            if (topic.words.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  PxTokens.s16,
                  6,
                  PxTokens.s16,
                  10,
                ),
                child: PxButton(
                  label: 'Practice this topic',
                  icon: Icons.play_arrow_rounded,
                  onTap: () => unawaited(
                    launchPractice(context, PracticeKind.mixed, topic: topic),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _sceneContent() {
    final reviewed=context.watch<Reviewed2DTransition?>();
    if(reviewed!=null) {return _reviewedSceneContent(reviewed);}
    final generated = context.watch<GeneratedWordImages?>();
    final words = topic.wordsOnPage(page);
    if (generated != null && words.any((w) => generated.contains(w.id))) {
      return _generatedPictureGallery(words, generated);
    }
    return ListView(
      key: const ValueKey('topic:audio-text-fallback'),
      padding: const EdgeInsets.all(PxTokens.s16),
      children: [
        const UiText('Reviewed scene unavailable. Vocabulary and audio remain available.'),
        const SizedBox(height: PxTokens.s12),
        for (final word in topic.wordsOnPage(page))
          VocabularyRow(word: word, topic: topic, onOpen: () => _choose(word, cards: true)),
        _activities(),
      ],
    );
  }

  // Original individual vocabulary illustrations, not a shared scene.
  // Do not use book hotspot coordinates or enable scene-based grading here.
  Widget _generatedPictureGallery(List<Word> words, GeneratedWordImages catalog) {
    final theme = Theme.of(context);
    final store = context.watch<ProgressStore>();
    final scale = MediaQuery.textScalerOf(context).scale(15) / 15;
    final tileHeight = 152.0 + 40.0 * scale;
    return CustomScrollView(
      key: ValueKey('topic:generated-pictures:$page'),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                UiText('Picture gallery', style: theme.textTheme.titleLarge),
                const SizedBox(height: 4),
                const UiText('Development previews. Tap a picture to explore its word.'),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverGrid.builder(
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: scale > 1.4 ? 260 : 200,
              mainAxisExtent: tileHeight,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
            ),
            itemCount: words.length,
            itemBuilder: (context, index) {
              final word = words[index];
              final available = catalog.contains(word.id);
              final seen = (store.progressOf(word.id)?.seen ?? 0) > 0;
              return Semantics(
                button: true,
                label: word.display,
                child: Material(
                  color: theme.colorScheme.surfaceContainerLow,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: theme.colorScheme.outlineVariant),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    key: ValueKey('generated-picture:${word.id}'),
                    onTap: () => _choose(word, cards: true),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        children: [
                          Expanded(
                            child: available
                              ? GeneratedWordImage(catalog: catalog, word: word, cacheWidth: 320)
                              : const Icon(Icons.volume_up_outlined, size: 38),
                          ),
                          const SizedBox(height: 6),
                          Text(word.display,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium,
                          ),
                          if (seen) const Icon(Icons.check_circle_outline, size: 18),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverToBoxAdapter(child: _activities()),
        ),
      ],
    );
  }

  Widget _reviewedSceneContent(Reviewed2DTransition reviewed) {
    final pages=<PilotScene>[];
    for(var i=0;i<topic.pages.length;i++) {
      final scene=reviewed.pageScene(topic.id,i);
      if(scene==null) {
        return const Center(child:UiText('Reviewed scene unavailable. Use Words or Practice.'));
      }
      pages.add(scene);
    }
    final currentWords=topic.wordsOnPage(page);
    final word=selected?.page==page?selected:null;
    return ListView(
      padding:const EdgeInsets.fromLTRB(PxTokens.s16,PxTokens.s4,PxTokens.s16,PxTokens.s24),
      children:[
        PilotSceneExplorer(catalog:reviewed.catalog,pages:pages,
          selectedPage:page,onPageChanged:_switchPage,requireDecoded:true,
          focusOnSelect:true,
          onRegionSelected:(region) {
            final mapping=reviewed.bindings.pages['${topic.id}:$page'];
            if(mapping==null) {return;}
            for(final w in currentWords) {
              if(mapping.wordSenses[w.id]==region.senseId) {
                _choose(w);
                return;
              }
            }
          }),
        if(word!=null) ...[
          const SizedBox(height:PxTokens.s12),
          _wordCard(word),
          FilledButton.tonalIcon(onPressed:()=>_choose(word,cards:true),
            icon:const Icon(Icons.touch_app_outlined),label:const UiText('Explore this object')),
        ],
        if(currentWords.isNotEmpty) ...[
          const SectionTitle('All illustrated vocabulary'),
          for(final w in currentWords)
            VocabularyRow(word:w,topic:topic,onOpen:()=>_choose(w,cards:true)),
          const SectionTitle('More activities'),
          _activities(),
        ],
      ],
    );
  }

  Widget _wordCard(Word w) => WordCard(
    word: w,
    onSpeak: () => unawaited(_speak(w)),
    onSlow: () => unawaited(_speak(w, slow: true)),
  );
  Widget _cards() {
    if (topic.words.isEmpty) {
      return const Center(
        child: EmptyState(
          emoji: '📖',
          title: 'Reference topic',
          message: 'No extracted vocabulary is available for this topic.',
        ),
      );
    }
    final reviewed=context.watch<Reviewed2DTransition?>();
    final w = selected ?? topic.words.first,
        index = topic.words.indexWhere((e) => e.id == w.id);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        PxTokens.s16,
        PxTokens.s4,
        PxTokens.s16,
        PxTokens.s24,
      ),
      children: [
        Row(
          children: [
            IconButton(
              tooltip: uiText(context,'Previous word'),
              onPressed: index > 0
                  ? () => _choose(topic.words[index - 1])
                  : null,
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Expanded(
              child: Text(
                uiArgs(context,'Word {a} of {b}',[index+1,topic.words.length]),
                textAlign: TextAlign.center,
              ),
            ),
            IconButton(
              tooltip: uiText(context,'Next word'),
              onPressed: index + 1 < topic.words.length
                  ? () => _choose(topic.words[index + 1])
                  : null,
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        if (reviewed!=null || context.watch<GeneratedWordImages?>()?.contains(w.id)==true) ...[
          PictureCrop(topic:topic,word:w,aspect:1.4),
          const SizedBox(height:10),
        ] else
          const Padding(
            padding: EdgeInsets.all(PxTokens.s8),
            child: UiText('Reviewed picture unavailable.'),
          ),
        _wordCard(w),
        if (reviewed?.bindings.pages['${topic.id}:${w.page}']?.wordSenses.containsKey(w.id) == true)
          Padding(
            padding: const EdgeInsets.only(top: PxTokens.s8),
            child: OutlinedButton.icon(
              onPressed: () => _setTab(0),
              icon: const Icon(Icons.open_in_full_rounded),
              label: const UiText('Find in scene'),
            ),
          ),
      ],
    );
  }

  Widget _wordList() {
    if (topic.words.isEmpty) {
      return const Center(
        child: EmptyState(
          emoji: '📘',
          title: 'Reference topic',
          message: 'No extracted words are available.',
        ),
      );
    }
    final images = context.watch<GeneratedWordImages?>();
    final privateStudy = context.watch<Reviewed2DTransition?>() == null && images?.glossary != null;
    if (!privateStudy) return _vocabularyList();
    final direction = draftCourseDirection(context.watch<ProgressStore>().studyCourse);
    if (_draftReminders == null || _reminderDirection != direction) {
      _reminderDirection = direction;
      _draftReminders = StudyReviewOverview.load(words:topic.words,
        glossary:images!.glossary!,direction:direction);
    }
    final l = AppLocalizations.of(context);
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Padding(padding:const EdgeInsets.symmetric(horizontal:16,vertical:8),
        child:Text('${direction.title(l)} · ${l.draftCourseStats}')),
      Expanded(child:FutureBuilder<StudyReviewOverview>(
        future:_draftReminders,builder:(context,snapshot)=>_vocabularyList(
          draft:true,reminders:snapshot.connectionState==ConnectionState.done?snapshot.data:null))),
    ]);
  }

  Widget _vocabularyList({bool draft=false,StudyReviewOverview? reminders}) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(
        PxTokens.s16,
        0,
        PxTokens.s16,
        PxTokens.s20,
      ),
      itemCount: topic.words.length + 1,
      itemBuilder: (context, i) {
        if (i == topic.words.length) {
          return Padding(
            padding: const EdgeInsets.only(top: PxTokens.s12),
            child: _activities(),
          );
        }
        final w = topic.words[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: PxTokens.s8),
          child: VocabularyRow(
            word: w,
            topic: topic,
            draftReminders:draft,
            reminderCount:reminders?.countFor(w.id),
            onOpen: () => unawaited(_openVocabularyRow(w)),
          ),
        );
      },
    );
  }

  Widget _activities() => TopicPracticePanel(topic: topic);
}

/// The same topic-scoped practice menu is used by native and fallback routes.
/// Keep graded visual launch guards separate from discovery artwork.
class TopicPracticePanel extends StatelessWidget {
  final Topic topic;
  const TopicPracticePanel({super.key, required this.topic});
  @override
  Widget build(BuildContext context) {
    final approved = context.read<PictureApprovals?>()?.ids ?? const <String>{};
    final reviewed = context.watch<Reviewed2DTransition?>();
    final visual = topic.words.any((w) => reviewed?.wordImage(w.id, gradedCapability: 'recognition') != null);
    final sceneReady = reviewed != null && topic.words.any((w) => reviewed.sceneEligible(w.id, topic.id, w.page));
    final memoryReady = memoryDeck(
      topic.words,
      approved,

      reviewed2D:reviewed,
    ).isNotEmpty;
    final preview = reviewed == null && context.watch<GeneratedWordImages?>()?.glossary != null;
    bool enabled(PracticeKind k) =>
        topic.words.isNotEmpty &&
        switch (k) {
          PracticeKind.scene => sceneReady || preview,
          PracticeKind.memory => memoryReady || preview,
          PracticeKind.picture ||
          PracticeKind.find ||
          PracticeKind.lightning => visual || preview,
          PracticeKind.tiles ||
          PracticeKind.typing => preview || topic.words.any((w) => w.spellable),
          _ => true,
        };
    final b = Theme.of(context).brightness;
    final primary =
        <({String label, IconData icon, PracticeKind? kind, String hint})>[
          (
            label: 'Learn',
            icon: Icons.school_rounded,
            kind: null,
            hint: 'Study words first',
          ),
          (
            label: 'Quiz',
            icon: Icons.quiz_rounded,
            kind: PracticeKind.mixed,
            hint: 'Mixed questions',
          ),
          (
            label: 'Spell',
            icon: Icons.abc_rounded,
            kind: PracticeKind.tiles,
            hint: 'Build the word',
          ),
          (
            label: 'Scene hunt',
            icon: Icons.travel_explore_rounded,
            kind: PracticeKind.scene,
            hint: 'Find the object',
          ),
          (
            label: 'Memory',
            icon: Icons.extension_rounded,
            kind: PracticeKind.memory,
            hint: 'Match six pairs',
          ),
          (
            label: 'Speak',
            icon: Icons.mic_none_rounded,
            kind: PracticeKind.speak,
            hint: 'Say it aloud',
          ),
        ];
    void learn() => openGuidedLesson(context, topic);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const PipMascot(mood: PipMood.happy, size: 40, animate: false),
            const SizedBox(width: PxTokens.s8),
            Expanded(
              child: UiText(
                'Choose how to practise this topic',
                style: PxText.titleM.copyWith(color: PxTokens.ink(b)),
              ),
            ),
          ],
        ),
        const SizedBox(height: PxTokens.s12),
        LayoutBuilder(
          builder: (context, c) {
            final one =
                c.maxWidth < 300 ||
                MediaQuery.textScalerOf(context).scale(15) > 23;
            final width = one ? c.maxWidth : (c.maxWidth - PxTokens.s12) / 2;
            return Wrap(
              spacing: PxTokens.s12,
              runSpacing: PxTokens.s12,
              children: [
                for (final mode in primary)
                  SizedBox(
                    width: width,
                    child: ListTile(
                      key: ValueKey('topic:practice:${mode.label}'),
                      contentPadding: const EdgeInsets.all(PxTokens.s8),
                      tileColor: PxTokens.tonal(b),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(PxTokens.md),
                      ),
                      leading: Icon(mode.icon),
                      title: UiText(mode.label, style: PxText.titleM),
                      subtitle: UiText(
                        mode.kind != null && !enabled(mode.kind!)
                            ? 'Not available yet'
                            : mode.hint,
                        style: PxText.label,
                      ),
                      enabled: mode.kind == null
                          ? topic.words.isNotEmpty
                          : enabled(mode.kind!),
                      onTap: mode.kind == null
                          ? (topic.words.isEmpty ? null : learn)
                          : enabled(mode.kind!)
                          ? () => unawaited(
                              launchPractice(context, mode.kind!, topic: topic),
                            )
                          : null,
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: PxTokens.s16),
        const UiText('More activities', style: PxText.titleM),
        Wrap(
          spacing: PxTokens.s8,
          runSpacing: PxTokens.s8,
          children: [
            for (final k in PracticeKind.values.where(
              (k) =>
                  k != PracticeKind.review &&
                  k != PracticeKind.daily &&
                  !primary.any((m) => m.kind == k),
            ))
              ActionChip(
                avatar: Icon(k.icon, size: 20),
                label: UiText(k.title),
                onPressed: enabled(k)
                    ? () => unawaited(launchPractice(context, k, topic: topic))
                    : null,
              ),
          ],
        ),
        if (preview)
          const UiText('Unreviewed artwork. No scores.', style: PxText.label)
        else if (!visual || !sceneReady || !memoryReady)
          const UiText(
            'Some visual games need reviewed 2D artwork or six distinct approved pictures.',
            style: PxText.label,
          ),
      ],
    );
  }
}

class VocabularyRow extends StatelessWidget {
  final Word word;
  final Topic topic;
  final VoidCallback onOpen;
  final bool showTopic, draftReminders;
  final int? reminderCount;
  const VocabularyRow({
    super.key,
    required this.word,
    required this.topic,
    required this.onOpen,
    this.showTopic = false,
    this.draftReminders = false,
    this.reminderCount,
  });
  @override
  Widget build(BuildContext context) {
    final p = context.watch<ProgressStore>(), b = Theme.of(context).brightness;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(PxTokens.md),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              WordThumb(topic: topic, word: word, size: 56),
              const SizedBox(width: PxTokens.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      word.display,
                      style: PxText.titleM.copyWith(color: PxTokens.ink(b)),
                    ),
                    if (showTopic)
                      Text(
                        topic.title,
                        style: PxText.label.copyWith(
                          color: PxTokens.secondary(b),
                        ),
                      ),
                    Text(
                      '${word.kind} · ${context.watch<Reviewed2DTransition?>()?.wordImage(word.id) != null ? '2D picture' : context.watch<GeneratedWordImages?>()?.contains(word.id)==true ? 'Generated 2D preview' : 'Audio and text'}',
                      style: PxText.label.copyWith(
                        color: PxTokens.secondary(b),
                      ),
                    ),
                    const SizedBox(height: 5),
                    if (draftReminders) ...[
                      if (reminderCount != null)
                        Text(AppLocalizations.of(context).draftReminderWordCount(
                          reminderCount!,4),style:PxText.label.copyWith(color:PxTokens.secondary(b))),
                    ] else MasteryPips(box: p.boxOf(word.id)),
                  ],
                ),
              ),
              IconButton(
                tooltip: uiText(context,p.isStarred(word.id)
                    ? 'Remove saved word'
                    : 'Save word'),
                icon: Icon(
                  p.isStarred(word.id)
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,
                ),
                onPressed: () => p.toggleStar(word),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
