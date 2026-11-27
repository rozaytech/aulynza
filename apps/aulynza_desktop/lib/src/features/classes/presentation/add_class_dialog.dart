import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aulynza_local_db/aulynza_local_db.dart';
import 'package:aulynza_desktop/l10n/app_localizations.dart';
import '../../../providers/database_provider.dart';
import '../../teachers/data/teacher_repository.dart';
import '../data/class_repository.dart';

class AddClassDialog extends ConsumerStatefulWidget {
  final String schoolId;
  final SchoolClassData? classToEdit; // ALTERADO AQUI

  const AddClassDialog({super.key, required this.schoolId, this.classToEdit});

  @override
  ConsumerState<AddClassDialog> createState() => _AddClassDialogState();
}

class _AddClassDialogState extends ConsumerState<AddClassDialog> {
  final _nameController = TextEditingController();
  final _groupController = TextEditingController();
  String? _selectedTeacherId;
  bool _isLoading = false;

  bool get isEditing => widget.classToEdit != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      final c = widget.classToEdit!;
      _nameController.text = c.name;
      _groupController.text = c.group ?? '';
      _selectedTeacherId = c.teacherId;
    }
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      final db = ref.read(databaseProvider);
      final repo = ClassRepository(db);
      
      if (isEditing) {
        await repo.updateClass(
          id: widget.classToEdit!.id,
          name: name,
          group: _groupController.text.trim(),
          teacherId: _selectedTeacherId,
        );
      } else {
        await repo.addClass(
          schoolId: widget.schoolId,
          name: name,
          group: _groupController.text.trim(),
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
    _groupController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final db = ref.watch(databaseProvider);
    final teacherRepo = TeacherRepository(db);

    return AlertDialog(
      title: Text(isEditing ? l10n.editClass : l10n.addClass),
      content: SizedBox(
        width: 500,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: _nameController, decoration: InputDecoration(labelText: l10n.className, border: const OutlineInputBorder())),
            const SizedBox(height: 16),
            TextField(controller: _groupController, decoration: InputDecoration(labelText: l10n.classGroup, border: const OutlineInputBorder())),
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