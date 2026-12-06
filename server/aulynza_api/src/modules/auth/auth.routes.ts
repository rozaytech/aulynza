import { FastifyInstance } from 'fastify';
import { AuthService } from './auth.service.js';

export async function authRoutes(app: FastifyInstance) {
  const authService = new AuthService();

  app.post('/login', async (request, reply) => {
    const { email, password } = request.body as any;
    try {
      const user = await authService.login(email, password);
      const token = app.jwt.sign({ id: user.id, role: user.role }, { expiresIn: '1d' });
      return { user, token };
    } catch (e: any) {
      return reply.status(e.statusCode || 500).send({ message: e.message });
    }
  });

  app.post('/change-password', { onRequest: [app.authenticate] }, async (request, reply) => {
    const user = request.user as { id: string };
    const { newPassword } = request.body as any;
    
    if (!newPassword || newPassword.length < 6) {
      return reply.status(400).send({ message: 'A senha deve ter pelo menos 6 caracteres.' });
    }

    await authService.changePassword(user.id, newPassword);
    return { success: true };
  });
}