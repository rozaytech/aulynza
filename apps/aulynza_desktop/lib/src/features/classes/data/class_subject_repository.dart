import 'package:aulynza_local_db/aulynza_local_db.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

class ClassSubjectRepository {
  final LocalDatabase db;
  final _uuid = const Uuid();

  ClassSubjectRepository(this.db);

  Stream<List<({ClassSubject classSubject, Subject subject, Teacher? teacher})>> watchSubjectsForClass(String classId) {
    final query = db.select(db.classSubjects).join([
      innerJoin(db.subjects, db.subjects.id.equalsExp(db.classSubjects.subjectId)),
      leftOuterJoin(db.teachers, db.teachers.id.equalsExp(db.classSubjects.teacherId)),
    ])
      ..where(db.classSubjects.classId.equals(classId) & db.classSubjects.deletedAt.isNull())
      ..orderBy([OrderingTerm.asc(db.subjects.name)]);

    return query.watch().map((rows) {
      return rows.map((row) {
        return (
          classSubject: row.readTable(db.classSubjects),
          subject: row.readTable(db.subjects),
          teacher: row.readTableOrNull(db.teachers),
        );
      }).toList();
    });
  }

  Future<void> addSubjectToClass({
    required String schoolId,
    required String classId,
    required String subjectId,
    String? teacherId,
  }) async {
    final now = DateTime.now();
    await db.into(db.classSubjects).insert(
      ClassSubjectsCompanion.insert(
        id: _uuid.v4(),
        schoolId: schoolId,
        classId: classId,
        subjectId: subjectId,
        teacherId: Value(teacherId),
        createdAt: now,
      ),
    );
  }

  Future<void> removeSubjectFromClass(String id) async {
    await (db.update(db.classSubjects)..where((t) => t.id.equals(id))).write(
      ClassSubjectsCompanion(deletedAt: Value(DateTime.now())),
    );
  }
}