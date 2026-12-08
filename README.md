# Fiscal

Aplicação Spring Boot para gestão fiscal de clientes (empresas), com cadastro por CNPJ, regime tributário e anexos do Simples Nacional.

> **Status:** em estágio inicial. Existem apenas o ponto de entrada da aplicação e o schema do banco; ainda não há entidades, repositórios nem endpoints.

## Stack

| Item | Tecnologia |
|------|------------|
| Linguagem | Java 25 (toolchain do Gradle) |
| Framework | Spring Boot 4.2.0 |
| Web | Spring WebMVC |
| Persistência | Spring Data JPA + Hibernate |
| Banco de dados | SQLite (`org.xerial:sqlite-jdbc` + `hibernate-community-dialects`) |
| Migrações | Liquibase |
| Utilitários | Lombok |
| Build | Gradle (wrapper incluso) |

## Pré-requisitos

- JDK 25 (o Gradle também consegue provisionar via toolchain, se configurado)
- Nenhuma instalação de banco é necessária: o SQLite roda embarcado em arquivo

## Como executar

```bash
./gradlew bootRun
```

Na primeira execução o Liquibase cria o arquivo do banco e aplica as migrações automaticamente.

### Outros comandos

```bash
./gradlew build                                              # compila e testa
./gradlew test                                               # todos os testes
./gradlew test --tests com.wittho.fiscal.FiscalApplicationTests   # uma classe
./gradlew test --tests 'com.wittho.fiscal.SomeTest.someMethod'    # um método
```

Não há linter nem formatter configurados.

## Configuração

Definida em `src/main/resources/application.yaml`.

| Variável de ambiente | Padrão | Descrição |
|----------------------|--------|-----------|
| `FISCAL_DB_PATH` | `./data/fiscal_db.db` | Caminho do arquivo SQLite |

Pontos relevantes:

- A URL do datasource é `jdbc:sqlite:<FISCAL_DB_PATH>?foreign_keys=on`; as chaves estrangeiras ficam habilitadas (o SQLite as desativa por padrão).
- `spring.jpa.hibernate.ddl-auto` está como `none`: **o schema pertence exclusivamente ao Liquibase**. Qualquer alteração de tabela deve virar uma nova migração.
- O diretório `data/` está no `.gitignore`; o banco local não é versionado.

## Banco de dados

As migrações ficam em `src/main/resources/db/changelog/`:

- `db.changelog-master.yaml` — usa `includeAll` sobre `db/changelog/changes/`, então toda migração nova é detectada automaticamente (ordem alfabética do nome do arquivo).
- `changes/001-create_tables_cliente_anexo.sql` — migração inicial, em SQL formatado do Liquibase.

### Modelo

```
cliente 1 ──< cliente_anexo >── 1 anexo
```

**`cliente`**

| Coluna | Tipo | Regras |
|--------|------|--------|
| `id` | INTEGER | PK, autoincremento |
| `razao_social` | VARCHAR(150) | obrigatório |
| `cnpj` | VARCHAR(14) | obrigatório, único, exatamente 14 caracteres |
| `regime_tributario` | VARCHAR(30) | obrigatório; `MEI`, `SIMPLES_NACIONAL`, `LUCRO_PRESUMIDO` ou `LUCRO_REAL` |
| `email` | VARCHAR(254) | opcional |
| `ativo` | BOOLEAN | obrigatório, padrão `true` |
| `criado_em` | TIMESTAMP | obrigatório, padrão `CURRENT_TIMESTAMP` |

**`anexo`** — tabela de domínio, já populada com os anexos `I`, `II`, `III`, `IV` e `V`.

| Coluna | Tipo | Regras |
|--------|------|--------|
| `id` | INTEGER | PK, autoincremento |
| `codigo` | VARCHAR(3) | obrigatório, único |

**`cliente_anexo`** — associação N:N entre cliente e anexo (PK composta `cliente_id` + `anexo_id`). A exclusão de um cliente ou anexo remove as associações em cascata.

### Criando uma nova migração

1. Adicione um arquivo em `src/main/resources/db/changelog/changes/`, com prefixo numérico crescente (ex.: `002-descricao.sql`).
2. Comece com `--liquibase formatted sql` e declare um `--changeset autor:id`.
3. Nunca edite uma migração já aplicada; crie uma nova.

## Estrutura do projeto

```
src/
├── main/
│   ├── java/com/wittho/fiscal/
│   │   └── FiscalApplication.java      # entry point
│   └── resources/
│       ├── application.yaml
│       └── db/changelog/               # migrações Liquibase
└── test/
    └── java/com/wittho/fiscal/
        └── FiscalApplicationTests.java # teste de carga do contexto
```

## Fluxo de branches

- `main`: branch principal
- `develop`: branch de desenvolvimento atual
