import 'package:drift/drift.dart';

class SchoolClasses extends Table {
  TextColumn get id => text()();
  TextColumn get schoolId => text()();
  TextColumn get name => text()(); // Ex: "10ª Classe"
  TextColumn get group => text().nullable()(); // Ex: "A"
  TextColumn get teacherId => text().nullable()(); // Diretor de turma
  
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}