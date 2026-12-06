import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aulynza_ui/aulynza_ui.dart';
import 'package:intl/intl.dart';
import '../../../providers/portal_provider.dart';

class PortalAttendancePage extends ConsumerWidget {
  const PortalAttendancePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final attendanceAsync = ref.watch(attendanceProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Assiduidade', style: TextStyle(color: AppColors.text, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.surface,
        iconTheme: const IconThemeData(color: AppColors.text),
        elevation: 0,
      ),
      body: attendanceAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Erro: $err', style: const TextStyle(color: AppColors.error))),
        data: (records) {
          if (records.isEmpty) {
            return const Center(child: Text('Nenhum registo de assiduidade.', style: TextStyle(color: AppColors.secondary)));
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
                  DataColumn(label: Text('Data')),
                  DataColumn(label: Text('Estado')),
                ],
                rows: records.map((r) {
                  final date = DateTime.parse(r['date']);
                  final status = r['status'];
                  final isPresent = status == 'present';
                  
                  return DataRow(cells: [
                    DataCell(Text(DateFormat('dd/MM/yyyy').format(date))),
                    DataCell(Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: isPresent ? Colors.green.withValues(alpha: 0.1) : Colors.red.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        isPresent ? 'Presente' : 'Falta',
                        style: TextStyle(color: isPresent ? Colors.green : Colors.red, fontWeight: FontWeight.bold, fontSize: 12),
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