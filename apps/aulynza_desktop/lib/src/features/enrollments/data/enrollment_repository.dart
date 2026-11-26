import 'package:aulynza_local_db/aulynza_local_db.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

class EnrollmentRepository {
  final LocalDatabase db;
  final _uuid = const Uuid();

  EnrollmentRepository(this.db);

  Future<String> _generateEnrollmentNumber(String academicYear) async {
    final count = await db.select(db.enrollments).get();
    final seq = (count.length + 1).toString().padLeft(4, '0');
    return 'MAT-$academicYear-$seq';
  }

  Stream<List<({Enrollment enrollment, Student student})>> watchAllEnrollments() {
    final query = db.select(db.enrollments).join([
      innerJoin(db.students, db.students.id.equalsExp(db.enrollments.studentId))
    ])
      ..where(db.enrollments.deletedAt.isNull())
      ..orderBy([OrderingTerm.desc(db.enrollments.createdAt)]);

    return query.watch().map((rows) {
      return rows.map((row) {
        return (
          enrollment: row.readTable(db.enrollments),
          student: row.readTable(db.students),
        );
      }).toList();
    });
  }

  Future<void> addEnrollment({
    required String schoolId,
    required String studentId,
    required String academicYear,
    required String className,
    String? classGroup,
    required DateTime enrollmentDate,
  }) async {
    final now = DateTime.now();
    final enrollmentNumber = await _generateEnrollmentNumber(academicYear);

    await db.into(db.enrollments).insert(
          EnrollmentsCompanion.insert(
            id: _uuid.v4(),
            schoolId: schoolId,
            studentId: studentId,
            academicYear: academicYear,
            className: className,
            classGroup: Value(classGroup),
            enrollmentNumber: enrollmentNumber,
            enrollmentDate: enrollmentDate,
            createdAt: now,
          ),
        );
  }

  Future<void> deleteEnrollment(String id) async {
    await (db.update(db.enrollments)..where((t) => t.id.equals(id))).write(
      EnrollmentsCompanion(deletedAt: Value(DateTime.now())),
    );
  }
}