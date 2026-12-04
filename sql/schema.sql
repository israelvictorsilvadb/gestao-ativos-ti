PRAGMA foreign_keys = ON;

DROP VIEW IF EXISTS vw_emprestimos_ativos;
DROP VIEW IF EXISTS vw_inventario_resumo;

DROP TABLE IF EXISTS emprestimos;
DROP TABLE IF EXISTS ativos;
DROP TABLE IF EXISTS categorias_ativo;
DROP TABLE IF EXISTS colaboradores;
DROP TABLE IF EXISTS departamentos;

CREATE TABLE departamentos (
    id_departamento INTEGER PRIMARY KEY AUTOINCREMENT,
    nome_departamento TEXT NOT NULL UNIQUE,
    centro_custo TEXT NOT NULL UNIQUE
);

CREATE TABLE colaboradores (
    id_colaborador INTEGER PRIMARY KEY AUTOINCREMENT,
    matricula TEXT NOT NULL UNIQUE,
    nome_completo TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE,
    cargo TEXT NOT NULL,
    id_departamento INTEGER NOT NULL,
    ativo INTEGER NOT NULL DEFAULT 1 CHECK (ativo IN (0, 1)),
    FOREIGN KEY (id_departamento)
        REFERENCES departamentos (id_departamento)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

CREATE TABLE categorias_ativo (
    id_categoria INTEGER PRIMARY KEY AUTOINCREMENT,
    nome_categoria TEXT NOT NULL UNIQUE,
    vida_util_meses INTEGER NOT NULL CHECK (vida_util_meses > 0)
);

CREATE TABLE ativos (
    id_ativo INTEGER PRIMARY KEY AUTOINCREMENT,
    codigo_patrimonio TEXT NOT NULL UNIQUE,
    numero_serie TEXT NOT NULL UNIQUE,
    marca TEXT NOT NULL,
    modelo TEXT NOT NULL,
    id_categoria INTEGER NOT NULL,
    data_aquisicao TEXT NOT NULL,
    valor_aquisicao REAL NOT NULL CHECK (valor_aquisicao >= 0),
    status TEXT NOT NULL DEFAULT 'DISPONIVEL'
        CHECK (status IN ('DISPONIVEL', 'EMPRESTADO', 'MANUTENCAO', 'BAIXADO')),
    FOREIGN KEY (id_categoria)
        REFERENCES categorias_ativo (id_categoria)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

CREATE TABLE emprestimos (
    id_emprestimo INTEGER PRIMARY KEY AUTOINCREMENT,
    id_ativo INTEGER NOT NULL,
    id_colaborador INTEGER NOT NULL,
    data_emprestimo TEXT NOT NULL,
    data_prevista_devolucao TEXT NOT NULL,
    data_devolucao_real TEXT,
    observacoes TEXT,
    CHECK (data_prevista_devolucao >= data_emprestimo),
    CHECK (data_devolucao_real IS NULL OR data_devolucao_real >= data_emprestimo),
    FOREIGN KEY (id_ativo)
        REFERENCES ativos (id_ativo)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    FOREIGN KEY (id_colaborador)
        REFERENCES colaboradores (id_colaborador)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

CREATE INDEX idx_colaboradores_departamento ON colaboradores (id_departamento);
CREATE INDEX idx_ativos_categoria ON ativos (id_categoria);
CREATE INDEX idx_ativos_status ON ativos (status);
CREATE INDEX idx_emprestimos_ativo ON emprestimos (id_ativo);
CREATE INDEX idx_emprestimos_colaborador ON emprestimos (id_colaborador);

CREATE TRIGGER trg_valida_disponibilidade_emprestimo
BEFORE INSERT ON emprestimos
FOR EACH ROW
WHEN NEW.data_devolucao_real IS NULL
BEGIN
    SELECT CASE
        WHEN (SELECT status FROM ativos WHERE id_ativo = NEW.id_ativo) != 'DISPONIVEL'
        THEN RAISE(ABORT, 'Erro: O ativo selecionado nao esta disponivel para emprestimo.')
    END;
END;

CREATE TRIGGER trg_marca_ativo_emprestado
AFTER INSERT ON emprestimos
FOR EACH ROW
WHEN NEW.data_devolucao_real IS NULL
BEGIN
    UPDATE ativos
       SET status = 'EMPRESTADO'
     WHERE id_ativo = NEW.id_ativo;
END;

CREATE TRIGGER trg_libera_ativo_devolvido
AFTER UPDATE OF data_devolucao_real ON emprestimos
FOR EACH ROW
WHEN OLD.data_devolucao_real IS NULL AND NEW.data_devolucao_real IS NOT NULL
BEGIN
    UPDATE ativos
       SET status = 'DISPONIVEL'
     WHERE id_ativo = NEW.id_ativo;
END;

CREATE VIEW vw_emprestimos_ativos AS
SELECT
    e.id_emprestimo,
    a.codigo_patrimonio,
    a.marca,
    a.modelo,
    c.nome_categoria,
    col.matricula,
    col.nome_completo AS colaborador,
    d.nome_departamento,
    d.centro_custo,
    e.data_emprestimo,
    e.data_prevista_devolucao,
    CAST(julianday('now') - julianday(e.data_emprestimo) AS INTEGER) AS dias_em_posse,
    CASE
        WHEN date('now') > date(e.data_prevista_devolucao) THEN 'ATRASADO'
        ELSE 'NO PRAZO'
    END AS situacao_prazo
FROM emprestimos e
JOIN ativos a ON e.id_ativo = a.id_ativo
JOIN categorias_ativo c ON a.id_categoria = c.id_categoria
JOIN colaboradores col ON e.id_colaborador = col.id_colaborador
JOIN departamentos d ON col.id_departamento = d.id_departamento
WHERE e.data_devolucao_real IS NULL;

CREATE VIEW vw_inventario_resumo AS
SELECT
    c.id_categoria,
    c.nome_categoria,
    c.vida_util_meses,
    COUNT(a.id_ativo) AS total_ativos,
    SUM(CASE WHEN a.status = 'DISPONIVEL' THEN 1 ELSE 0 END) AS disponiveis,
    SUM(CASE WHEN a.status = 'EMPRESTADO' THEN 1 ELSE 0 END) AS emprestados,
    SUM(CASE WHEN a.status = 'MANUTENCAO' THEN 1 ELSE 0 END) AS em_manutencao,
    SUM(CASE WHEN a.status = 'BAIXADO' THEN 1 ELSE 0 END) AS baixados,
    ROUND(COALESCE(SUM(a.valor_aquisicao), 0), 2) AS valor_total_investido
FROM categorias_ativo c
LEFT JOIN ativos a ON c.id_categoria = a.id_categoria
GROUP BY c.id_categoria, c.nome_categoria, c.vida_util_meses;