import 'dart:io';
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
    
    // Capturar o operador atual do sistema Windows para auditoria offline
    final operatorName = Platform.environment['USERNAME'] ?? 'Sistema';

    // Cores corporativas formais
    const primaryColor = PdfColor.fromInt(0xFF1E3A8A); // Azul Escuro
    const greyText = PdfColor.fromInt(0xFF64748B);
    const lightGrey = PdfColor.fromInt(0xFFF1F5F9);
    const darkText = PdfColor.fromInt(0xFF1E293B);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5,
        margin: const pw.EdgeInsets.all(32),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Cabeçalho: Logo e Dados da Escola
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  if (logoImage != null)
                    pw.Container(
                      width: 60,
                      height: 60,
                      margin: const pw.EdgeInsets.only(right: 16),
                      child: pw.Image(logoImage, fit: pw.BoxFit.contain),
                    ),
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          school.name,
                          style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: primaryColor),
                        ),
                        pw.SizedBox(height: 4),
                        if (school.address != null && school.address!.isNotEmpty)
                          pw.Text(school.address!, style: pw.TextStyle(fontSize: 9, color: greyText)),
                        if (school.phone != null && school.phone!.isNotEmpty)
                          pw.Text('Tel: ${school.phone}', style: pw.TextStyle(fontSize: 9, color: greyText)),
                        if (school.email != null && school.email!.isNotEmpty)
                          pw.Text(school.email!, style: pw.TextStyle(fontSize: 9, color: greyText)),
                        if (school.nuit != null && school.nuit!.isNotEmpty)
                          pw.Text('NUIT: ${school.nuit}', style: pw.TextStyle(fontSize: 9, color: greyText)),
                      ],
                    ),
                  ),
                ],
              ),
              
              pw.SizedBox(height: 16),
              pw.Container(height: 2, color: primaryColor),
              pw.SizedBox(height: 24),

              // Título e Número do Recibo
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    'RECIBO DE PAGAMENTO',
                    style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: darkText, letterSpacing: 1.2),
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text('Nº DOCUMENTO', style: pw.TextStyle(fontSize: 8, color: greyText)),
                      pw.Text(
                        payment.receiptNumber,
                        style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: darkText),
                      ),
                    ],
                  ),
                ],
              ),
              
              pw.SizedBox(height: 24),

              // Informação do Aluno em Grid
              pw.Container(
                padding: const pw.EdgeInsets.all(12),
                decoration: pw.BoxDecoration(
                  color: lightGrey,
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
                ),
                child: pw.Column(
                  children: [
                    _buildGridRow('Aluno', student.name, 'Classe / Turma', '${student.className ?? "-"} ${student.classGroup ?? ""}'.trim()),
                    pw.SizedBox(height: 8),
                    _buildGridRow('Ano Lectivo', student.academicYear, 'Data do Pagamento', dateFormat.format(payment.paymentDate)),
                  ],
                ),
              ),

              pw.SizedBox(height: 24),

              // Tabela de Detalhes do Pagamento
              pw.Text('DETALHES DO PAGAMENTO', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: greyText)),
              pw.SizedBox(height: 8),
              pw.Table(
                border: const pw.TableBorder(
                  bottom: pw.BorderSide(color: PdfColors.grey300, width: 1),
                  horizontalInside: pw.BorderSide(color: PdfColors.grey200, width: 1),
                ),
                columnWidths: {
                  0: const pw.FlexColumnWidth(3),
                  1: const pw.FlexColumnWidth(1),
                },
                children: [
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: lightGrey),
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Descrição', style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: darkText)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Valor', textAlign: pw.TextAlign.right, style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold, color: darkText)),
                      ),
                    ],
                  ),
                  pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text('Pagamento de Propina', style: pw.TextStyle(fontSize: 10, color: darkText)),
                            pw.SizedBox(height: 2),
                            pw.Text('Método: ${_methodLabel(payment.paymentMethod)}', style: pw.TextStyle(fontSize: 8, color: greyText)),
                            if (payment.reference != null && payment.reference!.isNotEmpty)
                              pw.Text('Ref: ${payment.reference}', style: pw.TextStyle(fontSize: 8, color: greyText)),
                          ],
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(amountFormat.format(amount), textAlign: pw.TextAlign.right, style: pw.TextStyle(fontSize: 10, color: darkText)),
                      ),
                    ],
                  ),
                ],
              ),

              pw.SizedBox(height: 16),

              // Totalizador
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                    decoration: pw.BoxDecoration(
                      color: primaryColor,
                      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
                    ),
                    child: pw.Row(
                      children: [
                        pw.Text('TOTAL PAGO', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
                        pw.SizedBox(width: 24),
                        pw.Text(amountFormat.format(amount), style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
                      ],
                    ),
                  ),
                ],
              ),

              pw.Spacer(),

              // Rodapé: Data de emissão e Assinatura
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Documento processado por computador.', style: pw.TextStyle(fontSize: 7, color: greyText)),
                      pw.SizedBox(height: 2),
                      pw.Text('Emitido em: ${dateFormat.format(DateTime.now())}', style: pw.TextStyle(fontSize: 8, color: greyText)),
                    ],
                  ),
                  pw.Column(
                    children: [
                      pw.Container(width: 140, height: 1, color: PdfColors.grey400),
                      pw.SizedBox(height: 4),
                      pw.Text('Assinatura do Responsável', style: pw.TextStyle(fontSize: 8, color: greyText)),
                      pw.SizedBox(height: 2),
                      pw.Text('Operador: $operatorName', style: pw.TextStyle(fontSize: 7, color: PdfColors.grey500)),
                    ],
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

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

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
      name: 'Recibo ${payment.receiptNumber}',
    );
  }

  pw.Widget _buildGridRow(String label1, String value1, String label2, String value2) {
    return pw.Row(
      children: [
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(label1.toUpperCase(), style: pw.TextStyle(fontSize: 7, color: PdfColors.grey600)),
              pw.SizedBox(height: 2),
              pw.Text(value1, style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.grey900)),
            ],
          ),
        ),
        pw.Expanded(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(label2.toUpperCase(), style: pw.TextStyle(fontSize: 7, color: PdfColors.grey600)),
              pw.SizedBox(height: 2),
              pw.Text(value2, style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.grey900)),
            ],
          ),
        ),
      ],
    );
  }

  String _methodLabel(String method) {
    switch (method) {
      case 'cash': return 'Dinheiro';
      case 'mpesa': return 'M-Pesa';
      case 'emola': return 'e-Mola';
      case 'mkesh': return 'mKesh';
      case 'transfer': return 'Transferência Bancária';
      case 'card': return 'Cartão Bancário';
      default: return method;
    }
  }
}