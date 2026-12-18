# Roadside Assistance — Database Design

Group project for the course **Information Systems and Databases** (*Sistemas de Informação e Bases de Dados*, SIBD),
BSc in Computer Engineering, Faculty of Sciences of the University of Lisbon (FCUL), academic year 2026/2027.

The project designs a relational database for a car club's roadside-assistance service, going from a
conceptual **entity-relationship model** to an **Oracle SQL schema** with integrity constraints and sample data,
then to **SQL queries** that answer business questions about the data, and finally to a **PL/SQL package**
for data management with query performance tuning.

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
├── etapa4-pacote-plsql/          # PL/SQL package (in progress)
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
| 4 — PL/SQL package | Data-management package, demo script, and query performance optimization | 🚧 In progress |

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
> (not our Stage 2 schema). It has only four tables, and it is also used in Stage 4:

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

### Stage 4 — PL/SQL package (in progress)

Implementation of a PL/SQL package `pkg_clube` on top of the Stage 3 schema, with:

- **Procedures and functions** to register and remove members, vehicles, shifts and assistance requests,
  enforcing integrity constraints that cannot be declared in the tables
  (e.g. members must be at least 16, a mechanic's shifts must not overlap,
  an assistance must fit entirely inside the mechanic's shift);
- **Assistance request lifecycle** handled by a single procedure, called once per state change
  (requested → in progress → completed);
- **Cascading removals** that delegate to each other (removing a member removes their vehicles,
  which in turn removes their assistance requests);
- **Readable exceptions**, including a private procedure that converts errors from declarative constraints
  (`PRIMARY KEY`, `FOREIGN KEY`, `NOT NULL`, `UNIQUE`, `CHECK`) into clear messages;
- A **demo script** that calls every procedure and function, including calls that deliberately raise exceptions;
- **Performance optimization** of the query behind a function that returns a cursor, comparing
  execution plans and execution times before and after creating indexes.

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

Stage 2 and Stage 3 use tables with the same names (`socio`, `veiculo`, `turno`) but different structures,
so they should not be loaded into the same database user at the same time.

## Authors — Group 06

- Cristiano Zhou
- Sofia Ye
- Bruno Xu
- Shang Cheng Lin

## Note

Academic work. The assignment statements, the Stage 2 reference diagram and the Stage 3/4 schema
belong to the SIBD teaching staff at FCUL and are not included in this repository.
