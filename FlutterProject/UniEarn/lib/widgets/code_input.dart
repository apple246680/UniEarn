import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';

/// Fixed-length digit code input (default 4 cells).
class CodeInput extends StatefulWidget {
  final int length;
  final ValueChanged<String>? onCompleted;
  final ValueChanged<String>? onChanged;
  final bool hasError;
  final bool enabled;

  const CodeInput({
    super.key,
    this.length = 4,
    this.onCompleted,
    this.onChanged,
    this.hasError = false,
    this.enabled = true,
  });

  @override
  State<CodeInput> createState() => _CodeInputState();
}

class _CodeInputState extends State<CodeInput> {
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;

  @override
  void initState() {
    super.initState();
    _controllers =
        List.generate(widget.length, (_) => TextEditingController());
    _focusNodes = List.generate(widget.length, (_) => FocusNode());
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final n in _focusNodes) {
      n.dispose();
    }
    super.dispose();
  }

  String get _code => _controllers.map((c) => c.text).join();

  void _onDigitChanged(int index, String value) {
    if (value.length > 1) {
      final cleaned = value.replaceAll(RegExp(r'[^0-9]'), '');
      if (cleaned.length >= widget.length) {
        for (int i = 0; i < widget.length; i++) {
          _controllers[i].text = cleaned[i];
        }
        _focusNodes[widget.length - 1].unfocus();
        widget.onChanged?.call(_code);
        widget.onCompleted?.call(_code);
        return;
      }
    }
    widget.onChanged?.call(_code);
    if (value.isNotEmpty && index < widget.length - 1) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
    if (_code.length == widget.length &&
        !_code.contains(RegExp(r'[^0-9]'))) {
      widget.onCompleted?.call(_code);
    }
  }

  void reset() {
    for (final c in _controllers) {
      c.clear();
    }
    _focusNodes[0].requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final borderColor = widget.hasError ? AppColors.error : AppColors.border;
    final focusColor =
        widget.hasError ? AppColors.error : AppColors.borderFocus;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (int i = 0; i < widget.length; i++) ...[
          SizedBox(
            width: 64,
            height: 72,
            child: TextField(
              controller: _controllers[i],
              focusNode: _focusNodes[i],
              enabled: widget.enabled,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(1),
              ],
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
              decoration: InputDecoration(
                counterText: '',
                contentPadding: EdgeInsets.zero,
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
                enabledBorder: OutlineInputBorder(
                  borderRadius: Rad.br12,
                  borderSide: BorderSide(color: borderColor),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: Rad.br12,
                  borderSide: BorderSide(color: focusColor, width: 2),
                ),
              ),
              onChanged: (v) => _onDigitChanged(i, v),
            ),
          ),
          if (i < widget.length - 1) const SizedBox(width: Sp.s3),
        ],
      ],
    );
  }
}
