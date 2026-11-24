import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aulynza_ui/aulynza_ui.dart';
import 'package:aulynza_desktop/l10n/app_localizations.dart';
import 'package:aulynza_local_db/aulynza_local_db.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/school_provider.dart';
import '../data/payment_repository.dart';
import '../services/receipt_pdf_service.dart';

class FinancePage extends ConsumerWidget {
  const FinancePage({super.key});

  String _formatAmount(int cents, String symbol) {
    final str = (cents / 100).toStringAsFixed(2).replaceAll('.', ',');
    return "$str $symbol";
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final db = ref.watch(databaseProvider);
    final repo = PaymentRepository(db);
    final schoolAsync = ref.watch(schoolProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l10n.financeTitle, style: Theme.of(context).textTheme.headlineMedium),
              StreamBuilder<int>(
                stream: repo.watchTotalRevenue(),
                builder: (context, snapshot) {
                  final total = snapshot.data ?? 0;
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.account_balance_wallet, color: AppColors.accent),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.totalCollected, style: const TextStyle(color: AppColors.accent, fontSize: 12, fontWeight: FontWeight.bold)),
                            Text(
                              _formatAmount(total, l10n.currencySymbol),
                              style: const TextStyle(color: AppColors.accent, fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: StreamBuilder(
              stream: repo.watchAllPaymentsWithStudent(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final payments = snapshot.data ?? [];

                if (payments.isEmpty) {
                  return Center(child: Text(l10n.noPaymentsFound, style: const TextStyle(color: AppColors.secondary, fontSize: 16)));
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
                          DataColumn(label: Text(l10n.colReceipt)),
                          DataColumn(label: Text(l10n.colStudent)),
                          DataColumn(label: Text(l10n.colDate)),
                          DataColumn(label: Text(l10n.colMethod)),
                          DataColumn(label: Text(l10n.colAmount)),
                          DataColumn(label: Text(l10n.colActions)),
                        ],
                        rows: payments.map((record) {
                          final p = record.payment;
                          final s = record.student;
                          final dateStr = "${p.paymentDate.day.toString().padLeft(2, '0')}/${p.paymentDate.month.toString().padLeft(2, '0')}/${p.paymentDate.year}";
                          
                          String methodStr = p.paymentMethod;
                          if (methodStr == 'cash') methodStr = l10n.methodCash;
                          if (methodStr == 'mpesa') methodStr = l10n.methodMpesa;
                          if (methodStr == 'emola') methodStr = l10n.methodEmola;
                          if (methodStr == 'mkesh') methodStr = l10n.methodMkesh;
                          if (methodStr == 'transfer') methodStr = l10n.methodTransfer;
                          if (methodStr == 'card') methodStr = l10n.methodCard;

                          return DataRow(cells: [
                            DataCell(Text(p.receiptNumber, style: const TextStyle(fontWeight: FontWeight.w600))),
                            DataCell(
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 12,
                                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                                    child: Text(
                                      s.name.substring(0, 1).toUpperCase(),
                                      style: const TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(s.name),
                                ],
                              ),
                            ),
                            DataCell(Text(dateStr)),
                            DataCell(Text(methodStr)),
                            DataCell(Text(
                              _formatAmount(p.amountCents, l10n.currencySymbol),
                              style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.accent),
                            )),
                            DataCell(
                              IconButton(
                                icon: const Icon(Icons.print_outlined, size: 20, color: AppColors.primary),
                                tooltip: l10n.printReceipt,
                                onPressed: () async {
                                  final school = await schoolAsync.when(
                                    data: (s) => s,
                                    loading: () => null,
                                    error: (_, __) => null,
                                  );
                                  if (school == null) return;
                                  final service = ReceiptPdfService();
                                  await service.generateAndPrint(
                                    school: school,
                                    student: s,
                                    payment: p,
                                  );
                                },
                              ),
                            ),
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