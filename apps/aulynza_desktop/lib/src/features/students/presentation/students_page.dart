import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aulynza_ui/aulynza_ui.dart';
import 'package:aulynza_desktop/l10n/app_localizations.dart';
import 'package:aulynza_local_db/aulynza_local_db.dart';
import '../../../providers/database_provider.dart';
import '../../setup/data/school_repository.dart';
import '../../finance/presentation/add_payment_dialog.dart';
import '../data/student_repository.dart';
import 'add_student_dialog.dart';

class StudentsPage extends ConsumerStatefulWidget {
  const StudentsPage({super.key});

  @override
  ConsumerState<StudentsPage> createState() => _StudentsPageState();
}

class _StudentsPageState extends ConsumerState<StudentsPage> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final db = ref.watch(databaseProvider);
    final studentRepo = StudentRepository(db);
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
              Text(l10n.studentsTitle, style: Theme.of(context).textTheme.headlineMedium),
              ElevatedButton.icon(
                onPressed: () async {
                  final school = await schoolRepo.getSchool();
                  if (school != null && context.mounted) {
                    showDialog(context: context, builder: (_) => AddStudentDialog(schoolId: school.id));
                  }
                },
                icon: const Icon(Icons.add),
                label: Text(l10n.addStudent),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: StreamBuilder<List<({Student student, Guardian? guardian, Enrollment? enrollment})>>(
              stream: studentRepo.watchAllStudentsWithDetails(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final allRecords = snapshot.data ?? [];

                return Container(
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
                  ),
                  child: allRecords.isEmpty
                      ? Center(child: Text(l10n.noStudentsFound, style: const TextStyle(color: AppColors.secondary, fontSize: 16)))
                      : SingleChildScrollView(
                          scrollDirection: Axis.vertical,
                          child: SizedBox(
                            width: double.infinity,
                            child: DataTable(
                              headingTextStyle: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white70 : AppColors.secondary),
                              dataTextStyle: TextStyle(color: isDark ? Colors.white : AppColors.text),
                              columns: [
                                DataColumn(label: Text(l10n.colName)),
                                DataColumn(label: Text(l10n.colClass)),
                                DataColumn(label: Text(l10n.colGuardian)),
                                DataColumn(label: Text(l10n.colActions)),
                              ],
                              rows: allRecords.map((record) {
                                final s = record.student;
                                final g = record.guardian;
                                final e = record.enrollment;

                                return DataRow(cells: [
                                  DataCell(
                                    Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 16,
                                          backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                                          child: Text(s.name.substring(0, 1).toUpperCase(), style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold)),
                                        ),
                                        const SizedBox(width: 12),
                                        Text(s.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                                      ],
                                    ),
                                  ),
                                  DataCell(Text(e != null ? '${e.className} ${e.classGroup ?? ''}'.trim() : 'Sem matrícula')),
                                  DataCell(Text(g?.name ?? '-')),
                                  DataCell(
                                    Row(
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.payments_outlined, size: 20, color: AppColors.accent),
                                          tooltip: l10n.payFee,
                                          onPressed: () async {
                                            final school = await schoolRepo.getSchool();
                                            if (school != null && context.mounted) {
                                              showDialog(context: context, builder: (_) => AddPaymentDialog(schoolId: school.id, student: s));
                                            }
                                          },
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.primary),
                                          tooltip: l10n.editStudent,
                                          onPressed: () async {
                                            final school = await schoolRepo.getSchool();
                                            if (school != null && context.mounted) {
                                              showDialog(context: context, builder: (_) => AddStudentDialog(schoolId: school.id, studentToEdit: s));
                                            }
                                          },
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.error),
                                          onPressed: () async {
                                            await studentRepo.deleteStudent(s.id);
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