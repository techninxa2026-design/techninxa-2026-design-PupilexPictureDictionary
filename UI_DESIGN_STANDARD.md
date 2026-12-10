# Pupilex UI, UX and illustration standard

This document is the design contract for every future feature. Do not return to a dashboard of competing gradient cards, arbitrary emoji, floating objects or unrelated pictures. Maintain existing learning behavior and stable vocabulary IDs. User preference: original code-drawn illustrations that resemble the real objects and make sense together in a coherent scene; no embedded book scans. Do not claim illustration completeness from registry counts.

## Product hierarchy
- Home is a quiet editorial learning page: greeting, compact goal/streak, one primary continue-learning lesson, secondary daily/review rows, word of the day, and a route into the library. Avoid redundant statistics, multiple hero cards and decorative cards for ordinary actions.
- Bottom navigation stays consistent: Home, Library, Practice, Progress; labeled destinations and platform safe areas. Use a rounded, centered bottom navigation dock at all widths, with safe-area handling, clear selected pill and labeled destinations. Preserve state while navigating.
- Home dictionary browsing shows all twelve categories as illustrated tiles. Library and practice use clean, grouped rows and purpose-built category or activity covers. Topic previews use native vocabulary artwork when available; otherwise visibly label the contextual category preview. Category covers are never scored vocabulary images. Large artwork and meaningful controls belong in the study view, not tiny decorative thumbnails.
- Maintain dark and light mode, scalable text, at least 48dp for ordinary touch controls, semantic labels, no information conveyed by color alone, reduced-motion handling and no hidden text clipped by a fixed card.
- Primary action should be obvious, secondary actions remain quieter. Use Material 3 platform conventions and Flutter adaptive guidance.

## Visual tokens
Ocean blue #086B9B; deep ocean #073D63; ice paper #F3F8FC; ink #142D43; gold #F4C46C only for reward/highlights. Dark surfaces #0E1D2D and #172D42; light sky foreground #8AD5FF. Use semantic theme colors rather than hardcoded foreground colors. Keep 4.5:1 minimum contrast for ordinary text. Shared surfaces use modest 18dp radii, intentional whitespace, no unnecessary gradients/shadows.

## Illustration authoring
1. Open the precise source page and match the vocabulary ID to the actual item or action. Verify shape, proportions, features, material, quantity, placement and relative size. A gradient does not repair an incorrect silhouette. Never silently correct extracted text or invent missing words.
2. Design an independent visual composition; use real-world spatial relationships (floor contact, shelves, tables, wall mounts, scale). Build recognizable shapes with paths, curves, layered material, bounded shading and distinctive details. Illustrations must work at small quiz size and expanded study size.
3. Preserve literal color swatches and diagram meaning. Draw readable motion states that teach the term, not a generic bounce or meaningless slider. Ensure direct taps select the intended word. Include an accessible word-list alternative and zoom for small scene targets.
4. Evaluate every illustration visually against the intended concept, including all motion endpoints and dark/light presentation. A renderer-wide style change is not manual semantic approval. Do not enable new graded picture cues without semantic/visual review.
5. Store stable IDs, independent geometry, tests for render and hit-target bounds, and a coverage report. Do not ship the private PDF, scan files, extracted vocabulary data, keys or signing credentials.

## Interaction and sound
Use the shared PxButton/BouncyTap and native Material controls. The app has three short original offline sound cues: tap, correct and retry; the app's sound-effects preference is independent of pronunciation and haptics. Native Material controls use Android touch sounds. Do not play sound on mere scrolling or disabled controls. Audio is optional, nonblocking and should never interfere with navigation or progress persistence. No continuous decorative motion; respect reduced motion.

## Quality gate
Run resource privacy checks, Flutter analysis and all tests on the exact PR head before merging. No APK packaging on ordinary merges. Native changes require a real device or native compilation check before a release claim. Verify 360x640 and 412x915 light/dark, navigation, real visual output, TalkBack, sound and performance. Record limitations instead of asserting subjective perfection.

## Research references
- Android Developers: Layouts and navigation patterns — https://developer.android.com/design/ui/mobile/guides/layout-and-content/layout-and-nav-patterns
- Flutter: General approach to adaptive apps — https://docs.flutter.dev/ui/adaptive-responsive/general
- Flutter: UI design and styling accessibility — https://docs.flutter.dev/ui/accessibility/ui-design-and-styling
- Flutter: Feedback API — https://api.flutter.dev/flutter/widgets/Feedback-class.html
- Nielsen Norman Group: Progressive Disclosure — https://www.nngroup.com/articles/progressive-disclosure/

## This redesign's review status
All 475 registered entries retain their IDs; shared material/outline/framing changes apply across the native object renderer. Characters have redesigned proportions; the kitchen has a connected countertop, cabinetry, wall shelf and tighter tall-appliance framing. Fruit reference page 50 confirms the three ripeness concepts use bananas, not mangoes; they now use banana geometry and separate color/bruise states. Apples and banana bunches have individually shaped fruit and texture. The remaining object-specific silhouettes and scene compositions still require individual visual revision and review. This is not a declaration that all 475 illustrations are now realistic or fully approved.

Scene composition update: visual rectangles and hit rectangles are separate. Dining tableware sits on a continuous table, the house is a connected facade with structural targets, and classroom, living room, bathroom, bedroom, yard and utensil scenes include actual support surfaces. Still require rendered-device review for artistic quality, natural proportions and exact touch affordances; these changes do not certify the remaining individual drawings.

## Ocean visual refresh
All 12 units have original code-drawn category covers; the home browser shows the full collection. Category and activity covers are navigation artwork, not additional word-level illustration coverage. No copyrighted scans or new external assets are used. The bottom dock retains all four destinations and screen state. Existing approved visual quizzes are unchanged.

## Title-specific previews and pronunciation
Use native word drawings for vocabulary; otherwise use an explicit audio/text affordance. Use the native topic preview when present; otherwise use a curated two-motif symbolic composition matched to the exact topic title (128 source titles). All 13 activity modes have distinct cover compositions. Unknown topics may fall back to a category cover. Symbolic covers are not new word illustrations, cannot be graded, and are not substitutes for the eventual full native artwork. Default pronunciation speed is 0.30, slow mode 65% of the chosen speed, maximum 0.50. Existing old-default profiles migrate once, preserving progress and other preferences. Auto-pronunciation starts when selecting a word including initial search/home entry; newest taps supersede previous speech. Physical-device audio and visual review remain required. Workflow preference: implement directly in GitHub, run CI, merge tested features into main, provide pull commands only (no source dumps in chat).

## Shared motion system
Use PageArrival for persistent bottom-tab screens, PupilexPageTransitions for Material routes, ArtReveal for illustrated topic/activity previews, and MotionProgress for changing goal, library, topic and progress values. Keep motion finite (300–460 ms), small and purposeful. Respect system reduced motion; hidden tabs stop controllers and retain their widget state. No perpetual decorative animations or extra dependencies. Existing answer feedback, flashcard and memory animations remain intact. Do not claim real-device 60fps until profiled. New deli and packaged-food artwork follows source reference and remains study-only pending visual review.
