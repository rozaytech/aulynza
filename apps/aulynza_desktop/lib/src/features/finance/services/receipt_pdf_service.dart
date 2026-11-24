import 'dart:io';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:aulynza_local_db/aulynza_local_db.dart';

class ReceiptPdfService {
  Future<void> generateAndPrint({
    required School school,
    required Student student,
    required Payment payment,
  }) async {
    final pdf = pw.Document();

    pw.MemoryImage? logoImage;
    if (school.logoPath != null && school.logoPath!.isNotEmpty) {
      final logoFile = File(school.logoPath!);
      if (await logoFile.exists()) {
        final logoBytes = await logoFile.readAsBytes();
        logoImage = pw.MemoryImage(logoBytes);
      }
    }

    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    final amountFormat = NumberFormat.currency(locale: 'pt_MZ', symbol: 'MT', decimalDigits: 2);
    final amount = payment.amountCents / 100;

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5,
        margin: const pw.EdgeInsets.all(24),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Cabeçalho com logotipo e dados da escola
              pw.Row(
                children: [
                  if (logoImage != null)
                    pw.Container(
                      width: 48,
                      height: 48,
                      margin: const pw.EdgeInsets.only(right: 12),
                      child: pw.Image(logoImage, fit: pw.BoxFit.contain),
                    ),
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          school.name,
                          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
                        ),
                        if (school.code != null && school.code!.isNotEmpty)
                          pw.Text('Código: ${school.code}', style: const pw.TextStyle(fontSize: 9)),
                        if (school.address != null && school.address!.isNotEmpty)
                          pw.Text(school.address!, style: const pw.TextStyle(fontSize: 9)),
                        if (school.phone != null && school.phone!.isNotEmpty)
                          pw.Text('Tel: ${school.phone}', style: const pw.TextStyle(fontSize: 9)),
                        if (school.nuit != null && school.nuit!.isNotEmpty)
                          pw.Text('NUIT: ${school.nuit}', style: const pw.TextStyle(fontSize: 9)),
                      ],
                    ),
                  ),
                ],
              ),
              pw.Divider(height: 24, thickness: 1),
              pw.Text(
                'RECIBO DE PAGAMENTO',
                style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                'Nº ${payment.receiptNumber}',
                style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey700),
              ),
              pw.SizedBox(height: 16),
              _buildField('Aluno', student.name),
              _buildField('Classe / Turma', '${student.className ?? "-"} ${student.classGroup ?? ""}'.trim()),
              _buildField('Ano Lectivo', student.academicYear),
              _buildField('Data do Pagamento', dateFormat.format(payment.paymentDate)),
              _buildField('Método', _methodLabel(payment.paymentMethod)),
              if (payment.reference != null && payment.reference!.isNotEmpty)
                _buildField('Referência', payment.reference!),
              pw.SizedBox(height: 8),
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey100,
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Valor Pago', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                    pw.Text(amountFormat.format(amount), style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                  ],
                ),
              ),
              pw.Spacer(),
              pw.Divider(height: 1, thickness: 1),
              pw.SizedBox(height: 8),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    'Emitido em ${dateFormat.format(DateTime.now())}',
                    style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
                  ),
                  pw.Text(
                    'Assinatura: _________________________',
                    style: const pw.TextStyle(fontSize: 9),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

    // Salvar na pasta Aulynza Docs/Recibos
    final docsDir = await getApplicationDocumentsDirectory();
    final aulynzaDocsDir = Directory(p.join(docsDir.path, 'Aulynza Docs'));
    final receiptsDir = Directory(p.join(aulynzaDocsDir.path, 'Recibos'));
    
    if (!await receiptsDir.exists()) {
      await receiptsDir.create(recursive: true);
    }

    final safeNumber = payment.receiptNumber.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    final fileName = 'Recibo_$safeNumber.pdf';
    final file = File(p.join(receiptsDir.path, fileName));
    
    await file.writeAsBytes(await pdf.save());

    // Abrir diálogo de impressão
    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
      name: 'Recibo ${payment.receiptNumber}',
    );
  }

  pw.Widget _buildField(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 6),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 110,
            child: pw.Text(label, style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
          ),
          pw.Expanded(
            child: pw.Text(value, style: const pw.TextStyle(fontSize: 10)),
          ),
        ],
      ),
    );
  }

  String _methodLabel(String method) {
    switch (method) {
      case 'cash': return 'Dinheiro';
      case 'mpesa': return 'M-Pesa';
      case 'emola': return 'e-Mola';
      case 'mkesh': return 'mKesh';
      case 'transfer': return 'Transferência';
      case 'card': return 'Cartão Bancário';
      default: return method;
    }
  }
}