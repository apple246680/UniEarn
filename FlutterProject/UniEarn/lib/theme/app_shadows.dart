import 'package:flutter/material.dart';

/// Soft Elevation tokens from Figma B.
/// Never replace with Style-A block shadows.
class Elev {
  Elev._();

  /// Elevation 1 — cards, tiles.
  static const List<BoxShadow> e1 = [
    BoxShadow(color: Color(0x0F000000), offset: Offset(0, 1), blurRadius: 2),
    BoxShadow(color: Color(0x0F000000), offset: Offset(0, 2), blurRadius: 4),
  ];

  /// Elevation 2 — dropdowns.
  static const List<BoxShadow> e2 = [
    BoxShadow(color: Color(0x14000000), offset: Offset(0, 4), blurRadius: 8),
    BoxShadow(color: Color(0x0F000000), offset: Offset(0, 2), blurRadius: 4),
  ];

  /// Elevation 3 — modals.
  static const List<BoxShadow> e3 = [
    BoxShadow(color: Color(0x1F000000), offset: Offset(0, 10), blurRadius: 20),
    BoxShadow(color: Color(0x14000000), offset: Offset(0, 4), blurRadius: 8),
  ];

  /// Elevation 4 — toast, popover.
  static const List<BoxShadow> e4 = [
    BoxShadow(color: Color(0x29000000), offset: Offset(0, 20), blurRadius: 40),
    BoxShadow(color: Color(0x1F000000), offset: Offset(0, 10), blurRadius: 20),
  ];
}
