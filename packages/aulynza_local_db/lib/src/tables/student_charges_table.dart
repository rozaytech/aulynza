import 'package:drift/drift.dart';

class StudentCharges extends Table {
  TextColumn get id => text()();
  TextColumn get schoolId => text()();
  TextColumn get studentId => text()();
  TextColumn get description => text()(); // Ex: "Propina de Outubro"
  IntColumn get amountCents => integer()();
  TextColumn get status => text().withDefault(const Constant('pending'))(); // 'pending', 'paid'
  
  DateTimeColumn get dueDate => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}