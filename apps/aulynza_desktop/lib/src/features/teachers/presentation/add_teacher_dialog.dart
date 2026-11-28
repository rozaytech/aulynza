import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aulynza_local_db/aulynza_local_db.dart';
import 'package:aulynza_desktop/l10n/app_localizations.dart';
import '../../../providers/database_provider.dart';
import '../data/teacher_repository.dart';
import '../../subjects/data/subject_repository.dart';

class AddTeacherDialog extends ConsumerStatefulWidget {
  final String schoolId;
  final Teacher? teacherToEdit;

  const AddTeacherDialog({super.key, required this.schoolId, this.teacherToEdit});

  @override
  ConsumerState<AddTeacherDialog> createState() => _AddTeacherDialogState();
}

class _AddTeacherDialogState extends ConsumerState<AddTeacherDialog> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  String? _selectedSubjectName;
  bool _isLoading = false;

  bool get isEditing => widget.teacherToEdit != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      final t = widget.teacherToEdit!;
      _nameController.text = t.name;
      _phoneController.text = t.phone ?? '';
      _emailController.text = t.email ?? '';
      _selectedSubjectName = t.subject;
    }
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      final db = ref.read(databaseProvider);
      final repo = TeacherRepository(db);
      
      if (isEditing) {
        await repo.updateTeacher(
          id: widget.teacherToEdit!.id,
          name: name,
          phone: _phoneController.text.trim(),
          email: _emailController.text.trim(),
          subject: _selectedSubjectName,
        );
      } else {
        await repo.addTeacher(
          schoolId: widget.schoolId,
          name: name,
          phone: _phoneController.text.trim(),
          email: _emailController.text.trim(),
          subject: _selectedSubjectName,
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
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final db = ref.watch(databaseProvider);
    final subjectRepo = SubjectRepository(db);

    return AlertDialog(
      title: Text(isEditing ? l10n.editTeacher : l10n.addTeacher),
      content: SizedBox(
        width: 500,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: _nameController, decoration: InputDecoration(labelText: l10n.teacherName, border: const OutlineInputBorder())),
            const SizedBox(height: 16),
            StreamBuilder<List<({Subject subject, Teacher? teacher})>>(
              stream: subjectRepo.watchAllSubjects(),
              builder: (context, snapshot) {
                final subjects = snapshot.data ?? [];
                
                // Valida se o nome selecionado ainda existe na lista para evitar o crash
                final isValidValue = subjects.any((s) => s.subject.name == _selectedSubjectName);
                final safeValue = isValidValue ? _selectedSubjectName : null;

                return DropdownButtonFormField<String>(
                  initialValue: safeValue,
                  decoration: InputDecoration(labelText: l10n.teacherSubject, border: const OutlineInputBorder()),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('- Nenhuma -')),
                    ...subjects.map((s) => DropdownMenuItem(value: s.subject.name, child: Text(s.subject.name))),
                  ],
                  onChanged: (v) => setState(() => _selectedSubjectName = v),
                );
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: TextField(controller: _phoneController, decoration: InputDecoration(labelText: l10n.teacherPhone, border: const OutlineInputBorder()))),
                const SizedBox(width: 16),
                Expanded(child: TextField(controller: _emailController, decoration: InputDecoration(labelText: l10n.teacherEmail, border: const OutlineInputBorder()))),
              ],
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