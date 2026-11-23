import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'tables/app_meta_table.dart';
import 'tables/schools_table.dart';

part 'database.g.dart';

@DriftDatabase(tables: [AppMeta, Schools])
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'edunexa_desk.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}