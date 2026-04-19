import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/code_input.dart';
import '../../widgets/primary_button.dart';

class EmailVerifyPage extends StatefulWidget {
  const EmailVerifyPage({super.key});

  @override
  State<EmailVerifyPage> createState() => _EmailVerifyPageState();
}

class _EmailVerifyPageState extends State<EmailVerifyPage> {
  String _code = '';
  Timer? _timer;
  int _secondsLeft = 60;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = 60);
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
        title: const Text('信箱驗證'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Sp.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: Sp.s6),
              const Icon(Icons.mark_email_read_outlined,
                  size: 72, color: AppColors.primary700),
              const SizedBox(height: Sp.s4),
              Text('驗證你的學校信箱',
                  style: textTheme.headlineMedium,
                  textAlign: TextAlign.center),
              const SizedBox(height: Sp.s2),
              Text(
                '驗證碼已發送至你的學校信箱,輸入 6 碼即可完成',
                style: textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: Sp.s8),
              CodeInput(
                length: 6,
                onChanged: (v) => setState(() => _code = v),
                onCompleted: (v) => _code = v,
              ),
              const SizedBox(height: Sp.s4),
              Center(
                child: TextButton(
                  onPressed: _secondsLeft > 0 ? null : _startTimer,
                  child: Text(
                    _secondsLeft > 0
                        ? '${_secondsLeft}s 後可重新發送'
                        : '重新發送驗證信',
                  ),
                ),
              ),
              const Spacer(),
              PrimaryButton(
                label: '驗證完成',
                icon: Icons.check,
                onPressed:
                    _code.length == 6 ? () => context.go('/home') : null,
              ),
              const SizedBox(height: Sp.s4),
            ],
          ),
        ),
      ),
    );
  }
}
