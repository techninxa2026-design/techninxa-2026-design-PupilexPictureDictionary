import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'mesh_world.dart';

/// Contextual study dioramas, not automatic visual-grading assets.
const housingPlaceIds=<String>{
  't023_01','t023_02','t023_03','t023_04','t023_05','t023_06','t023_07',
  't023_08','t023_09','t023_010','t023_011','t023_012','t023_013',
};
List<MeshFace> housingPlaceFaces(String id)=>housingPlaceIds.contains(id)
  ?studyGeometryCache.putIfAbsent(id,()=>List.unmodifiable(_scene(id).faces)):const [];
String? housingPlaceNote(String id)=>switch(id){
  't023_09'=>'A student residence: shared rooms and study space.',
  't023_010'=>'One example of temporary housing with beds and shared facilities.',
  't023_011'=>'One residential care setting with accessible rooms and staff support.',
  't023_012'=>'A ranch raises livestock; ranches can also grow crops.',
  't023_013'=>'This example grows crops; farms can also raise animals.',
  _=>null,
};
const _grass=Color(0xff78a36b),_soil=Color(0xff9b7551),_stone=Color(0xffaebcc0),
 _ink=Color(0xff435563),_roof=Color(0xffa95749),_cream=Color(0xffeee2cb),
 _window=Color(0xff82b8cd),_white=Color(0xfff8f4eb),_wood=Color(0xffa77b50),
 _blue=Color(0xff6489a8),_teal=Color(0xff488d85),_gold=Color(0xffddb45f);
void _ground(MeshBuilder b,String id,{Color color=_grass,double w=3.2,double d=2.6}){
  b.box(-w/2,-d/2,0,w,d,.09,_soil,id:id);
  b.box(-w/2,-d/2,.09,w,d,.035,color,id:id);
}
void _gable(MeshBuilder b,String id,double x,double y,double z,double w,double d,double h){
  final a=V3(x,y,z),c=V3(x+w,y,z),e=V3(x,y+d,z),f=V3(x+w,y+d,z);
  final p=V3(x+w/2,y,z+h),q=V3(x+w/2,y+d,z+h);
  b.face([a,p,q,e],_roof,id:id);b.face([c,f,q,p],_roof,id:id);
  b.face([a,c,p],_cream,id:id);b.face([e,q,f],_cream,id:id);
}
void _house(MeshBuilder b,String id,double x,double y,double z,double s,{Color wall=_cream}){
  b.box(x-.48*s,y-.38*s,z,.96*s,.76*s,.68*s,wall,id:id);
  _gable(b,id,x-.53*s,y-.42*s,z+.68*s,1.06*s,.84*s,.35*s);
  b.box(x-.12*s,y+.382*s,z,.24*s,.025*s,.43*s,_teal,id:id);
  for(final side in [-1.0,1.0]){
    b.box(x+side*.30*s-.10*s,y+.384*s,z+.29*s,.20*s,.023*s,.21*s,_window,id:id);
    b.box(x+side*.30*s-.013*s,y+.407*s,z+.29*s,.026*s,.018*s,.21*s,_white,id:id);
  }
}
void _block(MeshBuilder b,String id,double x,double y,double w,double d,int floors,{Color wall=_cream}){
  const z=.125;
  final h=floors*.32+.13;
  b.box(x-w/2,y-d/2,z,w,d,h,wall,id:id);
  b.box(x-w/2-.035,y-d/2-.035,z+h,w+.07,d+.07,.07,_ink,id:id);
  final columns=math.max(2,(w/.27).floor());
  for(var f=0;f<floors;f++){
    for(var i=0;i<columns;i++){
      final cell=w/columns;
      b.box(x-w/2+(i+.18)*cell,y+d/2+.005,z+.16+f*.32,cell*.61,.025,.17,_window,id:id);
    }
    for(var i=0;i<2;i++)b.box(x+w/2+.005,y-d/2+.08+i*d*.50,z+.16+f*.32,.026,d*.25,.17,_window,id:id);
  }
  b.box(x-.12,y+d/2+.035,z,.24,.04,.29,_teal,id:id);
}
void _tree(MeshBuilder b,String id,double x,double y,{double s=1}){
  b.cylinder(x,y,.125,.045*s,.39*s,_wood,id:id,sides:9);
  for(var i=0;i<3;i++){
    b.cylinder(x,y,.34*s+.125+i*.14*s,.24*s-i*.045*s,.27*s,_grass,id:id,topRadius:.035*s,sides:12);
  }
}
void _road(MeshBuilder b,String id,double x,double y,double w,double d){
  b.box(x,y,.125,w,d,.014,_ink,id:id);
  if(w>d){
    for(var i=0;i<(w/.40).floor();i++)b.box(x+.12+i*.40,y+d/2-.012,.14,.20,.024,.008,_white,id:id);
  }else{
    for(var i=0;i<(d/.40).floor();i++)b.box(x+w/2-.012,y+.12+i*.40,.14,.024,.20,.008,_white,id:id);
  }
}
void _bed(MeshBuilder b,String id,double x,double y,{Color blanket=_blue,double z=.125}){
  b.box(x-.19,y-.35,z,.38,.70,.15,_wood,id:id);
  b.box(x-.18,y-.34,z+.15,.36,.68,.065,_white,id:id);
  b.box(x-.17,y-.11,z+.215,.34,.43,.035,blanket,id:id);
  b.box(x-.13,y-.30,z+.215,.26,.15,.055,_cream,id:id);
  b.box(x-.20,y-.37,z,.40,.055,.40,_wood,id:id);
}
void _table(MeshBuilder b,String id,double x,double y){
  for(final dx in [-.15,.15])for(final dy in [-.12,.12]){
    b.box(x+dx-.022,y+dy-.022,.125,.044,.044,.32,_wood,id:id);
  }
  b.box(x-.20,y-.16,.445,.40,.32,.05,_wood,id:id);
}
void _cutaway(MeshBuilder b,String id){
  b.box(-1.42,-1.02,.125,2.84,.10,.85,_cream,id:id);
  for(final x in [-1.42,1.32])b.box(x,-1.02,.125,.10,2.04,.55,_cream,id:id);
}
void _fence(MeshBuilder b,String id,double x,double y,double w){
  for(var i=0;i<=8;i++)b.box(x+i*w/8-.025,y,.125,.05,.06,.44,_wood,id:id);
  for(final z in [.23,.43])b.box(x,y,z,w,.05,.05,_cream,id:id);
}
void _barn(MeshBuilder b,String id,double x,double y,double s){
  b.box(x-.48*s,y-.32*s,.125,.96*s,.64*s,.67*s,_roof,id:id);
  _gable(b,id,x-.53*s,y-.37*s,.125+.67*s,1.06*s,.74*s,.37*s);
  b.box(x-.22*s,y+.325*s,.125,.44*s,.03*s,.49*s,_wood,id:id);
  b.box(x-.02*s,y+.356*s,.125,.04*s,.02*s,.49*s,_cream,id:id);
}
void _livestock(MeshBuilder b,String id,double x,double y){
  // Original stylized cow silhouette with four legs, head, ears, horns and spots.
  b.box(x-.20,y-.10,.34,.40,.20,.23,_white,id:id);
  for(final dx in [-.15,.15])for(final dy in [-.065,.065]){
    b.box(x+dx-.028,y+dy-.028,.13,.056,.056,.22,_ink,id:id);
  }
  b.box(x+.19,y-.065,.43,.14,.13,.16,_cream,id:id);
  b.box(x+.30,y-.075,.42,.09,.15,.075,_wood,id:id);
  for(final dy in [-.09,.09]){
    b.box(x+.21,y+dy-.025,.55,.09,.05,.04,_ink,id:id);
    b.box(x+.26,y+dy-.013,.57,.035,.026,.07,_cream,id:id);
  }
  b.box(x-.14,y+.101,.40,.15,.012,.11,_ink,id:id);
  b.box(x-.24,y-.018,.38,.05,.035,.19,_ink,id:id);
}
MeshBuilder _scene(String id){
  final b=MeshBuilder();_ground(b,id);
  switch(id){
    case 't023_01':
      _road(b,id,-1.60,-.24,3.2,.48);
      _road(b,id,-.24,-1.30,.48,2.60);
      _block(b,id,-.98,-.75,.88,.76,7,wall:_stone);
      _block(b,id,.91,-.76,.93,.76,5,wall:_blue);
      _block(b,id,-.95,.77,.84,.75,4);
      _block(b,id,.92,.77,.92,.75,6,wall:_stone);
      break;
    case 't023_02':
      _road(b,id,-1.60,-.23,3.20,.46);
      for(final x in [-1.05,0.0,1.05]){
        _house(b,id,x,-.78,.125,.82);
        _house(b,id,x,.77,.125,.82,wall:_white);
      }
      _tree(b,id,-1.48,.44,s:.65);_tree(b,id,1.48,-.43,s:.65);
      break;
    case 't023_03':
      _road(b,id,-1.60,-.22,3.2,.44);
      _block(b,id,-.91,-.72,.86,.74,2);
      _block(b,id,.06,-.72,.88,.74,2,wall:_blue);
      _house(b,id,1.04,-.72,.125,.80);
      _house(b,id,-1.02,.77,.125,.81);
      b.cylinder(.60,.77,.125,.43,.10,_stone,id:id,sides:20);
      b.cylinder(.60,.77,.225,.32,.06,_window,id:id,sides:20);
      b.cylinder(.60,.77,.285,.045,.31,_stone,id:id,sides:12);
      _tree(b,id,1.28,.83,s:.76);break;
    case 't023_04':
      _house(b,id,-1.02,-.65,.125,.76);
      b.box(-.40,-1.20,.125,1.84,2.40,.025,_soil,id:id);
      for(var i=0;i<6;i++)b.box(-.31+i*.28,-1.12,.15,.14,2.25,.05,_grass,id:id);
      _tree(b,id,-1.05,.70);_tree(b,id,-.66,.95,s:.68);
      break;
    case 't023_05':
      _block(b,id,0,-.22,1.75,1.35,5);
      for(var f=1;f<5;f++){
        b.box(-.75,.47,.125+f*.32,1.50,.24,.055,_stone,id:id);
        b.box(-.75,.69,.18+f*.32,1.50,.025,.13,_ink,id:id);
      }
      _tree(b,id,1.25,.65,s:.78);break;
    case 't023_06':
      _house(b,id,0,-.15,.125,1.85);
      b.box(-.20,.55,.125,.40,.72,.03,_stone,id:id);
      _tree(b,id,1.27,.62,s:.72);break;
    case 't023_07':
      for(var i=0;i<3;i++){
        final x=-.92+i*.92;
        _house(b,id,x,-.35,.125,.96,wall:i==1?_stone:_cream);
        b.box(x-.46,-.715,.79,.92,.73,.36,i==1?_stone:_cream,id:id);
        _gable(b,id,x-.46,-.715,1.15,.92,.73,.24);
        b.box(x-.13,.018,.86,.26,.024,.19,_window,id:id);
      }
      for(var i=0;i<3;i++)b.box(-1.08+i*.92,.08,.125,.32,.95,.025,_stone,id:id);
      break;
    case 't023_08':
      b.box(-1.25,-.53,.39,2.50,1.06,.77,_cream,id:id);
      b.box(-1.29,-.57,1.16,2.58,1.14,.10,_stone,id:id);
      b.box(-1.11,.536,.39,.32,.025,.61,_teal,id:id);
      for(final x in [-.52,.45,.92])b.box(x-.16,.536,.78,.32,.025,.23,_window,id:id);
      for(final x in [-.64,.66]){
        b.box(x-.08,-.37,.125,.16,.74,.27,_stone,id:id);
        for(final y in [-.43,.43])b.cylinder(x,y,.13,.14,.18,_ink,id:id,sides:14);
      }
      b.box(-1.13,.54,.125,.42,.23,.12,_stone,id:id);
      b.box(-1.13,.54,.245,.42,.13,.12,_stone,id:id);
      b.face([const V3(1.25,-.30,.34),const V3(1.25,.30,.34),const V3(1.57,0,.34)],_ink,id:id);
      break;
    case 't023_09':
      _cutaway(b,id);
      for(final x in [-.87,.87]){
        _bed(b,id,x,-.55);
        _bed(b,id,x,-.55,z:.76,blanket:_teal);
        for(final dx in [-.19,.19])for(final y in [-.90,-.20])b.box(x+dx-.022,y-.022,.125,.044,.044,.98,_wood,id:id);
        for(var i=0;i<4;i++)b.box(x+.21,-.62,.24+i*.15,.18,.035,.03,_wood,id:id);
        _table(b,id,x,.54);
        b.box(x-.12,.42,.495,.24,.19,.025,_blue,id:id);
      }
      break;
    case 't023_010':
      _cutaway(b,id);
      for(final x in [-.91,0.0,.91])_bed(b,id,x,-.53,blanket:_teal);
      _table(b,id,0,.51);
      for(final x in [-.30,.30])b.box(x-.10,.72,.125,.20,.20,.25,_stone,id:id);
      b.box(-1.13,.38,.125,.40,.60,.65,_wood,id:id);
      for(var i=0;i<3;i++)b.box(-1.12,.99,.23+i*.16,.38,.025,.028,_cream,id:id);
      break;
    case 't023_011':
      _cutaway(b,id);
      _bed(b,id,-.69,-.40,blanket:_teal,z:.27);
      for(final x in [-.88,-.50])b.box(x-.025,-.66,.48,.05,.53,.13,_stone,id:id);
      _table(b,id,-.12,-.49);
      b.box(.39,-.68,.125,.52,.63,.47,_blue,id:id);
      b.box(.39,-.69,.595,.52,.10,.43,_blue,id:id);
      for(final x in [.39,.86])b.box(x,-.55,.59,.05,.43,.10,_stone,id:id);
      b.box(-1.12,.48,.125,2.24,.44,.04,_stone,id:id);
      for(final x in [-1.10,1.10])b.box(x-.022,.39,.125,.044,.044,.48,_wood,id:id);
      b.box(-1.10,.39,.605,2.20,.044,.044,_wood,id:id);
      break;
    case 't023_012':
      _barn(b,id,-.97,-.78,.91);
      _fence(b,id,-1.46,.93,2.92);
      _fence(b,id,-.10,-.48,1.56);
      for(final x in [-.78,.0,.77])_livestock(b,id,x,.39);
      _tree(b,id,1.22,-.78,s:.78);break;
    case 't023_013':
      _barn(b,id,-.99,-.78,.82);
      b.cylinder(-.27,-.78,.125,.25,.97,_stone,id:id,sides:18);
      b.cylinder(-.27,-.78,1.095,.25,.24,_roof,id:id,topRadius:.02,sides:18);
      for(var i=0;i<5;i++){
        final x=-1.25+i*.53;
        b.box(x,.04,.125,.37,1.13,.045,_soil,id:id);
        for(var j=0;j<4;j++){
          b.cylinder(x+.18,.18+j*.27,.17,.025,.22,_grass,id:id,sides:8);
          b.cylinder(x+.18,.18+j*.27,.26,.09,.13,_grass,id:id,topRadius:.015,sides:8);
        }
      }
      break;
  }
  return b;
}
