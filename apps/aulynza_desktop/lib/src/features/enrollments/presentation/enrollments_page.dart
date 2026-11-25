import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aulynza_ui/aulynza_ui.dart';
import 'package:aulynza_desktop/l10n/app_localizations.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/school_provider.dart';
import '../../setup/data/school_repository.dart';
import '../data/enrollment_repository.dart';
import '../services/enrollment_pdf_service.dart';
import 'add_enrollment_dialog.dart';

class EnrollmentsPage extends ConsumerWidget {
  const EnrollmentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final db = ref.watch(databaseProvider);
    final repo = EnrollmentRepository(db);
    final schoolRepo = SchoolRepository(db);
    final schoolAsync = ref.watch(schoolProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l10n.menuEnrollments, style: Theme.of(context).textTheme.headlineMedium),
              ElevatedButton.icon(
                onPressed: () async {
                  final school = await schoolRepo.getSchool();
                  if (school != null && context.mounted) {
                    showDialog(context: context, builder: (_) => AddEnrollmentDialog(schoolId: school.id));
                  }
                },
                icon: const Icon(Icons.add),
                label: Text(l10n.newEnrollment),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: StreamBuilder(
              stream: repo.watchAllEnrollmentsWithStudent(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final records = snapshot.data ?? [];

                if (records.isEmpty) {
                  return Center(child: Text(l10n.noEnrollmentsFound, style: const TextStyle(color: AppColors.secondary, fontSize: 16)));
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
                          DataColumn(label: Text(l10n.colMatricula)),
                          DataColumn(label: Text(l10n.colStudent)),
                          DataColumn(label: Text(l10n.colClass)),
                          DataColumn(label: Text(l10n.colYear)),
                          DataColumn(label: Text(l10n.colActions)),
                        ],
                        rows: records.map((record) {
                          final e = record.enrollment;
                          final s = record.student;
                          
                          return DataRow(cells: [
                            DataCell(Text(e.enrollmentNumber, style: const TextStyle(fontWeight: FontWeight.w600))),
                            DataCell(Text(s.name)),
                            DataCell(Text('${e.className} ${e.classGroup ?? ''}'.trim())),
                            DataCell(Text(e.academicYear)),
                            DataCell(
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.print_outlined, size: 20, color: AppColors.primary),
                                    tooltip: l10n.printDocument,
                                    onPressed: () async {
                                      final school = schoolAsync.valueOrNull;
                                      if (school == null) return;
                                      final service = EnrollmentPdfService();
                                      await service.generateAndPrint(school: school, student: s, enrollment: e);
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.error),
                                    tooltip: l10n.delete,
                                    onPressed: () async {
                                      await repo.deleteEnrollment(e.id);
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