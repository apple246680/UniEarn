import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/email_verify_page.dart';
import '../features/auth/login_page.dart';
import '../features/auth/register_step1_phone.dart';
import '../features/auth/register_step2_account.dart';
import '../features/auth/register_step3_email.dart';
import '../features/auth/register_step4_profile.dart';
import '../features/chat/chat_list_page.dart';
import '../features/chat/chat_room_page.dart';
import '../features/dev/dev_panel_page.dart';
import '../features/home/home_page.dart';
import '../features/my_tasks/my_tasks_page.dart';
import '../features/notifications/notifications_page.dart';
import '../features/onboarding/onboarding_page.dart';
import '../features/profile/change_password_page.dart';
import '../features/profile/edit_profile_page.dart';
import '../features/profile/profile_page.dart';
import '../features/profile/settings_page.dart';
import '../features/rating/rating_page.dart';
import '../features/splash/splash_page.dart';
import '../features/stats/stats_page.dart';
import '../features/support/support_page.dart';
import '../features/verification/pending_review_page.dart';
import '../features/task_create/task_create_page.dart';
import '../features/task_detail/task_detail_page.dart';
import '../features/task_in_progress/task_in_progress_page.dart';
import '../features/verify_code/verify_code_page.dart';
import '../features/wallet/deposit_page.dart';
import '../features/wallet/wallet_page.dart';
import '../features/wallet/withdraw_page.dart';
import '../theme/breakpoints.dart';
import '../widgets/ue_bottom_nav.dart';

final _rootKey = GlobalKey<NavigatorState>();
final _shellKey = GlobalKey<NavigatorState>();

const List<String> _shellPaths = [
  '/home',
  '/my-tasks',
  '/chats',
  '/wallet',
  '/profile',
];

int _locationToIndex(String location) {
  for (int i = _shellPaths.length - 1; i >= 0; i--) {
    if (location.startsWith(_shellPaths[i])) return i;
  }
  return 0;
}

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootKey,
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashPage(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/register/phone',
      builder: (context, state) => const RegisterStep1PhonePage(),
    ),
    GoRoute(
      path: '/register/account',
      builder: (context, state) => const RegisterStep2AccountPage(),
    ),
    GoRoute(
      path: '/register/email',
      builder: (context, state) => const RegisterStep3EmailPage(),
    ),
    GoRoute(
      path: '/register/profile',
      builder: (context, state) => const RegisterStep4ProfilePage(),
    ),
    GoRoute(
      path: '/verify-email',
      builder: (context, state) => const EmailVerifyPage(),
    ),
    ShellRoute(
      navigatorKey: _shellKey,
      builder: (context, state, child) => _ShellScaffold(
        location: state.matchedLocation,
        child: child,
      ),
      routes: [
        GoRoute(
          path: '/home',
          builder: (context, state) => const HomePage(),
        ),
        GoRoute(
          path: '/my-tasks',
          builder: (context, state) => const MyTasksPage(),
        ),
        GoRoute(
          path: '/chats',
          builder: (context, state) => const ChatListPage(),
        ),
        GoRoute(
          path: '/wallet',
          builder: (context, state) => const WalletPage(),
        ),
        GoRoute(
          path: '/profile',
          builder: (context, state) => const ProfilePage(),
        ),
      ],
    ),
    GoRoute(
      path: '/tasks/new',
      parentNavigatorKey: _rootKey,
      builder: (context, state) => const TaskCreatePage(),
    ),
    GoRoute(
      path: '/tasks/:id',
      parentNavigatorKey: _rootKey,
      builder: (context, state) => TaskDetailPage(
        taskId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/tasks/:id/progress',
      parentNavigatorKey: _rootKey,
      builder: (context, state) => TaskInProgressPage(
        taskId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/tasks/:id/verify',
      parentNavigatorKey: _rootKey,
      builder: (context, state) => VerifyCodePage(
        taskId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/tasks/:id/rate',
      parentNavigatorKey: _rootKey,
      builder: (context, state) => RatingPage(
        taskId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/chats/:taskId',
      parentNavigatorKey: _rootKey,
      builder: (context, state) => ChatRoomPage(
        taskId: state.pathParameters['taskId']!,
      ),
    ),
    GoRoute(
      path: '/notifications',
      parentNavigatorKey: _rootKey,
      builder: (context, state) => const NotificationsPage(),
    ),
    GoRoute(
      path: '/profile/edit',
      parentNavigatorKey: _rootKey,
      builder: (context, state) => const EditProfilePage(),
    ),
    GoRoute(
      path: '/settings',
      parentNavigatorKey: _rootKey,
      builder: (context, state) => const SettingsPage(),
    ),
    GoRoute(
      path: '/settings/password',
      parentNavigatorKey: _rootKey,
      builder: (context, state) => const ChangePasswordPage(),
    ),
    GoRoute(
      path: '/wallet/deposit',
      parentNavigatorKey: _rootKey,
      builder: (context, state) => const DepositPage(),
    ),
    GoRoute(
      path: '/wallet/withdraw',
      parentNavigatorKey: _rootKey,
      builder: (context, state) => const WithdrawPage(),
    ),
    GoRoute(
      path: '/support',
      parentNavigatorKey: _rootKey,
      builder: (context, state) => const SupportPage(),
    ),
    GoRoute(
      path: '/dev',
      parentNavigatorKey: _rootKey,
      builder: (context, state) => const DevPanelPage(),
    ),
    GoRoute(
      path: '/pending-review',
      parentNavigatorKey: _rootKey,
      builder: (context, state) => const PendingReviewPage(),
    ),
    GoRoute(
      path: '/stats',
      parentNavigatorKey: _rootKey,
      builder: (context, state) => const StatsPage(),
    ),
    GoRoute(
      path: '/onboarding',
      parentNavigatorKey: _rootKey,
      builder: (context, state) => const OnboardingPage(),
    ),
  ],
);

class _ShellScaffold extends StatelessWidget {
  final String location;
  final Widget child;

  const _ShellScaffold({required this.location, required this.child});

  @override
  Widget build(BuildContext context) {
    final index = _locationToIndex(location);
    final isMobile = Bp.isMobile(context);

    if (isMobile) {
      return Scaffold(
        body: child,
        bottomNavigationBar: UeBottomNav(
          currentIndex: index,
          onTap: (i) => context.go(_shellPaths[i]),
        ),
      );
    }

    // Tablet / desktop use a NavigationRail on the left.
    return Scaffold(
      body: Row(
        children: [
          _SideNav(
            currentIndex: index,
            onTap: (i) => context.go(_shellPaths[i]),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _SideNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _SideNav({required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return NavigationRail(
      selectedIndex: currentIndex,
      onDestinationSelected: onTap,
      labelType: NavigationRailLabelType.all,
      backgroundColor: cs.surface,
      selectedIconTheme: IconThemeData(color: cs.primary),
      selectedLabelTextStyle:
          TextStyle(color: cs.primary, fontWeight: FontWeight.w700),
      destinations: const [
        NavigationRailDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: Text('首頁'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.assignment_outlined),
          selectedIcon: Icon(Icons.assignment),
          label: Text('任務'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.chat_bubble_outline),
          selectedIcon: Icon(Icons.chat_bubble),
          label: Text('聊天'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.savings_outlined),
          selectedIcon: Icon(Icons.savings),
          label: Text('錢包'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: Text('我的'),
        ),
      ],
    );
  }
}
