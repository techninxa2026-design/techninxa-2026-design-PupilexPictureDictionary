import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'mesh_world.dart';

/// Contextual, study-only age and physical-description examples. Exact ages
/// and subjective physical attributes cannot be inferred reliably from a face.
const ageDescriptionMeshIds=<String>{
  't016_01','t016_02','t016_03','t016_04','t016_05','t016_06','t016_07',
  't016_08','t016_09','t016_010','t016_011','t016_012','t016_013',
  't016_014','t016_015','t016_016','t016_017','t016_018','t016_019',
  't016_020','t016_021','t016_022',
};
const _skin=Color(0xffbf906e),_deepSkin=Color(0xff986746),
  _lightSkin=Color(0xffdbad8c),_hair=Color(0xff40342d),
  _gray=Color(0xffaeb2b3),_teal=Color(0xff438e87),
  _blue=Color(0xff557fa6),_violet=Color(0xff8274ab),
  _trousers=Color(0xff465b69),_shoe=Color(0xff3c4146),
  _cream=Color(0xffeee3cf),_gold=Color(0xffd8ad56),
  _white=Color(0xfffaf6ef);

List<MeshFace> ageDescriptionFaces(String id)=>ageDescriptionMeshIds.contains(id)
  ?studyGeometryCache.putIfAbsent(id,()=>List.unmodifiable(_build(id).faces))
  :const [];

void _oval(MeshBuilder b,String id,double x,double y,double z,
    double rx,double ry,double rz,Color color,{int n=12,int bands=6}){
  final rings=[for(var j=0;j<=bands;j++)[for(var i=0;i<n;i++) V3(
    x+rx*math.max(.015,math.sin(j*math.pi/bands))*math.cos(i*2*math.pi/n),
    y+ry*math.max(.015,math.sin(j*math.pi/bands))*math.sin(i*2*math.pi/n),
    z-rz*math.cos(j*math.pi/bands))]];
  b.face(rings.first.reversed.toList(),color,id:id);
  b.face(rings.last,color,id:id);
  for(var j=0;j<bands;j++){
    for(var i=0;i<n;i++){
      final k=(i+1)%n;
      b.face([rings[j][i],rings[j][k],rings[j+1][k],rings[j+1][i]],color,id:id);
    }
  }
}

void _limb(MeshBuilder b,String id,V3 a,V3 c,double r0,double r1,Color color){
  final axis=(c-a).normal;
  if(axis.dot(axis)==0)return;
  final u=axis.cross(axis.z.abs()>.8?const V3(1,0,0):const V3(0,0,1)).normal;
  final v=axis.cross(u).normal;
  List<V3> ring(V3 p,double r)=>[for(var i=0;i<10;i++)V3(
    p.x+r*(u.x*math.cos(i*math.pi/5)+v.x*math.sin(i*math.pi/5)),
    p.y+r*(u.y*math.cos(i*math.pi/5)+v.y*math.sin(i*math.pi/5)),
    p.z+r*(u.z*math.cos(i*math.pi/5)+v.z*math.sin(i*math.pi/5)))];
  final low=ring(a,r0),high=ring(c,r1);
  b.face(low.reversed.toList(),color,id:id);
  b.face(high,color,id:id);
  for(var i=0;i<10;i++){
    final j=(i+1)%10;
    b.face([low[i],low[j],high[j],high[i]],color,id:id);
  }
}

/// Proportional standing figure, facing +y. Vary silhouette and anatomy rather
/// than using skin tone or clothing color as a proxy for age or body size.
void _person(MeshBuilder b,String id,double x,double y,double height,{
  double head=.17,double build=1,double age=0,bool longHair=false,
  bool pregnant=false,bool toddler=false,Color skin=_skin,Color shirt=_teal,
}){
  final hr=height*head;
  final neck=height-2*hr;
  final waist=neck*.57;
  final shoulder=neck*.88;
  final width=height*.116*build;
  final depth=height*.063*build;
  final leg=waist*.90;
  final hair=age>.70?_gray:_hair;
  _oval(b,id,x,y,waist+(.32*(neck-waist)),width,depth,(neck-waist)*.57,shirt);
  if(pregnant){
    _oval(b,id,x,y+depth*.68,waist+(neck-waist)*.21,width*.92,depth*1.22,
      (neck-waist)*.39,shirt);
  }
  _oval(b,id,x,y,waist*.98,width*.83,depth*.89,waist*.14,_trousers);
  for(final side in [-1.0,1.0]){
    final hip=V3(x+side*width*.45,y,waist*.93);
    final knee=V3(x+side*width*.52,y+.025*height,leg*.48);
    final ankle=V3(x+side*width*(toddler ? .76 : .54),y,height*.055);
    _limb(b,id,hip,knee,width*.43,width*.33,_trousers);
    _limb(b,id,knee,ankle,width*.33,width*.25,_trousers);
    _oval(b,id,ankle.x,y+height*.035,height*.035,width*.34,height*.064,height*.035,_shoe);
    final sh=V3(x+side*width*.87,y,shoulder);
    final elbow=V3(x+side*width*1.42,y+(toddler ? .06 : 0)*height,waist+height*.07);
    final hand=V3(x+side*width*(toddler?1.65:1.33),y+height*.025,waist-height*.06);
    _limb(b,id,sh,elbow,width*.28,width*.23,shirt);
    _limb(b,id,elbow,hand,width*.21,width*.17,skin);
    _oval(b,id,hand.x,hand.y,hand.z,width*.22,width*.17,height*.035,skin,n:10,bands:4);
  }
  b.cylinder(x,y,neck-height*.055,hr*.40,height*.085,skin,id:id,sides:12);
  final cz=height-hr;
  _oval(b,id,x,y,cz,hr*.82,hr*.71,hr,skin,n:16,bands:8);
  if(longHair){
    _oval(b,id,x,y-hr*.45,cz-hr*.30,hr*.94,hr*.46,hr*1.33,hair);
    for(final side in [-1.0,1.0]){
      _oval(b,id,x+side*hr*.73,y-hr*.02,cz-hr*.30,hr*.21,hr*.36,hr*1.0,hair);
    }
  }
  _oval(b,id,x,y-hr*.07,cz+hr*.60,hr*.86,hr*.73,hr*.44,hair,n:16,bands:8);
  for(final side in [-1.0,1.0]){
    _oval(b,id,x+side*hr*.79,y,cz,hr*.15,hr*.17,hr*.24,skin,n:10,bands:4);
    _oval(b,id,x+side*hr*.29,y+hr*.67,cz+hr*.12,hr*.10,hr*.045,hr*.055,_hair,n:10,bands:4);
    if(age>.5){
      b.box(x+side*hr*.29-hr*.11,y+hr*.67,cz+hr*.28,hr*.22,hr*.024,hr*.025,_hair,id:id);
    }
  }
  _oval(b,id,x,y+hr*.69,cz-hr*.10,hr*.10,hr*.13,hr*.18,skin,n:10,bands:4);
  _oval(b,id,x,y+hr*.60,cz-hr*.40,hr*.23,hr*.035,hr*.035,const Color(0xff9f6657),n:10,bands:4);
}

void _baby(MeshBuilder b,String id){
  // Seated infant with visibly infant-like head-to-body ratio, bent legs,
  // joined hands and a diaper. No assumption of a standing infant.
  _oval(b,id,0,0,.35,.40,.31,.35,_cream);
  _oval(b,id,0,0,.67,.36,.27,.39,_teal);
  for(final side in [-1.0,1.0]){
    _limb(b,id,V3(side*.23,0,.35),V3(side*.41,.30,.17),.15,.13,_lightSkin);
    _oval(b,id,side*.40,.46,.15,.15,.20,.12,_lightSkin);
    _limb(b,id,V3(side*.28,.02,.79),V3(side*.22,.37,.50),.10,.08,_lightSkin);
    _oval(b,id,side*.22,.41,.50,.10,.10,.10,_lightSkin);
  }
  _oval(b,id,0,0,1.20,.43,.37,.45,_lightSkin,n:16,bands:8);
  _oval(b,id,-.08,-.04,1.57,.20,.21,.09,_hair);
  for(final side in [-1.0,1.0]){
    _oval(b,id,side*.39,0,1.19,.085,.10,.12,_lightSkin);
    _oval(b,id,side*.14,.34,1.24,.05,.028,.04,_hair);
  }
  _oval(b,id,0,.36,1.10,.09,.03,.035,const Color(0xffaf7066));
}

const _digits=<List<String>>[
  ['111','101','101','101','111'],['010','110','010','010','111'],
  ['110','001','111','100','111'],['111','001','111','001','111'],
  ['101','101','111','001','001'],['111','100','111','001','111'],
  ['111','100','111','101','111'],['111','001','010','010','010'],
  ['111','101','111','101','111'],['111','101','111','001','111'],
];
/// Exact ages require an explicit contextual numeral, not visual guessing.
/// Numerals are on an independent study sign, never an answer-free quiz asset.
void _ageSign(MeshBuilder b,String id,String age){
  b.box(.58,.23,0,.12,.12,.50,_gold,id:id);
  b.box(.36,.20,.48,.54,.095,.38,_cream,id:id);
  const cell=.052;
  for(var k=0;k<age.length;k++){
    final rows=_digits[int.parse(age[k])];
    for(var j=0;j<5;j++){
      for(var i=0;i<3;i++){
        if(rows[j][i]=='1'){
          b.box(.43+k*.22+i*cell,.299,.55+(4-j)*cell,cell*.88,.022,cell*.88,_hair,id:id);
        }
      }
    }
  }
}

void _comparison(MeshBuilder b,String id,double target,{double build=1,bool compareHeight=true}){
  b.box(-1.16,-.52,0,2.32,1.04,.075,_cream,id:id);
  // Identical clothing, head proportions and skin on both examples.
  _person(b,id,-.54,0,target,head:.137,build:build,shirt:_teal);
  _person(b,id,.54,0,2.0,head:.137,shirt:_blue);
  if(compareHeight){
    b.box(1.00,-.30,.08,.045,.045,2.25,_gold,id:id);
    for(var i=1;i<=8;i++){
      b.box(.89,-.30,.08+i*.25,.14,.045,.018,_gold,id:id);
    }
  }
  // Non-text pointer identifies the comparison subject for study.
  b.box(-.72,.44,.078,.36,.055,.028,_gold,id:id);
  b.face([const V3(-.66,.42,.11),const V3(-.42,.42,.11),const V3(-.54,.23,.11)],_gold,id:id);
}

MeshBuilder _build(String id){
  final b=MeshBuilder();
  switch(id){
    case 't016_01':
      _person(b,id,-.44,0,1.30,head:.19,shirt:_teal);
      _person(b,id,.44,0,1.48,head:.18,longHair:true,skin:_deepSkin,shirt:_violet);
      break;
    case 't016_02': _baby(b,id);break;
    case 't016_03': _person(b,id,0,0,1.03,head:.23,toddler:true);break;
    case 't016_04':
      _person(b,id,0,0,1.32,head:.19,shirt:_blue);_ageSign(b,id,'6');break;
    case 't016_05':
      _person(b,id,0,0,1.53,head:.17,longHair:true,shirt:_violet);_ageSign(b,id,'10');break;
    case 't016_06':
      _person(b,id,-.48,0,1.70,head:.15,shirt:_teal);
      _person(b,id,.48,0,1.83,head:.145,longHair:true,skin:_deepSkin,shirt:_violet);
      break;
    case 't016_07':
      _person(b,id,0,0,1.70,head:.15,shirt:_blue);_ageSign(b,id,'13');break;
    case 't016_08':
      _person(b,id,0,0,1.91,head:.139,longHair:true,shirt:_violet);_ageSign(b,id,'19');break;
    case 't016_09':
      _person(b,id,-.49,0,2.03,head:.136,skin:_deepSkin,shirt:_blue);
      _person(b,id,.49,0,1.94,head:.137,longHair:true,skin:_lightSkin,shirt:_teal);
      break;
    case 't016_010':
      _person(b,id,0,0,1.98,head:.137,longHair:true,shirt:_teal);break;
    case 't016_011':
      _person(b,id,0,0,2.03,head:.136,shirt:_blue);break;
    case 't016_012':
      _person(b,id,0,0,1.95,head:.141,age:1,shirt:_violet);_ageSign(b,id,'70');break;
    case 't016_013':
      _person(b,id,0,0,1.82,head:.15,shirt:_teal);_ageSign(b,id,'18');break;
    case 't016_014':
      _person(b,id,0,0,2.0,head:.137,age:.6,shirt:_teal);_ageSign(b,id,'45');break;
    case 't016_015':
      _person(b,id,0,0,1.94,head:.142,age:1,shirt:_teal);_ageSign(b,id,'80');break;
    case 't016_016': _comparison(b,id,2.25);break;
    case 't016_017': _comparison(b,id,2.0);break;
    case 't016_018': _comparison(b,id,1.62);break;
    case 't016_019':
      _person(b,id,0,0,2.0,head:.137,pregnant:true,longHair:true,shirt:_violet);break;
    case 't016_020': _comparison(b,id,2.0,build:1.32,compareHeight:false);break;
    case 't016_021': _comparison(b,id,2.0,build:1.0,compareHeight:false);break;
    case 't016_022': _comparison(b,id,2.0,build:.73,compareHeight:false);break;
  }
  return b;
}
