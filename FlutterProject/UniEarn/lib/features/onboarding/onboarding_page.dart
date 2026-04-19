import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../providers/onboarding_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/primary_button.dart';

class _Slide {
  final IconData icon;
  final Color accent;
  final String title;
  final String body;
  const _Slide({
    required this.icon,
    required this.accent,
    required this.title,
    required this.body,
  });
}

const _slides = <_Slide>[
  _Slide(
    icon: Icons.rocket_launch,
    accent: AppColors.primary700,
    title: '30 秒發任務',
    body: '飲料、印東西、搬宿舍冰箱;\n填寫懸賞金,系統自動託管 UniCoin。',
  ),
  _Slide(
    icon: Icons.bolt,
    accent: AppColors.ctaGreen,
    title: '一鍵接單,順路就賺',
    body: '看到順路的任務,一鍵接單鎖定;\n完成後 UC 自動撥款到錢包。',
  ),
  _Slide(
    icon: Icons.key,
    accent: AppColors.highlight,
    title: '面交 + 4 碼暗號',
    body: '當面口頭告知或掃 QR,\n輸入暗號才撥款,杜絕線上詐騙。',
  ),
];

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_index < _slides.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    } else {
      _finish();
    }
  }

  void _skip() => _finish();

  void _finish() {
    ref.read(onboardingCompletedProvider.notifier).complete();
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isLast = _index == _slides.length - 1;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _skip,
                child: Text(isLast ? '' : '略過'),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (ctx, i) {
                  final s = _slides[i];
                  return Padding(
                    padding: const EdgeInsets.all(Sp.s8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            color: s.accent.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                            border: Border.all(color: s.accent, width: 2),
                          ),
                          child: Icon(s.icon, size: 64, color: s.accent),
                        ),
                        const SizedBox(height: Sp.s8),
                        Text(
                          s.title,
                          style: textTheme.headlineMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: Sp.s3),
                        Text(
                          s.body,
                          style: textTheme.bodyLarge?.copyWith(
                            color: AppColors.textMuted,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int i = 0; i < _slides.length; i++) ...[
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    width: _index == i ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _index == i
                          ? AppColors.primary700
                          : AppColors.neutral300,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(Sp.s4),
              child: PrimaryButton(
                label: isLast ? '開始使用' : '下一步',
                icon: isLast ? Icons.check : Icons.arrow_forward,
                onPressed: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
