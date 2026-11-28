import 'package:aulynza_local_db/aulynza_local_db.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

class GradeRepository {
  final LocalDatabase db;
  final _uuid = const Uuid();

  GradeRepository(this.db);

  // Avaliações
  Stream<List<Assessment>> watchAssessmentsForClassSubject(String classSubjectId) {
    return (db.select(db.assessments)
          ..where((t) => t.classSubjectId.equals(classSubjectId) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
      .watch();
  }

  Future<void> addAssessment({
    required String schoolId,
    required String classSubjectId,
    required String name,
    double maxScore = 20.0,
  }) async {
    await db.into(db.assessments).insert(
      AssessmentsCompanion.insert(
        id: _uuid.v4(),
        schoolId: schoolId,
        classSubjectId: classSubjectId,
        name: name,
        maxScore: Value(maxScore),
        createdAt: DateTime.now(),
      ),
    );
  }

  // Notas
  Future<void> saveGrade({
    required String schoolId,
    required String assessmentId,
    required String studentId,
    required double? score,
  }) async {
    final existing = await (db.select(db.grades)
          ..where((t) => t.assessmentId.equals(assessmentId) & t.studentId.equals(studentId)))
        .getSingleOrNull();

    if (existing != null) {
      await (db.update(db.grades)..where((t) => t.id.equals(existing.id))).write(
        GradesCompanion(
          score: Value(score),
          updatedAt: Value(DateTime.now()),
        ),
      );
    } else {
      await db.into(db.grades).insert(
        GradesCompanion.insert(
          id: _uuid.v4(),
          schoolId: schoolId,
          assessmentId: assessmentId,
          studentId: studentId,
          score: Value(score),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );
    }
  }

  Future<Grade?> getGrade(String assessmentId, String studentId) async {
    return await (db.select(db.grades)
          ..where((t) => t.assessmentId.equals(assessmentId) & t.studentId.equals(studentId)))
        .getSingleOrNull();
  }
}