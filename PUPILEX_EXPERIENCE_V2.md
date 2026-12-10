# Pupilex Living Worlds — product and experience audit

Research date: 2026-12-11 (Bangladesh). Audited source: b77afbaf671ceba8efbfd780380cee6f977c0772. This is a source-code and public-product research audit, not a hands-on Android usability test.

## Competitive findings
Duolingo's learning-path redesign blends review with new content, reduces the need to choose exercises, and integrates a progression structure. Its design team describes consistent headers, type, spacing and context-sensitive layout after testing different directions on phones. Its character animation uses separate body and mouth states synchronized to audio timing. Its practice hub now supports free targeted skills and mistakes. Learn the principles, never copy the product's distinctive expression.

Duolingo's energy system was designed to improve completion compared with hearts, but current Android reviews and community reports criticize energy depletion, ads and repetitive questions. These are qualitative reports, not representative measurements. Pupilex should offer unlimited learning, no punitive energy/lives, optional reminders, and unrestricted exploration. Focus on retention and practical use rather than XP accumulation.

Sources:
- https://blog.duolingo.com/new-duolingo-home-screen-design/
- https://blog.duolingo.com/core-tabs-redesign/
- https://blog.duolingo.com/world-character-visemes/
- https://blog.duolingo.com/shape-language-duolingos-art-style/
- https://blog.duolingo.com/guide-to-duolingo-practice-hub/
- https://blog.duolingo.com/duolingo-energy/
- https://play.google.com/store/apps/details?id=com.duolingo
- https://www.reddit.com/r/duolingo/comments/1wpn3en/duolingo_is_getting_worse_lately/

## Observed flaws in current Pupilex
| Priority | Evidence | Required correction |
|---|---|---|
| P0 | Home's primary button calls openTopic; no guided study | One short discovery-to-retrieval mission, optional free exploration |
| P0 | Only 580 of 2786 extracted entries have native mappings; approved graded art is a smaller subset | No fake picture placeholders, verify silhouettes and source meaning, review before graded eligibility |
| P0 | Speaker changes TTS rate/pitch and stops on every word; UiFeedback separately plays native cues and ordinary Material controls may emit system sound | Unified audio events and priority arbitration; voice first, one cue per action, no overlap; device test actual sound latency, intelligibility and mute |
| P1 | PageArrival and ArtReveal primarily translate/fade whole widgets | Event-specific motion: touch compression, object articulation, guide reactions, progress completion, subtle navigation; not indiscriminate movement |
| P1 | Home lists all 12 categories and repeats daily/review; Practice lists 13 modes and often shows topic picker first | Today's adventure, direct recommendation, searchable exploration and targeted review; reduce decisions |
| P1 | Topic view has Scene/Words/Cards plus practice CTA, missing art creates a dead-end message | Contextual study panel with word, sound, object action and short guided sequence; text/audio fallback |
| P1 | Generic feedback says correct answer and retry, but no meaning distinction or explanation | Original concise explanations, show exact relevant image when reviewed, contextual usage; no invented dictionary entries |
| P1 | Result screen has stars, XP gradient, confetti and breakdown but no concrete next recommendation | Show words encountered, first-try recall, words to revisit, next action; retain actual scoring |
| P2 | Generic two-icon motifs, inconsistent shapes/perspectives across the artwork registry | Original visual style reference sheet, object-level review, connected environments, distinct scene-specific covers |
| P2 | Automated tests verify functional/geometry behavior, not real visual/audio craft | Render and inspect real Android screenshots, record UI audio, test TalkBack and frame timing before declaring visual completion |

## Original design direction: Living Worlds
Keep ocean blue, midnight navy, ice-white surfaces, limited warm coral/gold for feedback. No Duolingo owl, characters, sound recordings, typeface, brand elements or winding circle path. Use independently authored realistic, friendly vector scenes representing everyday places; a later original guide character may assist but must not substitute for vocabulary images. Use typography hierarchy and intentional whitespace; one clear primary action, bottom navigation Home/Library/Practice/Progress.

Home: compact goal, recommended world with real scene preview, Start learning, free exploration link, two short review actions, word of the day, selected illustrated categories with all categories available in Library.
Guided lesson: select five distinct terms, new/least secure first; discover a word with image (if present), voice and text, then recall through existing short graded practice. Keep discovery separate from mastery/XP. Later add actual context task and an original completion sequence.
Library: searchable illustrated worlds and free exploration. Practice: recommended activity first, all modes accessible, choose topic only when useful. Study: one main scene/word, purposeful tap and voice, accessible list. Progress: honest retention metrics, not activity theater.

## Motion and sound contract
Motion should express state. Proposed acceptance timing: press 80–120 ms, release 160–220 ms, content switch 200–280 ms, illustration action 350–650 ms, completion 600–1100 ms. These are design targets, not measured current performance. Keep finite motion, reduced-motion alternative, no running hidden tickers, no blocking navigation. Original sound palette: soft tactile click, short rising success, neutral retry, distinct lesson completion; no background music by default. Pronunciation is the priority; queue/suppress nonessential sounds around speech; mute effects separately from voice/haptics; test actual device output and audio focus before shipping. No cloned audio.

## Delivery gates
A: Guided-flow foundation — short lesson from Home, preserve free exploration, use existing approved grading and progress, test word selection, real navigation and no XP from exposure. This PR delivers A only.
B: Interactive scene redesign and original character/visual system. Create and approve a real rendered style sample before bulk redraw; do not count registry shading as visual approval.
C: Motion/audio — unify native controls and state-specific animations, original cue assets, sound priority and voice lifecycle, device recordings and performance testing.
D: Adaptive practice and useful results — mastery-aware recommendations, mistake explanations with checked examples, word-level review, real-life scenario exercises.
E: Complete source inventory and review every illustration; validate all screens, responsive layouts, native sound and release performance.

CI must pass analysis, privacy and regression tests on the exact head before merging. APK packaging remains manual-only. Do not claim superiority to Duolingo or production-grade art/audio until usability, retention and device testing support it. Preserve private vocabulary assets and progress.