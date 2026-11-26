import 'package:aulynza_local_db/aulynza_local_db.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

class TeacherRepository {
  final LocalDatabase db;
  final _uuid = const Uuid();

  TeacherRepository(this.db);

  Stream<List<Teacher>> watchAllTeachers() {
    return (db.select(db.teachers)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
      .watch();
  }

  Future<void> addTeacher({
    required String schoolId,
    required String name,
    String? phone,
    String? email,
    String? subject,
  }) async {
    final now = DateTime.now();
    await db.into(db.teachers).insert(
      TeachersCompanion.insert(
        id: _uuid.v4(),
        schoolId: schoolId,
        name: name,
        phone: Value(phone),
        email: Value(email),
        subject: Value(subject),
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  Future<void> updateTeacher({
    required String id,
    required String name,
    String? phone,
    String? email,
    String? subject,
  }) async {
    await (db.update(db.teachers)..where((t) => t.id.equals(id))).write(
      TeachersCompanion(
        name: Value(name),
        phone: Value(phone),
        email: Value(email),
        subject: Value(subject),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> deleteTeacher(String id) async {
    await (db.update(db.teachers)..where((t) => t.id.equals(id))).write(
      TeachersCompanion(deletedAt: Value(DateTime.now())),
    );
  }
}