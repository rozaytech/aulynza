import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aulynza_ui/aulynza_ui.dart';
import 'package:aulynza_desktop/l10n/app_localizations.dart';
import 'package:aulynza_local_db/aulynza_local_db.dart';
import 'package:aulynza_api_client/aulynza_api_client.dart';
import '../../../providers/database_provider.dart';
import '../../setup/data/school_repository.dart';
import '../data/guardian_repository.dart';
import 'add_guardian_dialog.dart';

class GuardiansPage extends ConsumerStatefulWidget {
  const GuardiansPage({super.key});

  @override
  ConsumerState<GuardiansPage> createState() => _GuardiansPageState();
}

class _GuardiansPageState extends ConsumerState<GuardiansPage> {
  final Set<String> _selectedIds = {};
  bool _isBulkSyncing = false;

  Future<void> _syncBulk() async {
    if (_selectedIds.isEmpty) return;
    
    setState(() => _isBulkSyncing = true);
    try {
      final db = ref.read(databaseProvider);
      final repo = GuardianRepository(db);
      final apiClient = ApiClient();
      
      // Simulação: Aqui buscarias os alunos associados a cada encarregado
      final guardiansToSync = _selectedIds.map((id) => {
        'name': 'Encarregado Teste',
        'email': 'teste$id@teste.com',
        'phone': '840000000',
        'studentName': 'Aluno Teste',
        'className': '10ª Classe',
      }).toList();

      final res = await apiClient.syncGuardiansBulk(guardiansToSync);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${res['count']} Acessos Criados com a Senha Aulynza2026'), backgroundColor: AppColors.accent),
        );
        setState(() => _selectedIds.clear());
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro: $e')));
    } finally {
      if (mounted) setState(() => _isBulkSyncing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final db = ref.watch(databaseProvider);
    final repo = GuardianRepository(db);
    final schoolRepo = SchoolRepository(db);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 16,
            runSpacing: 16,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(l10n.guardiansTitle, style: Theme.of(context).textTheme.headlineMedium),
              Row(
                children: [
                  if (_selectedIds.isNotEmpty)
                    ElevatedButton.icon(
                      onPressed: _isBulkSyncing ? null : _syncBulk,
                      icon: _isBulkSyncing 
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) 
                          : const Icon(Icons.cloud_upload),
                      label: Text('Criar Acessos (${_selectedIds.length})'),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent, foregroundColor: Colors.white),
                    ),
                  const SizedBox(width: 16),
                  ElevatedButton.icon(
                    onPressed: () async {
                      final school = await schoolRepo.getSchool();
                      if (school != null && context.mounted) {
                        showDialog(context: context, builder: (_) => AddGuardianDialog(schoolId: school.id));
                      }
                    },
                    icon: const Icon(Icons.add),
                    label: Text(l10n.addGuardian),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: StreamBuilder<List<Guardian>>(
              stream: repo.watchAllGuardians(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                final guardians = snapshot.data ?? [];
                if (guardians.isEmpty) return Center(child: Text(l10n.noGuardiansFound, style: const TextStyle(color: AppColors.secondary)));

                return Container(
                  decoration: BoxDecoration(color: isDark ? const Color(0xFF1E293B) : AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: isDark ? Colors.white12 : Colors.black12)),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(
                        width: 900,
                        child: DataTable(
                          headingTextStyle: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white70 : AppColors.secondary),
                          dataTextStyle: TextStyle(color: isDark ? Colors.white : AppColors.text),
                          columns: [
                            DataColumn(label: Checkbox(onChanged: (v) {
                              setState(() {
                                if (v == true) {
                                  _selectedIds.addAll(guardians.map((g) => g.id));
                                } else {
                                  _selectedIds.clear();
                                }
                              });
                            }, value: _selectedIds.length == guardians.length && guardians.isNotEmpty)),
                            DataColumn(label: Text(l10n.colName)),
                            DataColumn(label: Text(l10n.guardianEmail)),
                            DataColumn(label: Text(l10n.colActions)),
                          ],
                          rows: guardians.map((g) {
                            return DataRow(cells: [
                              DataCell(Checkbox(
                                value: _selectedIds.contains(g.id),
                                onChanged: (v) {
                                  setState(() {
                                    if (v == true) _selectedIds.add(g.id);
                                    else _selectedIds.remove(g.id);
                                  });
                                },
                              )),
                              DataCell(Row(children: [
                                CircleAvatar(radius: 16, backgroundColor: AppColors.primary.withValues(alpha: 0.1), child: Text(g.name.substring(0, 1).toUpperCase(), style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold))),
                                const SizedBox(width: 12),
                                Text(g.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                              ])),
                              DataCell(Text(g.email ?? '-')),
                              DataCell(Row(children: [
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined, size: 20, color: AppColors.primary),
                                  onPressed: () async {
                                    final school = await schoolRepo.getSchool();
                                    if (school != null && context.mounted) showDialog(context: context, builder: (_) => AddGuardianDialog(schoolId: school.id, guardianToEdit: g));
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.error),
                                  onPressed: () { /* delete logic */ },
                                ),
                              ])),
                            ]);
                          }).toList(),
                        ),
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