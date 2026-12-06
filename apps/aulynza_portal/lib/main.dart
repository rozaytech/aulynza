import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:aulynza_ui/aulynza_ui.dart';
import 'src/providers/auth_provider.dart';
import 'src/features/login/presentation/login_page.dart';
import 'src/features/dashboard/presentation/portal_dashboard_page.dart';
import 'src/features/grades/presentation/portal_grades_page.dart';
import 'src/features/attendance/presentation/portal_attendance_page.dart';
import 'src/features/finance/presentation/portal_finance_page.dart';
import 'src/features/announcements/presentation/portal_announcements_page.dart';
import 'src/features/announcements/presentation/portal_announcement_detail_page.dart';
import 'src/features/auth/presentation/change_password_page.dart'; // NOVO IMPORT

void main() {
  runApp(const ProviderScope(child: AulynzaPortalApp()));
}

final _router = GoRouter(
  initialLocation: '/',
  redirect: (context, state) {
    final container = ProviderScope.containerOf(context);
    final user = container.read(authStateProvider);
    
    if (user == null && state.uri.path != '/') {
      return '/';
    }
    if (user != null && state.uri.path == '/') {
      return '/dashboard';
    }
    return null;
  },
  routes: [
    GoRoute(path: '/', builder: (context, state) => const LoginPage()),
    GoRoute(path: '/change-password', builder: (context, state) => const ChangePasswordPage()), // NOVA ROTA
    GoRoute(path: '/dashboard', builder: (context, state) => const PortalDashboardPage()),
    GoRoute(path: '/grades', builder: (context, state) => const PortalGradesPage()),
    GoRoute(path: '/attendance', builder: (context, state) => const PortalAttendancePage()),
    GoRoute(path: '/finance', builder: (context, state) => const PortalFinancePage()),
    GoRoute(path: '/announcements', builder: (context, state) => const PortalAnnouncementsPage()),
    GoRoute(path: '/announcements/:id', builder: (context, state) => const PortalAnnouncementDetailPage()),
  ],
);

class AulynzaPortalApp extends ConsumerWidget {
  const AulynzaPortalApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final baseTheme = AppTheme.light;
    final webTheme = baseTheme.copyWith(
      textTheme: baseTheme.textTheme.apply(fontFamily: 'Roboto'),
      primaryTextTheme: baseTheme.primaryTextTheme.apply(fontFamily: 'Roboto'),
    );

    return MaterialApp.router(
      title: 'Aulynza Portal',
      theme: webTheme,
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}