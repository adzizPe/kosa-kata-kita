import 'package:flutter/material.dart';

/// Contours follow the outside of the metal trim in the original artwork.
/// Cuts affect only rendering. Touch targets are placed above the clip.
class PanelOutline extends CustomClipper<Path> {
  final String panel;
  const PanelOutline(this.panel);

  @override
  Path getClip(Size size) {
    final sx = size.width / 365;
    final height = size.height / sx;
    final path = Path();
    void polygon(List<(num, num)> vertices) {
      path.addPolygon([
        for (final (x, y) in vertices)
          Offset(x * sx, (y < 0 ? height + y : y) * sx),
      ], true);
    }

    switch (panel) {
      case 'settings':
        polygon([
          (0, 81),
          (24, 54),
          (38, 54),
          (52, 26),
          (138, 26),
          (155, 2),
          (210, 2),
          (226, 19),
          (273, 19),
          (283, 25),
          (316, 25),
          (327, 21),
          (344, 21),
          (359, 33),
          (362, 51),
          (357, 61),
          (365, 78),
          (365, -50),
          (328, -26),
          (311, -24),
          (282, -11),
          (236, -9),
          (225, -1),
          (139, -1),
          (130, -10),
          (40, -10),
          (0, -49),
        ]);
      case 'collection':
        polygon([
          (3, 48),
          (26, 15),
          (151, 15),
          (164, 20),
          (204, 20),
          (217, 42),
          (242, 42),
          (284, 11),
          (333, 11),
          (360, 36),
          (360, -51),
          (316, -6),
          (296, -8),
          (290, -2),
          (34, -2),
          (3, -33),
        ]);
      case 'profile':
        polygon([
          (6, 86),
          (27, 62),
          (16, 45),
          (39, 9),
          (172, 9),
          (175, 13),
          (194, 13),
          (209, 26),
          (244, 26),
          (260, 13),
          (298, 13),
          (309, 8),
          (341, 8),
          (357, 33),
          (357, 139),
          (345, 156),
          (345, 183),
          (359, 202),
          (359, -89),
          (353, -79),
          (353, -45),
          (316, -10),
          (244, -10),
          (235, -2),
          (128, -2),
          (118, -10),
          (50, -10),
          (6, -54),
          (6, -130),
          (11, -137),
          (11, -218),
          (6, -226),
          (6, -263),
          (17, -275),
          (17, 163),
          (6, 151),
        ]);
      case 'spin':
        polygon([
          (4, 89),
          (10, 82),
          (10, 55),
          (45, 14),
          (58, 14),
          (65, 19),
          (105, 19),
          (117, 7),
          (132, 7),
          (144, 2),
          (175, 7),
          (186, 17),
          (245, 17),
          (257, 30),
          (298, 30),
          (309, 12),
          (330, 9),
          (348, 18),
          (353, 36),
          (348, 58),
          (359, 68),
          (359, 91),
          (361, 94),
          (361, 329),
          (356, 340),
          (362, 352),
          (362, -90),
          (355, -82),
          (355, -59),
          (326, -25),
          (306, -25),
          (293, -14),
          (237, -14),
          (230, -10),
          (133, -10),
          (124, -15),
          (38, -15),
          (4, -52),
          (4, -181),
          (12, -195),
          (12, -271),
          (4, -282),
        ]);
      case 'victory':
        polygon([
          (5, 33),
          (31, 3),
          (329, 3),
          (359, 33),
          (359, -32),
          (330, -3),
          (36, -3),
          (5, -34),
        ]);
      case 'shop' || 'crown':
        path.addRRect(
          RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(22 * sx)),
        );
      default:
        polygon([
          (4, 33),
          (25, 7),
          (181, 7),
          (198, 14),
          (209, 14),
          (218, 25),
          (258, 25),
          (286, 5),
          (340, 5),
          (359, 24),
          (359, -33),
          (332, -6),
          (28, -6),
          (5, -32),
          (5, -81),
          (10, -87),
          (10, 125),
          (5, 120),
          (5, 73),
          (19, 55),
          (15, 54),
        ]);
    }
    return path;
  }

  @override
  bool shouldReclip(PanelOutline old) => panel != old.panel;
}
