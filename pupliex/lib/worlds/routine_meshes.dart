import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'mesh_world.dart';

/// Original animated contextual daily routines. These scenes are study-only.
const routineMeshIds=<String>{
  't019_0A','t019_0B','t019_0C','t019_0D','t019_0E','t019_0F',
  't019_0G','t019_0H','t019_0I','t019_0J','t019_0K','t019_0L',
};
bool hasRoutineAction(String id)=>routineMeshIds.contains(id);
List<MeshFace> routineMeshFaces(String id)=>hasRoutineAction(id)
  ?studyGeometryCache.putIfAbsent(id,()=>List.unmodifiable(_build(id,.5).faces)):const [];
List<MeshFace> routineActionFaces(String id,double phase)=>hasRoutineAction(id)
  ?List.unmodifiable(_build(id,phase.isFinite?phase.clamp(0.0,1.0).toDouble():0.0).faces):const [];

const _skin=Color(0xffc28d6b),_hair=Color(0xff483a34),_teal=Color(0xff428d85),
  _blue=Color(0xff668caf),_wood=Color(0xffaa815d),_cream=Color(0xffeee0c9),
  _ink=Color(0xff405360),_white=Color(0xfffaf7ef),_gold=Color(0xffe4b957),
  _red=Color(0xffc96f61),_green=Color(0xff72975a),_steel=Color(0xffafc3c9),
  _water=Color(0xff86c9df),_violet=Color(0xff8975a4);

void _oval(MeshBuilder b,String id,double x,double y,double z,double rx,double ry,double rz,Color c){
  const n=12,m=6;
  final rings=[for(var j=0;j<=m;j++)[for(var i=0;i<n;i++) V3(
    x+rx*math.max(.015,math.sin(j*math.pi/m))*math.cos(i*2*math.pi/n),
    y+ry*math.max(.015,math.sin(j*math.pi/m))*math.sin(i*2*math.pi/n),
    z-rz*math.cos(j*math.pi/m))]];
  b.face(rings.first.reversed.toList(),c,id:id);b.face(rings.last,c,id:id);
  for(var j=0;j<m;j++){
    for(var i=0;i<n;i++){
      final k=(i+1)%n;b.face([rings[j][i],rings[j][k],rings[j+1][k],rings[j+1][i]],c,id:id);
    }
  }
}
void _rod(MeshBuilder b,String id,V3 a,V3 z,double r,Color c){
  final axis=(z-a).normal;
  if(axis.dot(axis)==0)return;
  final u=axis.cross(axis.z.abs()>.8?const V3(1,0,0):const V3(0,0,1)).normal;
  final v=axis.cross(u).normal;
  List<V3> ring(V3 p)=>[for(var i=0;i<8;i++)V3(
    p.x+r*(u.x*math.cos(i*math.pi/4)+v.x*math.sin(i*math.pi/4)),
    p.y+r*(u.y*math.cos(i*math.pi/4)+v.y*math.sin(i*math.pi/4)),
    p.z+r*(u.z*math.cos(i*math.pi/4)+v.z*math.sin(i*math.pi/4)))];
  final low=ring(a),high=ring(z);
  b.face(low.reversed.toList(),c,id:id);b.face(high,c,id:id);
  for(var i=0;i<8;i++){final k=(i+1)%8;b.face([low[i],low[k],high[k],high[i]],c,id:id);}
}
void _base(MeshBuilder b,String id,{double w=3.2,double d=2.4}){
  b.box(-w/2,-d/2,0,w,d,.09,_wood,id:id);
  b.box(-w/2,-d/2,.09,w,d,.035,_cream,id:id);
}
/// Articulated small figure. Local limb poses, with a separate seat/bed origin.
void _person(MeshBuilder b,String id,double x,double y,double z,{
  double scale=1,double arm=0,double step=0,double recline=0,bool seated=false,
  bool awake=true,Color shirt=_teal,
}){
  final p=MeshBuilder();
  final hip=V3(0,0,.68),shoulder=V3(0,0,1.18);
  _oval(p,id,0,0,.93,.24,.16,.31,shirt);
  _rod(p,id,shoulder,const V3(0,0,1.31),.083,_skin);
  _oval(p,id,0,0,1.49,.205,.18,.23,_skin);
  _oval(p,id,0,-.03,1.66,.21,.18,.09,_hair);
  for(final s in [-1.0,1.0]){
    _oval(p,id,s*.068,.171,1.53,.026,.015,awake ? .023 : .006,_ink);
    final knee=V3(s*.115,seated ? .27 : s*step*.20,seated ? .60 : .36);
    final foot=V3(s*.13,seated ? .30 : s*step*.34,seated ? .24 : .06);
    _rod(p,id,V3(s*.115,hip.y,hip.z),knee,.092,_ink);
    _rod(p,id,knee,foot,.071,_ink);
    _oval(p,id,foot.x,foot.y+.035,foot.z,.09,.14,.07,_hair);
    final elbow=V3(s*.35,.08+arm*.13,1.0+arm*.12);
    final hand=V3(s*(.27-.13*arm),.10+arm*.33,.79+arm*.50);
    _rod(p,id,V3(s*.21,0,1.14),elbow,.064,shirt);
    _rod(p,id,elbow,hand,.049,_skin);
    _oval(p,id,hand.x,hand.y,hand.z,.057,.047,.065,_skin);
  }
  final cos=math.cos(recline),sin=math.sin(recline);
  for(final f in p.faces){
    b.face(f.vertices.map((v)=>V3(x+scale*v.x,y+scale*(v.y*cos-v.z*sin),
      z+scale*(v.y*sin+v.z*cos))).toList(),f.color,id:id);
  }
}
void _bed(MeshBuilder b,String id){
  b.box(-.60,-1.03,.125,1.20,2.04,.24,_wood,id:id);
  b.box(-.58,-1.01,.365,1.16,2.0,.14,_white,id:id);
  b.box(-.60,-1.03,.36,1.20,.12,.56,_wood,id:id);
  _oval(b,id,0,-.74,.56,.44,.22,.09,_cream);
}
void _table(MeshBuilder b,String id,double x,double y,{double height=.86,double w=1.15}){
  for(final dx in [-w*.40,w*.40])for(final dy in [-.28,.28]){
    b.box(x+dx-.045,y+dy-.045,.125,.09,.09,height-.125,_wood,id:id);
  }
  b.box(x-w/2,y-.36,height,w,.72,.085,_wood,id:id);
}
void _plate(MeshBuilder b,String id,double x,double y,double z,{bool food=true}){
  b.cylinder(x,y,z,.25,.04,_white,id:id,sides:24);
  if(food){
    _oval(b,id,x-.07,y,z+.075,.14,.115,.055,_gold);
    for(var i=0;i<3;i++)_oval(b,id,x+.095+i*.032,y-.075,z+.07,.044,.044,.038,_green);
  }
}
void _school(MeshBuilder b,String id,double x,double y){
  b.box(x-.48,y-.32,.125,.96,.64,1.06,_white,id:id);
  b.box(x-.54,y-.36,1.185,1.08,.72,.13,_red,id:id);
  b.box(x-.13,y+.323,.125,.26,.026,.63,_blue,id:id);
  for(final side in [-1.0,1.0]){
    b.box(x+side*.29-.11,y+.324,.77,.22,.024,.24,_water,id:id);
  }
  b.cylinder(x,y+.338,1.03,.12,.025,_gold,id:id,sides:16);
}
void _vehicle(MeshBuilder b,String id,double x,double y,{bool bus=false}){
  final length=bus?1.72:1.15;
  final width=bus ? .66 : .55;
  b.box(x-length/2,y-width/2,.26,length,width,.30,bus?_gold:_red,id:id);
  b.box(x-length*.38,y-width*.43,.56,length*.76,width*.86,bus ? .55 : .28,_water,id:id);
  b.box(x-length*.40,y-width/2,bus?1.11:.84,length*.80,width,.085,bus?_gold:_red,id:id);
  for(final side in [-1.0,1.0]){
    for(final end in [-1.0,1.0]){
      _oval(b,id,x+end*length*.31,y+side*width*.49,.28,.18,.078,.18,_ink);
      _oval(b,id,x+end*length*.31,y+side*width*.55,.28,.085,.027,.085,_steel);
    }
  }
  if(bus){
    for(var i=1;i<=3;i++)b.box(x-length*.38+i*length*.19,y-width*.44,.57,.035,width*.88,.53,_gold,id:id);
    b.box(x+length*.22,y+width*.505,.30,.28,.03,.66,_blue,id:id);
  }
}
void _book(MeshBuilder b,String id,double x,double y,double z,{double lift=0}){
  b.box(x-.27,y-.19,z,.54,.38,.035,_blue,id:id);
  b.box(x-.25,y-.17,z+.035,.25,.34,.04,_white,id:id);
  b.face([V3(x,y-.17,z+.075),V3(x+.25,y-.17,z+.075+lift),
    V3(x+.25,y+.17,z+.075+lift),V3(x,y+.17,z+.075)],_white,id:id);
}
void _market(MeshBuilder b,String id){
  _table(b,id,.55,-.18,height:.66,w:1.30);
  for(final x in [-.12,1.22])b.box(x,-.58,.125,.07,.07,1.70,_wood,id:id);
  for(var i=0;i<6;i++)b.box(-.18+i*.245,-.67,1.82,.245,.91,.085,i.isEven?_red:_white,id:id);
  for(var i=0;i<4;i++){
    for(var j=0;j<2;j++)_oval(b,id,.08+i*.29,-.37+j*.25,.81,.10,.10,.10,(i+j).isEven?_green:_gold);
  }
}
MeshBuilder _build(String id,double t){
  final b=MeshBuilder();_base(b,id);
  final wave=math.sin(t*math.pi),walk=math.sin(t*math.pi*2);
  switch(id){
    case 't019_0A':
      _bed(b,id);
      // Person remains lying down; eyes open and arms stretch on waking.
      _person(b,id,0,.71,.67,scale:.74,recline:math.pi/2,awake:t>.20,arm:wave*.7);
      b.box(-.52,-.02,.76,1.04,.80,.10,_blue,id:id);
      b.box(.74,-.83,.125,.43,.43,.48,_wood,id:id);
      b.cylinder(.95,-.62,.61,.16,.10,_gold,id:id,sides:16);
      break;
    case 't019_0B':
      _bed(b,id);
      // Rise from seated posture beside bed; legs extend and torso rises.
      _person(b,id,.91,.15,.125+(1-t)*.18,seated:t<.5,recline:(1-t)*.24,arm:wave*.4);
      break;
    case 't019_0C':
      b.box(-.62,-.65,.125,1.24,1.30,.10,_steel,id:id);
      b.box(-.62,-.65,.225,.07,1.30,1.78,_water,id:id);
      b.box(-.62,-.65,.225,1.24,.07,1.78,_steel,id:id);
      _rod(b,id,const V3(.18,-.55,1.98),const V3(.18,-.10,1.98),.037,_steel);
      b.cylinder(.18,-.10,1.93,.18,.065,_steel,id:id,sides:16);
      // Fully clothed symbolic demonstration for a child-friendly study scene.
      _person(b,id,0,0,.225,scale:.88,arm:.35+wave*.42,shirt:_blue);
      for(var i=0;i<12;i++){
        final z=1.91-((i*.137+t*.70)%1.15);
        _rod(b,id,V3(-.02+(i%4)*.10,-.14+(i%3)*.10,z),
          V3(-.02+(i%4)*.10,-.14+(i%3)*.10,z-.10),.012,_water);
      }break;
    case 't019_0D':
      _person(b,id,-.30,0,.125,arm:wave*.8,shirt:t>.5?_blue:_teal);
      b.box(.58,-.60,.125,.76,.65,1.55,_wood,id:id);
      b.box(.64,-.53,1.41,.64,.52,.07,_cream,id:id);
      // A spare shirt moves toward the torso as dressing progresses.
      final x=.86-.92*t,z=.98+.23*wave;
      b.box(x-.18,.27,z-.20,.36,.075,.40,_blue,id:id);
      for(final s in [-1.0,1.0])b.box(x+s*.23-.10,.27,z+.05,.20,.075,.14,_blue,id:id);
      break;
    case 't019_0E':
      _person(b,id,-.62,-.16,.27,seated:true,arm:wave*.8);
      _table(b,id,.28,.36,height:.78);
      _plate(b,id,.15,.36,.87,food:t<.70);
      final z=.93+.62*wave;
      _rod(b,id,V3(-.39,.22,z),V3(-.12,.22,z),.023,_steel);
      _oval(b,id,-.12,.22,z,.08,.045,.022,_steel);
      b.cylinder(.62,.37,.87,.09,.21,_blue,id:id,sides:12);break;
    case 't019_0F':
      _person(b,id,-.60,-.28,.125,arm:.35+wave*.55);
      _table(b,id,.46,.30,height:.88);
      b.box(.03,.01,.965,.64,.47,.035,_wood,id:id);
      b.box(.12,.10,1.00,.38,.28,.045,_cream,id:id);
      b.box(.14,.12,1.045+.24*(1-t),.34,.24,.025,_green,id:id);
      b.box(.12,.10,1.07+.42*(1-t),.38,.28,.045,_cream,id:id);
      b.box(.76,.12,.965,.32,.39,.17,_blue,id:id);break;
    case 't019_0G':
      _school(b,id,.89,-.60);
      _person(b,id,-1.03+.85*t,.55,.125,scale:.82,step:walk);
      _person(b,id,-.45+.85*t,.55,.125,scale:.52,step:-walk,shirt:_violet);
      b.box(-.60+.85*t,.38,.75,.19,.15,.24,_gold,id:id);break;
    case 't019_0H':
      _school(b,id,.99,-.58);
      _vehicle(b,id,-.75+.54*t,.36,bus:true);
      _person(b,id,-1.17+.42*t,.88,.125,scale:.50,step:walk,shirt:_violet);break;
    case 't019_0I':
      b.box(-1.5,-.04,.125,3.0,.72,.025,_ink,id:id);
      for(var i=0;i<6;i++)b.box(-1.42+i*.49,.30,.15,.25,.035,.008,_white,id:id);
      b.box(.88,-1.02,.125,.55,.66,1.54,_steel,id:id);
      for(var i=0;i<4;i++)b.box(1.00,-.35,.37+i*.29,.27,.025,.16,_water,id:id);
      _vehicle(b,id,-.90+1.48*t,.32);
      _oval(b,id,-1.03+1.48*t,.32,.72,.07,.07,.08,_skin);break;
    case 't019_0J':
      b.box(-1.29,-.77,.125,2.58,.07,1.66,_white,id:id);
      b.box(-1.10,-.68,.81,2.20,.04,.79,_green,id:id);
      _person(b,id,.77,-.31,.125,scale:.70,arm:wave*.6);
      _person(b,id,-.67,.20,.30,scale:.50,seated:true,arm:wave*.25,shirt:_violet);
      _table(b,id,-.54,.56,height:.66,w:.89);
      _book(b,id,-.54,.56,.745,lift:.22*wave);break;
    case 't019_0K':
      _person(b,id,-.58,-.19,.29,seated:true,arm:.20+wave*.45);
      _table(b,id,.40,.39,height:.82);
      b.box(.18,.21,.905,.53,.34,.045,_ink,id:id);
      b.box(.18,.22,.95,.53,.055,.38,_steel,id:id);
      b.box(.21,.278,.99,.47,.02,.29,_water,id:id);
      for(var i=0;i<6;i++)b.box(.22+i*.075,.37,.955,.045,.055,.014,_white,id:id);
      b.box(.78,.23,.905,.26,.33,.05,_white,id:id);break;
    case 't019_0L':
      _market(b,id);
      _person(b,id,-.79+.30*t,.47,.125,scale:.82,arm:wave*.55,step:walk);
      b.vessel(-.68+.30*t,.85,.18+.18*wave,.20,.25,_wood,_cream,id:id,sides:16);
      _oval(b,id,-.68+.30*t,.85,.44+.18*wave,.09,.09,.09,_green);
      break;
  }
  return b;
}
