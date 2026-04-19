import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../models/task.dart';
import '../../providers/auth_provider.dart';
import '../../providers/tasks_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/ue_modal.dart';
import '../../widgets/ue_text_field.dart';
import '../../widgets/ue_top_nav.dart';

class TaskCreatePage extends ConsumerStatefulWidget {
  const TaskCreatePage({super.key});

  @override
  ConsumerState<TaskCreatePage> createState() => _TaskCreatePageState();
}

const _locationPresets = <String>[
  '女一舍',
  '女二舍',
  '男一舍',
  '男二舍',
  '圖書館',
  '校門口',
  '學餐',
  '體育館',
];
const _locationCustom = '自訂';

class _TaskCreatePageState extends ConsumerState<TaskCreatePage> {
  final _title = TextEditingController();
  final _location = TextEditingController();
  final _description = TextEditingController();
  final _reward = TextEditingController(text: '50');
  TaskCategory _category = TaskCategory.errand;
  DateTime? _deadline;
  bool _isUrgent = false;
  String? _locationPreset;

  @override
  void dispose() {
    _title.dispose();
    _location.dispose();
    _description.dispose();
    _reward.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(currentUserProvider);
    final textTheme = Theme.of(context).textTheme;
    final reward = int.tryParse(_reward.text) ?? 0;
    final fee = reward > 0 ? computePlatformFee(reward.toDouble()).toInt() : 0;
    final total = reward + fee;
    final balanceOK = total <= me.walletBalance;
    final formOK = _title.text.trim().isNotEmpty &&
        _location.text.trim().isNotEmpty &&
        reward >= 10 &&
        balanceOK;

    return Scaffold(
      appBar: const UeTopNav(
        showLogo: false,
        showBack: true,
        title: '發布任務',
        showBell: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(Sp.s4),
        children: [
          UeTextField(
            label: '任務標題',
            hint: '例:幫忙買大門口的滷味',
            controller: _title,
            maxLength: 30,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: Sp.s4),
          Text('分類', style: textTheme.labelLarge),
          const SizedBox(height: Sp.s2),
          Wrap(
            spacing: Sp.s2,
            runSpacing: Sp.s2,
            children: [
              for (final c in TaskCategory.values)
                _CategoryOption(
                  category: c,
                  selected: _category == c,
                  onTap: () => setState(() => _category = c),
                ),
            ],
          ),
          const SizedBox(height: Sp.s4),
          Text('地點', style: textTheme.labelLarge),
          const SizedBox(height: Sp.s2),
          DropdownButtonFormField<String>(
            initialValue: _locationPreset,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.place_outlined, size: 20),
              hintText: '選擇地點',
            ),
            items: [
              for (final p in _locationPresets)
                DropdownMenuItem(value: p, child: Text(p)),
              const DropdownMenuItem(
                value: _locationCustom,
                child: Text('自訂地點'),
              ),
            ],
            onChanged: (v) => setState(() {
              _locationPreset = v;
              if (v != null && v != _locationCustom) {
                _location.text = v;
              } else if (v == _locationCustom) {
                _location.clear();
              }
            }),
          ),
          if (_locationPreset == _locationCustom) ...[
            const SizedBox(height: Sp.s3),
            UeTextField(
              hint: '例:女二舍 3 樓交誼廳',
              controller: _location,
              onChanged: (_) => setState(() {}),
            ),
          ],
          const SizedBox(height: Sp.s4),
          _DeadlinePicker(
            deadline: _deadline,
            onPick: (dt) => setState(() => _deadline = dt),
          ),
          const SizedBox(height: Sp.s4),
          UeTextField(
            label: '備註說明(選填)',
            hint: '描述任務細節,例如口味、地點等',
            controller: _description,
            maxLines: 4,
            maxLength: 200,
          ),
          const SizedBox(height: Sp.s4),
          UeTextField(
            label: '懸賞金 (最低 10 UC)',
            hint: '50',
            controller: _reward,
            keyboardType: TextInputType.number,
            prefixIcon: Icons.savings_outlined,
            onChanged: (_) => setState(() {}),
            errorText: reward > 0 && reward < 10
                ? '最低 10 UC'
                : (!balanceOK
                    ? '餘額不足 (需 $total UC),目前 ${me.walletBalance.toStringAsFixed(0)} UC'
                    : null),
          ),
          const SizedBox(height: Sp.s3),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('標記為急件'),
            subtitle: const Text('顯示黃色急件標籤,更快被看到'),
            value: _isUrgent,
            activeThumbColor: AppColors.warning,
            onChanged: (v) => setState(() => _isUrgent = v),
          ),
          const SizedBox(height: Sp.s6),
          Container(
            padding: const EdgeInsets.all(Sp.s3),
            decoration: BoxDecoration(
              color: AppColors.accent200,
              borderRadius: Rad.br12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _FeeRow(label: '懸賞金 (託管)', amount: reward),
                const SizedBox(height: Sp.s1),
                _FeeRow(
                  label: '平台手續費 (10%,最低 5 UC)',
                  amount: fee,
                  muted: true,
                ),
                const Divider(height: Sp.s4),
                _FeeRow(label: '共扣款', amount: total, bold: true),
                const SizedBox(height: Sp.s2),
                Text(
                  '目前餘額 ${me.walletBalance.toStringAsFixed(0)} UC。任務完成後懸賞撥給獵人 (獵人另扣 10% 手續費);若取消,退回懸賞,手續費不退。',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.primary900,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Sp.s6),
          PrimaryButton(
            label: balanceOK ? '確認發布 · 共扣 $total UC' : '餘額不足,無法發布',
            icon: Icons.check,
            onPressed: formOK ? _onPublish : null,
          ),
          const SizedBox(height: Sp.s8),
        ],
      ),
    );
  }

  Future<void> _onPublish() async {
    final reward = int.parse(_reward.text).toDouble();
    final fee = computePlatformFee(reward);
    final total = reward + fee;
    final ok = await UeModal.confirm(
      context: context,
      title: '確定發布任務?',
      body: '懸賞 ${reward.toStringAsFixed(0)} UC + 手續費 ${fee.toStringAsFixed(0)} UC = 共扣 ${total.toStringAsFixed(0)} UC。任務完成後懸賞撥給獵人,取消不退手續費。',
      confirmLabel: '確認發布',
    );
    if (!ok || !mounted) return;

    final me = ref.read(currentUserProvider);
    ref.read(tasksProvider.notifier).createTask(
          publisherId: me.id,
          title: _title.text.trim(),
          category: _category,
          location: _location.text.trim(),
          reward: reward,
          deadline: _deadline,
          description: _description.text.trim().isEmpty
              ? null
              : _description.text.trim(),
          isUrgent: _isUrgent,
        );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('任務已發布,UC 已託管')),
    );
    context.go('/home');
  }
}

class _FeeRow extends StatelessWidget {
  final String label;
  final int amount;
  final bool bold;
  final bool muted;
  const _FeeRow({
    required this.label,
    required this.amount,
    this.bold = false,
    this.muted = false,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color = muted ? AppColors.textMuted : AppColors.primary900;
    final weight = bold ? FontWeight.w700 : FontWeight.w500;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              color: color,
              fontWeight: weight,
            ),
          ),
        ),
        Text(
          '$amount UC',
          style: textTheme.bodySmall?.copyWith(
            color: color,
            fontWeight: weight,
          ),
        ),
      ],
    );
  }
}

class _CategoryOption extends StatelessWidget {
  final TaskCategory category;
  final bool selected;
  final VoidCallback onTap;
  const _CategoryOption({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: Rad.br12,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: Sp.s3,
          vertical: Sp.s3,
        ),
        decoration: BoxDecoration(
          color: selected ? category.background : AppColors.white,
          borderRadius: Rad.br12,
          border: Border.all(
            color: selected ? AppColors.primary900 : AppColors.border,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              category.icon,
              size: 18,
              color: selected ? category.foreground : AppColors.textMuted,
            ),
            const SizedBox(width: Sp.s1),
            Text(
              category.label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color:
                        selected ? category.foreground : AppColors.textPrimary,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeadlinePicker extends StatelessWidget {
  final DateTime? deadline;
  final ValueChanged<DateTime?> onPick;
  const _DeadlinePicker({required this.deadline, required this.onPick});

  @override
  Widget build(BuildContext context) {
    final text = deadline == null
        ? '不限時間'
        : DateFormat('yyyy/MM/dd HH:mm:ss').format(deadline!);
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: Rad.br12,
      onTap: () => _pick(context),
      child: Container(
        padding: const EdgeInsets.all(Sp.s3),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: Rad.br12,
          border: Border.all(color: cs.outline),
        ),
        child: Row(
          children: [
            const Icon(Icons.schedule, size: 18, color: AppColors.textMuted),
            const SizedBox(width: Sp.s2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('截止時間',
                      style: Theme.of(context).textTheme.labelLarge),
                  Text(text,
                      style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
            if (deadline != null)
              IconButton(
                icon: const Icon(Icons.close, size: 18),
                onPressed: () => onPick(null),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: deadline ?? now.add(const Duration(hours: 2)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 30)),
    );
    if (date == null || !context.mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
        deadline ?? now.add(const Duration(hours: 2)),
      ),
    );
    if (time == null) return;
    onPick(DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }
}
