# Phase C — library and topic explorer acceptance

Source: Pupilex UI/UX specification §7.4–7.5, F-20–23, F-30–36. Base main ebc1a74 (owner-directed Phase B merge with two unresolved Home visual baselines). Owner explicitly requested Phase C development; no Phase D or APK builds.

| ID | implementation | evidence / remaining limitation |
|---|---|---|
| F-20 | library_screen.dart UnitTile | two-column gradient grid, unit completion/ring; adaptive single-column at large text. Full 12-unit private corpus check pending. |
| F-21 | unit_screen.dart _PathTopic | open zigzag path, mastery pips, page counts, next-node pulse, list alternative; full 128-topic private corpus check pending. |
| F-22 | library_screen.dart, search_screen.dart | live instant filter with topic label, thumbnail, topic detail; dedicated advanced search route with existing detail sheet. Hero expansion into dedicated search preserves query and saved filter. |
| F-23 | reference_gallery_screen.dart, topic_screen.dart | original two-page reference illustrations for t086 and t093, pinch/pan/rotation, no invented vocabulary. Integrated gallery files from open PR79 only, not its dependency PR78. |
| F-30 | worlds/kitchen_screen.dart _scene | six native shared scenes have edge-to-edge pinch/pan; other native collections now have pinch/pan boards with bounded six-model groups; these are not shared authored scenes. |
| F-31 | worlds/world_hotspots.dart | staggered 28dp markers on real projected native points, mastered check. Source coordinates cannot be reused against unrelated native artwork; collection boards now show numbered markers on actual displayed model cells, with mastery and selection feedback. |
| F-32 | worlds/kitchen_screen.dart _focus | 2.2x bounded focus over 480ms, sheet snaps .42; new native route reveals word card automatically, optional original label-free discovery retained. |
| F-33 | word_card.dart | speak/slow/save/self-rating and mastery, wrapped metadata and accessible heading. No reward or SRS changes. |
| F-34 | worlds/kitchen_screen.dart, topic_screen.dart | preserve transform, selection/reveal/tab state, collection group and scene/collection choice per native page; fallback page navigation. |
| F-35 | worlds/kitchen_screen.dart, topic_screen.dart | 56dp thumbnails/mastery pips, page word rows focus real hotspots; collapsed rail includes nonvisual entries. |
| F-36 | worlds/kitchen_screen.dart, topic_screen.dart | Shared two-column Learn/Quiz/Spell/Scene hunt/Memory/Speak menu with Pip and topic-scoped GuidedLessonScreen; additional modes retained. Scene and memory availability use native scene points and approved six-pair deck. Accuracy gates continue to disable unsupported visual games. |

## Native-art deviation and checks

Native geometry replaces scanned source page images per owner's later 3D-only requirements. Warm a bounded six-model viewport on native page entry/change using a reusable 96-entry preview cache; no scan precaching or image skeleton for synchronous procedural art. Do not invent hotspots or claim original page equivalence. Native shared scenes remain limited to the registry, and unapproved art must not silently become graded quiz cues. Tests use fixtures and preserve the existing unscored discovery/recall behavior. New tests cover native page state, shared sheet, reference galleries, bounded collection grouping/zoom and preview cache. Initial CI failed two label-free discovery tests on a deferred same-page zoom; corrected immediate zoom for unchanged layout and later verification run 48949701678 passed targeted tests before the board changes. Run 48949990652 at 3bd4004 passed 38 targeted tests and 341 full fixture tests with one skipped (19 analyzer informational findings). New shared practice panel, per-page scene/collection choice and unit gradient changes are awaiting exact-head checks. CI results must be confirmed against exact head, including regressions. Physical-device checks, private corpus and visual review outstanding. Do not mark complete or advance to D until gate and remaining requirements are resolved.
