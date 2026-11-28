import 'package:aulynza_local_db/aulynza_local_db.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

class SubjectRepository {
  final LocalDatabase db;
  final _uuid = const Uuid();

  SubjectRepository(this.db);

  Stream<List<({Subject subject, Teacher? teacher})>> watchAllSubjects() {
    final query = db.select(db.subjects).join([
      leftOuterJoin(db.teachers, db.teachers.id.equalsExp(db.subjects.teacherId))
    ])
      ..where(db.subjects.deletedAt.isNull())
      ..orderBy([OrderingTerm.asc(db.subjects.name)]);

    return query.watch().map((rows) {
      return rows.map((row) {
        return (
          subject: row.readTable(db.subjects),
          teacher: row.readTableOrNull(db.teachers),
        );
      }).toList();
    });
  }

  Future<void> addSubject({
    required String schoolId,
    required String name,
    String? code,
    String? teacherId,
  }) async {
    final now = DateTime.now();
    await db.into(db.subjects).insert(
      SubjectsCompanion.insert(
        id: _uuid.v4(),
        schoolId: schoolId,
        name: name,
        code: Value(code),
        teacherId: Value(teacherId),
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  Future<void> updateSubject({
    required String id,
    required String name,
    String? code,
    String? teacherId,
  }) async {
    await (db.update(db.subjects)..where((t) => t.id.equals(id))).write(
      SubjectsCompanion(
        name: Value(name),
        code: Value(code),
        teacherId: Value(teacherId),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> deleteSubject(String id) async {
    await (db.update(db.subjects)..where((t) => t.id.equals(id))).write(
      SubjectsCompanion(deletedAt: Value(DateTime.now())),
    );
  }
}