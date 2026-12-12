part of 'vector_art.dart';

const cleaningArt = <String, String>{
  't035_01': 'duster',
  't035_02': 'recycling',
  't035_03': 'ovenCleaner',
  't035_04': 'gloves',
  't035_05': 'steelWool',
  't035_06': 'rags',
  't035_07': 'ladder',
  't035_08': 'glassCleaner',
  't035_09': 'squeegee',
  't035_010': 'broom',
  't035_011': 'dustpan',
  't035_012': 'trashBags',
  't035_013': 'vacuum',
  't035_014': 'attachments',
  't035_015': 'vacuumBag',
  't035_016': 'wetMop',
  't035_017': 'dustMop',
  't035_018': 'polish',
  't035_019': 'scrubBrush',
  't035_020': 'bucket',
  't035_021': 'dishLiquid',
  't035_022': 'dishTowel',
  't035_023': 'cleanser',
  't035_024': 'sponge',
};
const choresArt = <String, String>{
  't034_0A': 'dust',
  't034_0B': 'recycle',
  't034_0C': 'cleanOven',
  't034_0D': 'washWindows',
  't034_0E': 'sweep',
  't034_0F': 'emptyBin',
  't034_0G': 'makeBed',
  't034_0H': 'putToys',
  't034_0I': 'vacuumFloor',
  't034_0J': 'mopFloor',
  't034_0K': 'polishFurniture',
  't034_0L': 'scrubFloor',
};
const houseArt = <String, String>{
  't026_01': 'plan',
  't026_02': 'backyard',
  't026_03': 'fence',
  't026_04': 'mailbox',
  't026_05': 'driveway',
  't026_06': 'garage',
  't026_07': 'garageDoor',
  't026_08': 'screenDoor',
  't026_09': 'porchLight',
  't026_010': 'doorbell',
  't026_011': 'frontDoor',
  't026_012': 'stormDoor',
  't026_013': 'steps',
  't026_014': 'walk',
  't026_015': 'frontYard',
  't026_016': 'deck',
  't026_017': 'window',
  't026_018': 'shutter',
  't026_019': 'gutter',
  't026_020': 'roof',
  't026_021': 'chimney',
  't026_022': 'antenna',
};
const gardenArt = <String, String>{
  't027_01': 'hedge',
  't027_02': 'hammock',
  't027_03': 'garbageCan',
  't027_04': 'blower',
  't027_05': 'patioFurniture',
  't027_06': 'patio',
  't027_07': 'grill',
  't027_08': 'sprinkler',
  't027_09': 'hose',
  't027_010': 'compost',
  't027_011': 'rake',
  't027_012': 'clippers',
  't027_013': 'shovel',
  't027_014': 'trowel',
  't027_015': 'shears',
  't027_016': 'wheelbarrow',
  't027_017': 'wateringCan',
  't027_018': 'flowerpot',
  't027_019': 'flower',
  't027_020': 'bush',
  't027_021': 'lawn',
  't027_0A': 'weed',
  't027_0B': 'waterPlants',
  't027_0C': 'mow',
  't027_0D': 'plantTree',
  't027_0E': 'trimHedge',
  't027_0F': 'rakeLeaves',
};
bool hasMaintenanceArt(Word w) =>
    cleaningArt.containsKey(w.id) ||
    choresArt.containsKey(w.id) ||
    houseArt.containsKey(w.id) ||
    gardenArt.containsKey(w.id);

// New art remains study-only until human visual review. Avoid scoring based
// on potentially ambiguous object variants or action poses.
extension _MaintenanceDraw on _D {
  void local(double x, double y, double scale, void Function() draw) {
    c.save();
    c.translate(x, y);
    c.scale(scale);
    draw();
    c.restore();
  }

  void bottle(String k, double p) {
    final col = switch (k) {
      'ovenCleaner' => gold,
      'glassCleaner' => _water,
      'polish' => _cream,
      'dishLiquid' => teal,
      _ => green,
    };
    if (k == 'cleanser' || k == 'polish') {
      box(45, 25, 50, 80, col, 6, ink);
      box(45, 18, 50, 13, _metal, 3, ink);
    } else if (k == 'dishLiquid') {
      path(
        Path()
          ..moveTo(56, 20)
          ..lineTo(84, 20)
          ..lineTo(99, 45)
          ..lineTo(95, 105)
          ..lineTo(45, 105)
          ..lineTo(41, 45)
          ..close(),
        col,
        ink,
      );
      box(55, 12, 30, 12, gold, 3, ink);
    } else {
      box(44, 42, 55, 63, col, 8, ink);
      box(59, 25, 25, 19, col, 2, ink);
      box(42, 16, 50, 13, gold, 3, ink);
      box(40, 26, 22, 5, ink, 2);
      line(76, 28, 67, 39, ink, 4);
      if (p > .02)
        for (var i = 0; i < 5; i++) {
          dot(36 - i * 6, 20 + (i % 2) * 5, 1.5, _water);
        }
    }
    box(51, 58, 38, 29, paper, 3, ink);
    if (k == 'glassCleaner') {
      poly([57, 64, 81, 64, 81, 81, 57, 81], _water, ink);
      line(57, 81, 81, 64, Colors.white, 2);
    } else if (k == 'dishLiquid') {
      dish(55, 65, 30, 18);
    } else if (k == 'ovenCleaner') {
      box(58, 63, 24, 19, _darkGlass, 2);
      line(62, 69, 78, 69, paper, 2);
    } else {
      dot(70, 72, 9, col, ink);
      shine(65, 65, 5, 6);
    }
  }

  void glove(double x, double y, double scale, Color col) {
    local(x, y, scale, () {
      box(-17, 4, 34, 44, col, 7, ink);
      for (var i = 0; i < 4; i++) {
        box(-17 + i * 8, -25 - (i % 2) * 7, 8, 37 + (i % 2) * 7, col, 4, ink);
      }
      c.save();
      c.translate(-15, 15);
      c.rotate(-.6);
      box(-7, -22, 11, 30, col, 5, ink);
      c.restore();
      box(-17, 39, 34, 9, _cream, 2, ink);
    });
  }

  void handled(String k, double p) {
    c.save();
    c.translate(70, 61);
    c.rotate(-.35 + .17 * p);
    line(0, k == 'trowel' ? -12 : -51, 0, 25, wood, 6);
    if (k == 'trowel') box(-7, -22, 14, 24, wood, 5, ink);
    switch (k) {
      case 'duster':
        for (var i = 0; i < 9; i++) {
          final a = -1.2 + i * .3;
          line(0, 15, math.sin(a) * 32, 55 - 13 * math.cos(a), wood, 2.5);
          oval(math.sin(a) * 27 - 6, 28, 12, 28, _copper);
        }
        box(-5, 13, 10, 16, _steel, 3, ink);
        break;
      case 'broom':
        poly([-10, 20, 10, 20, 29, 52, -29, 52], gold, ink);
        for (var i = 0; i < 12; i++) {
          line(-8 + i * 1.4, 25, -25 + i * 4.6, 49, _copper, 1);
        }
        box(-19, 26, 38, 6, red, 2, ink);
        break;
      case 'wetMop':
        box(-7, 19, 14, 9, _steel, 2, ink);
        for (var i = 0; i < 11; i++) {
          final x = -25.0 + i * 5;
          c.drawPath(
            Path()
              ..moveTo(0, 23)
              ..quadraticBezierTo(x, 35, x, 53),
            stroke(_steel, 3),
          );
        }
        break;
      case 'dustMop':
        oval(-36, 22, 72, 32, _linen, ink);
        for (var i = 0; i < 15; i++) {
          line(-31 + i * 4, 30, -31 + i * 4, 48, wood, 1.4);
        }
        box(-14, 26, 28, 10, teal, 3, ink);
        break;
      case 'squeegee':
        box(-31, 23, 62, 8, _steel, 3, ink);
        box(-34, 31, 68, 5, ink, 1);
        break;
      case 'rake':
        line(-32, 25, 32, 25, _steel, 5);
        for (var i = 0; i < 10; i++) {
          line(-31 + i * 7, 26, -31 + i * 7, 48, _steel, 2.5);
        }
        break;
      case 'shovel':
      case 'trowel':
        final width = k == 'trowel' ? 13.0 : 22.0;
        path(
          Path()
            ..moveTo(-width, 20)
            ..lineTo(width, 20)
            ..quadraticBezierTo(width + 1, 48, 0, 58)
            ..quadraticBezierTo(-width - 1, 48, -width, 20)
            ..close(),
          _metal,
          ink,
        );
        break;
    }
    c.restore();
  }

  void refuseBin(String k, double p) {
    final col = k == 'recycling' ? blue : _steel;
    poly([26, 32, 114, 32, 101, 109, 39, 109], col, ink);
    if (k == 'recycling') {
      for (var i = 0; i < 3; i++) {
        final a = i * math.pi * 2 / 3;
        c.save();
        c.translate(70, 72);
        c.rotate(a);
        poly([-7, -20, 6, -20, 6, -25, 20, -13, 6, -3, 6, -8, -7, -8], paper);
        c.restore();
      }
    } else {
      for (var i = 0; i < 6; i++) {
        line(37 + i * 13, 39, 46 + i * 9, 102, _darkGlass, 1.4);
      }
    }
    oval(23, 23 - 17 * p, 94, 16, col, ink);
    box(55, 17 - 17 * p, 30, 8, ink, 3);
  }

  void vacuumDrawing(double p) {
    oval(26, 72, 73, 32, teal, ink);
    dot(42, 96, 10, ink);
    dot(88, 96, 10, ink);
    box(43, 68, 36, 14, _metal, 4, ink);
    c.drawPath(
      Path()
        ..moveTo(76, 72)
        ..quadraticBezierTo(95, 34, 61, 22)
        ..quadraticBezierTo(44, 12, 40, 29),
      stroke(ink, 6),
    );
    line(40, 29, 17 + 8 * p, 91, _steel, 5);
    box(8 + 8 * p, 91, 35, 9, _darkGlass, 4, ink);
  }

  void bucketDrawing(double p) {
    poly([31, 39, 109, 39, 99, 106, 41, 106], gold, ink);
    oval(31, 30, 78, 23, _cream, ink);
    oval(38, 35, 64, 14, p > .03 ? _water : _darkGlass);
    arc(const Rect.fromLTWH(27, 21, 86, 63), math.pi, math.pi, _steel, 4);
  }

  void cleaning(String k, double phase) {
    final p = phase.clamp(0.0, 1.0).toDouble();
    switch (k) {
      case 'duster':
      case 'broom':
      case 'wetMop':
      case 'dustMop':
      case 'squeegee':
        handled(k, p);
        break;
      case 'recycling':
        refuseBin(k, p);
        break;
      case 'ovenCleaner':
      case 'glassCleaner':
      case 'polish':
      case 'dishLiquid':
      case 'cleanser':
        bottle(k, p);
        break;
      case 'gloves':
        glove(43, 59, .85, gold);
        glove(98, 59, .85, gold);
        break;
      case 'steelWool':
        oval(25, 38, 90, 58, _steel, ink);
        for (var i = 0; i < 14; i++) {
          arc(
            Rect.fromLTWH(30.0 + (i % 4) * 16, 41.0 + (i % 5) * 8, 34, 21),
            i * .5,
            4.7,
            ink,
            1.4,
          );
        }
        break;
      case 'rags':
        foldedFabric('blanket', p);
        local(16, 0, .7, () => foldedFabric('flatSheet', p));
        break;
      case 'ladder':
        line(50, 12, 14, 109, red, 7);
        line(88, 12, 124, 109, red, 7);
        line(50, 12, 53, 109, _steel, 5);
        line(88, 12, 87, 109, _steel, 5);
        for (var i = 0; i < 5; i++) {
          final y = 26 + i * 17;
          line(45 - i * 6, y, 93 + i * 6, y, _metal, 6);
        }
        box(46, 8, 46, 10, red, 3, ink);
        break;
      case 'dustpan':
        poly([17, 45, 101, 45, 121, 96, 20, 96], _darkGlass, ink);
        poly([24, 53, 94, 53, 110, 88, 26, 88], _steel, ink);
        line(87, 48, 121, 17, ink, 12);
        break;
      case 'trashBags':
        for (var i = 0; i < 2; i++) {
          final x = 24.0 + i * 46;
          path(
            Path()
              ..moveTo(x + 17, 32)
              ..lineTo(x + 6, 18)
              ..lineTo(x + 30, 18)
              ..lineTo(x + 22, 32)
              ..quadraticBezierTo(x + 61, 62, x + 47, 100)
              ..quadraticBezierTo(x + 20, 115, x - 2, 99)
              ..quadraticBezierTo(x - 12, 64, x + 17, 32)
              ..close(),
            _darkGlass,
            ink,
          );
          line(x + 10, 32, x + 29, 32, _steel, 3);
        }
        break;
      case 'vacuum':
        vacuumDrawing(p);
        break;
      case 'attachments':
        line(25, 18, 114, 85, _steel, 12);
        box(16, 10, 24, 15, _darkGlass, 4, ink);
        poly([15, 80, 54, 66, 66, 88, 13, 101], _darkGlass, ink);
        box(78, 91, 45, 12, _steel, 4, ink);
        break;
      case 'vacuumBag':
        poly([40, 18, 100, 18, 109, 105, 31, 105], _cream, ink);
        box(54, 27, 32, 29, wood, 3, ink);
        dot(70, 41, 9, _darkGlass, ink);
        line(40, 96, 100, 96, _steel, 1.5);
        break;
      case 'scrubBrush':
        box(23, 43, 94, 23, wood, 9, ink);
        for (var i = 0; i < 13; i++) {
          line(27 + i * 7, 64, 25 + i * 7, 86, ink, 2.5);
        }
        arc(const Rect.fromLTWH(44, 15, 52, 45), math.pi, math.pi, _steel, 7);
        break;
      case 'bucket':
        bucketDrawing(p);
        break;
      case 'dishTowel':
        towel(32, 13, 76, 96, _cream);
        for (var i = 0; i < 4; i++) {
          line(38 + i * 18, 17, 38 + i * 18, 103, red, 1.5);
        }
        break;
      case 'sponge':
        box(22, 34, 96, 56, gold, 12, ink);
        box(22, 79, 96, 13, green, 5, ink);
        for (var i = 0; i < 15; i++) {
          dot(30 + (i * 17) % 80, 43 + (i * 13) % 30, 2, _copper);
        }
        if (p > .03)
          for (var i = 0; i < 5; i++) {
            dot(
              31 + i * 19,
              21 + (i % 2) * 6,
              6,
              const Color(0x6699d4eb),
              _water,
            );
          }
        break;
    }
  }

  void chore(String k, double p) {
    box(5, 5, 130, 110, const Color(0xffedf0e7), 8);
    box(5, 89, 130, 26, _cream, 0);
    // Each action combines a distinct environment and prop with a moving arm.
    switch (k) {
      case 'dust':
        local(65, 2, .5, () => school('bookcase', 0));
        break;
      case 'recycle':
        local(65, 41, .57, () => refuseBin('recycling', p));
        break;
      case 'cleanOven':
        local(61, 32, .56, () => ovenFace(phase: p));
        break;
      case 'washWindows':
        local(59, 2, .57, () => living('window', 0));
        break;
      case 'emptyBin':
        local(64, 40, .57, () => wovenBin(false, p));
        break;
      case 'makeBed':
        local(54, 37, .6, () => bedBase(p: p));
        break;
      case 'putToys':
        local(57, 40, .6, () => kids('toyChest', p));
        break;
      case 'vacuumFloor':
        local(59, 43, .52, () => vacuumDrawing(p));
        break;
      case 'polishFurniture':
        local(61, 35, .55, () => diningTable(false, p));
        break;
      case 'scrubFloor':
        box(70, 89, 57, 16, _water, 3);
        break;
      default:
        break;
    }
    local(
      1,
      10,
      .83,
      () => person(
        44,
        41,
        work: true,
        motion: math.sin(p * math.pi * 2),
        seated: k == 'scrubFloor',
      ),
    );
    switch (k) {
      case 'dust':
        local(53, 27, .53, () => handled('duster', p));
        break;
      case 'recycle':
        local(65, 28 - 14 * p, .36, () => book('textbook'));
        break;
      case 'cleanOven':
      case 'polishFurniture':
      case 'scrubFloor':
        box(
          72 + 8 * p,
          55 + (k == 'scrubFloor' ? 30 : 0),
          23,
          10,
          gold,
          4,
          ink,
        );
        break;
      case 'washWindows':
        local(61, 5, .46, () => handled('squeegee', p));
        break;
      case 'sweep':
        local(52, 40, .62, () => handled('broom', p));
        break;
      case 'mopFloor':
        local(52, 40, .62, () => handled('wetMop', p));
        break;
      case 'emptyBin':
        local(52, 12 + 15 * p, .38, () => cleaning('trashBags', p));
        break;
      case 'makeBed':
        poly([68, 60 - 12 * p, 114, 56, 119, 75, 78, 81], _plum, ink);
        break;
      case 'putToys':
        local(56, 28 - 12 * p, .3, () => kids('ball', p));
        break;
      case 'vacuumFloor':
        line(60, 55, 79, 91, ink, 3);
        break;
    }
  }

  void houseFront({bool rear = false, double door = 0}) {
    box(6, 62, 128, 52, const Color(0xff95b986), 5);
    box(32, 35, 82, 59, _cream, 2, ink);
    poly([21, 38, 73, 7, 126, 38], _copper, ink);
    box(57, 60, 25, 34, wood, 2, ink);
    box(39, 45, 19, 20, _water, 2, ink);
    box(88, 45, 19, 20, _water, 2, ink);
    line(48, 45, 48, 65, paper, 2);
    line(97, 45, 97, 65, paper, 2);
    if (rear) {
      box(44, 94, 61, 13, wood, 1, ink);
      line(43, 100, 106, 100, _cream, 1);
    } else {
      poly([63, 94, 79, 94, 101, 114, 46, 114], _metal);
      dot(77, 77, 2, gold);
    }
    if (door > .03) {
      poly(
        [57, 60, 57 + 20 * door, 66, 57 + 20 * door, 94, 57, 94],
        _darkGlass,
        ink,
      );
    }
  }

  void doorDrawing(String k, double p) {
    box(27, 8, 86, 104, wood, 4, ink);
    box(34, 14, 72, 92, _darkGlass, 2, ink);
    final col = k == 'frontDoor' ? _cream : const Color(0xffc9e1df);
    if (p < .03) {
      box(35, 15, 70, 90, col, 2, ink);
      if (k == 'frontDoor') {
        box(43, 22, 54, 31, wood, 3, ink);
        box(43, 60, 54, 37, wood, 3, ink);
      } else if (k == 'screenDoor') {
        for (var i = 0; i < 12; i++) {
          line(38 + i * 6, 17, 38 + i * 6, 103, _steel, .7);
          line(36, 18 + i * 7, 103, 18 + i * 7, _steel, .7);
        }
      } else {
        box(40, 21, 60, 54, _water, 3, ink);
        box(40, 80, 60, 19, _cream, 3, ink);
      }
      dot(96, 66, 4, gold, ink);
    } else {
      poly(
        [35, 15, 35 + 65 * (1 - p), 22, 35 + 65 * (1 - p), 100, 35, 105],
        col,
        ink,
      );
    }
  }

  void house(String k, double p) {
    switch (k) {
      case 'plan':
        box(17, 10, 106, 100, _cream, 2, ink);
        line(70, 10, 70, 110, ink, 3);
        line(17, 48, 123, 48, ink, 3);
        line(17, 77, 70, 77, ink, 3);
        box(25, 17, 31, 20, _linen, 2, ink);
        box(80, 17, 34, 23, teal, 3, ink);
        box(78, 62, 34, 35, _porcelain, 3, ink);
        box(25, 84, 30, 18, wood, 3, ink);
        line(70, 54, 70, 67, _cream, 5);
        line(39, 48, 51, 48, _cream, 5);
        break;
      case 'backyard':
      case 'frontYard':
      case 'driveway':
      case 'walk':
        houseFront(rear: k == 'backyard');
        if (k == 'driveway') {
          poly(
            [15, 93, 36, 83, 52, 83, 40, 114, 6, 114],
            const Color(0xffb5b8bc),
            ink,
          );
        }
        if (k == 'walk') poly([63, 94, 79, 94, 107, 114, 43, 114], gold, ink);
        if (k == 'frontYard' || k == 'backyard') {
          box(8, 96, 30, 15, const Color(0xffc6d87b), 3, leafGreen);
        }
        break;
      case 'fence':
        line(12, 46, 128, 46, wood, 7);
        line(12, 86, 128, 86, wood, 7);
        for (var i = 0; i < 7; i++) {
          final x = 13 + i * 17;
          poly(
            [x, 28, x + 7, 19, x + 14, 28, x + 14, 108, x, 108],
            _cream,
            ink,
          );
        }
        break;
      case 'mailbox':
        box(65, 55, 11, 58, wood, 2, ink);
        box(28, 29, 82, 47, blue, 11, ink);
        oval(21, 29, 38, 47, _steel, ink);
        line(100, 46, 100, 15 - 7 * p, red, 4);
        box(100, 15 - 7 * p, 19, 12, red, 2, ink);
        if (p > .03) {
          box(24, 57, 43, 25, paper, 3, ink);
          poly([25, 58, 45, 73, 66, 58], _cream, ink);
        }
        break;
      case 'garage':
      case 'garageDoor':
        box(15, 32, 110, 78, _cream, 3, ink);
        if (k == 'garage') poly([8, 35, 70, 7, 132, 35], _copper, ink);
        box(25, 42, 90, 68, _darkGlass, 3, ink);
        box(27, 43, 86, 65 * (1 - p), _metal, 2, ink);
        for (var i = 1; i <= 5; i++) {
          line(
            27,
            43 + i * 12 * (1 - p),
            113,
            43 + i * 12 * (1 - p),
            _steel,
            1.4,
          );
        }
        if (p > .5) {
          box(42, 82, 57, 19, blue, 6, ink);
          box(51, 70, 39, 17, _water, 4, ink);
          dot(50, 100, 6, ink);
          dot(91, 100, 6, ink);
        }
        break;
      case 'frontDoor':
      case 'screenDoor':
      case 'stormDoor':
        doorDrawing(k, p);
        break;
      case 'porchLight':
        box(59, 8, 22, 13, ink, 2);
        poly([44, 35, 70, 15, 96, 35], _darkGlass, ink);
        if (p > .03) {
          poly([44, 82, 96, 82, 128, 115, 12, 115], const Color(0x55f1cd60));
        }
        box(47, 35, 46, 48, p > .03 ? gold : _linen, 3, ink);
        line(70, 35, 70, 83, ink, 3);
        box(43, 82, 54, 7, ink, 2);
        break;
      case 'doorbell':
        box(49, 14, 42, 94, _metal, 7, ink);
        dot(70, 56, 13, p > .03 ? gold : _porcelain, ink);
        dot(70, 24, 2, ink);
        dot(70, 98, 2, ink);
        if (p > .03) {
          arc(const Rect.fromLTWH(23, 25, 94, 65), -.7, 1.4, teal, 2);
          arc(const Rect.fromLTWH(13, 15, 114, 85), -.7, 1.4, teal, 2);
        }
        break;
      case 'steps':
        for (var i = 0; i < 4; i++) {
          final x = 18 + i * 15, y = 87 - i * 21;
          poly([x, y, 109, y, 124, y + 10, x + 15, y + 10], _cream, ink);
          box(x + 15, y + 10, 109 - x, 12, _steel, 1, ink);
        }
        break;
      case 'deck':
        poly([16, 52, 106, 27, 130, 76, 38, 100], wood, ink);
        for (var i = 0; i < 8; i++) {
          line(
            20 + i * 11,
            51 - i * 2.5,
            41 + i * 11,
            97 - i * 2.5,
            _cream,
            1.4,
          );
        }
        line(38, 100, 38, 114, wood, 5);
        line(126, 77, 126, 99, wood, 5);
        for (var i = 0; i < 5; i++) {
          line(17 + i * 21, 52 - i * 6, 17 + i * 21, 25 - i * 4, wood, 4);
        }
        line(17, 25, 101, 9, wood, 5);
        break;
      case 'window':
        living('window', p);
        break;
      case 'shutter':
        box(40, 13, 60, 94, _water, 3, ink);
        for (final x in [13, 104]) {
          box(x, 13, 23, 94, teal, 2, ink);
          for (var i = 0; i < 8; i++) {
            line(x + 3, 23 + i * 10, x + 20, 23 + i * 10, _cream, 1.5);
          }
        }
        line(70, 15, 70, 105, paper, 3);
        break;
      case 'gutter':
        poly([14, 24, 105, 24, 127, 49, 38, 49], _copper, ink);
        line(14, 48, 126, 48, _metal, 8);
        line(120, 50, 120, 105, _steel, 7);
        line(120, 105, 99, 105, _steel, 7);
        if (p > .03) waterDrops(98, 107, p, count: 2);
        break;
      case 'roof':
        poly([9, 58, 63, 12, 129, 52, 76, 98], _copper, ink);
        for (var i = 0; i < 5; i++) {
          line(19 + i * 9, 51 - i * 8, 86 + i * 10, 89 - i * 9, wood, 1.5);
        }
        break;
      case 'chimney':
        box(48, 15, 49, 90, _copper, 2, ink);
        for (var i = 0; i < 7; i++) {
          line(48, 26 + i * 11, 97, 26 + i * 11, _cream, 1.5);
          line(
            64 + i % 2 * 16,
            15 + i * 11,
            64 + i % 2 * 16,
            26 + i * 11,
            _cream,
            1.5,
          );
        }
        box(42, 10, 61, 10, _darkGlass, 2, ink);
        if (p > .03) steam(54, 5, p);
        break;
      case 'antenna':
        line(70, 18, 70, 112, _steel, 5);
        line(18, 28, 122, 28, _steel, 5);
        for (var i = 0; i < 6; i++) {
          line(
            23 + i * 18,
            12 + i % 2 * 5,
            23 + i * 18,
            44 - i % 2 * 5,
            _steel,
            3,
          );
        }
        line(70, 79, 114, 109, _steel, 3);
        break;
    }
  }

  void shrub(double x, double y, double s, {bool hedge = false}) {
    local(x, y, s, () {
      if (hedge) {
        box(0, 15, 96, 43, green, 10, ink);
      } else {
        oval(0, 15, 96, 43, green, ink);
        dot(28, 20, 20, green, ink);
        dot(63, 17, 22, leafGreen, ink);
      }
      for (var i = 0; i < 13; i++) {
        oval(8 + (i * 13) % 78, 23 + (i * 17) % 25, 10, 5, leafGreen);
      }
    });
  }

  void flowerDrawing(double x, double y, Color col, {double scale = 1}) {
    local(x, y, scale, () {
      line(0, 9, 0, 61, leafGreen, 3);
      leaf(0, 39);
      leaf(0, 47, -2.8);
      for (var i = 0; i < 6; i++) {
        final a = i * math.pi / 3;
        dot(11 * math.cos(a), 11 * math.sin(a), 9, col, ink);
      }
      dot(0, 0, 7, gold, ink);
    });
  }

  void garden(String k, double phase) {
    final p = phase.clamp(0.0, 1.0).toDouble();
    switch (k) {
      case 'hedge':
      case 'bush':
        shrub(14, 21, 1.15, hedge: k == 'hedge');
        break;
      case 'hammock':
        line(19, 12, 19, 111, wood, 8);
        line(121, 12, 121, 111, wood, 8);
        final lift = 8 * math.sin(p * math.pi * 2);
        path(
          Path()
            ..moveTo(19, 31)
            ..quadraticBezierTo(69, 117 + lift, 121, 31)
            ..quadraticBezierTo(70, 142 + lift, 19, 31)
            ..close(),
          _linen,
          ink,
        );
        line(19, 31, 29, 44, ink, 2);
        line(121, 31, 111, 44, ink, 2);
        break;
      case 'garbageCan':
        refuseBin(k, p);
        break;
      case 'blower':
        oval(24, 28, 68, 58, red, ink);
        box(37, 20, 40, 13, ink, 4);
        poly([76, 44, 125, 65, 125, 83, 73, 65], _darkGlass, ink);
        dot(53, 56, 17, _metal, ink);
        if (p > .03) {
          for (var i = 0; i < 3; i++) {
            line(121, 66 + i * 6, 137, 66 + i * 6, _steel, 2);
          }
        }
        break;
      case 'patioFurniture':
        local(5, 0, .7, () => diningTable(false, p));
        local(77, 42, .43, () => chair());
        local(1, 48, .43, () => chair());
        line(68, 9, 68, 77, _steel, 4);
        path(
          Path()
            ..moveTo(13, 39)
            ..quadraticBezierTo(70, -15, 127, 39)
            ..close(),
          gold,
          ink,
        );
        break;
      case 'patio':
        poly([15, 29, 111, 29, 130, 102, 9, 102], _cream, ink);
        for (var i = 0; i < 5; i++) {
          line(15, 30 + i * 17, 126, 30 + i * 17, wood, 1.5);
        }
        for (var i = 0; i < 5; i++) {
          line(20 + i * 19, 29, 12 + i * 27, 102, wood, 1.5);
        }
        break;
      case 'grill':
        oval(23, 37, 94, 47, _darkGlass, ink);
        oval(23, 25 - 15 * p, 94, 30, red, ink);
        box(55, 19 - 15 * p, 30, 8, ink, 3);
        line(44, 78, 34, 110, _steel, 5);
        line(93, 78, 105, 110, _steel, 5);
        dot(103, 109, 7, ink);
        line(35, 106, 101, 106, _steel, 3);
        break;
      case 'sprinkler':
        oval(24, 86, 92, 18, green, ink);
        box(52, 74, 36, 17, teal, 4, ink);
        line(70, 76, 70, 44, _steel, 6);
        line(48, 44, 92, 44, _steel, 5);
        if (p > .03) {
          for (var i = 0; i < 4; i++) {
            arc(
              Rect.fromLTWH(
                11.0 + i * 9,
                16.0 + i * 6,
                118.0 - i * 18,
                74.0 - i * 11,
              ),
              math.pi,
              math.pi,
              _water,
              2,
            );
          }
        }
        break;
      case 'hose':
        for (var i = 0; i < 4; i++) {
          arc(
            Rect.fromLTWH(
              18.0 + i * 7,
              32.0 + i * 7,
              94.0 - i * 14,
              74.0 - i * 14,
            ),
            0,
            6.1,
            leafGreen,
            5,
          );
        }
        line(103, 62, 127, 36, leafGreen, 6);
        box(119, 28, 14, 13, _metal, 3, ink);
        if (p > .03) waterDrops(130, 39, p, count: 3);
        break;
      case 'compost':
        path(
          Path()
            ..moveTo(9, 102)
            ..quadraticBezierTo(27, 60, 40, 72)
            ..quadraticBezierTo(55, 22, 75, 57)
            ..quadraticBezierTo(112, 53, 131, 102)
            ..close(),
          wood,
          ink,
        );
        for (var i = 0; i < 10; i++) {
          oval(
            22 + (i * 19) % 94,
            70 + (i * 13) % 25,
            12,
            5,
            i.isEven ? leafGreen : _cream,
          );
        }
        break;
      case 'rake':
      case 'shovel':
      case 'trowel':
        handled(k, p);
        break;
      case 'clippers':
      case 'shears':
        final a = k == 'clippers' ? 32.0 : 20.0;
        c.save();
        c.translate(70, 55);
        c.rotate(-.3);
        for (final dir in [-1, 1]) {
          c.save();
          c.rotate(dir * (.3 + p * .35));
          line(0, 0, dir * 12, a + 22, wood, 8);
          poly(
            [0, 0, dir * 6, -a - 12, dir * 16, -a - 6, dir * 10, 3],
            _metal,
            ink,
          );
          c.restore();
        }
        dot(0, 0, 5, _steel, ink);
        c.restore();
        break;
      case 'wheelbarrow':
        poly([16, 28, 111, 28, 93, 71, 37, 71], teal, ink);
        line(91, 71, 126, 96, wood, 5);
        line(57, 70, 48, 101, _steel, 5);
        dot(45, 97, 14, ink);
        dot(45, 97, 7, _metal);
        break;
      case 'wateringCan':
        c.save();
        c.translate(70, 60);
        c.rotate(-.38 * p);
        box(-35, -20, 70, 58, green, 10, ink);
        arc(const Rect.fromLTWH(-23, -48, 46, 38), math.pi, math.pi, ink, 5);
        poly([31, -5, 59, -30, 65, -25, 35, 14], green, ink);
        box(55, -35, 14, 12, _metal, 4, ink);
        c.restore();
        if (p > .03) waterDrops(125, 23, p, count: 5);
        break;
      case 'flowerpot':
        poly([39, 45, 101, 45, 91, 109, 49, 109], _copper, ink);
        box(35, 37, 70, 14, wood, 3, ink);
        oval(40, 37, 60, 7, _darkGlass);
        break;
      case 'flower':
        flowerDrawing(70, 31, _pink, scale: 1.15);
        break;
      case 'lawn':
        box(10, 21, 120, 88, green, 7, ink);
        for (var i = 0; i < 45; i++) {
          final x = 16 + (i * 23) % 108, y = 26 + (i * 17) % 78;
          line(x, y + 5, x - 2, y, leafGreen, 1.5);
        }
        break;
      case 'weed':
      case 'waterPlants':
      case 'mow':
      case 'plantTree':
      case 'trimHedge':
      case 'rakeLeaves':
        box(5, 7, 130, 106, const Color(0xffdce8ce), 5);
        box(5, 88, 130, 25, green, 0);
        local(
          0,
          10,
          .8,
          () => person(
            45,
            41,
            work: true,
            motion: math.sin(p * math.pi * 2),
            seated: k == 'weed' || k == 'plantTree',
          ),
        );
        if (k == 'weed') {
          flowerDrawing(105, 67, _pink, scale: .55);
          line(74, 83, 78, 67 - 12 * p, leafGreen, 3);
        }
        if (k == 'waterPlants') {
          local(52, 30, .53, () => garden('wateringCan', p));
          flowerDrawing(119, 79, red, scale: .45);
        }
        if (k == 'mow') {
          box(75 + 8 * p, 78, 48, 19, red, 6, ink);
          dot(83 + 8 * p, 100, 7, ink);
          dot(118 + 8 * p, 100, 7, ink);
          line(75 + 8 * p, 82, 57, 49, ink, 4);
        }
        if (k == 'plantTree') {
          line(101, 98, 101, 41, wood, 5);
          shrub(78, 25, .48);
          local(53, 48, .44, () => handled('shovel', p));
        }
        if (k == 'trimHedge') {
          shrub(77, 58, .56, hedge: true);
          local(54, 20, .47, () => garden('clippers', p));
        }
        if (k == 'rakeLeaves') {
          local(53, 35, .62, () => handled('rake', p));
          for (var i = 0; i < 5; i++) {
            oval(76 + i * 10, 97 - (i % 2) * 6, 11, 4, _copper);
          }
        }
        break;
    }
  }
}

void _paintMaintenance(_D d, Word w, double motion) {
  final p = motion.clamp(0.0, 1.0).toDouble(),
      clean = cleaningArt[w.id],
      chore = choresArt[w.id],
      house = houseArt[w.id],
      garden = gardenArt[w.id];
  if (clean != null) {
    d.cleaning(clean, p);
  } else if (chore != null) {
    d.chore(chore, p);
  } else if (house != null) {
    d.house(house, p);
  } else if (garden != null) {
    d.garden(garden, p);
  }
}

const houseNodes = <VectorNode>[
  VectorNode('t026_06', Rect.fromLTWH(42, 177, 166, 149), backgroundArt: true),
  VectorNode('t026_020', Rect.fromLTWH(225, 70, 407, 93), backgroundArt: true),
  VectorNode('t026_021', Rect.fromLTWH(559, 15, 62, 52), backgroundArt: true),
  VectorNode(
    't026_011',
    Rect.fromLTWH(350, 191, 106, 137),
    backgroundArt: true,
  ),
  VectorNode('t026_017', Rect.fromLTWH(493, 184, 143, 97), backgroundArt: true),
  VectorNode('t026_04', Rect.fromLTWH(20, 351, 114, 133)),
  VectorNode('t026_03', Rect.fromLTWH(150, 388, 195, 100), backgroundArt: true),
  VectorNode(
    't026_016',
    Rect.fromLTWH(461, 349, 313, 139),
    backgroundArt: true,
  ),
];
const gardenNodes = <VectorNode>[
  VectorNode('t027_01', Rect.fromLTWH(15, 10, 234, 126)),
  VectorNode('t027_02', Rect.fromLTWH(264, 10, 248, 145)),
  VectorNode('t027_07', Rect.fromLTWH(548, 18, 230, 160)),
  VectorNode('t027_05', Rect.fromLTWH(18, 150, 234, 175)),
  VectorNode('t027_08', Rect.fromLTWH(282, 178, 223, 149)),
  VectorNode('t027_016', Rect.fromLTWH(537, 195, 236, 141)),
  VectorNode('t027_03', Rect.fromLTWH(20, 344, 159, 143)),
  VectorNode('t027_017', Rect.fromLTWH(201, 353, 175, 133)),
  VectorNode('t027_019', Rect.fromLTWH(401, 346, 173, 140)),
  VectorNode('t027_020', Rect.fromLTWH(597, 355, 177, 131)),
];

/// One connected facade, rather than floating icons for roof, garage and door.
class _HouseFacadeBackground extends CustomPainter {
  const _HouseFacadeBackground();
  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.scale(size.width / 800, size.height / 500);
    final d = _D(c, modeled: true);
    d.box(0, 0, 800, 500, const Color(0xffd3e7e8), 0);
    d.box(0, 306, 800, 194, const Color(0xffa6bb83), 0);
    d.box(204, 153, 473, 184, const Color(0xffe6d1aa), 3, ink);
    for (var i = 0; i < 9; i++) {
      d.line(
        207,
        166 + i * 18,
        675,
        166 + i * 18,
        const Color(0xffc8aa82),
        1.1,
      );
    }
    d.box(559, 13, 62, 92, const Color(0xffab7258), 2, ink);
    for (var i = 0; i < 6; i++) {
      d.line(560, 26 + i * 12, 619, 26 + i * 12, const Color(0xffe5c4a1), 1.5);
      d.line(
        579 + i % 2 * 20,
        15 + i * 12,
        579 + i % 2 * 20,
        26 + i * 12,
        const Color(0xffe5c4a1),
        1,
      );
    }
    d.poly([178, 166, 434, 43, 700, 166], const Color(0xff786653), ink);
    for (var i = 0; i < 6; i++) {
      final y = 82.0 + i * 14, x = 434 - (y - 43) * 2.07;
      d.line(x, y, 434 + (y - 43) * 2.07, y, const Color(0xffaf9578), 1.5);
    }
    d.box(179, 161, 520, 9, const Color(0xff695642), 2, ink);
    // Attached garage and paved approach.
    d.box(27, 180, 187, 157, const Color(0xffead9bd), 3, ink);
    d.poly([18, 182, 118, 127, 218, 182], const Color(0xff8b735e), ink);
    d.box(42, 190, 166, 136, const Color(0xffd4c6ac), 4, ink);
    for (var i = 0; i < 6; i++) {
      d.line(47, 207 + i * 18, 203, 207 + i * 18, const Color(0xff978872), 1.4);
    }
    d.poly(
      [45, 326, 203, 326, 250, 499, 1, 499],
      const Color(0xffc8c4b5),
      const Color(0xffa5a394),
    );
    // Front door, window and shutters are the actual interactive elements.
    d.box(343, 182, 120, 154, wood, 5, ink);
    d.box(350, 191, 106, 137, const Color(0xff567c70), 3, ink);
    d.box(361, 203, 84, 48, const Color(0xff83a99b), 2, ink);
    d.box(361, 264, 84, 53, const Color(0xff6b9184), 2, ink);
    d.dot(439, 261, 4, gold, ink);
    d.box(486, 175, 157, 113, wood, 4, ink);
    d.box(493, 184, 143, 97, const Color(0xffaacdd7), 2, ink);
    d.line(564, 186, 564, 279, paper, 5);
    d.line(495, 233, 634, 233, paper, 5);
    d.poly([349, 330, 457, 330, 442, 345, 337, 345], _metal, ink);
    d.poly(
      [342, 345, 448, 345, 474, 499, 310, 499],
      const Color(0xffd9d1bb),
      const Color(0xffb7aa94),
    );
    // Deck projects from the right side of the house; planks share a perspective.
    d.poly(
      [465, 329, 675, 329, 779, 450, 474, 485],
      const Color(0xffbc956f),
      ink,
    );
    for (var i = 0; i < 9; i++) {
      d.line(
        468 + i * 24,
        332,
        480 + i * 32,
        482 - i * 4,
        const Color(0xff87694e),
        1.4,
      );
    }
    d.line(474, 485, 779, 450, wood, 7);
    d.line(477, 484, 477, 499, wood, 5);
    d.line(773, 451, 773, 486, wood, 5);
    // Fence actually stands in the foreground.
    d.line(147, 421, 346, 421, wood, 6);
    d.line(147, 459, 346, 459, wood, 6);
    for (var i = 0; i < 8; i++) {
      final x = 151 + i * 25;
      d.poly(
        [x, 408, x + 9, 390, x + 18, 408, x + 18, 488, x, 488],
        _cream,
        ink,
      );
    }
    c.restore();
  }

  @override
  bool shouldRepaint(covariant _HouseFacadeBackground old) => false;
}

class _OutdoorBackground extends CustomPainter {
  const _OutdoorBackground();
  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.scale(size.width / 800, size.height / 500);
    final d = _D(c);
    d.box(0, 0, 800, 500, const Color(0xffcfe7f1), 0);
    d.box(0, 150, 800, 350, const Color(0xffb2cc94), 0);
    d.dot(692, 65, 36, gold);
    d.poly(
      [10, 145, 251, 145, 265, 329, 0, 329],
      const Color(0xffdac7aa),
      const Color(0xffa89c83),
    );
    for (var i = 0; i < 5; i++) {
      d.line(1, 166 + i * 34, 255, 166 + i * 34, const Color(0xffb9ab91), 1.1);
    }
    d.poly(
      [540, 16, 800, 16, 800, 185, 521, 185],
      const Color(0xffddd3b9),
      const Color(0xffb9aa8c),
    );
    for (var i = 0; i < 4; i++) {
      d.line(539, 45 + i * 34, 800, 45 + i * 34, const Color(0xffb9aa8c), 1.1);
    }
    for (var i = 0; i < 28; i++) {
      d.line(
        (i * 59) % 800,
        245 + (i * 37) % 245,
        (i * 59) % 800 + 4,
        238 + (i * 37) % 245,
        green,
        2,
      );
    }
    c.restore();
  }

  @override
  bool shouldRepaint(covariant _OutdoorBackground old) => false;
}

class MaintenanceLab extends StatefulWidget {
  final Word word;
  const MaintenanceLab({super.key, required this.word});
  @override
  State<MaintenanceLab> createState() => _MaintenanceLabState();
}

class _MaintenanceLabState extends State<MaintenanceLab> {
  double phase = 0;
  @override
  void didUpdateWidget(covariant MaintenanceLab old) {
    super.didUpdateWidget(old);
    if (old.word.id != widget.word.id) phase = 0;
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.word,
        k = cleaningArt[w.id] ?? houseArt[w.id] ?? gardenArt[w.id] ?? '';
    final action = choresArt.containsKey(w.id)
        ? 'Demonstrate action'
        : switch (k) {
            'duster' ||
            'broom' ||
            'wetMop' ||
            'dustMop' ||
            'squeegee' ||
            'rake' ||
            'shovel' ||
            'trowel' ||
            'clippers' ||
            'shears' => 'Move tool',
            'ovenCleaner' || 'glassCleaner' => 'Spray / stop',
            'recycling' || 'garbageCan' || 'grill' => 'Lift / lower lid',
            'vacuum' => 'Move vacuum',
            'bucket' => 'Fill / empty',
            'sponge' => 'Show / hide bubbles',
            'mailbox' ||
            'garage' ||
            'garageDoor' ||
            'frontDoor' ||
            'screenDoor' ||
            'stormDoor' => 'Open / close',
            'porchLight' => 'Light on / off',
            'doorbell' => 'Press / release',
            'gutter' ||
            'sprinkler' ||
            'hose' ||
            'wateringCan' => 'Water on / off',
            'chimney' => 'Show / hide smoke',
            'hammock' => 'Rock / reset',
            'blower' => 'Blow / stop',
            'weed' ||
            'waterPlants' ||
            'mow' ||
            'plantTree' ||
            'trimHedge' ||
            'rakeLeaves' => 'Demonstrate action',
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
                : const Duration(milliseconds: 560),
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
            key: const ValueKey('maintenance-action'),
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
