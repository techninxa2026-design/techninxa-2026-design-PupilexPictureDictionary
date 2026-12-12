part of 'vector_art.dart';

/// Page 59: t045_03 is truncated ("plastic storage") in the local pack.
/// Do not silently assign a different label or ship source-book images.
const utensilArt = <String, String>{
  't045_01': 'canOpener',
  't045_02': 'grater',
  't045_04': 'steamer',
  't045_05': 'fryingPan',
  't045_06': 'pot',
  't045_07': 'ladle',
  't045_08': 'doubleBoiler',
  't045_09': 'woodenSpoon',
  't045_010': 'garlicPress',
  't045_011': 'casseroleDish',
  't045_012': 'carvingKnife',
  't045_013': 'roastingPan',
  't045_014': 'roastingRack',
  't045_015': 'vegetablePeeler',
  't045_016': 'paringKnife',
  't045_017': 'colander',
  't045_018': 'kitchenTimer',
  't045_019': 'spatula',
  't045_020': 'eggbeater',
  't045_021': 'whisk',
  't045_022': 'strainer',
  't045_023': 'tongs',
  't045_024': 'lid',
  't045_025': 'saucepan',
  't045_026': 'cakePan',
  't045_027': 'cookieSheet',
  't045_028': 'piePan',
  't045_029': 'potHolders',
  't045_030': 'rollingPin',
  't045_031': 'mixingBowl',
};
const meatArt = <String, String>{
  't039_01': 'roastBeef',
  't039_02': 'steak',
  't039_03': 'stewingBeef',
  't039_04': 'groundBeef',
  't039_05': 'beefRibs',
  't039_06': 'vealCutlets',
  't039_07': 'liver',
  't039_08': 'tripe',
  't039_09': 'ham',
  't039_010': 'porkChops',
  't039_011': 'bacon',
  't039_012': 'sausage',
  't039_013': 'lambShanks',
  't039_014': 'legOfLamb',
  't039_015': 'lambChops',
  't039_016': 'chicken',
  't039_017': 'turkey',
  't039_018': 'duck',
  't039_019': 'breasts',
  't039_020': 'wings',
  't039_021': 'thighs',
  't039_022': 'drumsticks',
  't039_023': 'gizzards',
  't039_024': 'rawChicken',
  't039_025': 'cookedChicken',
};
bool hasKitchenToolsArt(Word w) =>
    utensilArt.containsKey(w.id) || meatArt.containsKey(w.id);
const _rawMeat = Color(0xffbd6760),
    _meatEdge = Color(0xff88463e),
    _fat = Color(0xfff4d5b2),
    _poultrySkin = Color(0xffe9c19c),
    _roastSkin = Color(0xffb97338),
    _pork = Color(0xffdd9990);

extension _KitchenToolsDraw on _D {
  void meshBowl(double x, double y, double w, double h, {bool mesh = false}) {
    path(
      Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(x + 3, y + h, x + w / 2, y + h)
        ..quadraticBezierTo(x + w - 3, y + h, x + w, y)
        ..close(),
      _metal,
      ink,
    );
    oval(x, y - 12, w, 27, _steel, ink);
    oval(x + 5, y - 7, w - 10, 17, _darkGlass);
    for (var row = 0; row < 3; row++) {
      for (var col = 0; col < 6; col++) {
        dot(x + w * .19 + col * w * .12, y + 15 + row * 8, 1.5, ink);
      }
    }
    if (mesh) {
      c.save();
      c.clipPath(
        Path()
          ..moveTo(x, y)
          ..quadraticBezierTo(x + 3, y + h, x + w / 2, y + h)
          ..quadraticBezierTo(x + w - 3, y + h, x + w, y)
          ..close(),
      );
      for (var i = -5; i < 12; i++) {
        line(x + i * 8, y, x + i * 8 + h, y + h, _steel, 1);
        line(x + i * 8, y, x + i * 8 - h, y + h, _steel, 1);
      }
      c.restore();
    }
  }

  void kitchenPot(
    double p, {
    bool sauce = false,
    bool stacked = false,
    bool steamOnly = false,
  }) {
    if (steamOnly) {
      meshBowl(24, 53, 92, 48);
      for (var i = 0; i < 5; i++) {
        line(36 + i * 15, 43, 42 + i * 15, 51, _steel, 2);
      }
    } else {
      box(28, 43, 84, 60, _metal, 9, ink);
      oval(28, 32, 84, 25, _steel, ink);
      oval(34, 37, 72, 15, _darkGlass);
      if (stacked) {
        box(31, 19, 78, 45, _metal, 5, ink);
        oval(31, 11, 78, 17, _steel, ink);
        oval(36, 15, 68, 10, _darkGlass);
        line(31, 57, 109, 57, ink, 2);
      }
      if (sauce) {
        line(109, 60, 134, 32, ink, 8);
        line(109, 60, 134, 32, wood, 4);
      } else {
        box(15, 53, 15, 10, ink, 3);
        box(111, 53, 15, 10, ink, 3);
      }
    }
    if (p > .03) {
      steam(53, 24, p);
    } else if (!steamOnly) {
      oval(26, 32, 88, 18, _metal, ink);
      box(59, 25, 22, 9, ink, 4);
    }
  }

  void cutleryTool(String k, double p) {
    c.save();
    c.translate(70, 60);
    c.rotate(-.45);
    final wooden = k == 'woodenSpoon', ladle = k == 'ladle';
    box(-5, -48, 10, 64, wooden ? wood : _steel, 4, ink);
    if (wooden || ladle) {
      oval(-19, 9, 38, 38, wooden ? _cream : _metal, ink);
      oval(-12, 14, 24, 25, wooden ? wood : _steel);
    } else if (k == 'spatula') {
      box(-19, 9, 38, 39, teal, 4, ink);
      for (var i = 0; i < 3; i++) {
        box(-11 + i * 9, 17, 4, 23, _darkGlass, 2);
      }
    } else if (k == 'whisk' || k == 'eggbeater') {
      if (k == 'eggbeater') {
        dot(0, -25, 15, _metal, ink);
        dot(0, -25, 8, _steel, ink);
        line(0, -25, 18 + 5 * math.sin(p * math.pi * 2), -25, ink, 4);
        dot(20 + 5 * math.sin(p * math.pi * 2), -25, 5, wood, ink);
      }
      for (var i = 0; i < 4; i++) {
        final w = 9.0 + i * 7;
        arc(Rect.fromLTWH(-w / 2, 5, w, 46), 0, 6.25, _steel, 1.8);
      }
      if (p > .03) line(-10, 35, 10, 35 + p * 5, _steel, 2);
    } else if (k == 'vegetablePeeler') {
      poly([-5, 4, -18, 15, -18, 42, 18, 42, 18, 15, 5, 4], _metal, ink);
      box(-12, 28, 24, 6, ink, 2);
      line(-12, 24, 12, 24, _steel, 4);
    } else {
      final small = k == 'paringKnife', len = small ? 28.0 : 53.0;
      box(-7, -47, 14, 41, ink, 4);
      path(
        Path()
          ..moveTo(-7, -6)
          ..lineTo(12, -6)
          ..quadraticBezierTo(15, len - 9, -7, len)
          ..close(),
        _metal,
        ink,
      );
      line(-3, 0, -3, len - 8, Colors.white, 1.3);
    }
    c.restore();
  }

  void bakingTin(String k, double p) {
    if (k == 'cakePan' || k == 'piePan') {
      final pie = k == 'piePan';
      path(
        Path()
          ..moveTo(17, 50)
          ..quadraticBezierTo(20, 100, 70, 102)
          ..quadraticBezierTo(120, 100, 123, 50)
          ..close(),
        _metal,
        ink,
      );
      oval(17, 30, 106, 48, _steel, ink);
      oval(24, 36, 92, 36, _darkGlass, ink);
      if (pie)
        for (var i = 0; i < 12; i++) {
          dot(25 + i * 8, 55 + 10 * math.sin(i * .27), 2, _metal);
        }
      if (p > .03) {
        oval(29, 40, 82, 28, pie ? _cream : gold, wood);
      }
      return;
    }
    final rack = k == 'roastingRack';
    poly([14, 36, 107, 24, 128, 76, 34, 91], _metal, ink);
    poly([22, 41, 102, 31, 119, 72, 38, 83], _darkGlass, ink);
    if (rack) {
      for (var i = 0; i < 8; i++) {
        line(25 + i * 11, 40 - i * 1.4, 42 + i * 10, 82 - i * 1.4, _steel, 2.5);
      }
      line(22, 46, 111, 34, _metal, 3);
      line(38, 79, 119, 68, _metal, 3);
      line(38, 85, 38, 96, ink, 3);
      line(119, 76, 119, 87, ink, 3);
    } else if (k == 'cookieSheet' && p > .03) {
      for (var row = 0; row < 2; row++) {
        for (var col = 0; col < 3; col++) {
          oval(
            36 + col * 23 + row * 7,
            44 + row * 15 - col * 3,
            18,
            12,
            _copper,
            ink,
          );
        }
      }
    } else {
      poly([34, 91, 128, 76, 128, 86, 34, 102], _steel, ink);
      poly([14, 36, 34, 91, 34, 102, 14, 46], _steel, ink);
      if (k == 'roastingPan') {
        box(6, 55, 19, 8, ink, 3);
        box(118, 49, 19, 8, ink, 3);
      }
    }
  }

  void utensils(String k, double motion) {
    final p = motion.clamp(0.0, 1.0).toDouble();
    switch (k) {
      case 'canOpener':
        box(25, 47, 55, 57, _metal, 4, ink);
        oval(25, 39, 55, 17, _steel, ink);
        box(31, 59, 43, 26, teal, 2);
        c.save();
        c.translate(77, 43);
        c.rotate(.35 * p);
        dot(0, 0, 12, _metal, ink);
        dot(0, 0, 7, _steel, ink);
        line(4, -7, 41, -23, ink, 8);
        line(4, 6, 41, 21, ink, 8);
        dot(0, 0, 3, ink);
        c.restore();
        if (p > .03) oval(28, 32 - 13 * p, 49, 14, _metal, ink);
        break;
      case 'grater':
        poly([42, 20, 98, 20, 114, 104, 26, 104], _metal, ink);
        poly([98, 20, 111, 33, 126, 104, 114, 104], _steel, ink);
        box(54, 9, 32, 12, ink, 3);
        for (var i = 0; i < 7; i++) {
          for (var j = 0; j < 4; j++) {
            oval(46 + j * 13 - i * .6, 30 + i * 10, 5, 4, _darkGlass);
          }
        }
        if (p > .03) {
          poly(
            [
              48,
              40 + 20 * p,
              82,
              35 + 20 * p,
              99,
              52 + 20 * p,
              65,
              59 + 20 * p,
            ],
            gold,
            wood,
          );
        }
        break;
      case 'steamer':
        kitchenPot(p, steamOnly: true);
        break;
      case 'fryingPan':
        prepPan(p, eggs: p > .05);
        break;
      case 'pot':
        kitchenPot(p);
        break;
      case 'doubleBoiler':
        kitchenPot(p, stacked: true);
        break;
      case 'saucepan':
        kitchenPot(p, sauce: true);
        break;
      case 'ladle':
      case 'woodenSpoon':
      case 'carvingKnife':
      case 'paringKnife':
      case 'vegetablePeeler':
      case 'spatula':
      case 'eggbeater':
      case 'whisk':
        cutleryTool(k, p);
        break;
      case 'garlicPress':
        box(23, 44, 37, 37, _metal, 4, ink);
        box(28, 48, 27, 24, _steel, 3, ink);
        for (var i = 0; i < 6; i++) {
          dot(32 + i % 3 * 8, 55 + i ~/ 3 * 8, 1.8, ink);
        }
        line(55, 48, 123, 25 + 22 * p, _steel, 10);
        line(55, 77, 123, 93 - 25 * p, _steel, 10);
        dot(58, 61, 7, _metal, ink);
        if (p > .03)
          for (var i = 0; i < 5; i++) {
            line(29 + i * 6, 78, 29 + i * 6, 90, _cream, 2);
          }
        break;
      case 'casseroleDish':
        box(21, 46, 98, 54, _porcelain, 11, ink);
        oval(21, 35, 98, 27, _steel, ink);
        box(10, 54, 16, 10, _metal, 4, ink);
        box(114, 54, 16, 10, _metal, 4, ink);
        oval(20, 32 - 16 * p, 100, 23, _metal, ink);
        box(58, 24 - 16 * p, 24, 10, ink, 4);
        if (p > .1) steam(53, 35, p);
        break;
      case 'roastingPan':
      case 'roastingRack':
      case 'cakePan':
      case 'cookieSheet':
      case 'piePan':
        bakingTin(k, p);
        break;
      case 'colander':
        meshBowl(23, 51, 94, 52);
        box(9, 49, 17, 8, _steel, 3, ink);
        box(114, 49, 17, 8, _steel, 3, ink);
        box(47, 100, 46, 8, _steel, 4, ink);
        if (p > .03) waterDrops(70, 92, p, count: 2);
        break;
      case 'strainer':
        meshBowl(20, 43, 82, 45, mesh: true);
        line(98, 45, 132, 17, _steel, 8);
        line(98, 45, 132, 17, wood, 4);
        if (p > .03) waterDrops(60, 82, p, count: 2);
        break;
      case 'kitchenTimer':
        dot(70, 60, 47, _metal, ink);
        dot(70, 60, 39, _porcelain, ink);
        for (var i = 0; i < 12; i++) {
          final a = i * math.pi / 6;
          line(
            70 + 30 * math.sin(a),
            60 - 30 * math.cos(a),
            70 + 35 * math.sin(a),
            60 - 35 * math.cos(a),
            ink,
            1.8,
          );
        }
        final a = p * math.pi * 2;
        line(70, 60, 70 + 28 * math.sin(a), 60 - 28 * math.cos(a), red, 4);
        dot(70, 60, 6, ink);
        break;
      case 'tongs':
        c.save();
        c.translate(70, 18);
        for (final side in [-1, 1]) {
          c.save();
          c.rotate(side * (.18 + .3 * (1 - p)));
          line(0, 3, 0, 70, _steel, 7);
          for (var i = 0; i < 3; i++) {
            oval(-7, 70 + i * 6, 14, 9, _metal, ink);
          }
          c.restore();
        }
        dot(0, 0, 7, ink);
        c.restore();
        break;
      case 'lid':
        oval(15, 39, 110, 58, _metal, ink);
        oval(22, 45, 96, 46, _steel, ink);
        oval(31, 49, 78, 37, const Color(0xffc5e0e6), ink);
        box(58, 38 - 12 * p, 24, 18, ink, 6);
        shine(38, 53, 30, 7);
        break;
      case 'potHolders':
        for (var i = 0; i < 2; i++) {
          c.save();
          c.translate(45.0 + i * 48, 58.0 + i * 10);
          c.rotate(-.25 + i * .45);
          box(-25, -30, 50, 63, i == 0 ? red : teal, 7, ink);
          for (var j = 0; j < 4; j++) {
            line(-21, -23 + j * 14, 21, -23 + j * 14, _cream, 1.4);
            line(-18 + j * 12, -26, -18 + j * 12, 28, _cream, 1.4);
          }
          arc(const Rect.fromLTWH(-7, -42, 14, 15), math.pi, math.pi, ink, 3);
          c.restore();
        }
        break;
      case 'rollingPin':
        c.save();
        c.translate(70, 60);
        c.rotate(-.35 + .25 * p);
        box(-57, -5, 114, 10, wood, 4, ink);
        box(-39, -17, 78, 34, _cream, 9, ink);
        oval(-43, -17, 12, 34, wood, ink);
        oval(31, -17, 12, 34, wood, ink);
        line(-26, -9, 25, -9, paper, 3);
        c.restore();
        break;
      case 'mixingBowl':
        prepBowl(p);
        break;
    }
  }

  void meatTray() {
    box(7, 21, 126, 88, _porcelain, 9, _steel);
    box(12, 26, 116, 78, _linen, 7);
  }

  void cutMeat(
    double x,
    double y,
    double w,
    double h,
    Color col, {
    bool rim = true,
    bool bone = false,
  }) {
    final shape = Path()
      ..moveTo(x + w * .1, y + h * .15)
      ..cubicTo(
        x + w * .5,
        y - h * .1,
        x + w * .92,
        y + h * .05,
        x + w,
        y + h * .45,
      )
      ..quadraticBezierTo(x + w * .9, y + h, x + w * .5, y + h)
      ..quadraticBezierTo(x - w * .1, y + h * .92, x + w * .1, y + h * .15)
      ..close();
    path(shape, rim ? _fat : col, _meatEdge);
    c.save();
    c.translate(x + w / 2, y + h / 2);
    c.scale(.81);
    c.translate(-x - w / 2, -y - h / 2);
    path(shape, col);
    c.restore();
    if (bone) {
      oval(x + w * .68, y + h * .19, w * .16, h * .36, _fat, _meatEdge);
      oval(x + w * .71, y + h * .27, w * .1, h * .17, _pork);
    } else {
      line(x + w * .23, y + h * .32, x + w * .44, y + h * .64, _fat, 1.4);
      line(x + w * .44, y + h * .64, x + w * .68, y + h * .37, _fat, 1.3);
    }
  }

  void wholeBird(String k, double p) {
    final cooked = k == 'cookedChicken',
        col = cooked ? _roastSkin : _poultrySkin;
    final duck = k == 'duck', turkey = k == 'turkey';
    if (cooked) {
      dish(12, 26, 116, 83);
    } else {
      meatTray();
    }
    oval(
      32,
      32,
      duck
          ? 73
          : turkey
          ? 90
          : 81,
      duck ? 57 : 65,
      col,
      _meatEdge,
    );
    for (var i = 0; i < 2; i++) {
      final x = 42.0 + i * 55;
      path(
        Path()
          ..moveTo(x, 57)
          ..quadraticBezierTo(x - 24, 53, x - 16, 79)
          ..quadraticBezierTo(x - 13, 95, x + 12, 89)
          ..quadraticBezierTo(x + 27, 77, x, 57)
          ..close(),
        col,
        _meatEdge,
      );
      line(x - 9, 84, x - 16, 94, _fat, 5);
      dot(x - 17, 95, 4, _fat, _meatEdge);
    }
    arc(const Rect.fromLTWH(44, 40, 41, 45), -.8, 3.4, _meatEdge, 2);
    if (turkey) {
      oval(38, 35, 51, 45, _fat);
      line(33, 45, 28, 29, _poultrySkin, 8);
    }
    if (duck) {
      oval(48, 35, 58, 28, _fat);
      line(100, 48, 117, 39, col, 8);
    }
    shine(49, 38, 25, 8);
    if (cooked) {
      for (var i = 0; i < 9; i++) {
        dot(43 + i * 7, 51 + i % 3 * 9, 1.8, _meatEdge);
      }
      if (p > .03) steam(55, 20, p);
    }
  }

  void meat(String k, double p) {
    if (const {
      'chicken',
      'turkey',
      'duck',
      'rawChicken',
      'cookedChicken',
    }.contains(k)) {
      wholeBird(k, p);
      return;
    }
    meatTray();
    switch (k) {
      case 'roastBeef':
      case 'ham':
      case 'legOfLamb':
        final col = k == 'ham' ? _pork : _rawMeat;
        oval(22, 34, 92, 61, k == 'ham' ? _copper : _meatEdge, ink);
        cutMeat(28, 39, 62, 53, col, bone: k == 'legOfLamb');
        if (k == 'legOfLamb') {
          line(95, 51, 123, 36, _fat, 11);
          dot(121, 35, 7, _fat, _meatEdge);
        } else {
          for (var i = 0; i < 3; i++) {
            cutMeat(67.0 + i * 9, 53.0 + i * 7, 41, 30, col);
          }
        }
        break;
      case 'steak':
        cutMeat(19, 35, 101, 59, _rawMeat, bone: true);
        line(55, 54, 72, 75, _fat, 3);
        break;
      case 'stewingBeef':
        for (var i = 0; i < 8; i++) {
          final x = 19.0 + i % 4 * 27, y = 37.0 + i ~/ 4 * 30;
          poly(
            [
              x,
              y + 7,
              x + 15,
              y,
              x + 26,
              y + 12,
              x + 19,
              y + 26,
              x + 3,
              y + 23,
            ],
            _rawMeat,
            _meatEdge,
          );
          line(x + 3, y + 9, x + 16, y + 4, _fat, 2);
        }
        break;
      case 'groundBeef':
        for (var i = 0; i < 2; i++) {
          oval(18 + i * 56, 36, 51, 58, _rawMeat, _meatEdge);
          for (var j = 0; j < 24; j++) {
            final x = 25 + i * 56 + j % 4 * 10, y = 42 + j ~/ 4 * 8;
            arc(
              Rect.fromLTWH(x.toDouble(), y.toDouble(), 8, 6),
              0,
              4.2,
              j.isEven ? _meatEdge : _fat,
              1.6,
            );
          }
        }
        break;
      case 'beefRibs':
        box(20, 34, 99, 63, _rawMeat, 8, _meatEdge);
        for (var i = 0; i < 5; i++) {
          c.save();
          c.translate(31.0 + i * 19, 64);
          c.rotate(-.2);
          box(-4, -24, 8, 48, _fat, 4, _meatEdge);
          c.restore();
        }
        break;
      case 'vealCutlets':
        cutMeat(19, 38, 52, 55, _pork, rim: false);
        cutMeat(72, 37, 49, 55, _pork, rim: false);
        break;
      case 'liver':
        for (var i = 0; i < 3; i++) {
          final x = 18.0 + i * 30;
          path(
            Path()
              ..moveTo(x, 48)
              ..quadraticBezierTo(x + 24, 20, x + 38, 51)
              ..quadraticBezierTo(x + 53, 81, x + 26, 94)
              ..quadraticBezierTo(x - 10, 83, x, 48)
              ..close(),
            _meatEdge,
            ink,
          );
          shine(x + 9, 51, 12, 7);
        }
        break;
      case 'tripe':
        oval(20, 36, 100, 59, _fat, _meatEdge);
        for (var row = 0; row < 5; row++) {
          for (var col = 0; col < 8; col++) {
            final x = 30.0 + col * 11 + row % 2 * 5, y = 45.0 + row * 9;
            oval(x, y, 8, 7, _cream, wood);
          }
        }
        break;
      case 'porkChops':
      case 'lambChops':
        final col = k == 'porkChops' ? _pork : _rawMeat;
        for (var i = 0; i < 2; i++) {
          cutMeat(18.0 + i * 51, 40, 51, 48, col, bone: true);
          line(
            43 + i * 51,
            44,
            51 + i * 51,
            k == 'lambChops' ? 23 : 34,
            _fat,
            7,
          );
        }
        break;
      case 'bacon':
        for (var i = 0; i < 4; i++) {
          final y = 34.0 + i * 17;
          path(
            Path()
              ..moveTo(20, y)
              ..quadraticBezierTo(45, y - 8, 70, y)
              ..quadraticBezierTo(95, y + 6, 119, y - 3)
              ..lineTo(119, y + 12)
              ..quadraticBezierTo(94, y + 20, 70, y + 13)
              ..quadraticBezierTo(45, y + 6, 20, y + 15)
              ..close(),
            _pork,
            _meatEdge,
          );
          line(26, y + 5, 112, y + 5, _fat, 3);
        }
        break;
      case 'sausage':
        for (var i = 0; i < 4; i++) {
          final x = 23.0 + i * 27;
          arc(Rect.fromLTWH(x, 35, 36, 57), 1.6, 3.9, _meatEdge, 15);
          arc(Rect.fromLTWH(x, 35, 36, 57), 1.6, 3.9, _pork, 11);
          line(x + 10, 90, x + 7, 96, _meatEdge, 2);
        }
        break;
      case 'lambShanks':
        for (var i = 0; i < 2; i++) {
          final x = 43.0 + i * 53;
          oval(x - 22, 48, 44, 46, _rawMeat, _meatEdge);
          line(x, 51, x + 8, 29, _fat, 11);
          dot(x + 9, 27, 6, _fat, _meatEdge);
        }
        break;
      case 'breasts':
      case 'thighs':
        for (var i = 0; i < 4; i++) {
          final x = 17.0 + i % 2 * 56, y = 32.0 + i ~/ 2 * 34;
          path(
            Path()
              ..moveTo(x + 8, y)
              ..quadraticBezierTo(x + 48, y - 4, x + 49, y + 18)
              ..quadraticBezierTo(x + 42, y + 34, x + 8, y + 31)
              ..quadraticBezierTo(x - 5, y + 21, x + 8, y)
              ..close(),
            _poultrySkin,
            _meatEdge,
          );
          if (k == 'thighs') {
            oval(x + 8, y + 8, 29, 20, _fat, _meatEdge);
          } else {
            shine(x + 9, y + 5, 19, 8);
          }
        }
        break;
      case 'wings':
        for (var i = 0; i < 3; i++) {
          c.save();
          c.translate(32.0 + i * 36, 56.0 + i % 2 * 11);
          c.rotate(-.3 + i * .3);
          path(
            Path()
              ..moveTo(-14, -22)
              ..quadraticBezierTo(10, -30, 13, -4)
              ..lineTo(19, 26)
              ..quadraticBezierTo(7, 34, 0, 17)
              ..lineTo(-13, -3)
              ..close(),
            _poultrySkin,
            _meatEdge,
          );
          line(4, 14, 12, 25, _fat, 3);
          c.restore();
        }
        break;
      case 'drumsticks':
        for (var i = 0; i < 3; i++) {
          c.save();
          c.translate(32.0 + i * 37, 56.0 + i % 2 * 9);
          c.rotate(-.25 + i * .24);
          oval(-16, -22, 32, 47, _poultrySkin, _meatEdge);
          line(0, 17, 0, 36, _fat, 8);
          dot(-4, 36, 5, _fat, _meatEdge);
          dot(4, 36, 5, _fat, _meatEdge);
          c.restore();
        }
        break;
      case 'gizzards':
        for (var i = 0; i < 6; i++) {
          final x = 21.0 + i % 3 * 34, y = 38.0 + i ~/ 3 * 34;
          oval(x, y, 29, 25, _rawMeat, _meatEdge);
          oval(x + 7, y + 5, 15, 14, _pork);
          line(x + 4, y + 15, x + 25, y + 13, _fat, 2);
        }
        break;
    }
  }
}

void _paintKitchenTools(_D d, Word w, double phase) {
  final tool = utensilArt[w.id], meat = meatArt[w.id];
  if (tool != null) {
    d.utensils(tool, phase);
  } else if (meat != null)
    d.meat(meat, phase.clamp(0.0, 1.0).toDouble());
}

const utensilNodes = <VectorNode>[
  VectorNode('t045_02', Rect.fromLTWH(12, 15, 139, 156)),
  VectorNode('t045_06', Rect.fromLTWH(172, 17, 176, 156)),
  VectorNode('t045_025', Rect.fromLTWH(369, 17, 183, 156)),
  VectorNode('t045_023', Rect.fromLTWH(572, 16, 212, 156)),
  VectorNode('t045_030', Rect.fromLTWH(17, 188, 219, 132)),
  VectorNode('t045_031', Rect.fromLTWH(255, 190, 225, 130)),
  VectorNode('t045_018', Rect.fromLTWH(509, 190, 178, 130)),
  VectorNode('t045_05', Rect.fromLTWH(17, 341, 220, 143)),
  VectorNode('t045_017', Rect.fromLTWH(255, 341, 225, 143)),
  VectorNode('t045_027', Rect.fromLTWH(500, 341, 284, 143)),
];

class _UtensilBackground extends CustomPainter {
  const _UtensilBackground();
  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.scale(size.width / 800, size.height / 500);
    final d = _D(c);
    d.box(0, 0, 800, 500, const Color(0xffe3ede8), 0);
    for (var row = 0; row < 4; row++) {
      for (var col = 0; col < 14; col++) {
        d.box(col * 58, row * 45, 56, 43, const Color(0xffcfded8), 2);
      }
    }
    d.box(9, 12, 782, 7, wood, 2);
    d.line(15, 22, 785, 22, _steel, 4);
    for (var i = 0; i < 4; i++) {
      final x = 79.0 + i * 210;
      d.line(x, 22, x, 40, _steel, 3);
      d.arc(Rect.fromLTWH(x - 7, 34, 14, 18), 0, math.pi, _steel, 3);
    }
    d.box(0, 176, 800, 159, _cream, 0);
    d.box(0, 326, 800, 10, wood, 0);
    d.box(10, 322, 780, 8, const Color(0xffb49775), 0);
    d.box(0, 338, 800, 162, const Color(0xffd4dce0), 0);
    for (var i = 0; i < 8; i++) {
      d.line(0, 350 + i * 19, 800, 350 + i * 19, const Color(0xffc1cbd0), 1);
    }
    c.restore();
  }

  @override
  bool shouldRepaint(covariant _UtensilBackground old) => false;
}

class KitchenToolsLab extends StatefulWidget {
  final Word word;
  const KitchenToolsLab({super.key, required this.word});
  @override
  State<KitchenToolsLab> createState() => _KitchenToolsLabState();
}

class _KitchenToolsLabState extends State<KitchenToolsLab> {
  double phase = 0;
  @override
  void didUpdateWidget(covariant KitchenToolsLab old) {
    super.didUpdateWidget(old);
    if (old.word.id != widget.word.id) phase = 0;
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.word, k = utensilArt[w.id] ?? meatArt[w.id];
    final action = switch (k) {
      'canOpener' => 'Open / reset can',
      'grater' => 'Grate / reset',
      'steamer' ||
      'pot' ||
      'doubleBoiler' ||
      'saucepan' ||
      'cookedChicken' => 'Show / hide steam',
      'fryingPan' => 'Show / remove food',
      'garlicPress' => 'Press / release',
      'casseroleDish' => 'Lift / lower lid',
      'colander' || 'strainer' => 'Drain / stop',
      'kitchenTimer' => 'Move timer dial',
      'eggbeater' || 'whisk' => 'Move beater',
      'tongs' => 'Close / open tongs',
      'rollingPin' => 'Roll / reset',
      'cookieSheet' => 'Place / remove cookies',
      'cakePan' || 'piePan' => 'Fill / empty pan',
      'mixingBowl' => 'Mix / reset',
      'lid' => 'Lift / lower handle',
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
            key: const ValueKey('kitchen-tools-action'),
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
