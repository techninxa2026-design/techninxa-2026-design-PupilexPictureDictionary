import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'mesh_world.dart';

/// Standalone room study objects complement the existing interactive worlds.
const kitchenExtraIds=<String>{'t028_05','t028_021'};
const diningExtraIds=<String>{
 't029_03','t029_05','t029_06','t029_010','t029_011','t029_012',
 't029_013','t029_018','t029_019','t029_023','t029_027',
};
const livingExtraIds=<String>{'t030_03','t030_04','t030_05','t030_010','t030_011','t030_013','t030_022','t030_025'};
const bathExtraIds=<String>{'t031_05','t031_07','t031_09','t031_014'};
const bedExtraIds=<String>{'t032_010','t032_013','t032_014','t032_022','t032_024','t032_026','t032_027'};
const roomExtraIds=<String>{...kitchenExtraIds,...diningExtraIds,...livingExtraIds,...bathExtraIds,...bedExtraIds};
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

 case 't030_03':
  b.box(-1.1,-.13,1.75,2.2,.26,.10,_ink,id:id);
  for(final x in [-.78,0.0,.78]){
   b.cylinder(x,0,1.55,.11,.20,_steel,id:id,sides:16);
   b.cylinder(x,0,1.23,.21,.34,_ink,id:id,sides:24,topRadius:.13);
   b.cylinder(x,0,1.20,.19,.04,_gold,id:id,sides:24);
  }break;
 case 't030_04':
  b.cylinder(0,0,.08,.24,.32,_steel,id:id,sides:24);
  for(var i=0;i<6;i++)b.cylinder(0,0,.10+i*.046,.255,.025,_ink,id:id,sides:24);
  b.cylinder(0,0,.40,.24,.25,_cream,id:id,sides:32,topRadius:.46);
  b.cylinder(0,0,.65,.46,.42,_cream,id:id,sides:32,topRadius:.50);
  b.cylinder(0,0,1.07,.50,.27,_cream,id:id,sides:32,topRadius:.35);
  b.cylinder(0,0,1.34,.35,.10,_cream,id:id,sides:32,topRadius:.06);break;
 case 't030_05':
  // A cutaway room emphasizing its upper horizontal surface.
  b.box(-1,-.75,0,2,1.5,.09,_wood,id:id);
  b.box(-1,-.75,.09,2,.10,1.65,_cream,id:id);
  b.box(-1,-.65,.09,.10,1.40,1.65,_cream,id:id);
  b.box(-1.08,-.80,1.74,2.16,1.60,.13,_teal,id:id);
  b.cylinder(0,0,1.56,.24,.18,_gold,id:id,sides:24);break;
 case 't030_010':
  for(final x in [-.46,0.0,.46])_rod(b,id,V3(x,-.46,.12),V3(x,.46,.12),.12,_wood);
  for(var i=0;i<5;i++){
   final x=-.60+i*.30;
   final h=[.68,1.04,1.40,.98,.61][i];
   final tip=V3(x+.13,0,h);
   for(var j=0;j<12;j++){
    final a=j*math.pi/6,c=(j+1)*math.pi/6;
    b.face([V3(x+.20*math.cos(a),.16*math.sin(a),.18),V3(x+.20*math.cos(c),.16*math.sin(c),.18),tip],i.isEven?_red:_gold,id:id);
   }
  }break;
 case 't030_011':
  for(final x in [-.91,.91])b.box(x-.035,-.22,.05,.07,.44,.10,_ink,id:id);
  for(final x in [-.93,.93])b.box(x-.035,0,.13,.07,.07,1.30,_steel,id:id);
  for(final z in [.13,1.43])b.box(-.93,0,z,1.93,.07,.07,_steel,id:id);
  for(var i=0;i<19;i++)b.box(-.88+i*.10,.02,.20,.018,.018,1.23,_ink,id:id);
  for(var i=0;i<13;i++)b.box(-.88,.015,.20+i*.10,1.80,.018,.018,_ink,id:id);break;
 case 't030_013':
  b.box(-1.15,-.42,0,2.30,.84,.12,_wood,id:id);
  b.box(-1.15,-.42,.12,2.30,.08,1.68,_wood,id:id);
  for(final x in [-1.15,-.42,.34,1.06])b.box(x,-.34,.12,.09,.76,1.68,_wood,id:id);
  for(final z in [.65,1.25,1.75])b.box(-1.06,-.34,z,2.12,.76,.09,_wood,id:id);
  for(final x in [-1.02,.38]){
   b.box(x,.40,.14,.65,.06,.48,_cream,id:id);
   b.box(x+.25,.46,.35,.14,.055,.045,_steel,id:id);
  }
  for(var i=0;i<5;i++)b.box(-.98+i*.105,-.15,.74,.085,.28,.41,i.isEven?_blue:_teal,id:id);break;
 case 't030_022':
  b.box(-.65,-.38,.08,1.30,.76,.09,_wood,id:id);
  for(final x in [-.65,.58])b.box(x,-.38,.17,.07,.76,.46,_wood,id:id);
  for(final y in [-.38,.31])b.box(-.58,y,.17,1.16,.07,.25,_wood,id:id);
  for(var i=0;i<5;i++){
   final x=-.45+i*.20;
   b.box(x,-.24,.18,.06,.48,.83-i*.045,i.isEven?_blue:_cream,id:id);
   b.box(x+.06,-.19,.60-i*.045,.012,.28,.12,_red,id:id);
  }break;
 case 't030_025':
  // Two-seat upholstered love seat, not a full-length sofa.
  for(final x in [-.78,.78])for(final y in [-.39,.39])b.box(x-.05,y-.05,0,.10,.10,.15,_wood,id:id);
  b.box(-.98,-.52,.15,1.96,1.04,.30,_teal,id:id);
  b.box(-.98,-.52,.45,1.96,.21,.88,_teal,id:id);
  for(final x in [-.98,.78])b.box(x,-.31,.45,.20,.83,.46,_teal,id:id);
  for(final x in [-.76,.025]){
   b.box(x,-.28,.45,.74,.73,.18,_cream,id:id);
   b.box(x,-.29,.64,.74,.15,.59,_blue,id:id);
  }break;
 case 't031_05':
 case 't031_07':
  final hot=id=='t031_05';
  final tint=hot?_red:_blue;
  b.box(-.65,-.50,.04,1.30,1,.10,_cream,id:id);
  b.cylinder(0,-.18,.14,.22,.14,_steel,id:id,sides:20);
  _rod(b,id,const V3(0,-.18,.28),const V3(0,-.18,.99),.10,_steel);
  _rod(b,id,const V3(0,-.18,.99),const V3(0,.34,.99),.09,_steel);
  _rod(b,id,const V3(0,.34,.99),const V3(0,.34,.88),.09,_steel);
  b.cylinder(0,-.18,1.07,.19,.10,tint,id:id,sides:24);
  for(var i=0;i<6;i++)b.cylinder(0,.34,.20+i*.105,.047,.072,tint,id:id,sides:12);
  if(hot){for(final x in [-.23,.23])for(var i=0;i<4;i++)_rod(b,id,V3(x+.04*math.sin(i*1.5),.37,.30+i*.12),V3(x+.04*math.sin((i+1)*1.5),.37,.42+i*.12),.022,_steel);}
  else{for(final x in [-.23,.23])for(var i=0;i<3;i++){
   final a=i*math.pi/3;
   _rod(b,id,V3(x-.13*math.cos(a),.36-.13*math.sin(a),.32),V3(x+.13*math.cos(a),.36+.13*math.sin(a),.32),.018,_blue);
  }}break;
 case 't031_09':
  b.box(-.93,-.08,.06,1.86,.10,1.86,_cream,id:id);
  for(var i=0;i<3;i++)for(var j=0;j<3;j++)
   b.box(-.90+i*.61,.025,.09+j*.61,.58,.07,.58,(i+j).isEven?_blue:_white,id:id);
  break;
 case 't031_014':
  // Small square folded washcloth, ribbed border and textile loops.
  b.box(-.55,-.55,.06,1.10,1.10,.08,_teal,id:id);
  b.box(-.55,-.55,.14,1.10,.56,.08,_blue,id:id);
  for(var i=0;i<12;i++){
   b.box(-.52+i*.09,-.52,.22,.045,.46,.012,_teal,id:id);
   b.box(-.52+i*.09,.45,.14,.045,.065,.012,_white,id:id);
  }break;
 case 't032_010':
  // Empty pillowcase with a contrasting open cuff.
  b.box(-.90,-.54,.06,1.58,1.08,.065,_blue,id:id);
  b.box(-.90,-.54,.25,1.58,1.08,.065,_blue,id:id);
  for(final y in [-.54,.48])b.box(-.90,y,.125,1.58,.06,.125,_blue,id:id);
  b.box(-.90,-.54,.125,.06,1.08,.125,_blue,id:id);
  b.box(.68,-.54,.06,.23,1.08,.065,_cream,id:id);
  b.box(.68,-.54,.25,.23,1.08,.065,_cream,id:id);
  for(final y in [-.54,.48])b.box(.68,y,.125,.23,.06,.125,_cream,id:id);break;
 case 't032_013':
  // Flat sheet lying on a mattress with loose hanging edges.
  b.box(-.76,-1.05,.18,1.52,2.10,.30,_cream,id:id);
  b.box(-.83,-1.13,.48,1.66,2.26,.025,_blue,id:id);
  for(final x in [-.83,.83])for(var i=0;i<12;i++){
   final y=-1.13+i*.188;
   b.face([V3(x,y,.50),V3(x,y+.188,.50),V3(x*1.06,y+.188,.16),V3(x*1.06,y,.16+(i.isEven ? .04 : 0))],_blue,id:id);
  }
  b.box(-.83,-1.13,.15,1.66,.025,.35,_blue,id:id);break;
 case 't032_014':
  b.box(-.76,-1.05,.18,1.52,2.10,.28,_cream,id:id);
  b.box(-.78,-1.07,.46,1.56,2.14,.035,_teal,id:id);
  for(final x in [-.78,.74])b.box(x,-1.07,.23,.04,2.14,.23,_teal,id:id);
  for(final y in [-1.07,1.03])b.box(-.74,y,.23,1.48,.04,.23,_teal,id:id);
  for(final x in [-.78,.78])for(var i=0;i<16;i++)b.box(x-.012,-1.01+i*.125,.22,.024,.056,.035,_white,id:id);break;
 case 't032_022':
  for(final x in [-.65,.65])for(final y in [-.98,.98])b.box(x-.045,y-.045,0,.09,.09,.50,_wood,id:id);
  b.box(-.76,-1.10,.50,1.52,2.20,.23,_cream,id:id);
  for(final x in [-.77,.77])for(var i=0;i<16;i++){
   final y=-1.1+i*.1375;
   b.face([V3(x,y,.50),V3(x,y+.1375,.50),V3(x*1.04,y+.1375,.07),V3(x*1.12,y,.07)],i.isEven?_teal:_blue,id:id);
  }
  for(var i=0;i<12;i++){
   final x=-.76+i*.1267;
   b.face([V3(x,1.1,.50),V3(x+.1267,1.1,.50),V3(x+.1267,1.14,.07),V3(x,1.19,.07)],i.isEven?_teal:_blue,id:id);
  }break;
 case 't032_024':
  b.box(-1,-1,0,2,2,.12,_wood,id:id);
  for(var i=0;i<8;i++)for(var j=0;j<4;j++)
   b.box(-.98+i*.247,-.98+j*.495,.12,.239,.487,.035,(i+j).isEven?_wood:_gold,id:id);
  b.box(-1,-1,.15,.08,2,.62,_cream,id:id);
  b.box(-.92,-1,.15,1.92,.08,.62,_cream,id:id);break;
 case 't032_026':
  // Cutaway foundation showing spring coils rather than mattress padding.
  b.box(-.78,-1.10,.12,1.56,2.20,.10,_wood,id:id);
  b.box(-.78,-1.10,.22,.09,2.20,.37,_cream,id:id);
  b.box(.69,-1.10,.22,.09,2.20,.37,_cream,id:id);
  b.box(-.69,-1.10,.22,1.38,.09,.37,_cream,id:id);
  for(final x in [-.46,0.0,.46])for(final y in [-.72,0.0,.72])for(var i=0;i<16;i++){
   V3 p(int n){final a=n*math.pi/4;return V3(x+.13*math.cos(a),y+.13*math.sin(a),.23+n*.02);}
   _rod(b,id,p(i),p(i+1),.018,_steel);
  }
  b.box(-.78,-1.10,.56,1.56,1.05,.08,_cream,id:id);break;
 case 't032_027':
  // Empty frame with rails and mattress support slats.
  for(final x in [-.75,.75])for(final y in [-1.02,1.02])b.box(x-.055,y-.055,0,.11,.11,.64,_wood,id:id);
  for(final x in [-.81,.69])b.box(x,-1.08,.38,.12,2.16,.18,_wood,id:id);
  for(final y in [-1.08,.96])b.box(-.69,y,.38,1.38,.12,.18,_wood,id:id);
  for(var i=0;i<11;i++)b.box(-.69,-.90+i*.175,.47,1.38,.10,.06,_gold,id:id);
  b.box(-.80,-1.08,.56,1.60,.12,.68,_wood,id:id);break;
 }
 return b;
}
