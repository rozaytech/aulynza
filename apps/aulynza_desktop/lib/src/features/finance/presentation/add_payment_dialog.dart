import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aulynza_ui/aulynza_ui.dart';
import 'package:aulynza_desktop/l10n/app_localizations.dart';
import 'package:aulynza_local_db/aulynza_local_db.dart';
import '../../../providers/database_provider.dart';
import '../data/payment_repository.dart';

class AddPaymentDialog extends ConsumerStatefulWidget {
  final String schoolId;
  final Student student;

  const AddPaymentDialog({super.key, required this.schoolId, required this.student});

  @override
  ConsumerState<AddPaymentDialog> createState() => _AddPaymentDialogState();
}

class _AddPaymentDialogState extends ConsumerState<AddPaymentDialog> {
  final _amountController = TextEditingController();
  final _referenceController = TextEditingController();
  String _method = 'cash';
  bool _isLoading = false;

  Future<void> _save() async {
    final amountStr = _amountController.text.replaceAll(',', '.');
    final amount = double.tryParse(amountStr);
    
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Insira um valor válido.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final db = ref.read(databaseProvider);
      final repo = PaymentRepository(db);
      
      final amountCents = (amount * 100).round();

      final receiptNumber = await repo.registerPayment(
        schoolId: widget.schoolId,
        studentId: widget.student.id,
        amountCents: amountCents,
        paymentMethod: _method,
        reference: _referenceController.text.trim(),
      );

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.receiptGenerated(receiptNumber)),
            backgroundColor: AppColors.accent,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao registar pagamento: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Text('${l10n.payFee} - ${widget.student.name}'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _amountController,
              decoration: InputDecoration(
                labelText: l10n.amount,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.monetization_on_outlined),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              autofocus: true,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _method,
              decoration: InputDecoration(labelText: l10n.paymentMethod, border: const OutlineInputBorder()),
              items: [
                DropdownMenuItem(value: 'cash', child: Text(l10n.methodCash)),
                DropdownMenuItem(value: 'mpesa', child: Text(l10n.methodMpesa)),
                DropdownMenuItem(value: 'emola', child: Text(l10n.methodEmola)),
                DropdownMenuItem(value: 'mkesh', child: Text(l10n.methodMkesh)),
                DropdownMenuItem(value: 'transfer', child: Text(l10n.methodTransfer)),
                DropdownMenuItem(value: 'card', child: Text(l10n.methodCard)), // NOVO
              ],
              onChanged: (v) => setState(() => _method = v!),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _referenceController,
              decoration: InputDecoration(
                labelText: l10n.paymentReference,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.cancel)),
        ElevatedButton(
          onPressed: _isLoading ? null : _save,
          child: _isLoading 
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)) 
              : Text(l10n.save),
        ),
      ],
    );
  }
}