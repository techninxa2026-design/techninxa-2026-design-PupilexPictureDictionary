import 'package:flutter/material.dart';
import 'generated/app_localizations.dart';

String uiText(BuildContext context,String source) {
  final l=Localizations.of<AppLocalizations>(context,AppLocalizations);
  if(l==null) return source;
  return switch(source) {
    "Discover words." => l.ui1,
    "A little learning every day." => l.ui2,
    "Search vocabulary" => l.ui3,
    "Practice today" => l.ui4,
    "This week" => l.ui5,
    "Browse the dictionary" => l.ui6,
    "See all" => l.ui7,
    "Daily goal" => l.ui8,
    "Word of the day" => l.ui9,
    "Picture library" => l.ui10,
    "Advanced search" => l.ui11,
    "Topics" => l.ui12,
    "My words (smart mix)" => l.ui13,
    "Starred" => l.ui14,
    "Weak words" => l.ui15,
    "All topics" => l.ui16,
    "Pick a topic" => l.ui17,
    "Practice studio" => l.ui18,
    "See it, say it, remember it." => l.ui19,
    "Search" => l.ui20,
    "Settings" => l.ui21,
    "TODAY’S MISSION" => l.ui22,
    "Daily challenge" => l.ui23,
    "A short personalized session." => l.ui24,
    "Smart review" => l.ui25,
    "Your learning journey" => l.ui26,
    "Last 14 days" => l.ui27,
    "Unit progress" => l.ui28,
    "Achievements" => l.ui29,
    "Weak vocabulary" => l.ui30,
    "Words you find difficult will appear here." => l.ui31,
    "Starred words" => l.ui32,
    "Save words to create your personal collection." => l.ui33,
    "Appearance" => l.ui34,
    "Local storage could not be updated." => l.ui35,
    "Reset all learning progress?" => l.ui36,
    "Cancel" => l.ui37,
    "Reset progress" => l.ui38,
    "Language courses" => l.ui39,
    "Daily XP goal" => l.ui40,
    "Automatic pronunciation" => l.ui41,
    "Learning sound effects" => l.ui42,
    "Haptic feedback" => l.ui43,
    "Adjust the voice, then listen to the preview." => l.ui44,
    "Preview English voice" => l.ui45,
    "Reset learning progress" => l.ui46,
    "Up next" => l.ui47,
    "Explore pictures, hear the words and remember what you learn." => l.ui48,
    "Choose your avatar" => l.ui49,
    "No account required. Your learning data stays on your device." => l.ui50,
    "Explore vocabulary by listening to words." => l.ui51,
    "Listen to a sample word. Pictures appear when reviewed content is installed." => l.ui52,
    "Practice your vocabulary" => l.ui53,
    "Reviewed scene unavailable. Vocabulary and audio remain available." => l.ui54,
    "Reviewed scene unavailable. Use Words or Practice." => l.ui55,
    "Explore this object" => l.ui56,
    "Reviewed picture unavailable." => l.ui57,
    "Find in scene" => l.ui58,
    "Choose how to practise this topic" => l.ui59,
    "More activities" => l.ui60,
    "Saved" => l.ui61,
    "Illustration not approved" => l.ui62,
    "Voice unavailable. Tap to retry." => l.ui63,
    "Listen, then choose the written word." => l.ui64,
    "Clear letters" => l.ui65,
    "Reviewed scene unavailable." => l.ui66,
    "Skip without penalty" => l.ui67,
    "Keep going?" => l.ui68,
    "Keep learning" => l.ui69,
    "Leave" => l.ui70,
    "You will practice this word again at the end." => l.ui71,
    "EXPERIENCE EARNED" => l.ui72,
    "Session breakdown" => l.ui73,
    "Time limit reached. Earned progress is kept." => l.ui74,
    "Flashcards" => l.ui75,
    "Hear pronunciation" => l.ui76,
    "You can listen first, or reveal the word for self-study." => l.ui77,
    "Swipe left to practise again, right when you remember it." => l.ui78,
    "Memory match" => l.ui79,
    "Loading the six reviewed illustrations…" => l.ui80,
    "Turn over two cards to match a picture with its word." => l.ui81,
    "Speak it" => l.ui82,
    "Listen to example" => l.ui83,
    "Listen and repeat" => l.ui84,
    "Self-check only: no automatic grade or XP." => l.ui85,
    "Listen slowly" => l.ui86,
    "Try recognition again" => l.ui87,
    "Listen and repeat instead" => l.ui88,
    "Heard:" => l.ui89,
    "No words available." => l.ui90,
    "Discover" => l.ui91,
    "Look, listen, then recall what you learned." => l.ui92,
    "Listen" => l.ui93,
    "Slow" => l.ui94,
    "Previous word" => l.ui95,
    "Reference content unavailable." => l.ui96,
    "Reviewed reference picture unavailable." => l.ui97,
    "Picture unavailable" => l.ui98,
    "Scene unavailable" => l.ui99,
    "Original interactive scene not available" => l.ui100,
    "Set up your picture dictionary" => l.ui101,
    _=>source,
  };
}

/// UI labels only: do not translate vocabulary answers.
class UiText extends StatelessWidget {
  final String source;
  final TextStyle? style;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final TextOverflow? overflow;
  final int? maxLines;
  final bool? softWrap;
  final TextScaler? textScaler;
  final String? semanticsLabel;
  final StrutStyle? strutStyle;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  const UiText(this.source,{super.key,this.style,this.textAlign,this.textDirection,this.overflow,this.maxLines,this.softWrap,this.textScaler,this.semanticsLabel,this.strutStyle,this.textWidthBasis,this.textHeightBehavior});
  @override
  Widget build(BuildContext context)=>Text(uiText(context,source),style:style,textAlign:textAlign,textDirection:textDirection,overflow:overflow,maxLines:maxLines,softWrap:softWrap,textScaler:textScaler,semanticsLabel:semanticsLabel==null?null:uiText(context,semanticsLabel!),strutStyle:strutStyle,textWidthBasis:textWidthBasis,textHeightBehavior:textHeightBehavior);
}
