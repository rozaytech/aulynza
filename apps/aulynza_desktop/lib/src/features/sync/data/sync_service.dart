import 'package:aulynza_local_db/aulynza_local_db.dart';
import 'package:aulynza_api_client/aulynza_api_client.dart';
import 'package:drift/drift.dart';

class SyncService {
  final LocalDatabase db;
  final ApiClient apiClient;

  SyncService(this.db, this.apiClient);

  Future<void> syncAll() async {
    await _syncStudents();
    await _syncGrades();
    await _syncAttendance();
    await _syncPayments();
  }

  Future<void> _syncStudents() async {
    final query = db.select(db.students).join([
      leftOuterJoin(db.studentGuardians, db.studentGuardians.studentId.equalsExp(db.students.id)),
      leftOuterJoin(db.guardians, db.guardians.id.equalsExp(db.studentGuardians.guardianId)),
      leftOuterJoin(db.schoolClass, db.schoolClass.id.equalsExp(db.students.classId)),
    ])
      ..where(db.students.deletedAt.isNull());

    final rows = await query.get();
    
    final studentsData = rows.map((row) {
      final s = row.readTable(db.students);
      final g = row.readTableOrNull(db.guardians);
      final c = row.readTableOrNull(db.schoolClass);

      return {
        'id': s.id,
        'name': s.name,
        'class_name': c != null ? "${c.name} ${c.group ?? ''}".trim() : 'Sem Turma',
        'guardian_name': g?.name ?? 'Sem Encarregado',
        'guardian_email': g?.email ?? 'sem_email_${s.id}@aulynza.com', // Fallback se não tiver email
      };
    }).toList();

    if (studentsData.isNotEmpty) {
      await apiClient.syncStudents(studentsData);
    }
  }

  Future<void> _syncGrades() async {
    final grades = await (db.select(db.grades)).get();
    
    final gradesData = grades.map((g) {
      return {
        'student_id': g.studentId,
        'subject': 'Geral', // Simplificado para V1
        'score': g.score ?? 0.0,
      };
    }).toList();

    if (gradesData.isNotEmpty) {
      await apiClient.syncGrades(gradesData);
    }
  }

  Future<void> _syncAttendance() async {
    final records = await (db.select(db.attendanceRecords)).get();
    
    final attendanceData = records.map((a) {
      return {
        'student_id': a.studentId,
        'status': a.status,
        'date': a.date.toIso8601String(),
      };
    }).toList();

    if (attendanceData.isNotEmpty) {
      await apiClient.syncAttendance(attendanceData);
    }
  }

  Future<void> _syncPayments() async {
    final payments = await (db.select(db.payments)).get();
    
    final paymentsData = payments.map((p) {
      return {
        'student_id': p.studentId,
        // A tabela Payment não tem "description", usa-se o número do recibo como descrição
        'description': 'Pagamento (Recibo: ${p.receiptNumber})', 
        'amount': p.amountCents / 100,
        'status': 'Pago',
        'date': p.paymentDate.toIso8601String(),
      };
    }).toList();

    if (paymentsData.isNotEmpty) {
      await apiClient.syncPayments(paymentsData);
    }
  }
}