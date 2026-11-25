import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aulynza_desktop/l10n/app_localizations.dart';
import 'package:aulynza_local_db/aulynza_local_db.dart';
import '../../../providers/database_provider.dart';
import '../../students/data/student_repository.dart';
import '../data/enrollment_repository.dart';

class AddEnrollmentDialog extends ConsumerStatefulWidget {
  final String schoolId;

  const AddEnrollmentDialog({super.key, required this.schoolId});

  @override
  ConsumerState<AddEnrollmentDialog> createState() => _AddEnrollmentDialogState();
}

class _AddEnrollmentDialogState extends ConsumerState<AddEnrollmentDialog> {
  final _yearController = TextEditingController();
  final _classController = TextEditingController();
  final _groupController = TextEditingController();
  String? _selectedStudentId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _yearController.text = DateTime.now().year.toString();
  }

  Future<void> _save() async {
    if (_selectedStudentId == null || _classController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecione um aluno e indique a classe.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final db = ref.read(databaseProvider);
      final repo = EnrollmentRepository(db);
      
      await repo.createEnrollment(
        schoolId: widget.schoolId,
        studentId: _selectedStudentId!,
        academicYear: _yearController.text.trim(),
        className: _classController.text.trim(),
        classGroup: _groupController.text.trim(),
      );
      
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _yearController.dispose();
    _classController.dispose();
    _groupController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final db = ref.watch(databaseProvider);
    final studentRepo = StudentRepository(db);

    return AlertDialog(
      title: Text(l10n.newEnrollment),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              StreamBuilder<List<Student>>(
                stream: studentRepo.watchAllStudents(),
                builder: (context, snapshot) {
                  final students = snapshot.data ?? [];
                  return DropdownButtonFormField<String>(
                    initialValue: _selectedStudentId,
                    decoration: InputDecoration(labelText: l10n.selectStudent, border: const OutlineInputBorder()),
                    items: students.map((s) => DropdownMenuItem(value: s.id, child: Text(s.name))).toList(),
                    onChanged: (v) => setState(() => _selectedStudentId = v),
                  );
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: TextField(controller: _yearController, decoration: InputDecoration(labelText: l10n.academicYear, border: const OutlineInputBorder()))),
                  const SizedBox(width: 16),
                  Expanded(child: TextField(controller: _classController, decoration: InputDecoration(labelText: l10n.className, border: const OutlineInputBorder()))),
                  const SizedBox(width: 16),
                  Expanded(child: TextField(controller: _groupController, decoration: InputDecoration(labelText: l10n.classGroup, border: const OutlineInputBorder()))),
                ],
              ),
            ],
          ),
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