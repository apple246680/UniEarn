import 'package:flutter/widgets.dart';

import '../theme/breakpoints.dart';

enum ScreenSize { mobile, tablet, desktop }

class ResponsiveBuilder extends StatelessWidget {
  final Widget Function(BuildContext, ScreenSize) builder;

  const ResponsiveBuilder({super.key, required this.builder});

  @override
  Widget build(BuildContext context) {
    final size = Bp.isMobile(context)
        ? ScreenSize.mobile
        : Bp.isTablet(context)
            ? ScreenSize.tablet
            : ScreenSize.desktop;
    return builder(context, size);
  }
}
