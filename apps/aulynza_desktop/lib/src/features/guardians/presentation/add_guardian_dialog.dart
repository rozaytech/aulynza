import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aulynza_desktop/l10n/app_localizations.dart';
import 'package:aulynza_local_db/aulynza_local_db.dart';
import '../../../providers/database_provider.dart';
import '../data/guardian_repository.dart';

class AddGuardianDialog extends ConsumerStatefulWidget {
  final String schoolId;
  final Guardian? guardianToEdit;

  const AddGuardianDialog({super.key, required this.schoolId, this.guardianToEdit});

  @override
  ConsumerState<AddGuardianDialog> createState() => _AddGuardianDialogState();
}

class _AddGuardianDialogState extends ConsumerState<AddGuardianDialog> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _professionController = TextEditingController();
  final _addressController = TextEditingController();
  bool _isLoading = false;

  bool get isEditing => widget.guardianToEdit != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      final g = widget.guardianToEdit!;
      _nameController.text = g.name;
      _phoneController.text = g.phone ?? '';
      _emailController.text = g.email ?? '';
      _professionController.text = g.profession ?? '';
      _addressController.text = g.address ?? '';
    }
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      final db = ref.read(databaseProvider);
      final repo = GuardianRepository(db);
      
      if (isEditing) {
        await repo.updateGuardian(
          id: widget.guardianToEdit!.id,
          name: name,
          phone: _phoneController.text.trim(),
          email: _emailController.text.trim(),
          profession: _professionController.text.trim(),
          address: _addressController.text.trim(),
        );
      } else {
        await repo.addGuardian(
          schoolId: widget.schoolId,
          name: name,
          phone: _phoneController.text.trim(),
          email: _emailController.text.trim(),
          profession: _professionController.text.trim(),
          address: _addressController.text.trim(),
        );
      }
      
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao guardar: $e')),
        );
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
    _professionController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Text(isEditing ? l10n.editGuardian : l10n.addGuardian),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: InputDecoration(labelText: l10n.guardianName, border: const OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: TextField(controller: _phoneController, decoration: InputDecoration(labelText: l10n.guardianPhone, border: const OutlineInputBorder()))),
                  const SizedBox(width: 16),
                  Expanded(child: TextField(controller: _emailController, decoration: InputDecoration(labelText: l10n.guardianEmail, border: const OutlineInputBorder()))),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: TextField(controller: _professionController, decoration: InputDecoration(labelText: l10n.guardianProfession, border: const OutlineInputBorder()))),
                  const SizedBox(width: 16),
                  Expanded(child: TextField(controller: _addressController, decoration: InputDecoration(labelText: l10n.guardianAddress, border: const OutlineInputBorder()))),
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