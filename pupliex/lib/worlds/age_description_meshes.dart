import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'mesh_world.dart';

/// Contextual, study-only age and physical-description examples. Exact ages
/// and subjective physical attributes cannot be inferred reliably from a face.
const ageDescriptionMeshIds = <String>{
  't016_01',
  't016_02',
  't016_03',
  't016_04',
  't016_05',
  't016_06',
  't016_07',
  't016_08',
  't016_09',
  't016_010',
  't016_011',
  't016_012',
  't016_013',
  't016_014',
  't016_015',
  't016_016',
  't016_017',
  't016_018',
  't016_019',
  't016_020',
  't016_021',
  't016_022',
  't016_023',
  't016_024',
  't016_025',
  't016_027',
};
const _skin = Color(0xffbf906e),
    _deepSkin = Color(0xff986746),
    _lightSkin = Color(0xffdbad8c),
    _hair = Color(0xff40342d),
    _gray = Color(0xffaeb2b3),
    _teal = Color(0xff438e87),
    _blue = Color(0xff557fa6),
    _violet = Color(0xff8274ab),
    _trousers = Color(0xff465b69),
    _shoe = Color(0xff3c4146),
    _cream = Color(0xffeee3cf),
    _gold = Color(0xffd8ad56);

List<MeshFace> ageDescriptionFaces(String id) =>
    ageDescriptionMeshIds.contains(id)
    ? studyGeometryCache.putIfAbsent(
        id,
        () => List.unmodifiable(_build(id).faces),
      )
    : const [];

void _oval(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double rx,
  double ry,
  double rz,
  Color color, {
  int n = 12,
  int bands = 6,
}) {
  final rings = [
    for (var j = 0; j <= bands; j++)
      [
        for (var i = 0; i < n; i++)
          V3(
            x +
                rx *
                    math.max(.015, math.sin(j * math.pi / bands)) *
                    math.cos(i * 2 * math.pi / n),
            y +
                ry *
                    math.max(.015, math.sin(j * math.pi / bands)) *
                    math.sin(i * 2 * math.pi / n),
            z - rz * math.cos(j * math.pi / bands),
          ),
      ],
  ];
  b.face(rings.first.reversed.toList(), color, id: id);
  b.face(rings.last, color, id: id);
  for (var j = 0; j < bands; j++) {
    for (var i = 0; i < n; i++) {
      final k = (i + 1) % n;
      b.face(
        [rings[j][i], rings[j][k], rings[j + 1][k], rings[j + 1][i]],
        color,
        id: id,
      );
    }
  }
}

void _limb(
  MeshBuilder b,
  String id,
  V3 a,
  V3 c,
  double r0,
  double r1,
  Color color,
) {
  final axis = (c - a).normal;
  if (axis.dot(axis) == 0) return;
  final u = axis
      .cross(axis.z.abs() > .8 ? const V3(1, 0, 0) : const V3(0, 0, 1))
      .normal;
  final v = axis.cross(u).normal;
  List<V3> ring(V3 p, double r) => [
    for (var i = 0; i < 10; i++)
      V3(
        p.x +
            r *
                (u.x * math.cos(i * math.pi / 5) +
                    v.x * math.sin(i * math.pi / 5)),
        p.y +
            r *
                (u.y * math.cos(i * math.pi / 5) +
                    v.y * math.sin(i * math.pi / 5)),
        p.z +
            r *
                (u.z * math.cos(i * math.pi / 5) +
                    v.z * math.sin(i * math.pi / 5)),
      ),
  ];
  final low = ring(a, r0), high = ring(c, r1);
  b.face(low.reversed.toList(), color, id: id);
  b.face(high, color, id: id);
  for (var i = 0; i < 10; i++) {
    final j = (i + 1) % 10;
    b.face([low[i], low[j], high[j], high[i]], color, id: id);
  }
}

/// Proportional standing figure, facing +y. Vary silhouette and anatomy rather
/// than using skin tone or clothing color as a proxy for age or body size.
void _person(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double height, {
  double head = .17,
  double build = 1,
  double age = 0,
  bool longHair = false,
  bool pregnant = false,
  bool toddler = false,
  Color skin = _skin,
  Color shirt = _teal,
}) {
  final hr = height * head;
  final neck = height - 2 * hr;
  final waist = neck * .57;
  final shoulder = neck * .88;
  final width = height * .116 * build;
  final depth = height * .063 * build;
  final leg = waist * .90;
  final hair = age > .70 ? _gray : _hair;
  _oval(
    b,
    id,
    x,
    y,
    waist + (.32 * (neck - waist)),
    width,
    depth,
    (neck - waist) * .57,
    shirt,
  );
  if (pregnant) {
    _oval(
      b,
      id,
      x,
      y + depth * .68,
      waist + (neck - waist) * .21,
      width * .92,
      depth * 1.22,
      (neck - waist) * .39,
      shirt,
    );
  }
  _oval(
    b,
    id,
    x,
    y,
    waist * .98,
    width * .83,
    depth * .89,
    waist * .14,
    _trousers,
  );
  for (final side in [-1.0, 1.0]) {
    final hip = V3(x + side * width * .45, y, waist * .93);
    final knee = V3(x + side * width * .52, y + .025 * height, leg * .48);
    final ankle = V3(
      x + side * width * (toddler ? .76 : .54),
      y,
      height * .055,
    );
    _limb(b, id, hip, knee, width * .43, width * .33, _trousers);
    _limb(b, id, knee, ankle, width * .33, width * .25, _trousers);
    _oval(
      b,
      id,
      ankle.x,
      y + height * .035,
      height * .035,
      width * .34,
      height * .064,
      height * .035,
      _shoe,
    );
    final sh = V3(x + side * width * .87, y, shoulder);
    final elbow = V3(
      x + side * width * 1.42,
      y + (toddler ? .06 : 0) * height,
      waist + height * .07,
    );
    final hand = V3(
      x + side * width * (toddler ? 1.65 : 1.33),
      y + height * .025,
      waist - height * .06,
    );
    _limb(b, id, sh, elbow, width * .28, width * .23, shirt);
    _limb(b, id, elbow, hand, width * .21, width * .17, skin);
    _oval(
      b,
      id,
      hand.x,
      hand.y,
      hand.z,
      width * .22,
      width * .17,
      height * .035,
      skin,
      n: 10,
      bands: 4,
    );
  }
  b.cylinder(
    x,
    y,
    neck - height * .055,
    hr * .40,
    height * .085,
    skin,
    id: id,
    sides: 12,
  );
  final cz = height - hr;
  _oval(b, id, x, y, cz, hr * .82, hr * .71, hr, skin, n: 16, bands: 8);
  if (longHair) {
    _oval(
      b,
      id,
      x,
      y - hr * .45,
      cz - hr * .30,
      hr * .94,
      hr * .46,
      hr * 1.33,
      hair,
    );
    for (final side in [-1.0, 1.0]) {
      _oval(
        b,
        id,
        x + side * hr * .73,
        y - hr * .02,
        cz - hr * .30,
        hr * .21,
        hr * .36,
        hr * 1.0,
        hair,
      );
    }
  }
  _oval(
    b,
    id,
    x,
    y - hr * .07,
    cz + hr * .60,
    hr * .86,
    hr * .73,
    hr * .44,
    hair,
    n: 16,
    bands: 8,
  );
  for (final side in [-1.0, 1.0]) {
    _oval(
      b,
      id,
      x + side * hr * .79,
      y,
      cz,
      hr * .15,
      hr * .17,
      hr * .24,
      skin,
      n: 10,
      bands: 4,
    );
    _oval(
      b,
      id,
      x + side * hr * .29,
      y + hr * .67,
      cz + hr * .12,
      hr * .10,
      hr * .045,
      hr * .055,
      _hair,
      n: 10,
      bands: 4,
    );
    if (age > .5) {
      b.box(
        x + side * hr * .29 - hr * .11,
        y + hr * .67,
        cz + hr * .28,
        hr * .22,
        hr * .024,
        hr * .025,
        _hair,
        id: id,
      );
    }
  }
  _oval(
    b,
    id,
    x,
    y + hr * .69,
    cz - hr * .10,
    hr * .10,
    hr * .13,
    hr * .18,
    skin,
    n: 10,
    bands: 4,
  );
  _oval(
    b,
    id,
    x,
    y + hr * .60,
    cz - hr * .40,
    hr * .23,
    hr * .035,
    hr * .035,
    const Color(0xff9f6657),
    n: 10,
    bands: 4,
  );
}

void _baby(MeshBuilder b, String id) {
  // Seated infant with visibly infant-like head-to-body ratio, bent legs,
  // joined hands and a diaper. No assumption of a standing infant.
  _oval(b, id, 0, 0, .35, .40, .31, .35, _cream);
  _oval(b, id, 0, 0, .67, .36, .27, .39, _teal);
  for (final side in [-1.0, 1.0]) {
    _limb(
      b,
      id,
      V3(side * .23, 0, .35),
      V3(side * .41, .30, .17),
      .15,
      .13,
      _lightSkin,
    );
    _oval(b, id, side * .40, .46, .15, .15, .20, .12, _lightSkin);
    _limb(
      b,
      id,
      V3(side * .28, .02, .79),
      V3(side * .22, .37, .50),
      .10,
      .08,
      _lightSkin,
    );
    _oval(b, id, side * .22, .41, .50, .10, .10, .10, _lightSkin);
  }
  _oval(b, id, 0, 0, 1.20, .43, .37, .45, _lightSkin, n: 16, bands: 8);
  _oval(b, id, -.08, -.04, 1.57, .20, .21, .09, _hair);
  for (final side in [-1.0, 1.0]) {
    _oval(b, id, side * .39, 0, 1.19, .085, .10, .12, _lightSkin);
    _oval(b, id, side * .14, .34, 1.24, .05, .028, .04, _hair);
  }
  _oval(b, id, 0, .36, 1.10, .09, .03, .035, const Color(0xffaf7066));
}

const _digits = <List<String>>[
  ['111', '101', '101', '101', '111'],
  ['010', '110', '010', '010', '111'],
  ['110', '001', '111', '100', '111'],
  ['111', '001', '111', '001', '111'],
  ['101', '101', '111', '001', '001'],
  ['111', '100', '111', '001', '111'],
  ['111', '100', '111', '101', '111'],
  ['111', '001', '010', '010', '010'],
  ['111', '101', '111', '101', '111'],
  ['111', '101', '111', '001', '111'],
];

/// Exact ages require an explicit contextual numeral, not visual guessing.
/// Numerals are on an independent study sign, never an answer-free quiz asset.
void _ageSign(MeshBuilder b, String id, String age) {
  b.box(.58, .23, 0, .12, .12, .50, _gold, id: id);
  b.box(.36, .20, .48, .54, .095, .38, _cream, id: id);
  const cell = .052;
  for (var k = 0; k < age.length; k++) {
    final rows = _digits[int.parse(age[k])];
    for (var j = 0; j < 5; j++) {
      for (var i = 0; i < 3; i++) {
        if (rows[j][i] == '1') {
          b.box(
            .43 + k * .22 + i * cell,
            .299,
            .55 + (4 - j) * cell,
            cell * .88,
            .022,
            cell * .88,
            _hair,
            id: id,
          );
        }
      }
    }
  }
}

void _comparison(
  MeshBuilder b,
  String id,
  double target, {
  double build = 1,
  bool compareHeight = true,
}) {
  b.box(-1.16, -.52, 0, 2.32, 1.04, .075, _cream, id: id);
  // Identical clothing, head proportions and skin on both examples.
  _person(b, id, -.54, 0, target, head: .137, build: build, shirt: _teal);
  _person(b, id, .54, 0, 2.0, head: .137, shirt: _blue);
  if (compareHeight) {
    b.box(1.00, -.30, .08, .045, .045, 2.25, _gold, id: id);
    for (var i = 1; i <= 8; i++) {
      b.box(.89, -.30, .08 + i * .25, .14, .045, .018, _gold, id: id);
    }
  }
  // Non-text pointer identifies the comparison subject for study.
  b.box(-.72, .44, .078, .36, .055, .028, _gold, id: id);
  b.face(
    [
      const V3(-.66, .42, .11),
      const V3(-.42, .42, .11),
      const V3(-.54, .23, .11),
    ],
    _gold,
    id: id,
  );
}

// These are contextual examples, not rules for identifying people by appearance.
String? ageContextNote(String id) => switch (id) {
  't016_023' => 'A personal opinion about appearance, not an objective trait.',
  't016_024' =>
    'An affectionate opinion; people may find different things cute.',
  't016_025' => 'A wheelchair and ramp are examples of mobility access, not every disability.',
  't016_027' => 'Hearing aids and visual communication are examples, not universal signs of deafness.',
  _ => null,
};
const _rose = Color(0xffc86b78), _metal = Color(0xff94b0b5);
void _heartOpinion(MeshBuilder b, String id, double x, double y, double z) {
  _oval(b, id, x - .09, y, z + .045, .11, .055, .11, _rose);
  _oval(b, id, x + .09, y, z + .045, .11, .055, .11, _rose);
  b.face(
    [
      V3(x - .18, y + .04, z + .045),
      V3(x + .18, y + .04, z + .045),
      V3(x, y + .04, z - .19),
    ],
    _rose,
    id: id,
  );
}

void _opinionBubble(MeshBuilder b, String id, double x, double y, double z) {
  _oval(b, id, x, y, z, .34, .10, .28, _cream);
  b.face(
    [V3(x - .12, y, z - .17), V3(x + .04, y, z - .17), V3(x - .17, y, z - .37)],
    _cream,
    id: id,
  );
  _heartOpinion(b, id, x, y + .11, z + .02);
}

void _appearanceScene(MeshBuilder b, String id, {required bool affectionate}) {
  b.box(-1.18, -.62, 0, 2.36, 1.24, .075, _cream, id: id);
  _person(b, id, -.52, -.12, 2.0, head: .137, shirt: _blue, skin: _deepSkin);
  // One fictional observer reacts, so the artwork does not grade faces.
  if (affectionate) {
    _person(b, id, .54, .05, 1.22, head: .22, toddler: true, shirt: _violet);
    // Soft toy held close to the child gives the affection a concrete context.
    _oval(b, id, .54, .32, .69, .13, .075, .15, _gold);
    _oval(b, id, .54, .32, .88, .13, .075, .12, _gold);
    for (final s in [-1.0, 1.0]) {
      _oval(b, id, .54 + s * .10, .32, .97, .055, .05, .055, _gold);
      _oval(b, id, .54 + s * .055, .395, .89, .018, .014, .018, _hair);
    }
    _opinionBubble(b, id, -.27, .12, 2.16);
  } else {
    _person(
      b,
      id,
      .54,
      .05,
      1.92,
      head: .137,
      shirt: _violet,
      skin: _lightSkin,
    );
    _opinionBubble(b, id, .54, .12, 2.25);
    // Directional pointer on floor links the speaker's opinion to the other adult.
    b.box(-.31, .43, .078, .58, .035, .02, _gold, id: id);
    b.face(
      [
        const V3(-.46, .45, .10),
        const V3(-.28, .55, .10),
        const V3(-.28, .35, .10),
      ],
      _gold,
      id: id,
    );
  }
}

void _wheel(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double radius,
) {
  // Hollow tyre and rim around a horizontal axle; independent spokes.
  for (var i = 0; i < 24; i++) {
    final a = i * math.pi / 12, c = (i + 1) * math.pi / 12;
    V3 p(double angle, double r, double side) =>
        V3(x + side, y + r * math.cos(angle), z + r * math.sin(angle));
    for (final side in [-.045, .045]) {
      b.face(
        [
          p(a, radius, side),
          p(c, radius, side),
          p(c, radius * .82, side),
          p(a, radius * .82, side),
        ],
        _shoe,
        id: id,
      );
    }
    b.face(
      [
        p(a, radius, -.045),
        p(c, radius, -.045),
        p(c, radius, .045),
        p(a, radius, .045),
      ],
      _shoe,
      id: id,
    );
    b.face(
      [
        p(a, radius * .82, -.045),
        p(c, radius * .82, -.045),
        p(c, radius * .82, .045),
        p(a, radius * .82, .045),
      ],
      _metal,
      id: id,
    );
    if (i % 4 == 0) {
      _limb(b, id, V3(x, y, z), p(a, radius * .82, 0), .016, .016, _metal);
    }
  }
  _limb(b, id, V3(x - .075, y, z), V3(x + .075, y, z), .055, .055, _metal);
}

void _mobilityScene(MeshBuilder b, String id) {
  b.box(-1.26, -.82, 0, 2.52, 1.64, .075, _cream, id: id);
  // Seated adult with functional footplate and side wheels.
  b.box(-.32, -.23, .66, .64, .55, .07, _shoe, id: id);
  b.box(-.32, -.26, .73, .64, .07, .49, _blue, id: id);
  for (final s in [-1.0, 1.0]) {
    final x = s * .39;
    _wheel(b, id, x, -.06, .48, .40);
    _wheel(b, id, x, .43, .22, .14);
    _limb(b, id, V3(x, -.06, .48), V3(x, .43, .22), .038, .038, _metal);
    _limb(b, id, V3(x, -.06, .48), V3(x, -.06, .79), .038, .038, _metal);
    _limb(b, id, V3(x, -.17, .93), V3(x, .28, .93), .034, .034, _shoe);
    _limb(
      b,
      id,
      V3(s * .14, 0, .77),
      V3(s * .14, .35, .77),
      .10,
      .09,
      _trousers,
    );
    _limb(
      b,
      id,
      V3(s * .14, .35, .77),
      V3(s * .14, .45, .34),
      .09,
      .065,
      _trousers,
    );
    _oval(b, id, s * .14, .51, .32, .09, .14, .065, _shoe);
    _limb(
      b,
      id,
      V3(s * .18, -.05, 1.17),
      V3(s * .30, .12, .96),
      .073,
      .065,
      _teal,
    );
    _limb(
      b,
      id,
      V3(s * .30, .12, .96),
      V3(s * .28, .32, .95),
      .06,
      .046,
      _skin,
    );
  }
  b.box(-.25, .35, .23, .50, .26, .055, _metal, id: id);
  _oval(b, id, 0, -.06, 1.05, .23, .15, .30, _teal);
  _oval(b, id, 0, -.06, 1.52, .19, .17, .23, _skin);
  _oval(b, id, 0, -.09, 1.69, .20, .16, .08, _hair);
  for (final s in [-1.0, 1.0]) {
    _oval(b, id, s * .063, .10, 1.56, .023, .015, .022, _hair);
  }
  // Access ramp beside the chair, a separate example of inclusive design.
  b.box(.72, -.69, .075, .51, .41, .29, _metal, id: id);
  b.face(
    [
      const V3(.72, -.28, .365),
      const V3(1.23, -.28, .365),
      const V3(1.23, .75, .075),
      const V3(.72, .75, .075),
    ],
    _metal,
    id: id,
  );
  b.face(
    [
      const V3(.72, -.28, .075),
      const V3(.72, -.28, .365),
      const V3(.72, .75, .075),
    ],
    _metal,
    id: id,
  );
  b.face(
    [
      const V3(1.23, -.28, .075),
      const V3(1.23, .75, .075),
      const V3(1.23, -.28, .365),
    ],
    _metal,
    id: id,
  );
}

void _hearingScene(MeshBuilder b, String id) {
  // A neutral adult with a visible behind-the-ear hearing aid, paired with a
  // conversation partner and visual message card. No diagnosis from looks.
  b.box(-1.23, -.57, 0, 2.46, 1.14, .075, _cream, id: id);
  _person(b, id, -.52, 0, 2.0, head: .137, shirt: _teal);
  _person(b, id, .54, 0, 1.92, head: .137, skin: _deepSkin, shirt: _violet);
  // Enlarged ear device on the outside of the head, with curved tubing.
  _oval(b, id, -.76, -.055, 1.76, .054, .062, .10, _gold);
  _limb(
    b,
    id,
    const V3(-.76, -.005, 1.83),
    const V3(-.77, .06, 1.84),
    .018,
    .018,
    _gold,
  );
  _limb(
    b,
    id,
    const V3(-.77, .06, 1.84),
    const V3(-.74, .10, 1.76),
    .018,
    .012,
    _metal,
  );
  // Visual communication board between two people.
  b.box(-.21, .31, .88, .42, .055, .45, _cream, id: id);
  for (var i = 0; i < 3; i++) {
    b.box(-.15, .37, 1.00 + i * .085, .30, .018, .025, _blue, id: id);
  }
  _limb(
    b,
    id,
    const V3(.38, .08, 1.07),
    const V3(.18, .30, 1.10),
    .055,
    .045,
    _deepSkin,
  );
}

MeshBuilder _build(String id) {
  final b = MeshBuilder();
  switch (id) {
    case 't016_01':
      _person(b, id, -.44, 0, 1.30, head: .19, shirt: _teal);
      _person(
        b,
        id,
        .44,
        0,
        1.48,
        head: .18,
        longHair: true,
        skin: _deepSkin,
        shirt: _violet,
      );
      break;
    case 't016_02':
      _baby(b, id);
      break;
    case 't016_03':
      _person(b, id, 0, 0, 1.03, head: .23, toddler: true);
      break;
    case 't016_04':
      _person(b, id, 0, 0, 1.32, head: .19, shirt: _blue);
      _ageSign(b, id, '6');
      break;
    case 't016_05':
      _person(b, id, 0, 0, 1.53, head: .17, longHair: true, shirt: _violet);
      _ageSign(b, id, '10');
      break;
    case 't016_06':
      _person(b, id, -.48, 0, 1.70, head: .15, shirt: _teal);
      _person(
        b,
        id,
        .48,
        0,
        1.83,
        head: .145,
        longHair: true,
        skin: _deepSkin,
        shirt: _violet,
      );
      break;
    case 't016_07':
      _person(b, id, 0, 0, 1.70, head: .15, shirt: _blue);
      _ageSign(b, id, '13');
      break;
    case 't016_08':
      _person(b, id, 0, 0, 1.91, head: .139, longHair: true, shirt: _violet);
      _ageSign(b, id, '19');
      break;
    case 't016_09':
      _person(b, id, -.49, 0, 2.03, head: .136, skin: _deepSkin, shirt: _blue);
      _person(
        b,
        id,
        .49,
        0,
        1.94,
        head: .137,
        longHair: true,
        skin: _lightSkin,
        shirt: _teal,
      );
      break;
    case 't016_010':
      _person(b, id, 0, 0, 1.98, head: .137, longHair: true, shirt: _teal);
      break;
    case 't016_011':
      _person(b, id, 0, 0, 2.03, head: .136, shirt: _blue);
      break;
    case 't016_012':
      _person(b, id, 0, 0, 1.95, head: .141, age: 1, shirt: _violet);
      _ageSign(b, id, '70');
      break;
    case 't016_013':
      _person(b, id, 0, 0, 1.82, head: .15, shirt: _teal);
      _ageSign(b, id, '18');
      break;
    case 't016_014':
      _person(b, id, 0, 0, 2.0, head: .137, age: .6, shirt: _teal);
      _ageSign(b, id, '45');
      break;
    case 't016_015':
      _person(b, id, 0, 0, 1.94, head: .142, age: 1, shirt: _teal);
      _ageSign(b, id, '80');
      break;
    case 't016_016':
      _comparison(b, id, 2.25);
      break;
    case 't016_017':
      _comparison(b, id, 2.0);
      break;
    case 't016_018':
      _comparison(b, id, 1.62);
      break;
    case 't016_019':
      _person(
        b,
        id,
        0,
        0,
        2.0,
        head: .137,
        pregnant: true,
        longHair: true,
        shirt: _violet,
      );
      break;
    case 't016_020':
      _comparison(b, id, 2.0, build: 1.32, compareHeight: false);
      break;
    case 't016_021':
      _comparison(b, id, 2.0, build: 1.0, compareHeight: false);
      break;
    case 't016_022':
      _comparison(b, id, 2.0, build: .73, compareHeight: false);
      break;
    case 't016_023':
      _appearanceScene(b, id, affectionate: false);
      break;
    case 't016_024':
      _appearanceScene(b, id, affectionate: true);
      break;
    case 't016_025':
      _mobilityScene(b, id);
      break;
    case 't016_027':
      _hearingScene(b, id);
      break;
  }
  return b;
}
