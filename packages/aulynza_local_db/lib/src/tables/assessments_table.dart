import 'package:drift/drift.dart';

class Assessments extends Table {
  TextColumn get id => text()();
  TextColumn get schoolId => text()();
  TextColumn get classSubjectId => text()(); // FK para ClassSubjects
  TextColumn get name => text()(); // Ex: ACS 1, Exame Final
  RealColumn get maxScore => real().withDefault(const Constant(20.0))();
  
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}