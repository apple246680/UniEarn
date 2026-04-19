import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../data/mock/mock_users.dart';
import '../../models/rating.dart';
import '../../providers/auth_provider.dart';
import '../../providers/ratings_provider.dart';
import '../../providers/tasks_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_shadows.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/star_rating.dart';
import '../../widgets/ue_text_field.dart';
import '../../widgets/ue_top_nav.dart';

class RatingPage extends ConsumerStatefulWidget {
  final String taskId;
  const RatingPage({super.key, required this.taskId});

  @override
  ConsumerState<RatingPage> createState() => _RatingPageState();
}

class _RatingPageState extends ConsumerState<RatingPage> {
  int _score = 0;
  final Set<String> _tags = {};
  final _comment = TextEditingController();

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final task = ref.watch(taskByIdProvider(widget.taskId));
    final me = ref.watch(currentUserProvider);
    ref.watch(ratingsProvider);
    final ratingsNotifier = ref.read(ratingsProvider.notifier);
    final textTheme = Theme.of(context).textTheme;

    if (task == null) {
      return Scaffold(
        appBar: const UeTopNav(
          showLogo: false,
          showBack: true,
          title: '雙盲評價',
          showBell: false,
          showWallet: false,
        ),
        body: const EmptyState(icon: Icons.search_off, title: '找不到這筆任務'),
      );
    }

    final myExisting = ratingsNotifier.from(
      taskId: widget.taskId,
      fromUserId: me.id,
    );
    final otherId =
        task.publisherId == me.id ? task.hunterId : task.publisherId;
    final otherRating = otherId == null
        ? null
        : ratingsNotifier.from(taskId: widget.taskId, fromUserId: otherId);
    final otherUser = otherId == null ? null : MockUsers.byId(otherId);

    final submitted = myExisting != null;
    final bothRated = submitted && otherRating != null;

    return Scaffold(
      appBar: const UeTopNav(
        showLogo: false,
        showBack: true,
        title: '雙盲評價',
        showBell: false,
        showWallet: false,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Sp.s4, Sp.s4, Sp.s4, Sp.s16),
        children: [
          _TaskSummary(
              title: task.title,
              reward: task.reward,
              completedAt: task.completedAt),
          const SizedBox(height: Sp.s6),
          if (otherUser != null) _OtherUserStrip(name: otherUser.displayName),
          const SizedBox(height: Sp.s4),
          if (bothRated)
            _RevealCard(
              otherRating: otherRating,
              otherName: otherUser?.displayName ?? '',
            )
          else if (submitted)
            const _WaitingCard()
          else ...[
            Text('給對方打幾顆星?', style: textTheme.titleLarge),
            const SizedBox(height: Sp.s3),
            Center(
              child: StarRating(
                value: _score.toDouble(),
                size: 40,
                onChanged: (v) => setState(() => _score = v),
              ),
            ),
            const SizedBox(height: Sp.s6),
            Text('快速標籤 (可複選)', style: textTheme.labelLarge),
            const SizedBox(height: Sp.s2),
            Wrap(
              spacing: Sp.s2,
              runSpacing: Sp.s2,
              children: [
                for (final t in RatingPresets.tags)
                  FilterChip(
                    label: Text(t),
                    selected: _tags.contains(t),
                    onSelected: (on) => setState(
                      () => on ? _tags.add(t) : _tags.remove(t),
                    ),
                    selectedColor: AppColors.accent200,
                    checkmarkColor: AppColors.primary700,
                  ),
              ],
            ),
            const SizedBox(height: Sp.s4),
            UeTextField(
              label: '文字回饋 (選填)',
              hint: '分享這次的合作體驗',
              controller: _comment,
              maxLines: 3,
              maxLength: 100,
            ),
            const SizedBox(height: Sp.s6),
            PrimaryButton(
              label: '提交評價',
              icon: Icons.send,
              onPressed: _score > 0 && otherId != null
                  ? () => _submit(me.id, otherId)
                  : null,
            ),
          ],
          const SizedBox(height: Sp.s6),
          TextButton(
            onPressed: () => context.go('/my-tasks'),
            child: const Text('返回我的任務'),
          ),
        ],
      ),
    );
  }

  void _submit(String fromId, String toId) {
    ref.read(ratingsProvider.notifier).submit(
          taskId: widget.taskId,
          fromUserId: fromId,
          toUserId: toId,
          score: _score,
          comment: _comment.text.trim().isEmpty ? null : _comment.text.trim(),
          tags: _tags.toList(),
        );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('評價已提交')),
    );
  }
}

class _TaskSummary extends StatelessWidget {
  final String title;
  final double reward;
  final DateTime? completedAt;
  const _TaskSummary({
    required this.title,
    required this.reward,
    required this.completedAt,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(Sp.s4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: Rad.br16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: textTheme.titleMedium)),
              Text(
                '${reward.toStringAsFixed(0)} UC',
                style: textTheme.headlineMedium
                    ?.copyWith(color: AppColors.primary700),
              ),
            ],
          ),
          if (completedAt != null) ...[
            const SizedBox(height: Sp.s2),
            Text(
              '完成時間 ${DateFormat('yyyy/MM/dd HH:mm:ss').format(completedAt!)}',
              style: textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

class _OtherUserStrip extends StatelessWidget {
  final String name;
  const _OtherUserStrip({required this.name});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: AppColors.accent200,
          child: Text(
            name.characters.first,
            style: const TextStyle(
              color: AppColors.primary700,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: Sp.s2),
        Text('對象:$name', style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}

class _WaitingCard extends StatelessWidget {
  const _WaitingCard();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(Sp.s6),
      decoration: BoxDecoration(
        color: AppColors.accent200,
        borderRadius: Rad.br16,
      ),
      child: Column(
        children: [
          const Icon(Icons.hourglass_top_outlined,
              size: 48, color: AppColors.primary700),
          const SizedBox(height: Sp.s3),
          Text('已提交評價', style: textTheme.titleMedium),
          const SizedBox(height: Sp.s1),
          Text(
            '等待對方評價後將揭曉結果',
            style: textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _RevealCard extends StatelessWidget {
  final Rating otherRating;
  final String otherName;
  const _RevealCard({required this.otherRating, required this.otherName});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(Sp.s4),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: Rad.br16,
        border: Border.all(color: AppColors.border),
        boxShadow: Elev.e1,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$otherName 給你的評價', style: textTheme.titleMedium),
          const SizedBox(height: Sp.s3),
          StarRating(value: otherRating.score.toDouble(), size: 28),
          const SizedBox(height: Sp.s3),
          if (otherRating.tags.isNotEmpty)
            Wrap(
              spacing: Sp.s2,
              runSpacing: Sp.s2,
              children: [
                for (final t in otherRating.tags)
                  Chip(
                    label: Text(t),
                    backgroundColor: AppColors.accent200,
                    side: BorderSide.none,
                  ),
              ],
            ),
          if (otherRating.comment != null) ...[
            const SizedBox(height: Sp.s3),
            Text(otherRating.comment!, style: textTheme.bodyMedium),
          ],
        ],
      ),
    );
  }
}
