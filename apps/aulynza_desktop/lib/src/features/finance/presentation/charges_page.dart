import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:aulynza_ui/aulynza_ui.dart';
import 'package:aulynza_desktop/l10n/app_localizations.dart';
import 'package:aulynza_local_db/aulynza_local_db.dart';
import '../../../providers/database_provider.dart';
import '../../classes/data/class_repository.dart';
import '../data/charge_repository.dart';

class ChargesPage extends ConsumerStatefulWidget {
  const ChargesPage({super.key});

  @override
  ConsumerState<ChargesPage> createState() => _ChargesPageState();
}

class _ChargesPageState extends ConsumerState<ChargesPage> {
  final _descriptionController = TextEditingController(text: 'Propina Mensal');
  final _amountController = TextEditingController();
  SchoolClassData? _selectedClass;
  bool _isGenerating = false;

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _generateCharges() async {
    if (_selectedClass == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Selecione uma Turma.')));
      return;
    }
    final amount = double.tryParse(_amountController.text.replaceAll(',', '.'));
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Insira um valor válido.')));
      return;
    }

    setState(() => _isGenerating = true);

    try {
      final db = ref.read(databaseProvider);
      final repo = ChargeRepository(db);
      
      final count = await repo.generateChargesForClass(
        schoolId: _selectedClass!.schoolId,
        classId: _selectedClass!.id,
        description: _descriptionController.text.trim(),
        amountCents: (amount * 100).round(),
        dueDate: DateTime.now().add(const Duration(days: 30)),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$count cobranças geradas com sucesso!'), backgroundColor: AppColors.accent),
        );
        setState(() => _amountController.clear());
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro: $e')));
      }
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  String _formatAmount(int cents, String symbol) {
    final str = (cents / 100).toStringAsFixed(2).replaceAll('.', ',');
    return "$str $symbol";
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final db = ref.watch(databaseProvider);
    final classRepo = ClassRepository(db);
    final chargeRepo = ChargeRepository(db);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.chargesTitle, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 24),
          
          // PAINEL DE GERAÇÃO
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.generateCharges, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: StreamBuilder<List<({SchoolClassData schoolClass, Teacher? teacher})>>(
                        stream: classRepo.watchAllClasses(),
                        builder: (context, snapshot) {
                          final classes = snapshot.data ?? [];
                          return DropdownButtonFormField<SchoolClassData>(
                            initialValue: _selectedClass,
                            decoration: InputDecoration(labelText: l10n.className, border: const OutlineInputBorder()),
                            items: classes.map((c) => DropdownMenuItem(
                              value: c.schoolClass,
                              child: Text("${c.schoolClass.name} ${c.schoolClass.group ?? ''}"),
                            )).toList(),
                            onChanged: (v) => setState(() => _selectedClass = v),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _descriptionController,
                        decoration: InputDecoration(labelText: l10n.chargeDescription, border: const OutlineInputBorder()),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextField(
                        controller: _amountController,
                        decoration: InputDecoration(labelText: l10n.amount, border: const OutlineInputBorder(), prefixIcon: const Icon(Icons.monetization_on_outlined)),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      ),
                    ),
                    const SizedBox(width: 24),
                    ElevatedButton.icon(
                      onPressed: _isGenerating ? null : _generateCharges,
                      icon: const Icon(Icons.playlist_add_check),
                      label: Text(l10n.generateBtn),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                        backgroundColor: AppColors.accent,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 32),
          Text(l10n.pendingCharges, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          
          // TABELA DE DÍVIDAS
          Expanded(
            child: StreamBuilder<List<({StudentCharge charge, Student student})>>(
              stream: chargeRepo.watchPendingCharges(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final records = snapshot.data ?? [];
                if (records.isEmpty) {
                  return Center(child: Text(l10n.noPendingCharges, style: const TextStyle(color: AppColors.secondary)));
                }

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
                          DataColumn(label: Text(l10n.colStudent)),
                          DataColumn(label: Text(l10n.chargeDescription)),
                          DataColumn(label: Text(l10n.colAmount)),
                          DataColumn(label: Text(l10n.dueDate)),
                        ],
                        rows: records.map((r) {
                          final c = r.charge;
                          final s = r.student;
                          final dueStr = DateFormat('dd/MM/yyyy').format(c.dueDate);
                          return DataRow(cells: [
                            DataCell(Text(s.name, style: const TextStyle(fontWeight: FontWeight.w600))),
                            DataCell(Text(c.description)),
                            DataCell(Text(_formatAmount(c.amountCents, l10n.currencySymbol), style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.bold))),
                            DataCell(Text(dueStr)),
                          ]);
                        }).toList(),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}