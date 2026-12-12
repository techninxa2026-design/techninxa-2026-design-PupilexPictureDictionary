part of 'vector_art.dart';

const marketArt = <String, String>{
  't041_01': 'returnStation',
  't041_02': 'meatSection',
  't041_03': 'cart',
  't041_04': 'cannedGoods',
  't041_05': 'aisle',
  't041_06': 'bakery',
  't041_07': 'basket',
  't041_08': 'manager',
  't041_09': 'dairy',
  't041_010': 'petFood',
  't041_011': 'produce',
  't041_024': 'soup',
  't041_025': 'tuna',
  't041_028': 'rice',
  't041_029': 'bread',
  't041_032': 'cake',
  't041_033': 'yogurt',
  't041_036': 'butter',
  't041_037': 'sourCream',
  't041_112': 'frozen',
  't041_113': 'baking',
  't041_114': 'paperGoods',
  't041_115': 'drinks',
  't041_116': 'snacks',
  't041_117': 'checkstand',
  't041_118': 'register',
  't041_119': 'checker',
  't041_120': 'queue',
  't041_121': 'bagger',
  't041_122': 'paperBag',
  't041_123': 'plasticBag',
  't041_140': 'chips',
  't041_141': 'candy',
  't041_144': 'iceCream',
  't041_145': 'flour',
  't041_148': 'sugar',
  't041_149': 'oil',
  't041_152': 'soda',
  't041_153': 'water',
};
const marketMeasureArt = <String, String>{
  't043_01': 'fluidOunce',
  't043_03': 'pint',
  't043_04': 'quart',
  't043_05': 'gallon',
  't043_06': 'teaspoon',
  't043_07': 'tablespoon',
  't043_08': 'quarterCup',
  't043_09': 'halfCup',
  't043_010': 'cup',
  't043_011': 'ounce',
  't043_012': 'pound',
  't043_0A': 'measure',
};

bool hasMarketArt(Word w) =>
    marketArt.containsKey(w.id) || marketMeasureArt.containsKey(w.id);
const _marketSteel = Color(0xff8c9eab),
    _marketGlass = Color(0xffc7e2ed),
    _marketWood = Color(0xffab8968),
    _marketCream = Color(0xfff5e7cb);

extension _MarketDraw on _D {
  void marketCart(double p) {
    c.save();
    c.translate(-5 + 5 * p, 0);
    poly([17, 25, 119, 25, 104, 77, 30, 77], const Color(0xffd4e1e7), ink);
    for (var i = 0; i < 7; i++) {
      line(24 + i * 14, 27, 34 + i * 11, 74, _marketSteel, 1.8);
    }
    for (var i = 0; i < 4; i++) {
      line(
        22 + i * 3,
        33 + i * 12,
        116 - i * 4,
        33 + i * 12,
        _marketSteel,
        1.6,
      );
    }
    line(30, 77, 25, 100, _marketSteel, 5);
    line(104, 77, 110, 100, _marketSteel, 5);
    line(25, 99, 110, 99, _marketSteel, 4);
    dot(26, 104, 8, ink);
    dot(109, 104, 8, ink);
    dot(26, 104, 3, _marketSteel);
    dot(109, 104, 3, _marketSteel);
    line(120, 25, 128, 14, _marketSteel, 4);
    line(128, 14, 137, 14, red, 5);
    c.restore();
  }

  void marketBasket(double p) {
    poly([16, 43, 124, 43, 109, 104, 31, 104], blue, ink);
    for (var i = 0; i < 7; i++) {
      box(29 + i * 12, 58, 7, 29, const Color(0xffdae7ed), 2);
    }
    box(13, 39, 114, 9, ink, 3);
    arc(
      Rect.fromLTWH(32, 10 + 26 * p, 76, 76 - 26 * p),
      math.pi,
      math.pi,
      _marketSteel,
      5,
    );
  }

  void marketBag(String k, double p) {
    final plastic = k == 'plasticBag' || k == 'chips',
        col = k == 'chips'
            ? blue
            : plastic
            ? const Color(0xffd7e8ee)
            : const Color(0xffcaa16f);
    path(
      Path()
        ..moveTo(33, 30)
        ..lineTo(107, 30)
        ..lineTo(116, 101)
        ..quadraticBezierTo(70, 111, 24, 101)
        ..close(),
      col,
      ink,
    );
    poly([33, 30, 46, 41, 41, 98, 24, 101], Color.lerp(col, ink, .18)!, ink);
    oval(33, 25 - 4 * p, 74, 13 + 11 * p, _marketCream, ink);
    if (k == 'plasticBag') {
      for (final x in [40.0, 86.0]) {
        arc(Rect.fromLTWH(x, 9, 17, 33), math.pi, math.pi, _marketSteel, 4);
      }
      line(43, 45, 43, 94, paper, 2);
      line(98, 48, 102, 96, paper, 2);
    } else if (k == 'chips') {
      for (var i = 0; i < 5; i++) {
        oval(48 + i * 7, 54 + i % 2 * 12, 18, 23, gold, wood);
      }
      box(38, 36, 63, 9, red, 2);
    } else {
      line(46, 43, 46, 96, wood, 1.1);
      line(96, 43, 96, 96, wood, 1.1);
    }
  }

  void marketRegister(double p) {
    poly([15, 65, 111, 65, 130, 96, 8, 96], _marketSteel, ink);
    box(8, 96, 122, 15, _marketSteel, 2, ink);
    box(30, 20, 79, 42, ink, 5, ink);
    box(38, 26, 63, 28, const Color(0xffb4d4b4), 3, ink);
    text(p > .5 ? '12.50' : '0.00', 44, 31, 16, ink);
    line(72, 63, 72, 72, ink, 5);
    for (var i = 0; i < 4; i++)
      for (var j = 0; j < 3; j++) {
        box(26 + i * 17, 74 + j * 6, 12, 4, paper, 1);
      }
    box(97, 76, 17, 13, green, 2, ink);
    if (p > .1) {
      box(11, 104 + 7 * p, 114, 10, _marketCream, 2, ink);
      box(81, 53, 20, 30 + 8 * p, paper, 1, ink);
      for (var i = 0; i < 3; i++) {
        line(84, 59 + i * 6, 96, 59 + i * 6, _marketSteel, 1);
      }
    }
  }

  void marketShelf(String kind) {
    box(9, 12, 122, 96, _marketSteel, 4, ink);
    box(15, 19, 110, 83, const Color(0xfff0e9da), 2, ink);
    for (var row = 0; row < 3; row++) {
      for (var col = 0; col < 5; col++) {
        final x = 18.0 + col * 21, y = 20.0 + row * 28;
        switch (kind) {
          case 'cannedGoods':
            box(x, y + 5, 17, 19, [red, blue, gold, teal, green][col], 3, ink);
            oval(x, y + 2, 17, 6, _marketSteel, ink);
            box(x + 2, y + 10, 13, 7, paper, 1);
            break;
          case 'bakery':
            oval(x, y + 5, 19, 17, _crust, ink);
            line(x + 5, y + 7, x + 10, y + 17, _marketCream, 1.4);
            break;
          case 'dairy':
            box(x, y + 6, 17, 17, paper, 3, ink);
            box(x, y + 4, 17, 5, [blue, teal, red][row], 1, ink);
            break;
          case 'meatSection':
            box(x, y + 4, 18, 18, paper, 2, ink);
            oval(x + 2, y + 7, 14, 12, const Color(0xffb96f60), ink);
            line(x + 3, y + 13, x + 15, y + 10, _marketCream, 1.5);
            break;
          case 'produce':
            dot(x + 9, y + 14, 9, [red, gold, green, teal, red][col], ink);
            line(x + 9, y + 4, x + 12, y + 1, leafGreen, 1.7);
            break;
          case 'frozen':
            box(x, y + 4, 17, 19, _marketGlass, 2, ink);
            line(x + 3, y + 7, x + 13, y + 19, paper, 1);
            break;
          case 'paperGoods':
            box(x, y + 3, 17, 20, paper, 3, ink);
            oval(x, y + 1, 17, 7, paper, _marketSteel);
            oval(x + 5, y + 3, 7, 3, wood);
            break;
          case 'drinks':
            box(
              x + 3,
              y + 6,
              12,
              17,
              [blue, gold, red, green, teal][col],
              3,
              ink,
            );
            box(x + 5, y + 1, 8, 7, _marketSteel, 1, ink);
            break;
          case 'snacks':
            poly(
              [x, y + 4, x + 17, y + 4, x + 19, y + 23, x - 2, y + 23],
              [gold, blue, red, green, teal][col],
              ink,
            );
            dot(x + 8, y + 15, 4, paper);
            break;
          case 'petFood':
            box(x, y + 3, 18, 20, [wood, gold, blue, teal, red][col], 2, ink);
            dot(x + 9, y + 15, 3, paper);
            for (var j = 0; j < 3; j++) {
              dot(x + 5 + j * 4, y + 10, 1.6, paper);
            }
            break;
          default:
            box(x, y + 3, 17, 21, [paper, gold, red, blue, wood][col], 2, ink);
            line(x + 3, y + 11, x + 14, y + 11, _marketSteel, 1.5);
        }
      }
      box(13, 44 + row * 28, 114, 4, _marketSteel, 1, ink);
    }
    if (kind == 'frozen') {
      box(12, 16, 116, 89, const Color(0x22b9e0ee), 3, _marketSteel);
      line(70, 16, 70, 104, _marketSteel, 3);
      line(63, 55, 63, 72, ink, 3);
      line(77, 55, 77, 72, ink, 3);
    }
  }

  void marketCounter(double p, {bool bagger = false, bool checker = false}) {
    if (bagger || checker) {
      dpAt(16, 3, .74, () => person(53, 36, work: true, motion: p));
    }
    poly([12, 64, 103, 64, 130, 80, 36, 80], _marketSteel, ink);
    poly([12, 64, 36, 80, 36, 111, 12, 95], const Color(0xff537481), ink);
    box(36, 80, 94, 31, teal, 2, ink);
    box(43, 82, 80, 6, ink, 1);
    if (bagger) {
      dpAt(76, 25, .43, () => marketBag('paperBag', p));
    } else {
      dpAt(66, 32, .43, () => marketRegister(p));
      dpAt(10, 37, .28, () => dpBottle(false, 0));
    }
  }

  void marketCake() {
    oval(13, 87, 114, 23, paper, _marketSteel);
    path(
      Path()
        ..moveTo(29, 40)
        ..lineTo(111, 40)
        ..lineTo(118, 91)
        ..quadraticBezierTo(70, 117, 22, 91)
        ..close(),
      const Color(0xff8f5d3e),
      ink,
    );
    for (var i = 0; i < 10; i++) {
      line(29 + i * 9, 48, 24 + i * 10, 92, const Color(0xffbb8550), 2);
    }
    oval(29, 28, 82, 28, const Color(0xffb17a49), ink);
    oval(49, 35, 42, 15, const Color(0xff6c4931), ink);
  }

  void marketJar(String k, double p) {
    final col = k == 'yogurt'
        ? const Color(0xffe8d3df)
        : k == 'iceCream'
        ? const Color(0xffedc0be)
        : paper;
    poly([29, 32, 111, 32, 101, 107, 39, 107], col, ink);
    oval(29, 22, 82, 23, paper, ink);
    oval(29, 18 - 12 * p, 82, 20, k == 'iceCream' ? red : blue, ink);
    if (p > .4) oval(35, 28, 70, 16, paper);
    box(39, 53, 62, 36, paper, 3, ink);
    if (k == 'sourCream') {
      oval(53, 60, 34, 18, paper, _marketSteel);
    } else {
      for (var i = 0; i < 3; i++) {
        dot(56 + i * 14, 65 + i % 2 * 8, 8, red);
      }
      leaf(70, 57);
    }
  }

  void marketOil(double p) {
    path(
      Path()
        ..moveTo(55, 16)
        ..lineTo(85, 16)
        ..lineTo(85, 33)
        ..quadraticBezierTo(104, 39, 104, 55)
        ..lineTo(104, 99)
        ..quadraticBezierTo(70, 114, 36, 99)
        ..lineTo(36, 55)
        ..quadraticBezierTo(36, 39, 55, 33)
        ..close(),
      const Color(0xffd9ad49),
      ink,
    );
    box(52, 7 - 5 * p, 36, 12, gold, 3, ink);
    for (var i = 0; i < 4; i++) {
      arc(
        Rect.fromLTWH(37, 41 + i * 14.0, 66, 22),
        0,
        math.pi,
        const Color(0xffb18a35),
        1.2,
      );
    }
    box(38, 62, 64, 26, paper, 2, ink);
    oval(54, 68, 14, 14, leafGreen, ink);
    leaf(66, 71);
    shine(43, 39, 6, 49);
  }

  void marketObject(String k, double p) {
    switch (k) {
      case 'returnStation':
        box(19, 9, 102, 102, _marketSteel, 5, ink);
        box(29, 20, 82, 38, ink, 4, ink);
        oval(43, 23, 54, 31, _marketGlass, ink);
        dpAt(52, 26 - 15 * p, .24, () => dpBottle(false, 0));
        box(32, 72, 76, 22, paper, 3, ink);
        box(39, 79, 25, 9, green, 2);
        line(74, 79, 100, 79, ink, 2);
        break;
      case 'cart':
        marketCart(p);
        break;
      case 'basket':
        marketBasket(p);
        break;
      case 'cannedGoods':
      case 'bakery':
      case 'dairy':
      case 'meatSection':
      case 'produce':
      case 'frozen':
      case 'baking':
      case 'paperGoods':
      case 'drinks':
      case 'snacks':
      case 'petFood':
        marketShelf(k);
        break;
      case 'aisle':
        poly([4, 11, 136, 11, 136, 113, 4, 113], const Color(0xffe6e2d8));
        for (var i = 0; i < 4; i++) {
          line(70, 28, 8 + i * 40, 115, _marketSteel, 1);
        }
        dpAt(0, 18, .51, () => marketShelf('cannedGoods'));
        dpAt(73, 18, .48, () => marketShelf('drinks'));
        dpAt(47, 68, .33, () => marketCart(p));
        break;
      case 'manager':
        person(67, 36, teacher: true, work: true, motion: p);
        box(75, 38, 13, 9, paper, 1, ink);
        box(89, 56, 25, 36, _marketCream, 2, ink);
        for (var i = 0; i < 3; i++) {
          line(93, 63 + i * 6, 110, 63 + i * 6, ink, 1);
        }
        break;
      case 'soup':
        dpCan(true, p);
        break;
      case 'tuna':
        box(27, 48, 86, 35, _marketSteel, 4, ink);
        oval(27, 39, 86, 21, _marketSteel, ink);
        box(28, 61, 84, 19, blue, 1, ink);
        dpAt(46, 59, .36, () => dpFish('trout', 0));
        if (p > .1) oval(27, 39 - 17 * p, 86, 21, _marketSteel, ink);
        break;
      case 'rice':
        dpBox(false, p);
        box(38, 48, 41, 44, paper, 2, ink);
        for (var i = 0; i < 23; i++) {
          oval(42 + i * 13 % 32, 53 + i * 17 % 32, 2, 5, _bread, wood);
        }
        break;
      case 'bread':
        dpBread('whiteBread', p);
        box(13, 15, 114, 95, const Color(0x22d0e9f2), 8, _marketSteel);
        break;
      case 'cake':
        marketCake();
        break;
      case 'yogurt':
      case 'sourCream':
      case 'iceCream':
        marketJar(k, p);
        break;
      case 'butter':
        poly([15, 50, 93, 34, 126, 56, 48, 73], gold, ink);
        poly([15, 50, 48, 73, 48, 96, 15, 73], _bread, ink);
        poly([48, 73, 126, 56, 126, 79, 48, 96], gold, ink);
        poly([20, 47, 44, 37, 72, 45, 49, 61], paper, ink);
        poly(
          [27, 43, 67, 27 - 12 * p, 106, 41 - 12 * p, 72, 52],
          paper,
          _marketSteel,
        );
        break;
      case 'checkstand':
        marketCounter(p);
        break;
      case 'register':
        marketRegister(p);
        break;
      case 'checker':
        marketCounter(p, checker: true);
        break;
      case 'bagger':
        marketCounter(p, bagger: true);
        break;
      case 'queue':
        for (var i = 0; i < 3; i++) {
          dpAt(
            i * 38.0,
            4 + i * 9.0,
            .57,
            () => person(40, 36, work: i == 0, motion: p),
          );
        }
        dpAt(74, 75, .42, () => marketBasket(0));
        break;
      case 'paperBag':
      case 'plasticBag':
      case 'chips':
        marketBag(k, p);
        break;
      case 'candy':
        c.save();
        c.translate(70, 65);
        c.rotate(-.3);
        box(-56, -24, 112, 48, wood, 5, ink);
        box(-49, -19, 77, 38, gold, 2, ink);
        for (var i = 0; i < 3; i++) {
          box(31 + i * 8, -18, 8, 36, const Color(0xff684432), 2, ink);
        }
        if (p > .1) poly([-56, -24, -68, -40, -21, -34, -49, -19], gold, ink);
        c.restore();
        break;
      case 'flour':
        dpBag(true, p);
        break;
      case 'sugar':
        dpBag(false, p);
        box(40, 48, 52, 41, paper, 3, ink);
        for (var i = 0; i < 18; i++) {
          dot(49 + i * 17 % 34, 56 + i * 11 % 25, 1.7, _marketSteel);
        }
        break;
      case 'oil':
        marketOil(p);
        break;
      case 'soda':
        dpBottle(true, p);
        break;
      case 'water':
        dpBottle(false, p);
        break;
    }
  }

  void marketCup(
    double amount, {
    Color contents = const Color(0xffd6e5ed),
    bool dry = false,
    double p = 0,
  }) {
    final y = 92 - amount.clamp(0.0, 1.0).toDouble() * 63;
    arc(
      const Rect.fromLTWH(88, 28, 40, 64),
      -math.pi / 2,
      math.pi,
      _marketSteel,
      6,
    );
    path(
      Path()
        ..moveTo(23, 21)
        ..lineTo(103, 21)
        ..lineTo(94, 101)
        ..quadraticBezierTo(64, 109, 34, 101)
        ..close(),
      _marketGlass,
      ink,
    );
    path(
      Path()
        ..moveTo(27, y)
        ..lineTo(99, y)
        ..lineTo(92, 100)
        ..quadraticBezierTo(64, 106, 36, 100)
        ..close(),
      contents,
      ink,
    );
    oval(23, 14, 80, 14, const Color(0x40ffffff), _marketSteel);
    for (var i = 0; i < 4; i++) {
      line(34, 35 + i * 16, 52, 35 + i * 16, ink, 1.7);
    }
    if (dry) {
      for (var i = 0; i < 13; i++) {
        dot(44 + i * 17 % 42, y + 4 + i * 7 % math.max(5.0, 95 - y), 1.4, wood);
      }
    }
    if (p > .01) shine(30, 28, 5, 61);
  }

  void measureSpoon(String kind, double p) {
    final large = kind == 'tablespoon',
        col = large ? paper : const Color(0xffe7e6dd);
    c.save();
    c.translate(70, 62);
    c.rotate(-.45);
    box(-60, -5, 65, 10, _marketSteel, 5, ink);
    oval(
      0,
      large ? -20 : -14,
      large ? 58 : 40,
      large ? 40 : 28,
      _marketSteel,
      ink,
    );
    oval(5, large ? -16 : -10, large ? 48 : 30, large ? 32 : 20, col, wood);
    if (p > .1) {
      for (var i = 0; i < 9; i++) {
        dot(
          9 + i * 17 % 24,
          large ? -11 + i * 11 % 22 : -7 + i * 7 % 14,
          .9,
          _marketSteel,
        );
      }
    }
    c.restore();
    box(17, 14, 28, 35, paper, 4, ink);
    box(17, 10, 28, 7, _marketSteel, 2, ink);
  }

  void measureScale(bool pound, double p) {
    box(12, 58, 116, 47, _marketSteel, 6, ink);
    poly([7, 56, 133, 56, 124, 67, 16, 67], paper, ink);
    box(22, 73, 66, 22, ink, 3);
    text(pound ? '1.00 lb' : '1 oz', 28, 77, 14, const Color(0xffe8e7ae));
    for (var i = 0; i < 3; i++)
      for (var j = 0; j < 2; j++) {
        box(96 + i * 8, 77 + j * 8, 6, 6, gold, 1, ink);
      }
    if (pound) {
      dpAt(30, 8, .6, () => dpDeliMeat('roastBeef', p));
    } else {
      dpAt(44, 20, .46, () => dpCheese('cheddar', p));
    }
  }

  void marketMeasure(String k, double p) {
    switch (k) {
      case 'fluidOunce':
        marketCup(.125, contents: const Color(0xff93c5df), p: p);
        text('1 fl oz', 48, 7, 12, ink);
        break;
      case 'pint':
        marketJar('yogurt', p);
        text('1 pt', 53, 78, 13, ink);
        break;
      case 'quart':
        dpCarton(false, p);
        text('1 qt', 40, 72, 13, ink);
        break;
      case 'gallon':
        box(28, 27, 84, 84, const Color(0xffd5a550), 12, ink);
        box(56, 14, 27, 19, wood, 3, ink);
        box(53, 7, 33, 10, _marketSteel, 3, ink);
        box(78, 36, 23, 37, paper, 7, ink);
        box(45, 61, 37, 34, paper, 4, ink);
        dot(62, 73, 10, red);
        leaf(62, 65);
        text('1 gal', 49, 83, 11, ink);
        break;
      case 'teaspoon':
      case 'tablespoon':
        measureSpoon(k, p);
        text(k == 'teaspoon' ? '1 tsp' : '1 tbsp', 43, 96, 13, ink);
        break;
      case 'quarterCup':
        marketCup(.25, contents: const Color(0xffb58b5e), dry: true, p: p);
        text('1/4 cup', 43, 4, 13, ink);
        break;
      case 'halfCup':
        marketCup(.5, contents: const Color(0xff776052), dry: true, p: p);
        text('1/2 cup', 43, 4, 13, ink);
        break;
      case 'cup':
        marketCup(1, contents: paper, dry: true, p: p);
        text('1 cup', 45, 4, 13, ink);
        break;
      case 'ounce':
        measureScale(false, p);
        break;
      case 'pound':
        measureScale(true, p);
        break;
      case 'measure':
        dpAt(
          2,
          30,
          .79,
          () => marketCup(.45 + .35 * p, contents: paper, dry: true, p: p),
        );
        c.save();
        c.translate(91, 28);
        c.rotate(-.45 * p);
        box(-7, -23, 14, 48, _marketSteel, 4, ink);
        oval(-18, 13, 36, 25, paper, ink);
        c.restore();
        for (var i = 0; i < 5; i++) {
          dot(84 + i % 3 * 5, 51 + i * 5 + 11 * p, 1.6, _bread);
        }
        break;
    }
  }
}

void _paintMarket(_D d, Word w, double motion) {
  final p = motion.clamp(0.0, 1.0).toDouble(),
      k = marketArt[w.id],
      m = marketMeasureArt[w.id];
  if (k != null) {
    d.marketObject(k, p);
  } else if (m != null) {
    d.marketMeasure(m, p);
  }
}

/// Connected supermarket with independently selectable regions.
const marketNodes = <VectorNode>[
  VectorNode('t041_02', Rect.fromLTWH(20, 48, 172, 150), backgroundArt: true),
  VectorNode('t041_04', Rect.fromLTWH(205, 48, 172, 150), backgroundArt: true),
  VectorNode('t041_09', Rect.fromLTWH(423, 48, 172, 150), backgroundArt: true),
  VectorNode('t041_011', Rect.fromLTWH(608, 48, 172, 150), backgroundArt: true),
  VectorNode('t041_03', Rect.fromLTWH(41, 222, 190, 130)),
  VectorNode('t041_05', Rect.fromLTWH(282, 215, 221, 115), backgroundArt: true),
  VectorNode('t041_07', Rect.fromLTWH(575, 220, 155, 130)),
  VectorNode(
    't041_117',
    Rect.fromLTWH(248, 349, 282, 141),
    backgroundArt: true,
  ),
  VectorNode(
    't041_118',
    Rect.fromLTWH(546, 359, 187, 114),
    backgroundArt: true,
  ),
];

class _MarketBackground extends CustomPainter {
  const _MarketBackground();
  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.scale(size.width / 800, size.height / 500);
    final d = _D(c, modeled: true);
    d.box(0, 0, 800, 500, const Color(0xffe6edf1), 0);
    d.box(0, 180, 800, 320, const Color(0xffd8d8cd), 0);
    for (var i = 0; i < 9; i++) {
      d.line(
        400 + (i - 4) * 45,
        180,
        i * 110 - 40,
        500,
        const Color(0xffbfc3bb),
        1.2,
      );
    }
    for (var i = 0; i < 5; i++) {
      d.line(0, 200 + i * 60, 800, 200 + i * 60, const Color(0xffbfc3bb), 1.2);
    }
    d.box(10, 29, 780, 12, _marketSteel, 2);
    const sections = ['meatSection', 'cannedGoods', 'dairy', 'produce'];
    const xs = [20.0, 205.0, 423.0, 608.0];
    for (var i = 0; i < 4; i++) {
      d.dpAt(xs[i] + 1, 48, 1.18, () => d.marketShelf(sections[i]));
      d.box(xs[i] + 13, 45, 146, 8, [red, blue, teal, green][i], 2);
    }
    d.poly([235, 337, 540, 337, 580, 369, 279, 369], _marketSteel, ink);
    d.box(279, 369, 301, 105, teal, 4, ink);
    d.poly(
      [235, 337, 279, 369, 279, 474, 235, 441],
      const Color(0xff527582),
      ink,
    );
    d.box(280, 369, 297, 21, ink, 2);
    d.box(288, 395, 280, 10, _marketSteel, 1);
    d.box(539, 348, 207, 12, _marketSteel, 2);
    d.box(553, 360, 177, 106, _marketWood, 3, ink);
    d.dpAt(566, 354, 1.0, () => d.marketRegister(0));
    d.dpAt(297, 270, .75, () => d.person(55, 35, work: true));
    d.dpAt(185, 362, .78, () => d.person(55, 35));
    c.restore();
  }

  @override
  bool shouldRepaint(covariant _MarketBackground old) => false;
}

class MarketLab extends StatefulWidget {
  final Word word;
  const MarketLab({super.key, required this.word});
  @override
  State<MarketLab> createState() => _MarketLabState();
}

class _MarketLabState extends State<MarketLab> {
  double phase = 0;
  @override
  void didUpdateWidget(covariant MarketLab old) {
    super.didUpdateWidget(old);
    if (old.word.id != widget.word.id) phase = 0;
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.word, k = marketArt[w.id] ?? marketMeasureArt[w.id];
    final action = switch (k) {
      'returnStation' => 'Insert / remove bottle',
      'cart' || 'aisle' => 'Push / return cart',
      'basket' => 'Raise / lower handle',
      'register' || 'checkstand' || 'checker' => 'Show / reset checkout',
      'bagger' || 'paperBag' || 'plasticBag' || 'chips' => 'Open / close bag',
      'candy' => 'Unwrap / wrap',
      'butter' => 'Lift / lower wrapper',
      'soup' ||
      'tuna' ||
      'yogurt' ||
      'sourCream' ||
      'iceCream' => 'Lift / lower lid',
      'soda' || 'oil' || 'water' => 'Remove / replace cap',
      'flour' || 'sugar' || 'rice' => 'Open / close package',
      'bread' => 'Separate / return slice',
      'measure' => 'Add / reset ingredients',
      _ => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: 1.4,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: phase),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 500),
            curve: Curves.easeInOutCubic,
            builder: (context, v, _) => RepaintBoundary(
              child: CustomPaint(
                painter: _WordPainter(w, v),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
        if (action != null) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const ValueKey('market-action'),
            onPressed: () {
              UiFeedback.tap(context);
              setState(() => phase = phase == 0 ? 1 : 0);
            },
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
        ],
      ],
    );
  }
}
