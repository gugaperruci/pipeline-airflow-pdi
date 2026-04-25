# ==========================================
# APACHE AIRFLOW
# ==========================================

# Utilizando a imagem oficial do Airflow 2.7.2

FROM apache/airflow:2.7.2

# ==========================================
# METADADOS DO PROJETO
# ==========================================

LABEL maintainer="Gustavo Vieira <gustavo.vieira@engenharia.tech>"
LABEL project="pipeline_brasil_taxas"
LABEL version="1.0.0"
LABEL description="Imagem customizada Airflow + Pentaho Data integration (PDI) + PostgreSQL para Engenharia de Dados"

# Alterando para ROOT para instalar dependências de sistema

USER root

# ==========================================
# VARIÁVEIS DE AMBIENTE
# ==========================================

ENV TZ=America/Sao_Paulo
ENV DEBIAN_FRONTEND=noninteractive

ENV PROJECT_HOME=/opt/airflow
ENV PDI_RELEASE=9.4.0.0-343
ENV PDI_HOME=/opt/pentaho/data-integration
ENV KETTLE_HOME=/home/airflow/.kettle
ENV PDI_JOB_HOME=/opt/airflow/pdi/JOB_BRASIL_TAXAS
ENV PYTHONPATH=/opt/airflow
ENV PATH="${PDI_HOME}:${PATH}"
ENV JAVA_HOME=/usr/lib/jvm/java-11-openjdk-amd64
ENV POSTGRES_JDBC_VERSION=42.6.0

# ==========================================
# DEPENDÊNCIAS DE SISTEMA
# ==========================================

# Configurando o timezone para o Brasil

RUN ln -snf /usr/share/zoneinfo/${TZ} /etc/localtime && \
    echo ${TZ} > /etc/timezone

# Instalando Java 11 e utilitários necessários

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    openjdk-11-jre-headless \
    wget \
    unzip && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# ==========================================
# PDI
# ==========================================

# Baixando e instalando o PDI

WORKDIR /opt/pentaho

RUN wget --tries=3 --timeout=30 \
        "https://github.com/ambientelivre/legacy-pentaho-ce/releases/download/pdi-ce-${PDI_RELEASE}/pdi-ce-${PDI_RELEASE}.zip" \
        -O "pdi-ce-${PDI_RELEASE}.zip" && \
    unzip -q "pdi-ce-${PDI_RELEASE}.zip" && \
    rm "pdi-ce-${PDI_RELEASE}.zip"

# Injetando o Driver JDBC do PostgreSQL na pasta lib do PDI

RUN wget --tries=3 --timeout=30 \
        "https://jdbc.postgresql.org/download/postgresql-${POSTGRES_JDBC_VERSION}.jar" \
        -P "${PDI_HOME}/lib/"

# Ajustando as permissões de execução e dono dos arquivos

RUN mkdir -p \
        /opt/airflow/dags \
        /opt/airflow/pdi \
        /opt/airflow/scripts \
        "${KETTLE_HOME}" && \
    chmod +x "${PDI_HOME}"/*.sh && \
    chown -R airflow: /opt/airflow /opt/pentaho "${KETTLE_HOME}"

# ==========================================
# DEPENDÊNCIAS PYTHON
# ==========================================

# Retornando para o usuário airflow

USER airflow

# Instalando bibliotecas Python para a fase de ingestão (otimizado sem cache)

RUN pip install --no-cache-dir pandas sqlalchemy psycopg2-binary requests

WORKDIR /opt/airflow