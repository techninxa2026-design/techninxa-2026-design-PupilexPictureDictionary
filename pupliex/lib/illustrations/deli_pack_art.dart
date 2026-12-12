part of 'vector_art.dart';

const deliArt = <String, String>{
  't040_01': 'whiteBread',
  't040_02': 'wheatBread',
  't040_03': 'ryeBread',
  't040_04': 'smokedTurkey',
  't040_05': 'salami',
  't040_06': 'pastrami',
  't040_07': 'roastBeef',
  't040_08': 'cornedBeef',
  't040_09': 'american',
  't040_010': 'cheddar',
  't040_011': 'swiss',
  't040_012': 'jack',
  't040_013': 'potatoSalad',
  't040_014': 'coleslaw',
  't040_015': 'pastaSalad',
  't040_016': 'trout',
  't040_017': 'catfish',
  't040_018': 'salmon',
  't040_019': 'salmonSteak',
  't040_020': 'halibut',
  't040_021': 'sole',
  't040_022': 'crab',
  't040_023': 'lobster',
  't040_024': 'shrimp',
  't040_025': 'scallops',
  't040_026': 'mussels',
  't040_027': 'oysters',
  't040_028': 'clams',
  't040_029': 'freshFish',
  't040_030': 'frozenFish',
};
const packageArt = <String, String>{
  't042_01': 'bottle',
  't042_02': 'jar',
  't042_03': 'can',
  't042_04': 'carton',
  't042_05': 'container',
  't042_06': 'box',
  't042_07': 'bag',
  't042_08': 'package',
  't042_09': 'sixPack',
  't042_010': 'loaf',
  't042_011': 'roll',
  't042_012': 'tube',
  't042_013': 'soda',
  't042_014': 'jam',
  't042_015': 'soup',
  't042_016': 'eggs',
  't042_017': 'cottage',
  't042_018': 'cereal',
  't042_019': 'flour',
  't042_020': 'cookies',
  't042_021': 'sixSoda',
  't042_022': 'bread',
  't042_023': 'towels',
  't042_024': 'toothpaste',
};

bool hasDeliPackArt(Word w) =>
    deliArt.containsKey(w.id) || packageArt.containsKey(w.id);
const _seaSilver = Color(0xffa6b5be),
    _seaDark = Color(0xff526b78),
    _salmonPink = Color(0xffe78c70),
    _crust = Color(0xffa76a3b),
    _bread = Color(0xffead4a4);

extension _DeliPackDraw on _D {
  void dpAt(double x, double y, double scale, void Function() draw) {
    c.save();
    c.translate(x, y);
    c.scale(scale);
    draw();
    c.restore();
  }

  void dpBread(String k, double p) {
    final col = k == 'whiteBread'
        ? const Color(0xfff6e9cf)
        : k == 'ryeBread'
        ? const Color(0xffb78d5c)
        : _bread;
    path(
      Path()
        ..moveTo(18, 46)
        ..quadraticBezierTo(5, 16, 48, 15)
        ..lineTo(91, 21)
        ..quadraticBezierTo(124, 22, 118, 53)
        ..lineTo(118, 92)
        ..quadraticBezierTo(82, 108, 18, 88)
        ..close(),
      _crust,
      ink,
    );
    for (var i = 0; i < 4; i++) {
      arc(
        Rect.fromLTWH(36.0 + i * 15, 20 + i * 1.0, 28, 75),
        -1.3,
        2.1,
        const Color(0xff82532e),
        1.5,
      );
    }
    final x = 25 + 28 * p;
    path(
      Path()
        ..moveTo(x, 54)
        ..quadraticBezierTo(x - 18, 30, x + 10, 29)
        ..quadraticBezierTo(x + 27, 16, x + 45, 29)
        ..quadraticBezierTo(x + 68, 30, x + 57, 52)
        ..lineTo(x + 57, 92)
        ..quadraticBezierTo(x + 25, 108, x, 91)
        ..close(),
      _crust,
      ink,
    );
    path(
      Path()
        ..moveTo(x + 5, 53)
        ..quadraticBezierTo(x - 9, 34, x + 13, 34)
        ..quadraticBezierTo(x + 27, 23, x + 42, 34)
        ..quadraticBezierTo(x + 60, 36, x + 52, 52)
        ..lineTo(x + 52, 87)
        ..quadraticBezierTo(x + 25, 99, x + 5, 87)
        ..close(),
      col,
    );
    for (var i = 0; i < 22; i++) {
      oval(
        x + 9 + i * 17 % 38,
        42 + i * 13 % 43,
        k == 'ryeBread' ? 3 : 1.7,
        1.5,
        k == 'ryeBread' ? _crust : const Color(0x559b794e),
      );
    }
  }

  void dpCheese(String k, double p) {
    final col = k == 'cheddar'
        ? const Color(0xffdf943b)
        : k == 'american'
        ? const Color(0xffedbb57)
        : k == 'swiss'
        ? const Color(0xffe7ce8c)
        : const Color(0xfff0dfb0);
    poly([16, 54, 88, 27, 124, 43, 52, 69], col, ink);
    poly([16, 54, 52, 69, 52, 103, 16, 86], Color.lerp(col, wood, .2)!, ink);
    poly([52, 69, 124, 43, 124, 78, 52, 103], col, ink);
    if (k == 'swiss') {
      for (var i = 0; i < 7; i++) {
        oval(
          58 + i * 23 % 54,
          67 + i * 11 % 22,
          9 + i % 3 * 3,
          6,
          const Color(0xffb99b63),
          wood,
        );
      }
      oval(60, 43, 13, 7, wood);
    } else if (k == 'jack') {
      for (var i = 0; i < 12; i++) {
        dot(58 + i * 19 % 61, 66 + i * 11 % 26, .8, const Color(0xffa88e64));
      }
    }
    final x = 12 + 22 * p;
    poly([x, 28, x + 57, 13, x + 86, 27, x + 29, 43], col, wood);
    line(x + 29, 43, x + 29, 49, wood, 2);
    line(x + 29, 49, x + 86, 33, wood, 2);
  }

  void dpDeliMeat(String k, double p) {
    final salami = k == 'salami',
        col = k == 'smokedTurkey'
            ? const Color(0xffe2bf9e)
            : k == 'roastBeef'
            ? const Color(0xffa96652)
            : k == 'cornedBeef'
            ? const Color(0xffcc7b79)
            : const Color(0xffae685a);
    final rind = k == 'pastrami'
        ? const Color(0xff523d30)
        : const Color(0xff85563c);
    box(12, 29, salami ? 88 : 93, 55, rind, salami ? 24 : 17, ink);
    oval(65, 29, 44, 55, col, ink);
    for (var i = 0; i < 4; i++) {
      final x = 57.0 + i * 9 + 12 * p, y = 71.0 + i * 4;
      oval(x, y, 50, 27, rind, ink);
      oval(x + 4, y + 3, 42, 21, col);
      if (salami) {
        for (var j = 0; j < 7; j++) {
          dot(x + 10 + j * 11 % 30, y + 7 + j * 7 % 13, 1.5, _bread);
        }
      } else {
        for (var j = 0; j < 3; j++) {
          line(
            x + 8,
            y + 7 + j * 5,
            x + 39,
            y + 8 + j * 5,
            const Color(0x55995448),
            1,
          );
        }
      }
    }
  }

  void dpSalad(String k, double p) {
    oval(9, 28, 122, 67, _seaSilver, ink);
    oval(15, 32, 110, 55, const Color(0xfff9f3e6), ink);
    for (var i = 0; i < 24; i++) {
      final a = i * 2.4,
          r = 8.0 + ((i * 13) % 35),
          x = 70 + math.cos(a) * r * 1.2,
          y = 59 + math.sin(a) * r * .57;
      if (k == 'potatoSalad') {
        box(x - 5, y - 4, 12, 9, i % 4 == 0 ? green : _bread, 2, wood);
      } else if (k == 'coleslaw') {
        line(
          x - 6,
          y - 3,
          x + 8,
          y + 4,
          i % 3 == 0 ? _salmonPink : const Color(0xffa5bd74),
          3,
        );
      } else {
        arc(
          Rect.fromLTWH(x - 6, y - 5, 12, 10),
          i * .7,
          4.4,
          i % 4 == 0 ? red : gold,
          4,
        );
      }
    }
    path(
      Path()
        ..moveTo(9, 62)
        ..quadraticBezierTo(16, 108, 70, 110)
        ..quadraticBezierTo(124, 108, 131, 62)
        ..quadraticBezierTo(70, 98, 9, 62)
        ..close(),
      _seaSilver,
      ink,
    );
    if (p > 0) {
      line(69, 56, 112 - 24 * p, 9, wood, 7);
      oval(58, 49, 26, 14, wood, ink);
    }
  }

  void dpFish(String k, double p) {
    final col = k == 'salmon'
        ? const Color(0xff81988e)
        : k == 'catfish'
        ? const Color(0xff657e85)
        : _seaSilver;
    final flat = k == 'halibut';
    final body = Path()
      ..moveTo(12, 59)
      ..quadraticBezierTo(27, flat ? 10 : 25, 66, flat ? 31 : 39)
      ..quadraticBezierTo(100, 37, 111, 55)
      ..lineTo(132, 36)
      ..lineTo(128, 78)
      ..lineTo(111, 63)
      ..quadraticBezierTo(76, 89, 37, 77)
      ..quadraticBezierTo(16, 71, 12, 59)
      ..close();
    path(body, col, ink);
    c.save();
    c.clipPath(body);
    oval(13, 56, 101, 24, const Color(0xffe0e4db));
    line(19, 57, 111, 58, const Color(0xff657986), 1.4);
    if (k != 'catfish') {
      for (var i = 0; i < 37; i++) {
        final x = 32 + i * 17 % 74, y = 41 + i * 11 % 25;
        dot(
          x,
          y,
          k == 'trout' ? 1.4 : .8,
          k == 'trout' ? const Color(0xff536a56) : _seaDark,
        );
      }
    }
    c.restore();
    poly([52, 40, 70, 17, 85, 40], _seaDark, ink);
    poly([58, 66, 80, 83, 85, 65], _seaDark, ink);
    dot(27, 51, 4, paper, ink);
    dot(27, 51, 1.7, ink);
    arc(const Rect.fromLTWH(28, 43, 20, 29), -.7, 1.7, _seaDark, 1.5);
    if (k == 'catfish') {
      for (var i = 0; i < 3; i++) {
        line(19, 64, 3, 65 + i * 8, _seaDark, 1.5);
        line(22, 61, 4, 55 - i * 7, _seaDark, 1.5);
      }
    }
    if (k == 'freshFish') {
      for (var i = 0; i < 6; i++) {
        poly(
          [17 + i * 19, 93, 23 + i * 19, 85, 34 + i * 19, 92, 28 + i * 19, 101],
          const Color(0xffc4e3ef),
          _seaSilver,
        );
      }
    }
    if (p > 0) {
      arc(
        const Rect.fromLTWH(85, 26, 40, 60),
        -.7,
        1.2,
        const Color(0xfff8f7ef),
        2,
      );
    }
  }

  void dpFillet(String k, double p) {
    if (k == 'salmonSteak') {
      for (var i = 0; i < 2; i++) {
        final x = 26.0 + i * 45, y = 45.0 + i * 15;
        oval(x - 14, y - 18, 66, 57, _seaDark, ink);
        oval(x - 10, y - 14, 58, 49, _salmonPink, ink);
        for (var j = 0; j < 3; j++) {
          arc(
            Rect.fromLTWH(
              x - 5 + j * 5,
              y - 9 + j * 4,
              48.0 - j * 10,
              39.0 - j * 8,
            ),
            .25,
            5.3,
            paper,
            1.8,
          );
        }
        dot(x + 19, y + 10, 5, paper, wood);
      }
    } else {
      for (var i = 0; i < 3; i++) {
        final x = 13.0 + i * 13, y = 28.0 + i * 19;
        path(
          Path()
            ..moveTo(x, y + 16)
            ..quadraticBezierTo(x + 35, y - 15, x + 105, y)
            ..quadraticBezierTo(x + 94, y + 37, x + 25, y + 44)
            ..close(),
          k == 'frozenFish' ? _seaSilver : const Color(0xfff4ded0),
          ink,
        );
        for (var j = 0; j < 5; j++) {
          line(
            x + 27 + j * 12,
            y + 11,
            x + 36 + j * 10,
            y + 28,
            const Color(0xffc6aa9c),
            1,
          );
        }
      }
      if (k == 'frozenFish') {
        box(7, 15, 126, 92, const Color(0x55c1e4f4), 6, _seaSilver);
        for (var i = 0; i < 6; i++) {
          final x = 17 + i * 20;
          line(x, 30, x, 47, paper, 1.5);
          line(x - 6, 34, x + 6, 43, paper, 1.5);
          line(x + 6, 34, x - 6, 43, paper, 1.5);
        }
      }
    }
  }

  void dpShell(String k, double p) {
    if (k == 'crab' || k == 'lobster') {
      final lob = k == 'lobster', col = const Color(0xffca634b);
      for (final sign in [-1, 1]) {
        for (var i = 0; i < 4; i++) {
          final y = 50.0 + i * 10;
          line(70 + sign * 16, y, 70 + sign * 37, y - 9, col, 6);
          line(70 + sign * 37, y - 9, 70 + sign * (51 + i * 2), y + 9, col, 4);
        }
        line(70 + sign * 19, 47, 70 + sign * 39, 29, col, 8);
        oval(70 + sign * 43 - 15, 9, 30, 32, col, ink);
        poly([70 + sign * 42, 9, 70 + sign * 49, 1, 70 + sign * 52, 18], paper);
      }
      oval(lob ? 47 : 34, 35, lob ? 46 : 72, lob ? 50 : 45, col, ink);
      if (lob) {
        for (var i = 0; i < 4; i++) {
          oval(50 + i * 2, 70 + i * 8, 40 - i * 4, 15, col, ink);
        }
        poly([58, 101, 42, 116, 70, 113, 98, 116, 82, 101], col, ink);
        line(59, 38, 32, 3, _crust, 1.5);
        line(81, 38, 108, 3, _crust, 1.5);
      }
      dot(56, 41, 3, ink);
      dot(84, 41, 3, ink);
      return;
    }
    if (k == 'shrimp') {
      for (var i = 0; i < 3; i++) {
        dpAt(8 + i * 40.0, 24 + i % 2 * 18.0, .58, () {
          final shape = Path()
            ..moveTo(12, 38)
            ..cubicTo(12, -2, 91, -9, 98, 37)
            ..quadraticBezierTo(102, 70, 66, 84)
            ..lineTo(49, 62)
            ..quadraticBezierTo(80, 51, 70, 29)
            ..quadraticBezierTo(47, 12, 36, 40)
            ..close();
          path(shape, _salmonPink, ink);
          for (var j = 0; j < 5; j++) {
            arc(
              Rect.fromLTWH(16.0 + j * 12, 12, 32, 58),
              -1,
              2.1,
              const Color(0xffba674b),
              1.6,
            );
          }
          poly([66, 82, 91, 95, 68, 100, 52, 88], red, ink);
          dot(22, 27, 3, ink);
        });
      }
      return;
    }
    for (var i = 0; i < 3; i++) {
      final x = 32.0 + i * 36, y = 58.0 + i % 2 * 18;
      if (k == 'scallops') {
        oval(x - 20, y - 20, 40, 38, paper, wood);
        oval(x - 14, y - 17, 28, 10, _bread);
      } else if (k == 'mussels') {
        c.save();
        c.translate(x, y);
        c.rotate(-.38 + i * .27);
        path(
          Path()
            ..moveTo(0, -31)
            ..quadraticBezierTo(29, -11, 15, 23)
            ..quadraticBezierTo(0, 39, -17, 18)
            ..quadraticBezierTo(-27, -9, 0, -31)
            ..close(),
          const Color(0xff394954),
          ink,
        );
        line(-7, -20, 6, 20, _seaSilver, 1.2);
        c.restore();
      } else {
        final col = k == 'oysters'
            ? const Color(0xffa9a38e)
            : const Color(0xffdfc4a1);
        path(
          Path()
            ..moveTo(x, y + 23)
            ..quadraticBezierTo(x - 37, y + 4, x - 21, y - 21)
            ..quadraticBezierTo(x, y - 42, x + 22, y - 18)
            ..quadraticBezierTo(x + 34, y + 8, x, y + 23)
            ..close(),
          col,
          ink,
        );
        for (var j = 0; j < 7; j++) {
          line(x, y + 20, x - 19 + j * 6, y - 18, wood, 1.1);
        }
        if (p > .3 && k == 'oysters') oval(x - 12, y - 15, 24, 28, paper, wood);
      }
    }
  }

  void dpBottle(bool soda, double p) {
    final col = soda ? const Color(0xff654633) : const Color(0xffa9d2e3);
    path(
      Path()
        ..moveTo(54, 15)
        ..lineTo(86, 15)
        ..lineTo(86, 30)
        ..quadraticBezierTo(105, 37, 105, 51)
        ..lineTo(105, 101)
        ..quadraticBezierTo(70, 114, 35, 101)
        ..lineTo(35, 51)
        ..quadraticBezierTo(35, 37, 54, 30)
        ..close(),
      col,
      ink,
    );
    box(51, 6 - 5 * p, 38, 13, soda ? red : _seaSilver, 3, ink);
    box(
      37,
      53,
      66,
      34,
      soda ? const Color(0xffd96553) : const Color(0xffedf5f8),
      2,
      ink,
    );
    if (soda) {
      arc(const Rect.fromLTWH(48, 54, 44, 35), .4, 3.8, paper, 3);
    } else {
      path(
        Path()
          ..moveTo(70, 58)
          ..quadraticBezierTo(95, 85, 70, 85)
          ..quadraticBezierTo(45, 85, 70, 58)
          ..close(),
        blue,
      );
    }
    shine(42, 35, 7, 62);
  }

  void dpJar(bool jam, double p) {
    box(
      29,
      28,
      82,
      78,
      jam ? const Color(0xff9b4356) : const Color(0xffc2dbe4),
      15,
      ink,
    );
    oval(29, 21, 82, 17, _seaSilver, ink);
    oval(30, 18 - 13 * p, 80, 19, jam ? gold : _seaSilver, ink);
    box(30, 21 - 13 * p, 80, 8, jam ? gold : _seaSilver, 2, ink);
    box(33, 49, 74, 34, paper, 3, ink);
    if (jam) {
      for (var i = 0; i < 3; i++) {
        dot(56 + i * 15, 65 + i % 2 * 7, 9, red);
      }
      leaf(70, 55);
    } else {
      shine(39, 36, 8, 54);
    }
  }

  void dpCan(bool soup, double p) {
    box(35, 24, 70, 79, soup ? const Color(0xffdc8050) : _seaSilver, 5, ink);
    oval(35, 17, 70, 19, _seaSilver, ink);
    oval(35, 93, 70, 15, _seaSilver, ink);
    if (soup) {
      box(36, 42, 68, 40, paper, 0);
      oval(50, 50, 40, 23, red, ink);
      oval(55, 54, 30, 15, _salmonPink);
    } else {
      for (var i = 0; i < 7; i++) {
        line(39, 39 + i * 7, 101, 39 + i * 7, const Color(0xff758b98), 1);
      }
    }
    if (p > .01) {
      oval(35, 17 - 10 * p, 70, 19, _seaSilver, ink);
      arc(Rect.fromLTWH(56, 19 - 10 * p, 26, 8), 0, 6.2, ink, 1.7);
    }
  }

  void dpCarton(bool eggs, double p) {
    if (eggs) {
      poly([10, 57, 119, 57, 133, 91, 24, 91], _seaSilver, ink);
      box(24, 90, 109, 14, _seaSilver, 3, ink);
      poly(
        [10, 57, 20, 16 - 8 * p, 125, 16 - 8 * p, 119, 57],
        const Color(0xffb4c2d3),
        ink,
      );
      for (var i = 0; i < 10; i++) {
        final x = 23 + i % 5 * 21, y = 48 + i ~/ 5 * 22;
        oval(x, y, 19, 27, paper, wood);
      }
      return;
    }
    poly([32, 34, 78, 34, 106, 22, 60, 22], paper, ink);
    poly([32, 34, 78, 34, 78, 108, 32, 108], blue, ink);
    poly([78, 34, 106, 22, 106, 96, 78, 108], _seaDark, ink);
    poly([32, 34, 56, 9, 83, 9, 78, 34], paper, ink);
    poly([78, 34, 83, 9, 106, 22], _seaSilver, ink);
    box(42, 51, 28, 39, paper, 3, ink);
    shine(37, 40, 5, 56);
  }

  void dpTub(bool cottage, double p) {
    poly(
      [22, 37, 118, 37, 102, 104, 38, 104],
      cottage ? blue : _seaSilver,
      ink,
    );
    oval(22, 26, 96, 29, paper, ink);
    if (cottage)
      for (var i = 0; i < 20; i++) {
        dot(35 + i * 17 % 70, 36 + i * 11 % 13, 3, _bread);
      }
    oval(22 + 12 * p, 24 - 12 * p, 96, 25, const Color(0xffa5b9c8), ink);
    if (p > .35) oval(23, 34, 88, 19, cottage ? paper : _seaSilver, ink);
    box(42, 66, 58, 20, paper, 3);
  }

  void dpBox(bool cereal, double p) {
    final col = cereal ? gold : blue;
    poly([27, 29, 87, 29, 112, 17, 52, 17], paper, ink);
    box(27, 29, 60, 79, col, 2, ink);
    poly([87, 29, 112, 17, 112, 96, 87, 108], Color.lerp(col, ink, .2)!, ink);
    if (cereal) {
      oval(36, 55, 43, 32, paper, ink);
      for (var i = 0; i < 11; i++) {
        dot(45 + i * 13 % 28, 62 + i * 7 % 18, 3, wood);
      }
    } else {
      box(36, 48, 42, 31, paper, 3, ink);
      line(42, 56, 72, 56, _seaDark, 2);
    }
    if (p > .05) {
      poly([27, 29, 45, 11 - 7 * p, 90, 11 - 7 * p, 87, 29], paper, ink);
    }
  }

  void dpBag(bool flour, double p) {
    final col = flour ? paper : gold;
    poly([30, 20, 105, 20, 98, 35, 111, 105, 22, 105, 38, 35], col, ink);
    poly([30, 20, 105, 20, 98, 35, 38, 35], _bread, ink);
    box(40, 48, 52, 41, paper, 3, ink);
    if (flour) {
      line(66, 80, 66, 56, wood, 2);
      for (var i = 0; i < 4; i++) {
        oval(54, 55 + i * 6, 12, 6, gold, wood);
        oval(66, 55 + i * 6, 12, 6, gold, wood);
      }
    } else {
      oval(53, 58, 27, 23, blue, ink);
    }
    if (p > .1) {
      poly([38, 35, 30, 14, 105, 14, 98, 35], col, ink);
      oval(43, 21, 51, 9, _bread);
    }
  }

  void dpPacket(bool cookies, double p) {
    box(12, 37, 116, 60, blue, 6, ink);
    poly([12, 37, 24, 47, 24, 87, 12, 97], _seaDark, ink);
    poly([128, 37, 116, 47, 116, 87, 128, 97], _seaDark, ink);
    if (cookies) {
      box(25, 48, 90, 38, paper, 3, ink);
      for (var i = 0; i < 9; i++) {
        oval(29 + i * 9, 50, 12, 33, wood, ink);
        dot(33 + i * 9, 61, 1.4, _crust);
      }
    } else {
      box(33, 53, 74, 26, paper, 3, ink);
    }
    if (p > .05) poly([86, 38, 128, 37, 124, 18, 99, 27], blue, ink);
  }

  void dpSix(bool soda, double p) {
    for (var i = 0; i < 6; i++) {
      final x = 26.0 + i % 3 * 33, y = 20.0 + i ~/ 3 * 27;
      box(x, y + 7, 28, 58, soda ? green : _seaSilver, 4, ink);
      oval(x, y, 28, 13, _seaSilver, ink);
      oval(x + 10, y + 4, 9, 4, ink);
      if (soda) arc(Rect.fromLTWH(x + 4, y + 24, 19, 28), .3, 4.4, paper, 2);
    }
    if (p < .5) box(20, 19, 100, 95, const Color(0x32bed7e2), 8, _seaSilver);
  }

  void dpRoll(bool towel, double p) {
    box(41, 23, 56, 83, paper, 2, ink);
    oval(41, 15, 56, 23, paper, ink);
    oval(58, 20, 22, 12, wood, ink);
    if (towel) {
      poly([97, 29, 112 + 15 * p, 49, 112 + 15 * p, 112, 97, 106], paper, ink);
      for (var i = 0; i < 6; i++) {
        line(101, 49 + i * 9, 108 + 15 * p, 49 + i * 9, _seaSilver, 1);
      }
    } else {
      for (var i = 0; i < 10; i++) {
        line(45, 35 + i * 7, 94, 35 + i * 7, _seaSilver, 1);
      }
    }
  }

  void dpTube(bool paste, double p) {
    c.save();
    c.translate(70, 60);
    c.rotate(-.5);
    poly(
      [-53, -23, 34, -17, 45, -9, 45, 9, 34, 17, -53, 23],
      paste ? const Color(0xffb9dfe2) : paper,
      ink,
    );
    box(-55, -23, 10, 46, _seaSilver, 2, ink);
    poly([-40, -15, 23, -12, 23, 12, -40, 15], paste ? teal : gold, ink);
    box(44, -9, 13, 18, paper, 2, ink);
    box(56 + 9 * p, -10, 14, 20, _seaSilver, 3, ink);
    if (p > .3) oval(53, -5, 13, 10, paper, teal);
    c.restore();
  }

  void dpPack(String k, double p) {
    switch (k) {
      case 'bottle':
      case 'soda':
        dpBottle(k == 'soda', p);
        break;
      case 'jar':
      case 'jam':
        dpJar(k == 'jam', p);
        break;
      case 'can':
      case 'soup':
        dpCan(k == 'soup', p);
        break;
      case 'carton':
      case 'eggs':
        dpCarton(k == 'eggs', p);
        break;
      case 'container':
      case 'cottage':
        dpTub(k == 'cottage', p);
        break;
      case 'box':
      case 'cereal':
        dpBox(k == 'cereal', p);
        break;
      case 'bag':
      case 'flour':
        dpBag(k == 'flour', p);
        break;
      case 'package':
      case 'cookies':
        dpPacket(k == 'cookies', p);
        break;
      case 'sixPack':
      case 'sixSoda':
        dpSix(k == 'sixSoda', p);
        break;
      case 'loaf':
      case 'bread':
        dpBread('wheatBread', p);
        if (k == 'bread') {
          box(9, 14, 122, 94, const Color(0x22b7d7e2), 10, _seaSilver);
        }
        break;
      case 'roll':
      case 'towels':
        dpRoll(k == 'towels', p);
        break;
      case 'tube':
      case 'toothpaste':
        dpTube(k == 'toothpaste', p);
        break;
    }
  }
}

void _paintDeliPack(_D d, Word w, double motion) {
  final p = motion.clamp(0.0, 1.0).toDouble(),
      k = deliArt[w.id],
      pkg = packageArt[w.id];
  if (pkg != null) {
    d.dpPack(pkg, p);
    return;
  }
  switch (k) {
    case 'whiteBread':
    case 'wheatBread':
    case 'ryeBread':
      d.dpBread(k!, p);
      break;
    case 'smokedTurkey':
    case 'salami':
    case 'pastrami':
    case 'roastBeef':
    case 'cornedBeef':
      d.dpDeliMeat(k!, p);
      break;
    case 'american':
    case 'cheddar':
    case 'swiss':
    case 'jack':
      d.dpCheese(k!, p);
      break;
    case 'potatoSalad':
    case 'coleslaw':
    case 'pastaSalad':
      d.dpSalad(k!, p);
      break;
    case 'trout':
    case 'catfish':
    case 'salmon':
    case 'freshFish':
      d.dpFish(k!, p);
      break;
    case 'salmonSteak':
    case 'halibut':
    case 'sole':
    case 'frozenFish':
      d.dpFillet(k!, p);
      break;
    case 'crab':
    case 'lobster':
    case 'shrimp':
    case 'scallops':
    case 'mussels':
    case 'oysters':
    case 'clams':
      d.dpShell(k!, p);
      break;
  }
}

class DeliPackLab extends StatefulWidget {
  final Word word;
  const DeliPackLab({super.key, required this.word});
  @override
  State<DeliPackLab> createState() => _DeliPackLabState();
}

class _DeliPackLabState extends State<DeliPackLab> {
  double phase = 0;
  @override
  void didUpdateWidget(covariant DeliPackLab old) {
    super.didUpdateWidget(old);
    if (old.word.id != widget.word.id) phase = 0;
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.word, k = packageArt[w.id] ?? deliArt[w.id];
    final action = switch (k) {
      'bottle' ||
      'soda' ||
      'jar' ||
      'jam' ||
      'can' ||
      'soup' ||
      'tube' ||
      'toothpaste' => 'Remove / replace cap or lid',
      'container' || 'cottage' => 'Lift / lower lid',
      'box' ||
      'cereal' ||
      'bag' ||
      'flour' ||
      'package' ||
      'cookies' => 'Open / close package',
      'sixPack' || 'sixSoda' => 'Remove / replace wrapping',
      'towels' => 'Unroll / roll up',
      'loaf' ||
      'bread' ||
      'whiteBread' ||
      'wheatBread' ||
      'ryeBread' ||
      'american' ||
      'cheddar' ||
      'swiss' ||
      'jack' => 'Separate / return slice',
      'smokedTurkey' ||
      'salami' ||
      'pastrami' ||
      'roastBeef' ||
      'cornedBeef' => 'Move / return slices',
      'potatoSalad' ||
      'coleslaw' ||
      'pastaSalad' => 'Move / return serving spoon',
      'oysters' => 'Show / hide oyster interior',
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
            key: const ValueKey('deli-pack-action'),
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
