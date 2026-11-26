import 'package:aulynza_local_db/aulynza_local_db.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

class StudentRepository {
  final LocalDatabase db;
  final _uuid = const Uuid();

  StudentRepository(this.db);

  Stream<List<({Student student, Guardian? guardian, SchoolClass? schoolClass})>> watchAllStudentsWithGuardians() {
    final query = db.select(db.students).join([
      leftOuterJoin(
        db.studentGuardians,
        db.studentGuardians.studentId.equalsExp(db.students.id) &
            db.studentGuardians.isPrimary.equals(true),
      ),
      leftOuterJoin(
        db.guardians,
        db.guardians.id.equalsExp(db.studentGuardians.guardianId),
      ),
      leftOuterJoin(
        db.schoolClasses,
        db.schoolClasses.id.equalsExp(db.students.classId),
      ),
    ])
      ..where(db.students.deletedAt.isNull())
      ..orderBy([OrderingTerm.desc(db.students.createdAt)]);

    return query.watch().map((rows) {
      return rows.map((row) {
        return (
          student: row.readTable(db.students),
          guardian: row.readTableOrNull(db.guardians),
          schoolClass: row.readTableOrNull(db.schoolClasses),
        );
      }).toList();
    });
  }

  Future<void> addStudent({
    required String schoolId,
    required String name,
    DateTime? birthDate,
    String? gender,
    required String academicYear,
    String? classId,
    required DateTime enrollmentDate,
    String? guardianId,
  }) async {
    final now = DateTime.now();
    final studentId = _uuid.v4();

    await db.transaction(() async {
      await db.into(db.students).insert(
            StudentsCompanion.insert(
              id: studentId,
              schoolId: schoolId,
              name: name,
              birthDate: Value(birthDate),
              gender: Value(gender),
              academicYear: academicYear,
              classId: Value(classId),
              enrollmentDate: enrollmentDate,
              createdAt: now,
              updatedAt: now,
            ),
          );

      if (guardianId != null) {
        await db.into(db.studentGuardians).insert(
              StudentGuardiansCompanion.insert(
                id: _uuid.v4(),
                schoolId: schoolId,
                studentId: studentId,
                guardianId: guardianId,
                isPrimary: const Value(true),
                createdAt: now,
              ),
            );
      }
    });
  }

  Future<void> updateStudent({
    required String schoolId,
    required String id,
    required String name,
    DateTime? birthDate,
    String? gender,
    required String academicYear,
    String? classId,
    String? guardianId,
  }) async {
    await db.transaction(() async {
      await (db.update(db.students)..where((t) => t.id.equals(id))).write(
        StudentsCompanion(
          name: Value(name),
          birthDate: Value(birthDate),
          gender: Value(gender),
          academicYear: Value(academicYear),
          classId: Value(classId),
          updatedAt: Value(DateTime.now()),
        ),
      );

      await (db.delete(db.studentGuardians)..where((t) => t.studentId.equals(id))).go();
      
      if (guardianId != null) {
        await db.into(db.studentGuardians).insert(
          StudentGuardiansCompanion.insert(
            id: _uuid.v4(),
            schoolId: schoolId,
            studentId: id,
            guardianId: guardianId,
            isPrimary: const Value(true),
            createdAt: DateTime.now(),
          ),
        );
      }
    });
  }

  Future<void> deleteStudent(String id) async {
    await (db.update(db.students)..where((t) => t.id.equals(id))).write(
      StudentsCompanion(deletedAt: Value(DateTime.now())),
    );
  }
}