import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'mesh_world.dart';
import 'food_geometry.dart';

/// Original, simplified educational anatomical models, not clinical references.
const anatomyIds=<String>{'t056_01','t056_02','t056_03','t056_04','t056_05','t056_06','t056_07','t056_08','t056_09','t056_010','t056_011','t056_012','t056_013','t056_014','t056_015','t056_016','t056_017','t056_018','t056_019','t056_020','t056_023','t056_024','t056_025','t056_027','t056_028','t056_029','t056_032','t056_033','t056_034','t056_135','t056_136','t056_137','t056_138','t056_139','t056_140','t056_141','t056_142','t056_143','t056_144','t056_145','t056_146','t056_147','t056_148','t056_149','t056_150','t056_151','t056_152','t056_153','t056_154','t056_155','t056_160','t056_161','t056_164'};
List<MeshFace> anatomyFaces(String id)=>anatomyIds.contains(id)
 ?studyGeometryCache.putIfAbsent(id,()=>List.unmodifiable(_anatomy(id).faces)):const [];
const _body=Color(0xffc8b29f),_hair=Color(0xff55473f),_mark=Color(0xffdc9f43),
 _cloth=Color(0xff4f7892),_bone=Color(0xfff1e8d3),_blood=Color(0xffb64f53),
 _vein=Color(0xff608ab0),_organ=Color(0xffbf8584),_dark=Color(0xff454e59),
 _nerve=Color(0xffe2bc67),_gum=Color(0xffce8988),_white=Color(0xfff5f5ef);
void _ell(MeshBuilder b,String id,double x,double y,double z,double rx,double ry,double rz,Color c){
 foodOval(b,id,x,y,z-rz,rx,ry,rz,c);
}
void _rod(MeshBuilder b,String id,V3 a,V3 q,double r,Color c)=>foodRod(b,id,a,q,r,c,sides:12);
Color _on(int target,int part,Color c)=>target==part?_mark:c;
void _region(MeshBuilder b,String id,double x,double y,double z,double rx,double rz){
 // A small raised region patch is placed on the anatomical surface.
 _ell(b,id,x,y,z,rx,.025,rz,_mark);
}
void _head(MeshBuilder b,String id,int n,{double x=0,double z=1.1,double s=1}){
 _ell(b,id,x,0,z,.42*s,.35*s,.53*s,_on(n,1,_body));
 _ell(b,id,x,-.025*s,z+.38*s,.43*s,.34*s,.20*s,_on(n,19,_hair));
 for(final q in [-1.0,1.0]){
  _ell(b,id,x+q*.40*s,.015,z-.03*s,.105*s,.075*s,.17*s,_on(n,28,_body));
  _ell(b,id,x+q*.16*s,.324*s,z+.10*s,.088*s,.022*s,.062*s,_on(n,27,_white));
  _ell(b,id,x+q*.16*s,.347*s,z+.10*s,.038*s,.015*s,.041*s,_dark);
  _rod(b,id,V3(x+q*.09*s,.345*s,z+.205*s),V3(x+q*.23*s,.333*s,z+.22*s),.018*s,_on(n,32,_hair));
  if(n==33)_ell(b,id,x+q*.16*s,.349*s,z+.133*s,.091*s,.021*s,.028*s,_mark);
  if(n==34)for(var i=0;i<6;i++){
   final xx=x+(q*.16-.07+i*.028)*s;
   _rod(b,id,V3(xx,.35*s,z+.148*s),V3(xx+q*.014*s,.365*s,z+.19*s),.009*s,_mark);
  }
  if(n==29)_region(b,id,x+q*.235*s,.295*s,z-.12*s,.106*s,.085*s);
 }
 _ell(b,id,x,.36*s,z-.025*s,.073*s,.09*s,.11*s,_body);
 _rod(b,id,V3(x-.105*s,.30*s,z-.22*s),V3(x+.105*s,.30*s,z-.22*s),.018*s,_gum);
 if(n==20)_region(b,id,x,.32*s,z+.30*s,.235*s,.102*s);
 if(n==23)for(final q in [-1.0,1.0])_rod(b,id,V3(x+q*.31*s,.19*s,z-.26*s),V3(x+q*.10*s,.22*s,z-.44*s),.040*s,_mark);
}
void _hand(MeshBuilder b,String id,int n,{double x=0,double z=.5,double s=1}){
 _ell(b,id,x,0,z,.29*s,.12*s,.33*s,_on(n,8,_body));
 _rod(b,id,V3(x,0,z-.29*s),V3(x,0,z-.53*s),.18*s,_on(n,160,_body));
 for(var i=0;i<4;i++){
  final xx=x+(-.20+i*.13)*s,h=(.49-(i-1.5).abs()*.085)*s;
  final c=_on(n,141,_on(n,8,_body));
  _rod(b,id,V3(xx,0,z+.23*s),V3(xx,0,z+.23*s+h),.064*s,c);
  _ell(b,id,xx,0,z+.23*s+h,.064*s,.06*s,.064*s,c);
 }
 final c=_on(n,140,_on(n,8,_body));
 _rod(b,id,V3(x-.23*s,0,z),V3(x-.43*s,0,z+.27*s),.079*s,c);
 _ell(b,id,x-.43*s,0,z+.27*s,.079*s,.075*s,.08*s,c);
}
void _foot(MeshBuilder b,String id,int n,{double x=0,double z=.11,double s=1}){
 _ell(b,id,x,.18*s,z+.10*s,.22*s,.36*s,.14*s,_on(n,7,_body));
 _rod(b,id,V3(x,-.07*s,z+.15*s),V3(x,-.07*s,z+.48*s),.14*s,_on(n,161,_body));
 for(var i=0;i<5;i++){
  final xx=x+(-.15+i*.074)*s,yy=(.46-.035*i)*s,r=(.078-.008*i)*s;
  _ell(b,id,xx,yy,z+.06*s,r,r*1.3,r,_on(n,7,_body));
  _ell(b,id,xx,yy,z+.06*s+r,.041*s,.055*s,.012*s,n==164?_mark:_bone);
 }
}
void _figure(MeshBuilder b,String id,int n){
 // An intentionally neutral, non-explicit mannequin. Region markers supplement clothing.
 _head(b,id,n,z:2.55,s:.57);
 _rod(b,id,const V3(0,0,2.08),const V3(0,0,2.30),.12,_on(n,2,_body));
 _ell(b,id,0,0,1.79,.37,.22,.43,_cloth);
 _ell(b,id,0,0,1.29,.31,.22,.22,_cloth);
 for(final q in [-1.0,1.0]){
  final shoulder=V3(q*.35,0,2.03),elbow=V3(q*.62,0,1.60),wrist=V3(q*.78,0,1.18);
  _ell(b,id,shoulder.x,0,shoulder.z,.15,.15,.15,_on(n,10,_cloth));
  _rod(b,id,shoulder,elbow,.12,_on(n,9,_body));
  _ell(b,id,elbow.x,0,elbow.z,.115,.11,.115,_on(n,15,_on(n,9,_body)));
  _rod(b,id,elbow,wrist,.095,_on(n,9,_body));
  _ell(b,id,wrist.x,0,wrist.z-.08,.10,.07,.13,_on(n,8,_body));
  final hip=V3(q*.16,0,1.25),knee=V3(q*.21,0,.70),ankle=V3(q*.23,0,.17);
  _rod(b,id,hip,knee,.15,_on(n,6,_on(n,16,_cloth)));
  _ell(b,id,knee.x,0,knee.z,.13,.13,.12,_on(n,6,_on(n,17,_cloth)));
  _rod(b,id,knee,ankle,.10,_on(n,6,_on(n,18,_cloth)));
  _ell(b,id,ankle.x,.10,.10,.13,.23,.10,_on(n,6,_cloth));
 }
 if(n==3)_region(b,id,0,.222,1.60,.245,.16);
 if(n==4)_region(b,id,0,.222,1.45,.25,.054);
 if(n==5)for(final q in [-1.0,1.0])_ell(b,id,q*.29,0,1.30,.07,.14,.13,_mark);
 if(n==11)_ell(b,id,0,-.222,1.80,.25,.027,.26,_mark);
 if(n==12)_ell(b,id,0,-.22,1.26,.26,.025,.13,_mark);
 if(n==13)_region(b,id,0,.222,1.95,.25,.135);
 if(n==14)_region(b,id,.16,.222,1.94,.125,.09);
}
void _mouth(MeshBuilder b,String id,int n){
 for(final row in [-1.0,1.0]){
  for(var i=0;i<12;i++){
   final a=.15+i*math.pi*.89/11,x=.57*math.cos(a),y=.42*math.sin(a),z=.57+row*.27;
   _ell(b,id,x,y,z+row*.12,.16,.13,.12,n==24?_mark:_gum);
   _ell(b,id,x,y,z,.087,.09,.125,n==25?_mark:_bone);
  }
 }
}
void _tube(MeshBuilder b,String id,List<V3> p,double r,Color c){
 for(var i=0;i<p.length-1;i++)_rod(b,id,p[i],p[i+1],r,c);
}
void _brain(MeshBuilder b,String id){
 for(final s in [-1.0,1.0]){
  _ell(b,id,s*.28,0,.68,.33,.47,.46,_organ);
  for(var j=0;j<4;j++)for(var i=0;i<8;i++){
   final a=i*math.pi/4+j*.23;
   _ell(b,id,s*.28+.24*math.cos(a),.35*math.sin(a),.38+j*.18,.115,.115,.095,Color.lerp(_organ,_gum,.25)!);
  }
 }
 _rod(b,id,const V3(0,-.20,.29),const V3(0,-.22,.08),.13,_organ);
}
void _lungs(MeshBuilder b,String id){
 for(final s in [-1.0,1.0]){
  _ell(b,id,s*.35,0,.63,.30,.31,.54,_organ);
  _rod(b,id,V3(s*.10,.04,.95),V3(s*.32,.14,.62),.055,_bone);
  for(var i=0;i<3;i++)_rod(b,id,V3(s*.32,.14,.62+i*.08),V3(s*.48,.19,.44+i*.19),.027,_bone);
 }
 _rod(b,id,const V3(0,.04,1.35),const V3(0,.04,.94),.085,_bone);
 for(var i=0;i<6;i++)_rod(b,id,V3(-.09,.13,1.00+i*.055),V3(.09,.13,1.00+i*.055),.013,_grayAnatomy);
}
const _grayAnatomy=Color(0xff88949d);
void _skeletonSpine(MeshBuilder b,String id,{double x=0,double z=.10,int count=18,double s=1}){
 for(var i=0;i<count;i++){
  final h=z+i*.09*s,y=.065*math.sin(i*.34)*s;
  b.cylinder(x,y,h,.12*s,.065*s,_bone,id:id,sides:20);
  _ell(b,id,x,y-.12*s,h+.035*s,.05*s,.07*s,.045*s,_bone);
  if(i<count-1)b.cylinder(x,y,h+.065*s,.10*s,.025*s,_grayAnatomy,id:id,sides:20);
 }
}
MeshBuilder _anatomy(String id){
 final b=MeshBuilder(),n=int.parse(id.split('_').last);
 if(n<=20){
  if(n==7)_foot(b,id,n,s:1.7);
  else if(n==8)_hand(b,id,n,z:.70,s:1.2);
  else if(n==1||n==19||n==20)_head(b,id,n);
  else _figure(b,id,n);
  return b;
 }
 if(n==23||n==27||n==28||n==29||n==32||n==33||n==34){_head(b,id,n);return b;}
 if(n==24||n==25){_mouth(b,id,n);return b;}
 switch(n){
 case 135:_brain(b,id);break;
 case 136:
  _head(b,id,0,z:1.65,s:.68);
  _rod(b,id,const V3(0,0,.38),const V3(0,0,1.32),.23,_body);
  _rod(b,id,const V3(0,.23,.39),const V3(0,.23,1.27),.079,_mark);
  _ell(b,id,0,.25,1.01,.12,.05,.10,_mark);break;
 case 137:_lungs(b,id);break;
 case 138:
  _ell(b,id,-.16,0,.62,.35,.30,.45,_blood);
  _ell(b,id,.20,0,.79,.30,.28,.31,_blood);
  _ell(b,id,-.05,0,.36,.27,.25,.35,_blood);
  _tube(b,id,const [V3(-.08,0,.91),V3(-.08,0,1.28),V3(.13,0,1.38),V3(.35,0,1.27)],.10,_blood);
  _rod(b,id,const V3(.23,-.10,.88),const V3(.39,-.10,1.23),.085,_vein);
  _tube(b,id,const [V3(0,.28,1.00),V3(-.06,.31,.70),V3(-.22,.26,.44)],.025,_bone);break;
 case 139:
  _ell(b,id,-.30,0,.52,.54,.39,.38,const Color(0xff98645d));
  _ell(b,id,.40,0,.65,.43,.31,.23,const Color(0xff98645d));
  _ell(b,id,-.09,.20,.25,.13,.13,.18,const Color(0xff699469));break;
 case 140:case 141:case 160:_hand(b,id,n,z:.75,s:1.2);break;
 case 142:
  final outer=[for(var i=0;i<=10;i++)V3(-.62+.124*i,0,1.50),const V3(.67,0,1.35),const V3(.67,0,.35),const V3(.43,0,.17),const V3(.15,0,.17),const V3(0,0,.04)];
  _tube(b,id,outer,.115,_organ);_rod(b,id,const V3(-.62,0,1.50),const V3(-.62,0,.30),.115,_organ);
  for(var j=0;j<5;j++)_tube(b,id,[for(var i=0;i<=12;i++)V3(-.39+i*.065,.12,.39+j*.20+.06*math.sin(i*math.pi/3))],.06,_gum);
  break;
 case 143:case 144:
  final c=n==143?_blood:_vein;
  b.vessel(0,0,.10,.39,.95,c,_dark,id:id,wall:n==143 ? .12 : .055,sides:40);
  for(var i=0;i<8;i++){
   final a=i*math.pi/4;_ell(b,id,.14*math.cos(a),.14*math.sin(a),.28+(i%3)*.22,.07,.055,.035,_blood);
  }
  if(n==144)for(final q in [-1.0,1.0])b.face([V3(q*.31,0,.58),V3(0,.10,.74),V3(0,-.10,.74)],_bone,id:id);
  break;
 case 145:
  for(final q in [-1.0,1.0]){
   _ell(b,id,q*.44,0,.68,.30,.25,.47,_blood);
   _ell(b,id,q*.25,.015,.73,.12,.14,.17,_bone);
   _tube(b,id,[V3(q*.25,0,.68),V3(q*.15,0,.37),V3(q*.11,0,.08)],.038,_bone);
  }break;
 case 146:
  for(var i=0;i<12;i++)_ell(b,id,-.66+i*.12,.06*math.sin(i*.5),.58+.08*math.sin(i*.4),.13,.17,.15,Color.lerp(_nerve,_organ,.28)!);
  _tube(b,id,const [V3(-.66,.18,.60),V3(0,.20,.63),V3(.65,.18,.54)],.022,_bone);break;
 case 147:
  _ell(b,id,0,0,.57,.48,.34,.44,_organ);
  _rod(b,id,const V3(0,0,.17),const V3(0,0,.02),.07,_organ);
  for(final q in [-1.0,1.0])_tube(b,id,[V3(q*.29,0,.73),V3(q*.45,0,.98),V3(q*.50,0,1.29)],.046,_bone);break;
 case 148:
  _ell(b,id,0,0,.80,.33,.26,.60,_blood);
  _rod(b,id,const V3(0,0,.12),const V3(0,0,.29),.10,_bone);
  _rod(b,id,const V3(0,0,1.31),const V3(0,0,1.54),.10,_bone);
  for(var i=0;i<16;i++){final a=i*math.pi/8;_tube(b,id,[V3(.12*math.cos(a),.10*math.sin(a),.29),V3(.33*math.cos(a),.26*math.sin(a),.80),V3(.12*math.cos(a),.10*math.sin(a),1.31)],.012,_gum);}
  break;
 case 149:
  _rod(b,id,const V3(0,0,.26),const V3(0,0,1.38),.15,_bone);
  for(final z in [.23,1.42])for(final x in [-.15,.15])_ell(b,id,x,0,z,.21,.20,.23,_bone);break;
 case 150:
  _tube(b,id,const [V3(0,0,.03),V3(0,0,.65),V3(0,0,1.58)],.07,_nerve);
  for(final q in [-1.0,1.0])for(var i=0;i<4;i++){
   final z=.34+i*.32;_tube(b,id,[V3(0,0,z),V3(q*.31,0,z+.12),V3(q*.61,.03,z+.19)],.032,_nerve);
  }break;
 case 151:
  b.box(-.69,-.42,.04,1.38,.84,.27,_nerve,id:id);
  b.box(-.69,-.42,.31,1.38,.84,.34,_gum,id:id);
  b.box(-.69,-.42,.65,1.38,.84,.10,_body,id:id);
  for(var i=0;i<5;i++){final x=-.52+i*.26;_tube(b,id,[V3(x,0,.45),V3(x+.035,0,.76),V3(x+.10,0,1.01)],.019,_hair);}
  _tube(b,id,const [V3(-.59,.43,.40),V3(0,.43,.49),V3(.59,.43,.40)],.025,_blood);break;
 case 152:
  _ell(b,id,0,0,.86,.51,.42,.56,_bone);
  _ell(b,id,0,.16,.39,.35,.29,.28,_bone);
  for(final q in [-1.0,1.0])_ell(b,id,q*.20,.395,.79,.145,.026,.15,_dark);
  _ell(b,id,0,.44,.61,.073,.035,.10,_dark);
  for(var i=0;i<8;i++)b.box(-.28+i*.07,.37,.30,.055,.08,.11,_white,id:id);break;
 case 153:
  _skeletonSpine(b,id,count:14,s:1.10);
  for(var j=0;j<9;j++)for(final q in [-1.0,1.0]){
   final z=.35+j*.105,w=.48+.11*math.sin(j*math.pi/9);
   _tube(b,id,[for(var i=0;i<=16;i++)V3(q*w*math.sin(i*math.pi/16),.35*(1-math.cos(i*math.pi/16))-.12,z-.04*math.sin(i*math.pi/16))],.030,_bone);
  }
  _rod(b,id,const V3(0,.58,.36),const V3(0,.58,1.21),.065,_bone);break;
 case 154:_skeletonSpine(b,id,count:20);break;
 case 155:
  for(final q in [-1.0,1.0]){
   _ell(b,id,q*.41,0,.74,.33,.22,.34,_bone);
   for(var i=0;i<28;i++){
    final a=i*math.pi/14,k=(i+1)*math.pi/14;
    _rod(b,id,V3(q*.30+.23*math.cos(a),.06,.32+.25*math.sin(a)),V3(q*.30+.23*math.cos(k),.06,.32+.25*math.sin(k)),.066,_bone);
   }
  }
  _ell(b,id,0,-.17,.65,.20,.12,.28,_bone);
  _rod(b,id,const V3(-.19,.12,.17),const V3(.19,.12,.17),.08,_bone);break;
 case 161:case 164:_foot(b,id,n,s:1.65);break;
 }
 return b;
}
String? anatomyStudyNote(String id)=>anatomyIds.contains(id)
 ?'Simplified anatomy study model. Gold marks the named region where applicable; not a clinical or diagnostic illustration.'
 :null;
