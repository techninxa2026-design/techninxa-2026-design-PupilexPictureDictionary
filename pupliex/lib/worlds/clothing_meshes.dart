import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'mesh_world.dart';
import 'food_geometry.dart';

/// Original garment geometry: unoccupied garments, folds, tailoring and accessories.
const clothingOneIds=<String>{'t049_01','t049_02','t049_03','t049_04','t049_05','t049_06','t049_07','t049_09','t049_010','t049_011','t049_012','t049_013','t049_014','t049_015','t049_116','t049_117','t049_118','t049_119','t049_120','t049_121','t049_122','t049_123','t049_124','t049_125','t049_126','t049_127','t049_128','t049_129'};
const clothingTwoIds=<String>{'t050_01','t050_02','t050_03','t050_04','t050_05','t050_06','t050_07','t050_08','t050_09','t050_010','t050_011','t050_012','t050_013','t050_014','t050_015','t050_016','t050_017','t050_018','t050_019','t050_020','t050_021','t050_022','t050_023','t050_024','t050_025','t050_026','t050_027'};
const clothingThreeIds=<String>{'t051_01','t051_02','t051_03','t051_04','t051_05','t051_06','t051_07','t051_08','t051_09','t051_010','t051_011','t051_012','t051_013','t051_014','t051_015','t051_016','t051_017','t051_018','t051_019','t051_020','t051_021','t051_022','t051_023','t051_024','t051_025','t051_026','t051_027'};
const accessoryIds=<String>{'t052_01','t052_02','t052_05','t052_012','t052_013','t052_014','t052_015','t052_016','t052_017','t052_018','t052_019','t052_020','t052_021','t052_022','t052_023','t052_024','t052_16','t052_17','t052_18','t052_19','t052_110','t052_111','t052_125','t052_126','t052_127','t052_129','t052_130','t052_131','t052_132','t052_133','t052_134','t052_135','t052_136','t052_137','t052_138','t052_139','t052_142','t052_143'};
const clothingIds=<String>{...clothingOneIds,...clothingTwoIds,...clothingThreeIds,...accessoryIds};
List<MeshFace> clothingFaces(String id)=>clothingIds.contains(id)
 ?studyGeometryCache.putIfAbsent(id,()=>List.unmodifiable((clothingThreeIds.contains(id)?_sleepwear(id):accessoryIds.contains(id)?_accessory(id):_clothing(id)).faces)):const [];
const _navy=Color(0xff344968),_denim=Color(0xff497da2),_pink=Color(0xffc6788b),
 _mint=Color(0xff63a69b),_tan=Color(0xffc6a16e),_ivory=Color(0xfff2eddb),
 _gold=Color(0xffd9b857),_charcoal=Color(0xff3a3c46),_purple=Color(0xff8272a4),
 _scarlet=Color(0xffb95851),_leather=Color(0xff835a44),_gray=Color(0xffa5afb8);
/// Convex shaped cloth panel in the x/z plane with front and back.
void _panel(MeshBuilder b,String id,List<Offset> p,double y,double d,Color c){
 final a=p.map((v)=>V3(v.dx,y,v.dy)).toList(),q=p.map((v)=>V3(v.dx,y+d,v.dy)).toList();
 b.face(a.reversed.toList(),c,id:id);b.face(q,c,id:id);
 for(var i=0;i<a.length;i++){final j=(i+1)%a.length;b.face([a[i],a[j],q[j],q[i]],c,id:id);}
}
void _strip(MeshBuilder b,String id,double x1,double z1,double x2,double z2,double w,double y,Color c){
 final dx=x2-x1,dz=z2-z1,l=math.sqrt(dx*dx+dz*dz);
 if(l==0)return;
 final u=w*dz/l/2,v=-w*dx/l/2;
 _panel(b,id,[Offset(x1-u,z1-v),Offset(x2-u,z2-v),Offset(x2+u,z2+v),Offset(x1+u,z1+v)],y,.015,c);
}
void _top(MeshBuilder b,String id,Color c,{double z=0,double s=1,double length=1.18,double sleeve=.90,double width=.48,
 int neck=0,bool buttons=false,bool jacket=false,bool knit=false,bool hood=false,bool quilt=false,bool belt=false,bool pocket=false,bool lapels=false,bool cuff=false}){
 final w=width*s,h=length*s,y=.12*s,d=.29*s;
 _panel(b,id,[Offset(-w*.85,z),Offset(w*.85,z),Offset(w,z+h*.70),Offset(w*.84,z+h),Offset(-w*.84,z+h),Offset(-w,z+h*.70)],-y,d,c);
 final collar=Color.lerp(c,_ivory,.24)!;
 for(final sign in [-1.0,1.0]){
  if(sleeve>0){
   final a=Offset(sign*w*.80,z+h*.98),q=Offset(sign*(w+.27*s),z+h*.72),e=Offset(sign*(w+.40*s),z+h*.72-sleeve*s),f=Offset(sign*(w+.13*s),z+h*.74-sleeve*s);
   _panel(b,id,[a,q,e,f],-y,d*.85,c);
   if(cuff)_strip(b,id,e.dx,e.dy+.045*s,f.dx,f.dy+.045*s,.08*s,y+.015,collar);
  }
  if(jacket||lapels){
   _panel(b,id,[Offset(sign*.08*s,z+h),Offset(sign*w*.66,z+h*.94),Offset(sign*.22*s,z+h*.70),Offset(sign*.33*s,z+h*.60),Offset(sign*.045*s,z+h*.40)],y+.018,.025,collar);
  }
  if(pocket){_panel(b,id,[Offset(sign*.16*s,z+.20*s),Offset(sign*.38*s,z+.20*s),Offset(sign*.38*s,z+.43*s),Offset(sign*.16*s,z+.43*s)],y+.025,.03,collar);}
 }
 if(neck==1)b.vessel(0,0,z+h-.025*s,.19*s,.20*s,c,_charcoal,id:id,wall:.045*s,sides:24);
 else if(neck==2){
  for(final sign in [-1.0,1.0])_panel(b,id,[Offset(0,z+h-.25*s),Offset(sign*.27*s,z+h),Offset(sign*.11*s,z+h-.03*s)],y+.036,.02,_charcoal);
 }else if(neck==3){
  for(final sign in [-1.0,1.0])_panel(b,id,[Offset(sign*.035*s,z+h-.17*s),Offset(sign*.25*s,z+h-.02*s),Offset(sign*.12*s,z+h+.035*s)],y+.036,.02,collar);
 }else _strip(b,id,-.19*s,z+h-.055*s,.19*s,z+h-.055*s,.07*s,y+.024,collar);
 if(buttons||jacket){
  _strip(b,id,0,z+.03*s,0,z+h-.12*s,.035*s,y+.032,_charcoal);
  for(var i=0;i<4;i++)foodRod(b,id,V3(.035*s,y+.032,z+h*.22+i*h*.15),V3(.035*s,y+.062,z+h*.22+i*h*.15),.027*s,_ivory);
 }
 if(knit)for(var i=0;i<13;i++){
  final x=-w*.68+i*w*1.36/12;
  _strip(b,id,x,z+.02*s,x,z+.13*s,.018*s,y+.023,collar);
 }
 if(quilt)for(var i=1;i<=5;i++){
  final zz=z+h*i/6;
  _strip(b,id,-w*.83,zz,w*.83,zz,.035*s,y+.028,Color.lerp(c,_charcoal,.20)!);
 }
 if(hood){
  for(var i=0;i<18;i++){
   V3 p(int j){final a=j*math.pi/18;return V3(.30*s*math.cos(a),-.04*s,z+h+.36*s*math.sin(a));}
   foodRod(b,id,p(i),p(i+1),.095*s,c,sides:12);
  }
 }
 if(belt){_strip(b,id,-w*.90,z+h*.45,w*.90,z+h*.45,.095*s,y+.04,collar);b.box(-.07*s,y+.05,z+h*.45-.06*s,.14*s,.045,.12*s,_gold,id:id);}
}
void _pants(MeshBuilder b,String id,Color c,{double z=0,double s=1,double length=1.35,double leg=.23,bool jeans=false,bool cuffs=false,bool pockets=true}){
 final h=length*s,w=leg*s;
 _panel(b,id,[Offset(-.46*s,z+h*.78),Offset(.46*s,z+h*.78),Offset(.42*s,z+h),Offset(-.42*s,z+h)],-.13*s,.26*s,c);
 for(final sign in [-1.0,1.0]){
  final x=sign*.23*s;
  _panel(b,id,[Offset(x-w,z),Offset(x+w,z),Offset(sign*.46*s,z+h*.78),Offset(sign*.025*s,z+h*.78)],-.13*s,.26*s,c);
  if(cuffs)_strip(b,id,x-w,z+.055*s,x+w,z+.055*s,.09*s,.15*s,Color.lerp(c,_ivory,.35)!);
  if(pockets)_strip(b,id,sign*.11*s,z+h*.94,sign*.37*s,z+h*.81,.035*s,.15*s,_charcoal);
  if(jeans)_strip(b,id,sign*.38*s,z+h*.77,sign*.36*s,z+.05*s,.016*s,.15*s,_tan);
 }
 _strip(b,id,-.42*s,z+h*.94,.42*s,z+h*.94,.09*s,.15*s,Color.lerp(c,_charcoal,.20)!);
}
void _skirt(MeshBuilder b,String id,Color c,{double z=0,double s=1,double h=.92,double width=.76,bool pleats=false}){
 final r=width*s,hh=h*s;
 for(var i=0;i<32;i++){
  final a=i*math.pi/16,q=(i+1)*math.pi/16,k=pleats&&i.isOdd ? .88 : 1.0,kk=pleats&&i.isEven ? .88 : 1.0;
  b.face([V3(r*k*math.cos(a),.27*s*k*math.sin(a),z),V3(r*kk*math.cos(q),.27*s*kk*math.sin(q),z),V3(.38*s*math.cos(q),.17*s*math.sin(q),z+hh),V3(.38*s*math.cos(a),.17*s*math.sin(a),z+hh)],i.isEven?c:Color.lerp(c,_charcoal,.08)!,id:id);
 }
 b.vessel(0,0,z+hh,.38*s,.07*s,c,_charcoal,id:id,wall:.04*s,sides:32);
}
void _dress(MeshBuilder b,String id,Color c,{double h=1.0,double sleeve=.27,double width=.73,bool belt=false,bool pleats=false,bool neck=false}){
 _skirt(b,id,c,h:h,width:width,pleats:pleats);
 _top(b,id,c,z:h,s:.88,length:.88,sleeve:sleeve,width:.43,neck:neck?2:0,belt:belt);
}
void _suit(MeshBuilder b,String id,{bool vest=false,bool tux=false}){
 _pants(b,id,tux?_charcoal:_navy,s:.85,length:1.3,leg:.19);
 _top(b,id,tux?_charcoal:_navy,z:1.12,s:.94,sleeve:.88,jacket:true,buttons:true,pocket:true,lapels:true);
 _panel(b,id,const [Offset(-.23,2.20),Offset(.23,2.20),Offset(.12,1.72),Offset(-.12,1.72)],.18,.025,_ivory);
 if(vest)_panel(b,id,const [Offset(-.20,1.79),Offset(.20,1.79),Offset(.18,1.31),Offset(-.18,1.31)],.20,.02,_gray);
 if(tux){for(final sign in [-1.0,1.0])_panel(b,id,[const Offset(0,2.08),Offset(sign*.18,2.15),Offset(sign*.18,2.01)],.23,.02,_charcoal);}
 else _panel(b,id,const [Offset(-.065,2.15),Offset(.065,2.15),Offset(.12,1.79),Offset(0,1.69),Offset(-.12,1.79)],.23,.02,_scarlet);
}
void _bib(MeshBuilder b,String id,Color c,{bool jumper=false}){
 if(jumper)_skirt(b,id,c,h:1.10,pleats:true);else _pants(b,id,c,length:1.25,jeans:true);
 _panel(b,id,const [Offset(-.35,1.13),Offset(.35,1.13),Offset(.29,1.77),Offset(-.29,1.77)],-.13,.30,c);
 for(final s in [-1.0,1.0]){
  _strip(b,id,s*.22,1.72,s*.31,2.10,.13,.15,c);
  foodRod(b,id,V3(s*.22,.16,1.72),V3(s*.22,.20,1.72),.045,_gold);
 }
 b.box(-.20,.18,1.30,.40,.045,.25,Color.lerp(c,_ivory,.20)!,id:id);
}
void _hat(MeshBuilder b,String id,Color c,{bool cap=false,bool straw=false,bool knit=false}){
 if(cap){
  foodOval(b,id,0,0,.08,.61,.59,.31,c);
  foodOval(b,id,0,.49,.06,.53,.48,.045,c);
  b.cylinder(0,0,.70,.055,.045,c,id:id,sides:16);
 }else if(knit){
  foodOval(b,id,0,0,.05,.50,.49,.50,c);
  b.vessel(0,0,.05,.52,.21,c,_charcoal,id:id,wall:.05,sides:32);
  for(var i=0;i<24;i++){
   final a=i*math.pi/12;foodRod(b,id,V3(.52*math.cos(a),.52*math.sin(a),.08),V3(.52*math.cos(a),.52*math.sin(a),.24),.015,_ivory);
  }
  foodOval(b,id,0,0,1.04,.16,.16,.16,_ivory);
 }else{
  b.vessel(0,0,.04,straw ? .94 : .78,.07,c,c,id:id,wall:.03,sides:48);
  b.cylinder(0,0,.11,.52,.53,c,id:id,sides:40,topRadius:.42);
  b.cylinder(0,0,.12,.53,.12,_charcoal,id:id,sides:40);
  if(straw)for(var i=0;i<7;i++)b.cylinder(0,0,.25+i*.055,.53-i*.012,.014,_tan,id:id,sides:40);
 }
}
void _glove(MeshBuilder b,String id,double x,Color c,{bool mitten=false}){
 _panel(b,id,[Offset(x-.20,.10),Offset(x+.20,.10),Offset(x+.24,.59),Offset(x-.24,.59)],-.09,.18,c);
 _panel(b,id,[Offset(x-.18,.36),Offset(x-.39,.55),Offset(x-.32,.80),Offset(x-.12,.60)],-.08,.16,c);
 if(mitten)foodOval(b,id,x,0,.52,.24,.11,.35,c);
 else for(var i=0;i<4;i++){
  final xx=x-.17+i*.11;
  foodRod(b,id,V3(xx,0,.55),V3(xx,0,.91-(i-1.5).abs()*.075),.056,c);
 }
 b.box(x-.21,-.10,.04,.42,.20,.17,Color.lerp(c,_ivory,.28)!,id:id);
}
void _boot(MeshBuilder b,String id,double x,Color c){
 foodOval(b,id,x,.22,.04,.27,.48,.14,c);
 b.cylinder(x,-.05,.22,.26,1.04,c,id:id,sides:28,topRadius:.31);
 b.vessel(x,-.05,1.26,.31,.10,c,_charcoal,id:id,wall:.06,sides:28);
 b.box(x-.27,-.30,.025,.54,.83,.08,_charcoal,id:id);
 for(var i=0;i<6;i++)b.box(x-.25,-.28+i*.12,.025,.50,.04,.045,_gray,id:id);
}
MeshBuilder _clothing(String id){
 final b=MeshBuilder();
 switch(id){
 case 't049_01':_suit(b,id,vest:true);break;
 case 't049_02':_suit(b,id);break;
 case 't049_03':_dress(b,id,_pink,belt:true);break;
 case 't049_04':_top(b,id,_ivory,buttons:true,neck:3,cuff:true);break;
 case 't049_05':_pants(b,id,_denim,jeans:true,cuffs:true);break;
 case 't049_06':_top(b,id,_tan,jacket:true,pocket:true,lapels:true);break;
 case 't049_07':_top(b,id,_purple,neck:1,knit:true,cuff:true);break;
 case 't049_09':_top(b,id,_pink,neck:3,buttons:true,sleeve:.43,width:.44);break;
 case 't049_010':_skirt(b,id,_navy,pleats:true);break;
 case 't049_011':_top(b,id,_mint,knit:true,cuff:true,neck:2);break;
 case 't049_012':_top(b,id,_scarlet,sleeve:.23);break;
 case 't049_013':_pants(b,id,_tan,length:.64,leg:.24,cuffs:true);break;
 case 't049_014':_top(b,id,_gray,knit:true,cuff:true,width:.54);break;
 case 't049_015':_pants(b,id,_gray,leg:.21,cuffs:true,pockets:false);break;
 case 't049_116':_pants(b,id,_mint,length:1.18);_top(b,id,_mint,z:1.17,length:1.05,buttons:true,sleeve:.63,belt:true);break;
 case 't049_117':_pants(b,id,_navy,length:1.1,s:.88);_top(b,id,_ivory,z:.97,s:.88,neck:3,buttons:true,pocket:true,sleeve:.30);b.box(-.35,.18,1.70,.19,.03,.10,_gold,id:id);break;
 case 't049_118':_bib(b,id,_navy,jumper:true);break;
 case 't049_119':_dress(b,id,_mint,h:1.2,width:.86,sleeve:.30);foodOval(b,id,0,.01,1.05,.46,.33,.40,_mint);break;
 case 't049_120':_top(b,id,_navy,neck:3,sleeve:.24,knit:true);break;
 case 't049_121':_bib(b,id,_denim);break;
 case 't049_122':_top(b,id,_purple,length:1.65,width:.50,sleeve:.55,neck:2);break;
 case 't049_123':_pants(b,id,_charcoal,leg:.14,length:1.56,pockets:false);break;
 case 't049_124':_top(b,id,_tan,sleeve:0,buttons:true,neck:2,pocket:true);break;
 case 't049_125':_pants(b,id,_pink,length:.85,leg:.36,pockets:false);break;
 case 't049_126':_top(b,id,_denim,sleeve:.29,neck:3,buttons:true,pocket:true);break;
 case 't049_127':_top(b,id,_purple,buttons:true,knit:true,neck:2,cuff:true);break;
 case 't049_128':_suit(b,id,tux:true);break;
 case 't049_129':_dress(b,id,_scarlet,h:1.78,width:1.0,sleeve:0,pleats:true,neck:true);break;
 case 't050_01':_hat(b,id,_charcoal);break;
 case 't050_02':_top(b,id,_tan,length:1.98,sleeve:.88,jacket:true,belt:true,pocket:true);break;
 case 't050_03':_top(b,id,_leather,jacket:true,cuff:true,pocket:true);break;
 case 't050_04':
  foodOval(b,id,0,0,.05,.68,.62,.62,_ivory);
  for(var j=0;j<12;j++)for(var i=0;i<16;i++){
   final a=i*math.pi/8,z=.20+j*.084,r=.62*math.sqrt(math.max(.08,1-math.pow((z-.65)/.66,2)));
   foodRod(b,id,V3(r*math.cos(a),r*math.sin(a),z),V3(r*math.cos(a+.36),r*math.sin(a+.36),z+.055),.033,j.isEven?_ivory:_tan,sides:8);
  }break;
 case 't050_05':_glove(b,id,-.48,_leather);_glove(b,id,.48,_leather);break;
 case 't050_06':_hat(b,id,_navy,cap:true);break;
 case 't050_07':_top(b,id,_denim,jacket:true,pocket:true,cuff:true);break;
 case 't050_08':_top(b,id,_mint,length:1.64,jacket:true,hood:true,pocket:true,cuff:true);break;
 case 't050_09':_glove(b,id,-.48,_scarlet,mitten:true);_glove(b,id,.48,_scarlet,mitten:true);break;
 case 't050_010':_hat(b,id,_purple,knit:true);break;
 case 't050_011':_pants(b,id,_purple,length:1.60,leg:.14,pockets:false);for(final x in [-.23,.23])foodOval(b,id,x,.12,.02,.16,.22,.09,_purple);break;
 case 't050_012':
  for(var i=0;i<22;i++){
   V3 p(int j){final a=j*math.pi/22;return V3(.58*math.cos(a),0,.35+.70*math.sin(a));}
   foodRod(b,id,p(i),p(i+1),.055,_charcoal);
  }
  for(final x in [-.58,.58])foodOval(b,id,x,0,.05,.20,.26,.28,_pink);break;
 case 't050_013':_top(b,id,_navy,sleeve:0,quilt:true,jacket:true);break;
 case 't050_014':
  for(var j=0;j<14;j++)for(var i=0;i<32;i++){
   if(j>=7&&j<=9&&i>=4&&i<=12)continue;
   if(j>=3&&j<=4&&i>=6&&i<=10)continue;
   V3 p(int k,int l){final a=k*math.pi/16,z=.04+l*.11,r=.46*math.sqrt(math.max(.08,1-math.pow((l-7)/8,2)));return V3(r*math.cos(a),r*.86*math.sin(a),z);}
   b.face([p(i,j),p(i+1,j),p(i+1,j+1),p(i,j+1)],_charcoal,id:id);
  }break;
 case 't050_015':_top(b,id,_scarlet,quilt:true,jacket:true,hood:true,width:.56);break;
 case 't050_016':
  for(var i=0;i<32;i++){
   final a=i*math.pi/16,q=(i+1)*math.pi/16;
   b.face([const V3(0,0,1.57),V3(.99*math.cos(a),.99*math.sin(a),1.07),V3(.99*math.cos(q),.99*math.sin(q),1.07)],i~/4%2==0?_navy:_mint,id:id);
   foodRod(b,id,const V3(0,0,1.52),V3(.99*math.cos(a),.99*math.sin(a),1.07),.011,_gray);
  }
  foodRod(b,id,const V3(0,0,.27),const V3(0,0,1.65),.045,_gray);
  for(var i=0;i<14;i++){
   V3 p(int j){final a=math.pi+j*math.pi/14;return V3(.17+.17*math.cos(a),0,.27+.17*math.sin(a));}
   foodRod(b,id,p(i),p(i+1),.051,_charcoal);
  }break;
 case 't050_017':_top(b,id,_gold,length:1.78,jacket:true,hood:true,pocket:true);break;
 case 't050_018':
  _panel(b,id,const [Offset(-1.12,.45),Offset(1.12,.45),Offset(.32,1.64),Offset(-.32,1.64)],-.15,.30,_mint);
  for(var i=0;i<15;i++)_strip(b,id,-1.0+i*.14,.45,-1.0+i*.14,.28,.045,.10,_ivory);
  b.vessel(0,0,1.61,.22,.12,_mint,_charcoal,id:id,wall:.04,sides:24);break;
 case 't050_019':_boot(b,id,-.42,_gold);_boot(b,id,.42,_gold);break;
 case 't050_020':_top(b,id,_tan,length:1.8,jacket:true,lapels:true,belt:true,pocket:true);for(var i=0;i<4;i++)foodRod(b,id,V3(-.23,.15,.65+i*.22),V3(-.23,.20,.65+i*.22),.037,_charcoal);break;
 case 't050_021':
  for(final x in [-.42,.42]){
   foodRod(b,id,V3(x,-.07,.48),V3(x,.07,.48),.32,_charcoal,sides:32);
   foodRod(b,id,V3(x,.071,.48),V3(x,.095,.48),.27,_navy,sides:32);
   foodRod(b,id,V3(x+(x<0?-.31:.31),.03,.55),V3(x+(x<0?-.36:.36),-.70,.49),.033,_charcoal);
  }
  foodRod(b,id,const V3(-.12,.04,.56),const V3(.12,.04,.56),.047,_gray);break;
 case 't050_022':_pants(b,id,_mint,length:.63,leg:.23,cuffs:true,pockets:false);_strip(b,id,-.26,.55,.26,.55,.035,.17,_ivory);break;
 case 't050_023':_hat(b,id,_gold,straw:true);break;
 case 't050_024':_top(b,id,_denim,jacket:true,hood:true,cuff:true);_strip(b,id,-.4,.82,.4,.82,.13,.18,_ivory);break;
 case 't050_025':_dress(b,id,_ivory,h:.69,sleeve:.32,width:.72,neck:true);_strip(b,id,-.35,.70,.35,.70,.09,.19,_mint);break;
 case 't050_026':
  _panel(b,id,const [Offset(-.40,.45),Offset(.40,.45),Offset(.32,1.25),Offset(-.32,1.25)],-.12,.24,_navy);
  _panel(b,id,const [Offset(-.40,.45),Offset(.40,.45),Offset(.13,.06),Offset(-.13,.06)],-.12,.24,_navy);
  for(final s in [-1.0,1.0])_strip(b,id,s*.25,1.20,s*.27,1.60,.11,.09,_navy);
  _strip(b,id,-.33,.72,.33,.72,.09,.14,_mint);break;
 case 't050_027':_hat(b,id,_scarlet,cap:true);b.box(-.13,.53,.31,.26,.04,.17,_ivory,id:id);break;
 }
 return b;
}
String? clothingStudyNote(String id)=>switch(id){
 't049_01'=>'A three-piece suit includes a matching jacket, trousers and waistcoat.',
 't049_02'=>'This example is a two-piece suit: jacket and trousers.',
 't050_04'=>'Wool is a fiber; its texture is illustrated using a ball of yarn.',
 't050_06'||'t050_027'=>'A baseball cap is a type of cap; categories can overlap.',
 't051_013'||'t051_017'=>'Briefs are a category of underwear; styles can overlap.',
 't051_024'||'t051_025'=>'Knee-highs and knee socks differ by material and use; examples may look similar.',
 't052_012'=>'The outsole is highlighted in gold.',
 't052_013'=>'The heel is highlighted in gold.',
 't052_014'=>'The laces are highlighted in gold.',
 't052_015'=>'The toe area of the shoe is highlighted in gold.',
 _=>null,
};


void _singlet(MeshBuilder b,String id,Color c,{double h=1.1,double w=.44}){
 _panel(b,id,[Offset(-w,0),Offset(w,0),Offset(w*.90,h*.80),Offset(-w*.90,h*.80)],-.11,.22,c);
 for(final s in [-1.0,1.0])_strip(b,id,s*w*.69,h*.76,s*w*.69,h,.14,.08,c);
 _strip(b,id,-w,0,w,0,.06,.14,Color.lerp(c,_ivory,.3)!);
}
void _brief(MeshBuilder b,String id,Color c,{double h=.62,double w=.52,bool narrow=false}){
 final leg=narrow ? .12 : .23;
 _panel(b,id,[Offset(-w,h),Offset(w,h),Offset(w*.82,h*.58),Offset(leg,0),Offset(-leg,0),Offset(-w*.82,h*.58)],-.12,.24,c);
 _strip(b,id,-w,h-.045,w,h-.045,.09,.14,Color.lerp(c,_ivory,.35)!);
 for(final s in [-1.0,1.0])_strip(b,id,s*leg,.025,s*w*.82,h*.58,.045,.14,Color.lerp(c,_ivory,.25)!);
}
void _sock(MeshBuilder b,String id,double x,Color c,{double h=.80,double r=.16,bool rib=true}){
 foodOval(b,id,x,.20,.02,r,.33,.085,c);
 b.cylinder(x,-.06,.10,r,h,c,id:id,sides:24,topRadius:r*1.06);
 b.vessel(x,-.06,.10+h,r*1.06,.075,c,_charcoal,id:id,wall:.025,sides:24);
 if(rib)for(var i=0;i<16;i++){
  final a=i*math.pi/8;
  foodRod(b,id,V3(x+r*math.cos(a),-.06+r*math.sin(a),h-.03),V3(x+r*1.06*math.cos(a),-.06+r*1.06*math.sin(a),h+.16),.009,Color.lerp(c,_ivory,.30)!,sides:6);
 }
}
void _sleepPair(MeshBuilder b,String id,Color c,{bool long=false}){
 final h=long?1.5:1.14;
 _pants(b,id,c,length:h,leg:.21,cuffs:true,pockets:false);
 _top(b,id,c,z:h+.12,length:1.02,sleeve:.70,buttons:!long,neck:long?0:3,knit:long,cuff:true,pocket:!long);
 if(!long)for(var i=0;i<4;i++)_strip(b,id,-.35,h+.33+i*.19,.35,h+.33+i*.19,.035,.17,_ivory);
}
void _sleepSlipper(MeshBuilder b,String id,double x,Color c){
 foodOval(b,id,x,0,.03,.29,.56,.07,_tan);
 foodOval(b,id,x,.20,.16,.28,.34,.17,c);
 for(var i=0;i<14;i++){
  final a=i*math.pi/7;
  foodOval(b,id,x+.23*math.cos(a),.18+.27*math.sin(a),.36,.035,.035,.035,_ivory,sides:8,rows:4);
 }
}
MeshBuilder _sleepwear(String id){
 final b=MeshBuilder();
 switch(id){
 case 't051_01':_brief(b,id,_purple,h:.56);_singlet(b,id,_purple,h:1.31,w:.42);for(final s in [-1.0,1.0])_strip(b,id,s*.34,.42,s*.34,.65,.12,.15,_purple);break;
 case 't051_02':_singlet(b,id,_mint);break;
 case 't051_03':_pants(b,id,_charcoal,length:.78,leg:.18,pockets:false);for(final s in [-1.0,1.0])_strip(b,id,s*.40,.05,s*.40,.60,.045,.16,_mint);break;
 case 't051_04':_sleepPair(b,id,_denim);break;
 case 't051_05':_dress(b,id,_pink,h:1.22,width:.76,sleeve:.12);for(var i=0;i<13;i++)_strip(b,id,-.54+i*.09,.03,-.54+i*.09,.12,.035,.21,_ivory);break;
 case 't051_06':_sleepSlipper(b,id,-.37,_pink);_sleepSlipper(b,id,.37,_pink);break;
 case 't051_07':_pants(b,id,_mint,length:1.18,leg:.23,pockets:false);_top(b,id,_mint,z:1.16,length:1.04,sleeve:.66,neck:0,cuff:true);for(final x in [-.23,.23])foodOval(b,id,x,.13,.02,.24,.36,.11,_mint);_strip(b,id,0,.72,0,2.10,.035,.18,_gray);break;
 case 't051_08':_top(b,id,_ivory,length:1.91,width:.60,sleeve:.85,jacket:true,belt:true,pocket:true);break;
 case 't051_09':_top(b,id,_denim,length:1.63,width:.48,sleeve:.24,buttons:true,neck:3);break;
 case 't051_010':_singlet(b,id,_ivory,h:1.05);break;
 case 't051_011':_sleepPair(b,id,_ivory,long:true);break;
 case 't051_012':_pants(b,id,_denim,length:.65,leg:.27,pockets:false);for(var i=0;i<6;i++)_strip(b,id,-.37+i*.15,.02,-.37+i*.15,.58,.022,.16,_ivory);break;
 case 't051_013':_brief(b,id,_ivory);_strip(b,id,-.09,.15,.12,.46,.022,.16,_gray);break;
 case 't051_014':_brief(b,id,_gray,h:.54,w:.48,narrow:true);for(final s in [-1.0,1.0])_strip(b,id,s*.10,.035,s*.49,.46,.075,-.18,_gray);break;
 case 't051_015':_sock(b,id,-.31,_navy,h:.53);_sock(b,id,.31,_navy,h:.53);break;
 case 't051_016':_brief(b,id,_pink,h:.36,w:.47,narrow:true);break;
 case 't051_017':_brief(b,id,_mint,h:.66,w:.50);break;
 case 't051_018':_brief(b,id,_tan,h:.93,w:.52);for(var i=0;i<5;i++)_strip(b,id,-.35+i*.17,.20,-.35+i*.17,.86,.022,.15,_ivory);break;
 case 't051_019':
  _panel(b,id,const [Offset(-.52,.85),Offset(.52,.85),Offset(.47,.54),Offset(-.47,.54)],-.11,.22,_ivory);
  for(final s in [-1.0,1.0])for(final dx in [.20,.40]){
   _strip(b,id,s*dx,.54,s*dx,.12,.062,.14,_ivory);
   b.box(s*dx-.05,.17,.07,.10,.07,.10,_gray,id:id);
  }break;
 case 't051_020':
  _panel(b,id,const [Offset(-.65,.36),Offset(.65,.36),Offset(.63,.47),Offset(-.63,.47)],-.10,.20,_ivory);
  for(final s in [-1.0,1.0]){
   foodOval(b,id,s*.31,.06,.38,.30,.16,.22,_ivory);
   _strip(b,id,s*.42,.66,s*.45,1.15,.08,.11,_ivory);
  }break;
 case 't051_021':_singlet(b,id,_pink,h:1.18,w:.40);for(final s in [-1.0,1.0])_strip(b,id,s*.28,.91,s*.28,1.25,.045,.15,_ivory);break;
 case 't051_022':_dress(b,id,_ivory,h:1.0,width:.50,sleeve:0);for(final s in [-1.0,1.0])_strip(b,id,s*.24,1.72,s*.26,2.06,.05,.11,_ivory);break;
 case 't051_023':_skirt(b,id,_ivory,h:1.02,width:.57);for(var i=0;i<8;i++)_strip(b,id,-.44+i*.12,.03,-.44+i*.12,.12,.04,.23,_pink);break;
 case 't051_024':_sock(b,id,-.31,_tan,h:1.05,r:.13,rib:false);_sock(b,id,.31,_tan,h:1.05,r:.13,rib:false);break;
 case 't051_025':_sock(b,id,-.31,_ivory,h:1.05);_sock(b,id,.31,_ivory,h:1.05);break;
 case 't051_026':_sock(b,id,-.29,_charcoal,h:1.57,r:.13,rib:false);_sock(b,id,.29,_charcoal,h:1.57,r:.13,rib:false);break;
 case 't051_027':_pants(b,id,_tan,length:1.58,leg:.14,pockets:false);for(final x in [-.23,.23])foodOval(b,id,x,.12,.02,.16,.22,.09,_tan);break;
 }
 return b;
}
/// Footwear studies use separate upper, outsole, heel and lacing geometry.
void _shoe(MeshBuilder b,String id,double x,Color c,{int style=0,int highlight=0,double s=1}){
 final sole=highlight==1?_gold:_charcoal,heel=highlight==2?_gold:_charcoal;
 final tall=style==3||style==6,high=style==1||style==2,laces=style==4||style==5||style==6||style==7;
 foodOval(b,id,x,.03,.04,.32*s,.68*s,.055*s,sole);
 final heelH=high?(style==2 ? .48 : .28):.075;
 b.box(x-.14*s,-.53*s,.02,.28*s,.29*s,heelH*s,heel,id:id);
 foodOval(b,id,x,.30*s,.12*s,.31*s,.37*s,.15*s,highlight==3?_gold:c);
 if(style!=8)foodOval(b,id,x,-.20*s,.12*s,.31*s,.43*s,.22*s,c);
 if(tall){
  b.cylinder(x,-.28*s,.22*s,.29*s,(style==3 ? .95 : .54)*s,c,id:id,sides:28,topRadius:.33*s);
  b.vessel(x,-.28*s,(style==3?1.17:.76)*s,.33*s,.095*s,c,_charcoal,id:id,wall:.045*s,sides:28);
 }else if(style==8){
  for(var j=0;j<2;j++)for(var i=0;i<12;i++){
   V3 p(int k){final a=k*math.pi/12;return V3(x+.31*s*math.cos(a),(.32-j*.47)*s,.14*s+.28*s*math.sin(a));}
   foodRod(b,id,p(i),p(i+1),.058*s,c);
  }
 }else{
  b.vessel(x,-.25*s,.38*s,.24*s,.08*s,c,_charcoal,id:id,wall:.038*s,sides:28);
 }
 if(laces)for(var i=0;i<5;i++){
  final y=(.16-i*.095)*s,z=(.43+(tall?i*.041:0))*s;
  foodRod(b,id,V3(x-.17*s,y,z),V3(x+.17*s,y-.07*s,z),.016*s,highlight==4?_gold:_ivory);
  foodRod(b,id,V3(x+.17*s,y,z),V3(x-.17*s,y-.07*s,z),.016*s,highlight==4?_gold:_ivory);
 }
 if(style==0){b.box(x-.25*s,.01,.40*s,.50*s,.10*s,.045*s,c,id:id);b.box(x-.10*s,.025,.445*s,.20*s,.07*s,.025*s,_gold,id:id);}
 if(style==5||style==7)foodRod(b,id,V3(x-.29*s,.12*s,.20*s),V3(x+.29*s,-.36*s,.25*s),.035*s,_ivory);
}
void _loop(MeshBuilder b,String id,double x,double y,double z,double rx,double rz,double r,Color c,{int n=40}){
 for(var i=0;i<n;i++){
  V3 p(int j){final a=j*math.pi*2/n;return V3(x+rx*math.cos(a),y,z+rz*math.sin(a));}
  foodRod(b,id,p(i),p(i+1),r,c,sides:10);
 }
}
void _bagAccessory(MeshBuilder b,String id,Color c,{double w=1.05,double h=.70,double d=.40,bool tote=false,bool longStrap=false}){
 _panel(b,id,[Offset(-w/2,0),Offset(w/2,0),Offset(w*.46,h),Offset(-w*.46,h)],-d/2,d,c);
 b.box(-w*.48,d/2,h*.56,w*.96,.035,h*.37,Color.lerp(c,_ivory,.15)!,id:id);
 b.box(-.095,d/2+.035,h*.64,.19,.04,.12,_gold,id:id);
 for(final yy in [-d*.42,d*.42])for(var i=0;i<20;i++){
  V3 p(int j){final a=j*math.pi/20;return V3(w*.33*math.cos(a),yy,h+(longStrap ? .85 : tote ? .50 : .28)*math.sin(a));}
  foodRod(b,id,p(i),p(i+1),.044,c);
 }
}
void _beads(MeshBuilder b,String id,Color c,{double r=.085,bool pendant=false}){
 for(var i=0;i<32;i++){
  final a=i*math.pi/16;
  foodOval(b,id,.59*math.cos(a),0,.76+.59*math.sin(a),r,r,r,c,sides:10,rows:6);
 }
 if(pendant)foodRod(b,id,const V3(0,0,.16),const V3(0,0,.03),.036,_gold);
}
void _tieAccessory(MeshBuilder b,String id,Color c,{double w=.22}){
 _panel(b,id,[Offset(-w,0.13),const Offset(0,0),Offset(w,.13),const Offset(.08,1.42),const Offset(-.08,1.42)],-.05,.10,c);
 _panel(b,id,const [Offset(-.14,1.42),Offset(.14,1.42),Offset(.09,1.62),Offset(-.09,1.62)],-.065,.13,c);
 for(var i=0;i<6;i++)_strip(b,id,-w*.66,.23+i*.19,w*.66,.37+i*.19,.042,.065,_ivory);
}
MeshBuilder _accessory(String id){
 final b=MeshBuilder();
 switch(id){
 case 't052_01':
  b.box(-1.15,-.42,0,2.30,.84,.93,_tan,id:id);b.box(-1.20,-.47,.93,2.40,.94,.08,_ivory,id:id);
  b.box(-.84,-.32,1.01,.46,.34,.23,_charcoal,id:id);
  _shoe(b,id,.55,_leather,s:.50);
  // Clerk behind the counter, with visible uniform and name tag.
  foodOval(b,id,.42,-.60,.90,.28,.16,.34,_navy);
  foodOval(b,id,.42,-.60,1.58,.18,.16,.21,_tan);
  foodOval(b,id,.42,-.64,1.89,.19,.15,.08,_charcoal);
  b.box(.30,-.42,1.33,.24,.025,.10,_ivory,id:id);
  for(final s in [-1.0,1.0]){
   foodRod(b,id,V3(.42+s*.21,-.60,1.43),V3(.42+s*.32,-.34,1.16),.065,_navy);
   foodOval(b,id,.42+s*.32,-.33,1.10,.065,.08,.07,_tan);
  }break;
 case 't052_02':
  for(final s in [-1.0,1.0]){
   _strip(b,id,s*.49,.10,s*.27,1.52,.11,.03,_navy);
   _strip(b,id,s*.27,1.52,s*.08,.10,.11,-.13,_navy);
   b.box(s*.49-.07,.04,.03,.14,.07,.13,_gray,id:id);
  }break;
 case 't052_05':
  for(final x in [-.60,.60]){
   b.vessel(x,0,.03,.56,.055,_tan,_tan,id:id,wall:.035,sides:32);
   b.cylinder(x,0,.085,.34,.40,_navy,id:id,sides:28,topRadius:.29);
   b.cylinder(x,0,.12,.35,.09,_scarlet,id:id,sides:28);
  }break;
 case 't052_012':_shoe(b,id,0,_navy,style:5,highlight:1);break;
 case 't052_013':_shoe(b,id,0,_navy,style:2,highlight:2);break;
 case 't052_014':_shoe(b,id,0,_navy,style:4,highlight:4);break;
 case 't052_015':_shoe(b,id,0,_navy,style:4,highlight:3);break;
 case 't052_016':for(final x in [-.39,.39])_shoe(b,id,x,_leather,style:1,s:.88);break;
 case 't052_017':for(final x in [-.39,.39])_shoe(b,id,x,_scarlet,style:2,s:.88);break;
 case 't052_018':_boot(b,id,-.43,_leather);_boot(b,id,.43,_leather);break;
 case 't052_019':for(final x in [-.39,.39])_shoe(b,id,x,_leather,s:.88);break;
 case 't052_020':for(final x in [-.39,.39])_shoe(b,id,x,_charcoal,style:4,s:.88);break;
 case 't052_021':for(final x in [-.39,.39])_shoe(b,id,x,_tan,style:6,s:.88);break;
 case 't052_022':for(final x in [-.39,.39])_shoe(b,id,x,_ivory,style:5,s:.88);break;
 case 't052_023':for(final x in [-.39,.39])_shoe(b,id,x,_denim,style:7,s:.88);break;
 case 't052_024':for(final x in [-.39,.39])_shoe(b,id,x,_tan,style:8,s:.88);break;
 case 't052_16':_bagAccessory(b,id,_leather);break;
 case 't052_17':
  b.box(-1.1,-.5,0,2.2,1,.52,_tan,id:id);
  for(final x in [-1.10,1.04])for(final y in [-.5,.44])b.box(x,y,.52,.06,.06,.84,_gray,id:id);
  b.box(-1.1,-.5,1.36,2.2,1,.028,const Color(0xffb0dce0),id:id);
  for(var i=0;i<5;i++)_loop(b,id,-.78+i*.39,.04,.69,.10,.12,.017,_gold);
  break;
 case 't052_18':
  _loop(b,id,-.55,0,.52,.24,.27,.046,_gold);
  _loop(b,id,.27,0,.58,.28,.38,.03,_gold);
  foodOval(b,id,.27,0,.15,.12,.09,.13,_scarlet);
  _loop(b,id,.83,0,.45,.15,.19,.033,_gray);break;
 case 't052_19':_loop(b,id,0,0,.80,.61,.72,.035,_gold);foodOval(b,id,0,0,.03,.16,.08,.17,_purple);break;
 case 't052_110':_tieAccessory(b,id,_navy);break;
 case 't052_111':
  _loop(b,id,0,0,.60,.81,.49,.076,_leather);
  b.box(-.16,.06,.06,.32,.12,.22,_gold,id:id);
  b.box(-.105,.19,.105,.21,.04,.12,_charcoal,id:id);break;
 case 't052_125':
  _bagAccessory(b,id,_purple,w:.80,h:.55,d:.24);
  b.box(-.34,.14,.54,.68,.045,.05,_gray,id:id);break;
 case 't052_126':
  b.box(-.67,-.32,.03,1.34,.64,.11,_leather,id:id);
  b.box(-.65,-.30,.14,.62,.60,.08,_tan,id:id);
  for(var i=0;i<3;i++)b.box(.04,-.25+i*.15,.14,.59,.14,.055,_tan,id:id);
  b.box(.09,-.12,.20,.48,.25,.025,_ivory,id:id);break;
 case 't052_127':_bagAccessory(b,id,_navy,longStrap:true,w:1.10,h:.66);break;
 case 't052_129':_bagAccessory(b,id,_mint,tote:true,w:1.16,h:1.02);break;
 case 't052_130':_beads(b,id,_ivory,r:.088);break;
 case 't052_131':
  for(var i=0;i<20;i++){
   final a=i*math.pi/10;
   _loop(b,id,.62*math.cos(a),i.isEven?-.04:.04,.77+.62*math.sin(a),.10,.13,.018,_gold,n:12);
  }break;
 case 't052_132':
  for(var i=0;i<30;i++){
   final a=i*math.pi/15;foodOval(b,id,.60*math.cos(a),0,.79+.60*math.sin(a),.09,.09,.09,[_scarlet,_mint,_gold,_purple][i%4],sides:10,rows:6);
  }break;
 case 't052_133':
  _loop(b,id,0,0,.91,.51,.66,.025,_gold);
  foodRod(b,id,const V3(0,0,.25),const V3(0,0,.20),.032,_gold);
  foodOval(b,id,0,0,.02,.20,.08,.24,_gold);
  _loop(b,id,0,.09,.26,.15,.18,.017,_tan);break;
 case 't052_134':
  _loop(b,id,0,0,.72,.39,.64,.12,_leather);
  foodRod(b,id,const V3(0,-.14,.80),const V3(0,.14,.80),.33,_gold,sides:32);
  foodRod(b,id,const V3(0,.145,.80),const V3(0,.165,.80),.28,_ivory,sides:32);
  foodRod(b,id,const V3(0,.18,.80),const V3(-.12,.18,.96),.018,_charcoal);
  foodRod(b,id,const V3(0,.18,.80),const V3(.16,.18,.80),.015,_charcoal);break;
 case 't052_135':_loop(b,id,0,0,.56,.54,.50,.068,_gold);break;
 case 't052_136':
  foodOval(b,id,0,0,.10,.42,.12,.40,_gold);
  for(var i=0;i<6;i++){final a=i*math.pi/3;foodOval(b,id,.26*math.cos(a),.11,.49+.26*math.sin(a),.10,.08,.10,_purple);}
  foodRod(b,id,const V3(-.31,-.15,.45),const V3(.31,-.15,.45),.024,_gray);break;
 case 't052_137':
  for(final x in [-.35,.35]){
   _loop(b,id,x,0,.72,.12,.15,.025,_gold,n:24);
   foodOval(b,id,x,0,.12,.15,.08,.20,_purple);
   foodRod(b,id,V3(x,0,.54),V3(x,0,.50),.025,_gold);
  }break;
 case 't052_138':
  for(final x in [-.35,.35]){
   foodOval(b,id,x,0,.17,.23,.12,.24,_gold);
   foodOval(b,id,x,.11,.32,.16,.08,.15,_purple);
   _loop(b,id,x,-.11,.43,.10,.20,.025,_gray,n:20);
  }break;
 case 't052_139':
  _loop(b,id,0,0,.52,.46,.46,.07,_gold);
  b.box(-.15,-.11,.93,.30,.22,.09,_gray,id:id);
  foodOval(b,id,0,0,1.02,.18,.16,.16,_mint);break;
 case 't052_142':
  b.box(-.65,-.65,.03,1.30,1.30,.04,_ivory,id:id);
  for(final x in [-.56,.56])b.box(x-.025,-.56,.071,.05,1.12,.008,_denim,id:id);
  for(final y in [-.56,.56])b.box(-.56,y-.025,.071,1.12,.05,.008,_denim,id:id);
  b.face([const V3(-.65,-.65,.075),const V3(.65,-.65,.075),const V3(.65,.65,.16)],_ivory,id:id);break;
 case 't052_143':
  _loop(b,id,0,0,.89,.25,.25,.04,_gray);
  for(final x in [-.15,.15]){
   _loop(b,id,x,0,.60,.09,.14,.025,_gold,n:24);
   b.box(x-.045,-.04,.12,.09,.08,.39,_gray,id:id);
   b.box(x+.045,-.04,.14,.10,.08,.09,_gray,id:id);
  }break;
 }
 return b;
}
