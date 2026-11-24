import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aulynza_ui/aulynza_ui.dart';
import 'package:aulynza_desktop/l10n/app_localizations.dart';
import 'package:aulynza_local_db/aulynza_local_db.dart';
import '../../../providers/database_provider.dart';
import '../../setup/data/school_repository.dart';
import '../data/guardian_repository.dart';
import 'add_guardian_dialog.dart';

class GuardiansPage extends ConsumerWidget {
  const GuardiansPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final db = ref.watch(databaseProvider);
    final repo = GuardianRepository(db);
    final schoolRepo = SchoolRepository(db);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l10n.guardiansTitle, style: Theme.of(context).textTheme.headlineMedium),
              ElevatedButton.icon(
                onPressed: () async {
                  final school = await schoolRepo.getSchool();
                  if (school != null && context.mounted) {
                    showDialog(context: context, builder: (_) => AddGuardianDialog(schoolId: school.id));
                  }
                },
                icon: const Icon(Icons.add),
                label: Text(l10n.addGuardian),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: StreamBuilder<List<Guardian>>(
              stream: repo.watchAllGuardians(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final guardians = snapshot.data ?? [];

                if (guardians.isEmpty) {
                  return Center(child: Text(l10n.noGuardiansFound, style: const TextStyle(color: AppColors.secondary, fontSize: 16)));
                }

                return Container(
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
                  ),
                  child: SingleChildScrollView(
                    child: SizedBox(
                      width: double.infinity,
                      child: DataTable(
                        headingTextStyle: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white70 : AppColors.secondary),
                        dataTextStyle: TextStyle(color: isDark ? Colors.white : AppColors.text),
                        columns: [
                          DataColumn(label: Text(l10n.colName)),
                          DataColumn(label: Text(l10n.guardianPhone)),
                          DataColumn(label: Text(l10n.guardianEmail)),
                          DataColumn(label: Text(l10n.colActions)),
                        ],
                        rows: guardians.map((g) {
                          return DataRow(cells: [
                            DataCell(
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 16,
                                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                                    child: Text(
                                      g.name.substring(0, 1).toUpperCase(),
                                      style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(g.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                            DataCell(Text(g.phone ?? '-')),
                            DataCell(Text(g.email ?? '-')),
                            DataCell(
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.primary),
                                    onPressed: () async {
                                      final school = await schoolRepo.getSchool();
                                      if (school != null && context.mounted) {
                                        showDialog(context: context, builder: (_) => AddGuardianDialog(schoolId: school.id, guardianToEdit: g));
                                      }
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.error),
                                    onPressed: () {
                                      showDialog(
                                        context: context,
                                        builder: (ctx) => AlertDialog(
                                          title: Text(l10n.confirmDeleteTitle),
                                          content: Text(l10n.confirmDeleteMessage(g.name)),
                                          actions: [
                                            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(l10n.no)),
                                            ElevatedButton(
                                              style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
                                              onPressed: () async {
                                                await repo.deleteGuardian(g.id);
                                                if (ctx.mounted) Navigator.of(ctx).pop();
                                              },
                                              child: Text(l10n.yes),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ]);
                        }).toList(),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}