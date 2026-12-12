part of 'vector_art.dart';

const diningArt = <String, String>{
  't029_01': 'chinaCabinet',
  't029_02': 'dishes',
  't029_03': 'platter',
  't029_04': 'ceilingFan',
  't029_05': 'lightFixture',
  't029_06': 'servingDish',
  't029_08': 'candlestick',
  't029_09': 'vase',
  't029_010': 'tray',
  't029_011': 'teapot',
  't029_012': 'sugarBowl',
  't029_013': 'creamer',
  't029_014': 'saltshaker',
  't029_015': 'pepperShaker',
  't029_016': 'diningChair',
  't029_017': 'diningTable',
  't029_018': 'tablecloth',
  't029_019': 'napkin',
  't029_020': 'placeMat',
  't029_021': 'fork',
  't029_022': 'knife',
  't029_023': 'spoon',
  't029_024': 'plate',
  't029_025': 'bowl',
  't029_026': 'glass',
  't029_027': 'coffeeCup',
  't029_028': 'mug',
};
const childrenArt = <String, String>{
  't033_01': 'bunkBed',
  't033_02': 'comforter',
  't033_03': 'nightLight',
  't033_04': 'mobile',
  't033_05': 'wallpaper',
  't033_06': 'crib',
  't033_07': 'bumperPad',
  't033_08': 'chestDrawers',
  't033_09': 'babyMonitor',
  't033_010': 'teddyBear',
  't033_011': 'smokeDetector',
  't033_012': 'changingTable',
  't033_013': 'diaperPail',
  't033_014': 'dollhouse',
  't033_015': 'blocks',
  't033_016': 'ball',
  't033_017': 'pictureBook',
  't033_018': 'doll',
  't033_019': 'cradle',
  't033_020': 'coloringBook',
  't033_021': 'crayons',
  't033_022': 'puzzle',
  't033_023': 'stuffedAnimals',
  't033_024': 'toyChest',
};
bool hasFamilyArt(Word w) =>
    diningArt.containsKey(w.id) || childrenArt.containsKey(w.id);
// Distinguishable cues only. Similar tableware, bedding and toys are study-only.
bool familyQuizEligible(Word w) =>
    const {
      'chinaCabinet',
      'ceilingFan',
      'candlestick',
      'vase',
      'teapot',
      'diningChair',
      'diningTable',
      'fork',
      'knife',
      'spoon',
      'glass',
    }.contains(diningArt[w.id]) ||
    const {
      'bunkBed',
      'nightLight',
      'mobile',
      'crib',
      'chestDrawers',
      'babyMonitor',
      'teddyBear',
      'smokeDetector',
      'changingTable',
      'dollhouse',
      'blocks',
      'ball',
      'doll',
      'cradle',
      'crayons',
      'puzzle',
      'toyChest',
    }.contains(childrenArt[w.id]);

extension _FamilyDraw on _D {
  void dish(double x, double y, double w, double h, {Color col = _porcelain}) {
    oval(x, y, w, h, col, ink);
    oval(x + w * .13, y + h * .16, w * .74, h * .68, _linen, _steel);
    oval(x + w * .22, y + h * .25, w * .56, h * .5, col);
  }

  void cup(String k, double p) {
    final isMug = k == 'mug', isCream = k == 'creamer';
    if (!isMug && !isCream) dish(18, 83, 104, 25);
    c.save();
    c.translate(67, 60);
    c.rotate(isCream ? -.45 * p : 0);
    final w = isMug ? 62.0 : 70.0;
    arc(Rect.fromLTWH(w / 2 - 4, -16, 27, 33), -1.55, 3.1, ink, 7);
    path(
      Path()
        ..moveTo(-w / 2, -25)
        ..lineTo(w / 2, -25)
        ..quadraticBezierTo(w / 2 - 2, 34, 0, 34)
        ..quadraticBezierTo(-w / 2 + 2, 34, -w / 2, -25)
        ..close(),
      isMug ? teal : _porcelain,
      ink,
    );
    oval(-w / 2, -31, w, 15, _steel, ink);
    oval(-w / 2 + 5, -28, w - 10, 9, isCream ? paper : _copper);
    if (isCream) {
      poly([-w / 2, -25, -w / 2 - 14, -34, -w / 2 + 5, -15], _porcelain, ink);
    } else if (p > .03)
      steam(-12, -35, p);
    c.restore();
    if (isCream && p > .1) {
      line(20, 45, 13, 86, paper, 4);
      oval(7, 84, 30, 8, _cream);
    }
  }

  void diningTable(bool cloth, double p) {
    poly([15, 37, 102, 25, 129, 56, 41, 70], _cream, ink);
    poly([41, 70, 129, 56, 129, 66, 41, 80], wood, ink);
    line(20, 47, 20, 92, wood, 6);
    line(44, 77, 44, 113, wood, 7);
    line(124, 64, 124, 102, wood, 7);
    line(99, 34, 99, 71, wood, 6);
    if (cloth) {
      poly([15, 35, 102, 23, 129, 54, 41, 68], _linen, ink);
      poly([41, 68, 129, 54, 129, 87 - 12 * p, 41, 101 - 12 * p], _plum, ink);
      poly([15, 35, 41, 68, 41, 101 - 12 * p, 15, 70 - 12 * p], _plum, ink);
      for (var i = 0; i < 6; i++) {
        line(
          45 + i * 14,
          68 - i * 2,
          45 + i * 14,
          97 - i * 2 - 12 * p,
          _linen,
          1.2,
        );
      }
    }
  }

  void dining(String k, double phase) {
    final p = phase.clamp(0.0, 1.0).toDouble();
    switch (k) {
      case 'chinaCabinet':
        box(21, 8, 98, 104, wood, 5, ink);
        box(27, 14, 86, 62, _water, 3, ink);
        for (var i = 0; i < 2; i++) {
          for (var j = 0; j < 3; j++) {
            dish(31 + j * 26, 20 + i * 26, 22, 19);
          }
          line(28, 42 + i * 26, 112, 42 + i * 26, _cream, 3);
        }
        if (p < .05) {
          box(29, 16, 39, 57, const Color(0x33ffffff), 2, ink);
          box(72, 16, 39, 57, const Color(0x33ffffff), 2, ink);
          line(65, 38, 65, 53, ink, 3);
          line(75, 38, 75, 53, ink, 3);
        } else {
          poly([28, 15, 12, 23, 12, 66, 28, 73], _cream, ink);
          poly([112, 15, 128, 23, 128, 66, 112, 73], _cream, ink);
        }
        box(28, 79, 39, 26, _cream, 3, ink);
        box(72, 79, 39, 26, _cream, 3, ink);
        dot(60, 92, 2, ink);
        dot(80, 92, 2, ink);
        break;
      case 'dishes':
        for (var i = 0; i < 4; i++) {
          dish(20, 63 - i * 6, 100, 34);
        }
        dish(39, 17, 62, 45);
        break;
      case 'platter':
        dish(10, 24, 120, 77);
        break;
      case 'plate':
        dish(26, 20, 88, 88);
        break;
      case 'bowl':
      case 'servingDish':
      case 'sugarBowl':
        final wide = k == 'servingDish',
            sugar = k == 'sugarBowl',
            w = wide
                ? 112.0
                : sugar
                ? 66.0
                : 92.0,
            x = (140 - w) / 2;
        path(
          Path()
            ..moveTo(x, 42)
            ..quadraticBezierTo(x + 3, 97, 70, 100)
            ..quadraticBezierTo(x + w - 3, 97, x + w, 42)
            ..close(),
          _porcelain,
          ink,
        );
        dish(x, 24, w, 40);
        if (wide) {
          box(8, 43, 19, 8, wood, 4, ink);
          box(113, 43, 19, 8, wood, 4, ink);
        }
        if (sugar) {
          oval(x, 27 - 18 * p, w, 25, _linen, ink);
          dot(70, 25 - 18 * p, 5, _plum, ink);
        }
        break;
      case 'ceilingFan':
        line(70, 10, 70, 40, ink, 5);
        oval(57, 6, 26, 8, _steel, ink);
        c.save();
        c.translate(70, 51);
        c.scale(1, .43);
        c.rotate(p * math.pi * 2);
        for (var i = 0; i < 4; i++) {
          c.save();
          c.rotate(i * math.pi / 2);
          path(
            Path()
              ..moveTo(9, -7)
              ..lineTo(54, -13)
              ..quadraticBezierTo(69, -5, 55, 10)
              ..lineTo(9, 7)
              ..close(),
            wood,
            ink,
          );
          c.restore();
        }
        c.restore();
        oval(56, 42, 28, 19, _metal, ink);
        oval(61, 53, 18, 12, p > .05 ? gold : paper, ink);
        break;
      case 'lightFixture':
        line(70, 8, 70, 29, ink, 5);
        oval(55, 5, 30, 9, _steel, ink);
        if (p > .05) {
          poly([30, 68, 110, 68, 137, 114, 3, 114], const Color(0x55f1cd60));
        }
        poly([57, 28, 83, 28, 116, 70, 24, 70], _cream, ink);
        oval(24, 64, 92, 15, p > .05 ? gold : paper, ink);
        break;
      case 'candlestick':
        oval(40, 98, 60, 11, gold, ink);
        line(70, 78, 70, 104, _copper, 7);
        oval(51, 77, 38, 10, gold, ink);
        box(61, 22, 18, 57, paper, 4, ink);
        line(70, 16, 70, 22, ink, 2);
        if (p > .05) {
          path(
            Path()
              ..moveTo(70, 3)
              ..quadraticBezierTo(90, 23, 70, 26)
              ..quadraticBezierTo(52, 24, 70, 3)
              ..close(),
            red,
          );
          dot(70, 20, 5, gold);
        }
        break;
      case 'vase':
        path(
          Path()
            ..moveTo(53, 27)
            ..quadraticBezierTo(57, 57, 36, 72)
            ..quadraticBezierTo(22, 113, 70, 112)
            ..quadraticBezierTo(118, 113, 104, 72)
            ..quadraticBezierTo(83, 57, 87, 27)
            ..close(),
          teal,
          ink,
        );
        oval(53, 21, 34, 12, _steel, ink);
        for (var i = 0; i < 3; i++) {
          final x = 36.0 + i * 34;
          line(70, 32, x, 11, leafGreen, 2);
          for (var j = 0; j < 5; j++) {
            final a = j * math.pi * 2 / 5;
            dot(x + 8 * math.cos(a), 11 + 8 * math.sin(a), 6, _pink);
          }
          dot(x, 11, 4, gold);
        }
        break;
      case 'tray':
        poly([16, 31, 105, 31, 128, 86, 32, 86], wood, ink);
        poly([23, 39, 100, 39, 117, 77, 38, 77], _cream, ink);
        box(10, 49, 15, 23, _steel, 4, ink);
        box(117, 49, 15, 23, _steel, 4, ink);
        break;
      case 'teapot':
        c.save();
        c.translate(65, 60);
        c.rotate(-.4 * p);
        oval(-37, -22, 74, 60, _porcelain, ink);
        arc(const Rect.fromLTWH(25, -22, 39, 50), -1.7, 3.4, ink, 7);
        poly([-30, 0, -58, -20, -62, -12, -38, 20], _porcelain, ink);
        oval(-26, -29, 52, 14, _linen, ink);
        dot(0, -31, 5, _plum, ink);
        c.restore();
        if (p > .05) {
          line(9, 64, 17, 98, _copper, 3);
          dish(5, 97, 38, 12);
        }
        break;
      case 'creamer':
      case 'coffeeCup':
      case 'mug':
        cup(k, p);
        break;
      case 'saltshaker':
      case 'pepperShaker':
        box(46, 32, 48, 72, k == 'saltshaker' ? paper : _copper, 9, ink);
        box(45, 23, 50, 20, _steel, 6, ink);
        for (var i = 0; i < 3; i++) {
          dot(57 + i * 13, 28, 2, ink);
        }
        if (p > .05) {
          for (var i = 0; i < 6; i++) {
            dot(
              45 + i * 9,
              11 + (i % 2) * 6,
              k == 'saltshaker' ? 1.5 : 2,
              k == 'saltshaker' ? _steel : ink,
            );
          }
        }
        break;
      case 'diningChair':
        chair();
        break;
      case 'diningTable':
        diningTable(false, p);
        break;
      case 'tablecloth':
        diningTable(true, p);
        break;
      case 'napkin':
        poly([26, 22, 108, 29, 115, 100, 25, 100], _linen, ink);
        poly([26, 22, 71, 64, 108, 29], _pink, ink);
        line(34, 92, 105, 92, _plum, 2);
        break;
      case 'placeMat':
        box(10, 28, 120, 67, _fabric, 8, ink);
        for (var i = 0; i < 9; i++) {
          line(15, 33 + i * 7, 125, 33 + i * 7, _cream, 1);
        }
        break;
      case 'fork':
      case 'knife':
      case 'spoon':
        c.save();
        c.translate(70, 60);
        c.rotate(-.38);
        box(-6, -2, 12, 55, _steel, 5, ink);
        if (k == 'fork') {
          box(-13, -24, 26, 25, _metal, 4, ink);
          for (var i = 0; i < 4; i++) {
            box(-13 + i * 7, -48, 5, 27, _metal, 2, ink);
          }
        } else if (k == 'knife') {
          path(
            Path()
              ..moveTo(-6, -49)
              ..quadraticBezierTo(19, -46, 17, -7)
              ..lineTo(-6, -2)
              ..close(),
            _metal,
            ink,
          );
        } else {
          oval(-17, -50, 34, 51, _metal, ink);
          oval(-11, -44, 22, 36, _steel);
        }
        c.restore();
        break;
      case 'glass':
        path(
          Path()
            ..moveTo(40, 13)
            ..lineTo(100, 13)
            ..lineTo(90, 105)
            ..lineTo(50, 105)
            ..close(),
          const Color(0xffcce8ee),
          ink,
        );
        final y = 101 - 76 * p;
        if (p > .03) {
          poly([
            48 - (101 - y) * .1,
            y,
            92 + (101 - y) * .1,
            y,
            90,
            101,
            50,
            101,
          ], _water);
        }
        oval(40, 8, 60, 12, const Color(0xffe9f5f5), _steel);
        line(48, 25, 56, 91, Colors.white, 3);
        break;
    }
  }

  void teddy(
    double x,
    double y, {
    double scale = 1,
    Color col = wood,
    bool rabbit = false,
  }) {
    c.save();
    c.translate(x, y);
    c.scale(scale);
    if (rabbit) {
      oval(-20, -48, 14, 36, col, ink);
      oval(6, -48, 14, 36, col, ink);
    } else {
      dot(-20, -21, 10, col, ink);
      dot(20, -21, 10, col, ink);
    }
    oval(-22, 12, 44, 51, col, ink);
    oval(-36, 13, 18, 34, col, ink);
    oval(18, 13, 18, 34, col, ink);
    oval(-26, 49, 23, 22, col, ink);
    oval(3, 49, 23, 22, col, ink);
    dot(0, -4, 27, col, ink);
    oval(-14, 1, 28, 17, _cream, ink);
    dot(-9, -8, 3, ink);
    dot(9, -8, 3, ink);
    dot(0, 4, 4, ink);
    arc(const Rect.fromLTWH(-9, 4, 18, 10), 0, math.pi, ink, 1.2);
    oval(-12, 22, 24, 30, _cream);
    c.restore();
  }

  void cribDrawing(bool cradle, double p, {bool pad = false}) {
    c.save();
    c.translate(70, 63);
    c.rotate(cradle ? .13 * math.sin(p * math.pi * 2) : 0);
    box(-49, -28, 98, 55, _cream, 4, ink);
    if (pad) {
      box(-45, -24, 90, 25, _pink, 5, ink);
    } else {
      box(-45, 1, 90, 20, _linen, 4, ink);
    }
    line(-53, -34, 53, -34, wood, 6);
    line(-53, 26, 53, 26, wood, 6);
    for (var i = 0; i < 8; i++) {
      line(-50 + i * 14, -31, -50 + i * 14, 26, wood, 3.5);
    }
    line(-51, -40, -51, 44, wood, 6);
    line(51, -40, 51, 44, wood, 6);
    if (cradle) {
      arc(const Rect.fromLTWH(-61, 22, 122, 33), 0, math.pi, wood, 6);
    }
    c.restore();
  }

  void kids(String k, double phase) {
    final p = phase.clamp(0.0, 1.0).toDouble();
    switch (k) {
      case 'bunkBed':
        for (final x in [20.0, 117.0]) {
          line(x, 8, x, 111, wood, 7);
        }
        for (final y in [31.0, 77.0]) {
          box(24, y, 89, 15, _linen, 4, ink);
          box(27, y - 8, 25, 10, paper, 4, ink);
          box(53, y - 7, 58, 17, teal, 3, ink);
          line(22, y + 17, 117, y + 17, wood, 5);
        }
        line(88, 15, 88, 111, wood, 5);
        line(105, 15, 105, 111, wood, 5);
        for (var i = 0; i < 6; i++) {
          line(88, 25 + i * 15, 105, 25 + i * 15, _cream, 4);
        }
        break;
      case 'comforter':
        foldedFabric('bedspread', p);
        for (var i = 0; i < 4; i++) {
          line(39 + i * 15, 43 - i * 2, 57 + i * 15, 77 - i * 2, gold, 1);
        }
        break;
      case 'nightLight':
        box(43, 20, 54, 83, _porcelain, 6, ink);
        box(54, 51, 32, 40, _metal, 4, ink);
        if (p > .05) dot(70, 42, 35, const Color(0x55f1cd60));
        path(
          Path()
            ..moveTo(70, 15)
            ..lineTo(77, 33)
            ..lineTo(97, 34)
            ..lineTo(82, 47)
            ..lineTo(86, 66)
            ..lineTo(70, 55)
            ..lineTo(54, 66)
            ..lineTo(58, 47)
            ..lineTo(43, 34)
            ..lineTo(63, 33)
            ..close(),
          p > .05 ? gold : _linen,
          ink,
        );
        break;
      case 'mobile':
        line(70, 6, 70, 34, ink, 3);
        c.save();
        c.translate(70, 34);
        c.rotate(.19 * math.sin(p * math.pi * 2));
        line(-45, 0, 45, 0, wood, 4);
        for (var i = 0; i < 3; i++) {
          final x = -43.0 + i * 43, y = 42.0 + (i % 2) * 14;
          line(x, 0, x, y, ink, 1.4);
          dot(x, y + 5, 11, [gold, teal, _pink][i], ink);
        }
        c.restore();
        break;
      case 'wallpaper':
        box(15, 11, 110, 98, _linen, 3, ink);
        for (var i = 0; i < 5; i++) {
          for (var j = 0; j < 4; j++) {
            final x = 27.0 + j * 28, y = 21.0 + i * 19;
            dot(x, y, 6, _pink);
            dot(x + 4, y - 5, 3, gold);
          }
        }
        break;
      case 'crib':
      case 'cradle':
      case 'bumperPad':
        cribDrawing(k == 'cradle', p, pad: k == 'bumperPad');
        break;
      case 'chestDrawers':
        box(22, 15, 96, 93, wood, 5, ink);
        for (var i = 0; i < 3; i++) {
          final y = 22.0 + i * 27;
          box(29, y, 82, 23, _cream, 3, ink);
          dot(48, y + 11, 3, ink);
          dot(93, y + 11, 3, ink);
        }
        if (p > .05) {
          poly([29, 22, 111, 22, 122, 36, 40, 36], _darkGlass, ink);
          box(40, 36, 82, 20, _cream, 3, ink);
          dot(60, 46, 3, ink);
          dot(105, 46, 3, ink);
        }
        break;
      case 'babyMonitor':
        for (final x in [23.0, 80.0]) {
          box(x, 31, 39, 72, _metal, 9, ink);
          box(x + 6, 39, 27, 23, _darkGlass, 4);
          line(x + 29, 31, x + 29, 15, ink, 4);
          for (var i = 0; i < 3; i++) {
            line(x + 10, 77 + i * 5, x + 29, 77 + i * 5, _steel, 2);
          }
        }
        if (p > .05) {
          dot(42, 49, 5, teal);
          dot(100, 49, 5, teal);
          for (var i = 0; i < 3; i++) {
            arc(
              Rect.fromLTWH(
                56.0 - i * 6,
                11.0 - i * 5,
                28.0 + i * 12,
                28.0 + i * 10,
              ),
              -.8,
              1.6,
              teal,
              2,
            );
          }
        }
        break;
      case 'teddyBear':
        teddy(70, 46);
        break;
      case 'smokeDetector':
        oval(19, 29, 102, 67, _metal, ink);
        oval(22, 22, 96, 65, paper, ink);
        for (var i = 0; i < 7; i++) {
          line(41 + i * 9, 43, 41 + i * 9, 65, _steel, 2);
        }
        dot(70, 74, 4, p > .05 ? red : teal, ink);
        if (p > .05) {
          arc(const Rect.fromLTWH(8, 12, 124, 90), -.7, 1.4, red, 3);
        }
        break;
      case 'changingTable':
        box(24, 29, 92, 74, wood, 4, ink);
        box(19, 19, 102, 23, _linen, 5, ink);
        box(27, 16, 86, 16, _pink, 6, ink);
        box(30, 49, 80, 19, _cream, 3, ink);
        dot(70, 58, 4, ink);
        box(31, 75, 78, 20, _darkGlass, 3);
        box(40, 76, 27, 16, paper, 3, ink);
        box(73, 76, 27, 16, teal, 3, ink);
        break;
      case 'diaperPail':
        box(35, 28, 70, 81, _metal, 14, ink);
        oval(33, 20 - 12 * p, 74, 24, _steel, ink);
        box(55, 19 - 12 * p, 30, 6, ink, 3);
        box(52, 99, 36, 9, ink, 3);
        break;
      case 'dollhouse':
        box(25, 42, 90, 68, _cream, 2, ink);
        poly([15, 44, 70, 8, 125, 44], red, ink);
        for (var i = 0; i < 2; i++) {
          box(34 + i * 49, 51, 23, 22, _water, 2, ink);
          line(45 + i * 49, 52, 45 + i * 49, 72, paper, 2);
        }
        box(56, 78, 28, 32, wood, 2, ink);
        if (p > .05) {
          box(58, 80, 25, 29, _darkGlass, 2);
          poly([84, 78, 99, 84, 99, 110, 84, 110], _plum, ink);
        }
        break;
      case 'blocks':
        cube(24, 77, red, size: 25);
        cube(53, 77, blue, size: 25);
        cube(82, 77, gold, size: 25);
        cube(43, 45 - 10 * p, teal, size: 25);
        cube(72, 45 - 10 * p, _plum, size: 25);
        break;
      case 'ball':
        c.save();
        c.translate(70, 65 - 25 * math.sin(p * math.pi));
        c.rotate(p * math.pi * 2);
        dot(0, 0, 39, gold, ink);
        c.clipPath(Path()..addOval(const Rect.fromLTWH(-39, -39, 78, 78)));
        path(
          Path()
            ..moveTo(-38, -28)
            ..quadraticBezierTo(-6, -3, -38, 28)
            ..lineTo(-38, -28)
            ..close(),
          red,
        );
        path(
          Path()
            ..moveTo(22, -38)
            ..quadraticBezierTo(-14, 0, 22, 38)
            ..lineTo(39, 38)
            ..lineTo(39, -38)
            ..close(),
          blue,
        );
        shine(-21, -25, 17, 8);
        c.restore();
        break;
      case 'pictureBook':
        book('pictureDictionary');
        break;
      case 'doll':
        person(70, 39, raised: p > .5, motion: p);
        break;
      case 'coloringBook':
        box(23, 14, 94, 94, _cream, 5, ink);
        box(30, 20, 80, 81, paper, 3, ink);
        poly([43, 64, 70, 38, 97, 64], p > .03 ? red : paper, ink);
        box(49, 64, 42, 26, p > .03 ? gold : paper, 2, ink);
        box(65, 72, 12, 18, p > .03 ? blue : paper, 1, ink);
        break;
      case 'crayons':
        for (var i = 0; i < 4; i++) {
          c.save();
          c.translate(35.0 + i * 24, 57.0);
          c.rotate(-.14 + i * .08);
          final col = [red, blue, gold, teal][i];
          box(-8, -28, 16, 65, col, 3, ink);
          poly([-8, -28, 8, -28, 0, -47], col, ink);
          box(-8, -12, 16, 34, _cream, 2, ink);
          line(-6, 13, 6, 13, col, 3);
          c.restore();
        }
        break;
      case 'puzzle':
        box(17, 12, 106, 96, _cream, 4, ink);
        for (var row = 0; row < 2; row++) {
          for (var col = 0; col < 2; col++) {
            if (row == 1 && col == 1) continue;
            final x = 25.0 + col * 44, y = 20.0 + row * 39;
            box(x, y, 42, 37, [teal, _pink, gold][row * 2 + col], 3, ink);
            dot(x + 21, y + 37, 6, [teal, _pink, gold][row * 2 + col], ink);
          }
        }
        box(69 + 28 * (1 - p), 59 + 19 * (1 - p), 42, 37, _plum, 3, ink);
        dot(90 + 28 * (1 - p), 59 + 19 * (1 - p), 6, _plum, ink);
        break;
      case 'stuffedAnimals':
        teddy(43, 52, scale: .75, col: _pink, rabbit: true);
        teddy(98, 53, scale: .72, col: _fabric);
        break;
      case 'toyChest':
        box(20, 48, 100, 60, wood, 6, ink);
        box(25, 52, 90, 14, _cream, 3, ink);
        if (p > .05) {
          box(24, 30, 92, 20, _darkGlass, 3, ink);
          teddy(49, 40, scale: .4);
          dot(88, 37, 15, red, ink);
          poly([20, 48, 120, 48, 112, 16, 28, 16], _cream, ink);
        } else {
          box(18, 39, 104, 15, _cream, 4, ink);
        }
        box(59, 59, 22, 13, gold, 3, ink);
        break;
    }
  }
}

void _paintFamily(_D d, Word w, double phase) {
  final dining = diningArt[w.id], kids = childrenArt[w.id];
  if (dining != null) {
    d.dining(dining, phase);
  } else if (kids != null)
    d.kids(kids, phase);
}

const diningNodes = <VectorNode>[
  VectorNode('t029_01', Rect.fromLTWH(15, 20, 190, 267)),
  VectorNode('t029_04', Rect.fromLTWH(240, 5, 290, 123)),
  VectorNode('t029_05', Rect.fromLTWH(585, 8, 195, 121)),
  // The table occupies a full visual plane. Its touch target is the front apron/legs.
  VectorNode(
    't029_017',
    Rect.fromLTWH(245, 382, 320, 105),
    artRect: Rect.fromLTWH(210, 185, 390, 303),
  ),
  VectorNode('t029_016', Rect.fromLTWH(613, 300, 167, 185)),
  VectorNode('t029_09', Rect.fromLTWH(610, 141, 165, 94)),
  VectorNode('t029_011', Rect.fromLTWH(275, 229, 115, 77)),
  VectorNode('t029_02', Rect.fromLTWH(418, 238, 112, 67)),
  VectorNode('t029_010', Rect.fromLTWH(346, 309, 145, 62)),
];
const childrenNodes = <VectorNode>[
  VectorNode('t033_01', Rect.fromLTWH(15, 18, 252, 250)),
  VectorNode('t033_06', Rect.fromLTWH(280, 125, 240, 157)),
  VectorNode('t033_04', Rect.fromLTWH(288, 8, 227, 109)),
  VectorNode('t033_08', Rect.fromLTWH(542, 128, 240, 158)),
  VectorNode('t033_03', Rect.fromLTWH(548, 8, 106, 111)),
  VectorNode('t033_011', Rect.fromLTWH(667, 8, 113, 111)),
  VectorNode('t033_014', Rect.fromLTWH(18, 286, 208, 197)),
  VectorNode('t033_010', Rect.fromLTWH(234, 302, 133, 180)),
  VectorNode('t033_016', Rect.fromLTWH(375, 343, 130, 139)),
  VectorNode('t033_024', Rect.fromLTWH(525, 302, 254, 181)),
];

class _FamilyBackground extends CustomPainter {
  final bool children;
  const _FamilyBackground(this.children);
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
      children ? const Color(0xffe9e1f0) : const Color(0xffe7eee3),
      0,
    );
    if (children) {
      for (var row = 0; row < 5; row++) {
        for (var col = 0; col < 14; col++) {
          d.dot(29 + col * 58, 24 + row * 57, 5, const Color(0xffd8c5e5));
        }
      }
    }
    d.box(0, 295, 800, 205, const Color(0xffd7b68f), 0);
    d.box(0, 290, 800, 9, wood, 0);
    for (var i = 0; i < 7; i++) {
      d.line(0, 310 + i * 30, 800, 310 + i * 30, const Color(0xffb89670), 1);
    }
    d.oval(
      208,
      318,
      436,
      162,
      children ? const Color(0xffbbd4cb) : const Color(0xffc6d3bf),
    );
    if (!children) {
      d.box(603, 232, 183, 12, wood, 3);
      d.box(610, 244, 168, 51, _cream, 3, ink);
      d.line(694, 247, 694, 290, wood, 2);
    } else {
      d.box(536, 285, 247, 9, wood, 2);
      d.box(552, 294, 12, 15, wood, 2);
      d.box(760, 294, 12, 15, wood, 2);
    }
    c.restore();
  }

  @override
  bool shouldRepaint(covariant _FamilyBackground old) =>
      old.children != children;
}

class FamilyLab extends StatefulWidget {
  final Word word;
  const FamilyLab({super.key, required this.word});
  @override
  State<FamilyLab> createState() => _FamilyLabState();
}

class _FamilyLabState extends State<FamilyLab> {
  double phase = 0;
  @override
  void didUpdateWidget(covariant FamilyLab old) {
    super.didUpdateWidget(old);
    if (old.word.id != widget.word.id) phase = 0;
  }

  @override
  Widget build(BuildContext context) {
    final k = diningArt[widget.word.id] ?? childrenArt[widget.word.id];
    final action = switch (k) {
      'chinaCabinet' ||
      'chestDrawers' ||
      'diaperPail' ||
      'toyChest' ||
      'dollhouse' => 'Open / close',
      'ceilingFan' => 'Rotate fan',
      'lightFixture' || 'nightLight' => 'Light on / off',
      'candlestick' => 'Light / extinguish candle',
      'teapot' || 'creamer' => 'Pour / return',
      'glass' => 'Fill / empty',
      'sugarBowl' => 'Lift / lower lid',
      'saltshaker' || 'pepperShaker' => 'Shake / reset',
      'tablecloth' => 'Lift / lower cloth',
      'coffeeCup' || 'mug' => 'Show / hide steam',
      'mobile' || 'cradle' => 'Rock / reset',
      'comforter' => 'Lift / lower',
      'babyMonitor' => 'Signal on / off',
      'smokeDetector' => 'Test / reset indicator',
      'blocks' => 'Lift / lower blocks',
      'ball' => 'Bounce / reset',
      'doll' => 'Raise / lower arm',
      'coloringBook' => 'Color / clear',
      'puzzle' => 'Fit / remove piece',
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
                : const Duration(milliseconds: 420),
            builder: (context, value, _) => RepaintBoundary(
              child: CustomPaint(
                painter: _WordPainter(widget.word, value),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
        if (action != null) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const ValueKey('family-action'),
            onPressed: () => setState(() => phase = phase == 0 ? .65 : 0),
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
