part of 'vector_art.dart';

const kitchenArt = <String, String>{
  't028_01': 'cabinet',
  't028_02': 'paperTowels',
  't028_03': 'dishDrainer',
  't028_04': 'dishwasher',
  't028_05': 'disposal',
  't028_06': 'sink',
  't028_07': 'toaster',
  't028_08': 'shelf',
  't028_09': 'fridge',
  't028_010': 'freezer',
  't028_011': 'coffeeMaker',
  't028_012': 'blender',
  't028_013': 'microwave',
  't028_015': 'toasterOven',
  't028_016': 'pot',
  't028_017': 'kettle',
  't028_018': 'stove',
  't028_019': 'burner',
  't028_020': 'oven',
  't028_021': 'broiler',
  't028_022': 'counter',
  't028_023': 'drawer',
  't028_024': 'pan',
  't028_025': 'mixer',
  't028_026': 'processor',
  't028_027': 'cuttingBoard',
};
const livingArt = <String, String>{
  't030_01': 'bookcase',
  't030_02': 'basket',
  't030_03': 'trackLight',
  't030_04': 'bulb',
  't030_05': 'ceiling',
  't030_08': 'mantel',
  't030_09': 'fireplace',
  't030_010': 'fire',
  't030_011': 'fireScreen',
  't030_012': 'logs',
  't030_013': 'wallUnit',
  't030_014': 'stereo',
  't030_015': 'floorLamp',
  't030_016': 'drapes',
  't030_017': 'window',
  't030_018': 'plant',
  't030_019': 'sofa',
  't030_020': 'pillow',
  't030_021': 'endTable',
  't030_022': 'magazineHolder',
  't030_023': 'coffeeTable',
  't030_024': 'armchair',
  't030_025': 'loveSeat',
  't030_026': 'tv',
  't030_027': 'carpet',
};
bool hasHousingArt(Word w) =>
    kitchenArt.containsKey(w.id) || livingArt.containsKey(w.id);
bool housingQuizEligible(Word w) =>
    const {
      'cabinet',
      'paperTowels',
      'dishDrainer',
      'dishwasher',
      'sink',
      'toaster',
      'shelf',
      'fridge',
      'coffeeMaker',
      'blender',
      'microwave',
      'pot',
      'kettle',
      'stove',
      'pan',
      'mixer',
      'processor',
      'cuttingBoard',
    }.contains(kitchenArt[w.id]) ||
    const {
      'bookcase',
      'basket',
      'bulb',
      'fireplace',
      'logs',
      'stereo',
      'floorLamp',
      'drapes',
      'window',
      'plant',
      'sofa',
      'pillow',
      'coffeeTable',
      'armchair',
      'tv',
      'carpet',
      'magazineHolder',
    }.contains(livingArt[w.id]);

const _metal = Color(0xffd3dce0),
    _steel = Color(0xff93a7b3),
    _cream = Color(0xfff1dfbd),
    _darkGlass = Color(0xff425363),
    _fabric = Color(0xff699b94),
    _copper = Color(0xffa96642);

extension _HousingDraw on _D {
  void steam(double x, double y, double phase) {
    for (var i = 0; i < 3; i++) {
      final dx = x + i * 12, dy = y - 8 * phase;
      c.drawPath(
        Path()
          ..moveTo(dx, dy + 15)
          ..quadraticBezierTo(dx + 6, dy + 8, dx, dy)
          ..quadraticBezierTo(dx - 5, dy - 6, dx + 2, dy - 13),
        stroke(const Color(0xffa3b9c6), 1.8),
      );
    }
  }

  void appliance(
    double x,
    double y,
    double w,
    double h, {
    bool controls = true,
  }) {
    box(x, y, w, h, _metal, 6, ink);
    box(x + 4, y + 4, w - 8, 5, Colors.white, 2);
    if (controls) {
      box(x + 7, y + 11, w - 14, 11, _darkGlass, 3);
      dot(x + w - 13, y + 16, 3, gold);
    }
  }

  void ovenFace({bool broil = false, double phase = 0}) {
    appliance(21, 23, 98, 84);
    box(28, 45, 84, 49, _darkGlass, 4, ink);
    box(31, 48, 78, 43, const Color(0xff60788a), 3);
    for (var i = 0; i < 5; i++) {
      line(34, 80 - i * 5, 105, 80 - i * 5, const Color(0xffb8cbd2), .9);
    }
    if (broil) {
      for (var i = 0; i < 5; i++) {
        line(36 + i * 14, 52, 42 + i * 14, 62, red, 3);
      }
      box(42, 73, 57, 7, _copper, 2);
    } else {
      box(33, 88, 74, 5, ink, 2);
      if (phase > .1) box(34, 49, 72, 40, const Color(0x55f7bf60), 3);
    }
    box(35, 39, 70, 5, ink, 3);
  }

  void kitchen(String k, double phase) {
    final p = phase.clamp(0.0, 1.0).toDouble(),
        wave = math.sin(p * math.pi * 2);
    switch (k) {
      case 'cabinet':
        box(22, 15, 96, 93, wood, 4, ink);
        box(29, 22, 39, 78, _cream, 3, ink);
        box(72, 22, 39, 78, _cream, 3, ink);
        box(33, 28, 31, 65, const Color(0xffd7b184), 2);
        box(76, 28, 31, 65, const Color(0xffd7b184), 2);
        box(59, 51, 4, 24, ink, 2);
        box(77, 51, 4, 24, ink, 2);
        if (p > .12) {
          box(72, 22, 39, 78, const Color(0xff805c47), 3, ink);
          for (var i = 0; i < 2; i++) {
            line(73, 48 + i * 25, 110, 48 + i * 25, _cream, 3);
            oval(78, 31 + i * 25, 22, 16, paper, ink);
          }
          poly(
            [111, 22, 111 - 24 * p, 30, 111 - 24 * p, 94, 111, 100],
            _cream,
            ink,
          );
        }
        break;
      case 'paperTowels':
        oval(43, 88, 54, 14, _steel, ink);
        box(67, 13, 6, 89, _steel, 2);
        box(43, 23, 54, 68, paper, 9, ink);
        oval(43, 16, 54, 17, paper, ink);
        oval(60, 20, 20, 8, wood, ink);
        for (var i = 0; i < 7; i++) {
          line(48, 34 + i * 7, 92, 34 + i * 7, const Color(0xffd9d7cf), .8);
        }
        poly([95, 42, 117, 49, 115, 89, 96, 81], paper, ink);
        break;
      case 'dishDrainer':
        poly([15, 73, 105, 73, 125, 90, 34, 101], _steel, ink);
        for (var i = 0; i < 4; i++) {
          final x = 26.0 + i * 21;
          oval(x, 27, 30, 54, paper, ink);
          oval(x + 5, 34, 20, 39, const Color(0xffd5e8e9));
          line(x + 10, 72, x + 16, 91, ink);
        }
        for (var i = 0; i < 5; i++) {
          line(24 + i * 19, 79, 43 + i * 17, 96, ink, 1.6);
        }
        break;
      case 'dishwasher':
        appliance(25, 13, 90, 96);
        box(33, 39, 74, 62, _steel, 3, ink);
        box(40, 40, 60, 5, ink, 2);
        if (p > .12) {
          box(33, 39, 74, 48, _darkGlass, 3, ink);
          for (var i = 0; i < 4; i++) {
            oval(37 + i * 16, 49, 18, 32, paper, ink);
          }
          poly([33, 87, 107, 87, 122, 108, 19, 108], _metal, ink);
        }
        break;
      case 'disposal':
        box(14, 16, 112, 13, _steel, 4, ink);
        oval(44, 26, 52, 12, _darkGlass, ink);
        box(54, 34, 32, 10, _steel, 3, ink);
        box(42, 44, 56, 48, _metal, 11, ink);
        box(48, 53, 44, 28, _steel, 5);
        line(69, 93, 69, 105, ink, 8);
        line(69, 105, 111, 105, ink, 8);
        line(111, 105, 111, 81, ink, 8);
        dot(70, 64, 6, red, ink);
        break;
      case 'sink':
        poly([13, 52, 110, 52, 129, 70, 32, 86], _metal, ink);
        oval(32, 53, 76, 26, _darkGlass, ink);
        oval(40, 57, 59, 19, const Color(0xffa5c6d4));
        dot(71, 69, 5, ink);
        c.drawPath(
          Path()
            ..moveTo(80, 53)
            ..lineTo(80, 30)
            ..quadraticBezierTo(80, 12, 63, 12)
            ..quadraticBezierTo(46, 12, 46, 31)
            ..lineTo(46, 39),
          stroke(_steel, 7),
        );
        line(83, 49, 97, 43, ink, 4);
        if (p > .05) {
          for (var i = 0; i < 6; i++) {
            line(
              46 + (i % 2) * 3,
              39 + i * 5 + p * 2,
              45 + (i % 2) * 3,
              44 + i * 5 + p * 2,
              blue,
              2,
            );
          }
        }
        break;
      case 'toaster':
        box(22, 39, 96, 58, _metal, 12, ink);
        oval(32, 31, 76, 15, _steel, ink);
        for (var i = 0; i < 2; i++) {
          box(41 + i * 30, 34, 24, 5, ink, 2);
          box(42 + i * 30, 18 - 10 * p, 23, 23 + 10 * p, _cream, 5, _copper);
        }
        box(109, 58, 14, 6, ink, 2);
        dot(101, 84, 5, red);
        break;
      case 'shelf':
        box(19, 88, 102, 10, wood, 2, ink);
        line(28, 96, 28, 111, ink, 4);
        line(110, 96, 110, 111, ink, 4);
        for (var i = 0; i < 3; i++) {
          box(
            27 + i * 29,
            51 - i * 7,
            24,
            36 + i * 7,
            [teal, gold, red][i],
            3,
            ink,
          );
          box(28 + i * 29, 48 - i * 7, 22, 6, ink, 2);
        }
        break;
      case 'fridge':
      case 'freezer':
        box(34, 10, 72, 105, _metal, 8, ink);
        box(39, 15, 62, k == 'freezer' ? 92 : 30, paper, 4, ink);
        if (k == 'fridge') {
          box(39, 48, 62, 61, paper, 4, ink);
          box(46, 54, 5, 27, ink, 2);
        }
        box(46, 21, 5, 19, ink, 2);
        if (k == 'freezer') {
          snowflake(74, 58, 15);
        }
        if (p > .12) {
          box(39, 48, 62, 61, _darkGlass, 4, ink);
          for (var i = 0; i < 3; i++) {
            line(42, 60 + i * 14, 97, 60 + i * 14, _metal, 2);
            box(49 + i * 9, 50 + i * 14, 12, 9, [gold, teal, red][i], 2);
          }
          poly(
            [101, 48, 101 - 36 * p, 53, 101 - 36 * p, 103, 101, 109],
            paper,
            ink,
          );
        }
        break;
      case 'coffeeMaker':
        appliance(31, 13, 78, 99);
        box(40, 39, 60, 58, _darkGlass, 4);
        box(51, 50, 37, 7, ink, 3);
        oval(46, 58, 48, 39, _metal, ink);
        box(50, 71, 40, 19, _copper, 4);
        arc(const Rect.fromLTWH(83, 64, 25, 28), -1.6, 3.2, ink, 5);
        box(48, 56, 43, 8, ink, 3);
        if (p > .05) {
          line(70, 43, 70, 57, _copper, 2);
          steam(57, 59, p);
        }
        break;
      case 'blender':
      case 'processor':
        appliance(38, 82, 65, 27, controls: false);
        dot(70, 96, 7, red, ink);
        if (k == 'blender') {
          poly([39, 22, 98, 22, 86, 82, 51, 82], const Color(0xffbbdfeb), ink);
          box(38, 15, 61, 9, ink, 3);
          arc(const Rect.fromLTWH(90, 34, 25, 35), -1.5, 3.0, ink, 5);
        } else {
          box(36, 37, 67, 45, const Color(0xffbbdfeb), 9, ink);
          box(32, 29, 75, 9, ink, 3);
          box(72, 13, 20, 17, _metal, 3, ink);
        }
        line(59, 72, 83, 72 - wave * 4, ink, 3);
        line(70, 61, 70, 77, ink, 3);
        break;
      case 'microwave':
      case 'toasterOven':
        appliance(14, 29, 112, 66, controls: false);
        box(21, 36, 75, 51, _darkGlass, 4, ink);
        box(
          26,
          41,
          65,
          40,
          p > .05 ? const Color(0xffa4b0ae) : const Color(0xff667f91),
          3,
        );
        if (k == 'toasterOven') {
          for (var i = 0; i < 3; i++) {
            line(30, 49 + i * 11, 87, 49 + i * 11, _metal, 1.5);
          }
          box(32, 33, 54, 5, ink, 3);
        } else {
          for (var i = 0; i < 5; i++) {
            for (var j = 0; j < 7; j++) {
              dot(31 + j * 8, 45 + i * 7, .8, ink);
            }
          }
        }
        box(101, 36, 18, 15, ink, 2);
        dot(110, 67, 6, _steel, ink);
        dot(110, 81, 5, red, ink);
        break;
      case 'pot':
      case 'kettle':
      case 'pan':
        if (k == 'pot') {
          box(33, 43, 74, 55, _metal, 9, ink);
          oval(33, 37, 74, 15, _steel, ink);
          box(54, 29, 32, 11, ink, 4);
          box(20, 53, 16, 13, ink, 4);
          box(105, 53, 16, 13, ink, 4);
        }
        if (k == 'kettle') {
          oval(34, 40, 72, 62, _metal, ink);
          poly([101, 58, 120, 41, 127, 47, 106, 78], _steel, ink);
          arc(const Rect.fromLTWH(46, 12, 48, 64), math.pi, math.pi, ink, 7);
          box(54, 35, 33, 8, ink, 3);
        }
        if (k == 'pan') {
          oval(18, 44, 87, 52, _darkGlass, ink);
          oval(25, 49, 73, 38, _steel, ink);
          line(99, 59, 127, 39, ink, 9);
          line(101, 59, 128, 40, wood, 4);
        }
        if (p > .05) steam(52, 31, p);
        break;
      case 'stove':
      case 'burner':
        poly([21, 23, 109, 23, 123, 58, 12, 58], _metal, ink);
        final centers = k == 'burner'
            ? [const Offset(69, 42)]
            : [
                const Offset(39, 35),
                const Offset(91, 35),
                const Offset(34, 50),
                const Offset(97, 50),
              ];
        for (final pos in centers) {
          oval(pos.dx - 12, pos.dy - 6, 24, 12, ink);
          oval(pos.dx - 9, pos.dy - 4, 18, 8, p > .05 ? red : _steel);
        }
        if (k == 'stove') {
          box(12, 58, 111, 50, _metal, 4, ink);
          for (var i = 0; i < 4; i++) {
            dot(28 + i * 28, 67, 5, ink);
          }
          box(23, 77, 89, 24, _darkGlass, 4, ink);
          box(34, 79, 67, 4, _steel, 2);
        } else {
          box(12, 58, 111, 12, _steel, 3, ink);
          if (p > .05) {
            for (var i = 0; i < 5; i++) {
              poly([
                50 + i * 8,
                42,
                54 + i * 8,
                29 + wave * 3,
                58 + i * 8,
                42,
              ], blue);
            }
          }
        }
        break;
      case 'oven':
      case 'broiler':
        ovenFace(broil: k == 'broiler', phase: p);
        break;
      case 'counter':
      case 'drawer':
        poly([16, 37, 103, 37, 124, 52, 35, 54], _cream, ink);
        box(35, 54, 89, 53, wood, 3, ink);
        poly([16, 37, 35, 54, 35, 107, 16, 88], _copper, ink);
        if (k == 'counter') {
          box(42, 63, 36, 37, _cream, 3, ink);
          box(82, 63, 34, 37, _cream, 3, ink);
          box(72, 73, 4, 18, ink, 2);
          box(86, 73, 4, 18, ink, 2);
        } else {
          box(41, 59, 77, 22, _cream, 3, ink);
          box(67, 65, 25, 5, ink, 3);
          if (p > .05) {
            poly([41, 59, 118, 59, 128, 75, 51, 75], _darkGlass, ink);
            box(51, 75, 77, 21, _cream, 3, ink);
            box(76, 82, 24, 4, ink, 2);
          }
        }
        break;
      case 'mixer':
        box(29, 98, 84, 10, _metal, 4, ink);
        box(86, 31, 17, 70, _steel, 5, ink);
        box(40, 18, 67, 26, teal, 9, ink);
        oval(29, 59, 57, 39, _metal, ink);
        oval(29, 54, 57, 14, _steel, ink);
        line(53, 43, 53, 68, ink, 3);
        arc(Rect.fromLTWH(43 + wave * 3, 61, 21, 21), 0, 6.2, ink, 2);
        break;
      case 'cuttingBoard':
        c.save();
        c.translate(70, 60);
        c.rotate(-.23);
        box(-52, -31, 104, 62, _cream, 9, wood);
        for (var i = 0; i < 5; i++) {
          line(-45, -22 + i * 10, 44, -22 + i * 10, const Color(0xffd4b184), 1);
        }
        oval(29, -9, 16, 18, paper, wood);
        poly([-27, 9, 24, -12, 26, -5, -24, 16], _metal, ink);
        box(-42, 9, 20, 11, ink, 3);
        c.restore();
        break;
    }
  }

  void upholstery(String kind) {
    final w = kind == 'armchair'
            ? 76.0
            : kind == 'loveSeat'
            ? 99.0
            : 122.0,
        x = (140 - w) / 2;
    box(x + 6, 22, w - 12, 55, _fabric, 12, ink);
    box(x + 9, 30, w - 18, 41, const Color(0xff94bdb2), 9, ink);
    box(x + 6, 69, w - 12, 29, _fabric, 7, ink);
    for (
      var i = 0;
      i <
          (kind == 'sofa'
              ? 3
              : kind == 'loveSeat'
              ? 2
              : 1);
      i++
    ) {
      final n = kind == 'sofa'
              ? 3
              : kind == 'loveSeat'
              ? 2
              : 1,
          cw = (w - 22) / n;
      box(x + 11 + i * cw, 65, cw - 2, 18, const Color(0xffb0cdbf), 5, ink);
    }
    box(x, 51, 19, 47, _fabric, 8, ink);
    box(x + w - 19, 51, 19, 47, _fabric, 8, ink);
    box(x + 9, 96, 8, 10, wood, 2);
    box(x + w - 17, 96, 8, 10, wood, 2);
  }

  void fireplace(String kind, double p) {
    if (kind != 'fire' && kind != 'logs') {
      box(17, 15, 106, 95, wood, 3, ink);
      box(25, 24, 90, 78, _cream, 3, ink);
      box(40, 39, 60, 59, _darkGlass, 8, ink);
      for (var i = 0; i < 4; i++) {
        line(25, 28 + i * 19, 39, 28 + i * 19, _copper, 1.2);
        line(101, 28 + i * 19, 115, 28 + i * 19, _copper, 1.2);
      }
    }
    final base = kind == 'logs'
        ? 87.0
        : kind == 'fire'
        ? 99.0
        : 93.0;
    for (var i = 0; i < 3; i++) {
      final x = kind == 'logs' ? 28.0 + i * 16 : 45.0 + i * 9;
      c.save();
      c.translate(x, base - i * 4);
      c.rotate(i.isEven ? .16 : -.18);
      box(0, 0, kind == 'logs' ? 65 : 39, 9, wood, 4, ink);
      dot(3, 4, 3, _cream);
      c.restore();
    }
    if (kind == 'fire' || kind == 'fireplace' || kind == 'fireScreen') {
      final s = kind == 'fire' ? 1.5 : 1.0;
      c.save();
      c.translate(70, base);
      c.scale(s);
      path(
        Path()
          ..moveTo(-22, 0)
          ..quadraticBezierTo(-36, -25, -12, -45)
          ..quadraticBezierTo(-14, -24, 0, -32)
          ..quadraticBezierTo(12, -45 - p * 9, 9, -53)
          ..quadraticBezierTo(39, -21, 23, 0)
          ..close(),
        red,
      );
      path(
        Path()
          ..moveTo(-13, 0)
          ..quadraticBezierTo(-20, -15, 0, -31 - p * 4)
          ..quadraticBezierTo(21, -13, 12, 0)
          ..close(),
        gold,
      );
      c.restore();
    }
    if (kind == 'fireScreen') {
      box(36, 38, 68, 64, const Color(0x2229394d), 5, ink);
      for (var i = 0; i < 8; i++) {
        line(38 + i * 9, 40, 38 + i * 9, 99, ink, 1);
        line(38, 41 + i * 8, 102, 41 + i * 8, ink, 1);
      }
    }
    if (kind == 'mantel') {
      box(12, 14, 116, 10, gold, 2, ink);
    }
  }

  void living(String k, double phase) {
    final p = phase.clamp(0.0, 1.0).toDouble();
    switch (k) {
      case 'bookcase':
        school('bookcase', p);
        break;
      case 'basket':
        oval(22, 41, 96, 62, _cream, wood);
        arc(const Rect.fromLTWH(44, 11, 52, 80), math.pi, math.pi, wood, 7);
        for (var i = 0; i < 6; i++) {
          arc(
            Rect.fromLTWH(24, 44 + i * 5.0, 92, 24),
            0,
            math.pi,
            _copper,
            1.4,
          );
        }
        for (var i = 0; i < 8; i++) {
          line(28 + i * 12, 49, 35 + i * 10, 91, wood, 1.4);
        }
        oval(25, 38, 90, 22, _copper, ink);
        oval(32, 42, 76, 13, _darkGlass);
        break;
      case 'trackLight':
        line(15, 24, 125, 24, ink, 6);
        for (var i = 0; i < 3; i++) {
          final x = 35.0 + i * 35;
          line(x, 24, x, 41, ink, 4);
          c.save();
          c.translate(x, 42);
          c.rotate(i.isEven ? -.28 : .28);
          box(-9, 0, 18, 25, _metal, 5, ink);
          oval(-9, 20, 18, 7, gold);
          if (p > .05) {
            poly([-8, 26, 8, 26, 24, 82, -24, 82], const Color(0x55f1cd60));
          }
          c.restore();
        }
        break;
      case 'bulb':
        if (p > .05)
          for (var i = 0; i < 8; i++) {
            final a = i * math.pi / 4;
            line(
              70 + 39 * math.cos(a),
              49 + 39 * math.sin(a),
              70 + 47 * math.cos(a),
              49 + 47 * math.sin(a),
              gold,
              3,
            );
          }
        oval(38, 14, 64, 66, p > .05 ? gold : paper, ink);
        box(55, 71, 30, 28, _steel, 5, ink);
        for (var i = 0; i < 4; i++) {
          line(57, 77 + i * 5, 83, 77 + i * 5, ink, 1.5);
        }
        box(62, 97, 16, 6, ink, 2);
        break;
      case 'ceiling':
        poly([13, 26, 70, 10, 127, 26, 112, 75, 28, 75], _cream, ink);
        poly([13, 26, 28, 75, 28, 110, 13, 93], _metal, ink);
        poly([127, 26, 112, 75, 112, 110, 127, 93], _metal, ink);
        poly([13, 26, 70, 10, 127, 26, 70, 49], gold, ink);
        break;
      case 'mantel':
      case 'fireplace':
      case 'fire':
      case 'fireScreen':
      case 'logs':
        fireplace(k, p);
        break;
      case 'wallUnit':
        box(13, 14, 114, 94, wood, 4, ink);
        for (var i = 0; i < 3; i++) {
          box(19 + i * 35, 22, 31, 78, _cream, 2, ink);
        }
        box(54, 28, 31, 40, _darkGlass, 3, ink);
        for (var i = 0; i < 3; i++) {
          box(23 + i * 10, 50, 8, 20, [blue, red, teal][i], 1, ink);
        }
        box(89, 30, 28, 19, _metal, 2, ink);
        box(89, 55, 28, 19, _darkGlass, 2, ink);
        break;
      case 'stereo':
        for (final x in [16.0, 98.0]) {
          box(x, 29, 26, 65, ink, 4);
          dot(x + 13, 47, 8, _steel);
          dot(x + 13, 76, 11, _steel, ink);
        }
        box(47, 40, 46, 48, _metal, 3, ink);
        box(52, 46, 36, 13, _darkGlass, 2);
        dot(70, 75, 9, ink);
        if (p > .05) {
          for (var i = 0; i < 5; i++) {
            box(54 + i * 6, 58 - (i % 3 + 1) * 3, 3, (i % 3 + 1) * 3, teal, 1);
          }
        }
        break;
      case 'floorLamp':
        if (p > .05) {
          poly([47, 49, 93, 49, 124, 106, 16, 106], const Color(0x44f1cd60));
        }
        oval(41, 102, 58, 10, _steel, ink);
        line(70, 49, 70, 104, ink, 5);
        poly([52, 14, 88, 14, 104, 51, 36, 51], _cream, ink);
        oval(36, 46, 68, 9, p > .05 ? gold : paper, ink);
        break;
      case 'window':
      case 'drapes':
        box(20, 13, 100, 92, wood, 4, ink);
        box(26, 19, 88, 80, const Color(0xffb4dce9), 2);
        dot(91, 36, 12, gold);
        poly([26, 76, 50, 55, 81, 76, 114, 52, 114, 99, 26, 99], green);
        line(70, 19, 70, 99, paper, 5);
        line(26, 59, 114, 59, paper, 5);
        if (k == 'drapes') {
          line(13, 12, 127, 12, ink, 4);
          final spread = 32 - 15 * p;
          poly(
            [15, 15, 15 + spread, 15, 25 + spread, 94, 15, 105],
            purple,
            ink,
          );
          poly(
            [125, 15, 125 - spread, 15, 115 - spread, 94, 125, 105],
            purple,
            ink,
          );
        }
        break;
      case 'plant':
        box(46, 76, 48, 34, _copper, 7, ink);
        oval(45, 72, 50, 10, wood, ink);
        for (var i = 0; i < 5; i++) {
          final a = -1.1 + i * .48,
              x = 70 + 32 * math.sin(a),
              y = 30.0 + 7 * (i % 2);
          line(70, 76, x, y, leafGreen, 3);
          c.save();
          c.translate(x, y);
          c.rotate(a);
          oval(-13, -17, 26, 32, i.isEven ? green : leafGreen, ink);
          line(0, -13, 0, 11, _cream, 1);
          c.restore();
        }
        break;
      case 'sofa':
      case 'armchair':
      case 'loveSeat':
        upholstery(k);
        break;
      case 'pillow':
        path(
          Path()
            ..moveTo(29, 24)
            ..quadraticBezierTo(70, 32, 111, 24)
            ..quadraticBezierTo(104, 60, 111, 96)
            ..quadraticBezierTo(70, 88, 29, 96)
            ..quadraticBezierTo(38, 60, 29, 24)
            ..close(),
          gold,
          ink,
        );
        for (var i = 0; i < 4; i++) {
          line(40, 40 + i * 12, 100, 40 + i * 12, _copper, 1);
        }
        break;
      case 'endTable':
      case 'coffeeTable':
        final x = k == 'endTable' ? 42.0 : 17.0,
            w = k == 'endTable' ? 56.0 : 106.0;
        poly([x, 38, x + w - 12, 38, x + w, 58, x + 12, 58], _cream, ink);
        poly([x + 12, 58, x + w, 58, x + w, 66, x + 12, 66], wood, ink);
        for (final a in [x + 14, x + w - 5]) {
          line(a, 65, a, 107, wood, 6);
        }
        break;
      case 'magazineHolder':
        poly([22, 47, 102, 47, 118, 99, 38, 99], wood, ink);
        for (var i = 0; i < 3; i++) {
          c.save();
          c.translate(39 + i * 21.0, 28 + i * 6.0);
          c.rotate(-.12);
          box(0, 0, 26, 51, [red, teal, purple][i], 2, ink);
          box(4, 5, 18, 20, paper, 2);
          line(4, 32, 21, 32, paper, 1);
          c.restore();
        }
        poly([22, 73, 102, 73, 118, 99, 38, 99], _cream, ink);
        break;
      case 'tv':
        box(13, 19, 114, 71, ink, 7);
        box(19, 25, 102, 57, p > .05 ? const Color(0xffa5d4e5) : _darkGlass, 3);
        if (p > .05) {
          dot(94, 39, 9, gold);
          poly([19, 75, 51, 44, 74, 67, 92, 52, 121, 75], green);
        }
        box(64, 90, 12, 11, ink, 2);
        box(43, 101, 54, 6, ink, 3);
        dot(119, 85, 2, red);
        break;
      case 'carpet':
        poly([34, 26, 104, 26, 130, 96, 10, 96], purple, ink);
        poly([42, 36, 97, 36, 115, 86, 25, 86], _cream, ink);
        poly([53, 45, 86, 45, 101, 76, 39, 76], teal, ink);
        for (var i = 0; i < 11; i++) {
          line(12 + i * 11, 97, 9 + i * 11, 105, wood, 1.6);
        }
        break;
    }
  }
}

void _paintHousing(_D d, Word w, double motion) {
  final kitchen = kitchenArt[w.id], living = livingArt[w.id];
  if (kitchen != null) {
    d.kitchen(kitchen, motion);
  } else if (living != null)
    d.living(living, motion);
}

/// Independent room layouts. Each node is a separate touch target, not an
/// overlay on a raster image. Small objects are also accessible from the list.
const kitchenNodes = <VectorNode>[
  VectorNode('t028_01', Rect.fromLTWH(26, 22, 270, 151)),
  VectorNode('t028_013', Rect.fromLTWH(317, 95, 180, 80)),
  VectorNode('t028_09', Rect.fromLTWH(601, 25, 174, 401)),
  VectorNode('t028_06', Rect.fromLTWH(27, 187, 190, 111)),
  VectorNode('t028_018', Rect.fromLTWH(258, 306, 181, 153)),
  VectorNode('t028_012', Rect.fromLTWH(452, 177, 128, 121)),
  VectorNode('t028_04', Rect.fromLTWH(34, 306, 176, 153)),
  VectorNode('t028_023', Rect.fromLTWH(448, 306, 142, 153)),
  VectorNode('t028_027', Rect.fromLTWH(255, 203, 179, 95)),
  VectorNode('t028_017', Rect.fromLTWH(460, 27, 126, 65)),
];
const livingNodes = <VectorNode>[
  VectorNode('t030_01', Rect.fromLTWH(18, 53, 153, 233)),
  VectorNode('t030_09', Rect.fromLTWH(185, 88, 194, 199)),
  VectorNode('t030_026', Rect.fromLTWH(405, 84, 177, 122)),
  VectorNode('t030_017', Rect.fromLTWH(609, 21, 172, 144)),
  VectorNode('t030_015', Rect.fromLTWH(18, 301, 108, 185)),
  VectorNode('t030_019', Rect.fromLTWH(137, 301, 286, 175)),
  VectorNode('t030_023', Rect.fromLTWH(439, 382, 164, 106)),
  VectorNode('t030_024', Rect.fromLTWH(621, 181, 161, 192)),
  VectorNode('t030_018', Rect.fromLTWH(644, 382, 130, 107)),
];

class _HousingBackground extends CustomPainter {
  final bool kitchen;
  const _HousingBackground(this.kitchen);
  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.scale(size.width / 800, size.height / 500);
    final d = _D(c);
    d.box(
      0,
      0,
      800,
      500,
      kitchen ? const Color(0xfff0e8d5) : const Color(0xffdce8dd),
      0,
    );
    d.box(
      0,
      304,
      800,
      196,
      kitchen ? const Color(0xffc6b7a6) : const Color(0xffd9b78d),
      0,
    );
    if (kitchen) {
      for (var row = 0; row < 5; row++) {
        for (var col = 0; col < 12; col++) {
          d.box(col * 68, row * 59, 66, 57, const Color(0xffe3e8df), 2);
        }
      }
      // Continuous built-in cabinetry with a countertop and wall-mounted shelf.
      d.box(
        18,
        294,
        579,
        158,
        const Color(0xff9aa996),
        3,
        const Color(0xff596d60),
      );
      d.box(18, 445, 580, 12, const Color(0xff58665c), 2);
      d.poly(
        [14, 289, 576, 289, 597, 304, 35, 304],
        const Color(0xffcfc6b4),
        const Color(0xff8a8376),
      );
      d.box(35, 302, 562, 9, const Color(0xffa79d89), 2);
      d.box(311, 175, 277, 10, const Color(0xffa48662), 2);
      d.box(456, 92, 135, 8, const Color(0xffa48662), 2);
      d.line(310, 185, 310, 211, const Color(0xff76644e), 3);
      d.line(575, 185, 575, 211, const Color(0xff76644e), 3);
      for (var i = 0; i < 7; i++) {
        d.line(0, 308 + i * 31, 800, 308 + i * 31, const Color(0xffafa99f), 1);
      }
    } else {
      d.box(0, 294, 800, 12, wood, 0);
      for (var i = 0; i < 6; i++) {
        d.line(0, 313 + i * 34, 800, 313 + i * 34, const Color(0xffbe9972), 1);
      }
      d.box(394, 205, 199, 12, const Color(0xff917658), 3);
      d.box(
        408,
        217,
        171,
        75,
        const Color(0xffb19a7b),
        4,
        const Color(0xff74634e),
      );
      d.line(493, 220, 493, 288, const Color(0xff74634e), 2);
      d.box(470, 238, 12, 4, ink, 2);
      d.box(506, 238, 12, 4, ink, 2);
      d.oval(171, 314, 487, 165, const Color(0xffb7c6b8));
      d.oval(190, 328, 449, 135, const Color(0xffcdd9c7));
    }
    c.restore();
  }

  @override
  bool shouldRepaint(covariant _HousingBackground old) =>
      old.kitchen != kitchen;
}

/// Study controls are independent of the scored game and do not award XP.
class HousingLab extends StatefulWidget {
  final Word word;
  const HousingLab({super.key, required this.word});
  @override
  State<HousingLab> createState() => _HousingLabState();
}

class _HousingLabState extends State<HousingLab> {
  double phase = 0;
  @override
  void didUpdateWidget(covariant HousingLab old) {
    super.didUpdateWidget(old);
    if (old.word.id != widget.word.id) phase = 0;
  }

  @override
  Widget build(BuildContext context) {
    final k = kitchenArt[widget.word.id] ?? livingArt[widget.word.id] ?? '';
    final active = const {
      'cabinet',
      'dishwasher',
      'sink',
      'toaster',
      'fridge',
      'freezer',
      'coffeeMaker',
      'blender',
      'processor',
      'microwave',
      'toasterOven',
      'pot',
      'kettle',
      'pan',
      'stove',
      'burner',
      'oven',
      'broiler',
      'drawer',
      'mixer',
      'trackLight',
      'bulb',
      'fireplace',
      'fire',
      'fireScreen',
      'floorLamp',
      'drapes',
      'stereo',
      'tv',
    }.contains(k);
    final label = switch (k) {
      'cabinet' ||
      'dishwasher' ||
      'fridge' ||
      'freezer' ||
      'drawer' => 'Open / close',
      'sink' => 'Turn on / off the water',
      'toaster' => 'Raise / lower toast',
      'drapes' => 'Open / close drapes',
      'pot' || 'kettle' || 'pan' => 'Show / hide steam',
      'fireplace' || 'fire' || 'fireScreen' => 'Change flame',
      'blender' || 'processor' || 'mixer' => 'Move the blades or beaters',
      _ => 'Switch on / off',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: 1.4,
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _WordPainter(widget.word, phase),
              child: const SizedBox.expand(),
            ),
          ),
        ),
        if (active) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const ValueKey('housing-action'),
            onPressed: () => setState(() => phase = phase == 0 ? .65 : 0),
            icon: const Icon(Icons.touch_app_outlined),
            label: Text(label),
          ),
          Text(
            phase == 0 ? 'Resting state' : 'Active state',
            textAlign: TextAlign.center,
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
