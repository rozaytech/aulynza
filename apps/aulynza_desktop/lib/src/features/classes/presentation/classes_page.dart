import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aulynza_ui/aulynza_ui.dart';
import 'package:aulynza_desktop/l10n/app_localizations.dart';
import 'package:aulynza_local_db/aulynza_local_db.dart';
import '../../../providers/database_provider.dart';
import '../../setup/data/school_repository.dart';
import '../data/class_repository.dart';
import 'add_class_dialog.dart';
import 'manage_curriculum_dialog.dart'; // NOVO

class ClassesPage extends ConsumerWidget {
  const ClassesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final db = ref.watch(databaseProvider);
    final repo = ClassRepository(db);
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
              Text(l10n.classesTitle, style: Theme.of(context).textTheme.headlineMedium),
              ElevatedButton.icon(
                onPressed: () async {
                  final school = await schoolRepo.getSchool();
                  if (school != null && context.mounted) {
                    showDialog(context: context, builder: (_) => AddClassDialog(schoolId: school.id));
                  }
                },
                icon: const Icon(Icons.add),
                label: Text(l10n.addClass),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: StreamBuilder<List<({SchoolClassData schoolClass, Teacher? teacher})>>(
              stream: repo.watchAllClasses(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final records = snapshot.data ?? [];
                if (records.isEmpty) {
                  return Center(child: Text(l10n.noClassesFound, style: const TextStyle(color: AppColors.secondary, fontSize: 16)));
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
                          DataColumn(label: Text(l10n.className)),
                          DataColumn(label: Text(l10n.classGroup)),
                          DataColumn(label: Text(l10n.assignTeacher)),
                          DataColumn(label: Text(l10n.colActions)),
                        ],
                        rows: records.map((r) {
                          final c = r.schoolClass;
                          final t = r.teacher;
                          return DataRow(cells: [
                            DataCell(Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600))),
                            DataCell(Text(c.group ?? '-')),
                            DataCell(Text(t?.name ?? '-')),
                            DataCell(Row(children: [
                              // BOTÃO DA GRADE CURRICULAR
                              IconButton(
                                icon: const Icon(Icons.menu_book, size: 20, color: AppColors.accent),
                                tooltip: l10n.curriculumTitle,
                                onPressed: () async {
                                  final school = await schoolRepo.getSchool();
                                  if (school != null && context.mounted) {
                                    showDialog(context: context, builder: (_) => ManageCurriculumDialog(schoolId: school.id, schoolClass: c));
                                  }
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.primary),
                                onPressed: () async {
                                  final school = await schoolRepo.getSchool();
                                  if (school != null && context.mounted) {
                                    showDialog(context: context, builder: (_) => AddClassDialog(schoolId: school.id, classToEdit: c));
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
                                      content: Text(l10n.confirmDeleteMessage('${c.name} ${c.group ?? ""}')),
                                      actions: [
                                        TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(l10n.no)),
                                        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: AppColors.error), onPressed: () async {
                                          await repo.deleteClass(c.id);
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