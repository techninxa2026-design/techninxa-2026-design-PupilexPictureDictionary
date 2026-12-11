import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/tokens.dart';

/// Markers are projected independently of the zoomed mesh so their visual
/// diameter remains 28 dp. The scene retains authoritative depth picking.
class WorldHotspots extends StatelessWidget {
  final Rect artRect;
  final Map<String,Offset> points;
  final Map<String,int> numbers;
  final Set<String> mastered;
  final String? selected;
  final TransformationController transform;
  const WorldHotspots({super.key,required this.artRect,required this.points,
    required this.numbers,required this.mastered,required this.selected,required this.transform});
  @override Widget build(BuildContext context){
    return IgnorePointer(child:ExcludeSemantics(child:RepaintBoundary(child:TweenAnimationBuilder<double>(
      tween:Tween(begin:0,end:1),duration:PxTokens.motion(context,const Duration(milliseconds:1600)),
      builder:(context,phase,_)=>AnimatedBuilder(animation:transform,builder:(context,_)=>CustomPaint(
        painter:_HotspotPainter(artRect,points,numbers,mastered,selected,Matrix4.copy(transform.value),phase),
        child:const SizedBox.expand(),
      )),
    ))));
  }
}
class _HotspotPainter extends CustomPainter{
  final Rect rect;
  final Map<String,Offset> points;
  final Map<String,int> numbers;
  final Set<String> mastered;
  final String? selected;
  final Matrix4 transform;
  final double phase;
  const _HotspotPainter(this.rect,this.points,this.numbers,this.mastered,this.selected,this.transform,this.phase);
  @override void paint(Canvas canvas,Size size){
    canvas.save();canvas.clipRect(Offset.zero&size);
    for(final entry in points.entries){
      final id=entry.key,p=entry.value;
      final at=MatrixUtils.transformPoint(transform,Offset(rect.left+p.dx*rect.width,rect.top+p.dy*rect.height));
      if(!(Offset.zero&size).inflate(24).contains(at))continue;
      final chosen=id==selected,opacity=selected==null||chosen?1.0:.60;
      final radius=chosen?17.5:14.0;
      final fill=mastered.contains(id)?PxTokens.correct:PxTokens.indigo;
      final offset=((numbers[id]??1)%7)/7;
      final wave=phase==1?0.0:math.sin(math.pi*((phase+offset)%1));
      if(wave>0)canvas.drawCircle(at,radius+7*wave,Paint()..color=fill.withValues(alpha:.25*wave*opacity));
      canvas.drawCircle(at,radius,Paint()..color=fill.withValues(alpha:opacity));
      canvas.drawCircle(at,radius-1.25,Paint()..style=PaintingStyle.stroke..strokeWidth=2.5..color=Colors.white.withValues(alpha:opacity));
      final text=TextPainter(text:TextSpan(text:mastered.contains(id)?'✓':'${numbers[id]??1}',
        style:TextStyle(fontSize:12,fontWeight:FontWeight.w900,color:(mastered.contains(id)?PxTokens.inkLight:Colors.white).withValues(alpha:opacity))),
        textDirection:TextDirection.ltr)..layout();
      text.paint(canvas,at-Offset(text.width/2,text.height/2));
    }
    canvas.restore();
  }
  @override bool shouldRepaint(covariant _HotspotPainter old)=>true;
}
