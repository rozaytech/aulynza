import postgres from 'postgres';
import dotenv from 'dotenv';

dotenv.config();

const sql = postgres(process.env.DATABASE_URL, {
  connection: { client_encoding: 'UTF8' }
});

async function run() {
  try {
    console.log('A corrigir acentos na base de dados...');
    await sql`UPDATE students SET class_name = '10ª Classe' WHERE class_name LIKE '10%'`;
    
    await sql`UPDATE grades SET subject = 'Física' WHERE subject LIKE 'F%sica'`;
    await sql`UPDATE grades SET subject = 'Matemática' WHERE subject LIKE 'Matem%tica'`;
    await sql`UPDATE grades SET subject = 'Português' WHERE subject LIKE 'Portugu%s'`;

    console.log('A adicionar colunas na tabela de comunicados...');
    await sql`ALTER TABLE announcements ADD COLUMN IF NOT EXISTS file_path VARCHAR(255)`;
    await sql`ALTER TABLE announcements ADD COLUMN IF NOT EXISTS file_type VARCHAR(50)`;

    console.log('A inserir comunicado de teste...');
    await sql`DELETE FROM announcements`;
    await sql`
      INSERT INTO announcements (title, content, file_path, file_type) VALUES (
        'Reunião de Pais e Encarregados',
        'Caros Encarregados, vimos por este meio convidar-vos a participar na reunião trimestral que se realizará no próximo Sábado, pelas 09:00, no auditório principal. A vossa presença é fundamental para acompanharmos o desenvolvimento dos educandos.',
        'https://images.unsplash.com/photo-1577896851231-70ef18881754?q=80&w=1000&auto=format&fit=crop',
        'image'
      )
    `;
    console.log('Tudo pronto!');
  } catch (e) {
    console.error('Erro:', e);
  } finally {
    await sql.end();
  }
}
run();