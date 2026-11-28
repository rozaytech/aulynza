import 'package:drift/drift.dart';

class ClassSubjects extends Table {
  TextColumn get id => text()();
  TextColumn get schoolId => text()();
  TextColumn get classId => text()(); // FK para SchoolClass
  TextColumn get subjectId => text()(); // FK para Subject
  TextColumn get teacherId => text().nullable()(); // Professor que leciona ESTA disciplina NESTA turma
  
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}