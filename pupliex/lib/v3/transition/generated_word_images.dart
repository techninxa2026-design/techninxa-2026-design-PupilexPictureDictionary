import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

import '../../core/models.dart';
import '../../core/repository.dart';

/// Owner-local AI-generated raster previews. Never treated as signed or
/// editorially approved media; never used to qualify a graded exercise.
final class GeneratedWordImages {
  static const directory='assets/generated_words/';
  final AssetBundle bundle;
  final Map<String, ({String hash,int bytes})> _entries;
  const GeneratedWordImages._(this.bundle,this._entries);
  static Future<GeneratedWordImages?> load(Repository repo,{AssetBundle? bundle}) async {
    // Development previews cannot replace independently reviewed release media.
    if(!kDebugMode) return null;
    final source=bundle??rootBundle;
    try {
      final manifest=await AssetManifest.loadFromAssetBundle(source);
      if(!manifest.listAssets().contains('${directory}manifest.json')) return null;
      final bytes=await source.load('${directory}manifest.json');
      if(bytes.lengthInBytes>4*1024*1024) throw const FormatException('Manifest too large');
      final raw=jsonDecode(utf8.decode(bytes.buffer.asUint8List(bytes.offsetInBytes,bytes.lengthInBytes)));
      if(raw is! Map||raw['schemaVersion']!=1||raw['status']!='development-preview'||raw['entries'] is! List) {
        throw const FormatException('Invalid generated preview manifest');
      }
      final entries=<String,({String hash,int bytes})>{};
      for(final row in raw['entries'] as List) {
        if(row is! Map) throw const FormatException('Invalid preview entry');
        final id=row['wordId'];
        if(id is! String||!RegExp(r'^[A-Za-z0-9_-]{1,100}$').hasMatch(id)||entries.containsKey(id)) throw const FormatException('Invalid or duplicate vocabulary ID');
        final word=repo.word(id);
        if(word==null||word.text!=row['text']||word.kind!=row['kind']||word.topicId!=row['topicId']||word.page!=row['page']) throw const FormatException('Vocabulary identity mismatch');
        final hash=row['sha256'],length=row['bytes'];
        if(row['file']!='$id.webp'||hash is! String||!RegExp(r'^[0-9a-f]{64}$').hasMatch(hash)||length is! int||length<=0||length>2*1024*1024||!manifest.listAssets().contains('$directory$id.webp')) throw const FormatException('Invalid image mapping');
        entries[id]=(hash:hash,bytes:length);
      }
      return GeneratedWordImages._(source,Map.unmodifiable(entries));
    } catch(error) {
      debugPrint('Generated image preview rejected: ${error.runtimeType}');
      return null;
    }
  }
  bool contains(String id)=>_entries.containsKey(id);
  Future<Uint8List> read(String id) async {
    final entry=_entries[id];
    if(entry==null) throw const FormatException('Unmapped image');
    final data=await bundle.load('$directory$id.webp');
    final bytes=data.buffer.asUint8List(data.offsetInBytes,data.lengthInBytes);
    if(bytes.length!=entry.bytes||sha256.convert(bytes).toString()!=entry.hash) throw const FormatException('Image integrity mismatch');
    if(bytes.length<12||ascii.decode(bytes.sublist(0,4),allowInvalid:true)!='RIFF'||ascii.decode(bytes.sublist(8,12),allowInvalid:true)!='WEBP') throw const FormatException('Expected WebP raster');
    return bytes;
  }
}
class GeneratedWordImage extends StatefulWidget {
  final GeneratedWordImages catalog;
  final Word word;
  const GeneratedWordImage({super.key,required this.catalog,required this.word});
  @override
  State<GeneratedWordImage> createState()=>_GeneratedWordImageState();
}
class _GeneratedWordImageState extends State<GeneratedWordImage> {
  late Future<Uint8List> image=widget.catalog.read(widget.word.id);
  @override
  void didUpdateWidget(covariant GeneratedWordImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if(oldWidget.catalog!=widget.catalog||oldWidget.word.id!=widget.word.id) image=widget.catalog.read(widget.word.id);
  }
  @override
  Widget build(BuildContext context)=>FutureBuilder<Uint8List>(
    future:image,
    builder:(context,snapshot) {
      if(snapshot.hasError) return const Center(child:Icon(Icons.broken_image_outlined,semanticLabel:'Generated picture unavailable'));
      if(!snapshot.hasData) return const Center(child:SizedBox.square(dimension:20,child:CircularProgressIndicator(strokeWidth:2)));
      return Image.memory(snapshot.data!,fit:BoxFit.contain,excludeFromSemantics:true,errorBuilder:(_,error,stack)=>const Center(child:Icon(Icons.broken_image_outlined)));
    },
  );
}
