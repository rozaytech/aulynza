import 'package:drift/drift.dart';

class Schools extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().withLength(min: 1, max: 255)();
  TextColumn get code => text().withLength(min: 1, max: 50).nullable()();
  TextColumn get nuit => text().nullable()();
  TextColumn get address => text().nullable()();
  TextColumn get phone => text().nullable()();
  TextColumn get email => text().nullable()();
  TextColumn get logoPath => text().nullable()();
  
  // Parâmetros Académicos
  TextColumn get currentAcademicYear => text().nullable()();
  TextColumn get currentTerm => text().nullable()(); // Ex: "1º Trimestre", "2º Semestre"

  // Parâmetros Financeiros
  IntColumn get defaultTuitionCents => integer().withDefault(const Constant(0))(); // Guardado em centavos

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}