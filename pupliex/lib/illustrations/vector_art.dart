import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/models.dart';
import '../core/ui_feedback.dart';

part 'concept_art.dart';
part 'housing_art.dart';
part 'bed_bath_art.dart';
part 'family_art.dart';
part 'maintenance_art.dart';
part 'produce_art.dart';
part 'kitchen_tools_art.dart';
part 'deli_pack_art.dart';
part 'market_art.dart';

/// Original vector artwork. Stable vocabulary IDs are the only link to the book.
const schoolArt = <String, String>{
  't001_01': 'board',
  't001_02': 'screen',
  't001_03': 'student',
  't001_04': 'projector',
  't001_05': 'teacher',
  't001_06': 'desk',
  't001_07': 'chair',
  't001_0A': 'raise',
  't001_0C': 'listen',
  't001_0D': 'stand',
  't001_0E': 'sit',
  't001_0G': 'write',
  't001_0H': 'erase',
  't001_18': 'bookcase',
  't001_19': 'globe',
  't001_110': 'clock',
  't001_111': 'cassette',
  't001_112': 'map',
  't001_113': 'sharpener',
  't001_114': 'bulletin',
  't001_115': 'computer',
  't001_116': 'chalk',
  't001_117': 'boardEraser',
  't001_118': 'pen',
  't001_119': 'marker',
  't001_120': 'pencil',
  't001_121': 'eraser',
  't001_122': 'textbook',
  't001_123': 'workbook',
  't001_125': 'paper',
  't001_126': 'notebook',
  't001_127': 'ruler',
  't001_128': 'dictionary',
  't001_129': 'pictureDictionary',
  't001_130': 'alphabet',
  't001_131': 'numbers',
};
const colorArt = <String, Color>{
  't009_01': Color(0xff2875d4),
  't009_02': Color(0xff193866),
  't009_03': Color(0xff8bd4f4),
  't009_04': Color(0xff25b9b5),
  't009_05': Color(0xff878b93),
  't009_06': Color(0xfff38b32),
  't009_07': Color(0xff8454bd),
  't009_08': Color(0xff32954b),
  't009_09': Color(0xffdfc7a4),
  't009_010': Color(0xffed8eb6),
  't009_011': Color(0xff8a573c),
  't009_012': Color(0xfff1d34a),
  't009_013': Color(0xffd84c4c),
  't009_014': Color(0xffffffff),
  't009_015': Color(0xff20232b),
};
const fruitArt = <String, String>{
  't037_01': 'grapes',
  't037_02': 'pineapple',
  't037_03': 'bananas',
  't037_04': 'apple',
  't037_05': 'peach',
  't037_06': 'pear',
  't037_07': 'apricot',
  't037_09': 'grapefruit',
  't037_010': 'orange',
  't037_011': 'lemon',
  't037_012': 'lime',
  't037_013': 'tangerine',
  't037_014': 'avocado',
  't037_015': 'cantaloupe',
  't037_016': 'cherries',
  't037_018': 'raspberry',
  't037_019': 'blueberry',
  't037_020': 'papaya',
  't037_021': 'mango',
  't037_022': 'coconut',
  't037_023': 'nuts',
  't037_024': 'watermelon',
  't037_025': 'dates',
  't037_026': 'prunes',
  't037_028': 'unripe',
  't037_029': 'ripe',
  't037_030': 'rotten',
};
bool hasVectorArt(Word w) =>
    schoolArt.containsKey(w.id) ||
    colorArt.containsKey(w.id) ||
    fruitArt.containsKey(w.id) ||
    hasConceptArt(w) ||
    hasHousingArt(w) ||
    hasBedBathArt(w) ||
    hasFamilyArt(w) ||
    hasMaintenanceArt(w) ||
    hasProduceArt(w) ||
    hasKitchenToolsArt(w) ||
    hasDeliPackArt(w) ||
    hasMarketArt(w);
Iterable<Word> vectorWords(Topic t) => t.words.where(hasVectorArt);

/// Unambiguous, label-free initial art subset. Similar fruit and color variants,
/// printed letters/numbers, and subtle book categories are study-only.
bool vectorQuizEligible(Word w) =>
    familyQuizEligible(w) ||
    bedBathQuizEligible(w) ||
    conceptQuizEligible(w) ||
    housingQuizEligible(w) ||
    (colorArt.containsKey(w.id) &&
        !const {'t009_02', 't009_03', 't009_04'}.contains(w.id)) ||
    const {
      'board',
      'screen',
      'student',
      'projector',
      'teacher',
      'desk',
      'chair',
      'bookcase',
      'globe',
      'clock',
      'cassette',
      'computer',
      'pencil',
      'ruler',
      'notebook',
      'sharpener',
      'bulletin',
      'map',
      'eraser',
    }.contains(schoolArt[w.id]) ||
    const {
      'grapes',
      'pineapple',
      'bananas',
      'apple',
      'pear',
      'lemon',
      'avocado',
      'cherries',
      'raspberry',
      'blueberry',
      'papaya',
      'mango',
      'coconut',
      'watermelon',
      'nuts',
    }.contains(fruitArt[w.id]);
const ink = Color(0xff29394d),
    paper = Color(0xfffbf7ed),
    wood = Color(0xffba8051),
    teal = Color(0xff3e9b91),
    blue = Color(0xff5288c9),
    green = Color(0xff54895f),
    gold = Color(0xffe8b94f),
    red = Color(0xffd65d59),
    skin = Color(0xffdba277),
    purple = Color(0xff806cba),
    leafGreen = Color(0xff397c52);

class _D {
  final Canvas c;
  final bool modeled;
  const _D(this.c, {this.modeled = false});
  // Material shading is deliberately bounded to larger, opaque, outlined forms.
  // Preserve literal color swatches, ink, small details and transparent effects.
  Paint material(Color color, Rect bounds, Color? edge) {
    final p = fill(color);
    if (!modeled ||
        edge == null ||
        color.a < .99 ||
        bounds.width < 9 ||
        bounds.height < 9 ||
        bounds.isEmpty) {
      return p;
    }
    final light = Color.lerp(color, Colors.white, .19)!,
        shadow = Color.lerp(color, const Color(0xff37443d), .19)!;
    p.shader = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [light, color, shadow],
      stops: const [0, .48, 1],
    ).createShader(bounds);
    return p;
  }

  Paint contour(Color color, double width) => stroke(
    modeled ? Color.lerp(color, const Color(0xff4b5448), .24)! : color,
    modeled ? width * .78 : width,
  );
  Paint fill(Color x) => Paint()
    ..color = x
    ..isAntiAlias = true;
  Paint stroke(Color x, [double w = 2]) => Paint()
    ..color = x
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  void box(
    num x,
    num y,
    num w,
    num h,
    Color col, [
    num radius = 5,
    Color? edge,
  ]) {
    final r = RRect.fromRectAndRadius(
      Rect.fromLTWH(x.toDouble(), y.toDouble(), w.toDouble(), h.toDouble()),
      Radius.circular(radius.toDouble()),
    );
    c.drawRRect(r, material(col, r.outerRect, edge));
    if (edge != null) c.drawRRect(r, contour(edge, 1.7));
  }

  void oval(num x, num y, num w, num h, Color col, [Color? edge]) {
    final r = Rect.fromLTWH(
      x.toDouble(),
      y.toDouble(),
      w.toDouble(),
      h.toDouble(),
    );
    c.drawOval(r, material(col, r, edge));
    if (edge != null) c.drawOval(r, contour(edge, 1.6));
  }

  void dot(num x, num y, num r, Color col, [Color? edge]) {
    final p = Offset(x.toDouble(), y.toDouble());
    c.drawCircle(
      p,
      r.toDouble(),
      material(col, Rect.fromCircle(center: p, radius: r.toDouble()), edge),
    );
    if (edge != null) c.drawCircle(p, r.toDouble(), contour(edge, 1.5));
  }

  void line(num x, num y, num a, num b, Color col, [double w = 2]) =>
      c.drawLine(
        Offset(x.toDouble(), y.toDouble()),
        Offset(a.toDouble(), b.toDouble()),
        stroke(col, w),
      );
  void path(Path p, Color col, [Color? edge]) {
    c.drawPath(p, material(col, p.getBounds(), edge));
    if (edge != null) c.drawPath(p, contour(edge, 1.7));
  }

  void poly(List<num> v, Color col, [Color? edge]) {
    final p = Path()..moveTo(v[0].toDouble(), v[1].toDouble());
    for (var i = 2; i < v.length; i += 2) {
      p.lineTo(v[i].toDouble(), v[i + 1].toDouble());
    }
    p.close();
    path(p, col, edge);
  }

  void arc(Rect r, double a, double s, Color col, [double w = 2]) =>
      c.drawArc(r, a, s, false, stroke(col, w));
  void text(String s, double x, double y, double size, Color col) {
    final p = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          color: col,
          fontSize: size,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    p.paint(c, Offset(x, y));
    p.dispose();
  }

  void shine(num x, num y, num w, num h) =>
      oval(x, y, w, h, const Color(0x55ffffff));
  void leaf(double x, double y, [double angle = -.4]) {
    c.save();
    c.translate(x, y);
    c.rotate(angle);
    path(
      Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(12, -19, 27, -8)
        ..quadraticBezierTo(14, 7, 0, 0)
        ..close(),
      leafGreen,
    );
    line(2, 0, 21, -8, const Color(0xffb8d899), 1);
    c.restore();
  }

  void person(
    double x,
    double y, {
    bool teacher = false,
    bool seated = false,
    bool raised = false,
    bool work = false,
    double motion = 0,
  }) {
    // The original stick-like arms and oversized head are replaced with
    // articulated sleeves, tapered limbs, neck, clothing and natural features.
    final sk = teacher ? const Color(0xffaa785a) : const Color(0xffd8a486);
    final shirt = teacher ? const Color(0xff2d7465) : const Color(0xff577d9b);
    final pants = const Color(0xff414b51),
        hair = teacher ? const Color(0xff332f2b) : const Color(0xff594337);
    c.save();
    c.translate(x, y);
    if (seated) {
      line(-8, 38, -22, 51, pants, 11);
      line(-22, 51, -16, 70, pants, 8);
      line(7, 38, 20, 51, pants, 11);
      line(20, 51, 20, 70, pants, 8);
    } else {
      poly([-15, 34, -1, 34, -3, 67, -15, 67], pants, ink);
      poly([1, 34, 15, 34, 18, 67, 6, 67], pants, ink);
    }
    box(-20, 67, 18, 8, const Color(0xff413e39), 4, ink);
    box(6, 67, 20, 8, const Color(0xff413e39), 4, ink);
    path(
      Path()
        ..moveTo(-13, 0)
        ..quadraticBezierTo(0, -7, 13, 0)
        ..quadraticBezierTo(20, 15, 16, 38)
        ..lineTo(-15, 38)
        ..quadraticBezierTo(-21, 15, -13, 0)
        ..close(),
      shirt,
      ink,
    );
    box(-6, -8, 12, 11, sk, 3);
    line(-14, 6, -21, 20, shirt, 11);
    line(-21, 20, -15, 34, sk, 7);
    dot(-14, 34, 4, sk);
    final elbow = raised
        ? const Offset(23, -4)
        : work
        ? Offset(29, 8 - motion * 6)
        : const Offset(23, 21);
    final hand = raised
        ? Offset(24, -25 - motion * 5)
        : work
        ? Offset(41, 2 - motion * 6)
        : const Offset(15, 35);
    line(14, 6, elbow.dx, elbow.dy, shirt, 11);
    line(elbow.dx, elbow.dy, hand.dx, hand.dy, sk, 7);
    oval(hand.dx - 4, hand.dy - 5, 8, 10, sk);
    oval(-14, -34, 28, 30, sk, ink);
    dot(-14, -19, 3, sk);
    dot(14, -19, 3, sk);
    path(
      Path()
        ..moveTo(-14, -20)
        ..quadraticBezierTo(-21, -42, 1, -38)
        ..quadraticBezierTo(20, -40, 16, -18)
        ..lineTo(12, -29)
        ..quadraticBezierTo(-2, -23, -11, -31)
        ..close(),
      hair,
    );
    line(-8, -24, -4, -25, hair, 1.1);
    line(4, -25, 8, -24, hair, 1.1);
    dot(-5, -20, 1.3, ink);
    dot(6, -20, 1.3, ink);
    line(0, -19, -1, -15, const Color(0xffa76c4f), 1);
    arc(
      const Rect.fromLTWH(-4, -15, 9, 7),
      .15,
      2.75,
      const Color(0xff8e5342),
      1.1,
    );
    if (teacher) {
      line(-8, 1, 0, 10, paper, 1.5);
      line(8, 1, 0, 10, paper, 1.5);
    }
    line(-11, 34, 11, 34, Color.lerp(shirt, ink, .3)!, 1);
    c.restore();
  }

  void board([bool erased = false]) {
    box(12, 22, 116, 73, wood, 4, ink);
    box(17, 27, 106, 61, const Color(0xff3e7061), 2);
    if (!erased) {
      line(29, 43, 77, 43, paper, 3);
      line(29, 54, 60, 54, paper, 3);
      poly([91, 40, 105, 66, 80, 66], const Color(0x33ffffff), paper);
    }
    box(22, 87, 97, 6, const Color(0xff805239), 2);
    box(35, 84, 18, 3, paper, 1);
    box(96, 82, 15, 5, gold, 1);
  }

  void desk() {
    poly([25, 37, 108, 37, 126, 53, 43, 54], const Color(0xffe7bd84), ink);
    poly([43, 54, 126, 53, 125, 66, 43, 68], wood, ink);
    poly([25, 37, 43, 54, 43, 68, 25, 51], const Color(0xff94603e), ink);
    line(32, 53, 30, 103, ink, 7);
    line(48, 66, 47, 111, ink, 7);
    line(116, 66, 118, 109, ink, 7);
    line(107, 48, 109, 94, ink, 6);
    box(59, 71, 43, 5, const Color(0xff7b5037), 2);
  }

  void chair() {
    box(47, 16, 52, 41, blue, 9, ink);
    line(54, 49, 53, 76, ink, 6);
    line(91, 49, 91, 76, ink, 6);
    poly([36, 65, 91, 65, 106, 80, 48, 80], const Color(0xff8ab4dc), ink);
    poly([48, 80, 106, 80, 105, 87, 48, 87], blue, ink);
    line(42, 79, 37, 111, ink, 5);
    line(52, 86, 51, 116, ink, 5);
    line(100, 86, 105, 115, ink, 5);
    line(90, 72, 90, 105, ink, 5);
  }

  void book(String kind) {
    final col = switch (kind) {
      'workbook' => gold,
      'dictionary' => blue,
      'pictureDictionary' => teal,
      'notebook' => purple,
      _ => red,
    };
    box(27, 17, 85, 88, col, 6, ink);
    box(34, 22, 75, 79, paper, 3, ink);
    if (kind == 'pictureDictionary') {
      for (var i = 0; i < 4; i++) {
        final x = 43.0 + i % 2 * 31, y = 31.0 + i ~/ 2 * 29;
        box(x, y, 25, 23, i < 2 ? gold : teal, 4);
        dot(x + 12, y + 11, 6, i < 2 ? red : paper);
      }
    } else if (kind == 'workbook') {
      for (var i = 0; i < 5; i++) {
        box(43, 31 + i * 12, 6, 6, Colors.white, 1, ink);
        line(54, 34 + i * 12, 99, 34 + i * 12, blue, 1.4);
      }
    } else if (kind == 'dictionary') {
      for (var col = 0; col < 2; col++) {
        for (var row = 0; row < 9; row++) {
          line(
            42 + col * 32,
            30 + row * 7,
            65 + col * 32,
            30 + row * 7,
            ink,
            1.1,
          );
        }
      }
      line(69, 28, 69, 96, blue, 1);
    } else if (kind == 'textbook') {
      box(42, 31, 57, 31, const Color(0xffcce4e2), 3);
      poly([44, 58, 62, 40, 76, 53, 84, 45, 98, 58], green);
      dot(89, 38, 4, gold);
      for (var i = 0; i < 4; i++) {
        line(43, 70 + i * 7, 97 - i * 5, 70 + i * 7, ink, 1.4);
      }
    } else {
      for (var i = 0; i < 8; i++) {
        line(43, 31 + i * 8, 100, 31 + i * 8, const Color(0xffb2c9de), 1.3);
      }
      for (var i = 0; i < 7; i++) {
        arc(Rect.fromLTWH(21, 24.0 + i * 11, 20, 10), -.9, 4.5, ink, 3);
      }
    }
    box(101, 23, 5, 77, col, 1);
  }

  void tool(String k) {
    final col = k == 'pencil'
        ? gold
        : k == 'marker'
        ? red
        : blue;
    c.save();
    c.translate(70, 60);
    c.rotate(-.65);
    box(-8, -42, 16, 75, col, k == 'marker' ? 4 : 2, ink);
    if (k == 'pencil') {
      poly([-8, 32, 8, 32, 0, 50], const Color(0xffdfb788), ink);
      poly([-3, 44, 3, 44, 0, 50], ink);
      box(-8, -48, 16, 13, const Color(0xffe88e9d), 3, ink);
      box(-8, -36, 16, 7, const Color(0xffd4d9d6), 1, ink);
      line(-3, -27, -3, 29, paper);
    } else if (k == 'pen') {
      box(-8, -50, 16, 29, ink, 4);
      box(5, -45, 4, 23, blue, 2);
      poly([-6, 32, 6, 32, 0, 44], const Color(0xffb8c8cc), ink);
      dot(0, 44, 1.5, ink);
    } else {
      box(-10, -52, 20, 31, ink, 5);
      box(-6, 33, 12, 9, ink, 2);
      box(-6, -7, 12, 23, paper, 2);
    }
    c.restore();
  }

  void school(String k, double phase) {
    final wave = math.sin(phase * math.pi * 2);
    switch (k) {
      case 'board':
        board();
        break;
      case 'screen':
        box(18, 15, 104, 10, ink, 5);
        box(23, 23, 94, 75, Colors.white, 2, ink);
        box(19, 98, 102, 6, ink, 3);
        line(70, 104, 70, 116, ink);
        break;
      case 'student':
        person(67, 42, seated: true);
        box(24, 70, 87, 13, const Color(0xffe1ad77), 3, ink);
        line(33, 83, 31, 112, ink, 6);
        line(100, 83, 102, 112, ink, 6);
        poly([51, 66, 83, 66, 91, 72, 59, 72], paper, ink);
        break;
      case 'teacher':
        person(65, 42, teacher: true, work: true, motion: wave);
        line(100, 42, 123, 22, wood, 3);
        break;
      case 'projector':
        poly([72, 25, 128, 10, 128, 55, 72, 45], const Color(0x55f5d77f));
        box(27, 75, 86, 20, paper, 5, ink);
        box(32, 68, 76, 9, const Color(0xffa6d5d2), 2, ink);
        line(39, 69, 39, 32, ink, 6);
        line(39, 32, 69, 32, ink, 6);
        box(61, 24, 21, 16, blue, 3, ink);
        dot(78, 32, 5, gold, ink);
        box(39, 96, 60, 10, ink, 3);
        break;
      case 'desk':
        desk();
        break;
      case 'chair':
        chair();
        break;
      case 'raise':
        person(64, 41, raised: true, motion: wave);
        break;
      case 'stand':
        person(70, 41);
        break;
      case 'sit':
        c.save();
        c.translate(39, 42);
        c.scale(.65);
        chair();
        c.restore();
        person(68, 40, seated: true);
        break;
      case 'listen':
        person(45, 41, seated: true);
        box(81, 52, 51, 31, blue, 5, ink);
        dot(92, 68, 8, ink);
        dot(120, 68, 8, ink);
        box(103, 61, 9, 13, paper, 2);
        for (var i = 0; i < 3; i++) {
          arc(
            Rect.fromLTWH(
              68.0 - i * 6,
              54.0 - i * 6,
              14.0 + i * 12,
              20.0 + i * 12,
            ),
            2.5,
            1.3,
            teal,
            2,
          );
        }
        break;
      case 'write':
      case 'erase':
        c.save();
        c.translate(37, 2);
        c.scale(.73);
        board(k == 'erase');
        c.restore();
        person(46, 43, work: true, motion: wave);
        if (k == 'erase') {
          box(83, 38 - wave * 7, 14, 10, gold, 2, ink);
        } else {
          line(87, 43 - wave * 7, 96, 36 - wave * 7, paper, 4);
          line(91, 38 - wave * 7, 102, 38 - wave * 7, paper, 2);
        }
        break;
      case 'bookcase':
        box(21, 13, 98, 96, wood, 4, ink);
        box(28, 20, 84, 82, const Color(0xff76523e), 2);
        for (var row = 0; row < 3; row++) {
          for (var i = 0; i < 5; i++) {
            final h = 16.0 + i % 3 * 4;
            box(
              31 + i * 15,
              46 + row * 27 - h,
              12,
              h,
              [blue, gold, teal, red, purple][(i + row) % 5],
              1,
              ink,
            );
          }
          box(25, 46 + row * 27, 90, 4, const Color(0xffd5a675), 1, ink);
        }
        break;
      case 'globe':
        oval(31, 14, 79, 79, const Color(0xff8ec9e7), ink);
        c.save();
        c.clipPath(Path()..addOval(const Rect.fromLTWH(31, 14, 79, 79)));
        poly([
          36,
          36,
          53,
          19,
          67,
          23,
          62,
          38,
          77,
          47,
          66,
          65,
          56,
          63,
          50,
          49,
        ], green);
        poly([77, 17, 103, 27, 114, 46, 97, 54, 88, 46, 80, 56, 73, 44], green);
        poly([84, 65, 100, 60, 111, 76, 95, 89, 79, 82], green);
        c.restore();
        arc(const Rect.fromLTWH(24, 8, 94, 92), -.8, 3.8, ink, 3);
        line(72, 98, 72, 108, ink, 5);
        box(49, 107, 46, 7, wood, 3, ink);
        break;
      case 'clock':
        dot(70, 59, 43, wood, ink);
        dot(70, 59, 37, paper, ink);
        for (var i = 0; i < 12; i++) {
          final a = i * math.pi / 6;
          line(
            70 + 30 * math.sin(a),
            59 - 30 * math.cos(a),
            70 + 35 * math.sin(a),
            59 - 35 * math.cos(a),
            ink,
          );
        }
        line(70, 59, 53, 45, ink, 4);
        line(70, 59, 86, 30, blue, 3);
        line(
          70,
          59,
          70 + 28 * math.sin(wave),
          59 - 28 * math.cos(wave),
          red,
          1.5,
        );
        dot(70, 59, 4, ink);
        break;
      case 'cassette':
        box(16, 32, 108, 68, blue, 9, ink);
        box(33, 24, 74, 8, ink, 4);
        box(43, 17, 54, 8, ink, 4);
        for (final x in [34.0, 106.0]) {
          dot(x, 65, 17, ink);
          dot(x, 65, 12, const Color(0xff658091));
          for (var i = 0; i < 5; i++) {
            line(x - 8, 57 + i * 4, x + 8, 57 + i * 4, ink, 1.2);
          }
        }
        box(54, 50, 32, 28, paper, 3, ink);
        dot(62, 64, 5, ink);
        dot(78, 64, 5, ink);
        box(54, 84, 32, 5, gold, 2);
        break;
      case 'map':
        box(17, 23, 106, 76, paper, 5, ink);
        poly([23, 30, 52, 25, 58, 94, 25, 91], const Color(0xffc7dfae));
        poly([52, 25, 91, 29, 88, 94, 58, 94], const Color(0xffe9dfb7));
        poly([91, 29, 117, 24, 117, 91, 88, 94], const Color(0xffc0dce7));
        poly([33, 38, 47, 45, 42, 66, 30, 61], green);
        poly([72, 35, 88, 48, 78, 63, 65, 55], teal);
        line(29, 82, 110, 41, red, 3);
        line(55, 26, 59, 94, ink, 1);
        line(90, 29, 88, 94, ink, 1);
        break;
      case 'sharpener':
        poly([35, 36, 96, 29, 116, 56, 55, 65], const Color(0xffbfced2), ink);
        poly([55, 65, 116, 56, 116, 88, 55, 98], blue, ink);
        poly([35, 36, 55, 65, 55, 98, 35, 68], const Color(0xff3974a0), ink);
        oval(69, 42, 26, 12, ink);
        box(58, 72, 47, 8, paper, 2);
        break;
      case 'bulletin':
        box(16, 19, 108, 82, wood, 5, ink);
        box(22, 25, 96, 70, const Color(0xffc8a174), 2);
        for (var i = 0; i < 4; i++) {
          final x = 30.0 + i % 2 * 43, y = 32.0 + i ~/ 2 * 28;
          box(
            x,
            y,
            32,
            24,
            [paper, gold, const Color(0xffd0e6df), const Color(0xffe7cbe0)][i],
            1,
          );
          dot(x + 16, y + 3, 2.5, red);
          line(x + 5, y + 10, x + 26, y + 10, ink, 1);
          line(x + 5, y + 16, x + 21, y + 16, ink, 1);
        }
        break;
      case 'computer':
        box(17, 17, 106, 68, ink, 7);
        box(23, 23, 94, 51, const Color(0xffa7d5e6), 3);
        box(30, 30, 43, 35, paper, 2);
        box(36, 35, 30, 5, teal, 1);
        line(36, 47, 65, 47, blue);
        line(36, 54, 61, 54, blue);
        box(64, 85, 12, 12, ink, 2);
        box(47, 97, 46, 5, ink, 2);
        poly(
          [32, 105, 104, 105, 114, 115, 22, 115],
          const Color(0xffd5dce0),
          ink,
        );
        for (var i = 0; i < 7; i++) {
          line(38 + i * 9, 109, 38 + i * 9, 113, ink, 1);
        }
        break;
      case 'chalk':
        c.save();
        c.translate(68, 60);
        c.rotate(-.7);
        box(-10, -40, 20, 80, paper, 8, const Color(0xffc7c7bc));
        box(-4, -31, 4, 60, Colors.white, 2);
        c.restore();
        break;
      case 'boardEraser':
        poly([26, 44, 98, 34, 119, 52, 49, 64], wood, ink);
        poly([49, 64, 119, 52, 119, 79, 49, 91], ink, ink);
        poly([26, 44, 49, 64, 49, 91, 26, 70], const Color(0xff536576), ink);
        for (var i = 0; i < 5; i++) {
          line(53, 70 + i * 4, 114, 60 + i * 4, const Color(0xff81939b), 1);
        }
        break;
      case 'pen':
      case 'marker':
      case 'pencil':
        tool(k);
        break;
      case 'eraser':
        c.save();
        c.translate(70, 61);
        c.rotate(-.3);
        box(-42, -19, 84, 38, const Color(0xffee9ca7), 6, ink);
        box(-3, -19, 30, 38, paper, 3, ink);
        c.restore();
        break;
      case 'textbook':
      case 'workbook':
      case 'notebook':
      case 'dictionary':
      case 'pictureDictionary':
        book(k);
        break;
      case 'paper':
        box(32, 13, 76, 96, paper, 3, ink);
        line(46, 17, 46, 106, red, 1.5);
        for (var i = 0; i < 10; i++) {
          line(36, 25 + i * 8, 103, 25 + i * 8, const Color(0xffabc6e5), 1.2);
        }
        for (var i = 0; i < 3; i++) {
          dot(38, 30 + i * 30, 3, const Color(0xffd1d6d9), ink);
        }
        break;
      case 'ruler':
        c.save();
        c.translate(70, 60);
        c.rotate(-.65);
        box(-54, -13, 108, 26, gold, 3, ink);
        for (var i = 0; i < 21; i++) {
          line(
            -49 + i * 4.9,
            -13,
            -49 + i * 4.9,
            i % 5 == 0 ? 0 : -6,
            ink,
            i % 5 == 0 ? 1.5 : 1,
          );
        }
        c.restore();
        break;
      case 'alphabet':
        box(18, 17, 104, 85, paper, 5, ink);
        text('A B C', 29, 25, 25, blue);
        text('D E F', 29, 54, 25, teal);
        break;
      case 'numbers':
        box(18, 17, 104, 85, paper, 5, ink);
        text('1 2 3', 29, 25, 25, red);
        text('4 5 6', 29, 54, 25, purple);
        break;
    }
  }

  void roundFruit(
    Color col, {
    double x = 31,
    double y = 31,
    double w = 78,
    double h = 73,
    bool stem = true,
  }) {
    oval(x, y, w, h, col, ink);
    shine(x + w * .18, y + h * .16, w * .17, h * .26);
    if (stem) {
      line(x + w / 2, y + 2, x + w / 2 + 3, y - 11, wood, 4);
      leaf(x + w / 2 + 2, y - 7);
    }
  }

  void mango(Color col) {
    path(
      Path()
        ..moveTo(62, 23)
        ..cubicTo(101, 12, 121, 49, 104, 81)
        ..cubicTo(85, 113, 35, 110, 31, 75)
        ..cubicTo(28, 47, 39, 30, 62, 23)
        ..close(),
      col,
      ink,
    );
    leaf(64, 24);
    shine(43, 42, 14, 26);
  }

  void banana(
    Color col, {
    bool bruised = false,
    double rotation = 0,
    double x = 0,
    double y = 0,
    double scale = 1,
  }) {
    c.save();
    c.translate(70 + x, 60 + y);
    c.rotate(rotation);
    c.scale(scale);
    // A curved taper with a stem, longitudinal ridge and separate blossom tip.
    final body = Path()
      ..moveTo(-46, -27)
      ..cubicTo(-39, -4, -29, 14, -4, 19)
      ..cubicTo(17, 24, 36, 8, 45, -21)
      ..lineTo(50, -24)
      ..cubicTo(49, 10, 33, 36, 7, 41)
      ..cubicTo(-24, 45, -46, 22, -52, -18)
      ..close();
    path(body, col, const Color(0xff99824a));
    c.save();
    c.clipPath(body);
    c.drawPath(
      Path()
        ..moveTo(-47, -20)
        ..cubicTo(-32, 13, -17, 33, 5, 32)
        ..cubicTo(24, 29, 39, 10, 48, -17),
      stroke(Color.lerp(col, const Color(0xff786a3f), .32)!, 2.4),
    );
    c.drawPath(
      Path()
        ..moveTo(-40, -16)
        ..quadraticBezierTo(-20, 24, 7, 26)
        ..quadraticBezierTo(30, 21, 42, -15),
      stroke(const Color(0x77fff4b7), 1.6),
    );
    if (bruised) {
      for (var i = 0; i < 15; i++) {
        final xx = -41.0 + (i * 19) % 83, yy = -12.0 + (i * 23) % 53;
        oval(xx, yy, 5 + i % 3 * 3, 4 + i % 4 * 2, const Color(0xff5c4733));
      }
    } else {
      for (var i = 0; i < 10; i++) {
        dot(
          -26 + (i * 13) % 61,
          17 + (i * 7) % 17,
          .65,
          const Color(0xff9f803f),
        );
      }
    }
    c.restore();
    poly(
      [-52, -18, -55, -30, -50, -35, -44, -27, -46, -19],
      const Color(0xff80764b),
      ink,
    );
    poly(
      [45, -21, 46, -30, 51, -31, 53, -24, 50, -21],
      const Color(0xff514537),
      ink,
    );
    c.restore();
  }

  void appleAt(double x, double y, double scale, Color col) {
    c.save();
    c.translate(x, y);
    c.scale(scale);
    final shape = Path()
      ..moveTo(0, -25)
      ..cubicTo(-23, -40, -45, -24, -39, 3)
      ..cubicTo(-35, 26, -19, 44, -4, 33)
      ..quadraticBezierTo(0, 30, 6, 33)
      ..cubicTo(26, 46, 44, 15, 41, -9)
      ..cubicTo(40, -29, 18, -39, 0, -25)
      ..close();
    path(shape, col, const Color(0xff754d41));
    c.save();
    c.clipPath(shape);
    oval(-29, -28, 29, 49, const Color(0x25ffbc80));
    for (var i = 0; i < 24; i++) {
      dot(
        -30 + (i * 17) % 61,
        -22 + (i * 11) % 49,
        .65,
        const Color(0x6af7dbad),
      );
    }
    c.restore();
    line(-8, -24, 11, -27, const Color(0xff8e5741), 2);
    line(0, -25, 4, -43, wood, 4);
    leaf(4, -36);
    shine(-25, -16, 9, 19);
    c.restore();
  }

  void fruit(String k) {
    switch (k) {
      case 'apple':
        appleAt(49, 59, .89, const Color(0xffbd463b));
        appleAt(96, 75, .73, const Color(0xffdd7048));
        break;
      case 'grapes':
        line(70, 23, 77, 13, wood, 5);
        leaf(69, 25);
        leaf(65, 24, -2);
        for (var row = 0; row < 4; row++) {
          for (var col = 0; col < 4 - row; col++) {
            final x = 40.0 + row * 10 + col * 20, y = 40.0 + row * 19;
            dot(
              x,
              y,
              13,
              [
                purple,
                const Color(0xff674c96),
                const Color(0xff9a79c2),
              ][(row + col) % 3],
              ink,
            );
            shine(x - 6, y - 8, 6, 5);
          }
        }
        break;
      case 'pineapple':
        for (var i = 0; i < 5; i++) {
          poly(
            [
              58.0 + i * 5,
              45,
              38.0 + i * 15,
              11.0 + i % 2 * 10,
              76.0 + i * 2,
              48,
            ],
            i.isEven ? leafGreen : green,
            leafGreen,
          );
        }
        oval(35, 39, 70, 70, gold, ink);
        c.save();
        c.clipPath(Path()..addOval(const Rect.fromLTWH(35, 39, 70, 70)));
        for (var i = -3; i < 8; i++) {
          line(26 + i * 14, 35, 94 + i * 14, 111, const Color(0xffb58a39));
          line(100 + i * 14, 35, 32 + i * 14, 111, const Color(0xffb58a39));
        }
        c.restore();
        break;
      case 'bananas':
        banana(const Color(0xffd3ab42), rotation: -.36, y: -10, scale: .82);
        banana(const Color(0xffecc95a), rotation: .10, x: 4, y: 2, scale: .93);
        banana(const Color(0xfff2d574), rotation: .35, x: 2, y: 12, scale: .95);
        break;
      case 'peach':
        roundFruit(const Color(0xfff3a17c), stem: false);
        oval(66, 35, 42, 67, const Color(0xffe87e78));
        arc(
          const Rect.fromLTWH(60, 35, 20, 66),
          1.4,
          3.5,
          const Color(0xffb45f61),
        );
        leaf(68, 32);
        break;
      case 'pear':
        path(
          Path()
            ..moveTo(70, 24)
            ..cubicTo(85, 22, 86, 47, 99, 60)
            ..cubicTo(128, 98, 87, 116, 53, 106)
            ..cubicTo(13, 95, 38, 63, 48, 47)
            ..cubicTo(57, 35, 55, 23, 70, 24)
            ..close(),
          const Color(0xffa8c65e),
          ink,
        );
        line(70, 25, 75, 14, wood, 4);
        leaf(74, 19);
        shine(45, 65, 12, 26);
        break;
      case 'apricot':
        roundFruit(
          const Color(0xffeca451),
          x: 29,
          y: 40,
          w: 54,
          h: 56,
          stem: false,
        );
        roundFruit(
          const Color(0xfff2b767),
          x: 67,
          y: 51,
          w: 49,
          h: 49,
          stem: false,
        );
        arc(
          const Rect.fromLTWH(70, 54, 25, 44),
          1.4,
          3.4,
          const Color(0xffc07d3d),
        );
        leaf(55, 38);
        break;
      case 'grapefruit':
      case 'orange':
      case 'lemon':
      case 'lime':
      case 'tangerine':
        final col = switch (k) {
          'grapefruit' => const Color(0xffeeb377),
          'lemon' => const Color(0xffefcf42),
          'lime' => const Color(0xff7fba54),
          'tangerine' => const Color(0xffe77d36),
          _ => const Color(0xffee943c),
        };
        if (k == 'lemon' || k == 'lime') {
          path(
            Path()
              ..moveTo(21, 66)
              ..quadraticBezierTo(30, 28, 67, 32)
              ..quadraticBezierTo(101, 30, 116, 57)
              ..lineTo(124, 63)
              ..lineTo(115, 71)
              ..quadraticBezierTo(100, 98, 65, 96)
              ..quadraticBezierTo(30, 96, 21, 66)
              ..close(),
            col,
            ink,
          );
          shine(41, 43, 19, 10);
        } else {
          roundFruit(col, x: 24, y: 33, w: 75, h: k == 'tangerine' ? 58 : 73);
        }
        dot(95, 79, 25, paper, ink);
        dot(95, 79, 21, k == 'grapefruit' ? const Color(0xffe9878e) : col);
        for (var i = 0; i < 8; i++) {
          final a = i * math.pi / 4;
          line(
            95,
            79,
            95 + 20 * math.cos(a),
            79 + 20 * math.sin(a),
            paper,
            1.6,
          );
        }
        dot(95, 79, 3, paper);
        break;
      case 'avocado':
        path(
          Path()
            ..moveTo(69, 20)
            ..cubicTo(85, 20, 87, 46, 107, 67)
            ..cubicTo(130, 98, 100, 111, 70, 110)
            ..cubicTo(36, 111, 13, 92, 33, 64)
            ..cubicTo(51, 43, 53, 20, 69, 20)
            ..close(),
          leafGreen,
          ink,
        );
        path(
          Path()
            ..moveTo(69, 28)
            ..cubicTo(80, 28, 82, 50, 100, 72)
            ..cubicTo(116, 94, 91, 103, 70, 103)
            ..cubicTo(41, 103, 27, 91, 40, 71)
            ..cubicTo(57, 49, 59, 28, 69, 28)
            ..close(),
          const Color(0xffc9d985),
        );
        dot(70, 79, 21, wood, ink);
        shine(61, 66, 10, 9);
        break;
      case 'cantaloupe':
        roundFruit(const Color(0xffc9b079), stem: false);
        c.save();
        c.clipPath(Path()..addOval(const Rect.fromLTWH(31, 31, 78, 73)));
        for (var i = 0; i < 9; i++) {
          line(30 + i * 10, 29, 42 + i * 10, 108, const Color(0xffead9b2));
          line(26, 33 + i * 9, 113, 48 + i * 9, const Color(0xffead9b2));
        }
        c.restore();
        oval(64, 65, 60, 41, const Color(0xffe2aa64), ink);
        oval(79, 74, 29, 23, paper);
        break;
      case 'cherries':
        line(50, 70, 77, 25, leafGreen, 3);
        line(93, 76, 77, 25, leafGreen, 3);
        leaf(76, 27);
        roundFruit(
          const Color(0xffc74658),
          x: 28,
          y: 64,
          w: 43,
          h: 40,
          stem: false,
        );
        roundFruit(
          const Color(0xffe05d67),
          x: 76,
          y: 70,
          w: 39,
          h: 36,
          stem: false,
        );
        break;
      case 'raspberry':
        for (var row = 0; row < 4; row++) {
          for (var col = 0; col < 4 - (row == 3 ? 1 : 0); col++) {
            dot(
              43 + col * 18 + (row == 3 ? 8 : 0),
              43 + row * 16,
              11,
              [const Color(0xffd65b78), const Color(0xffbe4565)][(row + col) %
                  2],
              const Color(0xffa53a56),
            );
          }
        }
        leaf(66, 29);
        leaf(66, 29, -2.5);
        break;
      case 'blueberry':
        for (final p in [
          const Offset(45, 68),
          const Offset(88, 56),
          const Offset(84, 91),
        ]) {
          dot(p.dx, p.dy, 24, const Color(0xff6477b2), ink);
          for (var i = 0; i < 5; i++) {
            final a = i * math.pi * 2 / 5;
            line(
              p.dx,
              p.dy,
              p.dx + 7 * math.cos(a),
              p.dy + 7 * math.sin(a),
              const Color(0xff344b83),
              3,
            );
          }
          shine(p.dx - 15, p.dy - 17, 9, 7);
        }
        leaf(47, 37);
        break;
      case 'papaya':
        oval(35, 17, 70, 94, leafGreen, ink);
        oval(42, 23, 56, 82, const Color(0xffe9954c));
        oval(56, 32, 28, 61, const Color(0xfff6bf79));
        for (var i = 0; i < 18; i++) {
          dot(60 + i * 11 % 19, 37 + i * 13 % 50, 2.7, ink);
        }
        break;
      case 'mango':
        mango(const Color(0xffedb54f));
        break;
      case 'unripe':
        banana(const Color(0xff85ad59), rotation: -.6);
        break;
      case 'ripe':
        banana(const Color(0xffeecb5e), rotation: -.6);
        break;
      case 'rotten':
        banana(const Color(0xffb89a54), rotation: -.6, bruised: true);
        break;
      case 'coconut':
        oval(22, 30, 75, 74, const Color(0xff976749), ink);
        for (var i = 0; i < 7; i++) {
          line(
            31 + i * 8,
            46 + i % 2 * 8,
            36 + i * 8,
            90,
            const Color(0xff704a36),
            1.6,
          );
        }
        oval(62, 54, 60, 52, const Color(0xff86593d), ink);
        oval(67, 58, 50, 43, paper, ink);
        oval(76, 67, 32, 25, const Color(0xffd9ddce));
        break;
      case 'nuts':
        for (var i = 0; i < 3; i++) {
          final x = 29.0 + i * 27, y = 46.0 + i % 2 * 24;
          path(
            Path()
              ..moveTo(x, y)
              ..quadraticBezierTo(x + 20, y - 13, x + 30, y + 8)
              ..quadraticBezierTo(x + 20, y + 38, x, y + 34)
              ..quadraticBezierTo(x - 12, y + 18, x, y)
              ..close(),
            const Color(0xffba8656),
            ink,
          );
          line(x + 13, y + 1, x + 13, y + 29, const Color(0xff845437));
        }
        break;
      case 'watermelon':
        oval(21, 29, 96, 74, green, ink);
        c.save();
        c.clipPath(Path()..addOval(const Rect.fromLTWH(21, 29, 96, 74)));
        for (var i = 0; i < 5; i++) {
          final x = 33.0 + i * 19;
          arc(
            Rect.fromLTWH(x - 18, 22, 33, 89),
            -1.2,
            2.4,
            const Color(0xff315b45),
            5,
          );
        }
        c.restore();
        path(
          Path()
            ..moveTo(40, 65)
            ..lineTo(120, 65)
            ..quadraticBezierTo(112, 119, 78, 115)
            ..quadraticBezierTo(46, 112, 40, 65)
            ..close(),
          leafGreen,
          ink,
        );
        path(
          Path()
            ..moveTo(44, 65)
            ..lineTo(116, 65)
            ..quadraticBezierTo(105, 109, 78, 108)
            ..quadraticBezierTo(53, 106, 44, 65)
            ..close(),
          paper,
        );
        path(
          Path()
            ..moveTo(48, 65)
            ..lineTo(112, 65)
            ..quadraticBezierTo(103, 103, 78, 102)
            ..quadraticBezierTo(56, 101, 48, 65)
            ..close(),
          red,
        );
        for (var i = 0; i < 6; i++) {
          oval(57 + i * 11 % 44, 72 + i * 7 % 20, 3, 6, ink);
        }
        break;
      case 'dates':
      case 'prunes':
        final col = k == 'dates'
            ? const Color(0xff9b653f)
            : const Color(0xff574563);
        for (var i = 0; i < 3; i++) {
          final x = 24.0 + i * 30, y = 37.0 + i % 2 * 15;
          oval(x, y, 34, 56, col, ink);
          for (var j = 0; j < 4; j++) {
            arc(
              Rect.fromLTWH(x + 5, y + 7 + j * 8, 24, 16),
              .2,
              2.7,
              k == 'dates' ? const Color(0xff70472e) : const Color(0xff362b49),
              1.5,
            );
          }
          shine(x + 7, y + 10, 6, 14);
        }
        break;
    }
  }
}

void paintVectorWord(
  Canvas canvas,
  Word word,
  Rect dest, {
  double motion = 0,
  bool inScene = false,
}) {
  if (!hasVectorArt(word) || dest.isEmpty) return;
  final frame = inScene
      ? _sceneFrame(word.id)
      : const Rect.fromLTWH(0, 0, 140, 120);
  final scale = math.min(dest.width / frame.width, dest.height / frame.height);
  canvas.save();
  canvas.clipRect(dest);
  canvas.translate(
    dest.center.dx - frame.center.dx * scale,
    dest.center.dy - frame.center.dy * scale,
  );
  canvas.scale(scale);
  final d = _D(
    canvas,
    modeled: !colorArt.containsKey(word.id) && !hasConceptArt(word),
  );
  if (!inScene && !colorArt.containsKey(word.id) && !hasConceptArt(word)) {
    final shadow = const Rect.fromLTWH(25, 106, 90, 9);
    canvas.drawOval(
      shadow,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x25444c3d), Color(0x00444c3d)],
        ).createShader(shadow),
    );
  }
  final color = colorArt[word.id],
      school = schoolArt[word.id],
      fruit = fruitArt[word.id];
  if (color != null) {
    d.box(25, 19, 90, 82, color, 23, const Color(0xff647184));
    d.box(34, 27, 42, 9, const Color(0x33ffffff), 5);
  } else if (school != null) {
    d.school(school, motion);
  } else if (fruit != null) {
    d.fruit(fruit);
  } else if (hasHousingArt(word)) {
    _paintHousing(d, word, motion);
  } else if (hasBedBathArt(word)) {
    _paintBedBath(d, word, motion);
  } else if (hasFamilyArt(word)) {
    _paintFamily(d, word, motion);
  } else if (hasMaintenanceArt(word)) {
    _paintMaintenance(d, word, motion);
  } else if (hasProduceArt(word)) {
    _paintProduce(d, word, motion);
  } else if (hasKitchenToolsArt(word)) {
    _paintKitchenTools(d, word, motion);
  } else if (hasDeliPackArt(word)) {
    _paintDeliPack(d, word, motion);
  } else if (hasMarketArt(word)) {
    _paintMarket(d, word, motion);
  } else {
    _paintConcept(d, word, motion);
  }
  canvas.restore();
}

// Tight scene-space framing for tall and wall-mounted objects, not stretched raster crops.
Rect _sceneFrame(String id) => switch (id) {
  't028_09' => const Rect.fromLTWH(30, 6, 80, 111),
  't028_01' => const Rect.fromLTWH(18, 10, 104, 103),
  't001_01' => const Rect.fromLTWH(8, 18, 124, 82),
  't001_02' => const Rect.fromLTWH(13, 11, 114, 109),
  't001_110' => const Rect.fromLTWH(22, 11, 96, 96),
  't030_015' => const Rect.fromLTWH(30, 10, 80, 106),
  't032_04' => const Rect.fromLTWH(14, 6, 112, 110),
  't028_013' => const Rect.fromLTWH(10, 25, 120, 75),
  't028_04' => const Rect.fromLTWH(21, 9, 98, 104),
  't028_06' => const Rect.fromLTWH(9, 8, 124, 82),
  't030_01' => const Rect.fromLTWH(17, 9, 106, 104),
  't029_017' => const Rect.fromLTWH(12, 22, 122, 94),
  't030_019' => const Rect.fromLTWH(7, 19, 126, 91),
  't030_024' => const Rect.fromLTWH(27, 15, 86, 98),
  't001_05' => const Rect.fromLTWH(38, 2, 90, 117),
  't032_017' => const Rect.fromLTWH(26, 11, 88, 101),
  _ => const Rect.fromLTWH(0, 0, 140, 120),
};

class VectorWordArt extends StatelessWidget {
  final Word word;
  final bool animate, inScene;
  const VectorWordArt({
    super.key,
    required this.word,
    this.animate = false,
    this.inScene = false,
  });
  @override
  Widget build(BuildContext context) {
    if (!hasVectorArt(word)) {
      return const Center(child: Icon(Icons.text_fields_rounded, size: 32));
    }
    final reduced = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      key: ValueKey(word.id),
      tween: Tween(begin: animate && !reduced ? 0 : 1, end: 1),
      duration: animate && !reduced
          ? const Duration(milliseconds: 650)
          : Duration.zero,
      builder: (context, v, _) => RepaintBoundary(
        child: Transform.scale(
          scale: animate ? 1 + .045 * math.sin(v * math.pi) : 1,
          child: CustomPaint(
            painter: _WordPainter(word, animate ? v : 0, inScene: inScene),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

class _WordPainter extends CustomPainter {
  final Word word;
  final double motion;
  final bool inScene;
  const _WordPainter(this.word, this.motion, {this.inScene = false});
  @override
  void paint(Canvas c, Size s) => paintVectorWord(
    c,
    word,
    Offset.zero & s,
    motion: motion,
    inScene: inScene,
  );
  @override
  bool shouldRepaint(covariant _WordPainter old) =>
      old.word.id != word.id || old.motion != motion || old.inScene != inScene;
}

/// New authored scene coordinates; independent of PDF hotspot coordinates.
class VectorNode {
  final String id;
  final Rect rect;
  final Rect? artRect;
  final bool backgroundArt;
  const VectorNode(
    this.id,
    this.rect, {
    this.artRect,
    this.backgroundArt = false,
  });
  Rect get displayRect => artRect ?? rect;
}

const classroomNodes = <VectorNode>[
  VectorNode('t001_01', Rect.fromLTWH(30, 22, 235, 145)),
  VectorNode('t001_02', Rect.fromLTWH(307, 22, 170, 145)),
  VectorNode('t001_110', Rect.fromLTWH(635, 10, 105, 105)),
  VectorNode('t001_18', Rect.fromLTWH(646, 122, 130, 170)),
  VectorNode('t001_05', Rect.fromLTWH(25, 175, 145, 160)),
  VectorNode('t001_04', Rect.fromLTWH(200, 177, 130, 125)),
  VectorNode('t001_19', Rect.fromLTWH(490, 96, 116, 117)),
  VectorNode('t001_115', Rect.fromLTWH(484, 218, 139, 112)),
  VectorNode('t001_03', Rect.fromLTWH(337, 180, 137, 157)),
  VectorNode('t001_06', Rect.fromLTWH(83, 340, 183, 150)),
  VectorNode('t001_07', Rect.fromLTWH(570, 335, 142, 145)),
];
List<VectorNode> sceneNodes(String topicId) => switch (topicId) {
  't001' => classroomNodes,
  't028' => kitchenNodes,
  't030' => livingNodes,
  't031' => bathroomNodes,
  't032' => bedroomNodes,
  't029' => diningNodes,
  't033' => childrenNodes,
  't026' => houseNodes,
  't027' => gardenNodes,
  't045' => utensilNodes,
  't041' => marketNodes,
  _ => const [],
};
bool vectorSceneContains(Word w) =>
    sceneNodes(w.topicId).any((n) => n.id == w.id);
String? classroomHit(double x, double y) => vectorSceneHit('t001', x, y);
String? vectorSceneHit(String topicId, double x, double y) {
  if (!x.isFinite || !y.isFinite || x < 0 || x > 1 || y < 0 || y > 1) {
    return null;
  }
  final point = Offset(x * 800, y * 500);
  for (final n in sceneNodes(topicId).reversed) {
    if (n.rect.contains(point)) return n.id;
  }
  return null;
}

/// Artwork is composed back-to-front, independently from the nonoverlapping
/// accessible hit targets. Props can sit on furniture instead of floating in tiles.
class VectorRoom extends StatelessWidget {
  final Topic topic;
  final String? selectedId;
  final ValueChanged<Word>? onSelect;
  final bool revealLabels;
  const VectorRoom({
    super.key,
    required this.topic,
    this.selectedId,
    this.onSelect,
    this.revealLabels = true,
  });
  @override
  Widget build(BuildContext context) {
    final words = {for (final w in topic.words) w.id: w},
        nodes = sceneNodes(topic.id);
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: AspectRatio(
        aspectRatio: 1.6,
        child: LayoutBuilder(
          builder: (context, c) {
            final sx = c.maxWidth / 800, sy = c.maxHeight / 500;
            return Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(
                  painter: switch (topic.id) {
                    't001' => const _ClassroomBackground(),
                    't031' => const _BedBathBackground(true),
                    't032' => const _BedBathBackground(false),
                    't029' => const _FamilyBackground(false),
                    't033' => const _FamilyBackground(true),
                    't026' => const _HouseFacadeBackground(),
                    't027' => const _OutdoorBackground(),
                    't045' => const _UtensilBackground(),
                    't041' => const _MarketBackground(),
                    _ => _HousingBackground(topic.id == 't028'),
                  },
                ),
                for (final n in nodes)
                  if (words[n.id] != null && !n.backgroundArt)
                    Positioned(
                      left: n.displayRect.left * sx,
                      top: n.displayRect.top * sy,
                      width: n.displayRect.width * sx,
                      height: n.displayRect.height * sy,
                      child: IgnorePointer(
                        child: ExcludeSemantics(
                          child: VectorWordArt(
                            key: ValueKey((n.id, selectedId == n.id)),
                            word: words[n.id]!,
                            animate: selectedId == n.id,
                            inScene: true,
                          ),
                        ),
                      ),
                    ),
                if (onSelect != null || selectedId != null)
                  for (final n in nodes)
                    if (words[n.id] != null)
                      Positioned(
                        left: n.rect.left * sx,
                        top: n.rect.top * sy,
                        width: n.rect.width * sx,
                        height: n.rect.height * sy,
                        child: Semantics(
                          button: onSelect != null,
                          enabled: onSelect != null,
                          selected: selectedId == n.id,
                          label: revealLabels
                              ? words[n.id]!.display
                              : 'Scene object ${nodes.indexOf(n) + 1}',
                          child: GestureDetector(
                            key: ValueKey('scene:${n.id}'),
                            behavior: HitTestBehavior.opaque,
                            onTap: onSelect == null
                                ? null
                                : () {
                                    UiFeedback.tap(context);
                                    onSelect!(words[n.id]!);
                                  },
                            child: AnimatedContainer(
                              duration: MediaQuery.disableAnimationsOf(context)
                                  ? Duration.zero
                                  : const Duration(milliseconds: 160),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: selectedId == n.id
                                    ? Border.all(
                                        color: const Color(0xffe6be65),
                                        width: 2,
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        ),
                      ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class VectorClassroom extends VectorRoom {
  const VectorClassroom({
    super.key,
    required super.topic,
    super.selectedId,
    super.onSelect,
    super.revealLabels,
  });
}

class _ClassroomBackground extends CustomPainter {
  const _ClassroomBackground();
  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.scale(size.width / 800, size.height / 500);
    final d = _D(c);
    d.box(0, 0, 800, 500, const Color(0xfff6e9d5), 0);
    d.poly([0, 306, 800, 306, 800, 500, 0, 500], const Color(0xffd4b58f));
    for (var i = 0; i < 5; i++) {
      d.line(0, 323 + i * 39, 800, 323 + i * 39, const Color(0xffc4a583), 1);
    }
    for (var i = 0; i < 10; i++) {
      d.line(
        400 + (i - 5) * 45,
        306,
        (i - 2) * 115,
        500,
        const Color(0xffc4a583),
        1,
      );
    }
    d.box(0, 300, 800, 11, const Color(0xffa98869), 0);
    d.box(496, 19, 116, 72, const Color(0xffa5d4e5), 3, Colors.white);
    d.line(554, 20, 554, 90, Colors.white, 4);
    d.line(497, 55, 611, 55, Colors.white, 4);
    d.dot(590, 37, 12, const Color(0xfff5d47b));
    d.poly([480, 90, 612, 90, 710, 306, 438, 306], const Color(0x22fff7cb));
    d.box(478, 204, 134, 9, wood, 3);
    d.line(483, 213, 483, 224, wood, 3);
    d.line(605, 213, 605, 224, wood, 3);
    d.box(475, 330, 158, 13, wood, 3);
    d.line(486, 343, 486, 396, wood, 6);
    d.line(621, 343, 621, 396, wood, 6);
    d.box(200, 300, 128, 12, wood, 3);
    d.line(212, 312, 212, 353, wood, 5);
    d.line(315, 312, 315, 353, wood, 5);
    c.restore();
  }

  @override
  bool shouldRepaint(covariant _ClassroomBackground old) => false;
}

class VectorTopicPreview extends StatelessWidget {
  final Topic topic;
  const VectorTopicPreview({super.key, required this.topic});
  @override
  Widget build(BuildContext context) {
    if (topic.words.any(vectorSceneContains)) {
      return Center(child: VectorRoom(topic: topic, revealLabels: false));
    }
    final words = vectorWords(topic).take(6).toList();
    if (words.isEmpty) {
      return const Center(child: Icon(Icons.draw_outlined, size: 34));
    }
    return Center(
      child: AspectRatio(
        aspectRatio: 1.5,
        child: LayoutBuilder(
          builder: (context, c) {
            final cols = words.length <= 2 ? words.length : 3,
                rows = (words.length / cols).ceil();
            return Wrap(
              children: [
                for (final w in words)
                  SizedBox(
                    width: c.maxWidth / cols,
                    height: c.maxHeight / rows,
                    child: VectorWordArt(word: w),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
