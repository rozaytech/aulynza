CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE TABLE IF NOT EXISTS users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL,
  role VARCHAR(50) NOT NULL DEFAULT 'guardian',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS students (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id), -- Liga o aluno ao encarregado
  name VARCHAR(255) NOT NULL,
  class_name VARCHAR(100),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS grades (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  student_id UUID REFERENCES students(id),
  subject VARCHAR(100) NOT NULL,
  score NUMERIC(5,2) NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS attendance (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  student_id UUID REFERENCES students(id),
  status VARCHAR(50) NOT NULL,
  date DATE NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Inserir utilizador de teste
INSERT INTO users (name, email, role)
VALUES ('Encarregado de Teste', 'encarregado@teste.com', 'guardian')
ON CONFLICT (email) DO NOTHING;

-- Inserir um aluno associado a este encarregado
INSERT INTO students (user_id, name, class_name)
SELECT id, 'Aisha Adamo Tembe', '10ª Classe' FROM users WHERE email = 'encarregado@teste.com'
ON CONFLICT DO NOTHING;

-- Inserir notas para o aluno
INSERT INTO grades (student_id, subject, score)
SELECT id, 'Matemática', 17.5 FROM students WHERE name = 'Aisha Adamo Tembe'
ON CONFLICT DO NOTHING;

INSERT INTO grades (student_id, subject, score)
SELECT id, 'Português', 15.0 FROM students WHERE name = 'Aisha Adamo Tembe'
ON CONFLICT DO NOTHING;

INSERT INTO grades (student_id, subject, score)
SELECT id, 'Física', 16.8 FROM students WHERE name = 'Aisha Adamo Tembe'
ON CONFLICT DO NOTHING;

-- Inserir assiduidade
INSERT INTO attendance (student_id, status, date)
SELECT id, 'present', CURRENT_DATE FROM students WHERE name = 'Aisha Adamo Tembe'
ON CONFLICT DO NOTHING;