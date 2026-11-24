import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aulynza_ui/aulynza_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:aulynza_desktop/l10n/app_localizations.dart';
import '../../../providers/database_provider.dart';
import '../../setup/data/school_repository.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(databaseProvider);
    final repo = SchoolRepository(db);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.dashboardTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16.0, left: 8.0),
            child: Row(
              children: [
                const Icon(Icons.cloud_off, color: AppColors.secondary, size: 16),
                const SizedBox(width: 4),
                Text(l10n.offlineMode, style: const TextStyle(fontSize: 12, color: AppColors.secondary)),
              ],
            ),
          )
        ],
      ),
      body: FutureBuilder(
        future: repo.getSchool(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final school = snapshot.data;
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_circle_outline, size: 80, color: AppColors.accent),
                const SizedBox(height: 24),
                Text(
                  l10n.welcomeMessage(school?.name ?? "Instituição"),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.codeLabel(school?.code ?? "N/A"),
                  style: const TextStyle(color: AppColors.secondary),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}