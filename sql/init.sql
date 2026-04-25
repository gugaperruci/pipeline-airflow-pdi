-- ==========================================================
-- CRIAÇÃO DE SCHEMAS
-- ==========================================================

CREATE SCHEMA IF NOT EXISTS brasil_api;
CREATE SCHEMA IF NOT EXISTS brasil_api_raw;
CREATE SCHEMA IF NOT EXISTS brasil_api_trt;
CREATE SCHEMA IF NOT EXISTS brasil_api_rfd;

-- ==========================================================
-- SCHEMA: brasil_api (PROJETO BASE)
-- ==========================================================

CREATE TABLE IF NOT EXISTS brasil_api.tab_raw (
    ds_json TEXT,
    dt_ingestao TIMESTAMP
);

CREATE TABLE IF NOT EXISTS brasil_api.tab_final (
    id_hash TEXT,
    nm_api VARCHAR(255),
    nm_taxa VARCHAR(255),
    ds_taxa VARCHAR(255),
    tp_indicador VARCHAR(100),
    vl_taxa_original NUMERIC(15,4),
    vl_taxa_pct NUMERIC(15,6),
    vl_taxa_mensal_estimada DOUBLE PRECISION,
    dt_referencia DATE,
    nu_ano_referencia INTEGER,
    nu_mes_referencia INTEGER,
    dt_ano_mes VARCHAR(7),
    ds_json TEXT,
    dt_ingestao TIMESTAMP,
    dt_tratamento TIMESTAMP
);

CREATE TABLE IF NOT EXISTS brasil_api.controle_pipeline (
    id SERIAL PRIMARY KEY,
    etapa TEXT,
    status TEXT,
    mensagem TEXT,
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ==========================================================
-- CAMADA BRONZE: brasil_api_raw (BRONZE - DADOS BRUTOS)
-- ==========================================================

CREATE TABLE IF NOT EXISTS brasil_api_raw.brasil_taxas (
    ds_json TEXT,
    dt_ingestao TIMESTAMP
);

-- ==========================================================
-- CAMADA SILVER: brasil_api_trt (SILVER - DADOS TRATADOS)
-- ==========================================================

CREATE TABLE IF NOT EXISTS brasil_api_trt.brasil_taxas (
    id_hash TEXT,
    nm_api VARCHAR(255),
    nm_taxa VARCHAR(255),
    ds_taxa VARCHAR(255),
    tp_indicador VARCHAR(100),
    vl_taxa_original NUMERIC(15,4),
    vl_taxa_pct NUMERIC(15,6),
    vl_taxa_mensal_estimada DOUBLE PRECISION,
    dt_referencia DATE,
    nu_ano_referencia INTEGER,
    nu_mes_referencia INTEGER,
    dt_ano_mes VARCHAR(7),
    ds_json TEXT,
    dt_ingestao TIMESTAMP,
    dt_tratamento TIMESTAMP
);

-- ==========================================================
-- CAMADA GOLD: brasil_api_rfd (GOLD - DADOS REFINADOS)
-- ==========================================================

CREATE TABLE IF NOT EXISTS brasil_api_rfd.brasil_taxas (
    id_hash TEXT,
    nm_api VARCHAR(255),
    nm_taxa VARCHAR(255),
    ds_taxa VARCHAR(255),
    tp_indicador VARCHAR(100),
    vl_taxa_original NUMERIC(15,4),
    vl_taxa_pct NUMERIC(15,6),
    vl_taxa_mensal_estimada DOUBLE PRECISION,
    dt_referencia DATE,
    nu_ano_referencia INTEGER,
    nu_mes_referencia INTEGER,
    dt_ano_mes VARCHAR(7),
    ds_json TEXT,
    dt_ingestao TIMESTAMP,
    dt_tratamento TIMESTAMP
);

-- ==========================================================
-- CONTROLE DE ACESSO (RBAC) EXPLÍCITO
-- ==========================================================

-- Cria o usuário convidado e dá permissão de conexão
CREATE USER usr_guest_engineering WITH PASSWORD 'guest_p4ssw0rd';
GRANT CONNECT ON DATABASE dw_engineering TO usr_guest_engineering;

-- ----------------------------------------------------------
-- Permissões: brasil_api
-- ----------------------------------------------------------

GRANT USAGE ON SCHEMA brasil_api TO usr_guest_engineering;
GRANT SELECT ON ALL TABLES IN SCHEMA brasil_api TO usr_guest_engineering;
ALTER DEFAULT PRIVILEGES IN SCHEMA brasil_api GRANT SELECT ON TABLES TO usr_guest_engineering;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA brasil_api TO usr_guest_engineering;
ALTER DEFAULT PRIVILEGES IN SCHEMA brasil_api GRANT USAGE, SELECT ON SEQUENCES TO usr_guest_engineering;

-- ----------------------------------------------------------
-- Permissões: brasil_api_raw
-- ----------------------------------------------------------

GRANT USAGE ON SCHEMA brasil_api_raw TO usr_guest_engineering;
GRANT SELECT ON ALL TABLES IN SCHEMA brasil_api_raw TO usr_guest_engineering;
ALTER DEFAULT PRIVILEGES IN SCHEMA brasil_api_raw GRANT SELECT ON TABLES TO usr_guest_engineering;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA brasil_api_raw TO usr_guest_engineering;
ALTER DEFAULT PRIVILEGES IN SCHEMA brasil_api_raw GRANT USAGE, SELECT ON SEQUENCES TO usr_guest_engineering;

-- ----------------------------------------------------------
-- Permissões: brasil_api_trt
-- ----------------------------------------------------------

GRANT USAGE ON SCHEMA brasil_api_trt TO usr_guest_engineering;
GRANT SELECT ON ALL TABLES IN SCHEMA brasil_api_trt TO usr_guest_engineering;
ALTER DEFAULT PRIVILEGES IN SCHEMA brasil_api_trt GRANT SELECT ON TABLES TO usr_guest_engineering;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA brasil_api_trt TO usr_guest_engineering;
ALTER DEFAULT PRIVILEGES IN SCHEMA brasil_api_trt GRANT USAGE, SELECT ON SEQUENCES TO usr_guest_engineering;

-- ----------------------------------------------------------
-- Permissões: brasil_api_rfd
-- ----------------------------------------------------------

GRANT USAGE ON SCHEMA brasil_api_rfd TO usr_guest_engineering;
GRANT SELECT ON ALL TABLES IN SCHEMA brasil_api_rfd TO usr_guest_engineering;
ALTER DEFAULT PRIVILEGES IN SCHEMA brasil_api_rfd GRANT SELECT ON TABLES TO usr_guest_engineering;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA brasil_api_rfd TO usr_guest_engineering;
ALTER DEFAULT PRIVILEGES IN SCHEMA brasil_api_rfd GRANT USAGE, SELECT ON SEQUENCES TO usr_guest_engineering;


-- ==========================================================
-- USUÁRIO DE SERVIÇO - AIRFLOW E PENTAHO
-- ==========================================================

-- O usuário de serviço precisa de acesso para Ingestão e Transformação

CREATE USER usr_pipeline_engineering  WITH PASSWORD 'pipeline_engineering_p4ssw0rd';
GRANT CONNECT ON DATABASE dw_engineering TO usr_pipeline_engineering ;

-- ----------------------------------------------------------
-- Permissões: brasil_api
-- ----------------------------------------------------------

GRANT USAGE ON SCHEMA brasil_api TO usr_pipeline_engineering ;
GRANT SELECT, INSERT, UPDATE, DELETE, TRUNCATE ON ALL TABLES IN SCHEMA brasil_api TO usr_pipeline_engineering ;
ALTER DEFAULT PRIVILEGES IN SCHEMA brasil_api GRANT SELECT, INSERT, UPDATE, DELETE, TRUNCATE ON TABLES TO usr_pipeline_engineering ;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA brasil_api TO usr_pipeline_engineering ;

-- ----------------------------------------------------------
-- Permissões: brasil_api_raw
-- ----------------------------------------------------------

GRANT USAGE ON SCHEMA brasil_api_raw TO usr_pipeline_engineering ;
GRANT SELECT, INSERT, UPDATE, DELETE, TRUNCATE ON ALL TABLES IN SCHEMA brasil_api_raw TO usr_pipeline_engineering ;
ALTER DEFAULT PRIVILEGES IN SCHEMA brasil_api_raw GRANT SELECT, INSERT, UPDATE, DELETE, TRUNCATE ON TABLES TO usr_pipeline_engineering ;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA brasil_api_raw TO usr_pipeline_engineering ;

-- ----------------------------------------------------------
-- Permissões: brasil_api_trt
-- ----------------------------------------------------------

GRANT USAGE ON SCHEMA brasil_api_trt TO usr_pipeline_engineering ;
GRANT SELECT, INSERT, UPDATE, DELETE, TRUNCATE ON ALL TABLES IN SCHEMA brasil_api_trt TO usr_pipeline_engineering ;
ALTER DEFAULT PRIVILEGES IN SCHEMA brasil_api_trt GRANT SELECT, INSERT, UPDATE, DELETE, TRUNCATE ON TABLES TO usr_pipeline_engineering ;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA brasil_api_trt TO usr_pipeline_engineering ;

-- ----------------------------------------------------------
-- Permissões: brasil_api_rfd
-- ----------------------------------------------------------

GRANT USAGE ON SCHEMA brasil_api_rfd TO usr_pipeline_engineering ;
GRANT SELECT, INSERT, UPDATE, DELETE, TRUNCATE ON ALL TABLES IN SCHEMA brasil_api_rfd TO usr_pipeline_engineering ;
ALTER DEFAULT PRIVILEGES IN SCHEMA brasil_api_rfd GRANT SELECT, INSERT, UPDATE, DELETE, TRUNCATE ON TABLES TO usr_pipeline_engineering ;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA brasil_api_rfd TO usr_pipeline_engineering ;

-- ----------------------------------------------------------
-- Log de Auditoria
-- ----------------------------------------------------------

INSERT INTO brasil_api.controle_pipeline (etapa, status, mensagem) 
VALUES ('DATABASE_INIT', 'SUCCESS', 'Estruturas criadas com sucesso.');