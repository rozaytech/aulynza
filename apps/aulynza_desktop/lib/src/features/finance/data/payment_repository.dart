import 'package:aulynza_local_db/aulynza_local_db.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

class PaymentRepository {
  final LocalDatabase db;
  final _uuid = const Uuid();

  PaymentRepository(this.db);

  String _generateReceiptNumber() {
    final year = DateTime.now().year;
    final random = DateTime.now().millisecondsSinceEpoch.toString().substring(7);
    return 'REC-$year-$random';
  }

  Future<String> registerPayment({
    required String schoolId,
    required String studentId,
    required int amountCents,
    required String paymentMethod,
    String? reference,
  }) async {
    final receiptNumber = _generateReceiptNumber();
    final now = DateTime.now();

    await db.into(db.payments).insert(
      PaymentsCompanion.insert(
        id: _uuid.v4(),
        schoolId: schoolId,
        studentId: studentId,
        amountCents: amountCents,
        paymentDate: now,
        paymentMethod: paymentMethod,
        reference: Value(reference),
        receiptNumber: receiptNumber,
        createdAt: now,
      ),
    );

    return receiptNumber;
  }

  Stream<int> watchCurrentMonthRevenue() {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

    final query = db.select(db.payments)
      ..where((t) => t.deletedAt.isNull())
      ..where((t) => t.paymentDate.isBetweenValues(startOfMonth, endOfMonth));

    return query.watch().map((rows) {
      return rows.fold<int>(0, (sum, row) => sum + row.amountCents);
    });
  }

  Stream<List<({Payment payment, Student student, Enrollment? enrollment})>> watchAllPaymentsWithStudent() {
    final query = db.select(db.payments).join([
      innerJoin(db.students, db.students.id.equalsExp(db.payments.studentId)),
      leftOuterJoin(
        db.enrollments,
        db.enrollments.studentId.equalsExp(db.students.id) & db.enrollments.deletedAt.isNull(),
      ),
    ])
      ..where(db.payments.deletedAt.isNull())
      ..orderBy([OrderingTerm.desc(db.payments.paymentDate)]);

    return query.watch().map((rows) {
      return rows.map((row) {
        return (
          payment: row.readTable(db.payments),
          student: row.readTable(db.students),
          enrollment: row.readTableOrNull(db.enrollments),
        );
      }).toList();
    });
  }

  Stream<int> watchTotalRevenue() {
    final query = db.select(db.payments)
      ..where((t) => t.deletedAt.isNull());

    return query.watch().map((rows) {
      return rows.fold<int>(0, (sum, row) => sum + row.amountCents);
    });
  }
}