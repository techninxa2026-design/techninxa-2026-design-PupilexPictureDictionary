import 'package:flutter/material.dart';

class PX {
  static const primary=Color(0xFF6755D8);
  static const primaryDeep=Color(0xFF4935B9);
  static const accent=Color(0xFF168F85);
  static const sun=Color(0xFFFFC85C);
  static const coral=Color(0xFFFF6B6B);
  static const good=Color(0xFF22884C);
  static const bad=Color(0xFFD74D4D);
  static const ink=Color(0xFF242338);
  static const bgLight=Color(0xFFF7F6FC);
  static const bgDark=Color(0xFF141522);
  static const cardDark=Color(0xFF232538);
  static const hero=LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[primary,primaryDeep]);
  static const sunrise=LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[sun,coral]);
  static const mint=LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[accent,Color(0xFF3275C5)]);
}
extension ColorX on Color {
  Color a(double o)=>withAlpha((o.clamp(0.0,1.0)*255).round());
  Color darken([double amount=.15]){final h=HSLColor.fromColor(this);return h.withLightness((h.lightness-amount).clamp(0.0,1.0).toDouble()).toColor();}
  Color lighten([double amount=.15]){final h=HSLColor.fromColor(this);return h.withLightness((h.lightness+amount).clamp(0.0,1.0).toDouble()).toColor();}
}
extension ContextX on BuildContext {
  bool get isDark=>Theme.of(this).brightness==Brightness.dark;
  Color get cardColor=>isDark?PX.cardDark:Colors.white;
  Color get textColor=>isDark?const Color(0xFFF7F6FC):PX.ink;
  Color get subtle=>isDark?const Color(0xFFC7C6D7):const Color(0xFF55556A);
  Color get bg=>isDark?PX.bgDark:PX.bgLight;
}
ThemeData buildTheme(Brightness b){
  final dark=b==Brightness.dark;
  final scheme=ColorScheme.fromSeed(seedColor:PX.primary,brightness:b);
  final base=ThemeData(useMaterial3:true,colorScheme:scheme,brightness:b);
  final text=base.textTheme.apply(bodyColor:dark?const Color(0xFFF7F6FC):PX.ink,displayColor:dark?const Color(0xFFF7F6FC):PX.ink);
  return base.copyWith(scaffoldBackgroundColor:dark?PX.bgDark:PX.bgLight,
    cardTheme:CardThemeData(color:dark?PX.cardDark:Colors.white,elevation:0,margin:EdgeInsets.zero,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(24))),
    textTheme:text.copyWith(headlineLarge:text.headlineLarge?.copyWith(fontSize:32,fontWeight:FontWeight.w800),
      headlineMedium:text.headlineMedium?.copyWith(fontSize:26,fontWeight:FontWeight.w700),
      titleLarge:text.titleLarge?.copyWith(fontSize:18,fontWeight:FontWeight.w700),
      bodyLarge:text.bodyLarge?.copyWith(fontSize:16),bodyMedium:text.bodyMedium?.copyWith(fontSize:14)),
    filledButtonTheme:FilledButtonThemeData(style:FilledButton.styleFrom(minimumSize:const Size(48,56),
      shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),
      textStyle:const TextStyle(fontSize:16,fontWeight:FontWeight.w700))),
    outlinedButtonTheme:OutlinedButtonThemeData(style:OutlinedButton.styleFrom(minimumSize:const Size(48,48),
      shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)))),
    navigationBarTheme:NavigationBarThemeData(height:72,backgroundColor:dark?PX.cardDark:Colors.white),
    inputDecorationTheme:InputDecorationThemeData(filled:true,border:OutlineInputBorder(borderRadius:BorderRadius.circular(16),borderSide:BorderSide.none)));
}
List<BoxShadow> softShadow(BuildContext c,{double y=6,double blur=18,double o=.10})=>[
  BoxShadow(color:(c.isDark?Colors.black:PX.primaryDeep).a(c.isDark ? .35 : o),blurRadius:blur,offset:Offset(0,y))];
