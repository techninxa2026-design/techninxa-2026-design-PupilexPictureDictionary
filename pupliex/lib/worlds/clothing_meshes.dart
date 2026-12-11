import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'mesh_world.dart';
import 'food_geometry.dart';

/// Original garment geometry: unoccupied garments, folds, tailoring and accessories.
const clothingOneIds=<String>{'t049_01','t049_02','t049_03','t049_04','t049_05','t049_06','t049_07','t049_09','t049_010','t049_011','t049_012','t049_013','t049_014','t049_015','t049_116','t049_117','t049_118','t049_119','t049_120','t049_121','t049_122','t049_123','t049_124','t049_125','t049_126','t049_127','t049_128','t049_129'};
const clothingTwoIds=<String>{'t050_01','t050_02','t050_03','t050_04','t050_05','t050_06','t050_07','t050_08','t050_09','t050_010','t050_011','t050_012','t050_013','t050_014','t050_015','t050_016','t050_017','t050_018','t050_019','t050_020','t050_021','t050_022','t050_023','t050_024','t050_025','t050_026','t050_027'};
const clothingIds=<String>{...clothingOneIds,...clothingTwoIds};
List<MeshFace> clothingFaces(String id)=>clothingIds.contains(id)
 ?studyGeometryCache.putIfAbsent(id,()=>List.unmodifiable(_clothing(id).faces)):const [];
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
 _=>null,
};
