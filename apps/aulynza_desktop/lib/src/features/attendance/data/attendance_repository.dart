import 'package:aulynza_local_db/aulynza_local_db.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

class AttendanceRepository {
  final LocalDatabase db;
  final _uuid = const Uuid();

  AttendanceRepository(this.db);

  Future<void> saveAttendance({
    required String schoolId,
    required String studentId,
    required String classId,
    required DateTime date,
    required String status,
    String? justification,
  }) async {
    final normalizedDate = DateTime(date.year, date.month, date.day);
    
    final existing = await (db.select(db.attendanceRecords)
          ..where((t) => 
              t.studentId.equals(studentId) & 
              t.classId.equals(classId) & 
              t.date.equals(normalizedDate)))
        .getSingleOrNull();

    if (existing != null) {
      await (db.update(db.attendanceRecords)..where((t) => t.id.equals(existing.id))).write(
        AttendanceRecordsCompanion(
          status: Value(status),
          justification: Value(justification),
          updatedAt: Value(DateTime.now()),
        ),
      );
    } else {
      await db.into(db.attendanceRecords).insert(
        AttendanceRecordsCompanion.insert(
          id: _uuid.v4(),
          schoolId: schoolId,
          studentId: studentId,
          classId: classId,
          date: normalizedDate,
          status: status,
          justification: Value(justification),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );
    }
  }

  Future<Map<String, AttendanceRecord>> getAttendanceForDate(String classId, DateTime date) async {
    final normalizedDate = DateTime(date.year, date.month, date.day);
    final records = await (db.select(db.attendanceRecords)
          ..where((t) => t.classId.equals(classId) & t.date.equals(normalizedDate)))
        .get();

    return {for (var r in records) r.studentId: r};
  }
}