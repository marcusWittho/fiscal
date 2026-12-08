--liquibase formatted sql

--changeset wittho:001-create-tables-cliente-anexo

CREATE TABLE cliente (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    razao_social VARCHAR(150) NOT NULL,
    cnpj VARCHAR(14) UNIQUE NOT NULL CHECK (length(cnpj) = 14),
    regime_tributario VARCHAR(30) NOT NULL CHECK (regime_tributario IN ('MEI','SIMPLES_NACIONAL','LUCRO_PRESUMIDO','LUCRO_REAL')),
    email VARCHAR(254),
    ativo BOOLEAN NOT NULL DEFAULT true,
    criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE anexo (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    codigo VARCHAR(3) UNIQUE NOT NULL
);

INSERT OR IGNORE INTO anexo (codigo)
       VALUES ('I'), ('II'), ('III'), ('IV'), ('V');

CREATE TABLE cliente_anexo (
    cliente_id INTEGER NOT NULL REFERENCES cliente(id) ON DELETE CASCADE,
    anexo_id INTEGER NOT NULL REFERENCES anexo(id) ON DELETE CASCADE,
    PRIMARY KEY (cliente_id, anexo_id)
);
