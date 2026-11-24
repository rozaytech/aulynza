import 'package:drift/drift.dart';

class Students extends Table {
  TextColumn get id => text()();
  TextColumn get schoolId => text()();
  TextColumn get name => text().withLength(min: 1, max: 255)();
  DateTimeColumn get birthDate => dateTime().nullable()();
  TextColumn get gender => text().nullable()();
  TextColumn get guardianName => text().nullable()();
  TextColumn get guardianPhone => text().nullable()();
  
  // Novos campos escolares
  TextColumn get academicYear => text()(); // Ex: "2024"
  TextColumn get className => text().nullable()(); // Ex: "10ª Classe"
  TextColumn get classGroup => text().nullable()(); // Ex: "A"
  DateTimeColumn get enrollmentDate => dateTime()(); // Data de Matrícula
  
  TextColumn get status => text().withDefault(const Constant('active'))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}