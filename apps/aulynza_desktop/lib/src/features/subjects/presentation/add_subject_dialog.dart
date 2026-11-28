import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aulynza_local_db/aulynza_local_db.dart';
import 'package:aulynza_desktop/l10n/app_localizations.dart';
import '../../../providers/database_provider.dart';
import '../../teachers/data/teacher_repository.dart';
import '../data/subject_repository.dart';

class AddSubjectDialog extends ConsumerStatefulWidget {
  final String schoolId;
  final Subject? subjectToEdit;

  const AddSubjectDialog({super.key, required this.schoolId, this.subjectToEdit});

  @override
  ConsumerState<AddSubjectDialog> createState() => _AddSubjectDialogState();
}

class _AddSubjectDialogState extends ConsumerState<AddSubjectDialog> {
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  String? _selectedTeacherId;
  bool _isLoading = false;

  bool get isEditing => widget.subjectToEdit != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      final s = widget.subjectToEdit!;
      _nameController.text = s.name;
      _codeController.text = s.code ?? '';
      _selectedTeacherId = s.teacherId;
    }
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      final db = ref.read(databaseProvider);
      final repo = SubjectRepository(db);
      
      if (isEditing) {
        await repo.updateSubject(
          id: widget.subjectToEdit!.id,
          name: name,
          code: _codeController.text.trim(),
          teacherId: _selectedTeacherId,
        );
      } else {
        await repo.addSubject(
          schoolId: widget.schoolId,
          name: name,
          code: _codeController.text.trim(),
          teacherId: _selectedTeacherId,
        );
      }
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
    _nameController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final db = ref.watch(databaseProvider);
    final teacherRepo = TeacherRepository(db);

    return AlertDialog(
      title: Text(isEditing ? l10n.editSubject : l10n.addSubject),
      content: SizedBox(
        width: 500,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: _nameController, decoration: InputDecoration(labelText: l10n.subjectName, border: const OutlineInputBorder())),
            const SizedBox(height: 16),
            TextField(controller: _codeController, decoration: InputDecoration(labelText: l10n.subjectCode, border: const OutlineInputBorder())),
            const SizedBox(height: 16),
            StreamBuilder<List<Teacher>>(
              stream: teacherRepo.watchAllTeachers(),
              builder: (context, snapshot) {
                final teachers = snapshot.data ?? [];
                return DropdownButtonFormField<String>(
                  initialValue: _selectedTeacherId,
                  decoration: InputDecoration(labelText: l10n.assignTeacher, border: const OutlineInputBorder()),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('- Nenhum -')),
                    ...teachers.map((t) => DropdownMenuItem(value: t.id, child: Text(t.name))),
                  ],
                  onChanged: (v) => setState(() => _selectedTeacherId = v),
                );
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.cancel)),
        ElevatedButton(
          onPressed: _isLoading ? null : _save,
          child: _isLoading ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)) : Text(isEditing ? l10n.saveChanges : l10n.save),
        ),
      ],
    );
  }
}