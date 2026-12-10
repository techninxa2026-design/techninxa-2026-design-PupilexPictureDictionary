import 'package:flutter/material.dart';

class PX {
  static const primary=Color(0xFF20624E);
  static const primaryDeep=Color(0xFF133F34);
  static const accent=Color(0xFF276E62);
  static const sun=Color(0xFFF4C46C);
  static const coral=Color(0xFFBD6240);
  static const good=Color(0xFF257143);
  static const bad=Color(0xFFB63B3B);
  static const ink=Color(0xFF1D2924);
  static const bgLight=Color(0xFFFAF8F3);
  static const bgDark=Color(0xFF151E1B);
  static const cardDark=Color(0xFF222E29);
  static const hero=LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[primary,primaryDeep]);
  static const sunrise=LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[sun,coral]);
  static const mint=LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[accent,Color(0xFF315D4C)]);
}
extension ColorX on Color {
  Color darken([double amount=.15]){final h=HSLColor.fromColor(this);return h.withLightness((h.lightness-amount).clamp(0.0,1.0).toDouble()).toColor();}
  Color lighten([double amount=.15]){final h=HSLColor.fromColor(this);return h.withLightness((h.lightness+amount).clamp(0.0,1.0).toDouble()).toColor();}
}
extension ContextX on BuildContext {
  bool get isDark=>Theme.of(this).brightness==Brightness.dark;
  Color get cardColor=>isDark?PX.cardDark:Colors.white;
  Color get textColor=>isDark?const Color(0xFFF1F5EF):PX.ink;
  Color get subtle=>isDark?const Color(0xFFC1CEC5):const Color(0xFF59675F);
  Color get bg=>isDark?PX.bgDark:PX.bgLight;
}
ThemeData buildTheme(Brightness b){
  final dark=b==Brightness.dark;
  final scheme=ColorScheme.fromSeed(seedColor:PX.primary,brightness:b).copyWith(surface:dark?PX.cardDark:Colors.white,primary:dark?const Color(0xFF9CD8BB):PX.primary,onPrimary:dark?PX.primaryDeep:Colors.white,primaryContainer:dark?const Color(0xFF344C40):const Color(0xFFDCEBDF),onPrimaryContainer:dark?const Color(0xFFD7F2E1):const Color(0xFF163F32),outlineVariant:dark?const Color(0xFF45564D):const Color(0xFFD9DED4),onSurface:dark?const Color(0xFFF1F5EF):PX.ink,onSurfaceVariant:dark?const Color(0xFFC1CEC5):const Color(0xFF59675F));
  final base=ThemeData(useMaterial3:true,colorScheme:scheme,brightness:b);
  final text=base.textTheme.apply(bodyColor:dark?const Color(0xFFF7F6FC):PX.ink,displayColor:dark?const Color(0xFFF7F6FC):PX.ink);
  return base.copyWith(scaffoldBackgroundColor:dark?PX.bgDark:PX.bgLight,
    appBarTheme:AppBarThemeData(backgroundColor:dark?PX.bgDark:PX.bgLight,surfaceTintColor:Colors.transparent,elevation:0,centerTitle:false,titleTextStyle:TextStyle(color:dark?Colors.white:PX.ink,fontSize:21,fontWeight:FontWeight.w700)),
    dividerTheme:DividerThemeData(color:scheme.outlineVariant.withValues(alpha:.5)),
    chipTheme:base.chipTheme.copyWith(shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14)),side:BorderSide(color:scheme.outlineVariant)),
    bottomSheetTheme:BottomSheetThemeData(backgroundColor:dark?PX.cardDark:Colors.white,showDragHandle:true,shape:const RoundedRectangleBorder(borderRadius:BorderRadius.vertical(top:Radius.circular(28)))),
    progressIndicatorTheme:ProgressIndicatorThemeData(color:scheme.primary,linearTrackColor:scheme.surfaceContainerHighest),
    cardTheme:CardThemeData(color:dark?PX.cardDark:Colors.white,elevation:0,margin:EdgeInsets.zero,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(18))),
    textTheme:text.copyWith(headlineLarge:text.headlineLarge?.copyWith(fontSize:34,fontWeight:FontWeight.w700,letterSpacing:-1.1),
      headlineMedium:text.headlineMedium?.copyWith(fontSize:27,fontWeight:FontWeight.w700,letterSpacing:-.6),
      titleLarge:text.titleLarge?.copyWith(fontSize:19,fontWeight:FontWeight.w700,letterSpacing:-.25),
      bodyLarge:text.bodyLarge?.copyWith(fontSize:16,height:1.4),bodyMedium:text.bodyMedium?.copyWith(fontSize:14,height:1.4)),
    filledButtonTheme:FilledButtonThemeData(style:FilledButton.styleFrom(minimumSize:const Size(48,56),
      shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)),
      textStyle:const TextStyle(fontSize:16,fontWeight:FontWeight.w700))),
    outlinedButtonTheme:OutlinedButtonThemeData(style:OutlinedButton.styleFrom(minimumSize:const Size(48,48),
      shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(16)))),
    navigationBarTheme:NavigationBarThemeData(height:70,elevation:0,backgroundColor:dark?PX.cardDark:Colors.white,indicatorColor:scheme.primaryContainer,surfaceTintColor:Colors.transparent,iconTheme:WidgetStateProperty.resolveWith((states)=>IconThemeData(size:25,color:states.contains(WidgetState.selected)?scheme.onPrimaryContainer:scheme.onSurfaceVariant)),labelTextStyle:WidgetStateProperty.resolveWith((states)=>TextStyle(fontSize:12,fontWeight:states.contains(WidgetState.selected)?FontWeight.w700:FontWeight.w500,color:states.contains(WidgetState.selected)?scheme.onSurface:scheme.onSurfaceVariant))),
    inputDecorationTheme:InputDecorationThemeData(filled:true,fillColor:dark?PX.cardDark:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(14),borderSide:BorderSide(color:scheme.outlineVariant)),enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(14),borderSide:BorderSide(color:scheme.outlineVariant))));
}
List<BoxShadow> softShadow(BuildContext c,{double y=3,double blur=12,double o=.055})=>[
  BoxShadow(color:(c.isDark?Colors.black:PX.primaryDeep).withValues(alpha: c.isDark ? .12 : o),blurRadius:blur,offset:Offset(0,y))];
