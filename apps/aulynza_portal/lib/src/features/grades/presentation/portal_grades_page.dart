import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aulynza_ui/aulynza_ui.dart';
import '../../../providers/portal_provider.dart';

class PortalGradesPage extends ConsumerWidget {
  const PortalGradesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gradesAsync = ref.watch(gradesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Notas e Avaliações', style: TextStyle(color: AppColors.text, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.surface,
        iconTheme: const IconThemeData(color: AppColors.text),
        elevation: 0,
      ),
      body: gradesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Erro: $err', style: const TextStyle(color: AppColors.error))),
        data: (grades) {
          if (grades.isEmpty) {
            return const Center(child: Text('Nenhuma nota registada.', style: TextStyle(color: AppColors.secondary)));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(40.0),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.black12),
              ),
              child: DataTable(
                headingTextStyle: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.secondary),
                dataTextStyle: const TextStyle(color: AppColors.text),
                columns: const [
                  DataColumn(label: Text('Disciplina')),
                  DataColumn(label: Text('Nota (0-20)')),
                ],
                rows: grades.map((g) {
                  return DataRow(cells: [
                    DataCell(Text(g['subject'], style: const TextStyle(fontWeight: FontWeight.w600))),
                    DataCell(Text(
                      g['score'].toString(),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: double.parse(g['score'].toString()) >= 10 ? AppColors.accent : AppColors.error,
                      ),
                    )),
                  ]);
                }).toList(),
              ),
            ),
          );
        },
      ),
    );
  }
}