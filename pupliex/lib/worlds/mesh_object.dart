import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/models.dart';
import 'mesh_world.dart';
import 'world_registry.dart';

/// Uses only genuine authored faces. Never substitute a generic object.
List<MeshFace> objectFaces(Word word){
 final world=meshForTopic(word.topicId);
 return world==null?const []:world.sourceFaces.where((f)=>f.wordId==word.id).toList(growable:false);
}
bool hasMeshObject(Word word)=>meshForTopic(word.topicId)?.ids.contains(word.id)??false;

/// Separate inspection viewport; does not alter room picking or quiz grading.
/// Isolated models use a lightweight face-depth painter, while the full
/// scene continues to use the exact depth and object-ID raster buffers.
class MeshObjectPainter extends CustomPainter{
 final List<MeshFace> faces;
 final double angle;
 const MeshObjectPainter(this.faces,{this.angle=0});
 @override void paint(Canvas canvas,Size size){
   if(faces.isEmpty||size.isEmpty)return;
   final verts=faces.expand((f)=>f.vertices);
   var minX=double.infinity,minY=double.infinity,minZ=double.infinity;
   var maxX=-double.infinity,maxY=-double.infinity,maxZ=-double.infinity;
   for(final v in verts){
     minX=math.min(minX,v.x);minY=math.min(minY,v.y);minZ=math.min(minZ,v.z);
     maxX=math.max(maxX,v.x);maxY=math.max(maxY,v.y);maxZ=math.max(maxZ,v.z);
   }
   final cx=(minX+maxX)/2,cy=(minY+maxY)/2,cz=(minZ+maxZ)/2;
   final extent=math.sqrt(math.pow(maxX-minX,2)+math.pow(maxY-minY,2)+math.pow(maxZ-minZ,2));
   if(extent<=0)return;
   final scale=math.min(size.width,size.height)*.77/extent;
   final cos=math.cos(angle),sin=math.sin(angle);
   V3 rotate(V3 v){final x=v.x-cx,y=v.y-cy;return V3(x*cos-y*sin,x*sin+y*cos,v.z-cz);}
   Offset project(V3 v)=>Offset(size.width/2+(v.x-v.y)*.866*scale,size.height/2+((v.x+v.y)*.5-v.z)*scale);
   const camera=V3(1,1,1),light=V3(-.4,.65,1.8);
   final polygons=<({Path path,Color color,double depth})>[];
   for(final f in faces){
     final v=f.vertices.map(rotate).toList(growable:false);
     final normal=(v[1]-v[0]).cross(v[2]-v[0]).normal;
     if(normal.dot(camera)<=.0001)continue;
     final points=v.map(project).toList(growable:false);
     final path=Path()..addPolygon(points,true);
     final depth=v.fold<double>(0,(sum,p)=>sum+p.dot(camera))/v.length;
     final shade=.68+.32*math.max(0.0,normal.dot(light.normal));
     polygons.add((path:path,color:Color.lerp(const Color(0xff29434e),f.color,shade)!,depth:depth));
   }
   polygons.sort((a,b)=>a.depth.compareTo(b.depth));
   final paint=Paint()..isAntiAlias=true;
   for(final p in polygons){canvas.drawPath(p.path,paint..color=p.color);}
 }
 @override bool shouldRepaint(covariant MeshObjectPainter old)=>old.angle!=angle||old.faces!=faces;
}
class MeshObjectPreview extends StatelessWidget{
 final Word word;
 const MeshObjectPreview({super.key,required this.word});
 @override Widget build(BuildContext context)=>RepaintBoundary(child:CustomPaint(
   painter:MeshObjectPainter(objectFaces(word)),child:const SizedBox.expand()));
}
Future<void> inspectMeshObject(BuildContext context,Word word)=>showModalBottomSheet<void>(
 context:context,showDragHandle:true,isScrollControlled:true,
 builder:(_)=>MeshObjectInspector(word:word));
class MeshObjectInspector extends StatefulWidget{
 final Word word;
 const MeshObjectInspector({super.key,required this.word});
 @override State<MeshObjectInspector> createState()=>_MeshObjectInspectorState();
}
class _MeshObjectInspectorState extends State<MeshObjectInspector> with SingleTickerProviderStateMixin{
 late final AnimationController turn;
 late final List<MeshFace> faces;
 bool started=false;
 @override void initState(){
   super.initState();faces=objectFaces(widget.word);
   turn=AnimationController(vsync:this,duration:const Duration(milliseconds:1250));
 }
 @override void didChangeDependencies(){
   super.didChangeDependencies();
   if(MediaQuery.disableAnimationsOf(context)){turn.stop();return;}
   if(!started){started=true;turn.forward(from:0);}
 }
 @override void dispose(){turn.dispose();super.dispose();}
 @override Widget build(BuildContext context){
   final reduced=MediaQuery.disableAnimationsOf(context);
   return SafeArea(child:Padding(padding:const EdgeInsets.fromLTRB(20,0,20,20),child:Column(
    mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
     Text('Inspect the 3D object',style:Theme.of(context).textTheme.titleLarge),
     const Text('Turn the model to look at it from different sides.'),
     const SizedBox(height:12),
     SizedBox(height:220,child:ClipRRect(borderRadius:BorderRadius.circular(18),child:ColoredBox(
       color:const Color(0xffeaf1f3),child:AnimatedBuilder(animation:turn,builder:(_,__)=>RepaintBoundary(
         child:CustomPaint(painter:MeshObjectPainter(faces,angle:turn.value*math.pi*2),child:const SizedBox.expand())))))),
     AnimatedBuilder(animation:turn,builder:(_,__)=>Slider(
       value:turn.value,onChanged:(v){turn.stop();turn.value=v;},label:'Model rotation')),
     if(!reduced)OutlinedButton.icon(onPressed:()=>turn.forward(from:0),
       icon:const Icon(Icons.replay_rounded),label:const Text('Replay rotation')),
     TextButton(onPressed:()=>Navigator.pop(context),child:const Text('Back to the world')),
   ])));
 }
}
