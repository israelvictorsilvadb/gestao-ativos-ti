# Gestão de Ativos de TI (SQLite + Python)

Modelagem e implementação de um banco de dados relacional para controle de inventário e empréstimos de equipamentos de TI em SQLite, integrado a um pipeline de ingestão automatizado em Python. A estrutura separa a definição do esquema (`sql/schema.sql`), as consultas analíticas (`sql/queries.sql`) e os scripts de carga (`src/`), permitindo recriar e popular o banco inteiro com um único comando.

## Diagrama ER（ER図）

![Diagrama ER - Gestão de Ativos de TI](./docs/er-diagram.png)

## Decisões de modelagem e regras no banco（設計のポイント）

### Normalização e separação de entidades
Em vez de manter dados repetidos em planilhas soltas, estruturei o banco na Terceira Forma Normal (3FN) dividindo o domínio em cinco tabelas: `departamentos`, `colaboradores`, `categorias_ativo`, `ativos` e `emprestimos`. Assim, alterações em centros de custo, cargos ou categorias são feitas em um único lugar sem gerar inconsistência.

### Travas de integridade no SGBD
Como o SQLite desativa chaves estrangeiras por padrão, o `sql/schema.sql` já inicia com `PRAGMA foreign_keys = ON;` e aplica `ON DELETE RESTRICT` nos relacionamentos para impedir exclusões acidentais de registros vinculados. Também defini restrições `CHECK` para bloquear valores de aquisição negativos, vida útil zerada, status inválidos e datas de devolução anteriores à retirada.

### Controle automático de status via triggers
Implementei três triggers na tabela `emprestimos` para gerenciar o ciclo de vida dos equipamentos direto no banco:
- `trg_valida_disponibilidade_emprestimo`: impede registrar um empréstimo em aberto se o ativo não estiver com status `DISPONIVEL`.
- `trg_marca_ativo_emprestado`: altera automaticamente o status do ativo para `EMPRESTADO` logo após a retirada.
- `trg_libera_ativo_devolvido`: retorna o status do ativo para `DISPONIVEL` assim que a coluna `data_devolucao_real` é preenchida.

### Índices para leitura
Criei 5 índices nas chaves estrangeiras (`id_departamento`, `id_categoria`, `id_ativo`, `id_colaborador`) e na coluna `ativos(status)` para evitar varredura completa nas tabelas durante consultas com `JOIN` e filtros de disponibilidade.

## Consultas prontas（ビュー）

Para evitar reescrever os mesmos `JOIN`s nas rotinas de conferência, deixei duas views criadas no banco (além de 5 consultas operacionais documentadas em `sql/queries.sql`):

- `vw_emprestimos_ativos`: cruza os empréstimos ainda não devolvidos com equipamentos, colaboradores e departamentos, calculando os dias em posse e sinalizando se a devolução está `NO PRAZO` ou `ATRASADO`.
- `vw_inventario_resumo`: consolida por categoria a quantidade total de equipamentos, a divisão por status (`DISPONIVEL`, `EMPRESTADO`, `MANUTENCAO`, `BAIXADO`) e o capital total investido.

## Estrutura do projeto（プロジェクト構成）

1. `sql/schema.sql`: DDL completo com criação das 5 tabelas, chaves, restrições `CHECK`, 5 índices, 3 triggers e 2 views analíticas.
2. `sql/queries.sql`: 5 consultas prontas para auditoria de atrasos, capital por categoria, alocação por departamento, histórico de custódia por patrimônio e controle de vida útil.
3. `dados_brutos/`: arquivos CSV de origem (`departamentos.csv`, `categorias.csv`, `colaboradores.csv`, `ativos.csv`, `emprestimos.csv`).
4. `src/`: scripts Python para criar o banco (`setup_db.py`), carregar cada tabela (`carregar_*.py`) e executar todo o fluxo na ordem das chaves estrangeiras (`run_pipeline.py`).
5. `docs/er-diagram.png`: diagrama Entidade-Relacionamento da modelagem.

## Como executar（実行方法）

1. Certifique-se de ter o **Python 3.10+** instalado (o projeto usa apenas bibliotecas padrão: `sqlite3`, `csv`, `pathlib` e `subprocess`).
2. Na raiz do projeto, execute o pipeline completo pelo terminal:
   ```bash
   python src/run_pipeline.py
   ```
3. O script recria o `ativos_ti.db` a partir do [schema.sql](./sql/schema.sql), importa todos os CSVs e exibe a conferência das views no terminal. Para explorar as consultas analíticas, abra o arquivo [queries.sql](./sql/queries.sql) no VS Code ou DBeaver.

---

Israel Silva（シルバ・イスラエル） — Graduando em Banco de Dados (UNINTER)