import 'package:drift/drift.dart';

class Enrollments extends Table {
  TextColumn get id => text()();
  TextColumn get schoolId => text()();
  TextColumn get studentId => text()();
  TextColumn get enrollmentNumber => text()(); // Ex: MAT-2026-0001
  
  TextColumn get academicYear => text()(); 
  TextColumn get className => text()(); 
  TextColumn get classGroup => text().nullable()(); 
  
  DateTimeColumn get enrollmentDate => dateTime()();
  TextColumn get status => text().withDefault(const Constant('active'))();
  
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}