import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'pilot_catalog.dart';
import 'pilot_widgets.dart';

/// Local review only. No score writes or course activation; route is debug only.
class PilotPreviewScreen extends StatelessWidget {
  const PilotPreviewScreen({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff087c9d)),
    ),
    home: _PilotReviewPage(onExit: () => Navigator.of(context).pop()),
  );
}

class _PilotReviewPage extends StatefulWidget {
  final VoidCallback onExit;
  const _PilotReviewPage({required this.onExit});
  @override
  State<_PilotReviewPage> createState() => _PilotPreviewScreenState();
}

class _PilotPreviewScreenState extends State<_PilotReviewPage> {
  PilotCatalog? catalog;
  String? error;
  bool busy = false, low = false;
  Future<void> _open() async {
    if (busy) {
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final path = await FilePicker.platform.getDirectoryPath(
        dialogTitle: 'Choose compiled V3 pilot directory',
      );
      if (path == null) {
        return;
      }
      final loaded = await PilotCatalog.open(
        Directory(path),
        allowReviewCandidates: true,
      );
      if (mounted) {
        setState(() => catalog = loaded);
      }
    } catch (e) {
      if (mounted) {
        setState(() => error = 'Could not open local pilot: $e');
      }
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = catalog;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back to Pupilex',
          onPressed: widget.onExit,
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('2D pilot review'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  const Text(
                    'Development preview — unapproved art, no learning scores. Choose the compiled folder.',
                    textAlign: TextAlign.center,
                  ),
                  FilledButton(
                    onPressed: busy ? null : _open,
                    child: Text(busy ? 'Opening…' : 'Open local pilot'),
                  ),
                  if (error != null) Text(error!),
                  if (c != null)
                    SwitchListTile(
                      title: const Text('Low-memory images'),
                      value: low,
                      onChanged: (v) => setState(() => low = v),
                    ),
                ],
              ),
            ),
            if (c != null)
              Expanded(
                child: DefaultTabController(
                  length: 2,
                  child: Column(
                    children: [
                      const TabBar(
                        tabs: [
                          Tab(text: 'Concepts'),
                          Tab(text: 'Scenes'),
                        ],
                      ),
                      Expanded(
                        child: TabBarView(
                          children: [
                            GridView.builder(
                              padding: const EdgeInsets.all(12),
                              gridDelegate:
                                  const SliverGridDelegateWithMaxCrossAxisExtent(
                                    maxCrossAxisExtent: 180,
                                    mainAxisExtent: 180,
                                    crossAxisSpacing: 8,
                                    mainAxisSpacing: 8,
                                  ),
                              itemCount: c.assets.length - c.scenes.length,
                              itemBuilder: (context, index) {
                                final a = c.assets.values
                                    .where((a) => a.type != 'scene')
                                    .elementAt(index);
                                return InkWell(
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute<void>(
                                      builder: (_) => Scaffold(
                                        appBar: AppBar(title: Text(a.label)),
                                        body: ListView(
                                          padding: const EdgeInsets.all(16),
                                          children: [
                                            PilotImage(
                                              catalog: c,
                                              asset: a,
                                              role: low
                                                  ? ImageRole.low
                                                  : ImageRole.normal,
                                            ),
                                            Text(a.description),
                                            const Text(
                                              'Editorial approval pending',
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Expanded(
                                        child: PilotImage(
                                          catalog: c,
                                          asset: a,
                                          role: ImageRole.thumb,
                                        ),
                                      ),
                                      Text(
                                        a.label,
                                        textAlign: TextAlign.center,
                                        maxLines: 2,
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                            SingleChildScrollView(
                              padding: const EdgeInsets.all(12),
                              child: PilotSceneExplorer(
                                catalog: c,
                                pages: c.scenes.values.toList(),
                                lowMemory: low,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
