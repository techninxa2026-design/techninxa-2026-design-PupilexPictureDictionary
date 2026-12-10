import 'package:flutter/material.dart';

class PX {
  static const primary=Color(0xFF5B49C4);
  static const primaryDeep=Color(0xFF3E2A98);
  static const accent=Color(0xFF126D65);
  static const sun=Color(0xFFFFC85C);
  static const coral=Color(0xFFFF6B6B);
  static const good=Color(0xFF22884C);
  static const bad=Color(0xFFD74D4D);
  static const ink=Color(0xFF20253B);
  static const bgLight=Color(0xFFF7F6F2);
  static const bgDark=Color(0xFF141824);
  static const cardDark=Color(0xFF222838);
  static const hero=LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[primary,primaryDeep]);
  static const sunrise=LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[sun,coral]);
  static const mint=LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[accent,Color(0xFF3275C5)]);
}
extension ColorX on Color {
  Color darken([double amount=.15]){final h=HSLColor.fromColor(this);return h.withLightness((h.lightness-amount).clamp(0.0,1.0).toDouble()).toColor();}
  Color lighten([double amount=.15]){final h=HSLColor.fromColor(this);return h.withLightness((h.lightness+amount).clamp(0.0,1.0).toDouble()).toColor();}
}
extension ContextX on BuildContext {
  bool get isDark=>Theme.of(this).brightness==Brightness.dark;
  Color get cardColor=>isDark?PX.cardDark:Colors.white;
  Color get textColor=>isDark?const Color(0xFFF7F6FC):PX.ink;
  Color get subtle=>isDark?const Color(0xFFC7C6D7):const Color(0xFF566071);
  Color get bg=>isDark?PX.bgDark:PX.bgLight;
}
ThemeData buildTheme(Brightness b){
  final dark=b==Brightness.dark;
  final scheme=ColorScheme.fromSeed(seedColor:PX.primary,brightness:b).copyWith(surface:dark?PX.cardDark:Colors.white,primary:dark?const Color(0xFFBFB3FF):PX.primary,onPrimary:dark?PX.primaryDeep:Colors.white);
  final base=ThemeData(useMaterial3:true,colorScheme:scheme,brightness:b);
  final text=base.textTheme.apply(bodyColor:dark?const Color(0xFFF7F6FC):PX.ink,displayColor:dark?const Color(0xFFF7F6FC):PX.ink);
  return base.copyWith(scaffoldBackgroundColor:dark?PX.bgDark:PX.bgLight,
    appBarTheme:AppBarThemeData(backgroundColor:dark?PX.bgDark:PX.bgLight,surfaceTintColor:Colors.transparent,elevation:0,centerTitle:false,titleTextStyle:TextStyle(color:dark?Colors.white:PX.ink,fontSize:22,fontWeight:FontWeight.w800)),
    dividerTheme:DividerThemeData(color:scheme.outlineVariant.withValues(alpha:.5)),
    chipTheme:base.chipTheme.copyWith(shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14)),side:BorderSide(color:scheme.outlineVariant)),
    bottomSheetTheme:BottomSheetThemeData(backgroundColor:dark?PX.cardDark:Colors.white,showDragHandle:true,shape:const RoundedRectangleBorder(borderRadius:BorderRadius.vertical(top:Radius.circular(28)))),
    progressIndicatorTheme:ProgressIndicatorThemeData(color:scheme.primary,linearTrackColor:scheme.surfaceContainerHighest),
    cardTheme:CardThemeData(color:dark?PX.cardDark:Colors.white,elevation:0,margin:EdgeInsets.zero,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(24))),
    textTheme:text.copyWith(headlineLarge:text.headlineLarge?.copyWith(fontSize:32,fontWeight:FontWeight.w800,letterSpacing:-1.2),
      headlineMedium:text.headlineMedium?.copyWith(fontSize:28,fontWeight:FontWeight.w800,letterSpacing:-.8),
      titleLarge:text.titleLarge?.copyWith(fontSize:19,fontWeight:FontWeight.w800,letterSpacing:-.35),
      bodyLarge:text.bodyLarge?.copyWith(fontSize:16),bodyMedium:text.bodyMedium?.copyWith(fontSize:14)),
    filledButtonTheme:FilledButtonThemeData(style:FilledButton.styleFrom(minimumSize:const Size(48,56),
      shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),
      textStyle:const TextStyle(fontSize:16,fontWeight:FontWeight.w700))),
    outlinedButtonTheme:OutlinedButtonThemeData(style:OutlinedButton.styleFrom(minimumSize:const Size(48,48),
      shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)))),
    navigationBarTheme:NavigationBarThemeData(height:76,backgroundColor:dark?PX.cardDark:Colors.white,indicatorColor:scheme.primaryContainer,labelTextStyle:WidgetStatePropertyAll(const TextStyle(fontSize:12,fontWeight:FontWeight.w700))),
    inputDecorationTheme:InputDecorationThemeData(filled:true,border:OutlineInputBorder(borderRadius:BorderRadius.circular(16),borderSide:BorderSide.none)));
}
List<BoxShadow> softShadow(BuildContext c,{double y=3,double blur=12,double o=.055})=>[
  BoxShadow(color:(c.isDark?Colors.black:PX.primaryDeep).withValues(alpha: c.isDark ? .12 : o),blurRadius:blur,offset:Offset(0,y))];
