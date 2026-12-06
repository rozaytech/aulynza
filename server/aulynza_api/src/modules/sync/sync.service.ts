import { sql } from '../../db.js';

export class SyncService {
  async syncStudents(students: any[]) {
    await sql.begin(async (sql) => {
      // Limpar dados antigos para garantir que o Portal reflete o Desktop
      await sql`DELETE FROM payments`;
      await sql`DELETE FROM attendance`;
      await sql`DELETE FROM grades`;
      await sql`DELETE FROM students`;

      for (const s of students) {
        let userId = null;
        if (s.guardian_email) {
          const [existingUser] = await sql`SELECT id FROM users WHERE email = ${s.guardian_email}`;
          if (existingUser) {
            userId = existingUser.id;
          } else {
            const [newUser] = await sql`
              INSERT INTO users (name, email, role) 
              VALUES (${s.guardian_name}, ${s.guardian_email}, 'guardian') 
              RETURNING id
            `;
            userId = newUser.id;
          }
        }

        await sql`
          INSERT INTO students (id, user_id, name, class_name) 
          VALUES (${s.id}, ${userId}, ${s.name}, ${s.class_name})
        `;
      }
    });
    return { success: true, count: students.length };
  }

  async syncGrades(grades: any[]) {
    for (const g of grades) {
      await sql`
        INSERT INTO grades (student_id, subject, score)
        VALUES (${g.student_id}, ${g.subject}, ${g.score})
      `;
    }
    return { success: true, count: grades.length };
  }

  async syncAttendance(attendance: any[]) {
    for (const a of attendance) {
      await sql`
        INSERT INTO attendance (student_id, status, date)
        VALUES (${a.student_id}, ${a.status}, ${a.date})
      `;
    }
    return { success: true, count: attendance.length };
  }

  async syncPayments(payments: any[]) {
    for (const p of payments) {
      await sql`
        INSERT INTO payments (student_id, description, amount, status, date)
        VALUES (${p.student_id}, ${p.description}, ${p.amount}, ${p.status}, ${p.date})
      `;
    }
    return { success: true, count: payments.length };
  }
}