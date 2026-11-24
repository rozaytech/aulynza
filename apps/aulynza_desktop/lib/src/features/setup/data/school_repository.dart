import 'package:aulynza_local_db/aulynza_local_db.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

class SchoolRepository {
  final LocalDatabase db;
  final _uuid = const Uuid();

  SchoolRepository(this.db);

  Future<bool> hasSchool() async {
    final school = await getSchool();
    return school != null;
  }

  Future<void> createSchool(String name, String code) async {
    final now = DateTime.now();
    await db.into(db.schools).insert(
      SchoolsCompanion.insert(
        id: _uuid.v4(),
        name: name,
        code: Value(code),
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  Future<School?> getSchool() async {
    final query = db.select(db.schools)..limit(1);
    return await query.getSingleOrNull();
  }
}