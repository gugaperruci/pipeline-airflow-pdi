from datetime import timedelta

import pendulum
from airflow import DAG
from airflow.operators.bash import BashOperator
from airflow.operators.python import PythonOperator

from scripts.ingestao_brasil_api_raw import executar_ingestao

# ==========================================
# CONFIGURAÇÕES PADRÃO DA DAG (ENGINEERING)
# ==========================================

default_args = {
    "owner": "engineering",
    "depends_on_past": False,
    "email_on_failure": False,
    "email_on_retry": False,
    "retries": 1,
    "retry_delay": timedelta(minutes=2),
}

# Timezone do Brasil
local_tz = pendulum.timezone("America/Sao_Paulo")

# ==========================================
# DEFINIÇÃO DA DAG
# ==========================================

with DAG(
    dag_id="dag_brasil_taxas",
    default_args=default_args,
    description="Pipeline Airflow + PDI: Ingestão Brasil API + Transformação Pentaho",
    start_date=pendulum.datetime(2023, 1, 1, tz=local_tz),
    schedule_interval="0 6 * * *",
    catchup=False,
    tags=["financeiro", "engineering", "medallion", "pentaho"],
) as dag:

    # ----------------------------------------------------------
    # TASK 1: Ingestão Python (Camada Raw/Bronze)
    # ----------------------------------------------------------

    # O script Python lê as variáveis de ambiente via os.getenv()
    # Usamos o BashOperator para chamar o Python do sistema operacional do container
    
    task_ingestao_raw = PythonOperator(
        task_id="t1_ingestao_python_api",
        python_callable=executar_ingestao,
    )

    # ----------------------------------------------------------
    # TASK 2: Transformação Pentaho PDI (Camadas Trt/Silver e Rfd/Gold)
    # ----------------------------------------------------------
    
    # Usamos o kitchen.sh porque estamos chamando um Job (.kjb)
    # Utilizaríamos o pan.sh se fossemos chamar um Transformation (.ktr)
    # O parâmetro -level=Detailed garante que os logs do PDI apareçam no Airflow
    
    task_transformacao_pentaho = BashOperator(
        task_id="t2_transformacao_pentaho_job",
        bash_command="""
            set -euo pipefail

            kitchen.sh \
            -file="/opt/airflow/pdi/JOB_BRASIL_TAXAS/JOB_BRASIL_TAXAS_001.kjb" \
            -param:G_HOST="$POSTGRES_SERVICE_HOST" \
            -param:G_PORT="$POSTGRES_SERVICE_PORT" \
            -param:G_DATABASE="$POSTGRES_SERVICE_DATABASE" \
            -param:G_USERNAME="$POSTGRES_SERVICE_USER" \
            -param:G_PASSWORD="$POSTGRES_SERVICE_PASSWORD" \
            -level=Detailed
        """,
    )

    # ==========================================
    # ORQUESTRAÇÃO (DEFINIÇÃO DE DEPENDÊNCIAS)
    # ==========================================

    task_ingestao_raw >> task_transformacao_pentaho