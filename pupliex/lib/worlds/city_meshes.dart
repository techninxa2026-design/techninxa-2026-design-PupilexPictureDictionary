import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'mesh_world.dart';
import 'food_geometry.dart';

/// Original miniature urban scenes. All storefront contents are geometric,
/// not reproductions of brands or source artwork.
const cityStreetIds=<String>{'t066_01','t066_02','t066_03','t066_04','t066_05','t066_06','t066_07','t066_08','t066_09','t066_010','t066_011','t066_012','t066_013','t066_014','t066_015','t066_116','t066_117','t066_118','t066_119','t066_120','t066_121','t066_122','t066_123','t066_124','t066_125','t066_126','t066_127','t066_128','t066_129'};
const intersectionIds=<String>{'t067_01','t067_02','t067_03','t067_04','t067_05','t067_06','t067_07','t067_08','t067_09','t067_010','t067_011','t067_012','t067_013','t067_014','t067_015','t067_116','t067_117','t067_118','t067_119','t067_120','t067_121','t067_123','t067_124','t067_125','t067_126','t067_127','t067_128','t067_129','t067_130','t067_131'};
const mallIds=<String>{'t068_01','t068_02','t068_03','t068_04','t068_05','t068_06','t068_07','t068_08','t068_09','t068_010','t068_011','t068_012','t068_113','t068_114','t068_115','t068_116','t068_117','t068_118','t068_119','t068_120','t068_121','t068_122'};
const cityIds=<String>{...cityStreetIds,...intersectionIds,...mallIds};
List<MeshFace> cityFaces(String id)=>cityIds.contains(id)
 ?studyGeometryCache.putIfAbsent(id,()=>List.unmodifiable(_city(id).faces)):const [];
const _wall=Color(0xffeee3d0),_stone=Color(0xffa9b5bc),_road=Color(0xff4d5762),
 _glass=Color(0xff78b1c6),_green=Color(0xff609b70),_wood=Color(0xffab815d),
 _red=Color(0xffc25d55),_gold=Color(0xffe0b65d),_navy=Color(0xff426781),
 _white=Color(0xfff5f3e8),_ink=Color(0xff344550),_pink=Color(0xffcc8ca3),
 _purple=Color(0xff8b7fb0),_skin=Color(0xffdbb297);
void _rod(MeshBuilder b,String id,V3 a,V3 z,double r,Color c)=>foodRod(b,id,a,z,r,c,sides:12);
void _oval(MeshBuilder b,String id,double x,double y,double z,double rx,double ry,double rz,Color c)=>foodOval(b,id,x,y,z-rz,rx,ry,rz,c,sides:12,rows:6);
void _ground(MeshBuilder b,String id,{double w=3.0,double d=2.1,Color c=_stone})=>b.box(-w/2,-d/2,0,w,d,.08,c,id:id);
void _place(MeshBuilder b,MeshBuilder p,String id,double x,double y,double z,{double s=1,double yaw=0}){
 for(final f in p.faces)b.face(f.vertices.map((v)=>V3(x+s*(v.x*math.cos(yaw)-v.y*math.sin(yaw)),y+s*(v.x*math.sin(yaw)+v.y*math.cos(yaw)),z+s*v.z)).toList(),f.color,id:id);
}
void _tree(MeshBuilder b,String id,double x,double y,{double s=1}){
 b.cylinder(x,y,.08,.055*s,.58*s,_wood,id:id,sides:10);
 _oval(b,id,x,y,.70*s+.08,.30*s,.26*s,.39*s,_green);
}
void _person(MeshBuilder b,String id,double x,double y,{double z=.08,double s=1,Color c=_navy}){
 _oval(b,id,x,y,z+1.12*s,.14*s,.13*s,.17*s,_skin);
 _oval(b,id,x,y-.02*s,z+1.25*s,.14*s,.13*s,.065*s,_ink);
 _oval(b,id,x,y,z+.77*s,.19*s,.12*s,.23*s,c);
 for(final q in [-1.0,1.0]){
  _rod(b,id,V3(x+q*.14*s,y,z+.90*s),V3(x+q*.25*s,y+.04*s,z+.64*s),.048*s,c);
  _oval(b,id,x+q*.25*s,y+.04*s,z+.61*s,.052*s,.045*s,.060*s,_skin);
  _rod(b,id,V3(x+q*.08*s,y,z+.56*s),V3(x+q*.09*s,y,z+.11*s),.055*s,_ink);
  _oval(b,id,x+q*.09*s,y+.05*s,z+.07*s,.077*s,.13*s,.06*s,_ink);
 }
}
void _window(MeshBuilder b,String id,double x,double z,double w,double h,{double y=.62}){
 b.box(x-w/2,y,z,w,.05,h,_navy,id:id);
 b.box(x-w/2+.035,y+.051,z+.035,w-.07,.02,h-.07,_glass,id:id);
 b.box(x-.012,y+.073,z,.024,.015,h,_white,id:id);
}
void _door(MeshBuilder b,String id,double x,{double y=.64,double z=.08,double h=.84,double w=.40}){
 b.box(x-w/2,y,z,w,.075,h,_wood,id:id);
 b.box(x-w/2+.04,y+.076,z+.12,w-.08,.018,h-.18,_glass,id:id);
 _oval(b,id,x+w*.36,y+.10,z+h*.45,.028,.018,.028,_gold);
}
void _roof(MeshBuilder b,String id,double w,double d,double z,Color c,{double h=.38}){
 final p=[V3(-w/2,-d/2,z),V3(w/2,-d/2,z),V3(w/2,-d/2,z+h),V3(-w/2,-d/2,z+h)];
 b.face([p[0],p[1],V3(0,-d/2,z+h)],c,id:id);
 b.face([V3(-w/2,d/2,z),V3(0,d/2,z+h),V3(w/2,d/2,z)],c,id:id);
 b.face([p[0],V3(0,-d/2,z+h),V3(0,d/2,z+h),V3(-w/2,d/2,z)],c,id:id);
 b.face([p[1],V3(w/2,d/2,z),V3(0,d/2,z+h),V3(0,-d/2,z+h)],c,id:id);
}
void _cross(MeshBuilder b,String id,double x,double y,double z,double s,Color c){
 b.box(x-.24*s,y,z-.055*s,.48*s,.04,.11*s,c,id:id);
 b.box(x-.055*s,y,z-.24*s,.11*s,.04,.48*s,c,id:id);
}
void _car(MeshBuilder b,String id,{Color c=_red,double length=1.18,double height=.52,int kind=0}){
 final l=length/2;
 b.box(-l,-.30,.18,length,.60,.27,c,id:id);
 if(kind==1||kind==2){
  b.box(-l+.04,-.29,.45,length-.08,.58,height,c,id:id);
  for(var i=0;i<(kind==1?5:3);i++){
   final x=-l+.10+i*(length-.16)/(kind==1?5:3);
   b.box(x,.292,.52,(length-.24)/(kind==1?5:3),.02,height*.48,_glass,id:id);
  }
 }else{
  final p=[const V3(-.34,-.25,.45),const V3(.35,-.25,.45),const V3(.21,-.25,.71),const V3(-.20,-.25,.71)];
  final q=p.map((v)=>V3(v.x,.25,v.z)).toList();
  b.face(p,c,id:id);b.face(q,c,id:id);
  for(var i=0;i<4;i++)b.face([p[i],p[(i+1)%4],q[(i+1)%4],q[i]],i==1||i==3?_glass:c,id:id);
  b.box(-.18,.252,.49,.36,.02,.16,_glass,id:id);
 }
 for(final x in [-l*.69,l*.69])for(final y in [-.33,.33]){
  _rod(b,id,V3(x,y-.045,.18),V3(x,y+.045,.18),.17,_ink);
  _rod(b,id,V3(x,y-.052,.18),V3(x,y+.052,.18),.085,_stone);
 }
 for(final y in [-.19,.19])b.box(l,y-.055,.27,.028,.11,.10,_gold,id:id);
}
void _bench(MeshBuilder b,String id,double x,double y,{double s=1}){
 b.box(x-.38*s,y-.13*s,.35*s+.08,.76*s,.26*s,.07*s,_wood,id:id);
 b.box(x-.38*s,y-.15*s,.55*s+.08,.76*s,.05*s,.18*s,_wood,id:id);
 for(final q in [-1.0,1.0])_rod(b,id,V3(x+q*.29*s,y,.08),V3(x+q*.29*s,y,.35*s+.08),.03*s,_ink);
}
void _lamp(MeshBuilder b,String id,double x,double y,{double s=1}){
 b.cylinder(x,y,.08,.10*s,.10*s,_stone,id:id,sides:16);
 _rod(b,id,V3(x,y,.18*s),V3(x,y,1.80*s),.032*s,_ink);
 _rod(b,id,V3(x,y,1.80*s),V3(x+.36*s,y,1.80*s),.033*s,_ink);
 _oval(b,id,x+.36*s,y,1.76*s,.18*s,.12*s,.075*s,_gold);
}
void _fountain(MeshBuilder b,String id){
 b.vessel(0,0,.08,.84,.27,_stone,_glass,id:id,wall:.08,sides:36);
 b.cylinder(0,0,.34,.16,.55,_stone,id:id,sides:24);
 b.vessel(0,0,.77,.39,.12,_stone,_glass,id:id,wall:.045,sides:28);
 for(var i=0;i<8;i++){final a=i*math.pi/4;
  final p=[for(var j=0;j<=10;j++)V3(.67*j/10*math.cos(a),.67*j/10*math.sin(a),.89+.38*math.sin(j*math.pi/10)-.53*j/10)];
  for(var j=0;j<p.length-1;j++)_rod(b,id,p[j],p[j+1],.013,_glass);
 }
}
void _shelf(MeshBuilder b,String id,{double x=0,double y=.27,double z=.16,double w=1.70}){
 for(final dx in [-w/2,w/2-.06])b.box(x+dx,y-.10,z,.06,.31,1.14,_wood,id:id);
 for(var j=0;j<3;j++)b.box(x-w/2,y-.10,z+j*.40,w,.31,.055,_wood,id:id);
}
void _cup(MeshBuilder b,String id,double x,double y,double z,{double s=1}){
 b.vessel(x,y,z,.14*s,.24*s,_white,_wood,id:id,wall:.024*s,sides:20);
 for(var i=0;i<16;i++){
  V3 p(int j){final a=j*math.pi/8;return V3(x+.14*s+.075*s*math.cos(a),y,z+.13*s+.08*s*math.sin(a));}
  _rod(b,id,p(i),p(i+1),.016*s,_white);
 }
}
void _bread(MeshBuilder b,String id,double x,double y,double z){_oval(b,id,x,y,z+.10,.20,.12,.10,_wood);for(var i=0;i<3;i++)_rod(b,id,V3(x-.12+i*.10,y-.06,z+.19),V3(x-.07+i*.10,y+.06,z+.19),.012,_gold);}
void _book(MeshBuilder b,String id,double x,double y,double z,Color c,{double w=.15,double h=.30}){
 b.box(x,y,z,w,.19,h,c,id:id);b.box(x+.025,y+.191,z+.035,w-.05,.015,h-.07,_white,id:id);
}
void _flower(MeshBuilder b,String id,double x,double y,double z,Color c){
 _rod(b,id,V3(x,y,z),V3(x,y,z+.37),.014,_green);
 for(var i=0;i<5;i++){final a=i*math.pi*2/5;_oval(b,id,x+.063*math.cos(a),y,z+.37+.063*math.sin(a),.045,.038,.045,c);}
 _oval(b,id,x,y+.028,z+.37,.037,.025,.037,_gold);
}
void _shop(MeshBuilder b,String id,String type,Color accent){
 _ground(b,id,w:2.66,d:1.95);
 // Open-front storefront with actual inventory inside.
 b.box(-1.13,-.67,.08,2.26,.14,1.48,_wall,id:id);
 for(final x in [-1.13,1.02])b.box(x,-.53,.08,.11,1.13,1.48,_wall,id:id);
 b.box(-1.18,-.70,1.56,2.36,1.36,.11,accent,id:id);
 b.box(-1.13,.60,1.29,2.26,.14,.29,accent,id:id);
 // Striped awning and counter.
 for(var i=0;i<10;i++)b.box(-1.13+i*.226,.70,1.27,.226,.31,.07,i.isEven?accent:_white,id:id);
 if(type=='cafe'||type=='food'||type=='ice'||type=='donut'){
  b.box(-.95,-.24,.08,1.90,.42,.54,_wood,id:id);
  b.box(-1.0,-.29,.62,2.0,.52,.07,_white,id:id);
  for(var i=0;i<4;i++){
   final x=-.66+i*.43;
   if(type=='cafe')_cup(b,id,x,.01,.69,s:.95);
   else if(type=='food'){_oval(b,id,x,.01,.77,.16,.13,.065,_wood);_oval(b,id,x,.01,.83,.16,.13,.025,_green);_oval(b,id,x,.01,.88,.16,.13,.06,_gold);}
   else if(type=='donut')b.vessel(x,0,.70,.15,.09,_wood,_pink,id:id,wall:.07,sides:20);
   else{b.cylinder(x,0,.69,.075,.24,_wood,id:id,sides:16,topRadius:.14);_oval(b,id,x,0,.97,.13,.13,.13,[_pink,_white,_gold][i%3]);}
  }
  _person(b,id,.72,-.42,s:.60,c:accent);
 }else if(type=='furniture'){
  _bench(b,id,-.53,.03,s:1.3);
  b.box(.21,-.18,.08,.69,.64,.53,_wood,id:id);b.box(.16,-.23,.61,.79,.74,.08,_white,id:id);
 }else if(type=='barber'||type=='hair'||type=='nail'){
  b.cylinder(0,0,.08,.34,.09,_stone,id:id,sides:24);b.cylinder(0,0,.17,.07,.30,_stone,id:id,sides:20);
  b.box(-.27,-.22,.47,.54,.44,.12,_navy,id:id);b.box(-.27,-.25,.59,.54,.07,.49,_navy,id:id);
  b.box(-.81,-.49,.74,.50,.025,.63,_glass,id:id);
  if(type=='barber'){b.cylinder(.88,.38,.12,.08,1.14,_white,id:id,sides:20);for(var i=0;i<8;i++)b.cylinder(.88,.38,.18+i*.13,.087,.045,i.isEven?_red:_navy,id:id,sides:20);}
  if(type=='nail'){b.box(.36,-.18,.08,.54,.43,.63,_wood,id:id);for(var i=0;i<4;i++){b.cylinder(.42+i*.10,.06,.71,.04,.12,_pink,id:id,sides:10);b.cylinder(.42+i*.10,.06,.83,.025,.06,_ink,id:id,sides:10);}}
  if(type=='hair')_person(b,id,.76,-.16,s:.70,c:_pink);
 }else if(type=='laundry'||type=='dryclean'){
  for(var i=0;i<3;i++){
   final x=-.69+i*.69;
   if(type=='laundry'){
    b.box(x-.29,-.26,.08,.58,.58,.82,_white,id:id);
    _rod(b,id,V3(x,.32,.51),V3(x,.36,.51),.19,_stone);
    _rod(b,id,V3(x,.362,.51),V3(x,.38,.51),.15,_glass);
   }else{
    _rod(b,id,V3(x,-.10,.32),V3(x,-.10,1.10),.03,_stone);
    b.box(x-.20,-.16,.39,.40,.13,.52,[_navy,_pink,_green][i],id:id);
    for(final q in [-1.0,1.0])b.box(x+q*.20-.05,-.16,.65,.10,.13,.25,[_navy,_pink,_green][i],id:id);
   }
  }
  if(type=='dryclean')_rod(b,id,const V3(-.90,-.10,1.17),const V3(.90,-.10,1.17),.03,_stone);
 }else{
  _shelf(b,id,y:-.12);
  for(var j=0;j<3;j++)for(var i=0;i<5;i++){
   final x=-.67+i*.30,z=.22+j*.40,c=[accent,_gold,_green,_pink,_navy][(i+j)%5];
   switch(type){
    case 'bakery':_bread(b,id,x,.02,z);break;
    case 'library':case 'books':case 'news':case 'cards':case 'video':_book(b,id,x-.07,-.05,z,c,w:.16,h:type=='news' ? .25 : .30);break;
    case 'hardware':_rod(b,id,V3(x,0,z+.04),V3(x,0,z+.28),.028,_stone);b.box(x-.10,-.05,z+.25,.20,.10,.07,_ink,id:id);break;
    case 'pharmacy':b.cylinder(x,0,z,.08,.21,c,id:id,sides:16);b.cylinder(x,0,z+.21,.08,.06,_white,id:id,sides:16);break;
    case 'photo':case 'electronics':b.box(x-.12,-.04,z,.24,.12,.20,_ink,id:id);b.box(x-.10,.084,z+.025,.20,.01,.15,_glass,id:id);if(type=='photo')_rod(b,id,V3(x,.09,z+.11),V3(x,.16,z+.11),.062,_stone);break;
    case 'jewelry':for(var k=0;k<12;k++){final a=k*math.pi/6,q=(k+1)*math.pi/6;_rod(b,id,V3(x+.083*math.cos(a),.08,z+.14+.10*math.sin(a)),V3(x+.083*math.cos(q),.08,z+.14+.10*math.sin(q)),.014,_gold);}break;
    case 'music':_oval(b,id,x,0,z+.10,.083,.055,.10,_wood);_rod(b,id,V3(x,0,z+.14),V3(x,0,z+.33),.023,_wood);break;
    case 'candy':for(var k=0;k<3;k++)_oval(b,id,x-.065+k*.065,.04,z+.07,.034,.036,.036,c);break;
    case 'toys':_oval(b,id,x,0,z+.12,.10,.07,.11,c);_oval(b,id,x,0,z+.26,.078,.064,.065,_gold);break;
    case 'pet':b.box(x-.12,-.08,z,.24,.17,.20,_glass,id:id);_oval(b,id,x,.02,z+.11,.07,.035,.043,_gold);break;
    case 'optics':for(final q in [-1.0,1.0])_rod(b,id,V3(x+q*.055,.04,z+.14),V3(x+q*.055,.065,z+.14),.048,_glass);_rod(b,id,V3(x-.11,.066,z+.14),V3(x+.11,.066,z+.14),.009,_ink);break;
    case 'travel':b.box(x-.11,-.04,z,.22,.08,.28,_white,id:id);_oval(b,id,x,.052,z+.16,.075,.016,.09,_glass);break;
    case 'shoes':_oval(b,id,x,.06,z+.065,.11,.16,.065,c);_oval(b,id,x,-.025,z+.13,.095,.095,.075,c);break;
    case 'florist':b.cylinder(x,0,z,.074,.12,_wood,id:id,sides:12);_flower(b,id,x,0,z+.09,c);break;
    case 'maternity':case 'department':b.box(x-.085,-.05,z,.17,.13,.29,c,id:id);for(final q in [-1.0,1.0])b.box(x+q*.095-.035,-.05,z+.18,.07,.13,.08,c,id:id);break;
    case 'market':_oval(b,id,x,.05,z+.09,.09,.075,.09,c);break;
    default:b.box(x-.09,-.05,z,.18,.16,.25,c,id:id);b.box(x-.065,.112,z+.09,.13,.015,.08,_white,id:id);
   }
  }
 }
 if(type=='pharmacy')_cross(b,id,0,.75,1.44,.48,_white);
}
void _building(MeshBuilder b,String id,int kind){
 _ground(b,id,w:2.8,d:2.1);
 final floors=kind==124?4:kind==125?7:kind==5?3:kind==122?2:2;
 final h=.66*floors,c=kind==7?_white:kind==119?_stone:_wall;
 b.box(-1.02,-.58,.08,2.04,1.20,h,c,id:id);
 for(var j=0;j<floors;j++)for(var i=0;i<3;i++){
  if(j==0&&i==1)continue;
  _window(b,id,-.68+i*.68,.20+j*.66,.43,.42);
 }
 _door(b,id,0,h:.56);
 if(kind==1){
  b.box(-.88,.66,.08,1.76,.07,.77,_red,id:id);
  for(var j=0;j<7;j++)b.box(-.85,.734,.12+j*.095,1.70,.014,.023,_stone,id:id);
  final p=MeshBuilder();_car(p,id,c:_red,kind:2,length:1.40,height:.36);_place(b,p,id,0,.92,.07,s:.54);
 }else if(kind==3||kind==117||kind==118||kind==128){
  for(final x in [-.82,-.28,.28,.82])b.cylinder(x,.75,.08,.065,.99,_white,id:id,sides:16);
  b.face([const V3(-1.10,.79,1.07),const V3(1.10,.79,1.07),const V3(0,.79,1.53)],_stone,id:id);
  if(kind==3){b.vessel(0,.85,1.15,.16,.07,_gold,_gold,id:id,wall:.04,sides:24);}
  if(kind==117)b.cylinder(0,-.1,h+.08,.035,.54,_ink,id:id,sides:12);
  if(kind==118){_rod(b,id,const V3(-.30,.84,1.31),const V3(.30,.84,1.31),.017,_gold);for(final x in [-.30,.30])b.vessel(x,.84,1.14,.11,.04,_gold,_gold,id:id,wall:.02,sides:16);}
  if(kind==128)for(var i=0;i<4;i++)_book(b,id,-.33+i*.17,.86,1.10,_navy,w:.14,h:.20);
 }else if(kind==7){_cross(b,id,0,.67,h-.19,.64,_red);}
 else if(kind==119){b.face([const V3(-.19,.68,h-.06),const V3(.19,.68,h-.06),const V3(.16,.68,h-.43),const V3(0,.68,h-.56),const V3(-.16,.68,h-.43)],_navy,id:id);}
 else if(kind==129){b.box(-.35,.67,h-.44,.70,.06,.34,_blueCity,id:id);b.face([V3(-.35,.735,h-.10),V3(0,.735,h-.30),V3(.35,.735,h-.10)],_white,id:id);}
 else if(kind==127){_roof(b,id,2.25,1.32,h+.08,_red);b.box(-.16,.64,h-.28,.32,.04,.19,_gold,id:id);}
 else if(kind==10||kind==11){
  b.box(-.93,.66,.80,1.86,.27,.22,_red,id:id);
  for(var i=0;i<8;i++)_oval(b,id,-.81+i*.23,.95,.91,.04,.023,.04,_gold);
  if(kind==10){for(final x in [-.44,.44])_oval(b,id,x,.68,1.22,.18,.025,.14,_gold);}
  else b.box(-.30,.68,1.12,.60,.04,.27,_ink,id:id);
 }else if(kind==121){
  for(final x in [-.60,.60]){_rod(b,id,V3(x-.20,.81,1.12),V3(x+.20,.81,1.12),.035,_ink);for(final q in [-1.0,1.0])_rod(b,id,V3(x+q*.21,.81,1.02),V3(x+q*.21,.81,1.22),.065,_stone);}
 }else if(kind==122||kind==5){
  _bench(b,id,.71,.92,s:.65);b.box(-.40,.66,h-.16,.80,.06,.16,_gold,id:id);
  if(kind==122){final p=MeshBuilder();_car(p,id,c:_navy);_place(b,p,id,-.66,.87,.08,s:.48);}
 }else if(kind==126){
  for(var j=0;j<3;j++){b.box(-.97,.65,.16+j*.44,1.94,.06,.32,_ink,id:id);for(var i=0;i<3;i++){final p=MeshBuilder();_car(p,id,c:[_red,_navy,_gold][i]);_place(b,p,id,-.65+i*.65,.72,.17+j*.44,s:.35);}}
 }else if(kind==124||kind==125){b.box(-.43,-.36,h+.08,.86,.72,.19,_stone,id:id);}
}
const _blueCity=Color(0xff557eaf);
void _worship(MeshBuilder b,String id,int kind){
 _ground(b,id);
 b.box(-.89,-.60,.08,1.78,1.20,1.05,_wall,id:id);
 _door(b,id,0,h:.76);
 for(final x in [-.57,.57])_window(b,id,x,.40,.26,.58);
 if(kind==123){
  _oval(b,id,0,0,1.32,.65,.55,.42,_green);
  b.cylinder(.93,-.38,.08,.16,1.95,_wall,id:id,sides:20);
  b.cylinder(.93,-.38,1.60,.23,.10,_gold,id:id,sides:20);
  b.cylinder(.93,-.38,2.03,.18,.26,_green,id:id,sides:20,topRadius:.025);
 }else{
  _roof(b,id,1.96,1.33,1.13,_wood);
  if(kind==6){b.box(-.19,-.53,1.13,.38,.42,.63,_wall,id:id);b.cylinder(0,-.32,1.76,.28,.49,_wood,id:id,sides:4,topRadius:.015);_cross(b,id,0,-.32,2.36,.49,_gold);}
  else{for(var j=0;j<2;j++){final p=[for(var i=0;i<3;i++)V3(.19*math.cos(i*math.pi*2/3+j*math.pi/3),.67,1.35+.19*math.sin(i*math.pi*2/3+j*math.pi/3))];for(var i=0;i<3;i++)_rod(b,id,p[i],p[(i+1)%3],.017,_navy);}}
 }
}
void _roadScene(MeshBuilder b,String id,int kind){
 _ground(b,id,c:_road);
 if(kind==5){
  for(final x in [-.75,.75])b.box(x-.025,-.78,.085,.05,1.56,.015,_white,id:id);
  b.box(-.75,-.78,.085,1.50,.05,.015,_white,id:id);
  final p=MeshBuilder();_car(p,id,c:_navy);_place(b,p,id,0,0,.085,s:.86,yaw:math.pi/2);
 }else if(kind==8){
  for(var i=0;i<7;i++)b.box(-1.30+i*.37,-.30,.085,.25,.60,.015,_white,id:id);
  _person(b,id,0,0,s:.80,c:_red);
 }else if(kind==9){
  for(var i=0;i<4;i++)b.box(-1.35+i*.73,-.035,.085,.44,.07,.012,_gold,id:id);
  final p=MeshBuilder();_car(p,id);_place(b,p,id,.55,.38,.08,s:.76);
 }else if(kind==10||kind==126){
  b.box(-1.50,-1.05,.08,3.0,.57,.16,_stone,id:id);
  for(var i=0;i<7;i++)b.box(-1.48+i*.42,-.48,.08,.40,.10,.15,kind==10?_gold:_stone,id:id);
  if(kind==126){_person(b,id,-.50,-.75,s:.70);_tree(b,id,.93,-.74,s:.65);}
 }else{
  b.box(-1.5,-1.05,.08,1.48,1.07,.14,_stone,id:id);
  for(var i=0;i<4;i++)b.box(.15+i*.30,-.02,.085,.19,.36,.014,_white,id:id);
  _lamp(b,id,-.17,-.18,s:.80);
 }
}
void _traffic(MeshBuilder b,String id){
 b.cylinder(0,0,.05,.18,.12,_stone,id:id,sides:24);
 _rod(b,id,const V3(0,0,.17),const V3(0,0,1.40),.045,_ink);
 b.box(-.21,-.16,1.07,.42,.32,.86,_ink,id:id);
 for(var i=0;i<3;i++)_rod(b,id,V3(0,.16,1.23+i*.25),V3(0,.21,1.23+i*.25),.11,[_green,_gold,_red][i]);
}
MeshBuilder _city(String id){
 final b=MeshBuilder(),n=int.parse(id.split('_').last);
 if(id.startsWith('t066_')){
  switch(n){
   case 2:_shop(b,id,'cafe',_wood);break;
   case 4:_ground(b,id);b.box(-1.04,-.65,.08,2.08,.24,1.24,_glass,id:id);b.box(-1.10,-.67,1.32,2.20,.76,.14,_navy,id:id);for(var i=0;i<3;i++){final p=MeshBuilder();_car(p,id,c:[_red,_navy,_gold][i]);_place(b,p,id,-.86+i*.85,.38,.08,s:.61);}break;
   case 6:case 9:case 123:_worship(b,id,n);break;
   case 8:_ground(b,id,c:_green);_tree(b,id,-.96,-.58);_tree(b,id,.94,-.44);b.box(-.20,-1.04,.084,.40,2.08,.013,_stone,id:id);_bench(b,id,.70,.51);break;
   case 12:_ground(b,id);b.box(-1.14,-.60,1.56,2.28,1.22,.13,_red,id:id);for(final x in [-.90,.90])b.box(x-.055,-.47,.08,.11,.11,1.48,_stone,id:id);for(final x in [-.42,.42]){b.box(x-.19,-.20,.08,.38,.39,.86,_white,id:id);b.box(x-.13,.201,.67,.26,.025,.17,_ink,id:id);_rod(b,id,V3(x+.20,0,.80),V3(x+.25,.20,.32),.023,_ink);}break;
   case 13:_shop(b,id,'furniture',_wood);break;
   case 14:_shop(b,id,'hardware',_navy);break;
   case 15:_shop(b,id,'barber',_red);break;
   case 116:_shop(b,id,'bakery',_gold);break;
   case 120:_shop(b,id,'market',_green);break;
   default:_building(b,id,n);
  }
  return b;
 }
 if(id.startsWith('t068_')){
  switch(n){
   case 1:_shop(b,id,'music',_purple);break;
   case 2:_shop(b,id,'jewelry',_gold);break;
   case 3:_shop(b,id,'candy',_pink);break;
   case 4:_shop(b,id,'books',_wood);break;
   case 5:_shop(b,id,'toys',_gold);break;
   case 6:_shop(b,id,'pet',_green);break;
   case 7:_shop(b,id,'cards',_pink);break;
   case 8:_shop(b,id,'optics',_navy);break;
   case 9:_shop(b,id,'travel',_glass);break;
   case 10:_shop(b,id,'shoes',_wood);break;
   case 11:_fountain(b,id);break;
   case 12:_shop(b,id,'florist',_green);break;
   case 113:_shop(b,id,'department',_navy);break;
   case 114:_ground(b,id);for(final x in [-.68,.68]){b.cylinder(x,0,.08,.055,.65,_stone,id:id,sides:16);b.cylinder(x,0,.73,.45,.08,_wood,id:id,sides:24);_cup(b,id,x,0,.81,s:.85);_bench(b,id,x,.62,s:.72);}break;
   case 115:_shop(b,id,'video',_purple);break;
   case 116:_shop(b,id,'hair',_purple);break;
   case 117:_shop(b,id,'maternity',_pink);break;
   case 118:_shop(b,id,'electronics',_blueCity);break;
   case 119:b.box(-.57,-.17,.05,1.14,.34,1.52,_stone,id:id);b.box(-.49,.175,.33,.98,.025,1.09,_white,id:id);for(var i=0;i<4;i++)for(var j=0;j<3;j++)b.box(-.42+i*.22,.205,.44+j*.29,.16,.016,.21,[_green,_gold,_pink,_navy][(i+j)%4],id:id);break;
   case 120:_shop(b,id,'ice',_pink);break;
   case 121:for(var i=0;i<11;i++)b.box(-1.02+i*.19,-.39,.08,.20,.78,.14+i*.12,_stone,id:id);for(final y in [-.43,.43])_rod(b,id,V3(-1.02,y,.50),V3(1.10,y,1.84),.047,_ink);break;
   case 122:_ground(b,id);b.box(-.64,-.39,.08,1.28,.78,.75,_navy,id:id);b.box(-.72,-.46,.83,1.44,.92,.10,_white,id:id);_person(b,id,0,-.45,s:.76);b.box(-.09,.47,1.02,.18,.04,.44,_glass,id:id);break;
  }
  return b;
 }
 switch(n){
 case 1:_shop(b,id,'laundry',_blueCity);break;
 case 2:_shop(b,id,'pharmacy',_green);break;
 case 3:_shop(b,id,'grocery',_gold);break;
 case 4:_shop(b,id,'photo',_purple);break;
 case 5:case 8:case 9:case 10:case 117:case 126:_roadScene(b,id,n);break;
 case 6:_traffic(b,id);break;
 case 7:_ground(b,id);_person(b,id,0,0,s:1.4,c:_red);break;
 case 11:_shop(b,id,'news',_navy);break;
 case 12:
  b.box(-.43,-.29,.05,.86,.58,.99,_blueCity,id:id);
  _oval(b,id,0,0,1.04,.43,.29,.26,_blueCity);
  b.box(-.28,.294,.84,.56,.025,.10,_ink,id:id);
  b.box(-.23,.323,.53,.46,.015,.20,_white,id:id);break;
 case 13:_ground(b,id);b.box(-.77,-.45,.08,1.54,.90,1.36,_wall,id:id);b.box(-.49,.454,.58,.98,.025,.60,_glass,id:id);b.box(-.56,.49,.54,1.12,.20,.07,_stone,id:id);break;
 case 14:_shop(b,id,'food',_red);break;
 case 15:_car(b,id,c:_gold,kind:1,length:2.50,height:.55);break;
 case 116:_ground(b,id);_bench(b,id,0,-.18,s:1.3);for(final x in [-.79,.79])_rod(b,id,V3(x,-.53,.08),V3(x,-.53,1.39),.04,_navy);b.box(-.85,-.56,1.39,1.70,.87,.09,_glass,id:id);break;
 case 118:b.cylinder(0,0,.05,.09,.13,_stone,id:id,sides:20);_rod(b,id,const V3(0,0,.18),const V3(0,0,1.17),.047,_stone);_oval(b,id,0,0,1.35,.22,.15,.30,_navy);b.box(-.11,.151,1.41,.22,.025,.13,_white,id:id);break;
 case 119:
  for(final x in [-.56,.56]){_rod(b,id,V3(x,-.065,.30),V3(x,.065,.30),.26,_ink);_rod(b,id,V3(x,-.074,.30),V3(x,.074,.30),.13,_stone);}
  _rod(b,id,const V3(-.56,0,.30),const V3(0,0,.61),.06,_red);_rod(b,id,const V3(0,0,.61),const V3(.56,0,.30),.06,_red);_oval(b,id,-.10,0,.65,.29,.13,.12,_red);b.box(-.49,-.13,.75,.44,.26,.09,_ink,id:id);_rod(b,id,const V3(.42,0,.43),const V3(.30,0,.93),.045,_stone);_rod(b,id,const V3(.30,-.25,.93),const V3(.30,.25,.93),.035,_ink);break;
 case 120:_shop(b,id,'donut',_pink);break;
 case 121:b.box(-.36,-.19,.05,.72,.38,1.35,_navy,id:id);b.box(-.24,.196,.91,.48,.025,.27,_white,id:id);for(var i=0;i<3;i++)for(var j=0;j<4;j++)b.box(-.17+i*.14,.225,.42+j*.10,.09,.025,.06,_stone,id:id);_rod(b,id,const V3(-.35,.24,.47),const V3(-.35,.24,1.02),.075,_ink);break;
 case 123:_lamp(b,id,0,0,s:1.05);break;
 case 124:_shop(b,id,'dryclean',_navy);break;
 case 125:_shop(b,id,'nail',_pink);break;
 case 127:_car(b,id,c:_green,kind:2,length:2.18,height:.58);b.box(-1.12,-.31,.48,.64,.62,.61,_stone,id:id);break;
 case 128:b.cylinder(0,0,.05,.31,.10,_red,id:id,sides:24);b.cylinder(0,0,.15,.20,.73,_red,id:id,sides:24);_oval(b,id,0,0,.91,.23,.23,.14,_red);for(final q in [-1.0,1.0])_rod(b,id,V3(0,0,.58),V3(q*.36,0,.58),.13,_red);break;
 case 129:_rod(b,id,const V3(0,0,.05),const V3(0,0,1.42),.037,_stone);b.box(-.47,-.055,1.05,.94,.11,.48,_green,id:id);_rod(b,id,const V3(-.30,.06,1.29),const V3(.26,.06,1.29),.025,_white);_rod(b,id,const V3(.26,.06,1.29),const V3(.12,.06,1.40),.025,_white);_rod(b,id,const V3(.26,.06,1.29),const V3(.12,.06,1.18),.025,_white);break;
 case 130:case 131:
  b.box(-.61,-.30,.34,1.22,.60,.42,_wood,id:id);
  for(final x in [-.46,.46])_rod(b,id,V3(x,-.37,.25),V3(x,.37,.25),.23,_ink);
  _rod(b,id,const V3(.61,0,.67),const V3(.98,0,.83),.043,_stone);
  for(var i=0;i<4;i++)_oval(b,id,-.43+i*.28,0,.83,.12,.11,.10,[_green,_red,_gold][i%3]);
  if(n==130){_person(b,id,-.78,-.42,s:.94,c:_navy);_rod(b,id,const V3(0,-.24,.76),const V3(0,-.24,1.64),.033,_stone);b.cylinder(0,-.24,1.64,.77,.20,_red,id:id,sides:24,topRadius:.025);}
  break;
 }
 return b;
}
String? cityStudyNote(String id)=>cityIds.contains(id)
 ?'Illustrative urban example. Buildings and shops vary by location; study the named feature or context.':null;
