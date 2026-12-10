import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/audio.dart';
import '../core/progress_store.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

class SettingsScreen extends StatefulWidget{
  const SettingsScreen({super.key});
  @override State<SettingsScreen> createState()=>_SettingsScreenState();
}
class _SettingsScreenState extends State<SettingsScreen>{
  late final TextEditingController name;
  late final Speaker speaker;
  late double rate,pitch;
  bool saving=false,resetting=false;
  @override void initState(){
    super.initState();final p=context.read<ProgressStore>();
    name=TextEditingController(text:p.name);rate=p.ttsRate;pitch=p.ttsPitch;speaker=context.read<Speaker>();
  }
  @override void dispose(){name.dispose();unawaited(speaker.stop());super.dispose();}
  Future<void> _save()async{
    if(saving)return;
    setState(()=>saving=true);
    final p=context.read<ProgressStore>();
    p.updateSettings(name:name.text.trim().isEmpty?'Explorer':name.text,rate:rate,pitch:pitch);
    await p.flush();if(!mounted)return;setState(()=>saving=false);
    showSnack(context,p.saveError==null?'Settings saved.':'Settings could not be confirmed saved.');
  }
  Future<void> _reset()async{
    if(resetting)return;
    setState(()=>resetting=true);
    try{
      final confirmed=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
        title:const Text('Reset all learning progress?'),
        content:const Text('This permanently clears local XP, mastery, saved words, streaks and achievements. Your profile and preferences remain.'),
        actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),
          FilledButton(onPressed:()=>Navigator.pop(ctx,true),child:const Text('Reset progress'))]));
      if(!mounted||confirmed!=true)return;
      final p=context.read<ProgressStore>();await p.resetAll();if(!mounted)return;
      showSnack(context,p.saveError==null?'Learning progress reset.':'Reset could not be confirmed saved.');
    }finally{if(mounted)setState(()=>resetting=false);}
  }
  @override Widget build(BuildContext context){
    final p=context.watch<ProgressStore>();
    return Scaffold(appBar:AppBar(title:const Text('Settings')),body:SafeArea(child:ListView(
      padding:const EdgeInsets.all(20),children:[
        const SectionTitle('Your profile'),TextField(controller:name,maxLength:40,decoration:const InputDecoration(labelText:'Name')),
        Wrap(spacing:8,runSpacing:8,children:[for(final a in ['🦊','🐼','🐱','🐸','🐯','🦉'])
          ChoiceChip(label:Text(a,style:const TextStyle(fontSize:24)),selected:p.avatar==a,onSelected:(_)=>p.updateSettings(avatar:a))]),
        const SectionTitle('Daily XP goal'),
        Wrap(spacing:8,runSpacing:8,children:[for(final g in [30,50,100,200])
          ChoiceChip(label:Text('$g XP'),selected:p.dailyGoal==g,onSelected:(_)=>p.updateSettings(goal:g))]),
        const SectionTitle('Appearance'),
        Wrap(spacing:8,runSpacing:8,children:[for(final t in ThemeMode.values)
          ChoiceChip(label:Text(t.name),selected:p.themeMode==t,onSelected:(_)=>p.updateSettings(theme:t))]),
        const SectionTitle('Voice and sound'),
        Text('Pronunciation speed: ${rate<=.2?'Slow':rate<=.35?'Clear and steady':'Faster'}'),
        const Text('Adjust the voice, then listen to the preview.'),
        Slider(value:rate,min:.1,max:ProgressStore.maxSpeechRate,divisions:8,onChanged:(v)=>setState(()=>rate=v),onChangeEnd:(v)=>p.updateSettings(rate:v)),
        Text('Voice pitch: ${pitch.toStringAsFixed(2)}'),
        Slider(value:pitch,min:.5,max:2,divisions:15,onChanged:(v)=>setState(()=>pitch=v),onChangeEnd:(v)=>p.updateSettings(pitch:v)),
        OutlinedButton.icon(icon:const Icon(Icons.volume_up),label:const Text('Preview English voice'),onPressed:()async{
          p.updateSettings(rate:rate,pitch:pitch);await speaker.say('Welcome to Pupilex.');
          if(!context.mounted)return;if(!speaker.available)showSnack(context,'English voice unavailable.');
        }),
        SwitchListTile(contentPadding:EdgeInsets.zero,title:const Text('Automatic pronunciation'),value:p.autoSpeak,onChanged:(v)=>p.updateSettings(autoSpeak:v)),
        SwitchListTile(contentPadding:EdgeInsets.zero,title:const Text('Learning sound effects'),subtitle:const Text('Gentle taps and answer sounds. Android touch sounds are controlled by your device.'),value:p.soundEffects,onChanged:(v)=>p.updateSettings(soundEffects:v)),
        SwitchListTile(contentPadding:EdgeInsets.zero,title:const Text('Haptic feedback'),value:p.haptics,onChanged:(v)=>p.updateSettings(haptics:v)),
        const SizedBox(height:12),PxButton(label:saving?'Saving…':'Save settings',onTap:saving?null:()=>unawaited(_save())),
        const SectionTitle('Local data'),
        const Text('Vocabulary resources and learning progress are stored locally. Android supplies speech recognition and text-to-speech.'),
        const SizedBox(height:12),OutlinedButton.icon(onPressed:resetting?null:()=>unawaited(_reset()),
          icon:const Icon(Icons.delete_outline,color:PX.bad),label:const Text('Reset learning progress')),
      ])));
  }
}
