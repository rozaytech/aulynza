import { sql } from '../../db.js';
import { AppError } from '../../shared/errors/AppError.js';
import bcrypt from 'bcryptjs';

export class AuthService {
  async login(email: string, passwordPlane: string) {
    const [user] = await sql`SELECT * FROM users WHERE email = ${email}`;

    if (!user) throw new AppError('Credenciais Inválidas.', 401, 'UNAUTHORIZED');

    // Se o utilizador ainda não tiver hash (ex: utilizadores antigos), usa a senha padrão
    const hash = user.password_hash || await bcrypt.hash('123456', 10);
    const isValid = await bcrypt.compare(passwordPlane, hash);

    if (!isValid) throw new AppError('Credenciais Inválidas.', 401, 'UNAUTHORIZED');

    return {
      id: user.id,
      name: user.name,
      email: user.email,
      role: user.role,
      must_change_password: user.must_change_password,
    };
  }

  async changePassword(userId: string, newPassword: string) {
    const hash = await bcrypt.hash(newPassword, 10);
    await sql`
      UPDATE users 
      SET password_hash = ${hash}, must_change_password = false 
      WHERE id = ${userId}
    `;
  }
}