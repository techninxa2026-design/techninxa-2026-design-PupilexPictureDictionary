import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../data/database.dart';
import '../data/models.dart';
import 'course_engine.dart';
import 'course_progress.dart';

class CourseProgressScreen extends StatefulWidget {
  final V3Database database;
  final MultilingualEngine engine;
  final String profileId, courseId;
  const CourseProgressScreen({super.key,required this.database,required this.engine,
    required this.profileId,required this.courseId});
  @override
  State<CourseProgressScreen> createState()=>_CourseProgressScreenState();
}

class _CourseProgressScreenState extends State<CourseProgressScreen> {
  late Future<CourseProgressSummary> summary=_load();
  bool exporting=false;
  Future<CourseProgressSummary> _load() async {
    final db=widget.database,profile=widget.profileId,course=widget.courseId;
    return CourseProgressSummary.calculate(widget.engine,course,
      progress:await db.courseProgress(profile,course),
      exposures:await db.guidedExposures(profile,course),
      saved:(await db.savedSenses(profile,course)).toSet(),
      now:DateTime.now().millisecondsSinceEpoch);
  }

  Future<void> _export() async {
    if(exporting) return;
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
        final data=snapshot.data!;
        return ListView(padding:const EdgeInsets.all(20),children:[
          Text('${l.courseExposed}: ${data.exposed}/${data.words}'),
          Text('${l.courseSavedWords}: ${data.saved}'),
          Text('${l.courseDue}: ${data.actionableDue}'),
          if(data.blockedDue>0) Text('${l.courseBlockedDue}: ${data.blockedDue}'),
          const SizedBox(height:20),
          for(final skill in data.skills) ...[
            Text(_skill(l,skill.skill),style:Theme.of(context).textTheme.titleMedium),
            if(skill.eligible==0) Text(l.courseSkillUnavailable) else ...[
              Text('${l.courseRecalled}: ${skill.recalled}/${skill.eligible}'),
              LinearProgressIndicator(value:skill.recalled/skill.eligible,
                semanticsLabel:l.courseRecalled,semanticsValue:'${skill.recalled}/${skill.eligible}'),
              Text('${l.courseAttempted}: ${skill.attempted} · ${l.courseDue}: ${skill.due}'),
            ],
            const SizedBox(height:20),
          ],
          Text(l.courseExportDescription),
          const SizedBox(height:8),
          OutlinedButton.icon(onPressed:exporting?null:_export,
            icon:const Icon(Icons.save_alt),label:Text(l.courseExport)),
        ]);
      }),
    ));
  }
}
