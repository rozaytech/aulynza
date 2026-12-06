import { FastifyInstance } from 'fastify';
import { sql } from '../../db.js';
import bcrypt from 'bcryptjs';

export async function syncRoutes(app: FastifyInstance) {
  // Sync individual (já existente)
  app.post('/guardian', async (request, reply) => {
    const { name, email, phone, studentName, className } = request.body as any;
    try {
      const [existing] = await sql`SELECT id FROM users WHERE email = ${email}`;
      if (existing) return reply.status(400).send({ message: 'Email já registado.' });

      const hash = await bcrypt.hash('Aulynza2026', 10);
      const [user] = await sql`
        INSERT INTO users (name, email, password_hash, role, must_change_password)
        VALUES (${name}, ${email}, ${hash}, 'guardian', true) RETURNING id
      `;
      await sql`INSERT INTO students (user_id, name, class_name) VALUES (${user.id}, ${studentName}, ${className})`;
      return { success: true, email, defaultPassword: 'Aulynza2026' };
    } catch (error) {
      return reply.status(500).send({ message: 'Erro ao sincronizar.' });
    }
  });

  // NOVO: Sync em lote (Bulk)
  app.post('/guardians/bulk', async (request, reply) => {
    const { guardians } = request.body as any; // Array de { name, email, phone, studentName, className }
    
    try {
      let successCount = 0;
      const hash = await bcrypt.hash('Aulynza2026', 10);

      for (const g of guardians) {
        const [existing] = await sql`SELECT id FROM users WHERE email = ${g.email}`;
        if (!existing) {
          const [user] = await sql`
            INSERT INTO users (name, email, password_hash, role, must_change_password)
            VALUES (${g.name}, ${g.email}, ${hash}, 'guardian', true) RETURNING id
          `;
          await sql`INSERT INTO students (user_id, name, class_name) VALUES (${user.id}, ${g.studentName}, ${g.className})`;
          successCount++;
        }
      }
      return { success: true, count: successCount, message: `${successCount} acessos criados.` };
    } catch (error) {
      return reply.status(500).send({ message: 'Erro ao sincronizar em lote.' });
    }
  });
}