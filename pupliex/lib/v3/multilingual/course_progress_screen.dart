import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../l10n/ui_text.dart';
import '../data/database.dart';
import '../data/models.dart';
import 'course_engine.dart';
import 'course_badges.dart';
import 'course_achievement_widgets.dart';
import 'course_progress.dart';
import 'course_rewards.dart';
import 'course_rewards_widgets.dart';

class CourseProgressScreen extends StatefulWidget {
  final V3Database database;
  final MultilingualEngine engine;
  final String profileId, courseId;
  final DateTime Function()? now;
  final Future<void> Function(BuildContext,ReviewedWordFilter)? onOpenWords;
  const CourseProgressScreen({super.key,required this.database,required this.engine,
    required this.profileId,required this.courseId,this.now,this.onOpenWords});
  @override
  State<CourseProgressScreen> createState()=>_CourseProgressScreenState();
}

class _CourseProgressScreenState extends State<CourseProgressScreen> {
  late Future<({CourseProgressSummary graded,int flashcardDue,int flashcardRated,CourseRewards rewards,List<CourseBadgeProgress> badges})> summary=_load();
  bool exporting=false, resetting=false,openingWords=false;
  Future<({CourseProgressSummary graded,int flashcardDue,int flashcardRated,CourseRewards rewards,List<CourseBadgeProgress> badges})> _load() async {
    final db=widget.database,profile=widget.profileId,course=widget.courseId,
      currentTime=widget.now?.call()??DateTime.now();
    final now=currentTime.millisecondsSinceEpoch;
    final current={for(final word in widget.engine.words(course))word.senseId};
    final reviews=(await db.flashcardReviews(profile,course)).where((row)=>current.contains(row['sense_id'])).toList();
    final achievements=await CourseBadges.load(db,widget.engine,profile,course,now:currentTime);
    return (graded:achievements.progress,badges:achievements.badges,
      flashcardDue:reviews.where((row)=>(row['due_at'] as int)<=now).length,
      flashcardRated:reviews.length,
      rewards:await CourseRewards.load(db,profile,course,now:currentTime));
  }

  Future<void> _openWords(ReviewedWordFilter filter) async {
    if(openingWords||widget.onOpenWords==null)return;
    setState(()=>openingWords=true);
    try {await widget.onOpenWords!(context,filter);}
    finally {if(mounted)setState((){openingWords=false;summary=_load();});}
  }

  Future<void> _export() async {
    if(exporting || resetting) return;
    setState(()=>exporting=true);
    final l=AppLocalizations.of(context);
    try {
      final report=await widget.database.exportCourseProgress(widget.profileId,widget.courseId);
      if(!mounted) return;
      final path=await FilePicker.platform.saveFile(
        dialogTitle:l.courseExport,fileName:'pupilex-course-progress.json',
        bytes:Uint8List.fromList(utf8.encode(const JsonEncoder.withIndent('  ').convert(report))));
      if(mounted&&path!=null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(l.courseExportDone)));
      }
    } catch (_) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(l.courseExportFailed)));
    } finally {
      if(mounted) setState(()=>exporting=false);
    }
  }

  Future<void> _reset() async {
    if (resetting || exporting) return;
    final l = AppLocalizations.of(context);
    setState(() => resetting = true);
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          scrollable: true,
          title: Text(l.courseResetConfirm),
          content: Text(l.courseResetDescription),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.ui37)),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(ctx).colorScheme.error,
                foregroundColor: Theme.of(ctx).colorScheme.onError,
              ),
              onPressed: () => Navigator.pop(ctx, true), child: Text(l.ui38)),
          ],
        ),
      );
      if (!mounted || confirmed != true) return;
      await widget.database.resetCourseProgress(widget.profileId, widget.courseId);
      if (!mounted) return;
      setState(() => summary = _load());
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.courseResetDone)));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.courseResetFailed)));
      }
    } finally {
      if (mounted) setState(() => resetting = false);
    }
  }

  String _skill(AppLocalizations l, Skill skill)=>switch(skill) {
    Skill.recognition=>l.courseRecognition,
    Skill.listening=>l.courseListening,
    Skill.production=>l.courseProduction,
    Skill.speech=>l.courseSpeech,
    Skill.scene=>l.courseScene,
    Skill.legacyComposite=>l.courseProgress,
  };

  @override
  Widget build(BuildContext context) {
    final l=AppLocalizations.of(context);
    return Scaffold(appBar:AppBar(title:Text(l.courseProgress)),body:SafeArea(
      child:FutureBuilder(future:summary,builder:(context,snapshot) {
        if(snapshot.hasError) {
          return Center(child:TextButton(
            onPressed:()=>setState(()=>summary=_load()),child:Text(l.retry)));
        }
        if(!snapshot.hasData) return const Center(child:CircularProgressIndicator());
        final result=snapshot.data!,data=result.graded;
        return ListView(padding:const EdgeInsets.all(20),children:[
          CourseRewardsCard(rewards:result.rewards),
          const SizedBox(height:12),
          Text('${l.courseExposed}: ${data.exposed}/${data.words}'),
          Text('${l.courseLearnedAny}: ${data.learnedWords}/${data.words}'),
          Text('${l.courseMasteredAll}: ${data.masteredWords}/${data.words}'),
          Text('${l.courseSavedWords}: ${data.saved}'),
          Text('${l.courseDue}: ${data.actionableDue}'),
          Text('${uiText(context,'Weak words')}: ${data.weakSenseIds.length}'),
          if(widget.onOpenWords!=null) Wrap(spacing:8,runSpacing:4,children:[
            OutlinedButton(key:const ValueKey('progress-open-saved'),onPressed:openingWords||data.saved==0?null:()=>_openWords(ReviewedWordFilter.saved),child:Text(l.courseSavedWords)),
            OutlinedButton(key:const ValueKey('progress-open-weak'),onPressed:openingWords||data.weakSenseIds.isEmpty?null:()=>_openWords(ReviewedWordFilter.weak),child:const UiText('Weak words')),
            OutlinedButton(key:const ValueKey('progress-open-due'),onPressed:openingWords||data.dueSenseIds.isEmpty?null:()=>_openWords(ReviewedWordFilter.due),child:Text(l.courseDue)),
          ]),

          if(data.blockedDue>0) Text('${l.courseBlockedDue}: ${data.blockedDue}'),
          Text('${uiText(context,'Flashcards')} · ${l.courseDue}: ${result.flashcardDue}/${result.flashcardRated}',
            key:const ValueKey('course-flashcard-due-count')),
          const SizedBox(height:20),
          for(final skill in data.skills) ...[
            Text(_skill(l,skill.skill),style:Theme.of(context).textTheme.titleMedium),
            if(skill.eligible==0) Text(l.courseSkillUnavailable) else ...[
              Text('${l.courseRecalled}: ${skill.recalled}/${skill.eligible}'),
              LinearProgressIndicator(value:skill.recalled/skill.eligible,
                semanticsLabel:l.courseRecalled),
              Text('${l.courseMet}: ${skill.met}/${skill.eligible}'),
              Text('${l.courseLearned}: ${skill.learned}/${skill.eligible} · ${l.courseMastered}: ${skill.mastered}/${skill.eligible}'),
              Text('${l.courseAttempted}: ${skill.attempted} · ${l.courseDue}: ${skill.due}'),
            ],
            const SizedBox(height:20),
          ],
          CourseRewardsCalendar(rewards:result.rewards),
          const SizedBox(height:16),
          CourseUnitProgressPanel(units:data.unitProgress(widget.engine,widget.courseId)),
          const SizedBox(height:16),
          CourseAchievementsPanel(badges:result.badges),
          const SizedBox(height:16),
          Text(l.courseExportDescription),
          const SizedBox(height:8),
          OutlinedButton.icon(onPressed:exporting||resetting?null:_export,
            icon:const Icon(Icons.save_alt),label:Text(l.courseExport)),
          const SizedBox(height:12),
          OutlinedButton.icon(onPressed:exporting||resetting?null:_reset,
            icon:Icon(Icons.delete_outline,color:Theme.of(context).colorScheme.error),
            label:Text(l.courseReset)),
        ]);
      }),
    ));
  }
}
