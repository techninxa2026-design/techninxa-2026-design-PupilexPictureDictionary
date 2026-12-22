import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/px_text.dart';
import '../theme/tokens.dart';
import '../widgets/glass_bar.dart';
import '../widgets/pip_mascot.dart';
import '../widgets/px_button.dart';
import '../widgets/px_progress.dart';
import '../widgets/px_sheet.dart';
import '../widgets/px_tile.dart';
import '../widgets/skeleton.dart';

void main() => runApp(
  const MaterialApp(debugShowCheckedModeBanner: false, home: DevGallery()),
);

/// Developer-only component gallery; no progress or learning data is changed.
class DevGallery extends StatefulWidget {
  const DevGallery({super.key});
  @override
  State<DevGallery> createState() => _DevGalleryState();
}

class _DevGalleryState extends State<DevGallery> {
  Brightness brightness = Brightness.light;
  double progress = .62;
  bool selected = false, loading = false, blur = true;
  @override
  Widget build(BuildContext context) => Theme(
    data: pupilexTheme(brightness),
    child: Builder(
      builder: (context) {
        final ink = PxTokens.ink(brightness);
        return Scaffold(
          appBar: AppBar(
            title: const Text('Component gallery'),
            actions: [
              IconButton(
                tooltip: 'Switch light and dark theme',
                onPressed: () => setState(
                  () => brightness = brightness == Brightness.light
                      ? Brightness.dark
                      : Brightness.light,
                ),
                icon: Icon(
                  brightness == Brightness.light
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_rounded,
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: PxTokens.column),
                child: ListView(
                  padding: const EdgeInsets.all(PxTokens.s20),
                  children: [
                    Text(
                      'Pupilex design system',
                      style: PxText.display.copyWith(color: ink),
                    ),
                    const SizedBox(height: PxTokens.s16),
                    Text(
                      'Typography',
                      style: PxText.titleL.copyWith(color: ink),
                    ),
                    for (final entry in [
                      ('Display', PxText.display),
                      ('Title L', PxText.titleL),
                      ('Title M', PxText.titleM),
                      ('Body L', PxText.bodyL),
                      ('Body M', PxText.bodyM),
                      ('Label', PxText.label),
                      ('123', PxText.numeral),
                    ])
                      Text(entry.$1, style: entry.$2.copyWith(color: ink)),
                    const SizedBox(height: PxTokens.s20),
                    Text(
                      'Buttons and tiles',
                      style: PxText.titleL.copyWith(color: ink),
                    ),
                    const SizedBox(height: PxTokens.s8),
                    PxButton(
                      label: 'Primary keycap',
                      icon: Icons.play_arrow_rounded,
                      onTap: () => PxToast.show(context, 'Ready to learn!'),
                    ),
                    const SizedBox(height: PxTokens.s8),
                    PxButton(
                      label: 'Tonal button',
                      variant: PxButtonVariant.tonal,
                      onTap: () => PxToast.show(context, 'Tonal action'),
                    ),
                    PxButton(
                      label: 'Text action',
                      variant: PxButtonVariant.text,
                      onTap: () => PxToast.show(context, 'Text action'),
                    ),
                    const PxButton(label: 'Unavailable'),
                    const SizedBox(height: PxTokens.s12),
                    PxTile(
                      onTap: () => setState(() => selected = !selected),
                      semanticLabel: 'Example tile',
                      illustration: const PipMascot(
                        mood: PipMood.happy,
                        size: 56,
                      ),
                      child: Text(
                        selected ? 'Tile selected' : 'Tonal bento tile',
                        style: PxText.titleM.copyWith(color: ink),
                      ),
                    ),
                    const SizedBox(height: PxTokens.s12),
                    Wrap(
                      spacing: PxTokens.s8,
                      runSpacing: PxTokens.s8,
                      children: [
                        const PxPill(
                          label: '5 day streak',
                          icon: Icons.local_fire_department_rounded,
                          accent: PxTokens.sun,
                        ),
                        PxChip(
                          label: 'Example chip',
                          selected: selected,
                          onSelected: (v) => setState(() => selected = v),
                        ),
                      ],
                    ),
                    const SizedBox(height: PxTokens.s20),
                    Text('Progress', style: PxText.titleL.copyWith(color: ink)),
                    const SizedBox(height: PxTokens.s12),
                    PxProgressBar(
                      value: progress,
                      combo: progress > .7 ? 3 : 0,
                    ),
                    Slider(
                      value: progress,
                      onChanged: (v) => setState(() => progress = v),
                    ),
                    Center(
                      child: PxRing(
                        value: progress,
                        size:
                            96 +
                            (MediaQuery.textScalerOf(context).scale(20) - 20)
                                    .clamp(0.0, 80.0)
                                    .toDouble() *
                                2,
                        child: Text(
                          '${(progress * 100).round()}%',
                          style: PxText.titleM.copyWith(color: ink),
                        ),
                      ),
                    ),
                    const SizedBox(height: PxTokens.s12),
                    for (var box = 0; box <= 5; box++)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: PxTokens.s4,
                        ),
                        child: MasteryPips(box: box),
                      ),
                    const SizedBox(height: PxTokens.s20),
                    Text(
                      'Pip moods',
                      style: PxText.titleL.copyWith(color: ink),
                    ),
                    Wrap(
                      spacing: PxTokens.s12,
                      runSpacing: PxTokens.s12,
                      children: [
                        for (final mood in PipMood.values)
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              PipMascot(
                                mood: mood,
                                size: 56,
                                animate: mood == PipMood.idle,
                              ),
                              Text(
                                mood.name,
                                style: PxText.label.copyWith(color: ink),
                              ),
                            ],
                          ),
                      ],
                    ),
                    const SizedBox(height: PxTokens.s20),
                    PxButton(
                      label: 'Open draggable sheet',
                      onTap: () => PxSheet.show<void>(
                        context,
                        builder: (context, controller) => ListView(
                          controller: controller,
                          padding: const EdgeInsets.all(PxTokens.s20),
                          children: [
                            const Text(
                              'Drag to expand or collapse',
                              style: PxText.titleL,
                            ),
                            for (var i = 0; i < 12; i++)
                              ListTile(title: Text('Gallery item ${i + 1}')),
                            PxButton(
                              label: 'Close sheet',
                              onTap: () => Navigator.pop(context),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: PxTokens.s12),
                    SwitchListTile(
                      title: const Text('Show loading skeleton'),
                      value: loading,
                      onChanged: (v) => setState(() => loading = v),
                    ),
                    if (loading)
                      const PxSkeleton()
                    else
                      const PxTile(child: Text('Image loaded')),
                    const SizedBox(height: PxTokens.s12),
                    SwitchListTile(
                      title: const Text('Enable glass blur'),
                      value: blur,
                      onChanged: (v) => setState(() => blur = v),
                    ),
                    // Deliberately a solid preview over a stationary background.
                    GlassBar(
                      blur: blur,
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Icon(Icons.home_rounded),
                          Icon(Icons.auto_stories_rounded),
                          Icon(Icons.sports_esports_rounded),
                          Icon(Icons.insights_rounded),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}
