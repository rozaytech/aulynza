import 'package:drift/drift.dart';

class StudentGuardians extends Table {
  TextColumn get id => text()();
  TextColumn get schoolId => text()();
  TextColumn get studentId => text()();
  TextColumn get guardianId => text()();
  TextColumn get relationship => text().nullable()(); // Ex: Pai, Mãe, Tio
  BoolColumn get isPrimary => boolean().withDefault(const Constant(false))();
  
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}