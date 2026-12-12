part of 'vector_art.dart';

/// Original produce artwork, keyed by stable local vocabulary IDs.
const vegetableArt = <String, String>{
  't038_01': 'lettuce',
  't038_02': 'cabbage',
  't038_03': 'carrots',
  't038_04': 'zucchini',
  't038_05': 'radishes',
  't038_06': 'beets',
  't038_07': 'sweetPeppers',
  't038_08': 'chilies',
  't038_09': 'celery',
  't038_010': 'parsley',
  't038_011': 'spinach',
  't038_012': 'cucumbers',
  't038_013': 'squash',
  't038_014': 'turnips',
  't038_015': 'broccoli',
  't038_016': 'cauliflower',
  't038_017': 'scallions',
  't038_018': 'eggplants',
  't038_019': 'peas',
  't038_020': 'artichokes',
  't038_021': 'potatoes',
  't038_022': 'yams',
  't038_023': 'tomatoes',
  't038_024': 'asparagus',
  't038_025': 'beans',
  't038_026': 'mushrooms',
  't038_027': 'corn',
  't038_028': 'onions',
  't038_029': 'garlic',
};

/// t044_045 ("minutes") and t044_0D ("Pour the eggs into") are incomplete.
const cookingArt = <String, String>{
  't044_0A': 'breakEggs',
  't044_0B': 'beatEggs',
  't044_0C': 'greasePan',
  't044_0E': 'stirEggs',
  't044_0F': 'cookEggs',
  't044_0G': 'chopOnions',
  't044_0H': 'sauteOnions',
  't044_0I': 'steamBroccoli',
  't044_0J': 'grateCheese',
  't044_0K': 'mixIngredients',
};
bool hasProduceArt(Word w) =>
    vegetableArt.containsKey(w.id) || cookingArt.containsKey(w.id);
// These new drawings remain study-only until their visual semantics are reviewed.
const _vegDark = Color(0xff39734c),
    _vegLight = Color(0xff9ebd66),
    _vegPale = Color(0xffdce8b7),
    _eggplant = Color(0xff69517d),
    _carrot = Color(0xffed9350),
    _beet = Color(0xff963e61);

extension _ProduceDraw on _D {
  void vegLeaf(double x, double y, double angle, Color col, {double size = 1}) {
    c.save();
    c.translate(x, y);
    c.rotate(angle);
    c.scale(size);
    path(
      Path()
        ..moveTo(0, 0)
        ..cubicTo(-23, -16, -22, -43, 0, -54)
        ..cubicTo(22, -43, 23, -16, 0, 0)
        ..close(),
      col,
      ink,
    );
    line(0, -3, 0, -46, _vegPale, 1.4);
    for (var i = 0; i < 3; i++) {
      final yy = -15.0 - i * 10;
      line(0, yy, -11, yy - 9, _vegPale, 1);
      line(0, yy, 11, yy - 9, _vegPale, 1);
    }
    c.restore();
  }

  void roots(
    double x,
    double y,
    Color col, {
    bool tapered = false,
    bool whiteTop = false,
    double angle = 0,
  }) {
    c.save();
    c.translate(x, y);
    c.rotate(angle);
    for (var i = 0; i < 3; i++) {
      vegLeaf(0, -24, -.65 + i * .65, i == 1 ? green : _vegDark, size: .55);
    }
    if (tapered) {
      path(
        Path()
          ..moveTo(-15, -22)
          ..quadraticBezierTo(-21, 8, 0, 46)
          ..quadraticBezierTo(18, 8, 15, -22)
          ..close(),
        col,
        ink,
      );
      for (var i = 0; i < 4; i++) {
        line(-10 + i, -12 + i * 10, 5, -9 + i * 10, wood, 1.3);
      }
    } else {
      oval(-22, -28, 44, 54, col, ink);
      line(0, 26, 2, 35, col, 2);
      if (whiteTop) oval(-17, -26, 34, 20, _porcelain);
      shine(-15, -17, 8, 12);
    }
    c.restore();
  }

  void head(String kind, double p) {
    final pale = kind == 'cauliflower', lettuce = kind == 'lettuce';
    if (pale) {
      for (var i = 0; i < 5; i++) {
        vegLeaf(70, 106, -1.05 + i * .52, _vegDark, size: .9);
      }
      for (var i = 0; i < 13; i++) {
        final a = i * 2.4, r = 8 + 4 * (i % 5);
        dot(70 + r * math.cos(a), 57 + r * math.sin(a), 17, _porcelain, _steel);
      }
      return;
    }
    oval(24, 25, 92, 80, lettuce ? _vegLight : _vegPale, ink);
    for (var i = 0; i < 7; i++) {
      final a = -1.25 + i * .42;
      vegLeaf(
        70,
        102,
        a,
        i.isEven ? green : _vegLight,
        size: lettuce ? 1.38 : 1.05,
      );
    }
    if (!lettuce) {
      arc(const Rect.fromLTWH(38, 29, 67, 65), -.9, 4.5, _vegDark, 2);
      arc(const Rect.fromLTWH(49, 41, 45, 54), -1, 4.7, _vegDark, 1.8);
    }
    if (p > .1) vegLeaf(116, 101, -.55 - p * .45, _vegLight, size: .85);
  }

  void longVeg(
    double x,
    double y,
    double angle,
    Color col, {
    bool cucumber = false,
  }) {
    c.save();
    c.translate(x, y);
    c.rotate(angle);
    box(-13, -44, 26, 88, col, 13, ink);
    box(-7, -49, 14, 8, leafGreen, 3, ink);
    if (cucumber) {
      for (var i = 0; i < 12; i++) {
        dot(-8 + i % 3 * 8, -34 + i ~/ 3 * 19, 1.2, _vegPale);
      }
    } else {
      line(-6, -32, -6, 34, _vegLight, 2);
    }
    shine(-7, -33, 5, 24);
    c.restore();
  }

  void bulbVeg(double x, double y, {bool garlic = false, double angle = 0}) {
    c.save();
    c.translate(x, y);
    c.rotate(angle);
    final col = garlic ? _porcelain : _cream;
    path(
      Path()
        ..moveTo(0, -36)
        ..quadraticBezierTo(6, -27, 22, -14)
        ..quadraticBezierTo(43, 18, 17, 31)
        ..quadraticBezierTo(0, 39, -17, 31)
        ..quadraticBezierTo(-43, 18, -22, -14)
        ..quadraticBezierTo(-6, -27, 0, -36)
        ..close(),
      col,
      ink,
    );
    line(0, -36, 0, -46, wood, 3);
    for (var i = 0; i < 5; i++) {
      final dx = -18.0 + i * 9;
      c.drawPath(
        Path()
          ..moveTo(0, -28)
          ..quadraticBezierTo(dx * 1.6, 1, dx * .45, 30),
        stroke(garlic ? _steel : wood, 1.3),
      );
    }
    for (var i = 0; i < 4; i++) {
      line(-7 + i * 4, 33, -9 + i * 6, 38, wood, 1);
    }
    c.restore();
  }

  void broccoliHead(double x, double y, double scale) {
    c.save();
    c.translate(x, y);
    c.scale(scale);
    poly([-11, 42, -8, 6, 7, 6, 16, 42], _vegLight, ink);
    for (var i = 0; i < 7; i++) {
      final a = math.pi + i * math.pi / 6;
      dot(
        23 * math.cos(a),
        -4 + 18 * math.sin(a),
        13,
        i.isEven ? _vegDark : green,
        ink,
      );
    }
    dot(0, -11, 17, green, ink);
    for (var i = 0; i < 11; i++) {
      dot(-19 + i * 17 % 38, -19 + i * 13 % 26, 2, _vegLight);
    }
    c.restore();
  }

  void vegetables(String k, double motion) {
    final p = motion.clamp(0.0, 1.0).toDouble();
    switch (k) {
      case 'lettuce':
      case 'cabbage':
      case 'cauliflower':
        head(k, p);
        break;
      case 'carrots':
        roots(43, 63, _carrot, tapered: true, angle: .24);
        roots(94, 63, _carrot, tapered: true, angle: -.28);
        break;
      case 'radishes':
        roots(40, 66, red, angle: .25);
        roots(96, 66, red, angle: -.2);
        break;
      case 'beets':
        roots(40, 65, _beet, angle: .2);
        roots(96, 65, _beet, angle: -.22);
        break;
      case 'turnips':
        roots(40, 65, _porcelain, angle: .18);
        roots(96, 65, _porcelain, angle: -.2);
        oval(21, 39, 35, 19, _plum);
        oval(78, 39, 35, 19, _plum);
        break;
      case 'zucchini':
      case 'cucumbers':
        final cucumber = k == 'cucumbers';
        longVeg(45, 62, .45, cucumber ? _vegDark : green, cucumber: cucumber);
        longVeg(89, 58, -.25, cucumber ? _vegDark : green, cucumber: cucumber);
        if (p > .1) {
          for (var i = 0; i < 3; i++) {
            oval(78 + i * 12, 91 - i * 5, 24, 18, _vegDark, ink);
            oval(81 + i * 12, 93 - i * 5, 18, 14, _vegPale);
            dot(90 + i * 12, 99 - i * 5, 2, _cream);
          }
        }
        break;
      case 'sweetPeppers':
        for (var i = 0; i < 2; i++) {
          final x = 40.0 + i * 60, col = i == 0 ? green : red;
          path(
            Path()
              ..moveTo(x, 31)
              ..cubicTo(x - 34, 19, x - 33, 63, x - 22, 91)
              ..quadraticBezierTo(x, 111, x + 22, 91)
              ..cubicTo(x + 33, 63, x + 34, 19, x, 31)
              ..close(),
            col,
            ink,
          );
          arc(Rect.fromLTWH(x - 15, 32, 27, 63), -.6, 3.5, _vegDark, 2);
          line(x, 30, x + 4, 17, leafGreen, 5);
          shine(x - 19, 39, 8, 22);
        }
        break;
      case 'chilies':
        for (var i = 0; i < 3; i++) {
          c.save();
          c.translate(37.0 + i * 32, 48.0 + i * 8);
          c.rotate(-.27 + i * .2);
          path(
            Path()
              ..moveTo(-10, -19)
              ..cubicTo(17, -28, 22, 12, -5, 40)
              ..quadraticBezierTo(-20, 51, -27, 47)
              ..quadraticBezierTo(-1, 24, -10, -19)
              ..close(),
            i == 2 ? green : red,
            ink,
          );
          line(0, -20, 4, -32, leafGreen, 4);
          shine(-5, -14, 5, 14);
          c.restore();
        }
        break;
      case 'celery':
        for (var i = 0; i < 4; i++) {
          final x = 38.0 + i * 17;
          c.save();
          c.translate(x, 104);
          c.rotate(-.18 + i * .12);
          box(-6, -80, 12, 80, _vegLight, 5, ink);
          line(0, -76, 0, -5, _vegPale, 2);
          vegLeaf(0, -70, -.35, green, size: .65);
          c.restore();
        }
        box(40, 86, 61, 6, _cream, 2);
        break;
      case 'parsley':
        for (var i = 0; i < 8; i++) {
          final a = -1.1 + i * .31,
              x = 70 + 40 * math.sin(a),
              y = 46 - 17 * math.cos(a);
          line(70, 107, x, y, leafGreen, 2);
          for (var j = 0; j < 5; j++) {
            final b = j * math.pi * 2 / 5;
            dot(x + 8 * math.cos(b), y + 8 * math.sin(b), 7, green, _vegDark);
          }
        }
        break;
      case 'spinach':
        for (var i = 0; i < 6; i++) {
          vegLeaf(
            70,
            106,
            -1.2 + i * .48,
            i.isEven ? _vegDark : green,
            size: 1.38,
          );
        }
        break;
      case 'squash':
        path(
          Path()
            ..moveTo(69, 21)
            ..cubicTo(90, 20, 83, 55, 103, 70)
            ..cubicTo(125, 103, 84, 114, 62, 106)
            ..cubicTo(16, 105, 30, 72, 50, 63)
            ..cubicTo(62, 51, 48, 23, 69, 21)
            ..close(),
          gold,
          ink,
        );
        line(69, 21, 72, 11, wood, 5);
        shine(51, 71, 12, 20);
        break;
      case 'broccoli':
        broccoliHead(48, 64, .95);
        broccoliHead(98, 71, .75);
        break;
      case 'scallions':
        for (var i = 0; i < 4; i++) {
          c.save();
          c.translate(38.0 + i * 20, 98);
          c.rotate(-.22 + i * .1);
          oval(-8, -21, 16, 29, _porcelain, ink);
          for (var j = 0; j < 2; j++) {
            line(-3 + j * 6, -15, -6 + j * 11, -77, green, 5);
            line(-4 + j * 6, 7, -6 + j * 10, 15, wood, 1);
          }
          c.restore();
        }
        break;
      case 'eggplants':
        for (var i = 0; i < 2; i++) {
          c.save();
          c.translate(43.0 + i * 54, 65);
          c.rotate(i == 0 ? .3 : -.26);
          path(
            Path()
              ..moveTo(-11, -34)
              ..cubicTo(18, -39, 27, 3, 25, 25)
              ..cubicTo(22, 50, -23, 48, -27, 21)
              ..quadraticBezierTo(-30, -6, -11, -34)
              ..close(),
            _eggplant,
            ink,
          );
          poly(
            [-17, -29, 0, -40, 17, -29, 12, -17, 0, -26, -12, -16],
            leafGreen,
            ink,
          );
          line(0, -37, 3, -45, wood, 3);
          shine(-16, -4, 8, 22);
          c.restore();
        }
        break;
      case 'peas':
        path(
          Path()
            ..moveTo(14, 44)
            ..quadraticBezierTo(65, 13, 124, 44)
            ..quadraticBezierTo(86, 98, 14, 44)
            ..close(),
          green,
          ink,
        );
        for (var i = 0; i < 5; i++) {
          dot(34 + i * 17, 45 + i % 2 * 6, 9, _vegLight, leafGreen);
        }
        if (p > .1) {
          for (var i = 0; i < 3; i++) {
            dot(42 + i * 28, 91, 8, _vegLight, leafGreen);
          }
        }
        break;
      case 'artichokes':
        for (var row = 0; row < 4; row++) {
          final n = 3 + row % 2;
          for (var i = 0; i < n; i++) {
            final x = 70.0 + (i - (n - 1) / 2) * 19, y = 25.0 + row * 18;
            path(
              Path()
                ..moveTo(x, y - 12)
                ..quadraticBezierTo(x + 20, y + 8, x, y + 22)
                ..quadraticBezierTo(x - 20, y + 8, x, y - 12)
                ..close(),
              row.isEven ? _vegLight : green,
              ink,
            );
          }
        }
        box(64, 93, 12, 17, leafGreen, 3, ink);
        break;
      case 'potatoes':
      case 'yams':
        for (var i = 0; i < 3; i++) {
          final x = 19.0 + i * 30,
              y = 31.0 + (i % 2) * 26,
              col = k == 'yams' ? _copper : wood;
          c.save();
          c.translate(x + 24, y + 22);
          c.rotate(-.45 + i * .22);
          oval(-24, -21, 48, k == 'yams' ? 64 : 48, col, ink);
          for (var j = 0; j < 4; j++) {
            dot(-15 + j * 9, -11 + j % 2 * 17, 1.8, _cream);
          }
          c.restore();
        }
        break;
      case 'tomatoes':
        for (var i = 0; i < 3; i++) {
          final x = 35.0 + i * 35, y = 56.0 + i % 2 * 22;
          oval(x - 24, y - 24, 48, 46, red, ink);
          poly(
            [
              x,
              y - 25,
              x + 5,
              y - 17,
              x + 17,
              y - 23,
              x + 10,
              y - 12,
              x,
              y - 17,
              x - 12,
              y - 12,
              x - 9,
              y - 23,
            ],
            leafGreen,
            ink,
          );
          shine(x - 14, y - 10, 8, 11);
        }
        break;
      case 'asparagus':
        for (var i = 0; i < 5; i++) {
          final x = 30.0 + i * 19;
          c.save();
          c.translate(x, 106);
          c.rotate(-.14 + i * .07);
          box(-5, -72, 10, 72, green, 4, ink);
          poly([-7, -69, 0, -91, 7, -69], _vegDark, ink);
          for (var j = 0; j < 3; j++) {
            line(-4, -70 - j * 5, 4, -74 - j * 5, _vegLight, 1);
          }
          c.restore();
        }
        break;
      case 'beans':
        for (var i = 0; i < 5; i++) {
          c.save();
          c.translate(27.0 + i * 21, 61);
          c.rotate(-.5 + i * .22);
          path(
            Path()
              ..moveTo(-5, -43)
              ..quadraticBezierTo(16, -4, 6, 44)
              ..quadraticBezierTo(-5, 51, -4, 36)
              ..quadraticBezierTo(6, -8, -12, -40)
              ..close(),
            green,
            ink,
          );
          line(-5, -31, 2, 29, _vegLight, 1.3);
          c.restore();
        }
        break;
      case 'mushrooms':
        for (var i = 0; i < 3; i++) {
          final x = 35.0 + i * 35, y = 53.0 + i % 2 * 22;
          box(x - 8, y, 16, 34, _cream, 5, ink);
          path(
            Path()
              ..moveTo(x - 28, y + 3)
              ..quadraticBezierTo(x - 26, y - 35, x, y - 35)
              ..quadraticBezierTo(x + 26, y - 35, x + 28, y + 3)
              ..quadraticBezierTo(x, y + 15, x - 28, y + 3)
              ..close(),
            wood,
            ink,
          );
          shine(x - 15, y - 22, 12, 6);
        }
        break;
      case 'corn':
        oval(42, 12, 56, 96, gold, ink);
        for (var row = 0; row < 10; row++) {
          for (var col = 0; col < 4; col++) {
            box(49 + col * 11, 22 + row * 7, 9, 6, _cream, 2, wood);
          }
        }
        poly([42, 103, 20, 44, 45, 58, 70, 112], green, ink);
        poly([70, 112, 120, 35, 99, 86, 86, 110], _vegDark, ink);
        if (p > .1) poly([47, 99, 17, 58, 29, 100, 68, 113], _vegLight, ink);
        break;
      case 'onions':
        bulbVeg(41, 66, angle: .19);
        bulbVeg(99, 67, angle: -.15);
        break;
      case 'garlic':
        bulbVeg(41, 65, garlic: true, angle: .2);
        bulbVeg(98, 68, garlic: true, angle: -.2);
        break;
    }
  }

  void egg(double x, double y, {bool cracked = false}) {
    if (!cracked) {
      oval(x - 13, y - 18, 26, 36, _porcelain, wood);
      shine(x - 8, y - 12, 7, 9);
    } else {
      poly(
        [
          x - 14,
          y - 4,
          x - 6,
          y - 9,
          x,
          y - 2,
          x + 7,
          y - 10,
          x + 14,
          y - 4,
          x + 10,
          y + 10,
          x - 10,
          y + 10,
        ],
        _porcelain,
        wood,
      );
    }
  }

  void prepBowl(double p, {bool salad = false}) {
    oval(19, 47, 102, 48, _metal, ink);
    oval(24, 49, 92, 34, salad ? _vegPale : gold, ink);
    if (salad) {
      for (var i = 0; i < 15; i++) {
        dot(34 + i * 19 % 72, 56 + i * 11 % 22, 5, [green, red, _cream][i % 3]);
      }
    } else {
      for (var i = 0; i < 3; i++) {
        arc(
          Rect.fromLTWH(
            36.0 + i * 6,
            54.0 + i * 3,
            60.0 - i * 12,
            23.0 - i * 5,
          ),
          p * math.pi * 2,
          4.5,
          _cream,
          2,
        );
      }
    }
    path(
      Path()
        ..moveTo(19, 68)
        ..quadraticBezierTo(23, 112, 70, 112)
        ..quadraticBezierTo(117, 112, 121, 68)
        ..quadraticBezierTo(70, 98, 19, 68)
        ..close(),
      blue,
      ink,
    );
  }

  void prepPan(double p, {bool onions = false, bool eggs = false}) {
    oval(12, 41, 105, 65, _darkGlass, ink);
    oval(19, 46, 91, 52, _steel, ink);
    line(109, 59, 132, 35, ink, 10);
    line(111, 59, 132, 35, wood, 5);
    if (eggs || onions) {
      for (var i = 0; i < 17; i++) {
        final x = 31 + (i * 19) % 65, y = 57 + (i * 11) % 30;
        oval(
          x,
          y,
          onions ? 9 : 13,
          onions ? 5 : 9,
          onions ? _cream : gold,
          wood,
        );
      }
    } else {
      oval(39, 60, 37, 19, _cream);
      oval(45, 64, 25 + 15 * p, 11, gold);
    }
  }

  void cooking(String k, double p) {
    box(5, 5, 130, 110, const Color(0xfff4eee3), 9);
    switch (k) {
      case 'breakEggs':
        prepBowl(p);
        egg(28, 23);
        egg(49, 20);
        if (p < .08) {
          egg(96, 22);
        } else {
          egg(86 - 10 * p, 21, cracked: true);
          egg(107 + 7 * p, 23, cracked: true);
          dot(96, 38 + 20 * p, 8, gold);
        }
        break;
      case 'beatEggs':
      case 'stirEggs':
      case 'mixIngredients':
        final salad = k == 'mixIngredients';
        if (k == 'stirEggs') {
          prepPan(p, eggs: true);
        } else {
          prepBowl(p, salad: salad);
        }
        c.save();
        c.translate(70 + 14 * math.sin(p * math.pi * 2), 54);
        c.rotate(-.45 + .45 * p);
        line(0, -48, 0, -5, wood, 6);
        if (k == 'beatEggs') {
          for (var i = 0; i < 3; i++) {
            arc(
              Rect.fromLTWH(-12.0 + i * 4, -9, 24.0 - i * 8, 39),
              0,
              6.2,
              _steel,
              1.5,
            );
          }
        } else {
          oval(-8, -5, 16, 30, wood, ink);
        }
        c.restore();
        break;
      case 'greasePan':
        prepPan(p);
        box(46 + 20 * p, 59, 19, 13, gold, 3, wood);
        line(55 + 20 * p, 65, 119, 14, _steel, 6);
        break;
      case 'cookEggs':
        prepPan(p, eggs: true);
        steam(43, 37, p);
        break;
      case 'chopOnions':
        box(15, 40, 110, 64, _cream, 6, wood);
        bulbVeg(43, 64);
        for (var i = 0; i < 6; i++) {
          box(68 + i % 3 * 12, 75 + i ~/ 3 * 11, 9, 8, _porcelain, 2, _steel);
        }
        c.save();
        c.translate(86, 48 - 16 * p);
        c.rotate(-.3);
        poly([-37, 0, 15, -6, 19, 14, -37, 18], _metal, ink);
        box(14, 0, 28, 11, ink, 3);
        c.restore();
        break;
      case 'sauteOnions':
        prepPan(p, onions: true);
        steam(40, 36, p);
        line(65, 77, 117, 18, wood, 5);
        break;
      case 'steamBroccoli':
        box(27, 56, 86, 47, _metal, 7, ink);
        oval(27, 46, 86, 23, _steel, ink);
        broccoliHead(53, 52, .5);
        broccoliHead(87, 53, .5);
        for (var i = 0; i < 5; i++) {
          dot(42 + i * 14, 70, 2, ink);
        }
        steam(48, 18, p);
        break;
      case 'grateCheese':
        poly([42, 15, 95, 15, 111, 93, 27, 93], _metal, ink);
        box(58, 7, 22, 12, ink, 3);
        for (var i = 0; i < 6; i++) {
          for (var j = 0; j < 4; j++) {
            oval(47 + j * 10, 24 + i * 10, 6, 4, _darkGlass);
          }
        }
        poly(
          [
            63,
            25 + 32 * p,
            100,
            20 + 32 * p,
            115,
            45 + 32 * p,
            78,
            50 + 32 * p,
          ],
          gold,
          wood,
        );
        for (var i = 0; i < 10; i++) {
          line(
            30 + i * 9,
            98 + i % 2 * 5,
            34 + i * 9,
            104 + i % 2 * 5,
            gold,
            3,
          );
        }
        break;
    }
  }
}

void _paintProduce(_D d, Word w, double motion) {
  final k = vegetableArt[w.id], prep = cookingArt[w.id];
  if (k != null) {
    d.vegetables(k, motion);
  } else if (prep != null) {
    d.cooking(prep, motion.clamp(0.0, 1.0).toDouble());
  }
}

/// A study-only action, with bounded animation and reset. No XP changes.
class ProduceLab extends StatefulWidget {
  final Word word;
  const ProduceLab({super.key, required this.word});
  @override
  State<ProduceLab> createState() => _ProduceLabState();
}

class _ProduceLabState extends State<ProduceLab> {
  double phase = 0;
  @override
  void didUpdateWidget(covariant ProduceLab old) {
    super.didUpdateWidget(old);
    if (old.word.id != widget.word.id) phase = 0;
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.word, k = vegetableArt[w.id];
    final action = cookingArt.containsKey(w.id)
        ? 'Demonstrate cooking step'
        : switch (k) {
            'lettuce' || 'cabbage' => 'Separate leaf',
            'zucchini' || 'cucumbers' => 'Show slices',
            'peas' => 'Open pod',
            'corn' => 'Peel husk',
            _ => null,
          };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: 1.4,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: phase),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 650),
            builder: (context, value, _) => RepaintBoundary(
              child: CustomPaint(
                painter: _WordPainter(w, value),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
        if (action != null) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const ValueKey('produce-action'),
            onPressed: () => setState(() => phase = phase == 0 ? .8 : 0),
            icon: const Icon(Icons.touch_app_outlined),
            label: Text(action),
          ),
          Semantics(
            liveRegion: true,
            child: Text(
              phase == 0 ? 'Resting state' : 'Active state',
              textAlign: TextAlign.center,
            ),
          ),
          Slider(
            value: phase,
            onChanged: (v) => setState(() => phase = v),
            semanticFormatterCallback: (v) =>
                '${(v * 100).round()} percent of motion',
          ),
        ],
      ],
    );
  }
}
