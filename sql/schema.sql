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