import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aulynza_ui/aulynza_ui.dart';
import 'package:aulynza_desktop/l10n/app_localizations.dart';
import 'package:aulynza_local_db/aulynza_local_db.dart';
import '../../../providers/database_provider.dart';
import '../../subjects/data/subject_repository.dart';
import '../../teachers/data/teacher_repository.dart';
import '../data/class_subject_repository.dart';

class ManageCurriculumDialog extends ConsumerStatefulWidget {
  final String schoolId;
  final SchoolClassData schoolClass;

  const ManageCurriculumDialog({super.key, required this.schoolId, required this.schoolClass});

  @override
  ConsumerState<ManageCurriculumDialog> createState() => _ManageCurriculumDialogState();
}

class _ManageCurriculumDialogState extends ConsumerState<ManageCurriculumDialog> {
  String? _selectedSubjectId;
  String? _selectedTeacherId;
  bool _isLoading = false;

  Future<void> _addSubject() async {
    if (_selectedSubjectId == null) return;

    setState(() => _isLoading = true);
    try {
      final db = ref.read(databaseProvider);
      final repo = ClassSubjectRepository(db);
      await repo.addSubjectToClass(
        schoolId: widget.schoolId,
        classId: widget.schoolClass.id,
        subjectId: _selectedSubjectId!,
        teacherId: _selectedTeacherId,
      );
      setState(() {
        _selectedSubjectId = null;
        _selectedTeacherId = null;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final db = ref.watch(databaseProvider);
    final subjectRepo = SubjectRepository(db);
    final teacherRepo = TeacherRepository(db);
    final classSubjectRepo = ClassSubjectRepository(db);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AlertDialog(
      title: Text('${l10n.curriculumTitle} - ${widget.schoolClass.name} ${widget.schoolClass.group ?? ''}'),
      content: SizedBox(
        width: 700,
        height: 500,
        child: Column(
          children: [
            // Formulário para adicionar
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF0F172A) : AppColors.background,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: StreamBuilder<List<({Subject subject, Teacher? teacher})>>(
                      stream: subjectRepo.watchAllSubjects(),
                      builder: (context, snapshot) {
                        final subjects = snapshot.data ?? [];
                        return DropdownButtonFormField<String>(
                          initialValue: _selectedSubjectId,
                          decoration: InputDecoration(labelText: l10n.subjectName, isDense: true, border: const OutlineInputBorder()),
                          items: subjects.map((s) => DropdownMenuItem(value: s.subject.id, child: Text(s.subject.name))).toList(),
                          onChanged: (v) => setState(() => _selectedSubjectId = v),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: StreamBuilder<List<Teacher>>(
                      stream: teacherRepo.watchAllTeachers(),
                      builder: (context, snapshot) {
                        final teachers = snapshot.data ?? [];
                        return DropdownButtonFormField<String>(
                          initialValue: _selectedTeacherId,
                          decoration: InputDecoration(labelText: l10n.assignTeacher, isDense: true, border: const OutlineInputBorder()),
                          items: [
                            const DropdownMenuItem(value: null, child: Text('- Nenhum -')),
                            ...teachers.map((t) => DropdownMenuItem(value: t.id, child: Text(t.name))),
                          ],
                          onChanged: (v) => setState(() => _selectedTeacherId = v),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: _isLoading || _selectedSubjectId == null ? null : _addSubject,
                    child: const Icon(Icons.add),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Lista de Disciplinas da Turma
            Expanded(
              child: StreamBuilder<List<({ClassSubject classSubject, Subject subject, Teacher? teacher})>>(
                stream: classSubjectRepo.watchSubjectsForClass(widget.schoolClass.id),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final records = snapshot.data ?? [];
                  if (records.isEmpty) {
                    return const Center(child: Text('Nenhuma disciplina associada a esta turma.', style: TextStyle(color: AppColors.secondary)));
                  }
                  return ListView.separated(
                    itemCount: records.length,
                    separatorBuilder: (_, __) => Divider(color: isDark ? Colors.white12 : Colors.black12),
                    itemBuilder: (context, index) {
                      final r = records[index];
                      return ListTile(
                        leading: const Icon(Icons.menu_book, color: AppColors.primary),
                        title: Text(r.subject.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(r.teacher?.name ?? 'Sem professor atribuído'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: AppColors.error),
                          onPressed: () async {
                            await classSubjectRepo.removeSubjectFromClass(r.classSubject.id);
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.close)),
      ],
    );
  }
}