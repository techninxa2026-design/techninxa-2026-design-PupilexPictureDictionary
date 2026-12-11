import 'package:flutter/material.dart';
import '../theme/tokens.dart';

/// Place only over actively loading assets, not entire scrolling lists.
class PxSkeleton extends StatefulWidget{
  final double height;
  final double? width;
  final double radius;
  const PxSkeleton({super.key,this.height=120,this.width,this.radius=PxTokens.lg});
  @override State<PxSkeleton> createState()=>_PxSkeletonState();
}
class _PxSkeletonState extends State<PxSkeleton> with SingleTickerProviderStateMixin{
  late final AnimationController controller=AnimationController(vsync:this,duration:PxTokens.celebrateLong);
  @override void didChangeDependencies(){
    super.didChangeDependencies();
    if(MediaQuery.disableAnimationsOf(context)||!TickerMode.valuesOf(context).enabled){
      controller.stop();controller.value=0;
    }else if(!controller.isAnimating){controller.repeat();}
  }
  @override void dispose(){controller.dispose();super.dispose();}
  @override Widget build(BuildContext context){
    final b=Theme.of(context).brightness,base=PxTokens.tonal(Theme.of(context).brightness);
    return Semantics(label:'Loading illustration',child:RepaintBoundary(child:SizedBox(height:widget.height,width:widget.width??double.infinity,
      child:AnimatedBuilder(animation:controller,builder:(context,_){
        final highlight=Color.lerp(base,PxTokens.outline(b),.45)!;
        final position=controller.value*4-2;
        return DecoratedBox(decoration:BoxDecoration(
          borderRadius:BorderRadius.circular(widget.radius),color:base,
          gradient:MediaQuery.disableAnimationsOf(context)?null:LinearGradient(
            begin:Alignment(position-1,0),end:Alignment(position+1,0),
            colors:[base,highlight,base],stops:const [.1,.5,.9],
          ),
        ));
      }),
    )));
  }
}
