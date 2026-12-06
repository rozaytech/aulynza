import { FastifyInstance } from 'fastify';
import { PortalService } from './portal.service.js';
import { pipeline } from 'stream/promises';
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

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

  // POST para criar com upload (Multipart)
  app.post('/announcements', async (request, reply) => {
    const data = await request.file();
    if (!data) {
      return reply.status(400).send({ message: 'Nenhum dado recebido.' });
    }

    const fields: Record<string, string> = {};
    let filePath: string | null = null;
    let fileType: string | null = null;

    // Processar campos de texto
    for (const [key, value] of Object.entries(data.fields)) {
      if (value && 'value' in value) {
        fields[key] = (value as any).value;
      }
    }

    // Processar ficheiro (se existir)
    if (data.file) {
      const ext = path.extname(data.filename);
      const fileName = `ann_${Date.now()}${ext}`;
      // A pasta uploads fica na raiz do projeto da API
      const uploadPath = path.join(__dirname, '..', '..', '..', 'uploads', fileName);
      
      await pipeline(data.file, fs.createWriteStream(uploadPath));
      
      filePath = `/uploads/${fileName}`;
      fileType = ext === '.pdf' ? 'pdf' : 'image';
    }

    const title = fields.title;
    const content = fields.content;
    const authorName = fields.authorName || 'Direcção';

    if (!title || !content) {
      return reply.status(400).send({ message: 'Título e conteúdo são obrigatórios.' });
    }

    await portalService.createAnnouncement(title, content, authorName, filePath, fileType);
    return { success: true };
  });
}