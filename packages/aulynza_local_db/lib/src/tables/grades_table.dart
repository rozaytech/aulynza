import 'package:drift/drift.dart';

class Grades extends Table {
  TextColumn get id => text()();
  TextColumn get schoolId => text()();
  TextColumn get assessmentId => text()(); // FK para Assessments
  TextColumn get studentId => text()(); // FK para Students
  RealColumn get score => real().nullable()(); // Nota do aluno
  
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}