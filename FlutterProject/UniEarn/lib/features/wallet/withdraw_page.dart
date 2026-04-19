import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/auth_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/ue_modal.dart';
import '../../widgets/ue_text_field.dart';
import '../../widgets/ue_top_nav.dart';

const _banks = <String>[
  '台灣銀行',
  '土地銀行',
  '合作金庫',
  '第一銀行',
  '華南銀行',
  '彰化銀行',
  '台北富邦',
  '國泰世華',
  '中國信託',
  '玉山銀行',
  '台新銀行',
  '兆豐銀行',
];

class WithdrawPage extends ConsumerStatefulWidget {
  const WithdrawPage({super.key});

  @override
  ConsumerState<WithdrawPage> createState() => _WithdrawPageState();
}

class _WithdrawPageState extends ConsumerState<WithdrawPage> {
  final _amount = TextEditingController(text: '1000');
  final _account = TextEditingController();
  late final TextEditingController _holder;
  String? _bank;

  @override
  void initState() {
    super.initState();
    final me = ref.read(currentUserProvider);
    _holder = TextEditingController(
      text: (me.realName?.trim().isNotEmpty == true)
          ? me.realName!
          : me.displayName,
    );
  }

  @override
  void dispose() {
    _amount.dispose();
    _account.dispose();
    _holder.dispose();
    super.dispose();
  }

  int get _amountValue => int.tryParse(_amount.text.trim()) ?? 0;

  int get _fee {
    final pct = (_amountValue * 0.02).ceil();
    return pct < 30 ? 30 : pct;
  }

  int get _net => _amountValue - _fee;

  String? _amountError(double balance) {
    if (_amountValue == 0) return null;
    if (_amountValue < 1000) return '最低出金 1000 UC';
    if (_amountValue > balance) return '金額超過餘額';
    return null;
  }

  bool _canSubmit(double balance) {
    return _amountValue >= 1000 &&
        _amountValue <= balance &&
        _bank != null &&
        _account.text.trim().length >= 10 &&
        _holder.text.trim().isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(currentUserProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: const UeTopNav(
        showLogo: false,
        showBack: true,
        title: '出金',
        showBell: false,
        showWallet: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(Sp.s4),
        children: [
          Container(
            padding: const EdgeInsets.all(Sp.s3),
            decoration: BoxDecoration(
              color: AppColors.accent200,
              borderRadius: Rad.br12,
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline,
                    size: 18, color: AppColors.primary700),
                const SizedBox(width: Sp.s2),
                Expanded(
                  child: Text(
                    '出金最低 1000 UC,手續費 2% (最低 30 UC),1-3 個工作日審核入帳\n目前餘額 ${me.walletBalance.toStringAsFixed(0)} UC',
                    style: textTheme.bodySmall
                        ?.copyWith(color: AppColors.primary900),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Sp.s4),
          UeTextField(
            label: '出金金額',
            hint: '1000',
            controller: _amount,
            keyboardType: TextInputType.number,
            prefixIcon: Icons.savings_outlined,
            errorText: _amountError(me.walletBalance),
            onChanged: (_) => setState(() {}),
          ),
          if (_amountValue >= 1000 && _amountValue <= me.walletBalance) ...[
            const SizedBox(height: Sp.s2),
            _FeeSummary(amount: _amountValue, fee: _fee, net: _net),
          ],
          const SizedBox(height: Sp.s4),
          Text('入帳銀行', style: textTheme.labelLarge),
          const SizedBox(height: Sp.s2),
          DropdownButtonFormField<String>(
            initialValue: _bank,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.account_balance_outlined, size: 20),
              hintText: '選擇銀行',
            ),
            items: [
              for (final b in _banks)
                DropdownMenuItem(value: b, child: Text(b)),
            ],
            onChanged: (v) => setState(() => _bank = v),
          ),
          const SizedBox(height: Sp.s4),
          UeTextField(
            label: '銀行帳號',
            hint: '10-14 位數字',
            controller: _account,
            keyboardType: TextInputType.number,
            prefixIcon: Icons.credit_card,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: Sp.s4),
          UeTextField(
            label: '戶名',
            hint: '真實姓名',
            controller: _holder,
            prefixIcon: Icons.person_outline,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: Sp.s8),
          PrimaryButton(
            label: '送出出金申請',
            icon: Icons.upload_outlined,
            onPressed: _canSubmit(me.walletBalance) ? _submit : null,
          ),
          const SizedBox(height: Sp.s8),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    final me = ref.read(currentUserProvider);
    final amount = _amountValue;
    final fee = _fee;
    final net = _net;
    final bank = _bank!;
    final account = _account.text.trim();
    final holder = _holder.text.trim();

    final ok = await UeModal.confirm(
      context: context,
      title: '確認出金申請?',
      body:
          '金額      $amount UC\n手續費    $fee UC (2%,最低 30)\n實際入帳  $net UC\n\n銀行  $bank\n帳號  $account\n戶名  $holder\n\n送出後 1-3 個工作日審核入帳。',
      confirmLabel: '送出申請',
    );
    if (!ok || !mounted) return;

    ref.read(walletProvider.notifier).requestWithdraw(
          amount: amount.toDouble(),
          bank: bank,
          account: account,
          userId: me.id,
          fee: fee.toDouble(),
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('已送出出金申請,將匯款 $net UC 至指定帳戶')),
    );
    context.pop();
  }
}

class _FeeSummary extends StatelessWidget {
  final int amount;
  final int fee;
  final int net;
  const _FeeSummary({
    required this.amount,
    required this.fee,
    required this.net,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    TableRow row(String k, String v, {Color? color, FontWeight? weight}) {
      return TableRow(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text(k,
                style: textTheme.bodySmall
                    ?.copyWith(color: AppColors.textMuted)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text(
              v,
              textAlign: TextAlign.right,
              style: textTheme.bodyMedium
                  ?.copyWith(color: color, fontWeight: weight),
            ),
          ),
        ],
      );
    }

    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Sp.s3,
        vertical: Sp.s2,
      ),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: Rad.br12,
        border: Border.all(color: cs.outline),
      ),
      child: Table(
        columnWidths: const {
          0: IntrinsicColumnWidth(),
          1: FlexColumnWidth(),
        },
        children: [
          row('出金金額', '$amount UC'),
          row('手續費', '-$fee UC', color: AppColors.error),
          row('實際入帳', '$net UC',
              color: AppColors.success, weight: FontWeight.w700),
        ],
      ),
    );
  }
}
