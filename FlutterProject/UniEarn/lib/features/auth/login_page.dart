import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/auth_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/ue_modal.dart';
import '../../widgets/ue_text_field.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _account = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _account.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Sp.s4, Sp.s8, Sp.s4, Sp.s4),
          children: [
            Center(
              child: Image.asset(
                'assets/logo/logo_transparent.png',
                height: 96,
              ),
            ),
            const SizedBox(height: Sp.s3),
            Text(
              'UniEarn',
              style: textTheme.displayLarge
                  ?.copyWith(fontSize: 36, color: AppColors.primary700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: Sp.s1),
            Text(
              '校園互助,順路就賺',
              style: textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: Sp.s8),
            _AuthTabs(
              activeIndex: 0,
              onRegister: () => context.push('/register/phone'),
            ),
            const SizedBox(height: Sp.s6),
            UeTextField(
              label: '帳號',
              hint: '用戶名 / 手機號碼 / 學校信箱',
              controller: _account,
              prefixIcon: Icons.person_outline,
            ),
            const SizedBox(height: Sp.s4),
            UeTextField(
              label: '密碼',
              hint: '至少 8 字元',
              controller: _password,
              obscureText: _obscure,
              prefixIcon: Icons.lock_outline,
              suffix: IconButton(
                icon: Icon(_obscure
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => UeModal.info(
                  context: context,
                  title: '忘記密碼',
                  body: '請洽學校信箱註冊端或客服。Demo 版本未串接密碼重設。',
                ),
                child: const Text('忘記密碼?'),
              ),
            ),
            const SizedBox(height: Sp.s4),
            PrimaryButton(
              label: '登入',
              onPressed: _login,
            ),
            const SizedBox(height: Sp.s4),
            Row(
              children: const [
                Expanded(child: Divider()),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: Sp.s3),
                  child: Text('或'),
                ),
                Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: Sp.s4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _OauthPlaceholder(icon: Icons.g_mobiledata, label: 'Google'),
                const SizedBox(width: Sp.s4),
                _OauthPlaceholder(icon: Icons.apple, label: 'Apple'),
              ],
            ),
            const SizedBox(height: Sp.s8),
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('還沒有帳號?'),
                  TextButton(
                    onPressed: () => context.push('/register/phone'),
                    child: const Text('立即註冊'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Sp.s4),
            Center(
              child: TextButton(
                onPressed: _login,
                child: const Text('跳過登入進入 Demo'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _login() {
    ref.read(authProvider.notifier).login();
    context.go('/home');
  }
}

class _AuthTabs extends StatelessWidget {
  final int activeIndex;
  final VoidCallback onRegister;
  const _AuthTabs({
    required this.activeIndex,
    required this.onRegister,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.neutral100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.neutral300),
      ),
      child: Row(
        children: [
          _tab(context, '登入', 0),
          _tab(context, '註冊', 1, onTap: onRegister),
        ],
      ),
    );
  }

  Widget _tab(
    BuildContext context,
    String label,
    int index, {
    VoidCallback? onTap,
  }) {
    final isActive = activeIndex == index;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary700 : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isActive ? AppColors.white : AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _OauthPlaceholder extends StatelessWidget {
  final IconData icon;
  final String label;
  const _OauthPlaceholder({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Sp.s4,
        vertical: Sp.s3,
      ),
      decoration: BoxDecoration(
        color: AppColors.neutral100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.textMuted),
          const SizedBox(width: Sp.s2),
          Text(label,
              style:
                  const TextStyle(color: AppColors.textMuted)),
        ],
      ),
    );
  }
}
