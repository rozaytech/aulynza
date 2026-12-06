import dotenv from 'dotenv';

dotenv.config();

const requiredEnvVars = ['PORT', 'HOST', 'DATABASE_URL', 'JWT_SECRET'];

for (const envVar of requiredEnvVars) {
  if (!process.env[envVar]) {
    throw new Error(`Variável de ambiente em falta: ${envVar}`);
  }
}

// Remover possíveis espaços em branco no fim da string
const cleanDatabaseUrl = process.env.DATABASE_URL?.trim();

export const env = {
  PORT: Number(process.env.PORT),
  HOST: process.env.HOST as string,
  DATABASE_URL: cleanDatabaseUrl as string,
  JWT_SECRET: process.env.JWT_SECRET as string,
  NODE_ENV: process.env.NODE_ENV || 'development',
};

console.log('Tentando ligar à Base de Dados:', env.DATABASE_URL);