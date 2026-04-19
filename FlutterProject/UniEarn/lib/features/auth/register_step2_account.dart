import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/step_indicator.dart';
import '../../widgets/ue_text_field.dart';

class RegisterStep2AccountPage extends StatefulWidget {
  const RegisterStep2AccountPage({super.key});

  @override
  State<RegisterStep2AccountPage> createState() =>
      _RegisterStep2AccountPageState();
}

class _RegisterStep2AccountPageState extends State<RegisterStep2AccountPage> {
  final _username = TextEditingController();
  final _display = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  final _usernameRegex = RegExp(r'^[A-Za-z0-9_]{2,20}$');

  @override
  void dispose() {
    _username.dispose();
    _display.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final usernameOK = _usernameRegex.hasMatch(_username.text);
    final displayOK =
        _display.text.trim().length >= 2 && _display.text.trim().length <= 12;
    final passOK = _password.text.length >= 8;
    final confirmOK = _confirm.text == _password.text && passOK;
    final allOK = usernameOK && displayOK && passOK && confirmOK;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('註冊'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(Sp.s4),
          children: [
            const StepIndicator(currentStep: 2, totalSteps: 4),
            const SizedBox(height: Sp.s6),
            Text('設定你的帳號', style: textTheme.headlineMedium),
            const SizedBox(height: Sp.s2),
            Text('用戶名用於登入,暱稱可隨時修改', style: textTheme.bodySmall),
            const SizedBox(height: Sp.s6),
            UeTextField(
              label: '用戶名',
              hint: '2-20 字,僅限英數底線',
              controller: _username,
              prefixIcon: Icons.alternate_email,
              onChanged: (_) => setState(() {}),
              errorText: _username.text.isNotEmpty && !usernameOK
                  ? '格式錯誤,僅限英數底線 2-20 字'
                  : null,
            ),
            const SizedBox(height: Sp.s4),
            UeTextField(
              label: '暱稱',
              hint: '2-12 字,顯示於 App 中',
              controller: _display,
              prefixIcon: Icons.badge_outlined,
              maxLength: 12,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: Sp.s4),
            UeTextField(
              label: '密碼',
              hint: '至少 8 字元',
              controller: _password,
              obscureText: true,
              prefixIcon: Icons.lock_outline,
              onChanged: (_) => setState(() {}),
              errorText: _password.text.isNotEmpty && !passOK
                  ? '密碼至少 8 字元'
                  : null,
            ),
            const SizedBox(height: Sp.s4),
            UeTextField(
              label: '確認密碼',
              controller: _confirm,
              obscureText: true,
              prefixIcon: Icons.lock_outline,
              onChanged: (_) => setState(() {}),
              errorText: _confirm.text.isNotEmpty && !confirmOK
                  ? '兩次密碼不一致'
                  : null,
            ),
            const SizedBox(height: Sp.s8),
            PrimaryButton(
              label: '下一步',
              icon: Icons.arrow_forward,
              onPressed: allOK ? () => context.push('/register/email') : null,
            ),
            const SizedBox(height: Sp.s6),
            Center(
              child: Text(
                'Step 2 / 4',
                style: textTheme.labelSmall
                    ?.copyWith(color: AppColors.textMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
