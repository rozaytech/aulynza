-- Corrigir os acentos corrompidos pelo PowerShell
UPDATE grades SET subject = 'Física' WHERE subject = 'FÃ­sica';
UPDATE grades SET subject = 'Matemática' WHERE subject = 'MatemÃ¡tica';
UPDATE grades SET subject = 'Português' WHERE subject = 'PortuguÃªs';

-- Criar tabela de pagamentos (Financeiro)
CREATE TABLE IF NOT EXISTS payments (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  student_id UUID REFERENCES students(id),
  description VARCHAR(255) NOT NULL,
  amount NUMERIC(10,2) NOT NULL,
  status VARCHAR(50) NOT NULL, -- 'Pago' ou 'Pendente'
  date DATE NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Inserir pagamentos de teste (usando a aluna Aisha)
INSERT INTO payments (student_id, description, amount, status, date)
SELECT id, 'Propina de Setembro', 1500.00, 'Pago', CURRENT_DATE - INTERVAL '30 days'
FROM students WHERE name = 'Aisha Adamo Tembe' ON CONFLICT DO NOTHING;

INSERT INTO payments (student_id, description, amount, status, date)
SELECT id, 'Propina de Outubro', 1500.00, 'Pago', CURRENT_DATE - INTERVAL '5 days'
FROM students WHERE name = 'Aisha Adamo Tembe' ON CONFLICT DO NOTHING;

INSERT INTO payments (student_id, description, amount, status, date)
SELECT id, 'Propina de Novembro', 1500.00, 'Pendente', CURRENT_DATE + INTERVAL '25 days'
FROM students WHERE name = 'Aisha Adamo Tembe' ON CONFLICT DO NOTHING;