import { sql } from '../../db.js';

export class PortalService {
  async getDashboardData(userId: string) {
    const [student] = await sql`SELECT id, name, class_name FROM students WHERE user_id = ${userId}`;
    if (!student) return { student: null, averageGrade: 0, attendanceRate: 0 };

    const [gradeResult] = await sql`SELECT COALESCE(AVG(score), 0) as average FROM grades WHERE student_id = ${student.id}`;
    const [attendanceResult] = await sql`
      SELECT COUNT(*) as total, COUNT(*) FILTER (WHERE status = 'present') as present 
      FROM attendance WHERE student_id = ${student.id}
    `;

    const total = Number(attendanceResult.total);
    const present = Number(attendanceResult.present);
    const rate = total > 0 ? (present / total) * 100 : 100;

    return {
      student,
      averageGrade: Number(gradeResult.average).toFixed(2),
      attendanceRate: Math.round(rate),
    };
  }

  async getStudentGrades(userId: string) {
    const [student] = await sql`SELECT id FROM students WHERE user_id = ${userId}`;
    if (!student) return [];
    return await sql`SELECT subject, score, created_at FROM grades WHERE student_id = ${student.id} ORDER BY subject ASC`;
  }

  async getStudentAttendance(userId: string) {
    const [student] = await sql`SELECT id FROM students WHERE user_id = ${userId}`;
    if (!student) return [];
    return await sql`SELECT status, date FROM attendance WHERE student_id = ${student.id} ORDER BY date DESC`;
  }

  async getStudentFinance(userId: string) {
    const [student] = await sql`SELECT id FROM students WHERE user_id = ${userId}`;
    if (!student) return [];
    return await sql`SELECT description, amount, status, date FROM payments WHERE student_id = ${student.id} ORDER BY date DESC`;
  }

  async getAnnouncements() {
    // Garantir que as colunas existem (se o script fix_all.js falhou, isto previne erro)
    return await sql`SELECT id, title, content, file_path, file_type, date FROM announcements ORDER BY date DESC`;
  }

  async createAnnouncement(title: string, content: string, authorName: string, filePath: string | null, fileType: string | null) {
    await sql`
      INSERT INTO announcements (title, content, file_path, file_type)
      VALUES (${title}, ${content}, ${filePath}, ${fileType})
    `;
    return { success: true };
  }
}