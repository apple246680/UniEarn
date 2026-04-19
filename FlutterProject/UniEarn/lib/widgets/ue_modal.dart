import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import 'primary_button.dart';
import 'secondary_button.dart';

class UeModal {
  UeModal._();

  static Future<bool> confirm({
    required BuildContext context,
    required String title,
    required String body,
    String confirmLabel = '確認',
    String cancelLabel = '取消',
    bool destructive = false,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actionsPadding: const EdgeInsets.fromLTRB(Sp.s4, 0, Sp.s4, Sp.s3),
        actions: [
          SecondaryButton(
            label: cancelLabel,
            onPressed: () => Navigator.of(ctx).pop(false),
            destructive: destructive,
          ),
          PrimaryButton(
            label: confirmLabel,
            onPressed: () => Navigator.of(ctx).pop(true),
            expanded: false,
          ),
        ],
      ),
    );
    return result ?? false;
  }

  static void info({
    required BuildContext context,
    required String title,
    required String body,
    String buttonLabel = '知道了',
  }) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actionsPadding: const EdgeInsets.fromLTRB(Sp.s4, 0, Sp.s4, Sp.s3),
        actions: [
          PrimaryButton(
            label: buttonLabel,
            onPressed: () => Navigator.of(ctx).pop(),
            expanded: false,
          ),
        ],
      ),
    );
  }
}
