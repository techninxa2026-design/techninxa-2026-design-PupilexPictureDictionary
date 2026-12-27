import '../v3/preview/private_glossary.dart';
import '../v3/preview/translation_panel.dart';
import '../l10n/ui_text.dart';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/models.dart';
import '../core/progress_store.dart';
import '../theme/tokens.dart';
import '../theme/px_text.dart';
import '../widgets/px_button.dart';
import '../widgets/px_progress.dart';

/// Reusable word details. The existing self-assessment and star actions retain
/// their original progress-store behavior, without awarding additional XP.
class WordCard extends StatelessWidget {
  final Word word;
  final VoidCallback onSpeak, onSlow;
  const WordCard({
    super.key,
    required this.word,
    required this.onSpeak,
    required this.onSlow,
  });
  @override
  Widget build(BuildContext context) {
    final p = context.watch<ProgressStore>(), b = Theme.of(context).brightness;
    final box = p.boxOf(word.id),
        known = box > 0,
        starred = p.isStarred(word.id);
    final ink = PxTokens.ink(b);
    final glossary = context.read<PrivateGlossary?>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 20),
        Semantics(
          header: true,
          child: Text(word.display, style: PxText.titleL.copyWith(color: ink)),
        ),
        const SizedBox(height: PxTokens.s8),
        Wrap(
          spacing: PxTokens.s12,
          runSpacing: PxTokens.s4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              uiArgs(context, '{a} · Memory box {b}/5', [
                uiText(context, word.kind),
                box,
              ]),
              style: PxText.bodyM.copyWith(color: PxTokens.secondary(b)),
            ),
            MasteryPips(box: box),
          ],
        ),
        const SizedBox(height: PxTokens.s16),
        Wrap(
          spacing: PxTokens.s8,
          runSpacing: PxTokens.s8,
          children: [
            PxButton(
              label: 'Speak',
              icon: Icons.volume_up_rounded,
              variant: known ? PxButtonVariant.filled : PxButtonVariant.tonal,
              onTap: onSpeak,
            ),
            PxButton(
              label: 'Slow',
              icon: Icons.slow_motion_video_rounded,
              variant: PxButtonVariant.tonal,
              onTap: onSlow,
            ),
            Semantics(
              selected: starred,
              child: PxButton(
                label: starred ? 'Saved' : 'Save',
                icon: starred ? Icons.star_rounded : Icons.star_border_rounded,
                variant: PxButtonVariant.tonal,
                onTap: () => p.toggleStar(word),
              ),
            ),
          ],
        ),
        if (glossary != null)
          TranslationPanel(wordId: word.id, glossary: glossary),
        const SizedBox(height: PxTokens.s12),
        PxButton(
          label: known ? 'Already familiar' : 'I know it',
          icon: Icons.check_rounded,
          color: PxTokens.mint,
          variant: known ? PxButtonVariant.tonal : PxButtonVariant.filled,
          onTap: known
              ? null
              : () {
                  if (p.boxOf(word.id) == 0) {
                    p.recordAnswer(word, true, mode: 'selfRecall');
                  }
                },
        ),
        const SizedBox(height: PxTokens.s8),
        UiText(
          'Self-assessment starts the review schedule; no XP is awarded.',
          style: PxText.label.copyWith(color: PxTokens.secondary(b)),
        ),
      ],
    );
  }
}
