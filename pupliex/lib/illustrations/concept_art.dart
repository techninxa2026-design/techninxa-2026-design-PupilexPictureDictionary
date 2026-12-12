part of 'vector_art.dart';

/// Each entry maps to a deliberately authored depiction. Unclear extraction
/// t007_04 ("Id") and truncated t010_010 are not assigned an invented meaning.
const weatherArt = <String, String>{
  't007_01': 'hot',
  't007_02': 'warm',
  't007_03': 'cool',
  't007_05': 'freezing',
  't007_06': 'sunny',
  't007_07': 'cloudy',
  't007_08': 'rain',
  't007_09': 'snow',
  't007_010': 'wind',
  't007_011': 'fog',
  't007_012': 'humid',
  't007_013': 'icy',
  't007_014': 'smog',
  't007_015': 'heatwave',
  't007_016': 'thunderstorm',
  't007_017': 'lightning',
  't007_018': 'hailstorm',
  't007_019': 'hail',
  't007_020': 'snowstorm',
  't007_021': 'duststorm',
};
const relationArt = <String, String>{
  't010_01': 'left',
  't010_02': 'right',
  't010_03': 'behind',
  't010_04': 'front',
  't010_05': 'inside',
  't010_06': 'above',
  't010_07': 'below',
  't010_08': 'on',
  't010_09': 'under',
};
const countArt = <String, int>{
  't011_01': 1,
  't011_02': 2,
  't011_03': 3,
  't011_04': 4,
  't011_05': 5,
  't011_06': 6,
  't011_07': 7,
  't011_08': 8,
  't011_09': 9,
  't011_010': 10,
  't011_011': 11,
  't011_012': 12,
  't011_013': 13,
  't011_014': 14,
  't011_015': 15,
  't011_016': 16,
  't011_017': 17,
  't011_018': 18,
  't011_019': 19,
  't011_020': 20,
  't011_021': 21,
  't011_030': 30,
  't011_040': 40,
  't011_060': 60,
  't011_070': 70,
  't011_080': 80,
  't011_090': 90,
  't011_0100': 100,
};
const measureArt = <String, String>{
  't011_11': 'foot',
  't011_17': '10percent',
  't011_110': '80percent',
  't011_111': '100percent',
  't011_112': 'centimeter',
  't011_113': 'feet',
  't011_114': 'height',
  't011_115': 'depth',
  't011_116': 'length',
  't011_117': 'width',
};
bool hasConceptArt(Word w) =>
    weatherArt.containsKey(w.id) ||
    relationArt.containsKey(w.id) ||
    countArt.containsKey(w.id) ||
    measureArt.containsKey(w.id);

/// Only the clearly distinguishable weather cues and exact counted arrays enter
/// the first-pass quiz registry. Spatial relations need contextual grading.
bool conceptQuizEligible(Word w) =>
    countArt.containsKey(w.id) ||
    const {
      'sunny',
      'cloudy',
      'rain',
      'snow',
      'wind',
      'fog',
      'lightning',
      'hail',
      'duststorm',
    }.contains(weatherArt[w.id]);

extension _ConceptDraw on _D {
  void cloud(double x, double y, Color col, {double scale = 1}) {
    c.save();
    c.translate(x, y);
    c.scale(scale);
    oval(0, 13, 62, 24, col, ink);
    dot(16, 17, 14, col);
    dot(35, 12, 21, col);
    dot(52, 20, 14, col);
    box(8, 21, 47, 13, col, 6);
    c.restore();
  }

  void sun(double x, double y, double r) {
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      line(
        x + (r + 5) * math.cos(a),
        y + (r + 5) * math.sin(a),
        x + (r + 11) * math.cos(a),
        y + (r + 11) * math.sin(a),
        gold,
        2.8,
      );
    }
    dot(x, y, r, gold, const Color(0xffb78a35));
    shine(x - r * .45, y - r * .6, r * .6, r * .4);
  }

  void snowflake(double x, double y, double r) {
    for (var i = 0; i < 3; i++) {
      final a = i * math.pi / 3;
      line(
        x - r * math.cos(a),
        y - r * math.sin(a),
        x + r * math.cos(a),
        y + r * math.sin(a),
        const Color(0xffeafaff),
        2,
      );
    }
  }

  void thermometer(double level) {
    box(55, 15, 20, 78, paper, 10, ink);
    dot(65, 95, 16, red, ink);
    box(61, 23, 8, 69, const Color(0xffd3e1e8), 4);
    box(61, 92 - 66 * level, 8, 66 * level, red, 4);
    dot(65, 95, 10, red);
    for (var i = 0; i < 7; i++) {
      line(76, 25 + i * 10, 84, 25 + i * 10, ink, 1.2);
    }
  }

  void weather(String kind, double phase) {
    final t = phase.clamp(0.0, 1.0).toDouble(), dark = const Color(0xff687c92);
    final temperature = const {
      'hot': .94,
      'warm': .73,
      'cool': .37,
      'freezing': .04,
      'heatwave': 1.0,
    }[kind];
    box(6, 6, 128, 108, const Color(0xffcfe7f1), 13);
    if (temperature != null) {
      box(
        6,
        6,
        128,
        108,
        temperature > .8
            ? const Color(0xfffce3b8)
            : temperature < .4
            ? const Color(0xffcde6f3)
            : const Color(0xffe5edcb),
        13,
      );
      thermometer(temperature);
      if (temperature > .8) {
        sun(108, 29, 12);
        for (var i = 0; i < 3; i++) {
          arc(Rect.fromLTWH(94.0 + i * 9, 62, 7, 20), 1.4, 3.5, red, 2);
        }
      }
      if (temperature < .4) {
        snowflake(105, 36, 10);
        if (kind == 'freezing') snowflake(101, 80, 15);
      }
      return;
    }
    poly([
      6,
      88,
      46,
      76,
      75,
      86,
      108,
      69,
      134,
      82,
      134,
      114,
      6,
      114,
    ], const Color(0xff95b986));
    if (kind == 'sunny') {
      sun(91, 38, 21);
      cloud(19, 46, Colors.white, scale: .6);
      return;
    }
    if (kind == 'wind' || kind == 'duststorm') {
      final dust = kind == 'duststorm';
      if (dust) box(6, 6, 128, 108, const Color(0xffe4c39a), 13);
      final bend = math.sin(t * math.pi * 2) * 4;
      line(37, 101, 48 + bend, 45, wood, 8);
      oval(33 + bend, 25, 47, 39, green, leafGreen);
      for (var i = 0; i < 4; i++) {
        final y = 26.0 + i * 21, x = 12.0 + (i % 2) * 23;
        c.drawPath(
          Path()
            ..moveTo(x, y)
            ..quadraticBezierTo(x + 35, y - 8, x + 62, y)
            ..quadraticBezierTo(x + 87, y + 9, x + 110, y - 3),
          stroke(dust ? const Color(0xffaf825b) : Colors.white, 3),
        );
        if (dust)
          for (var j = 0; j < 6; j++) {
            dot(14 + (j * 21 + i * 11 + t * 35) % 112, y + 8, 1.5, wood);
          }
      }
      return;
    }
    if (kind == 'fog' || kind == 'smog') {
      final smog = kind == 'smog';
      box(19, 49, 31, 49, dark, 3);
      box(53, 32, 32, 66, const Color(0xff8b9eaa), 3);
      box(88, 55, 24, 43, dark, 3);
      for (var i = 0; i < 5; i++) {
        box(
          9,
          31 + i * 15,
          122,
          10,
          smog ? const Color(0xc4b6a99b) : const Color(0xd9f1f5f5),
          5,
        );
      }
      return;
    }
    if (kind == 'icy') {
      box(9, 75, 122, 34, const Color(0xffa8d0e4), 8, ink);
      for (var i = 0; i < 4; i++) {
        line(17 + i * 26, 83, 34 + i * 26, 98, Colors.white, 2);
      }
      cloud(26, 22, paper);
      snowflake(99, 48, 13);
      return;
    }
    if (kind == 'humid') {
      sun(100, 28, 12);
      cloud(17, 23, paper, scale: .8);
      oval(17, 81, 106, 22, blue, ink);
      for (var i = 0; i < 4; i++) {
        final x = 29.0 + i * 24, y = 57 - t * 14;
        c.drawPath(
          Path()
            ..moveTo(x, y + 17)
            ..quadraticBezierTo(x - 7, y + 7, x, y)
            ..quadraticBezierTo(x + 7, y - 7, x, y - 15),
          stroke(Colors.white, 3),
        );
      }
      return;
    }
    final storm = const {
      'thunderstorm',
      'lightning',
      'hailstorm',
      'snowstorm',
    }.contains(kind);
    if (storm) box(6, 6, 128, 79, const Color(0xffa8b4c5), 13);
    cloud(16, 22, storm ? dark : paper, scale: 1.15);
    cloud(59, 15, storm ? const Color(0xff52677e) : Colors.white, scale: .95);
    if (kind == 'cloudy') return;
    if (kind == 'lightning' || kind == 'thunderstorm') {
      poly(
        [75, 49, 54, 80, 72, 80, 61, 109, 101, 70, 81, 70, 96, 49],
        gold,
        ink,
      );
      if (kind == 'lightning') return;
    }
    final snow = kind == 'snow' || kind == 'snowstorm',
        hail = kind == 'hail' || kind == 'hailstorm';
    for (var i = 0; i < 9; i++) {
      final x = 18.0 + (i * 21) % 105, y = 55.0 + (i * 13 + t * 36) % 50;
      if (snow) {
        snowflake(x, y, 5);
      } else if (hail) {
        dot(x, y, 4, paper, const Color(0xff82a8c4));
      } else {
        line(x, y, x - 4, y + 10, blue, 2.6);
      }
    }
    if (snow || hail) box(8, 103, 124, 8, paper, 4);
  }

  void cube(double x, double y, Color col, {double size = 32}) {
    final shade = Color.lerp(col, ink, .22)!,
        light = Color.lerp(col, Colors.white, .28)!;
    poly([x, y, x + size, y, x + size, y + size, x, y + size], col, ink);
    poly(
      [x, y, x + 12, y - 10, x + size + 12, y - 10, x + size, y],
      light,
      ink,
    );
    poly(
      [
        x + size,
        y,
        x + size + 12,
        y - 10,
        x + size + 12,
        y + size - 10,
        x + size,
        y + size,
      ],
      shade,
      ink,
    );
  }

  void focusCube(double x, double y, double size) {
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x - 4, y - 14, size + 20, size + 18),
        const Radius.circular(7),
      ),
      stroke(const Color(0xffb1791f), 2.5),
    );
  }

  void relation(String kind, double phase) {
    box(6, 6, 128, 108, const Color(0xfff4eee3), 13);
    final shift = math.sin(phase * math.pi) * 5;
    switch (kind) {
      case 'left':
      case 'right':
        cube(22 - shift, 53, red);
        cube(78 + shift, 53, gold);
        focusCube(kind == 'left' ? 22 - shift : 78 + shift, 53, 32);
        break;
      case 'behind':
      case 'front':
        cube(66, 32, teal, size: 38);
        cube(37, 59, const Color(0xff9099a3), size: 38);
        focusCube(kind == 'behind' ? 66 : 37, kind == 'behind' ? 32 : 59, 38);
        break;
      case 'inside':
        poly([24, 42, 101, 42, 117, 29, 40, 29], const Color(0xfff0dec2), ink);
        cube(58, 41 - shift, const Color(0xff193866), size: 29);
        poly([24, 42, 101, 42, 101, 99, 24, 99], const Color(0xffdfc7a4), ink);
        poly(
          [101, 42, 117, 29, 117, 85, 101, 99],
          const Color(0xffbda486),
          ink,
        );
        // The inner cube remains visible above the open container.
        cube(58, 29 - shift, const Color(0xff193866), size: 25);
        break;
      case 'above':
      case 'below':
        cube(49, 21 - shift, green, size: 27);
        cube(49, 78, const Color(0xfff38b32), size: 27);
        focusCube(49, kind == 'above' ? 21 - shift : 78, 27);
        break;
      case 'on':
      case 'under':
        cube(48, 70, const Color(0xff20232b), size: 32);
        cube(48, 38, Colors.white, size: 32);
        focusCube(48, kind == 'on' ? 38 : 70, 32);
        break;
    }
  }

  void counted(int count, double phase) {
    box(6, 6, 128, 108, const Color(0xfff4eee3), 13);
    final cols = count <= 5 ? 5 : 10,
        rows = (count / cols).ceil(),
        r = math.min(5.8, 43 / math.max(1, rows));
    final dx = 112 / cols, dy = 90 / math.max(1, rows);
    for (var i = 0; i < count; i++) {
      final x = 14 + dx * (i % cols + .5), y = 15 + dy * (i ~/ cols + .5);
      final progress = (phase * count - i).clamp(0.0, 1.0).toDouble();
      dot(x, y, r, Color.lerp(const Color(0xff81bcb2), teal, progress)!, ink);
    }
  }

  void measure(String kind, double phase) {
    box(6, 6, 128, 108, const Color(0xfff4eee3), 13);
    if (kind.endsWith('percent')) {
      final filled = int.parse(kind.replaceAll('percent', ''));
      for (var i = 0; i < 100; i++) {
        box(
          23 + i % 10 * 9.3,
          13 + i ~/ 10 * 9.3,
          7.5,
          7.5,
          i < filled ? teal : const Color(0xffdeded4),
          1,
        );
      }
      return;
    }
    if (kind == 'foot' || kind == 'feet' || kind == 'centimeter') {
      box(15, 40, 110, 35, gold, 4, ink);
      final units = kind == 'feet'
          ? 24
          : kind == 'foot'
          ? 12
          : 10;
      for (var i = 0; i <= units; i++) {
        final x = 20 + 100 * i / units;
        line(x, 41, x, i % 2 == 0 ? 58 : 50, ink, 1.2);
      }
      if (kind == 'centimeter') {
        line(20, 85, 30, 85, blue, 3);
        text('1 cm', 43, 80, 12, ink);
      } else {
        text(kind == 'foot' ? '12 in = 1 ft' : '24 in = 2 ft', 24, 83, 12, ink);
      }
      return;
    }
    cube(43, 40, teal, size: 54);
    switch (kind) {
      case 'height':
        line(28, 40, 28, 94, red, 2);
        poly([28, 39, 23, 47, 33, 47], red);
        poly([28, 95, 23, 87, 33, 87], red);
        break;
      case 'length':
        line(43, 106, 97, 106, red, 2);
        poly([42, 106, 50, 101, 50, 111], red);
        poly([98, 106, 90, 101, 90, 111], red);
        break;
      case 'width':
        line(45, 29, 60, 16, red, 2);
        poly([44, 30, 46, 21, 53, 28], red);
        poly([61, 15, 59, 24, 52, 17], red);
        break;
      case 'depth':
        box(41, 39, 58, 56, Colors.white, 2, ink);
        box(45, 64, 50, 27, const Color(0xff8dcbdc), 2);
        line(72, 41, 72, 91, red, 2);
        poly([72, 40, 67, 48, 77, 48], red);
        poly([72, 92, 67, 84, 77, 84], red);
        break;
    }
  }
}

void _paintConcept(_D d, Word word, double phase) {
  final weather = weatherArt[word.id],
      relation = relationArt[word.id],
      count = countArt[word.id],
      measure = measureArt[word.id];
  if (weather != null) {
    d.weather(weather, phase);
  } else if (relation != null) {
    d.relation(relation, phase);
  } else if (count != null) {
    d.counted(count, phase);
  } else if (measure != null) {
    d.measure(measure, phase);
  }
}

/// A native study interaction, not a scored exercise. Every dot can be
/// selected once, and learners can replay without affecting XP/mastery.
class ConceptLab extends StatefulWidget {
  final Word word;
  const ConceptLab({super.key, required this.word});
  @override
  State<ConceptLab> createState() => _ConceptLabState();
}

class _ConceptLabState extends State<ConceptLab> {
  final counted = <int>{};
  double phase = 0;
  @override
  void didUpdateWidget(covariant ConceptLab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.word.id != widget.word.id) {
      counted.clear();
      phase = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final word = widget.word, n = countArt[word.id];
    if (n != null) {
      final cols = n <= 20 ? 5 : 10;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Tap each counter once',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Semantics(
            liveRegion: true,
            child: Text('Counted ${counted.length} of $n'),
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: counted.length / n),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, c) {
              final columns = math.min(
                cols,
                math.max(1, (c.maxWidth / 48).floor()),
              );
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: 3,
                  crossAxisSpacing: 3,
                ),
                itemCount: n,
                itemBuilder: (context, i) {
                  final done = counted.contains(i);
                  return Semantics(
                    button: true,
                    selected: done,
                    label: 'Counter ${i + 1}',
                    child: Material(
                      color: done
                          ? const Color(0xffcce9d5)
                          : const Color(0xffe4e9f4),
                      borderRadius: BorderRadius.circular(10),
                      child: InkWell(
                        key: ValueKey('counter:$i'),
                        borderRadius: BorderRadius.circular(10),
                        onTap: () {
                          if (!done) setState(() => counted.add(i));
                        },
                        child: Center(
                          child: AnimatedContainer(
                            duration: MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : const Duration(milliseconds: 180),
                            width: done ? 22 : 29,
                            height: done ? 22 : 29,
                            decoration: BoxDecoration(
                              color: done
                                  ? const Color(0xff29835b)
                                  : const Color(0xff5288c9),
                              shape: BoxShape.circle,
                            ),
                            child: done
                                ? const Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 16,
                                  )
                                : null,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
          const SizedBox(height: 8),
          if (counted.length == n)
            Text(
              'You counted all $n!',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          OutlinedButton.icon(
            onPressed: counted.isEmpty ? null : () => setState(counted.clear),
            icon: const Icon(Icons.replay),
            label: const Text('Count again'),
          ),
        ],
      );
    }
    final interactive =
        weatherArt.containsKey(word.id) || relationArt.containsKey(word.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: 1.4,
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _WordPainter(word, phase),
              child: const SizedBox.expand(),
            ),
          ),
        ),
        if (interactive) ...[
          const SizedBox(height: 8),
          Text(
            weatherArt.containsKey(word.id)
                ? 'Explore the weather motion'
                : 'Explore the spatial relationship',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Slider(
            value: phase,
            onChanged: (v) => setState(() => phase = v),
            semanticFormatterCallback: (v) =>
                '${(v * 100).round()} percent of motion',
          ),
          OutlinedButton.icon(
            onPressed: () => setState(() => phase = 0),
            icon: const Icon(Icons.replay),
            label: const Text('Reset illustration'),
          ),
        ],
      ],
    );
  }
}
