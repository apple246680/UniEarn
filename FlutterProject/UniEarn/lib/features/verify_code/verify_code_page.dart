import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/tasks_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_shadows.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/code_input.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/secondary_button.dart';
import '../../widgets/ue_top_nav.dart';
import 'qr_scan_page.dart';

enum _VerifyPhase { input, success, locked }

class VerifyCodePage extends ConsumerStatefulWidget {
  final String taskId;
  const VerifyCodePage({super.key, required this.taskId});

  @override
  ConsumerState<VerifyCodePage> createState() => _VerifyCodePageState();
}

class _VerifyCodePageState extends ConsumerState<VerifyCodePage>
    with SingleTickerProviderStateMixin {
  _VerifyPhase _phase = _VerifyPhase.input;
  int _tries = 0;
  bool _hasError = false;
  String _current = '';

  static const int _maxTries = 5;
  late final AnimationController _shake;

  @override
  void initState() {
    super.initState();
    _shake = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  void _submit() {
    if (_current.length != 4) return;
    final task = ref.read(taskByIdProvider(widget.taskId));
    final ok = ref.read(tasksProvider.notifier).verifyCode(
          taskId: widget.taskId,
          code: _current,
        );
    if (ok) {
      setState(() => _phase = _VerifyPhase.success);
      if (task != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('已入帳 ${task.reward.toStringAsFixed(0)} UC'),
            backgroundColor: AppColors.success,
          ),
        );
      }
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (!mounted) return;
        context.go('/tasks/${widget.taskId}/rate');
      });
      return;
    }
    setState(() {
      _tries++;
      _hasError = true;
      if (_tries >= _maxTries) {
        _phase = _VerifyPhase.locked;
      }
    });
    _shake.forward(from: 0);
  }

  Future<void> _openScanner() async {
    final result = await Navigator.of(context).push<QrScanResult>(
      MaterialPageRoute(
        builder: (_) => QrScanPage(expectedTaskId: widget.taskId),
        fullscreenDialog: true,
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      _current = result.code;
      _hasError = false;
    });
    _submit();
  }

  @override
  Widget build(BuildContext context) {
    final task = ref.watch(taskByIdProvider(widget.taskId));
    final textTheme = Theme.of(context).textTheme;

    if (task == null) {
      return Scaffold(
        appBar: const UeTopNav(
          showLogo: false,
          showBack: true,
          title: '暗號驗證',
          showBell: false,
          showWallet: false,
        ),
        body: const EmptyState(icon: Icons.search_off, title: '找不到這筆任務'),
      );
    }

    return Scaffold(
      appBar: const UeTopNav(
        showLogo: false,
        showBack: true,
        title: '暗號驗證',
        showBell: false,
        showWallet: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(Sp.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(Sp.s4),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: Rad.br16,
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(task.title,
                        style: textTheme.titleMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                  ),
                  Text(
                    '${task.reward.toStringAsFixed(0)} UC',
                    style: textTheme.headlineMedium
                        ?.copyWith(color: AppColors.primary700),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Sp.s8),
            if (_phase == _VerifyPhase.input) ...[
              Text(
                '請輸入發單者口頭告知的 4 碼暗號',
                style: textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: Sp.s6),
              AnimatedBuilder(
                animation: _shake,
                builder: (ctx, child) {
                  final dx = sin(_shake.value * pi * 3) * 10 *
                      (1 - _shake.value);
                  return Transform.translate(
                    offset: Offset(dx, 0),
                    child: child,
                  );
                },
                child: CodeInput(
                  length: 4,
                  hasError: _hasError,
                  onChanged: (v) {
                    _current = v;
                    if (_hasError) setState(() => _hasError = false);
                  },
                  onCompleted: (v) {
                    _current = v;
                    _submit();
                  },
                ),
              ),
              const SizedBox(height: Sp.s4),
              if (_hasError)
                Text(
                  '暗號錯誤,還剩 ${_maxTries - _tries} 次機會',
                  style: textTheme.bodySmall
                      ?.copyWith(color: AppColors.error),
                  textAlign: TextAlign.center,
                ),
              const SizedBox(height: Sp.s4),
              SecondaryButton(
                label: '掃描對方 QR',
                icon: Icons.qr_code_scanner,
                expanded: true,
                onPressed: _openScanner,
              ),
              const SizedBox(height: Sp.s2),
              SecondaryButton(
                label: '聯絡發單者',
                icon: Icons.chat_bubble_outline,
                expanded: true,
                onPressed: () =>
                    context.push('/chats/${widget.taskId}'),
              ),
              const Spacer(),
              PrimaryButton(
                label: '驗證',
                onPressed: _current.length == 4 ? _submit : null,
              ),
            ] else if (_phase == _VerifyPhase.success)
              _SuccessCard(reward: task.reward)
            else
              const _LockedCard(),
          ],
        ),
      ),
    );
  }
}

class _SuccessCard extends StatelessWidget {
  final double reward;
  const _SuccessCard({required this.reward});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(Sp.s8),
      decoration: BoxDecoration(
        color: AppColors.success,
        borderRadius: Rad.br24,
        boxShadow: Elev.e3,
      ),
      child: Column(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 600),
            curve: Curves.elasticOut,
            builder: (ctx, v, child) => Transform.scale(scale: v, child: child),
            child: const Icon(
              Icons.check_circle,
              size: 72,
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: Sp.s3),
          Text(
            '任務完成',
            style:
                textTheme.headlineMedium?.copyWith(color: AppColors.white),
          ),
          const SizedBox(height: Sp.s2),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOut,
            builder: (ctx, v, child) => Opacity(opacity: v, child: child),
            child: Text(
              '${reward.toStringAsFixed(0)} UC 已入帳',
              style: textTheme.titleMedium?.copyWith(color: AppColors.white),
            ),
          ),
          const SizedBox(height: Sp.s4),
          Text(
            '即將跳至評價頁面',
            style: textTheme.bodySmall?.copyWith(color: AppColors.white),
          ),
        ],
      ),
    );
  }
}

class _LockedCard extends StatelessWidget {
  const _LockedCard();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(Sp.s8),
      decoration: BoxDecoration(
        color: AppColors.error,
        borderRadius: Rad.br24,
        boxShadow: Elev.e3,
      ),
      child: Column(
        children: [
          const Icon(Icons.lock, size: 72, color: AppColors.white),
          const SizedBox(height: Sp.s3),
          Text(
            '已超過嘗試上限',
            style:
                textTheme.headlineMedium?.copyWith(color: AppColors.white),
          ),
          const SizedBox(height: Sp.s2),
          Text(
            '請聯繫發單者或客服協助處理',
            style: textTheme.bodyMedium?.copyWith(color: AppColors.white),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
