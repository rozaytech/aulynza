import 'dart:io';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:aulynza_local_db/aulynza_local_db.dart';

class EnrollmentPdfService {
  Future<void> generateAndPrint({
    required School school,
    required Student student,
    required Enrollment enrollment,
  }) async {
    final pdf = pw.Document();

    pw.MemoryImage? logoImage;
    if (school.logoPath != null && school.logoPath!.isNotEmpty) {
      final logoFile = File(school.logoPath!);
      if (await logoFile.exists()) {
        logoImage = pw.MemoryImage(await logoFile.readAsBytes());
      }
    }

    final dateFormat = DateFormat('dd/MM/yyyy');
    final operatorName = Platform.environment['USERNAME'] ?? 'Sistema';

    const primaryColor = PdfColor.fromInt(0xFF1E3A8A);
    const greyText = PdfColor.fromInt(0xFF64748B);
    const lightGrey = PdfColor.fromInt(0xFFF1F5F9);
    const darkText = PdfColor.fromInt(0xFF1E293B);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(48),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  if (logoImage != null)
                    pw.Container(
                      width: 70,
                      height: 70,
                      margin: const pw.EdgeInsets.only(right: 20),
                      child: pw.Image(logoImage, fit: pw.BoxFit.contain),
                    ),
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(school.name, style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: primaryColor)),
                        pw.SizedBox(height: 4),
                        if (school.address != null && school.address!.isNotEmpty)
                          pw.Text(school.address!, style: pw.TextStyle(fontSize: 10, color: greyText)),
                        if (school.phone != null && school.phone!.isNotEmpty)
                          pw.Text('Tel: ${school.phone}', style: pw.TextStyle(fontSize: 10, color: greyText)),
                        if (school.nuit != null && school.nuit!.isNotEmpty)
                          pw.Text('NUIT: ${school.nuit}', style: pw.TextStyle(fontSize: 10, color: greyText)),
                      ],
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 24),
              pw.Container(height: 2, color: primaryColor),
              pw.SizedBox(height: 40),
              
              pw.Center(
                child: pw.Text('COMPROVATIVO DE MATRÍCULA', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: darkText, letterSpacing: 1.5)),
              ),
              pw.SizedBox(height: 8),
              pw.Center(
                child: pw.Text('Nº ${enrollment.enrollmentNumber}', style: pw.TextStyle(fontSize: 12, color: greyText, fontWeight: pw.FontWeight.bold)),
              ),
              
              pw.SizedBox(height: 40),
              
              pw.Text('Informação do Aluno', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: primaryColor)),
              pw.SizedBox(height: 12),
              pw.Container(
                padding: const pw.EdgeInsets.all(16),
                decoration: pw.BoxDecoration(color: lightGrey, borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6))),
                child: pw.Column(
                  children: [
                    _buildRow('Nome Completo', student.name),
                    pw.SizedBox(height: 8),
                    _buildRow('Data de Nascimento', student.birthDate != null ? dateFormat.format(student.birthDate!) : 'Não registada'),
                    pw.SizedBox(height: 8),
                    _buildRow('Género', student.gender == 'M' ? 'Masculino' : (student.gender == 'F' ? 'Feminino' : 'Não definido')),
                  ],
                ),
              ),
              
              pw.SizedBox(height: 24),
              
              pw.Text('Detalhes da Matrícula', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: primaryColor)),
              pw.SizedBox(height: 12),
              pw.Container(
                padding: const pw.EdgeInsets.all(16),
                decoration: pw.BoxDecoration(color: lightGrey, borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6))),
                child: pw.Column(
                  children: [
                    _buildRow('Ano Lectivo', enrollment.academicYear),
                    pw.SizedBox(height: 8),
                    _buildRow('Classe', enrollment.className),
                    pw.SizedBox(height: 8),
                    _buildRow('Turma', enrollment.classGroup ?? 'Única'),
                    pw.SizedBox(height: 8),
                    _buildRow('Data de Matrícula', dateFormat.format(enrollment.enrollmentDate)),
                  ],
                ),
              ),

              pw.Spacer(),
              
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Documento processado por computador.', style: pw.TextStyle(fontSize: 8, color: greyText)),
                      pw.SizedBox(height: 2),
                      pw.Text('Emitido em: ${dateFormat.format(DateTime.now())}', style: pw.TextStyle(fontSize: 9, color: greyText)),
                    ],
                  ),
                  pw.Column(
                    children: [
                      pw.Container(width: 180, height: 1, color: PdfColors.grey400),
                      pw.SizedBox(height: 4),
                      pw.Text('Assinatura da Direcção', style: pw.TextStyle(fontSize: 9, color: greyText)),
                      pw.SizedBox(height: 2),
                      pw.Text('Operador: $operatorName', style: pw.TextStyle(fontSize: 8, color: PdfColors.grey500)),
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
    final enrollmentsDir = Directory(p.join(aulynzaDocsDir.path, 'Matriculas'));
    
    if (!await enrollmentsDir.exists()) {
      await enrollmentsDir.create(recursive: true);
    }

    final safeNumber = enrollment.enrollmentNumber.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    final fileName = 'Matricula_${student.name.replaceAll(" ", "_")}_$safeNumber.pdf';
    final file = File(p.join(enrollmentsDir.path, fileName));
    
    await file.writeAsBytes(await pdf.save());

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
      name: 'Matrícula ${enrollment.enrollmentNumber}',
    );
  }

  pw.Widget _buildRow(String label, String value) {
    return pw.Row(
      children: [
        pw.SizedBox(width: 140, child: pw.Text(label, style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700))),
        pw.Expanded(child: pw.Text(value, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: PdfColors.grey900))),
      ],
    );
  }
}