import 'package:flutter/widgets.dart';

/// Responsive breakpoints.
/// Mobile design baseline is 390px; Bottom Nav is mobile-only, tablet+ switches to NavigationRail.
class Bp {
  Bp._();

  static const double mobile = 600;
  static const double tablet = 1024;

  static double widthOf(BuildContext c) => MediaQuery.sizeOf(c).width;

  static bool isMobile(BuildContext c) => widthOf(c) < mobile;
  static bool isTablet(BuildContext c) {
    final w = widthOf(c);
    return w >= mobile && w < tablet;
  }

  static bool isDesktop(BuildContext c) => widthOf(c) >= tablet;
}
