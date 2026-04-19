import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/task.dart';
import '../../models/transaction.dart';
import '../../providers/auth_provider.dart';
import '../../providers/tasks_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_shadows.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/ue_top_nav.dart';

class StatsPage extends ConsumerWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentUserProvider);
    final txs = ref.watch(walletProvider);
    final allTasks = ref.watch(tasksProvider);
    final textTheme = Theme.of(context).textTheme;

    final dailyIncome = _dailyIncome(txs);
    final dailyOutgo = _dailyOutgo(txs);
    final taskStatus = _taskStatusCounts(allTasks, me.id);
    final categoryCompleted = _categoryCompletedCounts(allTasks, me.id);

    return Scaffold(
      appBar: const UeTopNav(
        showLogo: false,
        showBack: true,
        title: '統計',
        showBell: false,
        showWallet: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(Sp.s4),
        children: [
          _SummaryRow(
            completed: me.completedCount,
            published: me.publishedCount,
            earned: me.totalEarned,
          ),
          const SizedBox(height: Sp.s4),
          _ChartCard(
            title: '近 7 日收支 (UC)',
            subtitle: '藍 = 收入 · 紅 = 支出',
            child: SizedBox(
              height: 220,
              child: _IncomeBarChart(
                income: dailyIncome,
                outgo: dailyOutgo,
              ),
            ),
          ),
          const SizedBox(height: Sp.s4),
          _ChartCard(
            title: '我的任務狀態',
            subtitle: '發布 + 接單任務的分佈',
            child: SizedBox(
              height: 220,
              child: _TaskStatusPie(counts: taskStatus),
            ),
          ),
          const SizedBox(height: Sp.s4),
          _ChartCard(
            title: '完成任務分類',
            subtitle: '我已完成的任務分類次數',
            child: SizedBox(
              height: 220,
              child: _CategoryBar(counts: categoryCompleted),
            ),
          ),
          const SizedBox(height: Sp.s4),
          Text(
            '數據為 mock 前端示意,串接後端後將改為即時',
            style: textTheme.bodySmall
                ?.copyWith(color: AppColors.textMuted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: Sp.s8),
        ],
      ),
    );
  }

  List<double> _dailyIncome(List<AppTransaction> txs) {
    final now = DateTime.now();
    return List.generate(7, (i) {
      final day = DateTime(now.year, now.month, now.day)
          .subtract(Duration(days: 6 - i));
      final next = day.add(const Duration(days: 1));
      return txs
          .where((t) =>
              t.type.isInflow &&
              t.createdAt.isAfter(day) &&
              t.createdAt.isBefore(next))
          .fold<double>(0, (a, t) => a + t.amount);
    });
  }

  List<double> _dailyOutgo(List<AppTransaction> txs) {
    final now = DateTime.now();
    return List.generate(7, (i) {
      final day = DateTime(now.year, now.month, now.day)
          .subtract(Duration(days: 6 - i));
      final next = day.add(const Duration(days: 1));
      return txs
          .where((t) =>
              !t.type.isInflow &&
              t.createdAt.isAfter(day) &&
              t.createdAt.isBefore(next))
          .fold<double>(0, (a, t) => a + t.amount);
    });
  }

  Map<TaskStatus, int> _taskStatusCounts(List<Task> tasks, String me) {
    final mine = tasks.where(
      (t) => t.publisherId == me || t.hunterId == me,
    );
    final map = <TaskStatus, int>{for (final s in TaskStatus.values) s: 0};
    for (final t in mine) {
      map[t.status] = (map[t.status] ?? 0) + 1;
    }
    return map;
  }

  Map<TaskCategory, int> _categoryCompletedCounts(
    List<Task> tasks,
    String me,
  ) {
    final map = <TaskCategory, int>{
      for (final c in TaskCategory.values) c: 0,
    };
    for (final t in tasks) {
      if (t.status != TaskStatus.completed) continue;
      if (t.publisherId != me && t.hunterId != me) continue;
      map[t.category] = (map[t.category] ?? 0) + 1;
    }
    return map;
  }
}

class _SummaryRow extends StatelessWidget {
  final int completed;
  final int published;
  final double earned;
  const _SummaryRow({
    required this.completed,
    required this.published,
    required this.earned,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _Stat(label: '完成', value: '$completed'),
        _Stat(label: '發布', value: '$published'),
        _Stat(label: '累積收入', value: earned.toStringAsFixed(0)),
      ],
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
            Text(label, style: textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;
  const _ChartCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(Sp.s4),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: Rad.br16,
        border: Border.all(color: cs.outline),
        boxShadow: Elev.e1,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: textTheme.titleMedium),
          Text(subtitle,
              style: textTheme.bodySmall
                  ?.copyWith(color: cs.onSurfaceVariant)),
          const SizedBox(height: Sp.s3),
          child,
        ],
      ),
    );
  }
}

class _IncomeBarChart extends StatelessWidget {
  final List<double> income;
  final List<double> outgo;
  const _IncomeBarChart({required this.income, required this.outgo});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final maxV = [
      ...income,
      ...outgo,
      1.0,
    ].reduce((a, b) => a > b ? a : b);

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxV * 1.2,
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 22,
              getTitlesWidget: (value, meta) {
                final d = DateTime(now.year, now.month, now.day)
                    .subtract(Duration(days: 6 - value.toInt()));
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '${d.month}/${d.day}',
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textMuted,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: List.generate(7, (i) {
          return BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: income[i],
                color: AppColors.primary700,
                width: 6,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(3),
                ),
              ),
              BarChartRodData(
                toY: outgo[i],
                color: AppColors.error,
                width: 6,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(3),
                ),
              ),
            ],
            barsSpace: 2,
          );
        }),
      ),
    );
  }
}

class _TaskStatusPie extends StatelessWidget {
  final Map<TaskStatus, int> counts;
  const _TaskStatusPie({required this.counts});

  @override
  Widget build(BuildContext context) {
    const palette = {
      TaskStatus.pending: AppColors.warning,
      TaskStatus.inProgress: AppColors.primary700,
      TaskStatus.completed: AppColors.success,
      TaskStatus.cancelled: AppColors.neutral400,
    };
    const labels = {
      TaskStatus.pending: '待接單',
      TaskStatus.inProgress: '進行中',
      TaskStatus.completed: '已完成',
      TaskStatus.cancelled: '已取消',
    };
    final total = counts.values.fold<int>(0, (a, b) => a + b);
    if (total == 0) {
      return const Center(
        child: Text('沒有任務資料', style: TextStyle(color: AppColors.textMuted)),
      );
    }

    final sections = <PieChartSectionData>[];
    for (final entry in counts.entries) {
      if (entry.value == 0) continue;
      sections.add(PieChartSectionData(
        value: entry.value.toDouble(),
        color: palette[entry.key],
        title: '${entry.value}',
        titleStyle: const TextStyle(
          color: AppColors.white,
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
        radius: 60,
      ));
    }

    return Row(
      children: [
        SizedBox(
          width: 160,
          child: PieChart(
            PieChartData(
              sections: sections,
              centerSpaceRadius: 32,
              sectionsSpace: 2,
            ),
          ),
        ),
        const SizedBox(width: Sp.s4),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final entry in counts.entries)
                if (entry.value > 0) ...[
                  Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: palette[entry.key],
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${labels[entry.key]}  ${entry.value}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                ],
            ],
          ),
        ),
      ],
    );
  }
}

class _CategoryBar extends StatelessWidget {
  final Map<TaskCategory, int> counts;
  const _CategoryBar({required this.counts});

  @override
  Widget build(BuildContext context) {
    final total = counts.values.fold<int>(0, (a, b) => a + b);
    if (total == 0) {
      return const Center(
        child: Text('尚無完成任務', style: TextStyle(color: AppColors.textMuted)),
      );
    }
    final values = counts.values.toList();
    final maxV = values.fold<int>(1, (a, b) => a > b ? a : b);

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxV * 1.4,
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                final cat = TaskCategory.values[value.toInt()];
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    cat.label,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textMuted,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: List.generate(TaskCategory.values.length, (i) {
          final cat = TaskCategory.values[i];
          return BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: counts[cat]!.toDouble(),
                color: cat.background,
                width: 20,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
