import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'mesh_world.dart';

/// Original study-only objects for the hair-care collection.
const hairToolMeshIds = <String>{'t017_018', 't017_019', 't017_020', 't017_021'};
const _teal = Color(0xff398c86), _dark = Color(0xff354750),
    _steel = Color(0xffbacbd0), _wood = Color(0xffbe8964),
    _pink = Color(0xffdc8093), _gold = Color(0xffedbd65);

List<MeshFace> hairToolFaces(String id) => hairToolMeshIds.contains(id)
    ? studyGeometryCache.putIfAbsent(id, () => List.unmodifiable(_build(id).faces))
    : const [];

/// Extrude a convex outline counterclockwise in the xy plane.
void _plate(MeshBuilder b, String id, List<V3> outline, double z, double h, Color c) {
  final low = outline.map((p) => V3(p.x,p.y,z)).toList();
  final high = outline.map((p) => V3(p.x,p.y,z+h)).toList();
  b.face(low.reversed.toList(),c,id:id);
  b.face(high,c,id:id);
  for(var i=0;i<low.length;i++){
    final j=(i+1)%low.length;
    b.face([low[i],low[j],high[j],high[i]],c,id:id);
  }
}

void _oval(MeshBuilder b,String id,double x,double y,double rx,double ry,double z,double h,Color c){
  _plate(b,id,[for(var i=0;i<24;i++) V3(x+rx*math.cos(i*math.pi/12),y+ry*math.sin(i*math.pi/12),0)],z,h,c);
}

/// A genuinely open elliptical finger grip, not a solid disc.
void _ring(MeshBuilder b,String id,double x,double y,double rx,double ry,double z,double h,Color c){
  const n=24;
  List<V3> circle(double scale,double height)=>[for(var i=0;i<n;i++) V3(
    x+rx*scale*math.cos(i*2*math.pi/n),y+ry*scale*math.sin(i*2*math.pi/n),height)];
  final a=circle(1,z),q=circle(1,z+h),u=circle(.67,z),v=circle(.67,z+h);
  for(var i=0;i<n;i++){
    final j=(i+1)%n;
    b.face([a[i],a[j],q[j],q[i]],c,id:id);
    b.face([q[i],q[j],v[j],v[i]],c,id:id);
    b.face([u[j],u[i],v[i],v[j]],c,id:id);
    b.face([a[j],a[i],u[i],u[j]],c,id:id);
  }
}

/// Horizontal tapered tube with a dark outlet facing the viewer.
void _barrel(MeshBuilder b,String id,double x0,double x1,double z,double r0,double r1,Color c){
  const n=24;
  List<V3> ring(double x,double radius)=>[for(var i=0;i<n;i++) V3(
    x,radius*math.cos(i*2*math.pi/n),z+radius*math.sin(i*2*math.pi/n))];
  final a=ring(x0,r0),q=ring(x1,r1);
  b.face(a.reversed.toList(),c,id:id);
  b.face(q,c,id:id);
  for(var i=0;i<n;i++){
    final j=(i+1)%n;
    b.face([a[i],a[j],q[j],q[i]],c,id:id);
  }
}

MeshBuilder _build(String id){
  final b=MeshBuilder();
  switch(id){
    case 't017_018':
      // Paddle brush, molded handle, cushion and individually raised bristles.
      _oval(b,id,-.68,0,.79,.16,0,.16,_wood);
      _oval(b,id,.43,0,.72,.51,0,.20,_wood);
      _oval(b,id,.43,0,.63,.43,.20,.06,_dark);
      for(var i=-3;i<=3;i++){
        for(var j=-2;j<=2;j++){
          if(i*i/10+j*j/5>1)continue;
          final x=.43+i*.17,y=j*.16;
          b.cylinder(x,y,.26,.026,.23,_dark,id:id,sides:8);
          b.cylinder(x,y,.49,.043,.035,_gold,id:id,sides:8);
        }
      }
      break;
    case 't017_019':
      // Two open finger loops, crossing tapering blades and raised pivot.
      _ring(b,id,-.81,-.30,.43,.29,.05,.14,_teal);
      _ring(b,id,-.81,.36,.43,.29,.05,.14,_teal);
      _plate(b,id,[const V3(-.65,-.18,0),const V3(.05,-.04,0),const V3(1.18,.62,0),const V3(.18,.23,0),const V3(-.67,.02,0)],.15,.07,_steel);
      _plate(b,id,[const V3(-.67,.16,0),const V3(.18,-.23,0),const V3(1.18,-.62,0),const V3(.05,.04,0),const V3(-.65,.32,0)],.24,.07,_steel);
      b.cylinder(0,0,.31,.12,.035,_dark,id:id,sides:20);
      b.box(-.065,-.014,.345,.13,.028,.012,_steel,id:id);
      break;
    case 't017_020':
      // Handheld dryer: rear intake, body, narrowing nozzle and angled grip.
      _barrel(b,id,-.80,.34,1.24,.44,.39,_teal);
      _barrel(b,id,.34,1.02,1.24,.39,.22,_dark);
      _barrel(b,id,1.02,1.09,1.24,.22,.22,_steel);
      _barrel(b,id,1.09,1.10,1.24,.17,.17,_dark);
      b.box(-.42,-.17,.12,.30,.34,.86,_dark,id:id);
      b.box(-.43,-.19,.17,.32,.38,.13,_teal,id:id);
      b.box(-.36,.17,.69,.16,.03,.13,_pink,id:id);
      for(var i=-2;i<=2;i++){
        b.box(-.815,-.25,1.22+i*.105,.02,.50,.033,_dark,id:id);
      }
      break;
    case 't017_021':
      // Three hollow ribbed rollers, varied diameters and open centers.
      final sizes=[(-.60,-.32,.33,.96,_pink),(.46,-.28,.39,1.14,_teal),(-.03,.52,.29,.79,_gold)];
      for(final (x,y,r,h,c) in sizes){
        _ring(b,id,x,y,r,r,0,h,c);
        for(var i=0;i<16;i++){
          final a=i*math.pi/8;
          b.cylinder(x+r*math.cos(a),y+r*math.sin(a),.04,.023,h-.08,c,id:id,sides:8);
        }
        _ring(b,id,x,y,r+.028,r+.028,h-.07,.09,c);
      }
      break;
  }
  return b;
}
