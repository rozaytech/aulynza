import 'package:aulynza_local_db/aulynza_local_db.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

class ChargeRepository {
  final LocalDatabase db;
  final _uuid = const Uuid();

  ChargeRepository(this.db);

  // Gerar propinas para uma turma inteira
  Future<int> generateChargesForClass({
    required String schoolId,
    required String classId,
    required String description,
    required int amountCents,
    required DateTime dueDate,
  }) async {
    final students = await (db.select(db.students)
          ..where((t) => t.classId.equals(classId) & t.deletedAt.isNull()))
        .get();

    int count = 0;
    final now = DateTime.now();

    await db.batch((batch) {
      for (var student in students) {
        batch.insert(
          db.studentCharges,
          StudentChargesCompanion.insert(
            id: _uuid.v4(),
            schoolId: schoolId,
            studentId: student.id,
            description: description,
            amountCents: amountCents,
            dueDate: dueDate,
            createdAt: now,
          ),
        );
        count++;
      }
    });

    return count;
  }

  // Ver o total em dívida (pendente)
  Stream<int> watchTotalPending() {
    final query = db.select(db.studentCharges)
      ..where((t) => t.status.equals('pending') & t.deletedAt.isNull());
    return query.watch().map((rows) {
      return rows.fold<int>(0, (sum, row) => sum + row.amountCents);
    });
  }

  // Lista de todas as cobranças pendentes com os dados do aluno
  Stream<List<({StudentCharge charge, Student student})>> watchPendingCharges() {
    final query = db.select(db.studentCharges).join([
      innerJoin(db.students, db.students.id.equalsExp(db.studentCharges.studentId))
    ])
      ..where(db.studentCharges.status.equals('pending') & db.studentCharges.deletedAt.isNull())
      ..orderBy([OrderingTerm.desc(db.studentCharges.createdAt)]);

    return query.watch().map((rows) {
      return rows.map((row) {
        return (
          charge: row.readTable(db.studentCharges),
          student: row.readTable(db.students),
        );
      }).toList();
    });
  }
}