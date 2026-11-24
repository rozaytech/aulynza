import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aulynza_ui/aulynza_ui.dart';
import 'package:aulynza_desktop/l10n/app_localizations.dart';
import 'package:aulynza_local_db/aulynza_local_db.dart';
import '../../../providers/database_provider.dart';
import '../../setup/data/school_repository.dart';
import '../data/student_repository.dart';
import 'add_student_dialog.dart';

class StudentsPage extends ConsumerStatefulWidget {
  const StudentsPage({super.key});

  @override
  ConsumerState<StudentsPage> createState() => _StudentsPageState();
}

class _StudentsPageState extends ConsumerState<StudentsPage> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  
  String _searchQuery = '';
  String? _selectedYear;
  String? _selectedClass;

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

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
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.exportComingSoon)),
                      );
                    },
                    icon: const Icon(Icons.download_outlined),
                    label: Text(l10n.exportBtn),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: isDark ? Colors.white : AppColors.text,
                      side: BorderSide(color: isDark ? Colors.white30 : Colors.black26),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    ),
                  ),
                  const SizedBox(width: 16),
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
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: StreamBuilder<List<Student>>(
              stream: studentRepo.watchAllStudents(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final allStudents = snapshot.data ?? [];
                
                final uniqueYears = allStudents.map((s) => s.academicYear).toSet().toList()..sort();
                final uniqueClasses = allStudents.map((s) => s.className).whereType<String>().toSet().toList()..sort();

                final filteredStudents = allStudents.where((s) {
                  final matchesSearch = s.name.toLowerCase().contains(_searchQuery) || (s.guardianName?.toLowerCase().contains(_searchQuery) ?? false);
                  final matchesYear = _selectedYear == null || s.academicYear == _selectedYear;
                  final matchesClass = _selectedClass == null || s.className == _selectedClass;
                  return matchesSearch && matchesYear && matchesClass;
                }).toList();

                return Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E293B) : AppColors.surface,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextField(
                              controller: _searchController,
                              focusNode: _searchFocusNode,
                              decoration: InputDecoration(
                                hintText: l10n.searchHint,
                                prefixIcon: const Icon(Icons.search, color: AppColors.secondary),
                                isDense: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(color: isDark ? Colors.white12 : Colors.black12),
                                ),
                              ),
                              onChanged: (val) {
                                setState(() {
                                  _searchQuery = val.toLowerCase();
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _selectedYear,
                              decoration: InputDecoration(
                                hintText: l10n.filterYear,
                                isDense: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(color: isDark ? Colors.white12 : Colors.black12),
                                ),
                              ),
                              items: [
                                DropdownMenuItem(value: null, child: Text(l10n.all)),
                                ...uniqueYears.map((y) => DropdownMenuItem(value: y, child: Text(y))),
                              ],
                              onChanged: (val) {
                                setState(() {
                                  _selectedYear = val;
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _selectedClass,
                              decoration: InputDecoration(
                                hintText: l10n.filterClass,
                                isDense: true,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(color: isDark ? Colors.white12 : Colors.black12),
                                ),
                              ),
                              items: [
                                DropdownMenuItem(value: null, child: Text(l10n.all)),
                                ...uniqueClasses.map((c) => DropdownMenuItem(value: c, child: Text(c))),
                              ],
                              onChanged: (val) {
                                setState(() {
                                  _selectedClass = val;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF1E293B) : AppColors.surface,
                          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12)),
                          border: Border(
                            left: BorderSide(color: isDark ? Colors.white12 : Colors.black12),
                            right: BorderSide(color: isDark ? Colors.white12 : Colors.black12),
                            bottom: BorderSide(color: isDark ? Colors.white12 : Colors.black12),
                          ),
                        ),
                        child: filteredStudents.isEmpty
                            ? Center(child: Text(l10n.noStudentsFound, style: const TextStyle(color: AppColors.secondary, fontSize: 16)))
                            : SingleChildScrollView(
                                scrollDirection: Axis.vertical,
                                child: SizedBox(
                                  width: double.infinity,
                                  child: DataTable(
                                    headingTextStyle: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: isDark ? Colors.white70 : AppColors.secondary,
                                    ),
                                    dataTextStyle: TextStyle(
                                      color: isDark ? Colors.white : AppColors.text,
                                    ),
                                    columns: [
                                      DataColumn(label: Text(l10n.colName)),
                                      DataColumn(label: Text(l10n.colClass)),
                                      DataColumn(label: Text(l10n.colYear)),
                                      DataColumn(label: Text(l10n.colEnrollment)),
                                      DataColumn(label: Text(l10n.colGuardian)),
                                      DataColumn(label: Text(l10n.colActions)),
                                    ],
                                    rows: filteredStudents.map((student) {
                                      final classStr = "${student.className ?? '-'} ${student.classGroup ?? ''}".trim();
                                      final enrollDateStr = "${student.enrollmentDate.day.toString().padLeft(2, '0')}/${student.enrollmentDate.month.toString().padLeft(2, '0')}/${student.enrollmentDate.year}";
                                      
                                      return DataRow(cells: [
                                        DataCell(
                                          Row(
                                            children: [
                                              CircleAvatar(
                                                radius: 16,
                                                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                                                child: Text(
                                                  student.name.substring(0, 1).toUpperCase(),
                                                  style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold),
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Text(student.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                                            ],
                                          ),
                                        ),
                                        DataCell(Text(classStr)),
                                        DataCell(Text(student.academicYear)),
                                        DataCell(Text(enrollDateStr)),
                                        DataCell(Text(student.guardianName ?? '-')),
                                        DataCell(
                                          Row(
                                            children: [
                                              IconButton(
                                                icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.primary),
                                                tooltip: l10n.editStudent,
                                                onPressed: () async {
                                                  final school = await schoolRepo.getSchool();
                                                  if (school != null && context.mounted) {
                                                    showDialog(
                                                      context: context, 
                                                      builder: (_) => AddStudentDialog(schoolId: school.id, studentToEdit: student),
                                                    );
                                                  }
                                                },
                                              ),
                                              IconButton(
                                                icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.error),
                                                tooltip: l10n.delete,
                                                onPressed: () {
                                                  showDialog(
                                                    context: context,
                                                    builder: (ctx) => AlertDialog(
                                                      title: Text(l10n.confirmDeleteTitle),
                                                      content: Text(l10n.confirmDeleteMessage(student.name)),
                                                      actions: [
                                                        TextButton(
                                                          onPressed: () => Navigator.of(ctx).pop(),
                                                          child: Text(l10n.no),
                                                        ),
                                                        ElevatedButton(
                                                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
                                                          onPressed: () async {
                                                            await studentRepo.deleteStudent(student.id);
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
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}