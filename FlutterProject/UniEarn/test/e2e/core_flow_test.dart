import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uniearn/app.dart';
import 'package:uniearn/providers/onboarding_provider.dart';
import 'package:uniearn/router/app_router.dart';

/// Forces splash to route directly to /home instead of /onboarding,
/// since LocalStore (Hive) isn't initialised in widget tests.
class _OnboardedFake extends OnboardingNotifier {
  @override
  bool build() => true;
}

Widget _app() {
  return ProviderScope(
    overrides: [
      onboardingCompletedProvider.overrideWith(_OnboardedFake.new),
    ],
    child: const UniEarnApp(),
  );
}

/// Mobile-like viewport tall enough to fit long forms without scroll.
void _setPhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(480, 2000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

/// Widget-level end-to-end happy paths for the core transaction flow.
///
/// Run:
///   flutter test test/e2e/core_flow_test.dart
///
/// These live under test/ (not integration_test/) so they run in the regular
/// flutter_test harness without needing a real device/emulator.
///
/// Timings:
/// - Splash uses a 1400ms Timer; pump 2s to advance past it.
/// - Verify success holds a 1200ms Future.delayed before routing to rate.
void main() {
  setUpAll(() {
    // GoogleFonts tries to download Inter at runtime; disable to fall back
    // to the default font in this no-network test environment.
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('P4 → P9: FAB opens task create with fee breakdown',
      (tester) async {
    _setPhoneViewport(tester);
    await tester.pumpWidget(_app());
    await _bootToHome(tester);

    expect(find.text('任務大廳'), findsOneWidget);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.text('發布任務'), findsOneWidget);
    expect(find.textContaining('平台手續費'), findsWidgets);
    expect(find.textContaining('共扣'), findsWidgets);
  });

  testWidgets('P4 → P10 → P12 → P13: accept, verify code, submit rating',
      (tester) async {
    _setPhoneViewport(tester);
    await tester.pumpWidget(_app());
    await _bootToHome(tester);

    // Navigate directly to /tasks/t2 (seed PENDING task published by u_1,
    // code '1920'). Bypasses home-list sliver lazy-build in the test runner.
    expect(find.text('任務大廳'), findsOneWidget);
    final ctx = tester.element(find.text('任務大廳'));
    GoRouter.of(ctx).push('/tasks/t2');
    await tester.pumpAndSettle();

    // P10 detail: hunter view shows fee disclosure + 一鍵接單.
    expect(find.textContaining('完成後實領'), findsOneWidget);
    expect(find.text('一鍵接單'), findsOneWidget);

    await tester.tap(find.text('一鍵接單'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    // P12 verify page: enter the 4-digit code 1-9-2-0.
    expect(find.text('暗號驗證'), findsOneWidget);
    final digits = find.byType(TextField);
    expect(digits, findsNWidgets(4));
    await tester.enterText(digits.at(0), '1');
    await tester.enterText(digits.at(1), '9');
    await tester.enterText(digits.at(2), '2');
    await tester.enterText(digits.at(3), '0');
    await tester.pumpAndSettle();

    // Success card + 1200ms delay before route to rate.
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    // P13 rating page.
    expect(find.text('雙盲評價'), findsOneWidget);

    // Tap 5th star then submit. StarRating uses Icons.star_outline for
    // empty and Icons.star for filled.
    await tester.tap(find.byIcon(Icons.star_outline).at(4));
    await tester.pumpAndSettle();
    await tester.tap(find.text('提交評價'));
    await tester.pumpAndSettle();

    // Submitted but other side hasn't rated → waiting card.
    expect(find.text('已提交評價'), findsOneWidget);
  });
}

/// Pump the splash timer + initial animations so we land on /home.
/// Resets the module-level GoRouter in case a previous test left it
/// mid-flow (e.g. on /tasks/new).
Future<void> _bootToHome(WidgetTester tester) async {
  await tester.pump();
  appRouter.go('/splash');
  await tester.pumpAndSettle();
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle(const Duration(seconds: 1));
}
