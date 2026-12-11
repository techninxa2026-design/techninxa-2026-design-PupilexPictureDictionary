import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'mesh_world.dart';

/// Authored study geometry for garden objects. Action vocabulary remains
/// separate until its own accurate animated models have been reviewed.
const gardenMeshIds=<String>{
 't027_01','t027_02','t027_03','t027_04','t027_05','t027_06','t027_07',
 't027_08','t027_09','t027_010','t027_011','t027_012','t027_013','t027_014',
 't027_015','t027_016','t027_017','t027_018','t027_019','t027_020','t027_021',
};
final _cache=<String,List<MeshFace>>{};
List<MeshFace> gardenMeshFaces(String id)=>gardenMeshIds.contains(id)
  ?_cache.putIfAbsent(id,()=>List.unmodifiable(_build(id).faces)):const [];
const _leaf=Color(0xff4b854e),_lightLeaf=Color(0xff83aa58),_soil=Color(0xff8d6349),
 _wood=Color(0xffbc986e),_steel=Color(0xffb5c5ca),_dark=Color(0xff3b4b53),
 _red=Color(0xffd16a50),_blue=Color(0xff659bbb),_cream=Color(0xfff1e5ca),
 _yellow=Color(0xffeec55d),_teal=Color(0xff429c93);

void _rod(MeshBuilder b,String id,V3 a,V3 z,double radius,Color color,{int sides=10}){
 final axis=(z-a).normal;
 final u=axis.cross(axis.z.abs()>.8?const V3(1,0,0):const V3(0,0,1)).normal;
 final v=axis.cross(u).normal;
 List<V3> ring(V3 p)=>[for(var i=0;i<sides;i++)V3(
   p.x+radius*(u.x*math.cos(i*2*math.pi/sides)+v.x*math.sin(i*2*math.pi/sides)),
   p.y+radius*(u.y*math.cos(i*2*math.pi/sides)+v.y*math.sin(i*2*math.pi/sides)),
   p.z+radius*(u.z*math.cos(i*2*math.pi/sides)+v.z*math.sin(i*2*math.pi/sides)))];
 final p=ring(a),q=ring(z);
 b.face(p.reversed.toList(),color,id:id);b.face(q,color,id:id);
 for(var i=0;i<sides;i++){
   final j=(i+1)%sides;b.face([p[i],p[j],q[j],q[i]],color,id:id);
 }
}
void _ball(MeshBuilder b,String id,double x,double y,double z,double rx,double ry,double h,Color color){
 const sides=12;
 final rings=[for(var j=0;j<=8;j++)[for(var i=0;i<sides;i++)
   V3(x+rx*math.max(.02,math.sin(j*math.pi/8))*math.cos(i*2*math.pi/sides),
     y+ry*math.max(.02,math.sin(j*math.pi/8))*math.sin(i*2*math.pi/sides),
     z+h*(1-math.cos(j*math.pi/8))/2)]];
 b.face(rings.first.reversed.toList(),color,id:id);b.face(rings.last,color,id:id);
 for(var j=0;j<8;j++){
   for(var i=0;i<sides;i++){
     final k=(i+1)%sides;b.face([rings[j][i],rings[j][k],rings[j+1][k],rings[j+1][i]],color,id:id);
   }
 }
}
void _arc(MeshBuilder b,String id,double x,double y,double z,double radius,Color color,{double thickness=.045}){
 for(var i=0;i<18;i++){
   final a=i*math.pi/18,d=(i+1)*math.pi/18;
   _rod(b,id,V3(x+radius*math.cos(a),y,z+radius*math.sin(a)),
     V3(x+radius*math.cos(d),y,z+radius*math.sin(d)),thickness,color);
 }
}
void _pot(MeshBuilder b,String id,double x,double y,double z,{double radius=.48,double height=.60}){
 b.vessel(x,y,z,radius,height,_red,_soil,id:id,wall:.055);
 b.vessel(x,y,z+height-.08,radius+.045,.12,_red,_soil,id:id,wall:.055);
}
void _flower(MeshBuilder b,String id,double x,double y,double z,{double height=1.10,Color petals=_yellow}){
 _rod(b,id,V3(x,y,z),V3(x,y,z+height),.035,_leaf);
 for(final sign in [-1,1]){
   _ball(b,id,x+sign*.18,y,z+height*.38,.24,.08,.13,_lightLeaf);
 }
 for(var i=0;i<8;i++){
   final a=i*math.pi/4;
   _ball(b,id,x+.22*math.cos(a),y+.22*math.sin(a),z+height-.02,.15,.15,.13,petals);
 }
 b.cylinder(x,y,z+height,.14,.11,_soil,id:id,sides:16);
}
void _chair(MeshBuilder b,String id,double x,double y){
 for(final dx in [-.28,.28]){
   for(final dy in [-.28,.28]){
     _rod(b,id,V3(x+dx,y+dy,0),V3(x+dx,y+dy,.65),.035,_steel);
   }
 }
 for(var i=0;i<5;i++){
   b.box(x-.32,y-.32+i*.13,.65,.64,.105,.065,_wood,id:id);
   b.box(x-.32,y+.29,.78+i*.12,.64,.06,.10,_wood,id:id);
 }
 _rod(b,id,V3(x-.29,y+.30,.65),V3(x-.29,y+.30,1.38),.045,_steel);
 _rod(b,id,V3(x+.29,y+.30,.65),V3(x+.29,y+.30,1.38),.045,_steel);
}
void _blade(MeshBuilder b,String id,double width,double length,double start){
 final p=[V3(-width/2,-.05,start),V3(width/2,-.05,start),V3(width*.38,-.16,start-length*.72),V3(0,-.26,start-length),V3(-width*.38,-.16,start-length*.72)];
 b.face(p,_steel,id:id);b.face(p.reversed.toList(),_steel,id:id);
 _rod(b,id,V3(0,0,start-.25),V3(0,0,start+.12),.055,_dark);
}
MeshBuilder _build(String id){
 final b=MeshBuilder();
 switch(id){
 case 't027_01': // clipped hedge on a soil strip
   b.box(-1.20,-.44,0,2.40,.88,.14,_soil,id:id);
   for(var i=0;i<7;i++){
     final x=-1.02+i*.34;
     _ball(b,id,x,0,.12,.33,.45,1.04,i.isEven?_leaf:_lightLeaf);
   }
   break;
 case 't027_02': // fabric hammock suspended between posts
   for(final x in [-1.15,1.15]){
     b.box(x-.09,-.09,0,.18,.18,1.55,_wood,id:id);
     b.box(x-.34,-.27,0,.68,.54,.12,_soil,id:id);
   }
   for(var i=0;i<18;i++){
     V3 p(int j,double y){final t=j/18;return V3(-1.05+2.1*t,y*math.sin(math.pi*t),1.40-.74*math.sin(math.pi*t));}
     final color=i%3==0?_cream:_blue;
     final q=[p(i,-.43),p(i+1,-.43),p(i+1,.43),p(i,.43)];
     b.face(q,color,id:id);b.face(q.reversed.toList(),color,id:id);
   }
   break;
 case 't027_03': // lidded outdoor trash can
   b.cylinder(0,0,0,.50,1.13,_dark,id:id,topRadius:.58);
   for(var i=0;i<16;i++){
     final a=i*math.pi/8;b.cylinder(.51*math.cos(a),.51*math.sin(a),.12,.038,.94,_steel,id:id,sides:6);
   }
   b.cylinder(0,0,1.13,.62,.10,_steel,id:id,topRadius:.49);
   _arc(b,id,0,0,1.23,.19,_dark);
   break;
 case 't027_04': // hand-held leaf blower with tapered nozzle
   _ball(b,id,-.34,0,.15,.47,.32,.65,_red);
   _arc(b,id,-.35,0,.77,.25,_dark);
   _rod(b,id,const V3(-.02,0,.35),const V3(.90,0,.13),.19,_dark,sides:14);
   _rod(b,id,const V3(.90,0,.13),const V3(1.30,0,.08),.11,_steel,sides:12);
   break;
 case 't027_05': // patio table and two matching outdoor chairs
   b.cylinder(0,0,0,.34,.08,_dark,id:id);
   b.cylinder(0,0,.08,.055,.87,_steel,id:id);
   b.cylinder(0,0,.95,.66,.10,_wood,id:id,sides:24);
   _chair(b,id,-1.0,0);_chair(b,id,1.0,0);
   break;
 case 't027_06': // laid stone patio with boundary and steps
   b.box(-1.2,-.88,0,2.4,1.76,.15,_soil,id:id);
   for(var y=0;y<4;y++){
     for(var x=0;x<6;x++){
       b.box(-1.18+x*.40,-.86+y*.43,.15,.38,.41,.11,(x+y).isEven?_cream:_steel,id:id);
     }
   }
   b.box(-.60,.88,0,1.20,.35,.12,_steel,id:id);
   break;
 case 't027_07': // kettle barbecue with tripod and grate
   for(final p in [const V3(-.43,-.30,0),const V3(.43,-.30,0),const V3(0,.47,0)]){
     _rod(b,id,p,const V3(0,0,.87),.05,_steel);
   }
   b.vessel(0,0,.83,.63,.40,_dark,_steel,id:id,wall:.06);
   for(var i=0;i<9;i++){
     final x=-.48+i*.12,y=math.sqrt(.52*.52-x*x);
     _rod(b,id,V3(x,-y,1.21),V3(x,y,1.21),.018,_steel);
   }
   _ball(b,id,0,0,1.22,.63,.63,.36,_red);
   _arc(b,id,0,0,1.57,.14,_dark);
   break;
 case 't027_08': // oscillating sprinkler and water jets
   b.box(-.75,-.23,0,1.50,.46,.09,_blue,id:id);
   _rod(b,id,const V3(-.65,0,.15),const V3(.65,0,.15),.065,_steel);
   for(var i=0;i<7;i++){
     final x=-.55+i*.18;
     for(var j=0;j<8;j++){
       V3 p(int k){final t=k/8;return V3(x,t*.76,.21+.76*math.sin(t*math.pi));}
       _rod(b,id,p(j),p(j+1),.014,_blue,sides:6);
     }
   }
   break;
 case 't027_09': // coiled hose with brass nozzle
   for(var j=0;j<3;j++){
     for(var i=0;i<28;i++){
       V3 p(int k){final a=k*2*math.pi/28;return V3(.61*math.cos(a),.61*math.sin(a),.10+j*.12+.12*k/28);}
       _rod(b,id,p(i),p(i+1),.065,_leaf);
     }
   }
   _rod(b,id,const V3(.61,0,.46),const V3(1.10,.25,.15),.065,_leaf);
   _rod(b,id,const V3(1.10,.25,.15),const V3(1.30,.33,.15),.09,_yellow);
   break;
 case 't027_010': // wooden compost bin and organic material
   for(var i=0;i<5;i++){
     final z=i*.19;
     b.box(-.65,-.60,z,1.30,.09,.15,_wood,id:id);
     b.box(-.65,.51,z,1.30,.09,.15,_wood,id:id);
     b.box(-.65,-.51,z,.09,1.02,.15,_wood,id:id);
     b.box(.56,-.51,z,.09,1.02,.15,_wood,id:id);
   }
   _ball(b,id,0,0,.10,.55,.51,.95,_soil);
   for(var i=0;i<7;i++){
     _ball(b,id,.34*math.cos(i),.30*math.sin(i),.84,.15,.12,.13,i.isEven?_leaf:_yellow);
   }
   break;
 case 't027_011': // fan rake
   _rod(b,id,const V3(0,0,.54),const V3(0,0,2.03),.045,_wood);
   for(var i=0;i<13;i++){
     final x=-.60+i*.10;_rod(b,id,const V3(0,0,.57),V3(x,0,.07),.022,_steel,sides:6);
     _rod(b,id,V3(x,0,.07),V3(x,.12,0),.022,_steel,sides:6);
   }
   break;
 case 't027_012': // compact bypass pruning clippers
   for(final sign in [-1,1]){
     _rod(b,id,V3(sign*.33,0,0),const V3(0,0,.66),.085,_red);
   }
   b.cylinder(0,0,.64,.14,.10,_steel,id:id);
   b.face([const V3(0,-.05,.70),const V3(.36,-.05,1.03),const V3(.14,-.05,1.27),const V3(-.10,-.05,.87)],_steel,id:id);
   b.face([const V3(-.10,-.05,.87),const V3(.14,-.05,1.27),const V3(.36,-.05,1.03),const V3(0,-.05,.70)],_steel,id:id);
   _rod(b,id,const V3(0,0,.70),const V3(-.23,0,1.06),.075,_dark);
   break;
 case 't027_013': // long-handled shovel
   _rod(b,id,const V3(0,0,.56),const V3(0,0,1.98),.055,_wood);
   _arc(b,id,0,0,1.94,.16,_dark);
   _blade(b,id,.62,.62,.64);
   break;
 case 't027_014': // short garden trowel
   _rod(b,id,const V3(0,0,.48),const V3(0,0,1.01),.095,_wood);
   _blade(b,id,.38,.50,.52);
   break;
 case 't027_015': // two-handed hedge shears
   for(final sign in [-1,1]){
     _rod(b,id,V3(sign*.37,0,0),const V3(0,0,.80),.065,_wood);
     _rod(b,id,const V3(0,0,.80),V3(sign*.24,0,1.58),.055,_steel);
     b.box(sign*.24-.045,-.035,1.40,.09,.07,.19,_steel,id:id);
   }
   b.cylinder(0,0,.78,.12,.09,_dark,id:id);
   break;
 case 't027_016': // single-wheel wheelbarrow
   b.box(-.50,-.43,.48,1.06,.86,.10,_steel,id:id);
   for(final y in [-.43,.37]){
     b.box(-.50,y,.58,1.06,.06,.36,_red,id:id);
     _rod(b,id,V3(-.45,y,.47),V3(-1.15,y,.75),.055,_wood);
     _rod(b,id,V3(-.32,y,.47),V3(-.52,y,0),.045,_steel);
   }
   b.box(.50,-.37,.58,.06,.74,.36,_red,id:id);
   b.box(-.50,-.37,.58,.06,.74,.36,_red,id:id);
   _rod(b,id,const V3(.65,-.15,.30),const V3(.65,.15,.30),.29,_dark,sides:24);
   _rod(b,id,const V3(.65,-.18,.30),const V3(.65,.18,.30),.09,_steel);
   break;
 case 't027_017': // watering can, open fill and long spout
   b.vessel(0,0,0,.48,.71,_teal,_steel,id:id,wall:.065);
   _rod(b,id,const V3(.40,0,.26),const V3(1.13,0,.92),.095,_teal);
   _rod(b,id,const V3(1.13,0,.92),const V3(1.24,0,1.02),.18,_steel,sides:16);
   _arc(b,id,-.37,0,.38,.36,_teal,thickness:.055);
   break;
 case 't027_018':_pot(b,id,0,0,0);break;
 case 't027_019':
   _pot(b,id,0,0,0,radius:.35,height:.38);
   _flower(b,id,0,0,.36,height:1.22);
   _flower(b,id,.18,.10,.36,height:.85,petals:_red);
   break;
 case 't027_020': // round leafy bush, branches and clustered leaves
   b.cylinder(0,0,0,.14,.45,_soil,id:id);
   for(var i=0;i<10;i++){
     final a=i*math.pi*2/10;
     _ball(b,id,.37*math.cos(a),.37*math.sin(a),.25+(i%3)*.19,.35,.34,.80,i.isEven?_leaf:_lightLeaf);
   }
   _ball(b,id,0,0,.72,.46,.43,.77,_leaf);
   break;
 case 't027_021': // a lawn with turf and individual grass blades
   b.box(-1,-.78,0,2,1.56,.16,_soil,id:id);
   b.box(-1,-.78,.16,2,1.56,.05,_leaf,id:id);
   for(var i=0;i<99;i++){
     final x=-.96+(i%11)*.19,y=-.73+(i~/11)*.18,h=.11+(i%4)*.035;
     final p=[V3(x-.02,y,.20),V3(x+.02,y,.20),V3(x+.045,y+.02,.20+h)];
     b.face(p,i.isEven?_leaf:_lightLeaf,id:id);
     b.face(p.reversed.toList(),i.isEven?_leaf:_lightLeaf,id:id);
   }
   break;
 }
 return b;
}
