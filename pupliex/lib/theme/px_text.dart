import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';

/// Exactly seven named typography roles from section 6.2.
/// Roboto/system fallback is intentional until the licensed Nunito asset is bundled.
abstract final class PxText {
  static const display=TextStyle(fontSize:34,height:40/34,fontWeight:FontWeight.w900);
  static const titleL=TextStyle(fontSize:24,height:30/24,fontWeight:FontWeight.w800);
  static const titleM=TextStyle(fontSize:20,height:26/20,fontWeight:FontWeight.w800);
  static const bodyL=TextStyle(fontSize:17,height:24/17,fontWeight:FontWeight.w600);
  static const bodyM=TextStyle(fontSize:15,height:22/15,fontWeight:FontWeight.w500);
  static const label=TextStyle(fontSize:13,height:18/13,fontWeight:FontWeight.w700,letterSpacing:.2);
  static const numeral=TextStyle(fontSize:48,height:52/48,fontWeight:FontWeight.w900,fontFeatures:[FontFeature.tabularFigures()]);
  static TextTheme theme(Color ink,Color secondary)=>TextTheme(
    displayLarge:numeral,displayMedium:display,displaySmall:display,
    headlineLarge:display,headlineMedium:titleL,headlineSmall:titleM,
    titleLarge:titleL,titleMedium:titleM,titleSmall:bodyL,
    bodyLarge:bodyL,bodyMedium:bodyM,bodySmall:bodyM,
    labelLarge:label,labelMedium:label,labelSmall:label,
  ).apply(bodyColor:ink,displayColor:ink);
}
