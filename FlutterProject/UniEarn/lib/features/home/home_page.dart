import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/task.dart';
import '../../providers/auth_provider.dart';
import '../../providers/tasks_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/category_chip.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/featured_task_card.dart';
import '../../widgets/skeleton.dart';
import '../../widgets/task_card.dart';
import '../../widgets/ue_top_nav.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  TaskCategory? _selected;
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
    final me = ref.watch(currentUserProvider);
    final all = ref.watch(pendingTasksProvider);
    final textTheme = Theme.of(context).textTheme;

    final q = _search.text.trim().toLowerCase();
    final filtered = all.where((t) {
      if (_selected != null && t.category != _selected) return false;
      if (q.isEmpty) return true;
      return t.title.toLowerCase().contains(q) ||
          t.location.toLowerCase().contains(q) ||
          (t.description?.toLowerCase().contains(q) ?? false);
    }).toList();

    return Scaffold(
      appBar: const UeTopNav(),
      body: RefreshIndicator(
        color: AppColors.primary700,
        onRefresh: _refresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(Sp.s4, Sp.s6, Sp.s4, Sp.s3),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '早安,${me.displayName}',
                      style: textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '今天想賺點什麼?',
                      style: textTheme.bodyLarge?.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(Sp.s4, 0, Sp.s4, Sp.s2),
              sliver: SliverToBoxAdapter(
                child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: '搜尋任務標題 / 地點 / 備註',
                    prefixIcon: const Icon(Icons.search,
                        color: AppColors.textMuted),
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
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 108,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Sp.s4,
                    vertical: Sp.s2,
                  ),
                  scrollDirection: Axis.horizontal,
                  itemCount: TaskCategory.values.length,
                  separatorBuilder: (_, _) => const SizedBox(width: Sp.s3),
                  itemBuilder: (ctx, i) {
                    final c = TaskCategory.values[i];
                    return CategoryChip(
                      category: c,
                      selected: _selected == c,
                      onTap: () => setState(
                        () => _selected = _selected == c ? null : c,
                      ),
                    );
                  },
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(Sp.s4, Sp.s4, Sp.s4, 0),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Text('任務大廳', style: textTheme.titleLarge),
                    const Spacer(),
                    Text(
                      '${filtered.length} 筆',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            if (_refreshing)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(Sp.s4, Sp.s3, Sp.s4, Sp.s16),
                sliver: SliverList.separated(
                  itemCount: 4,
                  separatorBuilder: (_, _) => const SizedBox(height: Sp.s3),
                  itemBuilder: (_, _) => const SkeletonTaskCard(),
                ),
              )
            else if (filtered.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.inbox_outlined,
                  title: '目前沒有任務',
                  body: '換個分類或關鍵字看看,或自己發一筆任務',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(Sp.s4, Sp.s3, Sp.s4, Sp.s16),
                sliver: SliverList.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: Sp.s3),
                  itemBuilder: (ctx, i) {
                    final t = filtered[i];
                    final card = i == 0
                        ? FeaturedTaskCard(
                            task: t,
                            onTap: () => context.push('/tasks/${t.id}'),
                            onAccept: () => context.push('/tasks/${t.id}'),
                            onAsk: () => context.push('/chats/${t.id}'),
                          )
                        : TaskCard(
                            task: t,
                            onTap: () => context.push('/tasks/${t.id}'),
                          );
                    return _StaggeredFade(
                      delayMs: (i * 40).clamp(0, 240),
                      child: card,
                    );
                  },
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary700,
        foregroundColor: AppColors.white,
        onPressed: () => context.push('/tasks/new'),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _StaggeredFade extends StatefulWidget {
  final int delayMs;
  final Widget child;
  const _StaggeredFade({required this.delayMs, required this.child});

  @override
  State<_StaggeredFade> createState() => _StaggeredFadeState();
}

class _StaggeredFadeState extends State<_StaggeredFade>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
  );
  late final Animation<double> _opacity = CurvedAnimation(
    parent: _ctrl,
    curve: Curves.easeOut,
  );
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0, 0.08),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: widget.delayMs), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}
