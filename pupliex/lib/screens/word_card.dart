import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/models.dart';
import '../core/progress_store.dart';
import '../theme/tokens.dart';
import '../theme/px_text.dart';
import '../widgets/px_button.dart';
import '../widgets/px_progress.dart';

/// Reusable word details. The existing self-assessment and star actions retain
/// their original progress-store behavior, without awarding additional XP.
class WordCard extends StatelessWidget{
  final Word word;
  final VoidCallback onSpeak,onSlow;
  const WordCard({super.key,required this.word,required this.onSpeak,required this.onSlow});
  @override Widget build(BuildContext context){
    final p=context.watch<ProgressStore>(),b=Theme.of(context).brightness;
    final box=p.boxOf(word.id),known=box>0,starred=p.isStarred(word.id);
    final ink=PxTokens.ink(b);
    return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      const Divider(height:20),
      Text(word.display,style:PxText.display.copyWith(color:ink)),
      const SizedBox(height:6),
      Row(children:[
        Expanded(child:Text('${word.kind} · Memory box $box/5',style:PxText.bodyM.copyWith(color:PxTokens.secondary(b)))),
        MasteryPips(box:box),
      ]),
      const SizedBox(height:16),
      Wrap(spacing:8,runSpacing:8,children:[
        PxButton(label:'Speak',icon:Icons.volume_up_rounded,onTap:onSpeak),
        PxButton(label:'Slow',icon:Icons.slow_motion_video_rounded,variant:PxButtonVariant.tonal,onTap:onSlow),
        PxButton(label:starred?'Saved':'Save',icon:starred?Icons.star_rounded:Icons.star_border_rounded,
          variant:PxButtonVariant.tonal,onTap:()=>p.toggleStar(word)),
      ]),
      const SizedBox(height:12),
      PxButton(label:known?'Already familiar':'I know it',icon:Icons.check_rounded,
        color:PxTokens.mint,onTap:known?null:(){if(p.boxOf(word.id)==0)p.recordAnswer(word,true,mode:'selfRecall');}),
      const SizedBox(height:8),
      Text('Self-assessment starts the review schedule; no XP is awarded.',style:PxText.label.copyWith(color:PxTokens.secondary(b))),
    ]);
  }
}
