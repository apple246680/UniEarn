import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/auth_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_shadows.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/ue_text_field.dart';
import '../../widgets/ue_top_nav.dart';

enum _DepositMethod { virtualAccount, thirdParty }

const _gateways = <_Gateway>[
  _Gateway(label: 'LINE Pay', icon: Icons.chat_bubble_outline),
  _Gateway(label: '街口', icon: Icons.storefront_outlined),
  _Gateway(label: 'JKO', icon: Icons.qr_code_2),
  _Gateway(label: 'ECPay', icon: Icons.account_balance_outlined),
];

class DepositPage extends ConsumerStatefulWidget {
  const DepositPage({super.key});

  @override
  ConsumerState<DepositPage> createState() => _DepositPageState();
}

class _DepositPageState extends ConsumerState<DepositPage> {
  final _amount = TextEditingController(text: '100');
  _DepositMethod _method = _DepositMethod.virtualAccount;
  String? _selectedGateway;
  late final String _virtualAccount;

  @override
  void initState() {
    super.initState();
    final rng = Random(DateTime.now().millisecondsSinceEpoch);
    final parts = List.generate(
      4,
      (_) => rng.nextInt(9000) + 1000,
    );
    _virtualAccount = parts.join('-');
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  int get _amountValue => int.tryParse(_amount.text.trim()) ?? 0;

  bool get _canSubmit {
    if (_amountValue < 100) return false;
    if (_method == _DepositMethod.thirdParty && _selectedGateway == null) {
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: const UeTopNav(
        showLogo: false,
        showBack: true,
        title: '入金',
        showBell: false,
        showWallet: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(Sp.s4),
        children: [
          UeTextField(
            label: '入金金額 (最低 100 UC)',
            controller: _amount,
            keyboardType: TextInputType.number,
            prefixIcon: Icons.savings_outlined,
            errorText: _amountValue > 0 && _amountValue < 100
                ? '最低入金 100 UC'
                : null,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: Sp.s6),
          Text('入金方式', style: textTheme.titleMedium),
          const SizedBox(height: Sp.s3),
          _MethodCard(
            selected: _method == _DepositMethod.virtualAccount,
            title: '虛擬帳號',
            subtitle: '生成一組限時 7 天的匯款帳號',
            icon: Icons.account_balance_outlined,
            onTap: () => setState(() {
              _method = _DepositMethod.virtualAccount;
              _selectedGateway = null;
            }),
            body: _VirtualAccountCard(account: _virtualAccount),
          ),
          const SizedBox(height: Sp.s4),
          _MethodCard(
            selected: _method == _DepositMethod.thirdParty,
            title: '第三方金流',
            subtitle: '透過 LINE Pay / 街口 / JKO / ECPay 付款',
            icon: Icons.credit_card_outlined,
            onTap: () => setState(() => _method = _DepositMethod.thirdParty),
            body: _GatewayRow(
              selected: _selectedGateway,
              onSelect: (g) => setState(() => _selectedGateway = g),
            ),
          ),
          const SizedBox(height: Sp.s8),
          PrimaryButton(
            label: _canSubmit
                ? '確認入金 $_amountValue UC'
                : '請輸入金額並選擇方式',
            icon: Icons.check,
            onPressed: _canSubmit ? _submit : null,
          ),
          const SizedBox(height: Sp.s8),
        ],
      ),
    );
  }

  void _submit() {
    final me = ref.read(currentUserProvider);
    final methodLabel = _method == _DepositMethod.virtualAccount
        ? '虛擬帳號'
        : (_selectedGateway ?? '第三方金流');
    ref.read(walletProvider.notifier).deposit(
          amount: _amountValue.toDouble(),
          method: methodLabel,
          userId: me.id,
        );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('入金成功,已入帳 $_amountValue UC')),
    );
    context.pop();
  }
}

class _MethodCard extends StatelessWidget {
  final bool selected;
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final Widget body;

  const _MethodCard({
    required this.selected,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: Rad.br16,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(Sp.s4),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: Rad.br16,
          border: Border.all(
            color: selected ? cs.primary : cs.outline,
            width: selected ? 2 : 1,
          ),
          boxShadow: Elev.e1,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.primary700),
                const SizedBox(width: Sp.s2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: textTheme.titleMedium),
                      Text(subtitle,
                          style: textTheme.bodySmall
                              ?.copyWith(color: AppColors.textMuted)),
                    ],
                  ),
                ),
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: selected
                      ? AppColors.primary700
                      : AppColors.textMuted,
                ),
              ],
            ),
            if (selected) ...[
              const SizedBox(height: Sp.s3),
              body,
            ],
          ],
        ),
      ),
    );
  }
}

class _VirtualAccountCard extends StatelessWidget {
  final String account;
  const _VirtualAccountCard({required this.account});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(Sp.s3),
      decoration: BoxDecoration(
        color: AppColors.accent200,
        borderRadius: Rad.br12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('銀行代碼  807 華南銀行',
                  style: textTheme.bodySmall
                      ?.copyWith(color: AppColors.primary900)),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  account,
                  style: textTheme.headlineMedium?.copyWith(
                    color: AppColors.primary900,
                    letterSpacing: 2,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.copy, size: 18),
                color: AppColors.primary700,
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: account));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('已複製虛擬帳號')),
                  );
                },
              ),
            ],
          ),
          Text(
            '有效期限 7 天,入金金額依上方輸入為準',
            style: textTheme.bodySmall
                ?.copyWith(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

class _GatewayRow extends StatelessWidget {
  final String? selected;
  final ValueChanged<String> onSelect;
  const _GatewayRow({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: Sp.s2,
      runSpacing: Sp.s2,
      children: [
        for (final g in _gateways)
          InkWell(
            borderRadius: Rad.br12,
            onTap: () {
              onSelect(g.label);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('跳轉外部金流 (Demo)')),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: Sp.s3,
                vertical: Sp.s3,
              ),
              decoration: BoxDecoration(
                color: selected == g.label
                    ? AppColors.accent200
                    : AppColors.neutral100,
                borderRadius: Rad.br12,
                border: Border.all(
                  color: selected == g.label
                      ? AppColors.primary700
                      : AppColors.border,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(g.icon, size: 18, color: AppColors.primary700),
                  const SizedBox(width: Sp.s1),
                  Text(g.label),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Gateway {
  final String label;
  final IconData icon;
  const _Gateway({required this.label, required this.icon});
}
