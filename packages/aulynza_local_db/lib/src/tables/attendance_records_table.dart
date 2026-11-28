import 'package:drift/drift.dart';

class AttendanceRecords extends Table {
  TextColumn get id => text()();
  TextColumn get schoolId => text()();
  TextColumn get studentId => text()();
  TextColumn get classId => text()();
  DateTimeColumn get date => dateTime()(); // Data do registo (apenas o dia conta)
  TextColumn get status => text()(); // 'present', 'absent', 'justified'
  TextColumn get justification => text().nullable()();
  
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}