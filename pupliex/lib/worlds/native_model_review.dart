import '../core/models.dart';
import '../core/repository.dart';
import 'city_meshes.dart';
import 'mesh_object.dart';

const nativeReviewAsset='assets/data/approved_native_models.json';

/// Stable review token for the exact label and authored mesh. This detects stale
/// editorial decisions, not malicious tampering. No source images are involved.
String? nativeReviewFingerprint(Word word){
 if(provisionalSourceIds.contains(word.id)||!hasMeshObject(word))return null;
 final faces=objectFaces(word);
 if(faces.isEmpty)return null;
 var hash=0x811c9dc5;
 void feed(String value){for(final c in value.codeUnits){hash=((hash^c)*0x01000193)&0xffffffff;}}
 feed('${word.id}| ${word.text}| ${word.kind}|');
 for(final face in faces){
  if(face.vertices.length<3)return null;
  feed('${face.color.toARGB32()}:${face.layer}:${face.vertices.length};');
  for(final v in face.vertices){
   if(!v.x.isFinite||!v.y.isFinite||!v.z.isFinite)return null;
   feed('${v.x.toStringAsFixed(6)},${v.y.toStringAsFixed(6)},${v.z.toStringAsFixed(6)};');
  }
 }
 return hash.toRadixString(16).padLeft(8,'0');
}

/// Owner-reviewed native models only. Old scan approvals cannot be used here.
/// Reject malformed, duplicate, unknown, provisional or stale entries atomically.
Set<String> readNativeReview(Object? json,Repository repo){
 if(json is! Map<String,dynamic>||json['version']!=1||json['draft']==true||json['entries'] is! List){
  throw const FormatException('Invalid native model approval manifest');
 }
 final ids=<String>{};
 for(final entry in json['entries'] as List){
  if(entry is! Map<String,dynamic>||entry['id'] is! String||entry['fingerprint'] is! String||entry['reviewed']==false){
   throw const FormatException('Invalid model review entry');
  }
  final id=entry['id'] as String,word=repo.word(id);
  if(word==null||!ids.add(id))throw FormatException('Unknown or duplicate model: $id');
  final token=nativeReviewFingerprint(word);
  if(token==null||token!=entry['fingerprint'])throw FormatException('Unreviewable or changed model: $id');
 }
 return Set.unmodifiable(ids);
}
