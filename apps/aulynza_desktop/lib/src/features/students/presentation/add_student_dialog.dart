import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aulynza_local_db/aulynza_local_db.dart';
import 'package:aulynza_desktop/l10n/app_localizations.dart';
import '../../../providers/database_provider.dart';
import '../data/student_repository.dart';
import '../../guardians/data/guardian_repository.dart';
import '../../classes/data/class_repository.dart';

class AddStudentDialog extends ConsumerStatefulWidget {
  final String schoolId;
  final Student? studentToEdit;

  const AddStudentDialog({super.key, required this.schoolId, this.studentToEdit});

  @override
  ConsumerState<AddStudentDialog> createState() => _AddStudentDialogState();
}

class _AddStudentDialogState extends ConsumerState<AddStudentDialog> {
  final _nameController = TextEditingController();
  final _yearController = TextEditingController();
  
  String? _selectedGuardianId;
  String? _selectedClassId;
  String _gender = 'M';
  DateTime? _birthDate;
  DateTime _enrollmentDate = DateTime.now();
  bool _isLoading = false;

  bool get isEditing => widget.studentToEdit != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      final s = widget.studentToEdit!;
      _nameController.text = s.name;
      _yearController.text = s.academicYear;
      _selectedClassId = s.classId;
      _gender = s.gender ?? 'M';
      _birthDate = s.birthDate;
      _enrollmentDate = s.enrollmentDate;
    } else {
      _yearController.text = DateTime.now().year.toString();
    }
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      final db = ref.read(databaseProvider);
      final repo = StudentRepository(db);
      
      if (isEditing) {
        await repo.updateStudent(
          schoolId: widget.schoolId,
          id: widget.studentToEdit!.id,
          name: name,
          birthDate: _birthDate,
          gender: _gender,
          academicYear: _yearController.text.trim(),
          classId: _selectedClassId,
          guardianId: _selectedGuardianId,
        );
      } else {
        await repo.addStudent(
          schoolId: widget.schoolId,
          name: name,
          birthDate: _birthDate,
          gender: _gender,
          academicYear: _yearController.text.trim(),
          classId: _selectedClassId,
          enrollmentDate: _enrollmentDate,
          guardianId: _selectedGuardianId,
        );
      }
      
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
  void dispose() {
    _nameController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final db = ref.watch(databaseProvider);
    final guardianRepo = GuardianRepository(db);
    final classRepo = ClassRepository(db);

    return AlertDialog(
      title: Text(isEditing ? l10n.editStudent : l10n.addStudent),
      content: SizedBox(
        width: 600,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: _nameController, decoration: InputDecoration(labelText: l10n.studentName, border: const OutlineInputBorder())),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      readOnly: true,
                      decoration: InputDecoration(
                        labelText: l10n.studentBirthDate,
                        border: const OutlineInputBorder(),
                        hintText: _birthDate != null ? "${_birthDate!.day}/${_birthDate!.month}/${_birthDate!.year}" : "dd/mm/aaaa",
                      ),
                      onTap: () async {
                        final picked = await showDatePicker(context: context, initialDate: _birthDate ?? DateTime(2015), firstDate: DateTime(1990), lastDate: DateTime.now());
                        if (picked != null) setState(() => _birthDate = picked);
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _gender,
                      decoration: InputDecoration(labelText: l10n.studentGender, border: const OutlineInputBorder()),
                      items: [
                        DropdownMenuItem(value: 'M', child: Text(l10n.genderMale)),
                        DropdownMenuItem(value: 'F', child: Text(l10n.genderFemale)),
                      ],
                      onChanged: (v) => setState(() => _gender = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(child: TextField(controller: _yearController, decoration: InputDecoration(labelText: l10n.academicYear, border: const OutlineInputBorder()))),
                  const SizedBox(width: 16),
                  Expanded(
                    child: StreamBuilder<List<({SchoolClassData schoolClass, Teacher? teacher})>>(
                      stream: classRepo.watchAllClasses(),
                      builder: (context, snapshot) {
                        final classes = snapshot.data ?? [];
                        return DropdownButtonFormField<String>(
                          initialValue: _selectedClassId,
                          decoration: InputDecoration(labelText: l10n.className, border: const OutlineInputBorder()),
                          items: [
                            const DropdownMenuItem(value: null, child: Text('- Nenhuma -')),
                            ...classes.map((c) => DropdownMenuItem(value: c.schoolClass.id, child: Text("${c.schoolClass.name} ${c.schoolClass.group ?? ''}".trim()))),
                          ],
                          onChanged: (v) => setState(() => _selectedClassId = v),
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              StreamBuilder<List<Guardian>>(
                stream: guardianRepo.watchAllGuardians(),
                builder: (context, snapshot) {
                  final guardians = snapshot.data ?? [];
                  return DropdownMenu<String>(
                    initialSelection: _selectedGuardianId,
                    enableFilter: true,
                    requestFocusOnTap: true,
                    label: Text(l10n.selectGuardian),
                    hintText: l10n.searchGuardianHint,
                    expandedInsets: EdgeInsets.zero,
                    inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
                    dropdownMenuEntries: guardians.map((g) => DropdownMenuEntry(value: g.id, label: g.name)).toList(),
                    onSelected: (v) => setState(() => _selectedGuardianId = v),
                  );
                },
              ),
            ],
          ),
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