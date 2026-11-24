import 'package:drift/drift.dart';

class Payments extends Table {
  TextColumn get id => text()();
  TextColumn get schoolId => text()();
  TextColumn get studentId => text()();
  IntColumn get amountCents => integer()(); // Valor em centavos (ex: 150050 = 1500.50 MT)
  DateTimeColumn get paymentDate => dateTime()();
  TextColumn get paymentMethod => text()(); // 'cash', 'mpesa', 'transfer'
  TextColumn get reference => text().nullable()(); // Ex: ID da transação M-Pesa
  TextColumn get receiptNumber => text()(); // Ex: REC-2024-0001
  
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}