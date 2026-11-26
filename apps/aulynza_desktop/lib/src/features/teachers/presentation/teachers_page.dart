import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aulynza_ui/aulynza_ui.dart';
import 'package:aulynza_desktop/l10n/app_localizations.dart';
import 'package:aulynza_local_db/aulynza_local_db.dart';
import '../../../providers/database_provider.dart';
import '../../setup/data/school_repository.dart';
import '../data/teacher_repository.dart';
import 'add_teacher_dialog.dart';

class TeachersPage extends ConsumerWidget {
  const TeachersPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final db = ref.watch(databaseProvider);
    final repo = TeacherRepository(db);
    final schoolRepo = SchoolRepository(db);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 16,
            runSpacing: 16,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(l10n.teachersTitle, style: Theme.of(context).textTheme.headlineMedium),
              ElevatedButton.icon(
                onPressed: () async {
                  final school = await schoolRepo.getSchool();
                  if (school != null && context.mounted) {
                    showDialog(context: context, builder: (_) => AddTeacherDialog(schoolId: school.id));
                  }
                },
                icon: const Icon(Icons.add),
                label: Text(l10n.addTeacher),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: StreamBuilder<List<Teacher>>(
              stream: repo.watchAllTeachers(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final teachers = snapshot.data ?? [];
                if (teachers.isEmpty) {
                  return Center(child: Text(l10n.noTeachersFound, style: const TextStyle(color: AppColors.secondary, fontSize: 16)));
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
                          DataColumn(label: Text(l10n.teacherSubject)),
                          DataColumn(label: Text(l10n.teacherPhone)),
                          DataColumn(label: Text(l10n.colActions)),
                        ],
                        rows: teachers.map((t) {
                          return DataRow(cells: [
                            DataCell(Row(children: [
                              CircleAvatar(radius: 16, backgroundColor: AppColors.accent.withValues(alpha: 0.1), child: Text(t.name.substring(0, 1).toUpperCase(), style: const TextStyle(fontSize: 12, color: AppColors.accent, fontWeight: FontWeight.bold))),
                              const SizedBox(width: 12),
                              Text(t.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                            ])),
                            DataCell(Text(t.subject ?? '-')),
                            DataCell(Text(t.phone ?? '-')),
                            DataCell(Row(children: [
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.primary),
                                onPressed: () async {
                                  final school = await schoolRepo.getSchool();
                                  if (school != null && context.mounted) {
                                    showDialog(context: context, builder: (_) => AddTeacherDialog(schoolId: school.id, teacherToEdit: t));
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
                                      content: Text(l10n.confirmDeleteMessage(t.name)),
                                      actions: [
                                        TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(l10n.no)),
                                        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: AppColors.error), onPressed: () async {
                                          await repo.deleteTeacher(t.id);
                                          if (ctx.mounted) Navigator.of(ctx).pop();
                                        }, child: Text(l10n.yes)),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ])),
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