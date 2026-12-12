import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../v3/transition/reviewed_bindings.dart';
import 'picture_crop.dart';

import '../core/models.dart';
import '../worlds/kitchen_screen.dart';
import '../worlds/mesh_object.dart';
import 'title_cover.dart';
import 'motion.dart';
export 'title_cover.dart';

/// Original category illustrations, NOT vocabulary cues or replacements for
/// missing word artwork. Fixed 240x136 canvas preserves proportions.
const categoryCoverIds = <String>{
  'everyday',
  'people',
  'housing',
  'food',
  'clothing',
  'health',
  'community',
  'transport',
  'study',
  'nature',
  'work',
  'recreation',
};

class CategoryCover extends StatelessWidget {
  final String category;
  const CategoryCover({super.key, required this.category});
  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      key: ValueKey('category-cover:$category'),
      painter: _CoverPainter(category),
      child: const SizedBox.expand(),
    ),
  );
}

/// Use real native vocabulary artwork when available; otherwise a clearly
/// contextual category image. This widget is for navigation and study only.
class TopicCover extends StatelessWidget {
  final Topic topic;
  const TopicCover({super.key, required this.topic});
  @override
  Widget build(BuildContext context) {
    if (context.watch<Reviewed2DTransition?>() != null) {
      return ScenePreview(topic:topic);
    }
    if (supportsMeshWorld(topic)) {
      return MeshWorldPreview(mesh: meshForTopic(topic.id)!);
    }
    if (topic.words.any(hasMeshObject)) {
      return ColoredBox(
        color: const Color(0xffedf4f8),
        child: Row(
          children: [
            for (final w in topic.words.where(hasMeshObject).take(3))
              Expanded(child: MeshObjectPreview(word: w)),
          ],
        ),
      );
    }
    final motifs = topicMotifs(topic.title);
    if (motifs != null) {
      return ArtReveal(
        key: ValueKey(topic.id),
        child: TitleCover(
          key: ValueKey('topic-cover:${topic.id}'),
          motifs: motifs,
          title: topic.title,
        ),
      );
    }
    return CategoryCover(category: topic.unitId);
  }
}

class _CoverPainter extends CustomPainter {
  final String category;
  const _CoverPainter(this.category);
  static const navy = Color(0xff244961),
      blue = Color(0xff398ab8),
      sky = Color(0xffa6d5e9),
      paper = Color(0xfffff9e9),
      wood = Color(0xffb18a65),
      amber = Color(0xffe9b659),
      coral = Color(0xffd97161),
      leaf = Color(0xff669878),
      steel = Color(0xff839eaf),
      dark = Color(0xff243b51);
  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xfff0f8fc), Color(0xffd3e9f4)],
        ).createShader(rect),
    );
    final scale = math.min(size.width / 240, size.height / 136);
    canvas.translate(
      size.width / 2 - 120 * scale,
      size.height / 2 - 68 * scale,
    );
    canvas.scale(scale);
    final d = _CoverDraw(canvas);
    d.oval(23, 109, 194, 15, const Color(0x20436176));
    switch (category) {
      case 'people':
        d.person(81, 58, .96, const Color(0xffc28b6d), blue);
        d.person(158, 60, .94, const Color(0xff885e47), coral);
        break;
      case 'housing':
        d.polygon([30, 59, 117, 14, 209, 59, 195, 65, 117, 28, 43, 65], wood);
        d.rect(49, 58, 143, 56, paper, 3);
        d.polygon([38, 62, 118, 20, 204, 62], const Color(0xff688aa3));
        d.rect(105, 72, 32, 42, blue, 2);
        d.rect(60, 72, 32, 26, sky, 2);
        d.line(76, 72, 76, 98, navy, 2);
        d.line(60, 85, 92, 85, navy, 2);
        d.rect(151, 72, 28, 26, sky, 2);
        d.line(165, 72, 165, 98, navy, 2);
        d.circle(130, 96, 2, amber);
        d.polygon([
          105,
          114,
          136,
          114,
          157,
          131,
          86,
          131,
        ], const Color(0xffc4b49f));
        d.rect(175, 24, 13, 27, wood, 2);
        d.circle(39, 104, 14, leaf);
        d.circle(202, 106, 13, leaf);
        break;
      case 'food':
        d.oval(36, 75, 169, 42, paper);
        d.apple(73, 79, .87, coral);
        d.apple(133, 69, 1.02, const Color(0xffe7af55));
        d.path(
          Path()
            ..moveTo(145, 40)
            ..quadraticBezierTo(172, 78, 207, 43)
            ..quadraticBezierTo(203, 87, 169, 94)
            ..quadraticBezierTo(145, 87, 139, 44)
            ..close(),
          amber,
        );
        d.line(140, 44, 137, 36, wood, 4);
        d.line(206, 43, 209, 37, wood, 4);
        d.path(
          Path()
            ..moveTo(107, 81)
            ..quadraticBezierTo(125, 88, 109, 118)
            ..quadraticBezierTo(88, 102, 91, 86)
            ..close(),
          const Color(0xffdc914f),
        );
        d.line(99, 85, 90, 67, leaf, 5);
        d.line(100, 85, 110, 66, leaf, 5);
        break;
      case 'clothing':
        d.path(
          Path()
            ..moveTo(53, 33)
            ..lineTo(81, 22)
            ..quadraticBezierTo(99, 44, 118, 22)
            ..lineTo(146, 33)
            ..lineTo(163, 60)
            ..lineTo(141, 73)
            ..lineTo(133, 58)
            ..lineTo(133, 111)
            ..lineTo(66, 111)
            ..lineTo(66, 58)
            ..lineTo(55, 73)
            ..lineTo(35, 59)
            ..close(),
          blue,
        );
        d.path(
          Path()
            ..moveTo(145, 60)
            ..lineTo(199, 60)
            ..lineTo(208, 117)
            ..lineTo(182, 117)
            ..lineTo(174, 84)
            ..lineTo(167, 117)
            ..lineTo(140, 117)
            ..close(),
          navy,
        );
        d.line(151, 69, 194, 69, sky, 2);
        d.line(174, 70, 174, 85, sky, 2);
        d.rect(111, 49, 12, 13, sky, 2);
        break;
      case 'health':
        d.rect(53, 38, 113, 75, paper, 12);
        d.rect(91, 23, 39, 18, steel, 5);
        d.rect(95, 53, 30, 45, coral, 3);
        d.rect(87, 61, 46, 28, coral, 3);
        d.path(
          Path()
            ..moveTo(181, 31)
            ..cubicTo(157, 48, 163, 81, 182, 81)
            ..cubicTo(205, 81, 212, 47, 195, 31),
          null,
          navy,
          5,
        );
        d.path(
          Path()
            ..moveTo(183, 80)
            ..quadraticBezierTo(182, 108, 202, 108)
            ..quadraticBezierTo(224, 108, 217, 92),
          null,
          navy,
          5,
        );
        d.circle(181, 31, 5, steel);
        d.circle(195, 31, 5, steel);
        d.circle(217, 91, 9, steel);
        break;
      case 'community':
        d.rect(28, 66, 57, 49, paper, 2);
        d.polygon([20, 66, 57, 43, 92, 66], coral);
        d.rect(94, 35, 58, 80, steel, 3);
        d.rect(162, 53, 52, 62, paper, 3);
        d.rect(158, 49, 60, 8, blue, 2);
        for (var i = 0; i < 3; i++) {
          d.rect(104, 44 + i * 21, 13, 13, sky, 1);
          d.rect(125, 44 + i * 21, 13, 13, sky, 1);
        }
        d.rect(44, 86, 25, 29, blue, 2);
        d.rect(176, 74, 26, 22, sky, 2);
        d.line(189, 74, 189, 96, navy, 2);
        d.rect(12, 115, 216, 12, steel, 3);
        for (var i = 0; i < 5; i++) {
          d.line(22 + i * 45, 121, 43 + i * 45, 121, paper, 2);
        }
        break;
      case 'transport':
        d.path(
          Path()
            ..moveTo(25, 81)
            ..lineTo(48, 76)
            ..lineTo(76, 43)
            ..quadraticBezierTo(82, 37, 95, 37)
            ..lineTo(154, 37)
            ..quadraticBezierTo(168, 37, 175, 49)
            ..lineTo(196, 76)
            ..lineTo(214, 81)
            ..quadraticBezierTo(222, 87, 220, 106)
            ..lineTo(22, 106)
            ..close(),
          blue,
        );
        d.polygon([67, 73, 89, 45, 119, 45, 119, 73], sky);
        d.polygon([126, 45, 154, 45, 179, 73, 126, 73], sky);
        d.line(126, 78, 126, 102, navy, 2);
        d.line(136, 82, 150, 82, navy, 3);
        d.rect(27, 87, 17, 8, paper, 3);
        d.rect(202, 87, 14, 8, amber, 3);
        for (final x in [62.0, 180.0]) {
          d.circle(x, 105, 19, dark);
          d.circle(x, 105, 9, steel);
          d.circle(x, 105, 3, paper);
        }
        break;
      case 'study':
        d.rect(39, 76, 151, 37, navy, 4);
        d.rect(44, 80, 141, 28, paper, 2);
        d.rect(48, 57, 133, 24, coral, 3);
        d.rect(52, 62, 124, 13, paper, 2);
        d.circle(100, 43, 32, blue);
        d.path(
          Path()
            ..moveTo(74, 32)
            ..lineTo(87, 19)
            ..lineTo(102, 23)
            ..lineTo(108, 35)
            ..lineTo(96, 45)
            ..lineTo(92, 63)
            ..lineTo(80, 52)
            ..close(),
          leaf,
        );
        d.polygon([112, 39, 126, 29, 132, 44, 120, 53, 119, 69, 107, 58], leaf);
        d.oval(85, 12, 30, 62, Colors.transparent, outline: navy);
        d.line(68, 43, 132, 43, paper, 1);
        d.line(100, 75, 100, 85, navy, 4);
        d.line(178, 18, 151, 91, wood, 7);
        d.circle(179, 17, 11, steel);
        break;
      case 'nature':
        d.rect(63, 66, 12, 49, wood, 2);
        d.circle(69, 49, 36, leaf);
        d.circle(44, 63, 22, const Color(0xff8fb391));
        d.circle(94, 62, 24, const Color(0xff578c70));
        d.oval(129, 68, 65, 33, wood);
        d.circle(187, 66, 18, wood);
        d.oval(174, 43, 10, 27, wood);
        d.oval(190, 42, 9, 25, wood);
        d.circle(193, 64, 2, dark);
        d.circle(202, 72, 3, dark);
        d.oval(118, 76, 18, 16, paper);
        d.line(146, 94, 141, 112, wood, 8);
        d.line(178, 95, 182, 112, wood, 8);
        d.line(108, 115, 110, 90, leaf, 3);
        d.circle(110, 86, 8, coral);
        d.circle(110, 86, 3, amber);
        break;
      case 'work':
        d.rect(35, 63, 170, 51, wood, 7);
        d.rect(35, 63, 170, 18, const Color(0xffc69a70), 4);
        d.rect(97, 43, 44, 20, steel, 5);
        d.rect(108, 29, 22, 17, navy, 4);
        d.rect(105, 82, 30, 14, navy, 3);
        d.line(64, 71, 51, 29, wood, 10);
        d.rect(30, 19, 56, 16, steel, 3);
        d.line(159, 72, 187, 32, navy, 9);
        d.path(
          Path()
            ..moveTo(180, 40)
            ..lineTo(176, 22)
            ..lineTo(189, 14)
            ..lineTo(190, 28)
            ..lineTo(203, 29)
            ..lineTo(209, 18)
            ..quadraticBezierTo(217, 42, 195, 46)
            ..close(),
          steel,
        );
        break;
      case 'recreation':
        d.circle(73, 73, 38, paper);
        d.polygon([73, 52, 91, 65, 84, 86, 62, 86, 55, 65], navy);
        for (var i = 0; i < 5; i++) {
          final a = -math.pi / 2 + i * 2 * math.pi / 5;
          d.line(
            73 + 20 * math.cos(a),
            73 + 20 * math.sin(a),
            73 + 37 * math.cos(a),
            73 + 37 * math.sin(a),
            navy,
            2,
          );
        }
        d.rect(135, 42, 65, 62, blue, 6);
        d.rect(144, 30, 28, 18, steel, 3);
        d.circle(169, 73, 22, navy);
        d.circle(169, 73, 14, sky);
        d.circle(165, 68, 5, paper);
        d.rect(182, 50, 10, 5, paper, 2);
        break;
      case 'listen':
        d.path(
          Path()
            ..moveTo(74, 78)
            ..lineTo(74, 59)
            ..cubicTo(74, 1, 166, 1, 166, 59)
            ..lineTo(166, 78),
          null,
          navy,
          13,
        );
        d.rect(61, 56, 31, 52, blue, 12);
        d.rect(148, 56, 31, 52, blue, 12);
        d.rect(69, 60, 14, 44, sky, 6);
        d.rect(157, 60, 14, 44, sky, 6);
        for (var i = 0; i < 5; i++) {
          d.line(
            106 + i * 7,
            72 - 12 * math.sin(i * 1.5).abs(),
            106 + i * 7,
            72 + 12 * math.sin(i * 1.5).abs(),
            navy,
            3,
          );
        }
        break;
      case 'review':
      case 'daily':
        d.rect(48, 30, 119, 80, blue, 8);
        d.rect(59, 20, 124, 88, paper, 8);
        d.rect(74, 34, 39, 43, sky, 4);
        d.apple(94, 53, .43, coral);
        for (var i = 0; i < 3; i++) {
          d.line(124, 42 + i * 14, 167, 42 + i * 14, steel, 3);
        }
        d.circle(183, 97, 25, category == 'daily' ? amber : blue);
        if (category == 'daily') {
          d.polygon([
            184,
            76,
            171,
            98,
            182,
            98,
            178,
            117,
            198,
            91,
            186,
            91,
          ], paper);
        } else {
          d.path(
            Path()
              ..moveTo(171, 96)
              ..lineTo(181, 107)
              ..lineTo(197, 87),
            null,
            paper,
            5,
          );
        }
        break;
      case 'spelling':
        for (var i = 0; i < 3; i++) {
          d.rect(
            34 + i * 62,
            41 + (i == 1 ? 9 : 0),
            52,
            53,
            [blue, amber, coral][i],
            8,
          );
        }
        for (var i = 0; i < 3; i++) {
          final tp = TextPainter(
            text: TextSpan(
              text: ['A', 'B', 'C'][i],
              style: const TextStyle(
                fontSize: 30,
                color: navy,
                fontWeight: FontWeight.w700,
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          tp.paint(canvas, Offset(49 + i * 62, 49 + (i == 1 ? 9 : 0)));
          tp.dispose();
        }
        break;
      default:
        // Everyday language and unknown test fixtures: a book and writing tool.
        d.path(
          Path()
            ..moveTo(34, 38)
            ..quadraticBezierTo(76, 25, 119, 48)
            ..quadraticBezierTo(163, 25, 206, 38)
            ..lineTo(206, 108)
            ..quadraticBezierTo(163, 94, 119, 115)
            ..quadraticBezierTo(76, 94, 34, 108)
            ..close(),
          navy,
        );
        d.path(
          Path()
            ..moveTo(41, 31)
            ..quadraticBezierTo(80, 23, 119, 44)
            ..quadraticBezierTo(158, 23, 199, 31)
            ..lineTo(199, 99)
            ..quadraticBezierTo(158, 90, 119, 107)
            ..quadraticBezierTo(80, 90, 41, 99)
            ..close(),
          paper,
        );
        d.line(119, 44, 119, 105, steel, 2);
        d.rect(53, 46, 52, 30, sky, 3);
        d.polygon([54, 74, 70, 56, 85, 68, 94, 60, 104, 74], leaf);
        d.circle(93, 53, 5, amber);
        for (var i = 0; i < 4; i++) {
          d.line(133, 49 + i * 11, 186 - i * 4, 45 + i * 11, steel, 2);
        }
        d.line(48, 116, 179, 116, amber, 8);
        d.polygon([179, 112, 194, 116, 179, 120], wood);
        d.line(194, 116, 198, 116, dark, 3);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CoverPainter old) => old.category != category;
}

class _CoverDraw {
  final Canvas c;
  const _CoverDraw(this.c);
  Paint fill(Color color, Rect r) => Paint()
    ..color = color
    ..shader = (color.a == 1 && r.width > 8 && r.height > 8
        ? LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(color, Colors.white, .16)!,
              color,
              Color.lerp(color, _CoverPainter.navy, .12)!,
            ],
          ).createShader(r)
        : null);
  Paint edge(Color color, [double width = 1.3]) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  void rect(num x, num y, num w, num h, Color col, [double rad = 4]) {
    final r = Rect.fromLTWH(
      x.toDouble(),
      y.toDouble(),
      w.toDouble(),
      h.toDouble(),
    );
    final rr = RRect.fromRectAndRadius(r, Radius.circular(rad));
    c.drawRRect(rr, fill(col, r));
    c.drawRRect(rr, edge(_CoverPainter.navy));
  }

  void oval(num x, num y, num w, num h, Color col, {Color? outline}) {
    final r = Rect.fromLTWH(
      x.toDouble(),
      y.toDouble(),
      w.toDouble(),
      h.toDouble(),
    );
    c.drawOval(r, fill(col, r));
    if (outline != null) c.drawOval(r, edge(outline));
  }

  void circle(num x, num y, num radius, Color col) => oval(
    x - radius,
    y - radius,
    2 * radius,
    2 * radius,
    col,
    outline: _CoverPainter.navy,
  );
  void line(num x, num y, num a, num b, Color col, [double width = 2]) =>
      c.drawLine(
        Offset(x.toDouble(), y.toDouble()),
        Offset(a.toDouble(), b.toDouble()),
        edge(col, width),
      );
  void path(
    Path p,
    Color? col, [
    Color outline = _CoverPainter.navy,
    double width = 1.3,
  ]) {
    if (col != null) c.drawPath(p, fill(col, p.getBounds()));
    c.drawPath(p, edge(outline, width));
  }

  void polygon(List<num> v, Color col) {
    final p = Path()..moveTo(v[0].toDouble(), v[1].toDouble());
    for (var i = 2; i < v.length; i += 2) {
      p.lineTo(v[i].toDouble(), v[i + 1].toDouble());
    }
    path(p..close(), col);
  }

  void apple(double x, double y, double scale, Color col) {
    c.save();
    c.translate(x, y);
    c.scale(scale);
    path(
      Path()
        ..moveTo(0, -19)
        ..cubicTo(-41, -40, -42, 8, -22, 29)
        ..quadraticBezierTo(-9, 39, 0, 29)
        ..quadraticBezierTo(14, 39, 25, 27)
        ..cubicTo(48, 0, 37, -39, 0, -19)
        ..close(),
      col,
    );
    line(0, -19, 3, -33, _CoverPainter.wood, 4);
    path(
      Path()
        ..moveTo(3, -30)
        ..quadraticBezierTo(19, -44, 29, -30)
        ..quadraticBezierTo(17, -20, 3, -30)
        ..close(),
      _CoverPainter.leaf,
    );
    c.restore();
  }

  void person(double x, double y, double scale, Color skin, Color shirt) {
    c.save();
    c.translate(x, y);
    c.scale(scale);
    rect(-23, 35, 19, 27, _CoverPainter.navy, 4);
    rect(4, 35, 19, 27, _CoverPainter.navy, 4);
    path(
      Path()
        ..moveTo(-19, -3)
        ..quadraticBezierTo(0, -13, 19, -3)
        ..quadraticBezierTo(30, 8, 26, 36)
        ..lineTo(-26, 36)
        ..quadraticBezierTo(-30, 8, -19, -3)
        ..close(),
      shirt,
    );
    line(-23, 7, -36, 28, skin, 9);
    line(23, 7, 35, 28, skin, 9);
    rect(-7, -12, 14, 14, skin, 4);
    oval(-18, -44, 36, 40, skin, outline: _CoverPainter.navy);
    path(
      Path()
        ..moveTo(-18, -29)
        ..quadraticBezierTo(-25, -52, 0, -51)
        ..quadraticBezierTo(23, -50, 18, -25)
        ..lineTo(12, -38)
        ..quadraticBezierTo(-3, -27, -14, -39)
        ..close(),
      _CoverPainter.dark,
    );
    oval(-8, -29, 3, 3, _CoverPainter.dark);
    oval(6, -29, 3, 3, _CoverPainter.dark);
    line(-4, -17, 5, -17, _CoverPainter.dark, 1);
    c.restore();
  }
}
