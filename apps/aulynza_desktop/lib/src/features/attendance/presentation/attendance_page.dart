import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:aulynza_ui/aulynza_ui.dart';
import 'package:aulynza_desktop/l10n/app_localizations.dart';
import 'package:aulynza_local_db/aulynza_local_db.dart';
import '../../../providers/database_provider.dart';
import '../../classes/data/class_repository.dart';
import '../../students/data/student_repository.dart';
import '../data/attendance_repository.dart';

class AttendancePage extends ConsumerStatefulWidget {
  const AttendancePage({super.key});

  @override
  ConsumerState<AttendancePage> createState() => _AttendancePageState();
}

class _AttendancePageState extends ConsumerState<AttendancePage> {
  SchoolClassData? _selectedClass;
  DateTime _selectedDate = DateTime.now();
  bool _isSaving = false;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final db = ref.watch(databaseProvider);
    final classRepo = ClassRepository(db);
    final studentRepo = StudentRepository(db);
    final attendanceRepo = AttendanceRepository(db);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.attendanceTitle, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 24),
          
          // SELETORES DE TURMA E DATA
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: StreamBuilder<List<({SchoolClassData schoolClass, Teacher? teacher})>>(
                    stream: classRepo.watchAllClasses(),
                    builder: (context, snapshot) {
                      final classes = snapshot.data ?? [];
                      return DropdownButtonFormField<SchoolClassData>(
                        initialValue: _selectedClass,
                        decoration: InputDecoration(labelText: l10n.selectClass, border: const OutlineInputBorder()),
                        items: classes.map((c) => DropdownMenuItem(
                          value: c.schoolClass,
                          child: Text("${c.schoolClass.name} ${c.schoolClass.group ?? ''}"),
                        )).toList(),
                        onChanged: (v) => setState(() => _selectedClass = v),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: InkWell(
                    onTap: _pickDate,
                    child: InputDecorator(
                      decoration: InputDecoration(labelText: l10n.date, border: const OutlineInputBorder(), prefixIcon: const Icon(Icons.calendar_today)),
                      child: Text(DateFormat('dd/MM/yyyy').format(_selectedDate)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // LISTA DE ALUNOS
          Expanded(
            child: _selectedClass == null
                ? Center(child: Text(l10n.selectClassToStart, style: const TextStyle(color: AppColors.secondary)))
                : StreamBuilder<List<({Student student, Guardian? guardian, SchoolClassData? schoolClass})>>(
                    stream: studentRepo.watchAllStudentsWithGuardians(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final students = (snapshot.data ?? [])
                          .where((r) => r.student.classId == _selectedClass!.id)
                          .map((r) => r.student)
                          .toList();

                      if (students.isEmpty) {
                        return const Center(child: Text('Nenhum aluno registado nesta turma.'));
                      }

                      return FutureBuilder<Map<String, AttendanceRecord>>(
                        future: attendanceRepo.getAttendanceForDate(_selectedClass!.id, _selectedDate),
                        builder: (context, attendanceSnapshot) {
                          if (attendanceSnapshot.connectionState == ConnectionState.waiting) {
                            return const Center(child: CircularProgressIndicator());
                          }
                          final existingRecords = attendanceSnapshot.data ?? {};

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
                                    DataColumn(label: Text(l10n.colStatus)),
                                    DataColumn(label: Text(l10n.colActions)),
                                  ],
                                  rows: students.map((student) {
                                    final currentRecord = existingRecords[student.id];
                                    final currentStatus = currentRecord?.status ?? 'present';

                                    return DataRow(cells: [
                                      DataCell(Text(student.name, style: const TextStyle(fontWeight: FontWeight.w600))),
                                      DataCell(
                                        Row(
                                          children: [
                                            _StatusButton(
                                              label: l10n.statusPresent,
                                              color: Colors.green,
                                              isSelected: currentStatus == 'present',
                                              onTap: () async {
                                                await attendanceRepo.saveAttendance(
                                                  schoolId: student.schoolId,
                                                  studentId: student.id,
                                                  classId: _selectedClass!.id,
                                                  date: _selectedDate,
                                                  status: 'present',
                                                );
                                                setState(() {});
                                              },
                                            ),
                                            const SizedBox(width: 8),
                                            _StatusButton(
                                              label: l10n.statusAbsent,
                                              color: Colors.red,
                                              isSelected: currentStatus == 'absent',
                                              onTap: () async {
                                                await attendanceRepo.saveAttendance(
                                                  schoolId: student.schoolId,
                                                  studentId: student.id,
                                                  classId: _selectedClass!.id,
                                                  date: _selectedDate,
                                                  status: 'absent',
                                                );
                                                setState(() {});
                                              },
                                            ),
                                            const SizedBox(width: 8),
                                            _StatusButton(
                                              label: l10n.statusJustified,
                                              color: Colors.orange,
                                              isSelected: currentStatus == 'justified',
                                              onTap: () async {
                                                await attendanceRepo.saveAttendance(
                                                  schoolId: student.schoolId,
                                                  studentId: student.id,
                                                  classId: _selectedClass!.id,
                                                  date: _selectedDate,
                                                  status: 'justified',
                                                );
                                                setState(() {});
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                      DataCell(
                                        Text(
                                          currentStatus == 'present' ? l10n.statusPresent :
                                          currentStatus == 'absent' ? l10n.statusAbsent : l10n.statusJustified,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: currentStatus == 'present' ? Colors.green :
                                                   currentStatus == 'absent' ? Colors.red : Colors.orange,
                                          ),
                                        ),
                                      ),
                                    ]);
                                  }).toList(),
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _StatusButton extends StatelessWidget {
  final String label;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _StatusButton({required this.label, required this.color, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? color : color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : color,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}