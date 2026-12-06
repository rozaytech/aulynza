import postgres from 'postgres';
import dotenv from 'dotenv';

dotenv.config();

// Forçar a conexão a usar UTF8
const sql = postgres(process.env.DATABASE_URL, {
  connection: { client_encoding: 'UTF8' }
});

async function fix() {
  try {
    console.log('A limpar e reescrever os dados em UTF-8...');
    
    // Limpar notas antigas
    await sql`DELETE FROM grades`;
    
    // Inserir notas com acentos (o Node.js envia em UTF8 nativamente)
    const [student] = await sql`SELECT id FROM students LIMIT 1`;
    if (student) {
      await sql`
        INSERT INTO grades (student_id, subject, score) VALUES 
        (${student.id}, 'Física', 16.80),
        (${student.id}, 'Matemática', 17.50),
        (${student.id}, 'Português', 15.00),
        (${student.id}, 'Programação', 19.00)
      `;
    }

    // Limpar comunicados antigos e inserir um novo
    await sql`DELETE FROM announcements`;
    await sql`
      INSERT INTO announcements (title, content) VALUES (
        'Reunião de Pais e Encarregados',
        'Caros Encarregados, vimos por este meio convidar-vos a participar na reunião trimestral que se realizará no próximo Sábado, pelas 09:00, no auditório principal. A vossa presença é fundamental para acompanharmos o desenvolvimento dos educandos.'
      )
    `;

    console.log('Dados corrigidos com sucesso!');
  } catch (error) {
    console.error('Erro:', error);
  } finally {
    await sql.end();
  }
}

fix();