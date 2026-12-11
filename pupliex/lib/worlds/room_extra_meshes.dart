import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'mesh_world.dart';

/// Standalone room study objects complement the existing interactive worlds.
const kitchenExtraIds=<String>{'t028_05','t028_021'};
const diningExtraIds=<String>{
 't029_03','t029_05','t029_06','t029_010','t029_011','t029_012',
 't029_013','t029_018','t029_019','t029_023','t029_027',
};
const roomExtraIds=<String>{...kitchenExtraIds,...diningExtraIds};
List<MeshFace> roomExtraFaces(String id)=>roomExtraIds.contains(id)
 ?studyGeometryCache.putIfAbsent(id,()=>List.unmodifiable(_build(id).faces)):const [];
const _steel=Color(0xffa9bfc6),_ink=Color(0xff40535d),_cream=Color(0xfff2e8d7),
 _teal=Color(0xff528e89),_blue=Color(0xff679bbb),_wood=Color(0xffab815c),
 _gold=Color(0xffdfbb71),_red=Color(0xffc97860),_white=Color(0xfffaf7f0);

void _rod(MeshBuilder b,String id,V3 a,V3 c,double radius,Color color){
 final axis=(c-a).normal;
 if(axis.dot(axis)==0)return;
 final u=axis.cross(axis.z.abs()>.8?const V3(1,0,0):const V3(0,0,1)).normal;
 final v=axis.cross(u).normal;
 List<V3> ring(V3 p)=>[for(var i=0;i<12;i++)V3(
 p.x+radius*(u.x*math.cos(i*math.pi/6)+v.x*math.sin(i*math.pi/6)),
 p.y+radius*(u.y*math.cos(i*math.pi/6)+v.y*math.sin(i*math.pi/6)),
 p.z+radius*(u.z*math.cos(i*math.pi/6)+v.z*math.sin(i*math.pi/6)))];
 final lo=ring(a),hi=ring(c);
 b.face(lo.reversed.toList(),color,id:id);b.face(hi,color,id:id);
 for(var i=0;i<12;i++){final j=(i+1)%12;b.face([lo[i],lo[j],hi[j],hi[i]],color,id:id);}
}
void _bowl(MeshBuilder b,String id,double x,double y,double z,double rx,double ry,double h,Color color,{double wall=.045}){
 const n=32;
 final outer=[for(var j=0;j<=6;j++)[for(var i=0;i<n;i++)V3(
 x+rx*(.36+.64*math.sin(j*math.pi/12))*math.cos(i*2*math.pi/n),
 y+ry*(.36+.64*math.sin(j*math.pi/12))*math.sin(i*2*math.pi/n),z+h*j/6)]];
 final inner=[for(var j=0;j<=6;j++)[for(var i=0;i<n;i++)V3(
 x+(rx-wall)*(.36+.64*math.sin(j*math.pi/12))*math.cos(i*2*math.pi/n),
 y+(ry-wall)*(.36+.64*math.sin(j*math.pi/12))*math.sin(i*2*math.pi/n),z+wall+(h-wall)*j/6)]];
 b.face(outer.first.reversed.toList(),color,id:id);
 b.face(inner.first,color,id:id);
 for(var i=0;i<n;i++){
  final k=(i+1)%n;
  b.face([outer.last[i],outer.last[k],inner.last[k],inner.last[i]],color,id:id);
  for(var j=0;j<6;j++){
   b.face([outer[j][i],outer[j][k],outer[j+1][k],outer[j+1][i]],color,id:id);
   b.face([inner[j][k],inner[j][i],inner[j+1][i],inner[j+1][k]],color,id:id);
  }
 }
}
void _handle(MeshBuilder b,String id,double x,double y,double z,double rx,double rz,Color c){
 for(var i=0;i<18;i++){
  V3 p(int i){final a=-math.pi/2+i*math.pi/18;return V3(x+rx*math.cos(a),y,z+rz*math.sin(a));}
  _rod(b,id,p(i),p(i+1),.049,c);
 }
}
void _table(MeshBuilder b,String id){
 for(final x in [-.82,.82])for(final y in [-.58,.58])b.box(x-.045,y-.045,0,.09,.09,.83,_wood,id:id);
 b.box(-1,-.76,.83,2,1.52,.11,_wood,id:id);
}
MeshBuilder _build(String id){
 final b=MeshBuilder();
 switch(id){
 case 't028_05':
  // Cutaway under-sink unit, cylindrical disposal, drain connection and outlet pipe.
  b.box(-1.08,-.60,1.62,.65,1.20,.10,_cream,id:id);
  b.box(.43,-.60,1.62,.65,1.20,.10,_cream,id:id);
  b.box(-.43,-.60,1.62,.86,.18,.10,_cream,id:id);
  b.box(-.43,.42,1.62,.86,.18,.10,_cream,id:id);
  _bowl(b,id,0,0,1.35,.44,.45,.36,_steel);
  _rod(b,id,const V3(0,0,1.35),const V3(0,0,1.18),.13,_steel);
  b.cylinder(0,0,.49,.34,.69,_ink,id:id,sides:24,topRadius:.28);
  b.cylinder(0,0,1.18,.31,.12,_steel,id:id,sides:24);
  b.cylinder(0,0,.45,.30,.08,_teal,id:id,sides:24);
  _rod(b,id,const V3(.30,0,.86),const V3(.68,0,.86),.09,_steel);
  _rod(b,id,const V3(.68,0,.86),const V3(.68,0,.44),.09,_steel);
  _rod(b,id,const V3(.68,0,.44),const V3(.94,0,.44),.09,_steel);
  b.box(-.12,.33,.70,.24,.075,.19,_cream,id:id);break;
 case 't028_021':
  // Open broiler compartment with top heating element and rack.
  b.box(-.80,-.59,0,1.60,1.18,.15,_steel,id:id);
  b.box(-.80,-.59,.15,.16,1.18,1.25,_cream,id:id);
  b.box(.64,-.59,.15,.16,1.18,1.25,_cream,id:id);
  b.box(-.64,-.59,.15,1.28,.11,1.25,_ink,id:id);
  b.box(-.80,-.59,1.40,1.60,1.18,.18,_steel,id:id);
  for(var i=0;i<6;i++){
   final x=-.48+i*.19;
   _rod(b,id,V3(x,-.39,1.32),V3(x,.39,1.32),.034,_red);
   if(i<5)_rod(b,id,V3(x,i.isEven ? .39 : -.39,1.32),V3(x+.19,i.isEven ? .39 : -.39,1.32),.034,_red);
  }
  for(var i=0;i<11;i++)_rod(b,id,V3(-.57+i*.11,-.40,.78),V3(-.57+i*.11,.46,.78),.014,_steel);
  b.box(-.62,.57,.12,1.24,.72,.09,_ink,id:id);
  b.box(-.51,.67,.21,1.02,.52,.025,_blue,id:id);
  b.box(-.40,1.20,.22,.80,.075,.09,_steel,id:id);break;
 case 't029_03':
  _bowl(b,id,0,0,.10,1.12,.63,.15,_white);
  _bowl(b,id,0,0,.265,1.02,.54,.065,_teal,wall:.026);break;
 case 't029_05':
  b.box(-.37,-.37,1.65,.74,.74,.12,_cream,id:id);
  for(final x in [-.24,.24])_rod(b,id,V3(x,0,1.65),V3(x,0,1.18),.027,_steel);
  b.cylinder(0,0,.85,.67,.33,_teal,id:id,sides:32,topRadius:.30);
  b.cylinder(0,0,.82,.60,.06,_gold,id:id,sides:32);
  b.cylinder(0,0,.66,.16,.16,_white,id:id,sides:20);break;
 case 't029_06':
  _bowl(b,id,0,0,.12,.69,.69,.44,_cream);
  for(final x in [-.74,.74])b.box(x-.17,-.12,.39,.34,.24,.12,_teal,id:id);
  b.cylinder(0,0,.56,.68,.10,_teal,id:id,sides:32,topRadius:.54);
  b.cylinder(0,0,.66,.13,.12,_gold,id:id,sides:16);break;
 case 't029_010':
  b.box(-1.04,-.64,.08,2.08,1.28,.09,_wood,id:id);
  for(final x in [-1.04,.94])b.box(x,-.64,.17,.10,1.28,.14,_wood,id:id);
  for(final y in [-.64,.54])b.box(-.94,y,.17,1.88,.10,.14,_wood,id:id);
  for(final x in [-1.16,1.16]){
   for(final y in [-.24,.24])_rod(b,id,V3(x*.84,y,.23),V3(x,y,.23),.05,_steel);
   _rod(b,id,V3(x,-.24,.23),V3(x,.24,.23),.05,_steel);
  }break;
 case 't029_011':
  _bowl(b,id,0,0,.10,.49,.49,.67,_teal);
  b.cylinder(0,0,.77,.48,.095,_teal,id:id,sides:32,topRadius:.35);
  b.cylinder(0,0,.865,.095,.11,_gold,id:id,sides:16);
  _handle(b,id,.43,0,.46,.34,.27,_teal);
  _rod(b,id,const V3(-.39,0,.30),const V3(-.69,0,.56),.12,_teal);
  _rod(b,id,const V3(-.69,0,.56),const V3(-.92,0,.82),.075,_teal);break;
 case 't029_012':
  _bowl(b,id,0,0,.10,.47,.43,.42,_cream);
  b.cylinder(0,0,.52,.47,.10,_blue,id:id,sides:28,topRadius:.35);
  b.cylinder(0,0,.62,.11,.12,_gold,id:id,sides:16);
  for(final x in [-.49,.49])b.box(x-.10,-.10,.32,.20,.20,.09,_blue,id:id);break;
 case 't029_013':
  _bowl(b,id,0,0,.10,.39,.31,.60,_cream);
  _handle(b,id,.34,0,.42,.27,.22,_teal);
  b.face([const V3(-.32,-.15,.66),const V3(-.60,0,.72),const V3(-.32,.15,.66),const V3(-.28,0,.57)],_cream,id:id);break;
 case 't029_018':
  _table(b,id);
  b.box(-1.05,-.80,.94,2.10,1.60,.035,_blue,id:id);
  for(final s in [-1.0,1.0]){
   for(var i=0;i<12;i++){
    final x=-1.05+i*.175;
    final a=.60+(i.isEven ? .04 : 0),c=.60+(i.isEven?0:.04);
    b.face([V3(x,s*.80,.94),V3(x+.175,s*.80,.94),V3(x+.175,s*.83,c),V3(x,s*.83,a)],_blue,id:id);
   }
   b.face([V3(s*1.05,-.80,.94),V3(s*1.05,.80,.94),V3(s*1.08,.80,.60),V3(s*1.08,-.80,.60)],_blue,id:id);
  }break;
 case 't029_019':
  // Folded cloth napkin with layered triangular folds and stitched edging.
  b.box(-.85,-.58,.08,1.70,1.16,.045,_teal,id:id);
  b.face([const V3(-.85,-.58,.125),const V3(.85,-.58,.125),const V3(-.85,.58,.125)],_cream,id:id);
  b.face([const V3(.85,-.58,.125),const V3(.85,.58,.17),const V3(-.85,.58,.125)],_blue,id:id);
  for(var i=0;i<12;i++)b.box(-.79+i*.13,-.54,.128,.075,.018,.008,_white,id:id);break;
 case 't029_023':
  _bowl(b,id,-.56,0,.08,.49,.32,.14,_steel,wall:.027);
  b.box(-.08,-.065,.12,1.17,.13,.045,_steel,id:id);
  b.cylinder(1.09,0,.12,.085,.045,_steel,id:id,sides:16);break;
 case 't029_027':
  _bowl(b,id,0,0,.07,.70,.70,.12,_white,wall:.03);
  b.vessel(0,0,.19,.37,.57,_cream,_white,id:id,wall:.055,sides:32);
  _handle(b,id,.34,0,.47,.28,.21,_cream);break;
 }
 return b;
}
