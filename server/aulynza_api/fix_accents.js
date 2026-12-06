import postgres from 'postgres';
import dotenv from 'dotenv';

dotenv.config();
const sql = postgres(process.env.DATABASE_URL);

async function reset() {
  try {
    console.log('A limpar comunicados antigos...');
    await sql`TRUNCATE announcements CASCADE`;
    
    console.log('A inserir comunicado limpo...');
    await sql`
      INSERT INTO announcements (title, content) VALUES (
        'Reunião de Pais e Encarregados',
        'Caros Encarregados, vimos por este meio convidar-vos a participar na reunião trimestral que se realizará no próximo Sábado, pelas 09:00, no auditório principal.'
      )
    `;
    console.log('Base de dados limpa e corrigida com sucesso!');
  } catch (e) {
    console.error(e);
  } finally {
    await sql.end();
  }
}
reset();