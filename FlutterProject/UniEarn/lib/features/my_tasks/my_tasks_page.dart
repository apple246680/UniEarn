import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/task.dart';
import '../../providers/tasks_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/skeleton.dart';
import '../../widgets/task_card.dart';
import '../../widgets/ue_top_nav.dart';

class MyTasksPage extends ConsumerStatefulWidget {
  const MyTasksPage({super.key});

  @override
  ConsumerState<MyTasksPage> createState() => _MyTasksPageState();
}

class _MyTasksPageState extends ConsumerState<MyTasksPage> {
  TaskStatus? _statusFilter;
  final _search = TextEditingController();
  bool _refreshing = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() => _refreshing = true);
    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() => _refreshing = false);
  }

  @override
  Widget build(BuildContext context) {
    final published = ref.watch(publishedByMeProvider);
    final accepted = ref.watch(acceptedByMeProvider);
    final q = _search.text.trim().toLowerCase();

    List<Task> apply(List<Task> list) {
      return list.where((t) {
        if (_statusFilter != null && t.status != _statusFilter) return false;
        if (q.isEmpty) return true;
        return t.title.toLowerCase().contains(q) ||
            t.location.toLowerCase().contains(q) ||
            (t.description?.toLowerCase().contains(q) ?? false);
      }).toList();
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: const UeTopNav(),
        body: Column(
          children: [
            const TabBar(
              labelColor: AppColors.primary700,
              unselectedLabelColor: AppColors.textMuted,
              indicatorColor: AppColors.primary700,
              tabs: [
                Tab(text: '我發布的'),
                Tab(text: '我接的'),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Sp.s4, Sp.s3, Sp.s4, 0),
              child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: '搜尋任務標題 / 地點 / 備註',
                  prefixIcon:
                      const Icon(Icons.search, color: AppColors.textMuted),
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () {
                            _search.clear();
                            setState(() {});
                          },
                        ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: Sp.s3,
                    vertical: 0,
                  ),
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surface,
                  border: OutlineInputBorder(
                    borderRadius: Rad.brPill,
                    borderSide: BorderSide(
                      color: Theme.of(context).colorScheme.outline,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: Rad.brPill,
                    borderSide: BorderSide(
                      color: Theme.of(context).colorScheme.outline,
                    ),
                  ),
                ),
              ),
            ),
            _FilterRow(
              selected: _statusFilter,
              onSelect: (s) => setState(() => _statusFilter = s),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _TasksList(
                    items: apply(published),
                    isPublished: true,
                    refreshing: _refreshing,
                    onRefresh: _refresh,
                    emptyBody: '還沒有發布過任務',
                    emptyActionLabel: '去發布任務',
                    emptyAction: () => context.push('/tasks/new'),
                  ),
                  _TasksList(
                    items: apply(accepted),
                    isPublished: false,
                    refreshing: _refreshing,
                    onRefresh: _refresh,
                    emptyBody: '還沒有接過任務',
                    emptyActionLabel: '去任務大廳看看',
                    emptyAction: () => context.go('/home'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  final TaskStatus? selected;
  final ValueChanged<TaskStatus?> onSelect;
  const _FilterRow({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    const options = [null, ...TaskStatus.values];
    return SizedBox(
      height: 64,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(
          horizontal: Sp.s4,
          vertical: Sp.s3,
        ),
        scrollDirection: Axis.horizontal,
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: Sp.s2),
        itemBuilder: (ctx, i) {
          final s = options[i];
          final label = s == null ? '全部' : s.label;
          final on = s == selected;
          return ChoiceChip(
            label: Text(label),
            selected: on,
            onSelected: (_) => onSelect(s),
            backgroundColor: cs.surface,
            selectedColor: cs.primary,
            showCheckmark: false,
            visualDensity: VisualDensity.standard,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            labelPadding: const EdgeInsets.symmetric(horizontal: 6),
            padding: const EdgeInsets.symmetric(
              horizontal: Sp.s3,
              vertical: Sp.s2,
            ),
            labelStyle: TextStyle(
              color: on ? cs.onPrimary : cs.onSurface,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
            side: BorderSide(
              color: on ? cs.primary : cs.outline,
              width: 1,
            ),
            shape: const StadiumBorder(),
          );
        },
      ),
    );
  }
}

class _TasksList extends StatelessWidget {
  final List<Task> items;
  final bool isPublished;
  final bool refreshing;
  final Future<void> Function() onRefresh;
  final String emptyBody;
  final String emptyActionLabel;
  final VoidCallback emptyAction;
  const _TasksList({
    required this.items,
    required this.isPublished,
    required this.refreshing,
    required this.onRefresh,
    required this.emptyBody,
    required this.emptyActionLabel,
    required this.emptyAction,
  });

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (refreshing) {
      body = ListView.separated(
        padding: const EdgeInsets.fromLTRB(Sp.s4, Sp.s3, Sp.s4, Sp.s12),
        itemCount: 4,
        separatorBuilder: (_, _) => const SizedBox(height: Sp.s3),
        itemBuilder: (_, _) => const SkeletonTaskCard(),
      );
    } else if (items.isEmpty) {
      body = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.5,
            child: EmptyState(
              icon: Icons.assignment_outlined,
              title: '還沒有任務',
              body: emptyBody,
              actionLabel: emptyActionLabel,
              onAction: emptyAction,
            ),
          ),
        ],
      );
    } else {
      body = ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(Sp.s4, Sp.s3, Sp.s4, Sp.s12),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: Sp.s3),
        itemBuilder: (ctx, i) {
          final t = items[i];
          // Hunter side (isPublished=false): show net reward after platform fee
          // for non-cancelled tasks (cancelled never pays out anyway).
          final showNet =
              !isPublished && t.status != TaskStatus.cancelled;
          return TaskCard(
            task: t,
            showStatus: true,
            displayReward: showNet
                ? t.reward - computePlatformFee(t.reward)
                : null,
            rewardCaption: showNet ? '實領' : null,
            onTap: () => _routeFor(context, t),
          );
        },
      );
    }
    return RefreshIndicator(
      color: AppColors.primary700,
      onRefresh: onRefresh,
      child: body,
    );
  }

  void _routeFor(BuildContext context, Task t) {
    // Publisher side (我發布的): inProgress / completed → /tasks/:id/progress
    //   (shows 4-digit code + cancel / rate buttons)
    // Hunter side (我接的): inProgress → /tasks/:id (task detail shows
    //   '輸入暗號完成任務' + '聯絡發單者'); completed → /tasks/:id/rate
    //   so hunter can leave a rating after the work is done.
    if (isPublished) {
      if (t.status == TaskStatus.inProgress ||
          t.status == TaskStatus.completed) {
        context.push('/tasks/${t.id}/progress');
        return;
      }
      context.push('/tasks/${t.id}');
      return;
    }
    if (t.status == TaskStatus.completed) {
      context.push('/tasks/${t.id}/rate');
      return;
    }
    context.push('/tasks/${t.id}');
  }
}
