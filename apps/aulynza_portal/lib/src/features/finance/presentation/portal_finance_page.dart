import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aulynza_ui/aulynza_ui.dart';
import 'package:intl/intl.dart';
import '../../../providers/portal_provider.dart'; // IMPORTANTE: Importar o provider correto

class PortalFinancePage extends ConsumerWidget {
  const PortalFinancePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final financeAsync = ref.watch(financeProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Financeiro', style: TextStyle(color: AppColors.text, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.surface,
        iconTheme: const IconThemeData(color: AppColors.text),
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.black12, height: 1),
        ),
      ),
      body: financeAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Erro: $err', style: const TextStyle(color: AppColors.error))),
        data: (payments) {
          if (payments.isEmpty) {
            return const Center(child: Text('Nenhum registo financeiro.', style: TextStyle(color: AppColors.secondary)));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(40.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Extrato de Pagamentos', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(height: 24),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.black12),
                  ),
                  child: DataTable(
                    headingTextStyle: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.secondary),
                    dataTextStyle: const TextStyle(color: AppColors.text),
                    columns: const [
                      DataColumn(label: Text('Descrição')),
                      DataColumn(label: Text('Data')),
                      DataColumn(label: Text('Valor (MT)')),
                      DataColumn(label: Text('Estado')),
                    ],
                    rows: payments.map((p) {
                      final date = DateTime.parse(p['date']);
                      final status = p['status'];
                      final isPaid = status == 'Pago';
                      final amount = double.parse(p['amount'].toString());
                      final amountFormat = NumberFormat.currency(locale: 'pt_MZ', symbol: '', decimalDigits: 2).format(amount);

                      return DataRow(cells: [
                        DataCell(Text(p['description'], style: const TextStyle(fontWeight: FontWeight.w600))),
                        DataCell(Text(DateFormat('dd/MM/yyyy').format(date))),
                        DataCell(Text(amountFormat, style: const TextStyle(fontWeight: FontWeight.bold))),
                        DataCell(Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: isPaid ? Colors.green.withValues(alpha: 0.1) : Colors.orange.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            status,
                            style: TextStyle(color: isPaid ? Colors.green : Colors.orange, fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        )),
                      ]);
                    }).toList(),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}