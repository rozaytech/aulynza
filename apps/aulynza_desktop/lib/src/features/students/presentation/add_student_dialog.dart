import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aulynza_ui/aulynza_ui.dart'; // IMPORT ADICIONADO
import 'package:aulynza_local_db/aulynza_local_db.dart';
import 'package:aulynza_desktop/l10n/app_localizations.dart';
import '../../../providers/database_provider.dart';
import '../data/student_repository.dart';
import '../../guardians/data/guardian_repository.dart';

class AddStudentDialog extends ConsumerStatefulWidget {
  final String schoolId;
  final Student? studentToEdit;

  const AddStudentDialog({super.key, required this.schoolId, this.studentToEdit});

  @override
  ConsumerState<AddStudentDialog> createState() => _AddStudentDialogState();
}

class _AddStudentDialogState extends ConsumerState<AddStudentDialog> {
  final _nameController = TextEditingController();
  final _guardianController = TextEditingController();
  
  String? _selectedGuardianId;
  String _gender = 'M';
  DateTime? _birthDate;
  bool _isLoading = false;

  bool get isEditing => widget.studentToEdit != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      final s = widget.studentToEdit!;
      _nameController.text = s.name;
      _gender = s.gender ?? 'M';
      _birthDate = s.birthDate;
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
          guardianId: _selectedGuardianId,
        );
      } else {
        await repo.addStudent(
          schoolId: widget.schoolId,
          name: name,
          birthDate: _birthDate,
          gender: _gender,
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

  void _showGuardianSearchDialog(List<Guardian> guardians) {
    final searchController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSearchState) {
            final filteredGuardians = guardians
                .where((g) => g.name.toLowerCase().contains(searchController.text.toLowerCase()))
                .toList();

            return AlertDialog(
              title: Text(AppLocalizations.of(context)!.selectGuardian),
              content: SizedBox(
                width: 400,
                height: 400,
                child: Column(
                  children: [
                    TextField(
                      controller: searchController,
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: AppLocalizations.of(context)!.searchHint,
                        prefixIcon: const Icon(Icons.search),
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                      onChanged: (val) => setSearchState(() {}),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: ListView.builder(
                        itemCount: filteredGuardians.length + 1,
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return ListTile(
                              leading: const Icon(Icons.person_off),
                              title: const Text('- Nenhum -'),
                              onTap: () {
                                setState(() {
                                  _selectedGuardianId = null;
                                  _guardianController.text = '';
                                });
                                Navigator.pop(ctx);
                              },
                            );
                          }
                          final g = filteredGuardians[index - 1];
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                              child: Text(g.name.substring(0, 1).toUpperCase(), style: const TextStyle(fontSize: 12, color: AppColors.primary)),
                            ),
                            title: Text(g.name),
                            subtitle: Text(g.phone ?? 'Sem contacto'),
                            onTap: () {
                              setState(() {
                                _selectedGuardianId = g.id;
                                _guardianController.text = g.name;
                              });
                              Navigator.pop(ctx);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _guardianController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final db = ref.watch(databaseProvider);
    final guardianRepo = GuardianRepository(db);

    return AlertDialog(
      title: Text(isEditing ? l10n.editStudent : l10n.addStudent),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: InputDecoration(labelText: l10n.studentName, border: const OutlineInputBorder()),
              ),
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
              const SizedBox(height: 16),
              StreamBuilder<List<Guardian>>(
                stream: guardianRepo.watchAllGuardians(),
                builder: (context, snapshot) {
                  final guardians = snapshot.data ?? [];
                  
                  // Preenche o controlador se estiver a editar e o aluno já tiver encarregado
                  if (isEditing && _selectedGuardianId == null && guardians.isNotEmpty) {
                    final studentGuardian = guardians.where((g) => g.id == _selectedGuardianId).firstOrNull;
                    if (studentGuardian != null) {
                      _guardianController.text = studentGuardian.name;
                    }
                  }

                  return TextFormField(
                    controller: _guardianController,
                    readOnly: true,
                    decoration: InputDecoration(
                      labelText: l10n.selectGuardian,
                      border: const OutlineInputBorder(),
                      suffixIcon: const Icon(Icons.search),
                    ),
                    onTap: () => _showGuardianSearchDialog(guardians),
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