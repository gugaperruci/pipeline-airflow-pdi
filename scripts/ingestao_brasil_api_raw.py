import os
import json
import logging
from datetime import datetime

import requests
from sqlalchemy import create_engine, text
from sqlalchemy.engine import URL

# ==========================================
# LOGGING
# ==========================================

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(message)s"
)

logger = logging.getLogger(__name__)

# ==========================================
# CONFIGURAÇÕES E VARIÁVEIS DE AMBIENTE
# ==========================================

DB_HOST = os.getenv("POSTGRES_SERVICE_HOST") or os.getenv("POSTGRES_HOST")
DB_PORT = os.getenv("POSTGRES_SERVICE_PORT") or os.getenv("POSTGRES_PORT", "5432")
DB_NAME = os.getenv("POSTGRES_SERVICE_DATABASE") or os.getenv("POSTGRES_DATAWAREHOUSE_DB")
DB_USER = os.getenv("POSTGRES_SERVICE_USER")
DB_PASS = os.getenv("POSTGRES_SERVICE_PASSWORD")

API_URL = "https://brasilapi.com.br/api/taxas/v1"

# ==========================================
# VALIDAÇÃO DE VARIÁVEIS OBRIGATÓRIAS
# ==========================================

def validar_variaveis_ambiente():
    """Valida se as variáveis obrigatórias de conexão foram carregadas."""
    variaveis = {
        "DB_HOST": DB_HOST,
        "DB_PORT": DB_PORT,
        "DB_NAME": DB_NAME,
        "DB_USER": DB_USER,
        "DB_PASS": DB_PASS,
    }

    variaveis_ausentes = [
        nome for nome, valor in variaveis.items()
        if not valor
    ]

    if variaveis_ausentes:
        raise EnvironmentError(
            "Variáveis de ambiente obrigatórias não configuradas: "
            + ", ".join(variaveis_ausentes)
        )

# ==========================================
# FUNÇÕES DE APOIO
# ==========================================

def obter_conexao_banco():
    """Cria e retorna a engine de conexão com o PostgreSQL usando SQLAlchemy."""
    url_conexao = URL.create(
        drivername="postgresql+psycopg2",
        username=DB_USER,
        password=DB_PASS,
        host=DB_HOST,
        port=int(DB_PORT),
        database=DB_NAME,
    )

    return create_engine(url_conexao, pool_pre_ping=True)


def extrair_dados_api():
    """Faz a requisição GET para a Brasil API e retorna os dados JSON."""
    logger.info("Iniciando extração da API: %s", API_URL)

    try:
        response = requests.get(API_URL, timeout=15)
        response.raise_for_status()
        dados = response.json()

        if not isinstance(dados, list):
            raise ValueError("Formato inesperado da API. Esperado: lista JSON.")

        if not dados:
            raise ValueError("API retornou lista vazia. Carga abortada.")

        logger.info("Extração concluída. %s registros encontrados.", len(dados))
        return dados

    except requests.exceptions.RequestException as erro:
        logger.exception("Erro na extração da API.")
        raise erro


# ==========================================
# FASE DE CARGA RAW
# ==========================================

def carregar_dados_raw(dados, engine):
    """Carrega os dados brutos nas tabelas raw do projeto."""
    logger.info("Iniciando persistência nas tabelas raw.")

    query_delete_raw = text("DELETE FROM brasil_api_raw.brasil_taxas")
    query_delete_integration = text("DELETE FROM brasil_api.tab_raw")

    query_insert_raw = text("""
        INSERT INTO brasil_api_raw.brasil_taxas 
        (ds_json, dt_ingestao)
        VALUES (:ds_json, :dt_ingestao)
    """)

    query_insert_integration = text("""
        INSERT INTO brasil_api.tab_raw
        (ds_json, dt_ingestao)
        VALUES (:ds_json, :dt_ingestao)
    """)

    query_log_sucesso = text("""
        INSERT INTO brasil_api.controle_pipeline
        (etapa, status, mensagem)
        VALUES (:etapa, :status, :mensagem)
    """)

    dt_ingestao = datetime.now()

    registros = [
        {
            "ds_json": json.dumps(item, ensure_ascii=False),
            "dt_ingestao": dt_ingestao,
        }
        for item in dados
    ]

    with engine.begin() as conexao:
        logger.info("Limpando tabelas de destino.")
        conexao.execute(query_delete_raw)
        conexao.execute(query_delete_integration)

        logger.info("Inserindo registros em brasil_api_raw.brasil_taxas.")
        conexao.execute(query_insert_raw, registros)

        logger.info("Inserindo registros em brasil_api.tab_raw.")
        conexao.execute(query_insert_integration, registros)

        conexao.execute(
            query_log_sucesso,
            {
                "etapa": "INGESTAO_RAW",
                "status": "SUCCESS",
                "mensagem": f"{len(registros)} registros carregados com sucesso.",
            },
        )

    logger.info("Carga concluída com sucesso. %s registros processados.", len(registros))


# ==========================================
# EXECUÇÃO PRINCIPAL
# ==========================================

def executar_ingestao():
    """Orquestra as etapas de extração e carga."""
    engine = None

    try:
        validar_variaveis_ambiente()

        engine = obter_conexao_banco()
        dados_api = extrair_dados_api()
        carregar_dados_raw(dados_api, engine)

    except Exception as erro:
        logger.exception("Falha no pipeline de ingestão.")
        raise erro

    finally:
        if engine:
            engine.dispose()


if __name__ == "__main__":
    executar_ingestao()