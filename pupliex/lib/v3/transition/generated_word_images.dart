import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models.dart';
import '../../core/repository.dart';
import '../preview/edition.dart';
import '../preview/private_scenes.dart';
import '../preview/private_glossary.dart';

/// Owner-local AI-generated raster previews. Never treated as signed or
/// editorially approved media; never used to qualify a graded exercise.
final class GeneratedWordImages {
  static const directory='assets/generated_words/';
  final AssetBundle bundle;
  final Map<String, ({String path,String hash,int bytes})> _entries;
  final Future<PrivateScenes?> Function()? _loadScenes;
  bool get hasPagePreviews => _loadScenes != null;
  late final Future<PrivateScenes?> scenes = _loadScenes?.call() ?? Future.value(null);
  final PrivateGlossary? glossary;
  GeneratedWordImages._(this.bundle,this._entries,this._loadScenes,this.glossary);
  static Future<GeneratedWordImages?> load(Repository repo,{AssetBundle? bundle, Iterable<String> studyAssets=const []}) async {
    if (!studyPreviewAllowed) return null;
    final source=bundle??rootBundle;
    final assets=(await AssetManifest.loadFromAssetBundle(source)).listAssets().toSet();
    if (studyAssets.isNotEmpty) {
      // Ignore stale, locally staged overlay assets in portable mode.
      assets.removeWhere((path) => path.startsWith(directory) &&
          !path.startsWith('${directory}bundled/'));
      assets.addAll(studyAssets);
    }
    final entries=<String,({String path,String hash,int bytes})>{};
    for(final folder in ['${directory}bundled/',directory]) {
      try {
        if(!assets.contains('${folder}manifest.json')) continue;
        final bytes=await source.load('${folder}manifest.json');
        if(bytes.lengthInBytes>4*1024*1024) throw const FormatException('Manifest too large');
        final raw=jsonDecode(utf8.decode(bytes.buffer.asUint8List(bytes.offsetInBytes,bytes.lengthInBytes)));
        if(raw is! Map||raw['schemaVersion']!=1||raw['status']!='development-preview'||raw['entries'] is! List) {
          throw const FormatException('Invalid generated preview manifest');
        }
        final group=<String,({String path,String hash,int bytes})>{};
        for(final row in raw['entries'] as List) {
          if(row is! Map) throw const FormatException('Invalid preview entry');
          final id=row['wordId'];
          if(id is! String||!RegExp(r'^[A-Za-z0-9_-]{1,100}$').hasMatch(id)||group.containsKey(id)) throw const FormatException('Invalid or duplicate vocabulary ID');
          final word=repo.word(id);
          if(word==null) throw const FormatException('Unknown vocabulary ID');
          // The preview manifest is made from exact input rows. Editorial
          // spelling repairs must not reject every raster in the whole book.
          final identity=sha256.convert(utf8.encode(jsonEncode([word.id,word.sourceText,word.kind,word.topicId,word.page]))).toString();
          if(row.containsKey('identitySha256')) {
            if(row['identitySha256']!=identity) throw const FormatException('Vocabulary identity mismatch');
          } else if(word.text!=row['text']||word.kind!=row['kind']||word.topicId!=row['topicId']||word.page!=row['page']) {
            throw const FormatException('Vocabulary identity mismatch');
          }
          final hash=row['sha256'],length=row['bytes'],file=row['file'];
          if((file!='$id.webp'&&file!='$id.png')||hash is! String||!RegExp(r'^[0-9a-f]{64}$').hasMatch(hash)||length is! int||length<=0||length>2*1024*1024||!assets.contains('$folder$file')) throw const FormatException('Invalid image mapping');
          group[id]=(path:'$folder$file',hash:hash,bytes:length);
        }
        entries.addAll(group);
      } catch(error) {
        debugPrint('Generated image preview rejected: ${error.runtimeType}');
      }
    }
    Future<PrivateScenes?> loadScenes() async {
      try {
        return await PrivateScenes.open(repo, source, assets);
      } catch (error) {
        debugPrint('Private scene preview rejected: ${error.runtimeType}');
        return null;
      }
    }
    final canPreview = entries.length == repo.wordCount &&
        assets.contains(PrivateScenes.index) &&
        !assets.contains('${directory}manifest.json');
    PrivateGlossary? glossary;
    if (canPreview && assets.contains(PrivateGlossary.path)) {
      try {
        glossary = await PrivateGlossary.open(repo,source);
      } catch (error) {
        debugPrint('Translation preview rejected: ${error.runtimeType}');
      }
    }
    final result = entries.isEmpty ? null : GeneratedWordImages._(
      source, Map.unmodifiable(entries), canPreview ? loadScenes : null, glossary,
    );
    // The standalone edition must start with its complete, verified catalog.
    if (bundledStudy &&
        (!canPreview || glossary?.count != repo.wordCount ||
            await result?.scenes == null)) {
      throw const FormatException('Incomplete offline dictionary');
    }
    return result;
  }
  int get count => _entries.length;
  bool contains(String id)=>_entries.containsKey(id);
  Future<Uint8List> read(String id) async {
    final entry=_entries[id];
    if(entry==null) throw const FormatException('Unmapped image');
    final data=await bundle.load(entry.path);
    final bytes=data.buffer.asUint8List(data.offsetInBytes,data.lengthInBytes);
    if(bytes.length!=entry.bytes||sha256.convert(bytes).toString()!=entry.hash) throw const FormatException('Image integrity mismatch');
    final webp=bytes.length>=12&&ascii.decode(bytes.sublist(0,4),allowInvalid:true)=='RIFF'&&ascii.decode(bytes.sublist(8,12),allowInvalid:true)=='WEBP';
    const pngMagic=[137,80,78,71,13,10,26,10];
    final png=bytes.length>=8&&listEquals(bytes.sublist(0,8),pngMagic);
    if(!(entry.path.endsWith('.webp')&&webp||entry.path.endsWith('.png')&&png)) throw const FormatException('Expected raster image');
    return bytes;
  }
}
class GeneratedWordImage extends StatefulWidget {
  final GeneratedWordImages catalog;
  final Word word;
  final int? cacheWidth;
  const GeneratedWordImage({super.key,required this.catalog,required this.word,this.cacheWidth});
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
      // A re-used widget must never show bytes from its previous word.
      if(snapshot.connectionState!=ConnectionState.done) return const Center(child:SizedBox.square(dimension:20,child:CircularProgressIndicator(strokeWidth:2)));
      if(snapshot.hasError) return const Center(child:Icon(Icons.broken_image_outlined,semanticLabel:'Generated picture unavailable'));
      if(!snapshot.hasData) return const Center(child:SizedBox.square(dimension:20,child:CircularProgressIndicator(strokeWidth:2)));
      return Image.memory(snapshot.data!,fit:BoxFit.contain,cacheWidth:widget.cacheWidth,excludeFromSemantics:true,errorBuilder:(_,error,stack)=>const Center(child:Icon(Icons.broken_image_outlined)));
    },
  );
}
