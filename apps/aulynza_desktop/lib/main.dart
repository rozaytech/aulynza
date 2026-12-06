import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:aulynza_ui/aulynza_ui.dart';
import 'package:aulynza_desktop/l10n/app_localizations.dart';
import 'src/providers/settings_provider.dart';
import 'src/features/setup/presentation/setup_page.dart';
import 'src/features/setup/setup_provider.dart';
import 'src/features/dashboard/presentation/dashboard_page.dart';
import 'src/features/students/presentation/students_page.dart';
import 'src/features/enrollments/presentation/enrollments_page.dart';
import 'src/features/guardians/presentation/guardians_page.dart';
import 'src/features/teachers/presentation/teachers_page.dart';
import 'src/features/classes/presentation/classes_page.dart';
import 'src/features/subjects/presentation/subjects_page.dart';
import 'src/features/grades/presentation/grades_page.dart';
import 'src/features/attendance/presentation/attendance_page.dart';
import 'src/features/finance/presentation/finance_page.dart';
import 'src/features/finance/presentation/charges_page.dart';
import 'src/features/announcements/presentation/announcements_page.dart'; // Se existir
import 'src/features/settings/presentation/settings_page.dart';
import 'src/shared/layouts/main_layout.dart';

void main() {
  runApp(const ProviderScope(child: AulynzaDesktopApp()));
}

class AulynzaDesktopApp extends ConsumerWidget {
  const AulynzaDesktopApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final hasSchoolAsync = ref.watch(hasSchoolProvider);

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(
            path: '/',
            redirect: (context, state) {
              final hasSchool = hasSchoolAsync.valueOrNull ?? false;
              return !hasSchool ? '/setup' : '/dashboard';
            },
          ),
          GoRoute(path: '/setup', builder: (context, state) => const SetupPage()),
          ShellRoute(
            builder: (context, state, child) => MainLayout(location: state.uri.path, child: child),
            routes: [
              GoRoute(path: '/dashboard', builder: (context, state) => const DashboardPage()),
              GoRoute(path: '/students', builder: (context, state) => const StudentsPage()),
              GoRoute(path: '/guardians', builder: (context, state) => const GuardiansPage()),
              GoRoute(path: '/teachers', builder: (context, state) => const TeachersPage()),
              GoRoute(path: '/classes', builder: (context, state) => const ClassesPage()),
              GoRoute(path: '/subjects', builder: (context, state) => const SubjectsPage()),
              GoRoute(path: '/grades', builder: (context, state) => const GradesPage()),
              GoRoute(path: '/attendance', builder: (context, state) => const AttendancePage()),
              GoRoute(path: '/enrollments', builder: (context, state) => const EnrollmentsPage()),
              GoRoute(path: '/finance', builder: (context, state) => const FinancePage()),
              GoRoute(path: '/charges', builder: (context, state) => const ChargesPage()),
              GoRoute(path: '/announcements', builder: (context, state) => const AnnouncementsPage()), // Se existir
              GoRoute(path: '/settings', builder: (context, state) => const SettingsPage()),
            ],
          ),
        ],
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}