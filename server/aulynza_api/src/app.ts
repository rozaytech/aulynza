import fastify, { FastifyError, FastifyRequest, FastifyReply } from 'fastify';
import cors from '@fastify/cors';
import helmet from '@fastify/helmet';
import rateLimit from '@fastify/rate-limit';
import jwt from '@fastify/jwt';
import multipart from '@fastify/multipart';
import { env } from './config/env.js';
import { AppError } from './shared/errors/AppError.js';
import { authRoutes } from './modules/auth/auth.routes.js';
import { portalRoutes } from './modules/portal/portal.routes.js';
import { syncRoutes } from './modules/sync/sync.routes.js';
import { sql } from './db.js'; // IMPORTANTE: Importar o sql para o health check

export function buildApp() {
  const app = fastify({ logger: true });

  app.register(helmet);
  
  // CONFIGURAÇÃO DE CORS EXPLÍCITA PARA O TEU PORTAL
  app.register(cors, { 
    origin: [
      'https://aulynzaportal.vmpsaas.com',
      'https://aulynza.vmpsaas.com',
      'http://localhost:3000', // Para desenvolvimento local
      'http://localhost:8080'
    ],
    methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization'],
    credentials: true,
  });

  app.register(rateLimit, { max: 100, timeWindow: '1 minute' });
  app.register(jwt, { secret: env.JWT_SECRET });
  app.register(multipart);

  app.decorate('authenticate', async (request: FastifyRequest, reply: FastifyReply) => {
    try { await request.jwtVerify(); } catch (err) { reply.status(401).send({ message: 'Não Autorizado.' }); }
  });

  app.setErrorHandler((error: FastifyError, request: FastifyRequest, reply: FastifyReply) => {
    if (error instanceof AppError) return reply.status(error.statusCode).send({ status: 'error', code: error.code, message: error.message });
    if (error.validation) return reply.status(400).send({ status: 'error', code: 'VALIDATION_ERROR', message: 'Erro de validação.', details: error.validation });
    request.log.error(error);
    return reply.status(500).send({ status: 'error', code: 'INTERNAL_SERVER_ERROR', message: 'Erro interno do servidor.' });
  });

  app.register(authRoutes, { prefix: '/v1/auth' });
  app.register(portalRoutes, { prefix: '/v1/portal' });
  app.register(syncRoutes, { prefix: '/v1/sync' });

  // Health check simples (para o UptimeRobot) - Não acorda a DB
  app.get('/health', async () => ({ status: 'ok', service: 'Aulynza API', timestamp: new Date().toISOString(), environment: env.NODE_ENV }));

  // NOVO: Health check que acorda a base de dados (faz uma query)
  app.get('/health/db', async (request, reply) => {
    try {
      await sql`SELECT 1`; // Query simples para manter a DB ativa
      return { status: 'ok', database: 'awake' };
    } catch (error) {
      request.log.error(error);
      return reply.status(503).send({ status: 'error', message: 'Database unavailable' });
    }
  });

  return app;
}