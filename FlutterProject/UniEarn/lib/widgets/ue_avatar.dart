import 'package:flutter/material.dart';

import '../services/image_store.dart';
import '../theme/app_colors.dart';

/// Renders a circular avatar that displays a picked image (bytes from
/// [ImageStore]) when the URL begins with `local://`, otherwise falls back
/// to the first character of [fallbackText] on a neutral pill.
class UeAvatar extends StatelessWidget {
  final String? url;
  final String fallbackText;
  final double radius;
  final Color? background;
  final Color? foreground;

  const UeAvatar({
    super.key,
    required this.url,
    required this.fallbackText,
    this.radius = 20,
    this.background,
    this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    final bg = background ?? AppColors.accent200;
    final fg = foreground ?? AppColors.primary700;
    final bytes = (url != null) ? ImageStore.get(url!) : null;

    if (bytes != null) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: bg,
        backgroundImage: MemoryImage(bytes),
      );
    }

    final char = fallbackText.isEmpty ? '?' : fallbackText.characters.first;
    return CircleAvatar(
      radius: radius,
      backgroundColor: bg,
      child: Text(
        char,
        style: TextStyle(
          color: fg,
          fontSize: radius * 0.9,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
