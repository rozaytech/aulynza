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
    Guardian? guardian,
  }) async {
    final pdf = pw.Document();

    final font = await PdfGoogleFonts.openSansRegular();
    final fontBold = await PdfGoogleFonts.openSansBold();
    final theme = pw.ThemeData.withFont(base: font, bold: fontBold);

    pw.MemoryImage? logoImage;
    if (school.logoPath != null && school.logoPath!.isNotEmpty) {
      final logoFile = File(school.logoPath!);
      if (await logoFile.exists()) {
        final logoBytes = await logoFile.readAsBytes();
        logoImage = pw.MemoryImage(logoBytes);
      }
    }

    final dateFormat = DateFormat('dd/MM/yyyy');
    final enrollmentDateStr = dateFormat.format(student.enrollmentDate);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        theme: theme,
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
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
                        pw.Text(school.name, style: pw.TextStyle(font: fontBold, fontSize: 16)),
                        if (school.code != null && school.code!.isNotEmpty)
                          pw.Text('Código: ${school.code}', style: const pw.TextStyle(fontSize: 10)),
                        if (school.address != null && school.address!.isNotEmpty)
                          pw.Text(school.address!, style: const pw.TextStyle(fontSize: 10)),
                        if (school.phone != null && school.phone!.isNotEmpty)
                          pw.Text('Tel: ${school.phone}', style: const pw.TextStyle(fontSize: 10)),
                        if (school.nuit != null && school.nuit!.isNotEmpty)
                          pw.Text('NUIT: ${school.nuit}', style: const pw.TextStyle(fontSize: 10)),
                      ],
                    ),
                  ),
                ],
              ),
              pw.Divider(height: 32, thickness: 1.5),
              pw.Center(
                child: pw.Text('COMPROVATIVO DE MATRÍCULA', style: pw.TextStyle(font: fontBold, fontSize: 18)),
              ),
              pw.SizedBox(height: 4),
              pw.Center(
                child: pw.Text('Ano Lectivo ${student.academicYear}', style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
              ),
              pw.SizedBox(height: 24),
              pw.Text('DADOS DO ALUNO', style: pw.TextStyle(font: fontBold, fontSize: 12)),
              pw.Divider(height: 8, thickness: 0.5),
              _buildField('Nome Completo', student.name),
              _buildField('Data de Nascimento', student.birthDate != null ? dateFormat.format(student.birthDate!) : 'Não informada'),
              _buildField('Género', _genderLabel(student.gender)),
              _buildField('Classe', student.className ?? 'Não atribuída'),
              _buildField('Turma', student.classGroup ?? 'Não atribuída'),
              _buildField('Data da Matrícula', enrollmentDateStr),
              pw.SizedBox(height: 20),
              pw.Text('DADOS DO ENCARREGADO', style: pw.TextStyle(font: fontBold, fontSize: 12)),
              pw.Divider(height: 8, thickness: 0.5),
              _buildField('Nome', guardian?.name ?? 'Não associado'),
              _buildField('Contacto', guardian?.phone ?? 'Não informado'),
              _buildField('Email', guardian?.email ?? 'Não informado'),
              pw.Spacer(),
              pw.Divider(height: 1, thickness: 1),
              pw.SizedBox(height: 12),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('Emitido em ${dateFormat.format(DateTime.now())}', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
                  pw.Text('Assinatura da Direcção: _________________________', style: const pw.TextStyle(fontSize: 10)),
                ],
              ),
            ],
          );
        },
      ),
    );

    final docsDir = await getApplicationDocumentsDirectory();
    final aulynzaDocsDir = Directory(p.join(docsDir.path, 'Aulynza Docs'));
    final enrollmentsDir = Directory(p.join(aulynzaDocsDir.path, 'Matrículas'));

    if (!await enrollmentsDir.exists()) {
      await enrollmentsDir.create(recursive: true);
    }

    final safeName = student.name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    final fileName = 'Matricula_${safeName}_${student.academicYear}.pdf';
    final file = File(p.join(enrollmentsDir.path, fileName));

    await file.writeAsBytes(await pdf.save());

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
      name: 'Comprovativo de Matrícula - ${student.name}',
    );
  }

  pw.Widget _buildField(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(width: 140, child: pw.Text(label, style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey700))),
          pw.Expanded(child: pw.Text(value, style: const pw.TextStyle(fontSize: 11))),
        ],
      ),
    );
  }

  String _genderLabel(String? gender) {
    if (gender == 'M') return 'Masculino';
    if (gender == 'F') return 'Feminino';
    return 'Não informado';
  }
}