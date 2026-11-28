import 'package:drift/drift.dart';

class Subjects extends Table {
  TextColumn get id => text()();
  TextColumn get schoolId => text()();
  TextColumn get name => text().withLength(min: 1, max: 255)();
  TextColumn get code => text().nullable()(); // Ex: MAT, PORT
  TextColumn get teacherId => text().nullable()(); // Professor responsável
  
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}