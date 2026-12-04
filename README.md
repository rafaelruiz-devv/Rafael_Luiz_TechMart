# 🛒 TechMart — Sistema de Gestão Corporativa e Inteligência de Dados (SQL)

![MySQL](https://shields.io)
![Database](https://shields.io)
![Security](https://shields.io)
![Status](https://shields.io)

Projeto completo de engenharia e administração de banco de dados relacional desenvolvido para a rede varejista fictícia **TechMart**. O sistema cobre desde o levantamento de regras de negócio e modelagem normalizada na **3ª Forma Normal (3FN)** até a construção de relatórios executivos, automações reativas com *Triggers* e *Stored Procedures*, controle de acesso baseado em papéis (RBAC) e plano de recuperação de desastres (*Backup & Recovery*).

---

## 📋 Índice

- [🎯 Visão Geral do Projeto](#-visão-geral-do-projeto)
- [🏗️ Etapa 1 (Sprint 1): Arquitetura e Modelagem (DDL)](#️-etapa-1-sprint-1-arquitetura-e-modelagem-ddl)
- [📥 Etapa 2 (Sprint 2): Carga de Dados e Inteligência de Negócio (DML & DQL)](#-etapa-2-sprint-2-carga-de-dados-e-inteligência-de-negócio-dml--dql)
- [⚙️ Etapa 3 (Sprint 3): Automação, Segurança e Contingência](#️-etapa-3-sprint-3-automação-segurança-e-contingência)
- [📂 Estrutura Sugerida do Repositório](#-estrutura-sugerida-do-repositório)
- [🚀 Como Executar o Projeto](#-como-executar-o-projeto)

---

## 🎯 Visão Geral do Projeto

A **TechMart** é uma empresa nacional do setor de tecnologia que necessitava centralizar suas operações comerciais, controle de estoque, folha de pagamento e rastreabilidade de ações em um banco de dados corporativo (`db_techmart`) robusto, íntegro e seguro.

O desenvolvimento foi dividido em **3 Sprints evolutivas**:
1. **Fundação Estrutural:** Criação do schema, tabelas, chaves primárias/estrangeiras, restrições de integridade e log de auditoria.
2. **Operação e BI (Business Intelligence):** População respeitando integridade referencial e criação de 10 consultas analíticas estratégicas para a diretoria.
3. **Automação, Segurança e Continuidade:** Implementação de regras de negócio no motor do banco, blindagem de estoque, gestão de privilégios e testes de contingência.

---

## 🏗️ Etapa 1 (Sprint 1): Arquitetura e Modelagem (DDL)

O banco de dados `db_techmart` foi projetado rigorosamente na **3ª Forma Normal (3FN)** para eliminar redundâncias e anomalias de atualização, composto por **10 tabelas** inter-relacionadas:

| Domínio | Tabelas | Regras de Negócio e Integridade Aplicadas |
| :--- | :--- | :--- |
| **Atuação Geográfica** | `regioes`, `filiais` | Códigos automáticos, unicidade de nomes de regiões e lojas, e vínculo obrigatório de cada filial a uma região. |
| **Pessoas e Liderança** | `departamentos`, `colaboradores` | E-mail corporativo único (`UNIQUE`), lotação obrigatória em filial, departamento opcional para *trainees* (`NULL`) e **auto-relacionamento** para hierarquia de supervisão. |
| **Carteira de Clientes** | `clientes` | Validação de tipo de pessoa (`PF` ou `PJ` via `CHECK`) e bloqueio de duplicidade de CPF/CNPJ (`UNIQUE`). |
| **Catálogo e Estoque** | `categorias`, `produtos` | Nomes comerciais únicos e valor padrão zero (`DEFAULT 0`) para quantidade inicial em estoque. |
| **Operação de Vendas** | `pedidos`, `itens_pedido` | Suporte a vendas identificadas ou anônimas no balcão (`id_cliente` anulável), valor total iniciado em zero e chave composta/relacional nos itens com registro do preço praticado na venda. |
| **Rastreabilidade** | `log_auditoria_operacoes` | Registro automático sequencial com `TIMESTAMP`, tipo de operação, descrição do evento e identificação do usuário executor (`CURRENT_USER()`). |

---

## 📥 Etapa 2 (Sprint 2): Carga de Dados e Inteligência de Negócio (DML & DQL)

### Carga Inicial (DML)
Inserção ordenada de dados respeitando a hierarquia das chaves estrangeiras:
* **3 Regiões** (Sudeste, Sul, Nordeste) e **4 Filiais** (SP, RJ, PR, PE).
* **4 Departamentos** (incluindo departamento recém-criado sem funcionários para testes de *JOIN*).
* **8 Colaboradores** distribuídos em múltiplos níveis hierárquicos (da Diretoria Geral ao Trainee).
* **6 Clientes** (PF e PJ, incluindo clientes ativos e inativos/prospects).
* **4 Categorias** (incluindo categoria vazia) e **6 Produtos**.
* **6 Pedidos** (vendas corporativas, varejo PF e venda anônima no balcão).

### Relatórios Executivos Desenvolvidos (DQL)
Foram construídas **10 consultas analíticas** aplicando recursos avançados de SQL:
1. **Desempenho das Lojas:** Agregação (`COUNT`, `SUM`, `AVG`) e ordenação decrescente por faturamento.
2. **Capital Parado em Estoque:** Cálculo financeiro de inventário com filtragem de grupos via `HAVING > 25000`.
3. **Auditoria de Vendas Identificadas:** `INNER JOIN` múltiplo excluindo vendas anônimas de balcão.
4. **Custo de Pessoal por Área:** Uso de `LEFT JOIN` para contabilizar headcount e folha salarial, exibindo inclusive setores vazios.
5. **Revisão do Catálogo:** Uso explícito de `RIGHT JOIN` (produtos à esquerda, categorias à direita) para listar categorias sem produtos.
6. **Mapa de Liderança (Organograma):** `SELF JOIN` na tabela `colaboradores` vinculando subordinados aos seus respectivos gestores.
7. **Salários Acima do Padrão:** Subconsulta escalar (`Subquery`) comparando salários individuais com a média global da empresa.
8. **Segmentação de Marketing (Ativos vs. Inativos):** Consultas utilizando `EXISTS` (fidelização) e `NOT EXISTS` (reativação).
9. **Mapeamento Geográfico Unificado:** Empilhamento de dados de clientes e filiais utilizando `UNION ALL` com coluna identificadora de origem.
10. **Premiação de Vendedores Destaque:** Uso de **CTE (`WITH`)** para consolidar vendas por colaborador e filtrar performance acima da média da equipe.

---

## ⚙️ Etapa 3 (Sprint 3): Automação, Segurança e Contingência

### 1. Rotinas Programáveis (Stored Procedures & Functions)
* **`sp_aplicar_desconto_categoria(id_cat, percentual)`**:
  * Valida a trava de segurança da diretoria (rejeita percentuais $\le 0\%$ ou $> 50\%$ utilizando `SIGNAL SQLSTATE '45000'`).
  * Atualiza os preços em lote e registra automaticamente no `log_auditoria_operacoes` a quantidade exata de itens remarcados (`ROW_COUNT()`).
* **`fn_classificar_fidelidade_cliente(id_cli)`**:
  * Função determinística para uso direto em consultas `SELECT`, categorizando clientes em:
    * `DIAMANTE`: Acima de R$ 10.000,00
    * `OURO`: De R$ 2.000,00 até R$ 10.000,00
    * `PRATA`: De R$ 1,00 até R$ 1.999,99
    * `PROSPECT (SEM COMPRAS)`: Sem histórico de pedidos

### 2. Blindagem Reativa (Triggers)
* **`BEFORE INSERT` em `itens_pedido` (Barreira Contra Furo de Estoque):** Bloqueia a venda via `SIGNAL SQLSTATE` caso a quantidade solicitada exceda o estoque disponível e preenche automaticamente o preço unitário com o valor de tabela caso seja informado como zero ou nulo.
* **`AFTER INSERT` em `itens_pedido` (Baixa e Faturamento):** Deduz a quantidade do estoque do produto, incrementa o valor total na tabela `pedidos` e grava o evento na auditoria.
* **`AFTER DELETE` em `itens_pedido` (Estorno e Devolução):** Devolve os itens cancelados ao estoque, abate o valor da nota do pedido e registra o estorno na auditoria.

### 3. Controle de Acesso e Auditoria (DCL)
Implementação do princípio do menor privilégio com 3 perfis locais (`localhost`):
* **`admin_dba`**: Controle total (`ALL PRIVILEGES`) com permissão de delegação (`WITH GRANT OPTION`).
* **`gerente_comercial`**: Permissão de leitura (`SELECT`) e execução (`EXECUTE`) das rotinas de desconto e fidelidade *(após revisão de auditoria, teve o privilégio `UPDATE` na tabela `produtos` revogado via `REVOKE` para impedir alterações manuais de preço)*.
* **`operador_pdv`**: Acesso restrito ao frente de caixa (`SELECT` em produtos/clientes e `SELECT, INSERT` apenas em pedidos e itens), bloqueado contra exclusões ou alterações de preços.

### 4. Contingência e Recuperação de Desastres (Backup & Recovery)
* Exportação completa da estrutura, dados, rotinas e gatilhos via utilitário `mysqldump` (`--routines --triggers`) gerando o artefato `backup_db_techmart_full.sql`.
* Simulação controlada de perda total (`DROP DATABASE db_techmart`) seguida de restauração integral e validação de funcionamento das regras reativas.

---

## 📂 Estrutura Sugerida do Repositório

```text
📦 techmart-database-system
 ┣ 📜 01_ddl_criacao_banco_techmart.sql       # Sprint 1: Schema, tabelas e constraints (3FN)
 ┣ 📜 02_dml_carga_inicial_dados.sql        # Sprint 2: Inserts ordenados de homologação
 ┣ 📜 03_dql_relatorios_diretoria.sql       # Sprint 2: As 10 consultas analíticas de BI
 ┣ 📜 04_automacao_procedures_triggers.sql  # Sprint 3: Procedures, Functions e Triggers
 ┣ 📜 05_dcl_seguranca_usuarios.sql         # Sprint 3: Criação de perfis, GRANT e REVOKE
 ┣ 📜 backup_db_techmart_full.sql           # Sprint 3: Dump completo de contingência
 ┗ 📜 README.md                             # Documentação oficial do projeto
```

---

## 🚀 Como Executar o Projeto

1. **Pré-requisitos:** Tenha o **MySQL Server 8.0+** (ou MariaDB equivalente) e um cliente SQL (MySQL Workbench, DBeaver ou CLI) instalados.
2. **Clonar o repositório:**
   ```bash
   git clone https://github.com
   cd techmart-database-system
   ```
3. **Executar os scripts na ordem sequencial:**
   * Rode `01_ddl_criacao_banco_techmart.sql` para estruturar o banco `db_techmart`.
   * Rode `02_dml_carga_inicial_dados.sql` para popular os registros iniciais.
   * Execute `03_dql_relatorios_diretoria.sql` para visualizar os indicadores gerenciais.
   * Rode `04_automacao_procedures_triggers.sql` e `05_dcl_seguranca_usuarios.sql` para ativar as regras automáticas e permissões.
4. **Testar Contingência (Opcional):**
   ```bash
   # Gerar backup completo com rotinas e triggers
   mysqldump -u root -p --routines --triggers --databases db_techmart > backup_db_techmart_full.sql

   # Simular desastre (apagar banco) e restaurar a partir do arquivo de segurança
   mysql -u root -p -e "DROP DATABASE IF EXISTS db_techmart;"
   mysql -u root -p < backup_db_techmart_full.sql
   ```

---

## 🗺️ Modelo Entidade-Relacionamento (DER)

O GitHub renderiza automaticamente o diagrama abaixo com a estrutura das **10 tabelas** e seus relacionamentos na **3FN**:

```mermaid
erDiagram
    REGIOES ||--o{ FILIAIS : possui
    FILIAIS ||--o{ COLABORADORES : lota
    DEPARTAMENTOS ||--o{ COLABORADORES : aloca
    COLABORADORES ||--o{ COLABORADORES : supervisiona
    FILIAIS ||--o{ PEDIDOS : registra
    COLABORADORES ||--o{ PEDIDOS : atende
    CLIENTES ||--o{ PEDIDOS : realiza
    PEDIDOS ||--|{ ITENS_PEDIDO : contem
    PRODUTOS ||--o{ ITENS_PEDIDO : compoe
    CATEGORIAS ||--o{ PRODUTOS : classifica

    REGIOES {
        int id_regiao PK
        varchar nome_regiao UK
    }

    FILIAIS {
        int id_filial PK
        varchar nome_filial UK
        varchar cidade
        int id_regiao FK
    }

    DEPARTAMENTOS {
        int id_departamento PK
        varchar nome_departamento UK
    }

    COLABORADORES {
        int matricula PK
        varchar nome_completo
        varchar email_corporativo UK
        varchar cargo
        decimal salario_mensal
        int id_filial FK
        int id_departamento FK
        int id_supervisor FK
    }

    CLIENTES {
        int id_cliente PK
        varchar nome_razao_social
        varchar documento UK
        char tipo_pessoa
        varchar cidade
    }

    CATEGORIAS {
        int id_categoria PK
        varchar nome_categoria UK
    }

    PRODUTOS {
        int id_produto PK
        varchar nome_comercial UK
        decimal preco_unitario
        int estoque_atual
        int id_categoria FK
    }

    PEDIDOS {
        int id_pedido PK
        date data_pedido
        int id_filial FK
        int id_colaborador FK
        int id_cliente FK
        decimal valor_total
    }

    ITENS_PEDIDO {
        int id_pedido PK, FK
        int id_produto PK, FK
        int quantidade
        decimal preco_praticado
    }

    LOG_AUDITORIA_OPERACOES {
        int id_log PK
        datetime data_hora
        varchar tipo_operacao
        text descricao
        varchar usuario_executor
    }
```

---

## 🧪 Roteiro de Validação (Testes de Homologação)

Caso queira demonstrar o funcionamento das travas de segurança e automações da **Sprint 3**, execute os cenários de teste abaixo:

* **Teste de Trava de Desconto Abusivo:**
  ```sql
  -- Deve retornar erro bloqueando desconto acima de 50%
  CALL sp_aplicar_desconto_categoria(1, 60.00);
  ```
* **Teste de Desconto Válido + Auditoria:**
  ```sql
  -- Aplica 10% de desconto na categoria Hardware e registra no log
  CALL sp_aplicar_desconto_categoria(1, 10.00);
  SELECT * FROM log_auditoria_operacoes;
  ```
* **Teste de Consulta com Classificador de Fidelidade:**
  ```sql
  SELECT id_cliente, nome_razao_social, fn_classificar_fidelidade_cliente(id_cliente) AS nivel_fidelidade
  FROM clientes;
  ```
* **Teste de Bloqueio de Furo de Estoque (Trigger):**
  ```sql
  -- Deve falhar pois existem apenas 10 unidades disponíveis do Switch (ID 1005)
  INSERT INTO itens_pedido (id_pedido, id_produto, quantidade, preco_praticado)
  VALUES (5001, 1005, 999, 1500.00);
  ```

---

## 👨‍💻 Autor

Desenvolvido por **[Rafael Luiz Soares Ruiz]** — Conecte-se comigo no [LinkedIn](https://linkedin.com) ou confira outros projetos no [GitHub](https://github.com)!