import 'package:aulynza_local_db/aulynza_local_db.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

class GuardianRepository {
  final LocalDatabase db;
  final _uuid = const Uuid();

  GuardianRepository(this.db);

  Stream<List<Guardian>> watchAllGuardians() {
    return (db.select(db.guardians)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
      .watch();
  }

  Future<void> addGuardian({
    required String schoolId,
    required String name,
    String? phone,
    String? email,
    String? profession,
    String? address,
  }) async {
    final now = DateTime.now();
    await db.into(db.guardians).insert(
          GuardiansCompanion.insert(
            id: _uuid.v4(),
            schoolId: schoolId,
            name: name,
            phone: Value(phone),
            email: Value(email),
            profession: Value(profession),
            address: Value(address),
            createdAt: now,
            updatedAt: now,
          ),
        );
  }

  Future<void> updateGuardian({
    required String id,
    required String name,
    String? phone,
    String? email,
    String? profession,
    String? address,
  }) async {
    await (db.update(db.guardians)..where((t) => t.id.equals(id))).write(
      GuardiansCompanion(
        name: Value(name),
        phone: Value(phone),
        email: Value(email),
        profession: Value(profession),
        address: Value(address),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> deleteGuardian(String id) async {
    await (db.update(db.guardians)..where((t) => t.id.equals(id))).write(
      GuardiansCompanion(deletedAt: Value(DateTime.now())),
    );
  }
}