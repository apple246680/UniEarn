import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/code_input.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/step_indicator.dart';
import '../../widgets/ue_text_field.dart';

class RegisterStep3EmailPage extends StatefulWidget {
  const RegisterStep3EmailPage({super.key});

  @override
  State<RegisterStep3EmailPage> createState() => _RegisterStep3EmailPageState();
}

class _RegisterStep3EmailPageState extends State<RegisterStep3EmailPage> {
  final _email = TextEditingController();
  bool _sent = false;
  Timer? _timer;
  int _secondsLeft = 0;
  String _code = '';

  @override
  void dispose() {
    _email.dispose();
    _timer?.cancel();
    super.dispose();
  }

  bool get _emailValid =>
      _email.text.trim().endsWith('.edu.tw') &&
      _email.text.contains('@');

  void _sendCode() {
    if (!_emailValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('請輸入正確的 .edu.tw 學校信箱')),
      );
      return;
    }
    setState(() {
      _sent = true;
      _secondsLeft = 60;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) _timer?.cancel();
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('註冊'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Sp.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const StepIndicator(currentStep: 3, totalSteps: 4),
              const SizedBox(height: Sp.s6),
              Text('綁定學校信箱', style: textTheme.headlineMedium),
              const SizedBox(height: Sp.s2),
              Text(
                '使用 .edu.tw 信箱確認學生身份',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: Sp.s6),
              UeTextField(
                label: '學校信箱',
                hint: '例:yourname@ntu.edu.tw',
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.alternate_email,
                enabled: !_sent,
                onChanged: (_) => setState(() {}),
                errorText: _email.text.isNotEmpty && !_emailValid
                    ? '必須為 .edu.tw 信箱'
                    : null,
              ),
              const SizedBox(height: Sp.s4),
              if (!_sent)
                PrimaryButton(
                  label: '發送驗證信',
                  icon: Icons.send_outlined,
                  onPressed: _emailValid ? _sendCode : null,
                )
              else ...[
                Text(
                  '已發送至 ${_email.text}',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: Sp.s3),
                CodeInput(
                  length: 6,
                  onChanged: (v) => setState(() => _code = v),
                  onCompleted: (v) => _code = v,
                ),
                const SizedBox(height: Sp.s3),
                Center(
                  child: TextButton(
                    onPressed: _secondsLeft > 0 ? null : _sendCode,
                    child: Text(
                      _secondsLeft > 0
                          ? '${_secondsLeft}s 後可重新發送'
                          : '重新發送驗證信',
                    ),
                  ),
                ),
                const SizedBox(height: Sp.s4),
                PrimaryButton(
                  label: '下一步',
                  icon: Icons.arrow_forward,
                  onPressed: _code.length == 6
                      ? () => context.push('/register/profile')
                      : null,
                ),
              ],
              const Spacer(),
              Center(
                child: Text(
                  'Step 3 / 4',
                  style: textTheme.labelSmall
                      ?.copyWith(color: AppColors.textMuted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
