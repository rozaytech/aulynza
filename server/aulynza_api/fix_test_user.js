import postgres from 'postgres';
import dotenv from 'dotenv';
import bcrypt from 'bcryptjs';

dotenv.config();

const sql = postgres(process.env.DATABASE_URL);

async function fixTestUser() {
  try {
    console.log('A atualizar o utilizador de teste...');
    
    // Cria o hash para a nova senha padrão
    const hash = await bcrypt.hash('Aulynza2026', 10);
    
    // Atualiza o utilizador e força a mudança de senha
    const result = await sql`
      UPDATE users 
      SET password_hash = ${hash}, must_change_password = true 
      WHERE email = 'encarregado@teste.com'
      RETURNING id, email
    `;

    if (result.length > 0) {
      console.log('=============================================');
      console.log('Conta atualizada com SUCESSO!');
      console.log('Email: encarregado@teste.com');
      console.log('Senha Provisória: Aulynza2026');
      console.log('O Portal vai obrigar a mudar a senha no próximo login.');
      console.log('=============================================');
    } else {
      console.log('Aviso: Utilizador encarregado@teste.com não encontrado na base de dados.');
    }
  } catch (error) {
    console.error('Erro ao atualizar o utilizador:', error);
  } finally {
    await sql.end();
  }
}

fixTestUser();