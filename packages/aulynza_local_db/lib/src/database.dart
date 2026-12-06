import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'tables/app_meta_table.dart';
import 'tables/schools_table.dart';
import 'tables/students_table.dart';
import 'tables/payments_table.dart';
import 'tables/guardians_table.dart';
import 'tables/student_guardians_table.dart';
import 'tables/enrollments_table.dart';
import 'tables/teachers_table.dart';
import 'tables/school_classes_table.dart';
import 'tables/subjects_table.dart';
import 'tables/class_subjects_table.dart';
import 'tables/assessments_table.dart';
import 'tables/grades_table.dart';
import 'tables/attendance_records_table.dart';
import 'tables/student_charges_table.dart';
import 'tables/announcements_table.dart';

part 'database.g.dart';

@DriftDatabase(tables: [
  AppMeta, Schools, Students, Payments, Guardians, StudentGuardians, 
  Enrollments, Teachers, SchoolClass, Subjects, ClassSubjects, 
  Assessments, Grades, AttendanceRecords, StudentCharges, Announcements
])
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 18;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          for (var table in allTables) {
            await m.deleteTable(table.actualTableName);
          }
          await m.createAll();
        },
      );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'aulynza_desk.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}