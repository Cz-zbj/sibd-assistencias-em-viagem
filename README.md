# Roadside Assistance — Database Design

Group project for the course **Information Systems and Databases** (*Sistemas de Informação e Bases de Dados*, SIBD),
BSc in Computer Engineering, Faculty of Sciences of the University of Lisbon (FCUL), academic year 2026/2027.

The project designs a relational database for a car club's roadside-assistance service, going from a
conceptual **entity-relationship model** to an **Oracle SQL schema** with integrity constraints and sample data,
then to **SQL queries** that answer business questions about the data, and finally to a **PL/SQL package**
for data management, with a **physical-design optimization** (index) measured with execution plans and timings.

> The project itself was written in Portuguese, so table names, column names and comments in the code are in Portuguese.

## Problem domain

A car club wants to manage the roadside-assistance requests made by its members. The system stores:

- **Members** (*sócios*) and **mechanics** (*mecânicos*), who are both people, with tax number (NIF), ID card number (NIC), mobile phone, date of birth, etc.;
- **Members' vehicles**, including ownership history (a vehicle can change owners and even return to a previous owner);
- **Assistance vehicles** and the **shifts** (*turnos*) in which each mechanic drives them;
- **Assistance requests** (*pedidos de assistência*), identified by the member and a sequence number,
  which go through the states `ASSISTÊNCIA PEDIDA` (requested) → `ASSISTÊNCIA EM CURSO` (in progress) → `ASSISTÊNCIA CONCLUÍDA` (completed)
  once they are assigned to a mechanic on shift.

## Repository structure

```
.
├── etapa1-modelo-conceptual/
│   ├── EA.drawio                 # Entity-relationship diagram (draw.io source)
│   └── EA-RIA.pdf                # Diagram + additional integrity constraints
├── etapa2-modelo-relacional/
│   └── SIBD-2627-G06-E2.sql      # DROP / CREATE TABLE / INSERT INTO (Oracle)
├── etapa3-consultas-sql/
│   ├── SIBD-2627-G06-E3.sql      # The four SQL queries (submitted version)
│   └── test/
│       └── SIBD-2627-G06-dados.sql  # Test data used to validate the queries
├── etapa4-pacote-plsql/
│   ├── PKG_CLUBE.PKS             # Package specification (+ list of exceptions)
│   ├── PKG_CLUBE.PKB             # Package body
│   ├── PKG_CLUBE.SQL             # Demonstration script
│   └── PKG_CLUBE.TXT             # Performance optimization (execution plans + timings)
├── docs/
│   ├── etapa1-diagrama-ea.png       # ER diagram image (light theme)
│   └── etapa1-diagrama-ea-dark.png  # ER diagram image (dark theme)
└── README.md
```

## Stages

| Stage | Content | Status |
|---|---|---|
| 1 — Conceptual model | Entity-relationship diagram and additional integrity constraints | ✅ Done |
| 2 — Relational model | Translation into a relational schema with SQL DDL, constraints, and sample data with SQL DML | ✅ Done |
| 3 — SQL queries | Four data requests translated into SQL queries, validated with test data | ✅ Done |
| 4 — PL/SQL and physical design | PL/SQL package for data management, demonstration script, and query optimization with an index | ✅ Done |

### Stage 1 — Conceptual model

Entity-relationship diagram designed by the group in draw.io, together with the
additional integrity constraints (*RIA — restrições de integridade adicionais*) that cannot be
expressed graphically (see [`EA-RIA.pdf`](etapa1-modelo-conceptual/EA-RIA.pdf)).

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/etapa1-diagrama-ea-dark.png">
  <img alt="Entity-relationship diagram" src="docs/etapa1-diagrama-ea.png">
</picture>

### Stage 2 — Relational model

> In this stage, the starting point was a **reference ER diagram provided by the teaching staff**
> (not our Stage 1 diagram), so table names and structure follow that reference diagram.
> Some parts of it (addresses and bases) were left out of this stage by the assignment.

The script creates 10 tables:

| Table | Description |
|---|---|
| `pessoa` | Person — data shared by members and mechanics (key: `nif`) |
| `socio` | Member — specialization of `pessoa` (ISA) |
| `mecanico` | Mechanic — specialization of `pessoa` (ISA) |
| `veiculo` | Vehicle — data shared by all vehicles (key: `matricula`, the licence plate) |
| `veiculo_socio` | Member's vehicle — specialization of `veiculo` (ISA) |
| `veiculo_assistencia` | Assistance vehicle — specialization of `veiculo` (ISA) |
| `possui` | Ownership periods of a vehicle by a member |
| `turno` | Shift of a mechanic with an assistance vehicle |
| `pedido_assistencia` | Assistance request — weak entity of `socio` (key: `socio` + `numero_seq`) |
| `atribuido` | Assignment of a request to a shift, with start and end times |

```mermaid
erDiagram
    pessoa ||--o| socio : "ISA"
    pessoa ||--o| mecanico : "ISA"
    veiculo ||--o| veiculo_socio : "ISA"
    veiculo ||--o| veiculo_assistencia : "ISA"
    socio ||--o{ possui : "owns"
    veiculo_socio ||--o{ possui : "owned in"
    mecanico ||--o{ turno : "works"
    veiculo_assistencia ||--o{ turno : "used in"
    socio ||--o{ pedido_assistencia : "makes"
    veiculo_socio |o--o{ pedido_assistencia : "for"
    pedido_assistencia ||--o| atribuido : "assigned"
    turno ||--o{ atribuido : "during"
```

**Implemented integrity constraints** (named with prefixes such as `pk_`, `fk_`, `un_`, `ck_`, `nn_`,
and annotated with the number of the corresponding constraint from the conceptual model):

- Primary, foreign and candidate keys (`UNIQUE`), e.g. ID card number and mobile phone must be unique;
- Value domains with `CHECK`, e.g. gender, vehicle type, request state;
- Format validation with `REGEXP_LIKE`: Portuguese licence plates (`LL-DD-DD`, `DD-DD-LL`, …)
  and Portuguese mobile numbers (starting with `91`, `92`, `93`, `96`);
- Date consistency within the same row, e.g. an assistance must start after its shift starts.

Constraints that **cannot be enforced** with `CHECK` / `UNIQUE` / keys alone
(because they involve several rows, several tables, or the current date) are listed in a comment
at the top of the script, e.g. a mechanic's shifts must not overlap.

### Stage 3 — SQL queries

> In this stage, the starting point was a **simplified relational schema provided by the teaching staff**
> (not our Stage 2 schema). It has only four tables:

| Table | Description |
|---|---|
| `socio` | Member (`numero`, `nome`, `genero`, `nascimento`) |
| `veiculo` | Vehicle owned by a member (`matricula`, `marca`, `modelo`, `ano`, `cor`, `socio`) |
| `turno` | Shift of a mechanic (`id`, `mecanico`, `desde`, `ate`) |
| `pedido` | Assistance request for a vehicle (`veiculo`, `data`, `problema`, `estado`, `turno`, `desde`, `ate`) |

```mermaid
erDiagram
    socio ||--o{ veiculo : "owns"
    veiculo ||--o{ pedido : "for"
    turno |o--o{ pedido : "assigned to"
```

The four data requests and the main SQL techniques used to answer them:

| # | Data request (summary) | Main techniques |
|---|---|---|
| 1 | Female members born in 1990 with a silver Opel Corsa, whose requests (2016–2026) were handled by mechanic 1675, with the vehicle's age at each request | Joins across four tables, `TO_CHAR` on dates, computed column, multi-column `ORDER BY` |
| 2 | Members whose name starts with D or M, with at most five flat-tyre requests between 12:00 and 18:00, and no *Evening Orchid* vehicle | `LIKE`, `NOT IN` subqueries, `GROUP BY` + `HAVING` |
| 3 | Members who "know" every mechanic (requests handled by all of them, each lasting at most one hour) and own more vehicles than average | Relational division with double `NOT EXISTS`, `AVG(COUNT(*))` in `HAVING`, date arithmetic |
| 4 | Members with the most requests in each year, separately for women and men, including ties | `GROUP BY` year and gender, correlated subquery with `>= ALL` |

All queries follow the course guidelines: they must run without errors, avoid unnecessary tables and
subqueries, and use `DISTINCT` only when it is really needed (none of the four needed it).

**Testing.** The file [`test/SIBD-2627-G06-dados.sql`](etapa3-consultas-sql/test/SIBD-2627-G06-dados.sql)
fills the four tables with hand-made test data. For each query it includes rows that **should** appear
and rows that differ in **exactly one condition** and should **not** appear (for example, a member born in 1991,
a vehicle with a different colour, an assistance that took two hours, a tie between two members in the same year).
Comments in the file state the expected outcome of each case.

### Stage 4 — PL/SQL package and physical design

> This stage uses the same simplified four-table schema as Stage 3.

**The `pkg_clube` package** groups all data-management operations, so that every insertion and removal
goes through the same business rules:

| Subprogram | What it does |
|---|---|
| `regista_socio` → `NUMBER` | Registers a member and returns the automatically assigned number; the member must be at least 16 (RIA-06) |
| `regista_veiculo` | Registers a member's vehicle; the year of manufacture cannot be in the future (RIA-07) |
| `regista_turno` → `NUMBER` | Registers a mechanic's shift and returns its ID; shifts of the same mechanic cannot overlap (RIA-11) |
| `regista_pedido` | One procedure, three modes, chosen by which arguments are given: new request (`PEDIDA`) → assigned to a shift (`EM CURSO`) → finished (`CONCLUÍDA`). The assistance must fit inside the shift (RIA-15, RIA-17) and cannot overlap another assistance of the same mechanic |
| `remove_pedido`, `remove_turno`, `remove_veiculo`, `remove_socio` | Remove data in cascade, each one delegating to the next (`remove_socio` → `remove_veiculo` → `remove_pedido`); an exception is raised if the data does not exist (`SQL%ROWCOUNT`) |
| `lista_veiculos` → `SYS_REFCURSOR` | Returns an open cursor with a member's vehicles from a given year onwards |

Main design decisions:

- **Declarative constraints are not repeated in code.** Rules already enforced by `CHECK`, `NOT NULL`,
  keys and foreign keys are left to the database; the package only checks rules that need several rows or the current date.
- **Readable error messages.** A private procedure, `trata_excecao_declarativa`, is called in every
  `WHEN OTHERS` handler. It identifies the type of violation with `SQLCODE`, extracts the constraint name
  from `SQLERRM` with `REGEXP_SUBSTR` (e.g. `CK_SOCIO_GENERO`), and raises a new exception with a message in Portuguese.
  All exceptions (`-20001` to `-20011` for business rules, `-20090` to `-20095` for declarative constraints)
  are listed in the package specification.
- **No `COMMIT` or `ROLLBACK` inside the package.** Ending transactions is left to the caller (the demonstration script).

**Demonstration script.** Registers members, vehicles, shifts and requests in all three states, reads the
cursor returned by `lista_veiculos`, calls the package with invalid arguments on purpose to show each
exception (18 cases), removes data in cascade, and commits at the end.

**Performance optimization.** The query behind `lista_veiculos`
(`WHERE socio = ? AND ano >= ?`) did a full table scan, because Oracle does not index foreign keys automatically.
A composite B+ tree index was created, with the equality column first and the range column second:

```sql
CREATE INDEX idx_veiculo_socio_ano ON veiculo (socio, ano);
```

Measured with 50,000 vehicles and 10,000 executions of the query:

| | Without index | With index |
|---|---|---|
| Execution plan | `TABLE ACCESS FULL` | `INDEX RANGE SCAN` + `TABLE ACCESS BY INDEX ROWID` |
| Estimated cost | 103 | 14 |
| Average time per execution | 4.29 ms | 0.108 ms |

With the index, the query takes about 2.5% of the original time (about 40 times faster).
Full script and output are in [`PKG_CLUBE.TXT`](etapa4-pacote-plsql/PKG_CLUBE.TXT).

## How to run

The script targets **Oracle Database** (it uses `NUMBER`, `CASCADE CONSTRAINTS` and `REGEXP_LIKE`).

1. Open a connection to an Oracle database (for example, in Oracle SQL Developer);
2. Run the whole script:

   ```sql
   @etapa2-modelo-relacional/SIBD-2627-G06-E2.sql
   ```

On the first run, the `DROP TABLE` statements fail because the tables don't exist yet.
This is expected and does not affect the rest of the script.

**Stage 3.** The queries run against the simplified four-table schema described above
(the schema script itself belongs to the teaching staff and is not included):

1. Create the four tables `socio`, `veiculo`, `turno` and `pedido`;
2. Load the test data:

   ```sql
   @etapa3-consultas-sql/test/SIBD-2627-G06-dados.sql
   ```

3. Run the queries:

   ```sql
   @etapa3-consultas-sql/SIBD-2627-G06-E3.sql
   ```

**Stage 4.** On the same four-table schema (with empty tables):

1. Compile the package specification and then the body:

   ```sql
   @etapa4-pacote-plsql/PKG_CLUBE.PKS
   @etapa4-pacote-plsql/PKG_CLUBE.PKB
   ```

2. Run the demonstration script (it commits at the end):

   ```sql
   @etapa4-pacote-plsql/PKG_CLUBE.SQL
   ```

Stage 2 and Stages 3–4 use tables with the same names (`socio`, `veiculo`, `turno`) but different structures,
so they should not be loaded into the same database user at the same time.

## Authors — Group 06

- Cristiano Zhou
- Sofia Ye
- Bruno Xu
- Shang Cheng Lin

## Note

Academic work. The assignment statements, the Stage 2 reference diagram and the Stage 3–4 schema
belong to the SIBD teaching staff at FCUL and are not included in this repository.