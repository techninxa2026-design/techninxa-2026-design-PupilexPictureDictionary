import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'mesh_world.dart';

/// Relationships are contextual, not visually inferable from a lone person.
/// All figures are fictional. The gold base marks the subject, the teal base
/// marks the reference person. Solid links show descent, paired links show
/// partnership and interrupted links show a former partnership.
enum FamilyFigure { adultWoman, adultMan, olderWoman, olderMan, girl, boy }

enum FamilyMark { neutral, reference, target }

enum FamilyLinkKind { parent, partner, formerPartner }

class FamilyNode {
  final String key;
  final double x, y;
  final FamilyFigure figure;
  final FamilyMark mark;
  const FamilyNode(
    this.key,
    this.x,
    this.y,
    this.figure, [
    this.mark = FamilyMark.neutral,
  ]);
}

class FamilyLink {
  final String from, to;
  final FamilyLinkKind kind;
  const FamilyLink(this.from, this.to, [this.kind = FamilyLinkKind.parent]);
}

class FamilyScene {
  final List<FamilyNode> nodes;
  final List<FamilyLink> links;
  const FamilyScene(this.nodes, this.links);
}

const familyMeshIds = <String>{
  't018_01',
  't018_02',
  't018_03',
  't018_04',
  't018_05',
  't018_06',
  't018_08',
  't018_09',
  't018_010',
  't018_011',
  't018_012',
  't018_013',
  't018_014',
  't018_015',
  't018_016',
  't018_017',
  't018_018',
  't018_019',
  't018_020',
  't018_021',
  't018_022',
  't018_123',
  't018_124',
  't018_125',
  't018_126',
  't018_127',
  't018_128',
  't018_129',
  't018_130',
  't018_131',
  't018_132',
  't018_133',
};
const familyStudyLegend =
    'Gold base: person or people to study. Teal base: reference person. '
    'Single link: parent to child. Double link: partners. Broken link: former partners.';
const _w = FamilyFigure.adultWoman,
    _m = FamilyFigure.adultMan,
    _ow = FamilyFigure.olderWoman,
    _om = FamilyFigure.olderMan,
    _g = FamilyFigure.girl,
    _b = FamilyFigure.boy;
const _ref = FamilyMark.reference, _target = FamilyMark.target;
const _couple = FamilyLinkKind.partner, _former = FamilyLinkKind.formerPartner;

FamilyScene _grandparents(String id) => FamilyScene(
  [
    FamilyNode(
      'gm',
      -.65,
      -1.12,
      _ow,
      id != 't018_03' ? _target : FamilyMark.neutral,
    ),
    FamilyNode(
      'gf',
      .65,
      -1.12,
      _om,
      id != 't018_02' ? _target : FamilyMark.neutral,
    ),
    const FamilyNode('parent', 0, 0, _w),
    const FamilyNode('self', 0, 1.12, _b, _ref),
  ],
  const [
    FamilyLink('gm', 'gf', _couple),
    FamilyLink('gm', 'parent'),
    FamilyLink('gf', 'parent'),
    FamilyLink('parent', 'self'),
  ],
);

FamilyScene _parents(String id) => FamilyScene(
  [
    FamilyNode(
      'mother',
      -.65,
      -.56,
      _w,
      id != 't018_06' ? _target : FamilyMark.neutral,
    ),
    FamilyNode(
      'father',
      .65,
      -.56,
      _m,
      id != 't018_05' ? _target : FamilyMark.neutral,
    ),
    const FamilyNode('self', 0, .65, _b, _ref),
  ],
  const [
    FamilyLink('mother', 'father', _couple),
    FamilyLink('mother', 'self'),
    FamilyLink('father', 'self'),
  ],
);

FamilyScene _siblings(bool girl) => FamilyScene(
  [
    const FamilyNode('parent', 0, -.60, _w),
    const FamilyNode('self', -.64, .60, _b, _ref),
    FamilyNode('sibling', .64, .60, girl ? _g : _b, _target),
  ],
  const [FamilyLink('parent', 'self'), FamilyLink('parent', 'sibling')],
);

FamilyScene _extended(String id) => FamilyScene(
  [
    const FamilyNode('grandparent', 0, -1.25, _ow),
    const FamilyNode('parent', -.78, 0, _w),
    FamilyNode(
      'relative',
      .78,
      0,
      id == 't018_011' ? _m : _w,
      id == 't018_012' ? FamilyMark.neutral : _target,
    ),
    const FamilyNode('self', -.78, 1.25, _b, _ref),
    if (id == 't018_012') const FamilyNode('cousin', .78, 1.25, _g, _target),
  ],
  [
    const FamilyLink('grandparent', 'parent'),
    const FamilyLink('grandparent', 'relative'),
    const FamilyLink('parent', 'self'),
    if (id == 't018_012') const FamilyLink('relative', 'cousin'),
  ],
);

FamilyScene _inLaw(String id) {
  final parent = id == 't018_013' || id == 't018_014';
  final woman = id == 't018_013' || id == 't018_015';
  return FamilyScene(
    [
      FamilyNode(
        'parent',
        0,
        -1.15,
        parent ? (woman ? _w : _m) : _w,
        parent ? _target : FamilyMark.neutral,
      ),
      const FamilyNode('self', -1.0, .30, _m, _ref),
      const FamilyNode('spouse', .10, .30, _w),
      if (!parent) FamilyNode('sibling', 1.20, .30, woman ? _w : _m, _target),
    ],
    [
      const FamilyLink('self', 'spouse', _couple),
      const FamilyLink('parent', 'spouse'),
      if (!parent) const FamilyLink('parent', 'sibling'),
    ],
  );
}

FamilyScene _niece(bool girl) => FamilyScene(
  [
    const FamilyNode('parent', 0, -1.1, _ow),
    const FamilyNode('self', -.75, 0, _m, _ref),
    const FamilyNode('sibling', .75, 0, _w),
    FamilyNode('child', .75, 1.12, girl ? _g : _b, _target),
  ],
  const [
    FamilyLink('parent', 'self'),
    FamilyLink('parent', 'sibling'),
    FamilyLink('sibling', 'child'),
  ],
);

FamilyScene _spouse(String id) => FamilyScene(
  [
    FamilyNode('self', -.65, 0, id == 't018_019' ? _w : _m, _ref),
    FamilyNode('spouse', .65, 0, id == 't018_019' ? _m : _w, _target),
  ],
  const [FamilyLink('self', 'spouse', _couple)],
);

FamilyScene _child(bool girl) => FamilyScene(
  [
    const FamilyNode('self', 0, -.58, _w, _ref),
    FamilyNode('child', 0, .58, girl ? _g : _b, _target),
  ],
  const [FamilyLink('self', 'child')],
);

FamilyScene _singleParent(bool mother) => FamilyScene(
  [
    FamilyNode('parent', 0, -.58, mother ? _w : _m, _target),
    const FamilyNode('child', 0, .58, _g, _ref),
  ],
  const [FamilyLink('parent', 'child')],
);

FamilyScene _stepParent(bool father) => FamilyScene(
  [
    FamilyNode('parent', -.65, -.60, father ? _w : _m),
    FamilyNode('step', .65, -.60, father ? _m : _w, _target),
    const FamilyNode('self', -.65, .65, _b, _ref),
  ],
  const [FamilyLink('parent', 'step', _couple), FamilyLink('parent', 'self')],
);

FamilyScene _halfSibling(bool sister) => FamilyScene(
  [
    const FamilyNode('shared', 0, -.85, _w),
    const FamilyNode('other1', -1.2, -.85, _m),
    const FamilyNode('other2', 1.2, -.85, _m),
    const FamilyNode('self', -.66, .65, _b, _ref),
    FamilyNode('sibling', .66, .65, sister ? _g : _b, _target),
  ],
  const [
    FamilyLink('shared', 'self'),
    FamilyLink('shared', 'sibling'),
    FamilyLink('other1', 'self'),
    FamilyLink('other2', 'sibling'),
  ],
);

FamilyScene _stepSibling(bool sister) => FamilyScene(
  [
    const FamilyNode('parent1', -.66, -.6, _w),
    const FamilyNode('parent2', .66, -.6, _m),
    const FamilyNode('self', -.66, .65, _b, _ref),
    FamilyNode('sibling', .66, .65, sister ? _g : _b, _target),
  ],
  const [
    FamilyLink('parent1', 'parent2', _couple),
    FamilyLink('parent1', 'self'),
    FamilyLink('parent2', 'sibling'),
  ],
);

FamilyScene? familyStudyScene(String id) => switch (id) {
  't018_01' || 't018_02' || 't018_03' => _grandparents(id),
  't018_04' || 't018_05' || 't018_06' => _parents(id),
  't018_08' => _siblings(true),
  't018_09' => _siblings(false),
  't018_010' || 't018_011' || 't018_012' => _extended(id),
  't018_013' || 't018_014' || 't018_015' || 't018_016' => _inLaw(id),
  't018_017' => _niece(true),
  't018_018' => _niece(false),
  't018_019' || 't018_020' => _spouse(id),
  't018_021' => _child(true),
  't018_022' => _child(false),
  't018_123' => const FamilyScene(
    [
      FamilyNode('a', -.65, 0, _w, _target),
      FamilyNode('b', .65, 0, _m, _target),
    ],
    [FamilyLink('a', 'b', _couple)],
  ),
  't018_124' => const FamilyScene(
    [
      FamilyNode('a', -.76, 0, _w, _target),
      FamilyNode('b', .76, 0, _m, _target),
    ],
    [FamilyLink('a', 'b', _former)],
  ),
  't018_125' => _singleParent(true),
  't018_126' => _singleParent(false),
  't018_127' => const FamilyScene(
    [
      FamilyNode('former', -1.30, 0, _w),
      FamilyNode('person', 0, 0, _m, _target),
      FamilyNode('current', 1.30, 0, _w, _target),
    ],
    [
      FamilyLink('former', 'person', _former),
      FamilyLink('person', 'current', _couple),
    ],
  ),
  't018_128' => _stepParent(true),
  't018_131' => _stepParent(false),
  't018_129' => _halfSibling(false),
  't018_130' => _halfSibling(true),
  't018_132' => _stepSibling(true),
  't018_133' => _stepSibling(false),
  _ => null,
};

const _gold = Color(0xffd6a64c),
    _teal = Color(0xff388e85),
    _neutral = Color(0xffc2cbd0),
    _cream = Color(0xffeae5d9),
    _ink = Color(0xff465b68),
    _skin = Color(0xffbf926f),
    _hair = Color(0xff433a34),
    _gray = Color(0xffa7a7a4),
    _violet = Color(0xff8875a1),
    _blue = Color(0xff62849c),
    _red = Color(0xffb86b63);

List<MeshFace> familyMeshFaces(String id) {
  if (!familyMeshIds.contains(id)) return const [];
  return studyGeometryCache.putIfAbsent(
    id,
    () => List.unmodifiable(_build(id, familyStudyScene(id)!).faces),
  );
}

void _oval(
  MeshBuilder b,
  String id,
  double x,
  double y,
  double z,
  double rx,
  double ry,
  double rz,
  Color c,
) {
  const n = 12, m = 6;
  final rings = [
    for (var j = 0; j <= m; j++)
      [
        for (var i = 0; i < n; i++)
          V3(
            x +
                rx *
                    math.max(.02, math.sin(j * math.pi / m)) *
                    math.cos(i * 2 * math.pi / n),
            y +
                ry *
                    math.max(.02, math.sin(j * math.pi / m)) *
                    math.sin(i * 2 * math.pi / n),
            z - rz * math.cos(j * math.pi / m),
          ),
      ],
  ];
  b.face(rings.first.reversed.toList(), c, id: id);
  b.face(rings.last, c, id: id);
  for (var j = 0; j < m; j++) {
    for (var i = 0; i < n; i++) {
      final k = (i + 1) % n;
      b.face(
        [rings[j][i], rings[j][k], rings[j + 1][k], rings[j + 1][i]],
        c,
        id: id,
      );
    }
  }
}

/// Low-profile figurines preserve room for the relationship links. Clothing
/// is illustrative only; it is not a rule for gender or family membership.
void _figure(MeshBuilder b, String id, FamilyNode n) {
  final child = n.figure == _g || n.figure == _b;
  final older = n.figure == _ow || n.figure == _om;
  final longHair = n.figure == _w || n.figure == _ow || n.figure == _g;
  final h = child ? .62 : .85;
  final head = child ? .16 : .15;
  final baseColor = switch (n.mark) {
    FamilyMark.target => _gold,
    FamilyMark.reference => _teal,
    _ => _neutral,
  };
  final shirt = longHair ? _violet : _blue;
  b.cylinder(n.x, n.y, .06, .31, .055, baseColor, id: id, sides: 20);
  b.cylinder(n.x, n.y, .115, .25, .035, _cream, id: id, sides: 20);
  if (n.mark == _target) {
    // Raised diamond identifies the target even when colors are hard to distinguish.
    final x = n.x, y = n.y + .24;
    b.face(
      [
        V3(x - .09, y, .158),
        V3(x, y - .09, .158),
        V3(x + .09, y, .158),
        V3(x, y + .09, .158),
      ],
      _gold,
      id: id,
    );
  } else if (n.mark == _ref) {
    b.box(n.x - .08, n.y + .20, .15, .16, .07, .028, _teal, id: id);
  }
  for (final side in [-1.0, 1.0]) {
    b.cylinder(
      n.x + side * .065,
      n.y,
      .15,
      .055,
      h * .30,
      _ink,
      id: id,
      sides: 10,
    );
    _oval(b, id, n.x + side * .065, n.y + .045, .18, .065, .09, .045, _ink);
  }
  _oval(b, id, n.x, n.y, .15 + h * .43, .145, .097, h * .24, shirt);
  for (final side in [-1.0, 1.0]) {
    _oval(
      b,
      id,
      n.x + side * .154,
      n.y,
      .15 + h * .42,
      .043,
      .055,
      h * .17,
      shirt,
    );
    _oval(
      b,
      id,
      n.x + side * .154,
      n.y + .025,
      .15 + h * .25,
      .037,
      .045,
      .045,
      _skin,
    );
  }
  final z = .15 + h * .76;
  _oval(b, id, n.x, n.y, z, head * .84, head * .72, head, _skin);
  _oval(
    b,
    id,
    n.x,
    n.y - .014,
    z + head * .56,
    head * .87,
    head * .75,
    head * .47,
    older ? _gray : _hair,
  );
  if (longHair) {
    _oval(
      b,
      id,
      n.x,
      n.y - head * .45,
      z - head * .35,
      head * .85,
      head * .40,
      head * .90,
      older ? _gray : _hair,
    );
  }
  for (final side in [-1.0, 1.0]) {
    _oval(
      b,
      id,
      n.x + side * head * .30,
      n.y + head * .68,
      z + .017,
      .023,
      .012,
      .017,
      _hair,
    );
  }
  _oval(b, id, n.x, n.y + head * .65, z - head * .38, .045, .012, .012, _red);
}

void _rail(
  MeshBuilder b,
  String id,
  double ax,
  double ay,
  double bx,
  double by,
  Color c, {
  double offset = 0,
}) {
  final length = math.sqrt((bx - ax) * (bx - ax) + (by - ay) * (by - ay));
  if (length < .01) return;
  final ux = (bx - ax) / length, uy = (by - ay) / length;
  final dx = -uy * offset, dy = ux * offset;
  final w = .028;
  final a = V3(ax + dx + uy * w, ay + dy - ux * w, .10),
      q = V3(bx + dx + uy * w, by + dy - ux * w, .10),
      d = V3(bx + dx - uy * w, by + dy + ux * w, .10),
      e = V3(ax + dx - uy * w, ay + dy + ux * w, .10);
  b.face([a, q, d, e], c, id: id);
}

MeshBuilder _build(String id, FamilyScene scene) {
  final b = MeshBuilder();
  final nodes = {for (final n in scene.nodes) n.key: n};
  final minX = scene.nodes.map((n) => n.x).reduce(math.min) - .43;
  final maxX = scene.nodes.map((n) => n.x).reduce(math.max) + .43;
  final minY = scene.nodes.map((n) => n.y).reduce(math.min) - .43;
  final maxY = scene.nodes.map((n) => n.y).reduce(math.max) + .43;
  b.box(minX, minY, 0, maxX - minX, maxY - minY, .06, _cream, id: id);
  for (final link in scene.links) {
    final a = nodes[link.from]!, z = nodes[link.to]!;
    final dx = z.x - a.x, dy = z.y - a.y;
    final length = math.sqrt(dx * dx + dy * dy);
    final t = .32 / length;
    final ax = a.x + dx * t,
        ay = a.y + dy * t,
        bx = z.x - dx * t,
        by = z.y - dy * t;
    switch (link.kind) {
      case FamilyLinkKind.parent:
        _rail(b, id, ax, ay, bx, by, _ink);
        // Arrow points from parent to child.
        final ux = dx / length, uy = dy / length;
        b.face(
          [
            V3(bx - ux * .13 + uy * .07, by - uy * .13 - ux * .07, .104),
            V3(bx, by, .104),
            V3(bx - ux * .13 - uy * .07, by - uy * .13 + ux * .07, .104),
          ],
          _ink,
          id: id,
        );
        break;
      case FamilyLinkKind.partner:
        _rail(b, id, ax, ay, bx, by, _gold, offset: .065);
        _rail(b, id, ax, ay, bx, by, _gold, offset: -.065);
        break;
      case FamilyLinkKind.formerPartner:
        for (var i = 0; i < 3; i++) {
          final p = i / 3, q = p + .18;
          _rail(
            b,
            id,
            ax + (bx - ax) * p,
            ay + (by - ay) * p,
            ax + (bx - ax) * q,
            ay + (by - ay) * q,
            _red,
          );
        }
        break;
    }
  }
  for (final n in scene.nodes) {
    _figure(b, id, n);
  }
  return b;
}
