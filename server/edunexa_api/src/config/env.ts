import dotenv from 'dotenv';

dotenv.config();

const requiredEnvVars = ['PORT', 'HOST', 'DATABASE_URL', 'JWT_SECRET'];

for (const envVar of requiredEnvVars) {
  if (!process.env[envVar]) {
    throw new Error(`Variável de ambiente em falta: ${envVar}`);
  }
}

export const env = {
  PORT: Number(process.env.PORT),
  HOST: process.env.HOST as string,
  DATABASE_URL: process.env.DATABASE_URL as string,
  JWT_SECRET: process.env.JWT_SECRET as string,
  NODE_ENV: process.env.NODE_ENV || 'development',
};