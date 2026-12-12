part of 'vector_art.dart';

/// Book pages 43–44. The two damaged bathroom strings are intentionally
/// omitted: t031_017 ("tone") is toilet and t031_018 ("rica") is mirror.
const bathArt = <String, String>{
  't031_01': 'hamper',
  't031_02': 'bathtub',
  't031_03': 'rubberMat',
  't031_04': 'drain',
  't031_05': 'hotWater',
  't031_06': 'faucet',
  't031_07': 'coldWater',
  't031_08': 'towelRack',
  't031_09': 'tile',
  't031_010': 'showerhead',
  't031_011': 'blinds',
  't031_012': 'bathTowel',
  't031_013': 'handTowel',
  't031_014': 'washcloth',
  't031_019': 'medicineCabinet',
  't031_020': 'toothbrush',
  't031_021': 'brushHolder',
  't031_022': 'sink',
  't031_023': 'soap',
  't031_024': 'soapDish',
  't031_025': 'wastebasket',
  't031_026': 'scale',
  't031_027': 'bathMat',
};
const bedroomArt = <String, String>{
  't032_01': 'mirror',
  't032_03': 'drawer',
  't032_04': 'closet',
  't032_05': 'curtains',
  't032_06': 'windowShade',
  't032_07': 'photograph',
  't032_08': 'bed',
  't032_09': 'pillow',
  't032_010': 'pillowcase',
  't032_011': 'bedspread',
  't032_012': 'blanket',
  't032_013': 'flatSheet',
  't032_014': 'fittedSheet',
  't032_015': 'headboard',
  't032_016': 'clockRadio',
  't032_017': 'lamp',
  't032_018': 'lampshade',
  't032_019': 'lightSwitch',
  't032_020': 'outlet',
  't032_021': 'nightTable',
  't032_022': 'dustRuffle',
  't032_023': 'rug',
  't032_024': 'floor',
  't032_025': 'mattress',
  't032_026': 'boxSpring',
  't032_027': 'bedFrame',
};
bool hasBedBathArt(Word w) =>
    bathArt.containsKey(w.id) || bedroomArt.containsKey(w.id);
// Near-identical bedding, towel sizes and hot/cold variants stay study-only.
bool bedBathQuizEligible(Word w) =>
    const {
      'hamper',
      'bathtub',
      'drain',
      'faucet',
      'towelRack',
      'tile',
      'showerhead',
      'blinds',
      'medicineCabinet',
      'toothbrush',
      'brushHolder',
      'soap',
      'soapDish',
      'wastebasket',
      'scale',
    }.contains(bathArt[w.id]) ||
    const {
      'mirror',
      'closet',
      'photograph',
      'bed',
      'headboard',
      'clockRadio',
      'lamp',
      'lightSwitch',
      'outlet',
      'nightTable',
      'mattress',
      'bedFrame',
    }.contains(bedroomArt[w.id]);

const _water = Color(0xff80c7e3),
    _porcelain = Color(0xfffafaf7),
    _linen = Color(0xffe6e0f3),
    _plum = Color(0xff9273bd),
    _pink = Color(0xffe4a3af);

extension _BedBathDraw on _D {
  void waterDrops(double x, double y, double p, {int count = 7}) {
    for (var i = 0; i < count; i++) {
      final yy = y + (i * 11 + p * 24) % 49;
      line(x + (i % 3 - 1) * 4, yy, x + (i % 3 - 1) * 4, yy + 7, blue, 2);
    }
  }

  void tapShape(double p, {Color handle = _steel}) {
    box(32, 84, 78, 8, _steel, 4, ink);
    c.drawPath(
      Path()
        ..moveTo(71, 85)
        ..lineTo(71, 34)
        ..quadraticBezierTo(71, 16, 52, 16)
        ..quadraticBezierTo(33, 16, 33, 35)
        ..lineTo(33, 42),
      stroke(_steel, 10),
    );
    line(78, 37, 99, 28, handle, 6);
    dot(99, 28, 5, handle, ink);
    if (p > .03) waterDrops(33, 45, p);
  }

  void towel(double x, double y, double w, double h, Color col) {
    box(x, y, w, h, col, 5, ink);
    for (var i = 0; i < 3; i++) {
      line(
        x + 4,
        y + h - 7 - i * 4,
        x + w - 4,
        y + h - 7 - i * 4,
        Color.lerp(col, ink, .25)!,
        1.2,
      );
    }
    line(
      x + w * .55,
      y + 4,
      x + w * .55,
      y + h - 9,
      Color.lerp(col, paper, .35)!,
      1.2,
    );
  }

  void wovenBin(bool laundry, double p) {
    final col = laundry ? _cream : _metal;
    poly([24, 33, 116, 33, 103, 108, 37, 108], col, ink);
    for (var i = 0; i < 7; i++) {
      line(30 + i * 12, 39, 42 + i * 9, 101, laundry ? wood : _steel, 1.2);
    }
    for (var i = 0; i < 6; i++) {
      line(
        28 + i * 2,
        44 + i * 10,
        112 - i * 2,
        44 + i * 10,
        laundry ? _copper : _steel,
        1,
      );
    }
    oval(24, 23, 92, 22, wood, ink);
    oval(31, 27, 78, 13, _darkGlass);
    if (laundry) {
      box(36, 20 - 13 * p, 33, 25, blue, 6, ink);
      box(66, 19 - 8 * p, 35, 25, _pink, 6, ink);
    } else {
      poly([44, 35, 36, 12, 64, 19, 71, 34], paper, ink);
      poly([77, 34, 83, 8, 103, 18, 97, 36], _linen, ink);
    }
  }

  void matDrawing(bool rubber) {
    final col = rubber ? _water : _plum;
    poly([24, 26, 109, 26, 128, 98, 9, 98], col, ink);
    if (rubber) {
      for (var i = 0; i < 6; i++) {
        for (var j = 0; j < 4; j++) {
          dot(29 + j * 23, 37 + i * 10, 2, _steel);
        }
      }
    } else {
      poly([32, 34, 102, 34, 116, 89, 20, 89], _linen, ink);
      for (var i = 0; i < 8; i++) {
        line(15 + i * 15, 98, 12 + i * 15, 106, _plum, 2);
      }
    }
  }

  void blinds(double p, {bool shade = false}) {
    box(21, 11, 98, 101, wood, 4, ink);
    box(27, 17, 86, 89, _water, 2);
    dot(94, 35, 10, gold);
    poly([27, 91, 52, 62, 82, 87, 113, 58, 113, 106, 27, 106], green);
    line(70, 17, 70, 106, paper, 3);
    final h = 86 - 65 * p;
    if (shade) {
      box(28, 18, 84, h, _cream, 2, ink);
      line(28, 18 + h, 112, 18 + h, wood, 3);
      line(70, 18 + h, 70, 29 + h, ink);
      dot(70, 29 + h, 3, wood);
    } else {
      for (var i = 0; i < 9; i++) {
        final y = 19 + i * h / 9;
        box(28, y, 84, h / 9 - 1, _cream, 1, wood);
      }
      line(106, 21, 106, 100, ink, 1.5);
    }
    box(24, 13, 92, 7, wood, 2);
  }

  void bath(String k, double p) {
    switch (k) {
      case 'hamper':
        wovenBin(true, p);
        break;
      case 'wastebasket':
        wovenBin(false, p);
        break;
      case 'bathtub':
        poly([15, 56, 111, 56, 129, 78, 30, 78], _porcelain, ink);
        oval(25, 53, 89, 22, _steel, ink);
        oval(31, 57, 77, 14, p > .03 ? _water : _porcelain);
        poly([15, 57, 30, 78, 129, 78, 121, 104, 34, 104], _porcelain, ink);
        box(36, 104, 8, 7, ink, 2);
        box(111, 104, 8, 7, ink, 2);
        c.drawPath(
          Path()
            ..moveTo(105, 55)
            ..lineTo(105, 31)
            ..quadraticBezierTo(105, 19, 92, 19)
            ..quadraticBezierTo(79, 19, 79, 31),
          stroke(_steel, 6),
        );
        if (p > .03) waterDrops(79, 34, p, count: 3);
        break;
      case 'rubberMat':
        matDrawing(true);
        break;
      case 'bathMat':
        matDrawing(false);
        break;
      case 'drain':
        oval(23, 23, 94, 78, _steel, ink);
        oval(29, 29, 82, 66, _metal, ink);
        for (var i = 0; i < 3; i++) {
          for (var j = 0; j < 3; j++) {
            dot(48 + j * 22, 43 + i * 17, 5, _darkGlass);
          }
        }
        if (p > .03) {
          arc(const Rect.fromLTWH(13, 12, 114, 100), p * 6.28, 3.5, _water, 3);
        }
        break;
      case 'hotWater':
      case 'coldWater':
        tapShape(p, handle: k == 'hotWater' ? red : blue);
        if (k == 'hotWater') {
          steam(39, 56, p);
        } else {
          snowflake(103, 62, 12);
        }
        break;
      case 'faucet':
        tapShape(p);
        break;
      case 'towelRack':
        dot(22, 30, 8, _steel, ink);
        dot(118, 30, 8, _steel, ink);
        line(22, 30, 118, 30, _steel, 7);
        towel(37, 34, 66, 69, teal);
        break;
      case 'tile':
        for (var i = 0; i < 3; i++) {
          for (var j = 0; j < 3; j++) {
            box(
              23 + j * 32,
              12 + i * 32,
              30,
              30,
              i == 1 && j == 1 ? _water : const Color(0xffd7ebe8),
              2,
              _steel,
            );
          }
        }
        break;
      case 'showerhead':
        c.drawPath(
          Path()
            ..moveTo(35, 100)
            ..lineTo(35, 26)
            ..quadraticBezierTo(35, 15, 49, 15)
            ..lineTo(80, 15)
            ..lineTo(91, 28),
          stroke(_steel, 7),
        );
        c.save();
        c.translate(94, 36);
        c.rotate(-.35);
        oval(-23, -13, 46, 21, _metal, ink);
        oval(-22, 0, 44, 11, _darkGlass, ink);
        for (var i = 0; i < 5; i++) {
          dot(-15 + i * 7, 5, 1.5, paper);
        }
        c.restore();
        if (p > .03) {
          for (var i = 0; i < 5; i++) {
            waterDrops(72 + i * 10, 48, p, count: 4);
          }
        }
        break;
      case 'blinds':
        blinds(p);
        break;
      case 'bathTowel':
        towel(32, 13, 76, 96, blue);
        break;
      case 'handTowel':
        towel(45, 24, 50, 72, teal);
        break;
      case 'washcloth':
        towel(42, 34, 56, 50, _pink);
        break;
      case 'medicineCabinet':
        box(20, 12, 100, 98, _metal, 5, ink);
        box(27, 20, 86, 81, _porcelain, 3, ink);
        for (var i = 0; i < 3; i++) {
          line(30, 46 + i * 22, 110, 46 + i * 22, _steel, 2);
          box(34 + i * 20, 27 + i * 22, 16, 17, [teal, gold, blue][i], 3, ink);
        }
        if (p < .03) {
          box(28, 21, 84, 80, const Color(0xffb5d9e5), 3, ink);
          line(34, 91, 99, 29, Colors.white, 5);
          box(103, 53, 4, 20, ink, 2);
        } else {
          poly(
            [111, 21, 111 - 32 * (1 - p), 26, 111 - 32 * (1 - p), 96, 111, 101],
            const Color(0xffb5d9e5),
            ink,
          );
        }
        break;
      case 'toothbrush':
        c.save();
        c.translate(70, 60);
        c.rotate(.45);
        box(-6, -17, 12, 64, teal, 6, ink);
        box(-9, -48, 18, 32, blue, 5, ink);
        for (var i = 0; i < 5; i++) {
          line(7, -44 + i * 6, 19, -44 + i * 6, paper, 3);
        }
        c.restore();
        break;
      case 'brushHolder':
        box(38, 48, 64, 59, _water, 9, ink);
        oval(38, 42, 64, 15, _steel, ink);
        for (var i = 0; i < 3; i++) {
          final x = 47.0 + i * 17;
          box(x, 15 + i * 5, 9, 52, [red, teal, purple][i], 4, ink);
          box(x - 2, 11 + i * 5, 13, 16, paper, 2, ink);
        }
        break;
      case 'sink':
        kitchen('sink', p);
        break;
      case 'soap':
      case 'soapDish':
        if (k == 'soapDish') {
          oval(20, 43, 100, 57, _metal, ink);
          oval(27, 47, 86, 44, _porcelain, ink);
          for (var i = 0; i < 6; i++) {
            line(38 + i * 12, 74, 38 + i * 12, 85, _steel, 1.8);
          }
        }
        box(38, 42, 64, 36, _pink, 13, ink);
        shine(45, 48, 32, 5);
        if (p > .03) {
          for (var i = 0; i < 5; i++) {
            dot(
              30 + i * 19,
              28 + (i % 2) * 7 - p * 6,
              6,
              const Color(0x6699d4eb),
              _water,
            );
          }
        }
        break;
      case 'scale':
        box(18, 27, 104, 72, _metal, 10, ink);
        box(26, 35, 88, 56, _darkGlass, 6);
        box(49, 37, 42, 20, _porcelain, 3, ink);
        text(p > .03 ? '65.0' : '0.0', 55, 39, 12, ink);
        for (var i = 0; i < 5; i++) {
          line(29, 64 + i * 4, 111, 64 + i * 4, _steel, 1.3);
        }
        break;
    }
  }

  void mirrorArt() {
    oval(27, 9, 86, 104, wood, ink);
    oval(34, 16, 72, 90, const Color(0xffb5d9e5), ink);
    line(45, 87, 89, 32, Colors.white, 5);
    line(57, 92, 101, 37, const Color(0xffe1f0f5), 3);
  }

  void bedBase({String layer = 'bed', double p = 0}) {
    // Isometric cutaway: separate frame, spring, mattress and fabric layers.
    final showAll = layer == 'bed', frame = showAll || layer == 'bedFrame';
    if (showAll || layer == 'headboard') {
      box(22, 13, 86, 51, wood, 7, ink);
      for (var i = 0; i < 4; i++) {
        box(30 + i * 19, 21, 14, 32, _cream, 3, ink);
      }
    }
    if (layer == 'headboard') {
      box(22, 54, 7, 38, wood, 3, ink);
      box(101, 54, 7, 38, wood, 3, ink);
      return;
    }
    if (frame) {
      poly([19, 52, 92, 39, 126, 73, 48, 87], wood, ink);
      poly([48, 87, 126, 73, 126, 83, 48, 98], _copper, ink);
      line(23, 60, 23, 88, wood, 6);
      line(50, 96, 50, 111, wood, 6);
      line(123, 82, 123, 104, wood, 6);
    }
    if (layer == 'bedFrame') {
      for (var i = 0; i < 5; i++) {
        line(28 + i * 13, 52 - i * 2, 54 + i * 13, 83 - i * 2, _cream, 3);
      }
      return;
    }
    if (showAll || layer == 'boxSpring') {
      poly([19, 47, 92, 34, 126, 68, 48, 82], _linen, ink);
      poly([48, 82, 126, 68, 126, 81, 48, 95], _steel, ink);
      for (var i = 0; i < 7; i++) {
        line(52 + i * 10, 84 - i * 1.8, 52 + i * 10, 91 - i * 1.8, paper, 1.2);
      }
    }
    if (layer == 'boxSpring') return;
    if (showAll ||
        layer == 'mattress' ||
        layer == 'fittedSheet' ||
        layer == 'dustRuffle') {
      final col = layer == 'fittedSheet' ? _water : _porcelain;
      poly([19, 37, 92, 24, 126, 58, 48, 72], col, ink);
      poly([48, 72, 126, 58, 126, 70, 48, 84], _linen, ink);
      for (var i = 0; i < 4; i++) {
        for (var j = 0; j < 3; j++) {
          dot(37 + i * 17 + j * 7, 40 - i * 2 + j * 7, 1.2, _steel);
        }
      }
      if (layer == 'dustRuffle') {
        poly([48, 72, 126, 58, 126, 93, 48, 108], _plum, ink);
        for (var i = 0; i < 8; i++) {
          line(
            53 + i * 9,
            73 - i * 1.6,
            53 + i * 9,
            102 - i * 1.6,
            _linen,
            1.3,
          );
        }
      }
    }
    if (showAll) {
      final fold = 15 * p;
      poly([29 + fold, 44, 92, 33, 120, 59, 48, 73], _plum, ink);
      poly([29 + fold, 44, 43 + fold, 41, 62, 63, 48, 73], _pink, ink);
      poly([24, 34, 53, 28, 65, 39, 35, 45], _porcelain, ink);
    }
  }

  void foldedFabric(String k, double p) {
    final col = switch (k) {
      'blanket' => teal,
      'bedspread' => _plum,
      'flatSheet' => _porcelain,
      _ => _pink,
    };
    final lift = p * 10;
    poly([24, 38 - lift, 99, 24, 121, 69, 45, 85], col, ink);
    poly([45, 85, 121, 69, 121, 79, 45, 96], Color.lerp(col, ink, .2)!, ink);
    poly(
      [24, 38 - lift, 45, 85, 45, 96, 24, 49 - lift],
      Color.lerp(col, ink, .12)!,
      ink,
    );
    if (k == 'bedspread') {
      for (var i = 0; i < 5; i++) {
        for (var j = 0; j < 3; j++) {
          dot(43 + i * 13 + j * 3, 46 - i * 2 + j * 8, 2, gold);
        }
      }
    } else if (k == 'blanket') {
      for (var i = 0; i < 4; i++) {
        line(33 + i * 12, 42 - i * 2, 52 + i * 12, 79 - i * 2, _cream, 1.4);
      }
    } else {
      line(31, 43 - lift, 101, 30, _steel, 1);
      line(48, 82, 116, 68, _steel, 1);
    }
  }

  void bedroom(String k, double p) {
    switch (k) {
      case 'mirror':
        mirrorArt();
        break;
      case 'drawer':
        kitchen('drawer', p);
        break;
      case 'closet':
        box(18, 10, 104, 101, wood, 4, ink);
        box(24, 16, 92, 89, _darkGlass, 2, ink);
        line(28, 33, 111, 33, _metal, 4);
        for (var i = 0; i < 3; i++) {
          final x = 34.0 + i * 24;
          poly(
            [
              x,
              40,
              x + 9,
              34,
              x + 18,
              40,
              x + 22,
              55,
              x + 16,
              57,
              x + 16,
              90,
              x + 2,
              90,
              x + 2,
              57,
              x - 4,
              55,
            ],
            [teal, red, _plum][i],
            ink,
          );
        }
        if (p < .03) {
          box(24, 16, 44, 89, _cream, 3, ink);
          box(72, 16, 44, 89, _cream, 3, ink);
          line(60, 50, 60, 70, ink, 4);
          line(80, 50, 80, 70, ink, 4);
        } else {
          poly(
            [24, 16, 24 + 21 * (1 - p), 24, 24 + 21 * (1 - p), 97, 24, 105],
            _cream,
            ink,
          );
        }
        break;
      case 'curtains':
        living('drapes', p);
        break;
      case 'windowShade':
        blinds(p, shade: true);
        break;
      case 'photograph':
        box(19, 15, 102, 90, wood, 5, ink);
        box(26, 22, 88, 76, _cream, 3);
        box(32, 28, 76, 64, const Color(0xffb5d9e5), 2);
        dot(85, 43, 10, gold);
        poly([32, 83, 55, 48, 73, 73, 92, 52, 108, 83, 108, 92, 32, 92], green);
        break;
      case 'bed':
      case 'headboard':
      case 'mattress':
      case 'boxSpring':
      case 'bedFrame':
      case 'fittedSheet':
      case 'dustRuffle':
        bedBase(layer: k, p: p);
        break;
      case 'pillow':
        living('pillow', p);
        break;
      case 'pillowcase':
        box(27, 32, 86, 58, _linen, 9, ink);
        line(92, 34, 92, 88, _plum, 3);
        poly([93, 35, 111, 42, 111, 82, 93, 89], _porcelain, ink);
        if (p > .03) oval(87, 39, 25 * p, 45, _pink, ink);
        break;
      case 'bedspread':
      case 'blanket':
      case 'flatSheet':
        foldedFabric(k, p);
        break;
      case 'clockRadio':
        box(20, 38, 100, 52, _darkGlass, 7, ink);
        box(28, 47, 62, 31, ink, 4);
        text(p > .03 ? '07:01' : '07:00', 35, 51, 18, const Color(0xffb0efb8));
        for (var i = 0; i < 4; i++) {
          line(98, 49 + i * 7, 112, 49 + i * 7, _steel, 2);
        }
        box(53, 32, 33, 8, _metal, 3, ink);
        break;
      case 'lamp':
      case 'lampshade':
        if (p > .03) {
          poly([48, 43, 92, 43, 125, 106, 15, 106], const Color(0x55f1cd60));
        }
        if (k == 'lamp') {
          oval(41, 96, 58, 13, wood, ink);
          line(70, 48, 70, 97, _copper, 6);
          oval(58, 64, 24, 28, _plum, ink);
        }
        poly([50, 15, 90, 15, 108, 54, 32, 54], p > .03 ? gold : _cream, ink);
        oval(32, 48, 76, 10, p > .03 ? gold : _linen, ink);
        for (var i = 0; i < 5; i++) {
          line(52 + i * 9, 18, 41 + i * 14, 48, wood, 1);
        }
        break;
      case 'lightSwitch':
        box(43, 14, 54, 92, _porcelain, 7, ink);
        dot(70, 23, 2, _steel);
        dot(70, 97, 2, _steel);
        box(56, 41, 28, 39, _metal, 4, ink);
        poly(
          [59, 44, 81, 44, 81, p > .03 ? 61 : 77, 59, p > .03 ? 61 : 77],
          p > .03 ? gold : paper,
          ink,
        );
        if (p > .03)
          for (var i = 0; i < 4; i++) {
            line(104, 35 + i * 15, 117, 29 + i * 18, gold, 2);
          }
        break;
      case 'outlet':
        box(38, 13, 64, 94, _porcelain, 7, ink);
        for (var i = 0; i < 2; i++) {
          oval(47, 21 + i * 43, 46, 36, _linen, ink);
          box(59, 30 + i * 43, 4, 10, ink, 1);
          box(77, 30 + i * 43, 4, 10, ink, 1);
          dot(70, 47 + i * 43, 3, ink);
        }
        break;
      case 'nightTable':
        box(29, 34, 82, 64, wood, 4, ink);
        box(24, 28, 92, 10, _cream, 3, ink);
        box(36, 43, 68, 20, _cream, 3, ink);
        dot(70, 53, 3, ink);
        box(36, 68, 68, 24, _darkGlass, 3);
        line(35, 97, 35, 109, wood, 6);
        line(105, 97, 105, 109, wood, 6);
        break;
      case 'rug':
        matDrawing(false);
        break;
      case 'floor':
        poly([14, 23, 108, 23, 132, 102, 8, 102], _cream, ink);
        for (var i = 0; i < 6; i++) {
          line(13, 30 + i * 12, 129, 30 + i * 12, wood, 1.2);
        }
        for (var i = 0; i < 5; i++) {
          line(20 + i * 18, 24, 12 + i * 24, 102, _copper, 1.5);
        }
        break;
    }
  }
}

void _paintBedBath(_D d, Word w, double phase) {
  final p = phase.clamp(0.0, 1.0).toDouble(),
      bath = bathArt[w.id],
      bed = bedroomArt[w.id];
  if (bath != null) {
    d.bath(bath, p);
  } else if (bed != null) {
    d.bedroom(bed, p);
  }
}

const bathroomNodes = <VectorNode>[
  VectorNode('t031_010', Rect.fromLTWH(26, 22, 163, 157)),
  VectorNode('t031_019', Rect.fromLTWH(529, 17, 247, 157)),
  VectorNode('t031_011', Rect.fromLTWH(229, 15, 207, 142)),
  VectorNode('t031_08', Rect.fromLTWH(234, 171, 200, 118)),
  VectorNode('t031_02', Rect.fromLTWH(17, 193, 212, 181)),
  VectorNode('t031_022', Rect.fromLTWH(517, 186, 261, 165)),
  VectorNode('t031_01', Rect.fromLTWH(24, 385, 183, 104)),
  VectorNode('t031_026', Rect.fromLTWH(251, 367, 198, 120)),
  VectorNode('t031_025', Rect.fromLTWH(597, 365, 168, 122)),
];
const bedroomNodes = <VectorNode>[
  VectorNode('t032_01', Rect.fromLTWH(15, 17, 171, 164)),
  VectorNode('t032_04', Rect.fromLTWH(201, 17, 165, 223)),
  VectorNode('t032_05', Rect.fromLTWH(382, 17, 193, 152)),
  VectorNode('t032_07', Rect.fromLTWH(597, 17, 184, 145)),
  VectorNode('t032_08', Rect.fromLTWH(257, 245, 313, 236)),
  VectorNode('t032_021', Rect.fromLTWH(586, 310, 193, 175)),
  VectorNode('t032_017', Rect.fromLTWH(600, 174, 173, 128)),
  VectorNode('t032_016', Rect.fromLTWH(20, 194, 174, 111)),
  VectorNode('t032_03', Rect.fromLTWH(17, 318, 211, 163)),
];

class _BedBathBackground extends CustomPainter {
  final bool bath;
  const _BedBathBackground(this.bath);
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
      bath ? const Color(0xffe7f2ef) : const Color(0xffe9e0f0),
      0,
    );
    d.box(
      0,
      bath ? 316 : 240,
      800,
      bath ? 184 : 260,
      bath ? const Color(0xffd1e0e4) : const Color(0xffd9ba95),
      0,
    );
    if (bath) {
      for (var i = 0; i < 12; i++) {
        for (var j = 0; j < 5; j++) {
          d.box(i * 67, j * 63, 65, 61, const Color(0xffd7ebe8), 2);
        }
      }
      d.box(516, 326, 259, 15, _cream, 3);
      d.box(533, 340, 221, 49, wood, 4, ink);
      d.line(644, 343, 644, 384, _cream, 2);
      d.box(602, 353, 20, 4, ink, 2);
      d.box(671, 353, 20, 4, ink, 2);
    } else {
      d.box(0, 235, 800, 8, wood, 0);
      d.oval(224, 343, 391, 146, const Color(0xffc5afd6));
      d.oval(242, 358, 355, 119, _linen);
      d.box(15, 305, 202, 13, wood, 3);
      d.box(587, 301, 191, 10, wood, 3);
    }
    for (var i = 0; i < 6; i++) {
      d.line(0, 322 + i * 32, 800, 322 + i * 32, bath ? _steel : wood, 1);
    }
    if (bath) {
      for (var i = 0; i < 9; i++) {
        d.line(400 + (i - 4) * 53, 316, (i - 1) * 116, 500, _steel, 1);
      }
    }
    c.restore();
  }

  @override
  bool shouldRepaint(covariant _BedBathBackground old) => old.bath != bath;
}

class BedBathLab extends StatefulWidget {
  final Word word;
  const BedBathLab({super.key, required this.word});
  @override
  State<BedBathLab> createState() => _BedBathLabState();
}

class _BedBathLabState extends State<BedBathLab> {
  double phase = 0;
  @override
  void didUpdateWidget(covariant BedBathLab old) {
    super.didUpdateWidget(old);
    if (old.word.id != widget.word.id) phase = 0;
  }

  @override
  Widget build(BuildContext context) {
    final k = bathArt[widget.word.id] ?? bedroomArt[widget.word.id];
    final action = switch (k) {
      'bathtub' => 'Fill / empty tub',
      'faucet' ||
      'sink' ||
      'showerhead' ||
      'hotWater' ||
      'coldWater' => 'Water on / off',
      'blinds' || 'windowShade' || 'curtains' => 'Open / close window covering',
      'medicineCabinet' || 'closet' || 'drawer' => 'Open / close',
      'lamp' || 'lampshade' || 'lightSwitch' => 'Light on / off',
      'bed' => 'Fold / unfold bedding',
      'bedspread' || 'blanket' || 'flatSheet' => 'Lift / lower fabric',
      'pillowcase' => 'Insert / remove pillow',
      'hamper' => 'Lift / lower laundry',
      'soap' || 'soapDish' => 'Show / hide bubbles',
      'drain' => 'Show / hide water motion',
      'scale' => 'Change scale reading',
      'clockRadio' => 'Advance / reset clock',
      _ => null,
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
        if (action != null) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const ValueKey('bedbath-action'),
            onPressed: () => setState(() => phase = phase == 0 ? 1.0 : 0.0),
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
