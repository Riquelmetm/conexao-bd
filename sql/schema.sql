ROLLBACK;

-- =========================================================
-- 1. DROP E CREATE TABLES (ID SERIAL AUTOMÁTICO)
-- =========================================================
DROP TABLE IF EXISTS inscricoes CASCADE;
DROP TABLE IF EXISTS habilidades CASCADE;
DROP TABLE IF EXISTS vagas CASCADE;
DROP TABLE IF EXISTS categorias CASCADE;
DROP TABLE IF EXISTS instituicoes CASCADE;
DROP TABLE IF EXISTS voluntarios CASCADE;
DROP TABLE IF EXISTS usuarios CASCADE;

CREATE TABLE usuarios (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    senha VARCHAR(255) NOT NULL,
    perfil VARCHAR(20) NOT NULL CHECK (perfil IN ('VOLUNTARIO', 'INSTITUICAO', 'ADMIN')),
    ativo BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE voluntarios (
    id SERIAL PRIMARY KEY,
    usuario_id INTEGER NOT NULL UNIQUE REFERENCES usuarios(id) ON DELETE CASCADE,
    nome_completo VARCHAR(150) NOT NULL,
    cpf VARCHAR(14) NOT NULL UNIQUE,
    telefone VARCHAR(25),
    data_nascimento DATE
);

CREATE TABLE instituicoes (
    id SERIAL PRIMARY KEY,
    usuario_id INTEGER NOT NULL UNIQUE REFERENCES usuarios(id) ON DELETE CASCADE,
    nome VARCHAR(150) NOT NULL,
    cnpj VARCHAR(18) NOT NULL UNIQUE,
    telefone VARCHAR(25),
    email VARCHAR(150) NOT NULL,
    endereco VARCHAR(255),
    status VARCHAR(20) NOT NULL DEFAULT 'PENDENTE'
        CHECK (status IN ('PENDENTE', 'APROVADA', 'REJEITADA'))
);

CREATE TABLE categorias (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL UNIQUE,
    descricao TEXT,
    ativa BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE vagas (
    id SERIAL PRIMARY KEY,
    instituicao_id INTEGER NOT NULL REFERENCES instituicoes(id) ON DELETE RESTRICT,
    categoria_id INTEGER NOT NULL REFERENCES categorias(id) ON DELETE RESTRICT,
    titulo VARCHAR(150) NOT NULL,
    descricao TEXT NOT NULL,
    carga_horaria INTEGER NOT NULL CHECK (carga_horaria > 0),
    local VARCHAR(200) NOT NULL,
    qtd_vagas INTEGER NOT NULL CHECK (qtd_vagas > 0),
    data_encerramento DATE NOT NULL
);

CREATE TABLE habilidades (
    id SERIAL PRIMARY KEY,
    voluntario_id INTEGER NOT NULL REFERENCES voluntarios(id) ON DELETE CASCADE,
    tipo VARCHAR(20) NOT NULL CHECK (tipo IN ('HABILIDADE', 'INTERESSE')),
    titulo VARCHAR(120) NOT NULL,
    descricao TEXT
);

CREATE TABLE inscricoes (
    id SERIAL PRIMARY KEY,
    voluntario_id INTEGER NOT NULL REFERENCES voluntarios(id) ON DELETE CASCADE,
    vaga_id INTEGER NOT NULL REFERENCES vagas(id) ON DELETE CASCADE,
    data_inscricao DATE NOT NULL DEFAULT CURRENT_DATE,
    status VARCHAR(20) NOT NULL DEFAULT 'PENDENTE'
        CHECK (status IN ('PENDENTE', 'APROVADA', 'RECUSADA', 'CANCELADA')),
    concluida BOOLEAN NOT NULL DEFAULT FALSE,
    data_conclusao DATE,
    horas NUMERIC(6,2) CHECK (horas IS NULL OR horas >= 0),
    UNIQUE (voluntario_id, vaga_id),
    CHECK (
        (concluida = FALSE) OR
        (concluida = TRUE AND status = 'APROVADA' AND data_conclusao IS NOT NULL AND horas >= 0)
    )
);

-- =========================================================
-- 2. INSERTS
-- =========================================================

-- 2.1 USUARIOS
INSERT INTO usuarios (nome, email, senha, perfil, ativo) VALUES
    ('Administrador UFC',              'admin@voluntariado.ufc.br',      'admin123', 'ADMIN',       TRUE),
    ('Lucas Andrade Silva',            'lucas.silva@alu.ufc.br',         '123456',   'VOLUNTARIO',  TRUE),
    ('Mariana Costa Oliveira',         'mariana.costa@gmail.com',        '123456',   'VOLUNTARIO',  TRUE),
    ('Pedro Henrique Lima',            'pedro.lima@outlook.com',         '123456',   'VOLUNTARIO',  TRUE),
    ('Camila Ferreira Santos',         'camila.ferreira@gmail.com',      '123456',   'VOLUNTARIO',  TRUE),
    ('Gabriel Souza Martins',          'gabriel.martins@alu.ufc.br',     '123456',   'VOLUNTARIO',  TRUE),
	    ('Instituto Sertão Solidário',    'contato@sertaosolidario.org.br', '123456',   'INSTITUICAO', TRUE),
    ('Associação Amigos dos Animais',  'amigosanimais@quixada.org.br',   '123456',   'INSTITUICAO', TRUE),
    ('Centro Comunitário Campo Novo',  'centro.camponovo@org.br',        '123456',   'INSTITUICAO', TRUE),
    ('Projeto Educação Digital',       'educadigital@ufc.br',            '123456',   'INSTITUICAO', TRUE),
    ('Casa de Apoio Santa Luzia',      'casasantaluzia@org.br',          '123456',   'INSTITUICAO', TRUE);

-- 2.2 VOLUNTARIOS (gera IDs 1 a 5, ligados aos usuarios 2 a 6)
INSERT INTO voluntarios (usuario_id, nome_completo, cpf, telefone, data_nascimento) VALUES
    (2, 'Lucas Andrade Silva',    '52998224725', '88991234567', '2004-03-15'),
    (3, 'Mariana Costa Oliveira', '15350946056', '88992345678', '2003-08-22'),
    (4, 'Pedro Henrique Lima',    '11144477735', '85993456789', '2005-01-10'),
    (5, 'Camila Ferreira Santos', '71428793860', '88994567890', '2002-11-30'),
    (6, 'Gabriel Souza Martins',  '39053344705', '88995678901', '2004-06-18');

-- 2.3 INSTITUICOES (gera IDs 1 a 5, ligadas aos usuarios 7 a 11)
INSERT INTO instituicoes (usuario_id, nome, cnpj, telefone, email, endereco, status) VALUES
    (7,  'Instituto Sertão Solidário',    '11222333000181', '8834121001', 'contato@sertaosolidario.org.br', 'Rua José de Alencar, 450 - Centro, Quixadá - CE',      'APROVADA'),
    (8,  'Associação Amigos dos Animais', '22333444000192', '8834122002', 'amigosanimais@quixada.org.br',   'Av. Plácido Castelo, 1200 - Combate, Quixadá - CE',     'APROVADA'),
    (9,  'Centro Comunitário Campo Novo', '33444555000103', '8834123003', 'centro.camponovo@org.br',        'Rua da Paz, 88 - Campo Novo, Quixadá - CE',              'APROVADA'),
    (10, 'Projeto Educação Digital',      '44555666000114', '8834124004', 'educadigital@ufc.br',            'Av. José de Freitas Queiroz, 5003 - Cedro, Quixadá - CE', 'APROVADA'),
    (11, 'Casa de Apoio Santa Luzia',     '55666777000125', '8834125005', 'casasantaluzia@org.br',          'Rua Rui Barbosa, 310 - Alto São Francisco, Quixadá - CE', 'PENDENTE');

-- 2.4 CATEGORIAS (gera IDs 1 a 5)
INSERT INTO categorias (nome, descricao, ativa) VALUES
    ('Educação e Reforço Escolar',      'Aulas de reforço, alfabetização e oficinas educativas.',         TRUE),
    ('Tecnologia e Inclusão Digital',    'Manutenção de computadores, aulas de informática e apoio digital.', TRUE),
    ('Proteção Animal',                  'Cuidados, feiras de adoção e limpeza de abrigos de animais.',    TRUE),
    ('Meio Ambiente e Sustentabilidade', 'Mutirões de limpeza, plantio de mudas e educação ambiental.',    TRUE),
    ('Assistência Social e Saúde',       'Arrecadação de alimentos, apoio a idosos e campanhas comunitárias.', TRUE);

-- 2.5 VAGAS (gera IDs 1 a 5)
INSERT INTO vagas (instituicao_id, categoria_id, titulo, descricao, carga_horaria, local, qtd_vagas, data_encerramento) VALUES
    (4, 2, 'Monitor de Informática Básica para Jovens',
        'Apoio prático nas aulas de pacote Office, navegação segura e digitação.',
        8,  'Laboratório Comunitário - Cedro, Quixadá', 10, '2026-12-18'),
    (1, 5, 'Mutirão de Montagem de Cestas Básicas',
        'Triagem, organização e entrega de cestas básicas para famílias cadastradas.',
        6,  'Sede do Instituto Sertão Solidário - Centro', 15, '2026-12-20'),
    (2, 3, 'Feira de Adoção e Cuidados no Abrigo',
        'Apoio na higienização, alimentação e recepção de adotantes na praça.',
        5,  'Praça José de Barros - Centro, Quixadá', 8,  '2026-12-24'),
    (3, 1, 'Oficina de Reforço em Matemática e Leitura',
        'Acompanhamento individual de crianças do ensino fundamental.',
        12, 'Centro Comunitário Campo Novo', 6,  '2027-01-07'),
    (1, 4, 'Plantio de Mudas Nativas no Açude Cedro',
        'Ação ambiental de reflorestamento e conscientização ecológica.',
        4,  'Entorno do Açude Cedro - Quixadá', 20, '2027-01-14');

-- 2.6 HABILIDADES (gera IDs 1 a 6, respeitando tipo 'HABILIDADE' ou 'INTERESSE')
INSERT INTO habilidades (voluntario_id, tipo, titulo, descricao) VALUES
    (1, 'HABILIDADE', 'Manutenção de Computadores', 'Formatação, limpeza e instalação de softwares.'),
    (2, 'HABILIDADE', 'Ensino e Didática',          'Experiência com monitoria e reforço escolar.'),
    (3, 'INTERESSE',  'Causa Animal',               'Interesse em atuar em abrigos e feiras de adoção.'),
    (4, 'HABILIDADE', 'Organização de Eventos',     'Logística de mutirões e campanhas solidárias.'),
    (5, 'INTERESSE',  'Educação Ambiental',         'Ações de reflorestamento e reciclagem.'),
    (2, 'INTERESSE',  'Inclusão Digital',           'Apoio em oficinas de tecnologia para jovens.');

-- 2.7 INSCRICOES (gera IDs 1 a 5, respeitando o CHECK de concluida/data_conclusao/horas)
INSERT INTO inscricoes (voluntario_id, vaga_id, data_inscricao, status, concluida, data_conclusao, horas) VALUES
    (1, 1, '2026-12-01', 'APROVADA',  FALSE, NULL,         NULL),
    (2, 2, '2026-12-02', 'PENDENTE',  FALSE, NULL,         NULL),
    (3, 3, '2026-11-20', 'APROVADA',  TRUE,  '2026-11-28', 5.00),
    (4, 4, '2026-12-03', 'APROVADA',  FALSE, NULL,         NULL),
    (5, 5, '2026-12-04', 'RECUSADA',  FALSE, NULL,         NULL);



