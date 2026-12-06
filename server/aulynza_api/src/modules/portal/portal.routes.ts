import { FastifyInstance, FastifyRequest, FastifyReply } from 'fastify';
import { PortalService } from './portal.service.js';
import { sql } from '../../db.js';
import { pipeline } from 'stream/promises';
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));

export async function portalRoutes(app: FastifyInstance) {
  const portalService = new PortalService();

  app.get('/dashboard', { onRequest: [app.authenticate] }, async (request) => {
    const user = request.user as { id: string };
    return await portalService.getDashboardData(user.id);
  });

  app.get('/grades', { onRequest: [app.authenticate] }, async (request) => {
    const user = request.user as { id: string };
    return await portalService.getStudentGrades(user.id);
  });

  app.get('/attendance', { onRequest: [app.authenticate] }, async (request) => {
    const user = request.user as { id: string };
    return await portalService.getStudentAttendance(user.id);
  });

  app.get('/finance', { onRequest: [app.authenticate] }, async (request) => {
    const user = request.user as { id: string };
    return await portalService.getStudentFinance(user.id);
  });

  app.get('/announcements', { onRequest: [app.authenticate] }, async () => {
    return await portalService.getAnnouncements();
  });

  // Criar Comunicado (com upload de ficheiro)
  app.post('/announcements', { onRequest: [app.authenticate] }, async (request: FastifyRequest, reply: FastifyReply) => {
    const parts = request.parts();
    let title = '';
    let content = '';
    let authorName = '';
    let filePath: string | null = null;

    for await (const part of parts) {
      if (part.type === 'file') {
        const fileName = `${Date.now()}-${part.filename}`;
        const uploadDir = path.join(__dirname, '..', '..', '..', 'uploads');
        
        if (!fs.existsSync(uploadDir)) fs.mkdirSync(uploadDir, { recursive: true });
        
        const savePath = path.join(uploadDir, fileName);
        await pipeline(part.file, fs.createWriteStream(savePath));
        filePath = `/uploads/${fileName}`;
      } else {
        // Utilizamos 'as any' para o TypeScript não bloquear
        if (part.fieldname === 'title') title = (part as any).value;
        if (part.fieldname === 'content') content = (part as any).value;
        if (part.fieldname === 'authorName') authorName = (part as any).value;
      }
    }

    await sql`
      INSERT INTO announcements (title, content, author_name, file_path)
      VALUES (${title}, ${content}, ${authorName}, ${filePath})
    `;

    return { success: true };
  });
}