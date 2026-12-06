CREATE TABLE IF NOT EXISTS announcements (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  title VARCHAR(255) NOT NULL,
  content TEXT NOT NULL,
  date TIMESTAMPTZ DEFAULT NOW(),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Inserir um comunicado de teste
INSERT INTO announcements (title, content)
VALUES (
  'Reunião de Pais e Encarregados',
  'Caros Encarregados, vimos por este meio convidar-vos a participar na reunião trimestral que se realizará no próximo Sábado, pelas 09:00, no auditório principal. A vossa presença é fundamental para acompanharmos o desenvolvimento dos educandos.'
)
ON CONFLICT DO NOTHING;