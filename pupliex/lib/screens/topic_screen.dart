import 'dart:async';

import 'package:flutter/material.dart';

import '../worlds/kitchen_screen.dart';
import '../worlds/mesh_object.dart';
import '../worlds/housing_place_meshes.dart';
import '../worlds/room_extra_meshes.dart';
import '../worlds/garden_meshes.dart';
import '../worlds/classroom_learning_meshes.dart';
import '../worlds/time_calendar_meshes.dart';
import '../worlds/everyday_records_meshes.dart';
import '../worlds/everyday_contrast_meshes.dart';
import '../worlds/hair_tool_meshes.dart';
import '../worlds/age_description_meshes.dart';
import '../worlds/family_meshes.dart';
import '../worlds/feeling_meshes.dart';
import '../worlds/routine_meshes.dart';
import '../worlds/anatomy_meshes.dart';
import '../worlds/city_meshes.dart';
import '../worlds/clothing_meshes.dart';
import '../worlds/meal_meshes.dart';
import '../illustrations/vector_art.dart';

import 'package:provider/provider.dart';

import '../core/audio.dart';
import '../core/models.dart';
import '../core/progress_store.dart';
import '../core/quiz.dart';
import '../core/repository.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import '../widgets/picture_crop.dart';
import '../v3/transition/reviewed_bindings.dart';
import '../v3/pilot/pilot_catalog.dart';
import '../v3/pilot/pilot_widgets.dart';

import '../theme/tokens.dart';
import '../theme/px_text.dart';
import '../widgets/px_progress.dart';
import '../widgets/cover_art.dart';
import 'word_card.dart';
import 'guided_lesson_screen.dart';
import '../widgets/pip_mascot.dart';
import 'reference_gallery_screen.dart';
import 'session_screen.dart';
import 'flashcards_screen.dart';
import 'memory_match_screen.dart';
import 'speak_screen.dart';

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
  }) async => PictureApprovals._(
    repo.allWords
        .where(
          (w) =>
              vectorQuizEligible(w) &&
              hasMeshObject(w) &&
              !isClassroomStudyOnly(w.id) &&
              !hasTimeCalendarModel(w.id) &&
              !hasRecordModel(w.id) &&
              !contrastMeshIds.contains(w.id) &&
              !hairStudyMeshIds.contains(w.id) &&
              !ageDescriptionMeshIds.contains(w.id) &&
              !familyMeshIds.contains(w.id) &&
              !feelingMeshIds.contains(w.id) &&
              !routineMeshIds.contains(w.id) &&
              !lifeMeshIds.contains(w.id) &&
              !graduationMeshIds.contains(w.id) &&
              !housingPlaceIds.contains(w.id) &&
              !findingHomeIds.contains(w.id) &&
              !apartmentMeshIds.contains(w.id) &&
              !gardenActionIds.contains(w.id) &&
              !roomExtraIds.contains(w.id) &&
              !houseworkIds.contains(w.id) &&
              !repairMeshIds.contains(w.id) &&
              !mealIds.contains(w.id) &&
              !restaurantIds.contains(w.id) &&
              !marketMeshIds.contains(w.id) &&
              !foodStudyIds.contains(w.id) &&
              !clothingIds.contains(w.id) &&
              !laundryIds.contains(w.id) &&
              !anatomyIds.contains(w.id) &&
              !hygieneIds.contains(w.id) &&
              !symptomIds.contains(w.id) &&
              !conditionIds.contains(w.id) &&
              !healthcareIds.contains(w.id) &&
              !clinicalIds.contains(w.id) &&
              !hospitalIds.contains(w.id) &&
              !cityIds.contains(w.id) &&
              !civicIds.contains(w.id) &&
              !transportIds.contains(w.id) &&
              !practicalIds.contains(w.id) &&
              !workplaceIds.contains(w.id) &&
              !toolSupplyIds.contains(w.id) &&
              !academicIds.contains(w.id) &&
              !botanicalIds.contains(w.id) &&
              !travelStudyIds.contains(w.id) &&
              !landscapeWorkIds.contains(w.id) &&
              !fieldWorkIds.contains(w.id) &&
              !recreationIds.contains(w.id) &&
              !craftMediaIds.contains(w.id) &&
              !learningCelebrationIds.contains(w.id) &&
              !animalStudyIds.contains(w.id) &&
              !occupationIds.contains(w.id) &&
              !communityStudyIds.contains(w.id) &&
              !sportsVenueIds.contains(w.id) &&
              !celebrationMediaIds.contains(w.id) &&
              !reconciledSourceIds.contains(w.id),
        )
        .map((w) => w.id)
        .toSet(),
  );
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
}) async {
  final nav = Navigator.of(context);
  if (!_launching.add(nav)) return;
  try {
    final repo = context.read<Repository>(),
        store = context.read<ProgressStore>(),
        speaker = context.read<Speaker>();
    final approvals = context.read<PictureApprovals>();
    final reviewed = context.read<Reviewed2DTransition?>();
    if (!speaker.available) await speaker.init();
    await speaker.stop();
    if (!context.mounted) return;
    final engine = SessionBuilder(
      repo,
      store,
      approvedPictures: approvals.ids,
      audioAvailable: speaker.available,
      nativeArt: true,
      meshArt: reviewed==null,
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
          memoryDeck(pool, approvals.ids, meshOnly: true, reviewed2D:reviewed).isEmpty) {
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
          meshOnly: true,
        ),
        PracticeKind.memory => MemoryMatchScreen(
          words: pool,
          approved: approvals.ids,
          meshOnly: true,
        ),
        _ => SpeakScreen(words: pool),
      };
      await nav.push(MaterialPageRoute<void>(builder: (_) => screen));
      return;
    }
    final initial = kind.questions(engine, pool);
    if (initial.isEmpty) {
      showSnack(
        context,
        kind == PracticeKind.review
            ? 'No words are due for review right now.'
            : kind.needsPictures
            ? (reviewed!=null?'No eligible reviewed 2D pictures for this activity yet.':'No eligible 3D models for this activity yet.')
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
  if (context.read<Reviewed2DTransition?>() == null && supports3DTopic(topic) && !hasSupplementaryGallery(topic)) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MeshWorldScreen(
          topic: topic,
          initialWord: word,
          revealOnSelect: true,
        ),
      ),
    );
    return;
  }
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) =>
          TopicScreen(topic: topic, initialWord: word, meshOnly: true),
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
  final bool meshOnly;
  const TopicScreen({
    super.key,
    required this.topic,
    this.initialWord,
    this.meshOnly = false,
  });
  @override
  State<TopicScreen> createState() => _TopicScreenState();
}

class _TopicScreenState extends State<TopicScreen> {
  final transform = TransformationController();
  late final Speaker speaker;
  int tab = 0, page = 0;
  final _pageTransforms = <int, Matrix4>{};
  final _reviewedSelections = <int, Word>{};
  Word? selected;
  int motion = 0, _speechTicket = 0;
  Topic get topic => widget.topic;
  @override
  void initState() {
    super.initState();
    speaker = context.read<Speaker>();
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
      if (context.read<Reviewed2DTransition?>() != null) {
        _reviewedSelections[page] = word;
      }
      motion++;
      if (cards) tab = 2;
    });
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
    _pageTransforms[page] = Matrix4.copy(transform.value);
    transform.value = Matrix4.copy(
      _pageTransforms[value] ?? Matrix4.identity(),
    );
    setState(() {
      if (context.read<Reviewed2DTransition?>() != null) {
        final previous = selected;
        if (previous != null && previous.page == page) {
          _reviewedSelections[page] = previous;
        }
        selected = _reviewedSelections[value];
      }
      page = value;
    });
  }

  void _setTab(int value) {
    transform.value = Matrix4.identity();
    setState(() {
      tab = value;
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
    final p = context.watch<ProgressStore>(),
        stats = p.topicStats(topic),
        count = reviewed!=null ? topic.words.where((w)=>reviewed.wordImage(w.id)!=null).length : widget.meshOnly
            ? topic.words.where(hasMeshObject).length
            : vectorWords(topic).length;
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
              tooltip: 'Supplementary reference gallery',
              icon: const Icon(Icons.collections_bookmark_outlined),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ReferenceGalleryScreen(topic: topic))),
            ),
          if (topic.pages.length > 1)
            PopupMenuButton<int>(
              tooltip: 'Vocabulary page',
              onSelected: _switchPage,
              itemBuilder: (_) => [
                for (var i = 0; i < topic.pages.length; i++)
                  PopupMenuItem(
                    value: i,
                    child: Text('Vocabulary page ${i + 1}'),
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
                          '${stats.seen}/${stats.total} explored · $count illustrated',
                          style: PxText.bodyM.copyWith(color: Colors.white),
                        ),
                        const SizedBox(height: 10),
                        PxProgressBar(
                          value: p.topicFraction(topic),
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
                    (0, 'Scene', Icons.image_outlined),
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
                          label: Text(entry.$2),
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
                0 => _sceneContent(),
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
                    Text(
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
    final available =
            (widget.meshOnly
                    ? topic.words.where(hasMeshObject)
                    : vectorWords(topic))
                .where((w) => w.page == page)
                .toList(),
        room = !widget.meshOnly && available.any(vectorSceneContains);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        PxTokens.s16,
        PxTokens.s4,
        PxTokens.s16,
        PxTokens.s24,
      ),
      children: [
        if (topic.words.isEmpty) ...[
          AspectRatio(
            aspectRatio: 16 / 9,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(PxTokens.lg),
              child: TopicCover(topic: topic),
            ),
          ),
          const SizedBox(height: PxTokens.s12),
          const Text('Reference preview', style: PxText.titleM),
          const Text(
            'No extracted vocabulary or authorized source pages are available for this topic. The image above is a contextual preview, not the original dictionary page.',
          ),
        ] else if (available.isEmpty)
          const EmptyState(
            emoji: '🎨',
            title: 'New illustration not available yet',
            message: 'This topic remains available for vocabulary, listening and spelling. No scanned picture is used.',
          )
        else ...[
          Text(
            room ? 'Look around' : 'Illustrated vocabulary',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: PxTokens.s4),
          Text(
            room
                ? 'Tap an object to discover its name.'
                : 'Choose an illustration to study it.',
            style: TextStyle(color: context.subtle),
          ),
          if (room) ...[
            const SizedBox(height: 10),
            AspectRatio(
              aspectRatio: 1.6,
              child: InteractiveViewer(
                transformationController: transform,
                minScale: 1,
                maxScale: 4,
                child: VectorRoom(
                  topic: topic,
                  selectedId: selected?.id,
                  onSelect: (w) => _choose(w),
                ),
              ),
            ),
            Row(
              children: [
                const Expanded(child: Text('Pinch to zoom. Tap an object.')),
                TextButton.icon(
                  onPressed: () => transform.value = Matrix4.identity(),
                  icon: const Icon(Icons.zoom_out_map),
                  label: const Text('Reset'),
                ),
              ],
            ),
            if (selected != null) ...[
              _wordCard(selected!),
              Padding(
                padding: const EdgeInsets.only(top: PxTokens.s8),
                child: FilledButton.tonalIcon(
                  onPressed: () => _choose(selected!, cards: true),
                  icon: const Icon(Icons.touch_app_outlined),
                  label: const Text('Explore this object'),
                ),
              ),
            ],
            const SectionTitle('All illustrated vocabulary'),
          ] else
            const SizedBox(height: PxTokens.s12),
          LayoutBuilder(
            builder: (context, c) {
              final cols = c.maxWidth >= 520 ? 3 : 2,
                  width = (c.maxWidth - 10 * (cols - 1)) / cols;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final w in available)
                    SizedBox(
                      width: width,
                      child: PxCard(
                        padding: const EdgeInsets.all(10),
                        radius: 16,
                        onTap: () => _choose(w, cards: true),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AspectRatio(
                              aspectRatio: 1.35,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  PxTokens.sm,
                                ),
                                child: ColoredBox(
                                  color: const Color(0xfff4f1e9),
                                  child: hasMeshObject(w)
                                      ? MeshObjectPreview(word: w)
                                      : VectorWordArt(word: w),
                                ),
                              ),
                            ),
                            const SizedBox(height: PxTokens.s4),
                            if (!hasMeshObject(w))
                              Text(
                                w.display,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              )
                            else
                              const Icon(Icons.volume_up_outlined, size: 18),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
        if (available.length < topic.words.length) ...[
          const SectionTitle('Words without new artwork'),
          Text(
            '${topic.words.length - available.length} entries can be learned by reading and listening.',
          ),
          const SizedBox(height: PxTokens.s8),
          PxButton(
            label: 'Browse all words',
            outlined: true,
            onTap: () => _setTab(1),
          ),
        ],
        if (topic.words.isNotEmpty) ...[
          const SectionTitle('More activities'),
          _activities(),
        ],
      ],
    );
  }

  Widget _reviewedSceneContent(Reviewed2DTransition reviewed) {
    final pages=<PilotScene>[];
    for(var i=0;i<topic.pages.length;i++) {
      final scene=reviewed.pageScene(topic.id,i);
      if(scene==null) {
        return const Center(child:Text('Reviewed scene unavailable. Use Words or Practice.'));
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
            icon:const Icon(Icons.touch_app_outlined),label:const Text('Explore this object')),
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
              tooltip: 'Previous word',
              onPressed: index > 0
                  ? () => _choose(topic.words[index - 1])
                  : null,
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Expanded(
              child: Text(
                'Word ${index + 1} of ${topic.words.length}',
                textAlign: TextAlign.center,
              ),
            ),
            IconButton(
              tooltip: 'Next word',
              onPressed: index + 1 < topic.words.length
                  ? () => _choose(topic.words[index + 1])
                  : null,
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        if (reviewed!=null) ...[
          PictureCrop(topic:topic,word:w,aspect:1.4),
          const SizedBox(height:10),
        ] else if (widget.meshOnly ? hasMeshObject(w) : hasVectorArt(w)) ...[
          PxCard(
            padding: const EdgeInsets.all(PxTokens.s12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (hasMeshObject(w)) ...[
                  AspectRatio(
                    aspectRatio: 1.4,
                    child: MeshObjectPreview(word: w),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => unawaited(inspectMeshObject(context, w)),
                    icon: const Icon(Icons.threed_rotation_rounded),
                    label: const Text('Inspect 3D object'),
                  ),
                ] else if (hasMarketArt(w))
                  MarketLab(key: ValueKey(w.id), word: w)
                else if (hasDeliPackArt(w))
                  DeliPackLab(key: ValueKey(w.id), word: w)
                else if (hasKitchenToolsArt(w))
                  KitchenToolsLab(key: ValueKey(w.id), word: w)
                else if (hasProduceArt(w))
                  ProduceLab(key: ValueKey(w.id), word: w)
                else if (hasMaintenanceArt(w))
                  MaintenanceLab(key: ValueKey(w.id), word: w)
                else if (hasFamilyArt(w))
                  FamilyLab(key: ValueKey(w.id), word: w)
                else if (hasBedBathArt(w))
                  BedBathLab(key: ValueKey(w.id), word: w)
                else if (hasHousingArt(w))
                  HousingLab(key: ValueKey(w.id), word: w)
                else if (hasConceptArt(w))
                  ConceptLab(key: ValueKey(w.id), word: w)
                else ...[
                  AspectRatio(
                    aspectRatio: 1.4,
                    child: VectorWordArt(
                      key: ValueKey((w.id, motion)),
                      word: w,
                      animate: true,
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      setState(() => motion++);
                    },
                    icon: const Icon(Icons.replay_rounded),
                    label: const Text('Replay animation'),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
        ] else
          const Padding(
            padding: EdgeInsets.all(PxTokens.s8),
            child: Text('Original drawing is not yet available for this word.'),
          ),
        _wordCard(w),
        if (reviewed!=null ? reviewed.bindings.pages['${topic.id}:${w.page}']?.wordSenses.containsKey(w.id)==true : !widget.meshOnly && vectorSceneContains(w))
          Padding(
            padding: const EdgeInsets.only(top: PxTokens.s8),
            child: OutlinedButton.icon(
              onPressed: () => _setTab(0),
              icon: const Icon(Icons.open_in_full_rounded),
              label: const Text('Find in scene'),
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
            onOpen: () => _choose(w, cards: true),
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
    final store = context.watch<ProgressStore>();
    final approved = context.read<PictureApprovals?>()?.ids ?? const <String>{};
    final reviewed = context.watch<Reviewed2DTransition?>();
    final visual = topic.words.any((w)=>reviewed!=null ? reviewed.wordImage(w.id,gradedCapability:'recognition')!=null : approved.contains(w.id)&&hasMeshObject(w));
    final scene = reviewed==null ? meshForTopic(topic.id) : null;
    final sceneReady = reviewed!=null ? topic.words.any((w)=>reviewed.sceneEligible(w.id,topic.id,w.page)) : scene != null && topic.words.any((w)=>approved.contains(w.id)&&scene.visiblePoint(w.id)!=null);
    final memoryReady = memoryDeck(
      topic.words,
      approved,
      meshOnly: true,
      reviewed2D:reviewed,
    ).isNotEmpty;
    bool enabled(PracticeKind k) =>
        topic.words.isNotEmpty &&
        switch (k) {
          PracticeKind.scene => sceneReady,
          PracticeKind.memory => memoryReady,
          PracticeKind.picture ||
          PracticeKind.find ||
          PracticeKind.lightning => visual,
          PracticeKind.tiles ||
          PracticeKind.typing => topic.words.any((w) => w.spellable),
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
    void learn() {
      final words = planGuidedWords(topic, store);
      if (words.isEmpty) return;
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => GuidedLessonScreen(topic: topic, words: words),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const PipMascot(mood: PipMood.happy, size: 40, animate: false),
            const SizedBox(width: PxTokens.s8),
            Expanded(
              child: Text(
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
                      title: Text(mode.label, style: PxText.titleM),
                      subtitle: Text(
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
        const Text('More activities', style: PxText.titleM),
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
                label: Text(k.title),
                onPressed: enabled(k)
                    ? () => unawaited(launchPractice(context, k, topic: topic))
                    : null,
              ),
          ],
        ),
        if (!visual || !sceneReady || !memoryReady)
          const Text(
            'Some visual games need reviewed 3D artwork or six distinct approved models.',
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
  final bool showTopic;
  const VocabularyRow({
    super.key,
    required this.word,
    required this.topic,
    required this.onOpen,
    this.showTopic = false,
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
                      '${word.kind} · ${context.watch<Reviewed2DTransition?>() != null ? (context.read<Reviewed2DTransition?>()!.wordImage(word.id)!=null?'2D picture':'Audio and text') : hasMeshObject(word) ? '3D model' : 'Audio and text'}',
                      style: PxText.label.copyWith(
                        color: PxTokens.secondary(b),
                      ),
                    ),
                    const SizedBox(height: 5),
                    MasteryPips(box: p.boxOf(word.id)),
                  ],
                ),
              ),
              IconButton(
                tooltip: p.isStarred(word.id)
                    ? 'Remove saved word'
                    : 'Save word',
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
