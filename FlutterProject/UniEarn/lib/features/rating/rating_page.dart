import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
import '../../widgets/secondary_button.dart';
import '../../widgets/star_rating.dart';
import '../../widgets/ue_text_field.dart';
import '../../widgets/ue_top_nav.dart';

class RatingPage extends ConsumerStatefulWidget {
  final String taskId;
  const RatingPage({super.key, required this.taskId});

  @override
  ConsumerState<RatingPage> createState() => _RatingPageState();
}

class _RatingPageState extends ConsumerState<RatingPage>
    with SingleTickerProviderStateMixin {
  int _score = 0;
  final Set<String> _tags = {};
  final _comment = TextEditingController();
  late AnimationController _checkAnim;
  late Animation<double> _checkScale;

  @override
  void initState() {
    super.initState();
    _checkAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _checkScale = CurvedAnimation(
      parent: _checkAnim,
      curve: Curves.elasticOut,
    );
  }

  @override
  void dispose() {
    _comment.dispose();
    _checkAnim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final task = ref.watch(taskByIdProvider(widget.taskId));
    final me = ref.watch(currentUserProvider);
    ref.watch(ratingsProvider);
    final ratingsNotifier = ref.read(ratingsProvider.notifier);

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
    final otherName = otherUser?.displayName ?? '對方';

    final submitted = myExisting != null;
    final bothRated = submitted && otherRating != null;

    return Scaffold(
      appBar: UeTopNav(
        showLogo: false,
        showBack: true,
        title: bothRated ? '評價結果' : '雙盲評價',
        showBell: false,
        showWallet: false,
        onBack: submitted && !bothRated
            ? () => context.go('/home')
            : null,
      ),
      body: bothRated
          ? _buildRevealView(context, myExisting, otherRating, otherName, task)
          : submitted
              ? _buildWaitingView(context, otherName)
              : _buildInputView(context, me.id, otherId, otherName, task),
    );
  }

  // ── P13: Input View ──────────────────────────────────────────────
  Widget _buildInputView(
    BuildContext context,
    String myId,
    String? otherId,
    String otherName,
    dynamic task,
  ) {
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(Sp.s4, Sp.s4, Sp.s4, Sp.s16),
      children: [
        _TaskSummaryCard(
          title: task.title,
          reward: task.reward,
          otherName: otherName,
        ),
        const SizedBox(height: Sp.s8),
        Center(
          child: Text(
            '你的評價如何？',
            style: textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.primary700,
            ),
          ),
        ),
        const SizedBox(height: Sp.s4),
        Center(
          child: StarRating(
            value: _score.toDouble(),
            size: 44,
            onChanged: (v) => setState(() => _score = v),
          ),
        ),
        const SizedBox(height: Sp.s6),
        Wrap(
          spacing: Sp.s2,
          runSpacing: Sp.s2,
          children: [
            for (final t in RatingPresets.tags)
              _RatingTag(
                label: t,
                selected: _tags.contains(t),
                onTap: () => setState(
                  () => _tags.contains(t) ? _tags.remove(t) : _tags.add(t),
                ),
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
              ? () => _submit(myId, otherId)
              : null,
        ),
        const SizedBox(height: Sp.s3),
        Center(
          child: Text(
            '🔒 雙盲評價：雙方都提交後才揭曉',
            style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
          ),
        ),
      ],
    );
  }

  // ── P13b: Waiting View ───────────────────────────────────────────
  Widget _buildWaitingView(BuildContext context, String otherName) {
    final textTheme = Theme.of(context).textTheme;
    _checkAnim.forward();

    return ListView(
      padding: const EdgeInsets.fromLTRB(Sp.s4, Sp.s4, Sp.s4, Sp.s16),
      children: [
        const SizedBox(height: Sp.s8),
        Center(
          child: ScaleTransition(
            scale: _checkScale,
            child: Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.primary700, width: 3),
              ),
              child: const Icon(
                Icons.check,
                size: 48,
                color: AppColors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: Sp.s6),
        Center(
          child: Text(
            '評價已送出！',
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.primary700,
            ),
          ),
        ),
        const SizedBox(height: Sp.s2),
        Center(
          child: Text(
            '等待對方完成評價...',
            style: textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
          ),
        ),
        const SizedBox(height: Sp.s8),
        _StatusRow(otherName: otherName),
        const SizedBox(height: Sp.s6),
        Center(
          child: Text(
            '🔒 雙方都提交後將自動揭曉結果',
            style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
          ),
        ),
        const SizedBox(height: Sp.s8),
        SecondaryButton(
          label: '返回首頁',
          expanded: true,
          onPressed: () => context.go('/home'),
        ),
      ],
    );
  }

  // ── P13c: Reveal View ────────────────────────────────────────────
  Widget _buildRevealView(
    BuildContext context,
    Rating myRating,
    Rating otherRating,
    String otherName,
    dynamic task,
  ) {
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(Sp.s4, Sp.s4, Sp.s4, Sp.s16),
      children: [
        _TaskSummaryCard(
          title: task.title,
          reward: task.reward,
          otherName: otherName,
        ),
        const SizedBox(height: Sp.s6),
        _RatingResultCard(
          sectionTitle: '你給$otherName的評價',
          rating: myRating,
        ),
        const SizedBox(height: Sp.s3),
        const Divider(color: AppColors.neutral300),
        const SizedBox(height: Sp.s3),
        _RatingResultCard(
          sectionTitle: '$otherName給你的評價',
          rating: otherRating,
        ),
        const SizedBox(height: Sp.s8),
        PrimaryButton(
          label: '完成',
          onPressed: () => context.go('/my-tasks'),
        ),
        const SizedBox(height: Sp.s3),
        Center(
          child: Text(
            '感謝你的評價，這將幫助社群更好！',
            style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
          ),
        ),
      ],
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
  }
}

// ═══════════════════════════════════════════════════════════════════
//  Sub-widgets
// ═══════════════════════════════════════════════════════════════════

/// Task summary card with shadow — shared by P13 & P13c.
class _TaskSummaryCard extends StatelessWidget {
  final String title;
  final double reward;
  final String otherName;
  const _TaskSummaryCard({
    required this.title,
    required this.reward,
    required this.otherName,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(Sp.s4),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: Rad.br16,
        border: Border.all(color: AppColors.primary700, width: 1.5),
        boxShadow: Elev.e1,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.primary700,
            ),
          ),
          const SizedBox(height: Sp.s1),
          Text(
            '${reward.toStringAsFixed(0)} UC · 已完成 · 對象：$otherName',
            style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}

/// Pill-shaped tag chip matching Figma style.
class _RatingTag extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _RatingTag({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: Sp.s3, vertical: Sp.s1),
        decoration: BoxDecoration(
          color: selected ? AppColors.accent700 : AppColors.accent200,
          borderRadius: Rad.brPill,
          border: Border.all(
            color: AppColors.primary700,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? AppColors.white : AppColors.primary700,
          ),
        ),
      ),
    );
  }
}

/// Status row showing both parties' submission status (P13b).
class _StatusRow extends StatelessWidget {
  final String otherName;
  const _StatusRow({required this.otherName});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: Sp.s4, horizontal: Sp.s6),
      decoration: BoxDecoration(
        color: AppColors.accent200,
        borderRadius: Rad.br16,
        border: Border.all(color: AppColors.primary700, width: 1.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // My status — submitted
          Column(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primary700, width: 2),
                ),
                child: const Icon(Icons.check, color: AppColors.white, size: 24),
              ),
              const SizedBox(height: Sp.s2),
              Text(
                '你 · 已提交',
                style: textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary700,
                ),
              ),
            ],
          ),

          // Connector
          SizedBox(
            width: 60,
            child: CustomPaint(painter: _DashedLinePainter()),
          ),

          // Other status — waiting
          Column(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.highlight,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primary700, width: 2),
                ),
                child: const Icon(Icons.hourglass_top,
                    color: AppColors.primary700, size: 22),
              ),
              const SizedBox(height: Sp.s2),
              Text(
                '$otherName · 等待中',
                style: textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Dashed line painter for the status connector.
class _DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary700
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    const dashWidth = 6.0;
    const gap = 4.0;
    double x = 0;
    final y = size.height / 2;

    while (x < size.width) {
      canvas.drawLine(Offset(x, y), Offset(x + dashWidth, y), paint);
      x += dashWidth + gap;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Rating result card showing one party's rating (P13c).
class _RatingResultCard extends StatelessWidget {
  final String sectionTitle;
  final Rating rating;
  const _RatingResultCard({
    required this.sectionTitle,
    required this.rating,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          sectionTitle,
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.primary700,
          ),
        ),
        const SizedBox(height: Sp.s3),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(Sp.s4),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: Rad.br16,
            border: Border.all(color: AppColors.primary700, width: 1.5),
            boxShadow: Elev.e1,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Stars + score
              Row(
                children: [
                  StarRating(value: rating.score.toDouble(), size: 28),
                  const SizedBox(width: Sp.s3),
                  Text(
                    '${rating.score}.0',
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary700,
                    ),
                  ),
                ],
              ),
              if (rating.tags.isNotEmpty) ...[
                const SizedBox(height: Sp.s3),
                Wrap(
                  spacing: Sp.s2,
                  runSpacing: Sp.s2,
                  children: [
                    for (final t in rating.tags)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Sp.s3,
                          vertical: Sp.s1,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accent700,
                          borderRadius: Rad.brPill,
                        ),
                        child: Text(
                          t,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
              if (rating.comment != null) ...[
                const SizedBox(height: Sp.s3),
                Text(
                  '「${rating.comment}」',
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textMuted,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
