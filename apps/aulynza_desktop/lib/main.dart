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
import 'src/features/students/presentation/students_page.dart'; // IMPORT NOVO
import 'src/features/settings/presentation/settings_page.dart';
import 'src/features/placeholder/placeholder_page.dart';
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
              if (!hasSchool) return '/setup';
              return '/dashboard';
            },
          ),
          GoRoute(
            path: '/setup',
            builder: (context, state) => const SetupPage(),
          ),
          ShellRoute(
            builder: (context, state, child) {
              return MainLayout(
                location: state.uri.path,
                child: child,
              );
            },
            routes: [
              GoRoute(
                path: '/dashboard',
                builder: (context, state) => const DashboardPage(),
              ),
              GoRoute(
                path: '/students',
                builder: (context, state) => const StudentsPage(), // ROTA ATUALIZADA
              ),
              GoRoute(
                path: '/enrollments',
                builder: (context, state) => PlaceholderPage(
                  title: AppLocalizations.of(context)!.menuEnrollments,
                ),
              ),
              GoRoute(
                path: '/finance',
                builder: (context, state) => PlaceholderPage(
                  title: AppLocalizations.of(context)!.menuFinance,
                ),
              ),
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsPage(),
              ),
            ],
          ),
        ],
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}