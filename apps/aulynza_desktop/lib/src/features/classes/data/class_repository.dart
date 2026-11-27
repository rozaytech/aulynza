import 'package:aulynza_local_db/aulynza_local_db.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

class ClassRepository {
  final LocalDatabase db;
  final _uuid = const Uuid();

  ClassRepository(this.db);

  Stream<List<({SchoolClassData schoolClass, Teacher? teacher})>> watchAllClasses() {
    final query = db.select(db.schoolClass).join([
      leftOuterJoin(db.teachers, db.teachers.id.equalsExp(db.schoolClass.teacherId))
    ])
      ..where(db.schoolClass.deletedAt.isNull())
      ..orderBy([OrderingTerm.asc(db.schoolClass.name)]);

    return query.watch().map((rows) {
      return rows.map((row) {
        return (
          schoolClass: row.readTable(db.schoolClass),
          teacher: row.readTableOrNull(db.teachers),
        );
      }).toList();
    });
  }

  Future<void> addClass({
    required String schoolId,
    required String name,
    String? group,
    String? teacherId,
  }) async {
    final now = DateTime.now();
    await db.into(db.schoolClass).insert(
      SchoolClassCompanion.insert(
        id: _uuid.v4(),
        schoolId: schoolId,
        name: name,
        group: Value(group),
        teacherId: Value(teacherId),
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  Future<void> updateClass({
    required String id,
    required String name,
    String? group,
    String? teacherId,
  }) async {
    await (db.update(db.schoolClass)..where((t) => t.id.equals(id))).write(
      SchoolClassCompanion(
        name: Value(name),
        group: Value(group),
        teacherId: Value(teacherId),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> deleteClass(String id) async {
    await (db.update(db.schoolClass)..where((t) => t.id.equals(id))).write(
      SchoolClassCompanion(deletedAt: Value(DateTime.now())),
    );
  }
}