import 'dart:math' as math;
import 'package:flutter/material.dart';

/// A small, offline orthographic mesh renderer. Geometry is authored in world
/// units, with lighting, face visibility and picking using the same projection.
/// No texture downloads, book scans, external 3D engine or platform channel.
class V3 {
  final double x,y,z;
  const V3(this.x,this.y,this.z);
  V3 operator -(V3 b)=>V3(x-b.x,y-b.y,z-b.z);
  V3 cross(V3 b)=>V3(y*b.z-z*b.y,z*b.x-x*b.z,x*b.y-y*b.x);
  double dot(V3 b)=>x*b.x+y*b.y+z*b.z;
  V3 get normal {final n=math.sqrt(dot(this));return n==0?this:V3(x/n,y/n,z/n);}
}
class MeshFace {
  final List<V3> vertices;
  final Color color;
  final String? wordId;
  final int layer;
  MeshFace(this.vertices,this.color,{this.wordId,this.layer=1});
}
class MeshBuilder {
  final faces=<MeshFace>[];
  void face(List<V3> v,Color c,{String? id,int layer=1})=>faces.add(MeshFace(v,c,wordId:id,layer:layer));
  void box(double x,double y,double z,double w,double d,double h,Color c,{String? id,int layer=1}){
    final a=V3(x,y,z),b=V3(x+w,y,z),e=V3(x,y+d,z),f=V3(x+w,y+d,z);
    final A=V3(x,y,z+h),B=V3(x+w,y,z+h),E=V3(x,y+d,z+h),F=V3(x+w,y+d,z+h);
    face([a,e,f,b],c,id:id,layer:layer);
    face([A,B,F,E],c,id:id,layer:layer);
    face([b,f,F,B],c,id:id,layer:layer);
    face([e,E,F,f],c,id:id,layer:layer);
    face([a,b,B,A],c,id:id,layer:layer);
    face([a,A,E,e],c,id:id,layer:layer);
  }
  void cylinder(double x,double y,double z,double radius,double height,Color c,{String? id,int sides=20,double? topRadius,int layer=1}){
    final tr=topRadius??radius;
    final base=<V3>[],top=<V3>[];
    for(var i=0;i<sides;i++){final a=i*2*math.pi/sides;
      base.add(V3(x+radius*math.cos(a),y+radius*math.sin(a),z));
      top.add(V3(x+tr*math.cos(a),y+tr*math.sin(a),z+height));
    }
    face(top,c,id:id,layer:layer);
    for(var i=0;i<sides;i++){final j=(i+1)%sides;face([base[i],base[j],top[j],top[i]],c,id:id,layer:layer);}
  }
  /// Hollow container, including rim, interior and base. Open tops remain open.
  void vessel(double x,double y,double z,double radius,double height,Color c,Color inside,{String? id,double wall=.045,int sides=24}){
    final outer=<V3>[],inner=<V3>[],base=<V3>[],bottom=<V3>[];
    for(var i=0;i<sides;i++){final a=i*2*math.pi/sides,dx=math.cos(a),dy=math.sin(a);
      outer.add(V3(x+radius*dx,y+radius*dy,z+height));
      inner.add(V3(x+(radius-wall)*dx,y+(radius-wall)*dy,z+height));
      base.add(V3(x+radius*dx,y+radius*dy,z));
      bottom.add(V3(x+(radius-wall)*dx,y+(radius-wall)*dy,z+wall));
    }
    face(bottom,inside,id:id);
    for(var i=0;i<sides;i++){final j=(i+1)%sides;
      face([base[i],base[j],outer[j],outer[i]],c,id:id);
      face([outer[i],outer[j],inner[j],inner[i]],c,id:id);
      face([bottom[j],bottom[i],inner[i],inner[j]],inside,id:id);
    }
  }
}
class ProjectedFace{
  final Path path;
  final Color color;
  final String? wordId;
  final double depth;
  late final Rect bounds=path.getBounds();
  final int layer;
  ProjectedFace(this.path,this.color,this.wordId,this.depth,this.layer);
}
/// Immutable projected geometry; cached once per world rather than rebuilt
/// during selection, animation or pan/zoom.
class MeshWorld {
  static const canvasSize=Size(800,780);
  final List<ProjectedFace> faces;
  final Set<String> ids;
  MeshWorld._(this.faces,this.ids);
  factory MeshWorld(List<MeshFace> mesh){
    const camera=V3(1,1,1),light=V3(-.4,.65,1.8);
    Offset raw(V3 v)=>Offset((v.x-v.y)*.8660254,(v.x+v.y)*.5-v.z);
    final points=mesh.expand((f)=>f.vertices).map(raw);
    var bounds=Rect.fromPoints(points.first,points.first);
    for(final p in points){bounds=bounds.expandToInclude(Rect.fromPoints(p,p));}
    final scale=math.min(724/bounds.width,704/bounds.height);
    Offset screen(V3 v){final p=raw(v);return Offset(400+(p.dx-bounds.center.dx)*scale,382+(p.dy-bounds.center.dy)*scale);}
    final rendered=<ProjectedFace>[];
    for(final f in mesh){
      final n=(f.vertices[1]-f.vertices[0]).cross(f.vertices[2]-f.vertices[0]).normal;
      if(n.dot(camera)<=.0001)continue;
      final p=Path()..addPolygon(f.vertices.map(screen).toList(growable:false),true);
      final illumination=.74+.26*math.max(0.0,n.dot(light.normal));
      final col=Color.lerp(const Color(0xff29434e),f.color,illumination)!;
      final depth=f.vertices.map((v)=>v.dot(camera)).reduce((a,b)=>a+b)/f.vertices.length;
      rendered.add(ProjectedFace(p,col,f.wordId,depth,f.layer));
    }
    rendered.sort((a,b){final layer=a.layer.compareTo(b.layer);return layer==0?a.depth.compareTo(b.depth):layer;});
    return MeshWorld._(List.unmodifiable(rendered),Set.unmodifiable(rendered.map((f)=>f.wordId).whereType<String>()));
  }
  /// Pick the foremost painted face. Noninteractive geometry occludes
  /// objects behind it, matching the visible image exactly.
  String? pick(Offset p){
    for(final f in faces.reversed){if(f.bounds.contains(p)&&f.path.contains(p))return f.wordId;}
    return null;
  }
  /// Find a verified visible point for accessibility, recall eligibility and tests.
  Offset? visiblePoint(String id){
    for(final f in faces.reversed.where((f)=>f.wordId==id)){
      final b=f.bounds;
      for(final fx in [.5,.25,.75]){for(final fy in [.5,.25,.75]){
        final p=Offset(b.left+b.width*fx,b.top+b.height*fy);
        if(f.path.contains(p)&&pick(p)==id)return p;
      }}
    }
    return null;
  }
  late final Set<String> visibleIds=Set.unmodifiable(ids.where((id)=>visiblePoint(id)!=null));
  Rect? boundsOf(String id){
    Rect? result;
    for(final f in faces.where((f)=>f.wordId==id)){result=result?.expandToInclude(f.path.getBounds())??f.path.getBounds();}
    return result;
  }
}
class WorldMeshPainter extends CustomPainter{
  final MeshWorld world;
  final String? selected;
  final double pulse;
  const WorldMeshPainter(this.world,{this.selected,this.pulse=0});
  @override void paint(Canvas canvas,Size size){
    canvas.save();canvas.scale(size.width/MeshWorld.canvasSize.width,size.height/MeshWorld.canvasSize.height);
    final fill=Paint()..isAntiAlias=true;
    final seam=Paint()..style=PaintingStyle.stroke..strokeWidth=.55..color=const Color(0x2331474b)..strokeJoin=StrokeJoin.round;
    // Soft contact shadow below the entire diorama.
    final shadow=Rect.fromLTWH(66,594,667,138);
    canvas.drawOval(shadow,Paint()..shader=const RadialGradient(colors:[Color(0x35415b69),Color(0x00415b69)]).createShader(shadow));
    for(final f in world.faces){
      final active=f.wordId!=null&&f.wordId==selected;
      fill.color=active?Color.lerp(f.color,const Color(0xffffda86),.23+.13*pulse)!:f.color;
      canvas.drawPath(f.path,fill);
      canvas.drawPath(f.path,seam);
      if(active){canvas.drawPath(f.path,Paint()..color=const Color(0xb0ffda86)..style=PaintingStyle.stroke..strokeWidth=1.3);}
    }
    canvas.restore();
  }
  @override bool shouldRepaint(covariant WorldMeshPainter old)=>old.world!=world||old.selected!=selected||old.pulse!=pulse;
}
