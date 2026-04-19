import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../theme/app_spacing.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/ue_text_field.dart';
import '../../widgets/ue_top_nav.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _old = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscureOld = true;
  bool _obscureNext = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _old.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  bool get _canSubmit {
    return _old.text.length >= 8 &&
        _next.text.length >= 8 &&
        _confirm.text.length >= 8 &&
        _next.text == _confirm.text;
  }

  @override
  Widget build(BuildContext context) {
    final mismatch = _confirm.text.isNotEmpty && _next.text != _confirm.text;
    return Scaffold(
      appBar: const UeTopNav(
        showLogo: false,
        showBack: true,
        title: '修改密碼',
        showBell: false,
        showWallet: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(Sp.s4),
        children: [
          UeTextField(
            label: '舊密碼',
            controller: _old,
            obscureText: _obscureOld,
            suffix: IconButton(
              icon: Icon(_obscureOld ? Icons.visibility_off : Icons.visibility),
              onPressed: () => setState(() => _obscureOld = !_obscureOld),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: Sp.s4),
          UeTextField(
            label: '新密碼 (至少 8 字)',
            controller: _next,
            obscureText: _obscureNext,
            suffix: IconButton(
              icon:
                  Icon(_obscureNext ? Icons.visibility_off : Icons.visibility),
              onPressed: () => setState(() => _obscureNext = !_obscureNext),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: Sp.s4),
          UeTextField(
            label: '確認新密碼',
            controller: _confirm,
            obscureText: _obscureConfirm,
            errorText: mismatch ? '兩次輸入不一致' : null,
            suffix: IconButton(
              icon: Icon(
                  _obscureConfirm ? Icons.visibility_off : Icons.visibility),
              onPressed: () =>
                  setState(() => _obscureConfirm = !_obscureConfirm),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: Sp.s8),
          PrimaryButton(
            label: '儲存新密碼',
            icon: Icons.lock_reset,
            onPressed: _canSubmit ? _submit : null,
          ),
        ],
      ),
    );
  }

  void _submit() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('密碼已更新 (Demo)')),
    );
    context.pop();
  }
}
