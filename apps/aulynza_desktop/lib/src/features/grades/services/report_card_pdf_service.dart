import 'dart:io';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:aulynza_local_db/aulynza_local_db.dart';

class ReportCardPdfService {
  Future<void> generateAndPrint({
    required School school,
    required SchoolClassData schoolClass,
    required Subject subject,
    required List<Student> students,
    required List<Assessment> assessments,
    required Map<String, Map<String, double?>> gradesMap,
  }) async {
    final pdf = pw.Document();

    final font = await PdfGoogleFonts.openSansRegular();
    final fontBold = await PdfGoogleFonts.openSansBold();
    final theme = pw.ThemeData.withFont(base: font, bold: fontBold);

    pw.MemoryImage? logoImage;
    if (school.logoPath != null && school.logoPath!.isNotEmpty) {
      final logoFile = File(school.logoPath!);
      if (await logoFile.exists()) {
        logoImage = pw.MemoryImage(await logoFile.readAsBytes());
      }
    }

    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(32),
        theme: theme,
        build: (context) {
          // Calcular média geral da turma para o resumo
          double globalSum = 0;
          int globalCount = 0;
          for (var s in students) {
            final sGrades = gradesMap[s.id] ?? {};
            for (var a in assessments) {
              final score = sGrades[a.id];
              if (score != null) {
                globalSum += score;
                globalCount++;
              }
            }
          }
          final classAverage = globalCount > 0 ? (globalSum / globalCount).toStringAsFixed(2) : '-';

          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Cabeçalho Institucional
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  if (logoImage != null)
                    pw.Container(
                      width: 60, height: 60,
                      margin: const pw.EdgeInsets.only(right: 20),
                      child: pw.Image(logoImage, fit: pw.BoxFit.contain),
                    ),
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(school.name, style: pw.TextStyle(font: fontBold, fontSize: 18, color: PdfColors.blue900)),
                        pw.SizedBox(height: 2),
                        pw.Text('Código: ${school.code ?? "N/A"} | NUIT: ${school.nuit ?? "N/A"}', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
                        pw.Text(school.address ?? 'Endereço não informado', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
                      ],
                    ),
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text('PAUTA DE AVALIAÇÃO', style: pw.TextStyle(font: fontBold, fontSize: 14, color: PdfColors.blue900)),
                      pw.SizedBox(height: 4),
                      pw.Text('Ano Lectivo: ${school.currentAcademicYear ?? DateTime.now().year}', style: pw.TextStyle(font: fontBold, fontSize: 10)),
                      pw.Text('Período: ${school.currentTerm ?? "1º Trimestre"}', style: const pw.TextStyle(fontSize: 10)),
                    ],
                  ),
                ],
              ),
              pw.Divider(height: 32, thickness: 1.5, color: PdfColors.blue900),
              
              // Informação da Turma e Disciplina
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                decoration: pw.BoxDecoration(
                  color: PdfColors.blue50,
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Turma: ${schoolClass.name} ${schoolClass.group ?? ""}', style: pw.TextStyle(font: fontBold, fontSize: 11)),
                    pw.Text('Disciplina: ${subject.name}', style: pw.TextStyle(font: fontBold, fontSize: 11)),
                    pw.Text('Emitido em: ${dateFormat.format(DateTime.now())}', style: const pw.TextStyle(fontSize: 10)),
                  ],
                ),
              ),
              pw.SizedBox(height: 16),

              // Tabela de Notas
              pw.Expanded(
                child: pw.TableHelper.fromTextArray(
                  border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
                  headers: [
                    'Nº',
                    'Nome do Aluno',
                    ...assessments.map((a) => a.name),
                    'Média',
                  ],
                  data: students.asMap().entries.map((entry) {
                    final index = entry.key + 1;
                    final student = entry.value;
                    final studentGrades = gradesMap[student.id] ?? {};
                    
                    double total = 0;
                    int count = 0;
                    final gradesList = assessments.map((a) {
                      final score = studentGrades[a.id];
                      if (score != null) {
                        total += score;
                        count++;
                        return score.toStringAsFixed(1);
                      }
                      return '-';
                    }).toList();

                    final average = count > 0 ? (total / count).toStringAsFixed(1) : '-';

                    return [
                      index.toString(),
                      student.name,
                      ...gradesList,
                      average,
                    ];
                  }).toList(),
                  headerStyle: pw.TextStyle(font: fontBold, fontSize: 10, color: PdfColors.white),
                  headerDecoration: const pw.BoxDecoration(color: PdfColors.blue900),
                  cellStyle: const pw.TextStyle(fontSize: 9),
                  cellHeight: 24,
                  cellAlignments: {
                    0: pw.Alignment.center,
                    ...List.generate(assessments.length + 1, (i) => i + 2).asMap().map((_, i) => MapEntry(i, pw.Alignment.center)),
                  },
                  oddRowDecoration: const pw.BoxDecoration(color: PdfColors.grey100),
                ),
              ),
              
              pw.SizedBox(height: 16),
              // Resumo e Assinaturas
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Total de Alunos Avaliados: ${students.length}', style: const pw.TextStyle(fontSize: 10)),
                      pw.Text('Média Geral da Turma: $classAverage', style: pw.TextStyle(font: fontBold, fontSize: 10, color: PdfColors.blue900)),
                    ],
                  ),
                  pw.Row(
                    children: [
                      pw.Column(
                        children: [
                          pw.Container(width: 150, decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(width: 1)))),
                          pw.SizedBox(height: 4),
                          pw.Text('O Professor', style: const pw.TextStyle(fontSize: 9)),
                        ],
                      ),
                      pw.SizedBox(width: 40),
                      pw.Column(
                        children: [
                          pw.Container(width: 150, decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(width: 1)))),
                          pw.SizedBox(height: 4),
                          pw.Text('A Direcção', style: const pw.TextStyle(fontSize: 9)),
                        ],
                      ),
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
    final pautasDir = Directory(p.join(aulynzaDocsDir.path, 'Pautas'));

    if (!await pautasDir.exists()) {
      await pautasDir.create(recursive: true);
    }

    final safeClassName = schoolClass.name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    final safeSubject = subject.name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    final fileName = 'Pauta_${safeClassName}_${safeSubject}.pdf';
    final file = File(p.join(pautasDir.path, fileName));

    await file.writeAsBytes(await pdf.save());

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
      name: 'Pauta ${schoolClass.name} - ${subject.name}',
    );
  }
}