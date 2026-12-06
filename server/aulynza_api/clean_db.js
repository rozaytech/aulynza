import postgres from 'postgres';
import dotenv from 'dotenv';

dotenv.config();
const sql = postgres(process.env.DATABASE_URL);

async function clean() {
  try {
    console.log('A limpar dados estáticos do Portal...');
    await sql`TRUNCATE users CASCADE`;
    await sql`TRUNCATE students CASCADE`;
    await sql`TRUNCATE grades CASCADE`;
    await sql`TRUNCATE attendance CASCADE`;
    await sql`TRUNCATE payments CASCADE`;
    await sql`TRUNCATE announcements CASCADE`;
    console.log('Base de Dados do Portal limpa com Sucesso!');
  } catch (e) {
    console.error(e);
  } finally {
    await sql.end();
  }
}
clean();