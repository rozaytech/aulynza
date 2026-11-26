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

  Future<void> createSchool(String name, String code, String schoolType) async {
    final now = DateTime.now();
    await db.into(db.schools).insert(
      SchoolsCompanion.insert(
        id: _uuid.v4(),
        name: name,
        code: Value(code),
        schoolType: Value(schoolType),
        createdAt: now,
        updatedAt: now,
        currentAcademicYear: Value(DateTime.now().year.toString()),
        currentTerm: const Value("1º Trimestre"),
      ),
    );
  }

  Future<School?> getSchool() async {
    final query = db.select(db.schools)..limit(1);
    return await query.getSingleOrNull();
  }

  Future<void> updateSchool({
    required String id,
    required String name,
    String? code,
    String? schoolType,
    String? nuit,
    String? address,
    String? phone,
    String? email,
    String? currentAcademicYear,
    String? currentTerm,
    int? defaultTuitionCents,
  }) async {
    await (db.update(db.schools)..where((t) => t.id.equals(id))).write(
      SchoolsCompanion(
        name: Value(name),
        code: Value(code),
        schoolType: Value(schoolType),
        nuit: Value(nuit),
        address: Value(address),
        phone: Value(phone),
        email: Value(email),
        currentAcademicYear: Value(currentAcademicYear),
        currentTerm: Value(currentTerm),
        defaultTuitionCents: Value(defaultTuitionCents ?? 0),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> updateLogo(String id, String? logoPath) async {
    await (db.update(db.schools)..where((t) => t.id.equals(id))).write(
      SchoolsCompanion(
        logoPath: Value(logoPath),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }
}