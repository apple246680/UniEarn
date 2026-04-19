import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../models/transaction.dart';
import '../../providers/auth_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_shadows.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/skeleton.dart';
import '../../widgets/ue_top_nav.dart';

class WalletPage extends ConsumerStatefulWidget {
  const WalletPage({super.key});

  @override
  ConsumerState<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends ConsumerState<WalletPage> {
  bool _refreshing = false;

  Future<void> _refresh() async {
    setState(() => _refreshing = true);
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() => _refreshing = false);
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(currentUserProvider);
    final txs = ref.watch(walletProvider);
    final textTheme = Theme.of(context).textTheme;

    final grouped = _groupByDate(txs);

    return Scaffold(
      appBar: const UeTopNav(showWallet: false),
      body: RefreshIndicator(
        color: AppColors.primary700,
        onRefresh: _refresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(Sp.s4),
              child: Container(
                padding: const EdgeInsets.all(Sp.s6),
                decoration: BoxDecoration(
                  color: AppColors.highlight,
                  borderRadius: Rad.br24,
                  boxShadow: Elev.e2,
                  border: Border.all(color: AppColors.neutral900, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'UniCoin 餘額',
                      style: textTheme.bodySmall
                          ?.copyWith(color: AppColors.neutral700),
                    ),
                    const SizedBox(height: Sp.s1),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: me.walletBalance, end: me.walletBalance),
                          duration: const Duration(milliseconds: 600),
                          curve: Curves.easeOut,
                          builder: (ctx, v, _) => Text(
                            v.toStringAsFixed(0),
                            style: textTheme.displayLarge
                                ?.copyWith(color: AppColors.neutral900),
                          ),
                        ),
                        const SizedBox(width: Sp.s2),
                        Text('UC',
                            style: textTheme.titleLarge
                                ?.copyWith(color: AppColors.neutral900)),
                      ],
                    ),
                    const SizedBox(height: Sp.s4),
                    Wrap(
                      spacing: Sp.s2,
                      runSpacing: Sp.s2,
                      children: [
                        _BalanceAction(
                          label: '入金',
                          icon: Icons.arrow_downward,
                          onTap: () => context.push('/wallet/deposit'),
                        ),
                        _BalanceAction(
                          label: '出金',
                          icon: Icons.arrow_upward,
                          onTap: () => context.push('/wallet/withdraw'),
                        ),
                        _BalanceAction(
                          label: '發布任務',
                          icon: Icons.add,
                          onTap: () => context.push('/tasks/new'),
                        ),
                        _BalanceAction(
                          label: '統計',
                          icon: Icons.insert_chart_outlined,
                          onTap: () => context.push('/stats'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Sp.s4),
              child: Row(
                children: [
                  _Stat(label: '已完成', value: '${me.completedCount}'),
                  _Stat(label: '已發布', value: '${me.publishedCount}'),
                  _Stat(
                      label: '累積收入',
                      value: me.totalEarned.toStringAsFixed(0)),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: Sp.s6)),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: Sp.s4),
            sliver: SliverToBoxAdapter(
              child: Text('交易紀錄', style: textTheme.titleLarge),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: Sp.s3)),
          if (_refreshing)
            SliverList.builder(
              itemCount: 5,
              itemBuilder: (_, _) => const Padding(
                padding: EdgeInsets.symmetric(horizontal: Sp.s4),
                child: SkeletonListTile(),
              ),
            )
          else if (txs.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: Icons.receipt_long_outlined,
                title: '還沒有交易紀錄',
                body: '發布或接單後,這裡會顯示每筆 UC 的流動',
              ),
            )
          else
            SliverList.builder(
              itemCount: grouped.length,
              itemBuilder: (ctx, i) {
                final entry = grouped[i];
                return _DaySection(date: entry.$1, items: entry.$2);
              },
            ),
          const SliverToBoxAdapter(child: SizedBox(height: Sp.s12)),
        ],
      ),
      ),
    );
  }

  static List<(String, List<AppTransaction>)> _groupByDate(
      List<AppTransaction> txs) {
    final fmt = DateFormat('yyyy/MM/dd');
    final map = <String, List<AppTransaction>>{};
    for (final t in txs) {
      final k = fmt.format(t.createdAt);
      map.putIfAbsent(k, () => []).add(t);
    }
    return map.entries.map((e) => (e.key, e.value)).toList();
  }
}

class _BalanceAction extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _BalanceAction({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: Rad.br12,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: Sp.s4,
          vertical: Sp.s2,
        ),
        decoration: BoxDecoration(
          color: AppColors.primary700,
          borderRadius: Rad.br12,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.white, size: 18),
            const SizedBox(width: Sp.s1),
            Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: Sp.s3),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: Rad.br12,
          border: Border.all(color: cs.outline),
        ),
        child: Column(
          children: [
            Text(value,
                style: textTheme.headlineMedium?.copyWith(color: cs.primary)),
            const SizedBox(height: 2),
            Text(label, style: textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _DaySection extends StatelessWidget {
  final String date;
  final List<AppTransaction> items;
  const _DaySection({required this.date, required this.items});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Sp.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Sp.s2),
            child:
                Text(date, style: textTheme.bodySmall),
          ),
          for (final t in items) _TxTile(tx: t),
          const SizedBox(height: Sp.s3),
        ],
      ),
    );
  }
}

class _TxTile extends StatelessWidget {
  final AppTransaction tx;
  const _TxTile({required this.tx});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    final sign = tx.type.isInflow ? '+' : '-';
    final hasTask = tx.taskId != null;
    final body = Container(
      margin: const EdgeInsets.only(bottom: Sp.s2),
      padding: const EdgeInsets.all(Sp.s3),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: Rad.br12,
        border: Border.all(color: cs.outline),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: tx.type.color.withValues(alpha: 0.12),
              borderRadius: Rad.br8,
            ),
            alignment: Alignment.center,
            child: Icon(tx.type.icon, color: tx.type.color, size: 20),
          ),
          const SizedBox(width: Sp.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tx.type.label,
                    style: textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w600)),
                Text(tx.description,
                    style: textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                Text(
                  DateFormat('yyyy/MM/dd HH:mm:ss').format(tx.createdAt),
                  style: textTheme.labelSmall
                      ?.copyWith(color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: Sp.s2),
          Text(
            '$sign${tx.amount.toStringAsFixed(0)} UC',
            style: textTheme.titleMedium?.copyWith(color: tx.type.color),
          ),
          if (hasTask) ...[
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right,
                size: 18, color: AppColors.textMuted),
          ],
        ],
      ),
    );
    if (!hasTask) return body;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: Rad.br12,
        onTap: () => context.push('/tasks/${tx.taskId}'),
        child: body,
      ),
    );
  }
}
