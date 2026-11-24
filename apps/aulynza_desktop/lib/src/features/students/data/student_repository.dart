import 'package:aulynza_local_db/aulynza_local_db.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

class StudentRepository {
  final LocalDatabase db;
  final _uuid = const Uuid();

  StudentRepository(this.db);

  Stream<List<Student>> watchAllStudents() {
    return (db.select(db.students)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
      .watch();
  }

  Future<void> addStudent({
    required String schoolId,
    required String name,
    DateTime? birthDate,
    String? gender,
    String? guardianName,
    String? guardianPhone,
    required String academicYear,
    String? className,
    String? classGroup,
    required DateTime enrollmentDate,
  }) async {
    final now = DateTime.now();
    await db.into(db.students).insert(
          StudentsCompanion.insert(
            id: _uuid.v4(),
            schoolId: schoolId,
            name: name,
            birthDate: Value(birthDate),
            gender: Value(gender),
            guardianName: Value(guardianName),
            guardianPhone: Value(guardianPhone),
            academicYear: academicYear,
            className: Value(className),
            classGroup: Value(classGroup),
            enrollmentDate: enrollmentDate,
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  Future<void> updateStudent({
    required String id,
    required String name,
    DateTime? birthDate,
    String? gender,
    String? guardianName,
    String? guardianPhone,
    required String academicYear,
    String? className,
    String? classGroup,
  }) async {
    await (db.update(db.students)..where((t) => t.id.equals(id))).write(
      StudentsCompanion(
        name: Value(name),
        birthDate: Value(birthDate),
        gender: Value(gender),
        guardianName: Value(guardianName),
        guardianPhone: Value(guardianPhone),
        academicYear: Value(academicYear),
        className: Value(className),
        classGroup: Value(classGroup),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> deleteStudent(String id) async {
    await (db.update(db.students)..where((t) => t.id.equals(id))).write(
      StudentsCompanion(
        deletedAt: Value(DateTime.now()),
      ),
    );
  }
}