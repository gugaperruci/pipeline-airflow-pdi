# Desafio de Engenharia de Dados: Pipeline Airflow & Pentaho

Este projeto foi desenvolvido para demonstrar a criação de um arquitetura de pipeline de dados resiliente em um ecossitema conteinerizado, aplicando práticas reais de vivência em Engenharia de Dados.

# Objetivo do Projeto

O objetivo é movimentar dados entre uma origem (API) e um banco de dados PostgreSQL (Data Warehouse), utilizando o Apache Airflow como orquestrador e o Pentaho Data Integration (PDI) como motor de transformação.

- O projeto também garante:
    - **Segurança**: Abstração das credenciais e senhas.
    - **Controle de Acessos (RBAC)**: Separação entre usuário de metadados do Airflow, usuário de serviço do pipeline e usuário convidado para consulta dos dados.
    - **Idempotência**: O pipeline pode ser executado múltiplas vezes no mesmo dia sem gerar duplicidade de dados.
    - **Isolamento de Ambiente**: Infraestrutura plug-and-play baseada em Docker.

# Tecnologias Utilizadas

- **Apache Airflow**: Utilizado para realizar a orquestração e agendamento.
- **Python**: Utilizado para criar a DAG e script de ingestão.
- **Pentaho Data Integration (PDI)**: Utilizado para realizar o processamento e a transformação dos dados.
- **PostgreSQL**: Utilizado como Data Warehouse para persistir os dados.
- **Docker & Docker Compose**: Utilizado para criar a infraestrutura de containerização de todos os serviços.

# Arquietetura do Pipeline de Dados

O projeto atende ao fluxo original solicitado no desafio e adiciona uma organização em camadas da Medallion Architecture, sem alterar os requisitos obrigatórios.

O pipeline executa:
1. **Ingestão RAW**:
    - O Airflow executa uma tarefa Python responsável por consumir a Brasil API.
    - Os dados são persistidos sem transformação em `brasil_api.tab_raw`.
    - Como fluxo adicional, os mesmos dados também são gravados em `brasil_api_raw.brasil_taxas`, representando a camada bronze.

2. **Transformação com PDI**:
    - O Airflow executa uma tarefa Bash que chama o `kitchen.sh`.
    - O `kitchen.sh` executa o Job principal do Pentaho (`.kjb`).
    - O Job orquestra as transformações `.ktr`.

3. **Persistência dos dados tratados**:
    - O fluxo obrigatório grava os dados transformados em `brasil_api.tab_final`.
    - O fluxo adicional grava dados tratados em `brasil_api_trt.brasil_taxas` e dados refinados em `brasil_api_rfd.brasil_taxas`.

**Fluxo de Execução**:
- `PythonOperator`: Consome a API, extrai o JSON e salva os dados brutos.
- `BashOperator`: Executa o Job do Pentaho via `kitchen.sh`.
- `Pentaho Data Integration`: Lê a camada raw, transforma os dados e grava as tabelas finais.

# Origem dos Dados

- **API**: Brasil API
- **URL**: https://brasilapi.com.br/
- **Endpoint**: taxas/v1

# Estrutura do Projeto
```text
pipeline_airflow_pdi/
├── README.md
├── .env.example                        # Template das variáveis de ambiente
├── .env                                # Arquivo local de variáveis de ambiente
├── .gitignore                          # Arquivos e diretórios ignorados pelo Git
├── docker-compose.yaml                 # Orquestração dos containers
├── Dockerfile                          # Imagem customizada Airflow + Pentaho PDI
│
├── dags/
│   └── dag_brasil_taxas.py             # DAG principal do Airflow
│
├── scripts/
│   └── ingestao_brasil_api_raw.py      # Script Python de ingestão da Brasil API para camada raw
│
├── pdi/
│   └── JOB_BRASIL_TAXAS/
│       ├── JOB_BRASIL_TAXAS_001.kjb    # Job principal do Pentaho executado pelo Airflow
│       ├── KTR_BRASIL_TAXAS_001.ktr    # Transformação principal: brasil_api.tab_raw > brasil_api.tab_final
│       ├── KTR_BRASIL_TAXAS_002.ktr    # Transformação SQL: brasil_api_raw.brasil_taxas > brasil_api_trt.brasil_taxas
│       └── KTR_BRASIL_TAXAS_003.ktr    # Transformação SQL: brasil_api_trt.brasil_taxas > brasil_api_rfd.brasil_taxas
│
└── sql/
    └── init.sql                        # Criação de schemas, tabelas e usuários do banco
```

# Como Executar o Projeto
1. Clone o repositório.

    HTTPS

    `git clone https://github.com/SEU-USUARIO/pipeline_airflow_pdi.git`

    SSH
    
    `git clone git@github.com:SEU-USUARIO/pipeline_airflow_pdi.git`

2. Acesso o diretório do projeto.

    `cd pipeline_airflow_pdi`

3. Crie o arquivo de variáveis de ambiente a partir do template:
    - Copie o arquivo `.env.example` para `.env`.
        
        `cp .env.example .env`

4. Suba a infraestrutura:
    
    `docker-compose up -d --build`.

5. Acesse a interface do Airflow no navegador:

    http://localhost:8080
    
    Credenciais de acesso:

    - **Username**: guest
    - **Password**: guest_p4ssw0rd

    Ative a DAG `dag_brasil_taxas` e execute manualmente, caso deseje validar o pipeline imediatamente.

# Validar os Dados

Após a execução da DAG com sucesso, você pode consultar o banco de dados.

- Acesse o banco de dados.
    - Credenciais de Leitura 
        - **Host**: localhost
        - **Port**: 5432
        - **Database**: dw_engineering
        - **Username**: usr_guest_engineering
        - **Password**: guest_p4ssw0rd

- Scripts de Validação:
    ```sql
    -- Fluxo original
    select * from brasil_api.tab_raw;
    select * from brasil_api.tab_final;
    -- Fluxo adicional
    select * from brasil_api_raw.brasil_taxas;
    select * from brasil_api_trt.brasil_taxas;
    select * from brasil_api_rfd.brasil_taxas;
    ```

# Considerações Finais

Este projeto foi desenvolvido para demonstrar a criação de uma arquitetura de pipeline de dados resiliente em um ecossistema conteinerizado, aplicando práticas reais de Engenharia de Dados.
