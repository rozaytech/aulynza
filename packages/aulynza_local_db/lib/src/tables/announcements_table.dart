import 'package:drift/drift.dart';

class Announcements extends Table {
  TextColumn get id => text()();
  TextColumn get title => text().withLength(min: 1, max: 255)();
  TextColumn get content => text()();
  TextColumn get authorName => text()();
  TextColumn get filePath => text().nullable()();
  TextColumn get fileType => text().nullable()(); // 'image', 'pdf'
  DateTimeColumn get publishedAt => dateTime()();
  DateTimeColumn get syncedAt => dateTime().nullable()(); // Data de envio para a API
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}