# Roadside Assistance — Database Design

Group project for the course **Information Systems and Databases** (*Sistemas de Informação e Bases de Dados*, SIBD),
BSc in Computer Engineering, Faculty of Sciences of the University of Lisbon (FCUL), academic year 2026/2027.

The project designs and implements a database for a car club's roadside-assistance service, in four stages:
a conceptual **entity-relationship model**, an **Oracle SQL schema** with integrity constraints,
**SQL queries** over the data, and a **PL/SQL package** for data management with query performance tuning.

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
│   ├── EA.drawio                    # Entity-relationship diagram (draw.io source)
│   └── EA-RIA.pdf                   # Diagram + additional integrity constraints
├── etapa2-modelo-relacional/
│   └── SIBD-2627-G06-E2.sql         # DROP / CREATE TABLE / INSERT INTO (Oracle)
├── etapa3-consultas-sql/
│   ├── SIBD-2627-G06-E3.sql         # SQL queries
│   └── testes/
│       └── teste-objetivo1.sql      # Test data for query 1
├── etapa4-pacote-plsql/             # PL/SQL package (in progress)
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
| 3 — SQL queries | Four data requests translated into SQL queries, with test data | ✅ Done |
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

> Stages 3 and 4 use a **simplified schema provided by the teaching staff**, with four tables:
> `socio` (member), `veiculo` (vehicle, always owned by one member), `turno` (shift) and
> `pedido` (assistance request, including the shift it was assigned to). The table creation
> script belongs to the teaching staff and is not included here.

Four data requests were translated into SQL queries, covering joins, filtering by dates and times,
grouping and aggregation, set conditions and nested queries:

1. **Female members born in 1990** with a silver Opel Corsa that had assistance requests between 2016 and 2026
   handled by a specific mechanic, showing each request date, the licence plate and the vehicle's age at the time of the request.
2. **Members whose name starts with D or M** who never requested help for a flat tyre in the afternoon
   (or did so at most five times), and who don't own a vehicle of a given colour.
3. **Members who "know" every mechanic** — their requests were handled in shifts of *all* mechanics (relational division),
   with more vehicles than the average member and assistances that lasted at most one hour.
4. **Members with the most requests per year**, separately for women and men, including ties.

The [`testes/`](etapa3-consultas-sql/testes) folder contains test data written by us to check the results,
where each row is annotated with whether it should or should not appear in the result.

### Stage 4 — PL/SQL package (in progress)

Implementation of a PL/SQL package `pkg_clube` on top of the Stage 3 schema, with:

- **Procedures and functions** to register and remove members, vehicles, shifts and assistance requests,
  enforcing the integrity constraints that can't be declared in the tables
  (e.g. minimum age of 16, no overlapping shifts for the same mechanic,
  an assistance must fit entirely inside the mechanic's shift);
- **Readable exceptions**, including a private procedure that converts errors from declarative constraints
  (`PRIMARY KEY`, `FOREIGN KEY`, `NOT NULL`, `UNIQUE`, `CHECK`) into clear messages;
- A **demo script** that calls every procedure and function, including calls that deliberately raise exceptions;
- **Performance optimization** of the query behind a function that returns a cursor, comparing
  execution plans and execution times before and after creating indexes.

## How to run

All scripts target **Oracle Database**.

**Stage 2** — open a connection to an Oracle database (for example, in Oracle SQL Developer) and run the whole script:

```sql
@etapa2-modelo-relacional/SIBD-2627-G06-E2.sql
```

On the first run, the `DROP TABLE` statements fail because the tables don't exist yet.
This is expected and does not affect the rest of the script.

**Stage 3** — the queries run on the simplified schema provided by the teaching staff (not included).
After creating those tables, load the test data from `etapa3-consultas-sql/testes/` and run the queries.

## Authors — Group 06

- Cristiano Zhou
- Sofia Ye
- Bruno Xu
- Shang Cheng Lin

## Note

Academic work. The assignment statements, the Stage 2 reference diagram and the Stage 3/4 table creation
script belong to the SIBD teaching staff at FCUL and are not included in this repository.
