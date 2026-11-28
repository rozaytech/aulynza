import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aulynza_ui/aulynza_ui.dart';
import 'package:aulynza_desktop/l10n/app_localizations.dart';
import 'package:aulynza_local_db/aulynza_local_db.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/school_provider.dart';
import '../../classes/data/class_repository.dart';
import '../../classes/data/class_subject_repository.dart';
import '../../students/data/student_repository.dart';
import '../data/grade_repository.dart';
import '../services/report_card_pdf_service.dart';

class GradesPage extends ConsumerStatefulWidget {
  const GradesPage({super.key});

  @override
  ConsumerState<GradesPage> createState() => _GradesPageState();
}

class _GradesPageState extends ConsumerState<GradesPage> {
  SchoolClassData? _selectedClass;
  ClassSubject? _selectedClassSubject;
  Assessment? _selectedAssessment;
  
  final Map<String, TextEditingController> _controllers = {};

  @override
  void dispose() {
    for (var c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final db = ref.watch(databaseProvider);
    final classRepo = ClassRepository(db);
    final classSubjectRepo = ClassSubjectRepository(db);
    final studentRepo = StudentRepository(db);
    final gradeRepo = GradeRepository(db);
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
              Text(l10n.gradesTitle, style: Theme.of(context).textTheme.headlineMedium),
              // BOTÃO GERAR PAUTA
              if (_selectedClass != null && _selectedClassSubject != null)
                ElevatedButton.icon(
                  onPressed: () async {
                    final school = schoolAsync.valueOrNull;
                    if (school == null) return;

                    // Fetch data for PDF
                    final assessments = await gradeRepo.watchAssessmentsForClassSubject(_selectedClassSubject!.id).first;
                    final studentsData = await studentRepo.watchAllStudentsWithGuardians().first;
                    final students = studentsData.where((r) => r.student.classId == _selectedClass!.id).map((r) => r.student).toList();
                    
                    final gradesMap = <String, Map<String, double?>>{};
                    for (var s in students) {
                      gradesMap[s.id] = {};
                      for (var a in assessments) {
                        final g = await gradeRepo.getGrade(a.id, s.id);
                        gradesMap[s.id]![a.id] = g?.score;
                      }
                    }

                    final service = ReportCardPdfService();
                    await service.generateAndPrint(
                      school: school,
                      schoolClass: _selectedClass!,
                      subject: (await db.select(db.subjects).get()).firstWhere((sub) => sub.id == _selectedClassSubject!.subjectId),
                      students: students,
                      assessments: assessments,
                      gradesMap: gradesMap,
                    );
                  },
                  icon: const Icon(Icons.picture_as_pdf),
                  label: const Text('Gerar Pauta'),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent, foregroundColor: Colors.white),
                ),
            ],
          ),
          const SizedBox(height: 24),
          // SELETORES
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: StreamBuilder<List<({SchoolClassData schoolClass, Teacher? teacher})>>(
                    stream: classRepo.watchAllClasses(),
                    builder: (context, snapshot) {
                      final classes = snapshot.data ?? [];
                      return DropdownButtonFormField<SchoolClassData>(
                        initialValue: _selectedClass,
                        decoration: InputDecoration(labelText: l10n.className, border: const OutlineInputBorder()),
                        items: classes.map((c) => DropdownMenuItem(
                          value: c.schoolClass,
                          child: Text("${c.schoolClass.name} ${c.schoolClass.group ?? ''}"),
                        )).toList(),
                        onChanged: (v) => setState(() {
                          _selectedClass = v;
                          _selectedClassSubject = null;
                          _selectedAssessment = null;
                        }),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _selectedClass == null
                      ? const SizedBox()
                      : StreamBuilder<List<({ClassSubject classSubject, Subject subject, Teacher? teacher})>>(
                          stream: classSubjectRepo.watchSubjectsForClass(_selectedClass!.id),
                          builder: (context, snapshot) {
                            final subjects = snapshot.data ?? [];
                            return DropdownButtonFormField<ClassSubject>(
                              initialValue: _selectedClassSubject,
                              decoration: InputDecoration(labelText: l10n.subjectName, border: const OutlineInputBorder()),
                              items: subjects.map((s) => DropdownMenuItem(
                                value: s.classSubject,
                                child: Text(s.subject.name),
                              )).toList(),
                              onChanged: (v) => setState(() {
                                _selectedClassSubject = v;
                                _selectedAssessment = null;
                              }),
                            );
                          },
                        ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _selectedClassSubject == null
                      ? const SizedBox()
                      : StreamBuilder<List<Assessment>>(
                          stream: gradeRepo.watchAssessmentsForClassSubject(_selectedClassSubject!.id),
                          builder: (context, snapshot) {
                            final assessments = snapshot.data ?? [];
                            return Row(
                              children: [
                                Expanded(
                                  child: DropdownButtonFormField<Assessment>(
                                    initialValue: _selectedAssessment,
                                    decoration: InputDecoration(labelText: "Avaliação", border: const OutlineInputBorder()),
                                    items: assessments.map((a) => DropdownMenuItem(
                                      value: a,
                                      child: Text(a.name),
                                    )).toList(),
                                    onChanged: (v) => setState(() {
                                      _selectedAssessment = v;
                                      _controllers.clear();
                                    }),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                IconButton(
                                  icon: const Icon(Icons.add_circle, color: AppColors.primary),
                                  onPressed: () {
                                    _showAddAssessmentDialog(context, db, _selectedClassSubject!.id);
                                  },
                                ),
                              ],
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          // TABELA DE NOTAS
          Expanded(
            child: (_selectedClass == null || _selectedAssessment == null)
                ? Center(child: Text(l10n.selectClassAndAssessment, style: const TextStyle(color: AppColors.secondary)))
                : StreamBuilder<List<({Student student, Guardian? guardian, SchoolClassData? schoolClass})>>(
                    stream: studentRepo.watchAllStudentsWithGuardians(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final students = (snapshot.data ?? [])
                          .where((r) => r.student.classId == _selectedClass!.id)
                          .toList();

                      if (students.isEmpty) {
                        return const Center(child: Text('Nenhum aluno nesta turma.'));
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
                                DataColumn(label: Text(l10n.colName)),
                                DataColumn(label: Text('Nota (0 - ${_selectedAssessment!.maxScore.toInt()})')),
                                DataColumn(label: Text(l10n.colActions)),
                              ],
                              rows: students.map((r) {
                                final student = r.student;
                                if (!_controllers.containsKey(student.id)) {
                                  _controllers[student.id] = TextEditingController();
                                  gradeRepo.getGrade(_selectedAssessment!.id, student.id).then((g) {
                                    if (g != null && g.score != null && mounted) {
                                      _controllers[student.id]!.text = g.score.toString();
                                    }
                                  });
                                }
                                return DataRow(cells: [
                                  DataCell(Text(student.name)),
                                  DataCell(
                                    SizedBox(
                                      width: 150,
                                      child: TextField(
                                        controller: _controllers[student.id],
                                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                        decoration: const InputDecoration(hintText: '0.0', isDense: true),
                                      ),
                                    ),
                                  ),
                                  DataCell(
                                    IconButton(
                                      icon: const Icon(Icons.save, color: AppColors.accent),
                                      onPressed: () async {
                                        final scoreStr = _controllers[student.id]!.text.replaceAll(',', '.');
                                        final score = double.tryParse(scoreStr);
                                        await gradeRepo.saveGrade(
                                          schoolId: student.schoolId,
                                          assessmentId: _selectedAssessment!.id,
                                          studentId: student.id,
                                          score: score,
                                        );
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(content: Text('Nota de ${student.name} guardada!'), backgroundColor: AppColors.accent),
                                          );
                                        }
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

  void _showAddAssessmentDialog(BuildContext context, LocalDatabase db, String classSubjectId) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nova Avaliação'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Nome (Ex: ACS 1, Exame)', border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                final repo = GradeRepository(db);
                await repo.addAssessment(
                  schoolId: _selectedClass!.schoolId,
                  classSubjectId: classSubjectId,
                  name: controller.text,
                );
                if (ctx.mounted) Navigator.of(ctx).pop();
              }
            },
            child: const Text('Criar'),
          ),
        ],
      ),
    );
  }
}