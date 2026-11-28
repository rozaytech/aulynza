import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aulynza_local_db/aulynza_local_db.dart';
import 'package:aulynza_desktop/l10n/app_localizations.dart';
import '../../../providers/database_provider.dart';
import '../../students/data/student_repository.dart';
import '../../classes/data/class_repository.dart';
import '../data/enrollment_repository.dart';

class AddEnrollmentDialog extends ConsumerStatefulWidget {
  final String schoolId;

  const AddEnrollmentDialog({super.key, required this.schoolId});

  @override
  ConsumerState<AddEnrollmentDialog> createState() => _AddEnrollmentDialogState();
}

class _AddEnrollmentDialogState extends ConsumerState<AddEnrollmentDialog> {
  String? _selectedStudentId;
  SchoolClassData? _selectedClass;
  final _yearController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _yearController.text = DateTime.now().year.toString();
  }

  @override
  void dispose() {
    _yearController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_selectedStudentId == null || _selectedClass == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione o aluno e a turma.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final db = ref.read(databaseProvider);
      final repo = EnrollmentRepository(db);
      await repo.addEnrollment(
        schoolId: widget.schoolId,
        studentId: _selectedStudentId!,
        academicYear: _yearController.text.trim(),
        className: _selectedClass!.name,
        classGroup: _selectedClass!.group,
        enrollmentDate: DateTime.now(),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao guardar: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final db = ref.watch(databaseProvider);
    final studentRepo = StudentRepository(db);
    final classRepo = ClassRepository(db);

    return AlertDialog(
      title: Text(l10n.newEnrollment),
      content: SizedBox(
        width: 500,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            StreamBuilder<List<({Student student, Guardian? guardian, SchoolClassData? schoolClass})>>(
              stream: studentRepo.watchAllStudentsWithGuardians(),
              builder: (context, snapshot) {
                final records = snapshot.data ?? [];
                return DropdownButtonFormField<String>(
                  initialValue: _selectedStudentId,
                  decoration: InputDecoration(labelText: l10n.selectStudent, border: const OutlineInputBorder()),
                  items: records.map((r) => DropdownMenuItem(value: r.student.id, child: Text(r.student.name))).toList(),
                  onChanged: (v) => setState(() => _selectedStudentId = v),
                );
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _yearController,
                    decoration: InputDecoration(labelText: l10n.academicYear, border: const OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: StreamBuilder<List<({SchoolClassData schoolClass, Teacher? teacher})>>(
                    stream: classRepo.watchAllClasses(),
                    builder: (context, snapshot) {
                      final classes = snapshot.data ?? [];
                      return DropdownButtonFormField<SchoolClassData>(
                        initialValue: _selectedClass,
                        decoration: InputDecoration(labelText: l10n.className, border: const OutlineInputBorder()),
                        items: classes.map((c) => DropdownMenuItem(
                          value: c.schoolClass,
                          child: Text("${c.schoolClass.name} ${c.schoolClass.group ?? ''}".trim()),
                        )).toList(),
                        onChanged: (v) => setState(() => _selectedClass = v),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.cancel)),
        ElevatedButton(
          onPressed: _isLoading ? null : _save,
          child: _isLoading ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)) : Text(l10n.save),
        ),
      ],
    );
  }
}