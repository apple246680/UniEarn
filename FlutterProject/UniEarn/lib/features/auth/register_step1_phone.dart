import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/code_input.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/step_indicator.dart';
import '../../widgets/ue_text_field.dart';

class RegisterStep1PhonePage extends StatefulWidget {
  const RegisterStep1PhonePage({super.key});

  @override
  State<RegisterStep1PhonePage> createState() => _RegisterStep1PhonePageState();
}

class _RegisterStep1PhonePageState extends State<RegisterStep1PhonePage> {
  final _phone = TextEditingController();
  bool _sent = false;
  Timer? _timer;
  int _secondsLeft = 0;
  String _code = '';

  @override
  void dispose() {
    _phone.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _sendCode() {
    final raw = _phone.text.trim();
    if (raw.length < 9) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('請輸入正確手機號碼')),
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
              const StepIndicator(currentStep: 1, totalSteps: 4),
              const SizedBox(height: Sp.s6),
              Text('輸入你的手機號碼', style: textTheme.headlineMedium),
              const SizedBox(height: Sp.s2),
              Text(
                '我們會發送驗證碼以確認號碼真實性',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: Sp.s6),
              UeTextField(
                label: '手機號碼',
                hint: '09xx-xxx-xxx',
                controller: _phone,
                keyboardType: TextInputType.phone,
                prefixIcon: Icons.phone_android_outlined,
                enabled: !_sent,
              ),
              const SizedBox(height: Sp.s4),
              if (!_sent)
                PrimaryButton(label: '發送驗證碼', onPressed: _sendCode)
              else ...[
                Text(
                  '已發送至 ${_phone.text}',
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
                          : '重新發送驗證碼',
                    ),
                  ),
                ),
                const SizedBox(height: Sp.s4),
                PrimaryButton(
                  label: '下一步',
                  icon: Icons.arrow_forward,
                  onPressed: _code.length == 6
                      ? () => context.push('/register/account')
                      : null,
                ),
              ],
              const Spacer(),
              Center(
                child: Text(
                  'Step 1 / 4',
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
