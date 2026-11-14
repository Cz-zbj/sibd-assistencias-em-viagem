-- SIBD 2026/2027 - Etapa 2 do Projeto
-- Grupo 06
--
-- Cristiano Zhou,  nº 65581, TP13
-- Sofia Ye,        nº 65637, TP13
-- Bruno Xu,        nº 65677, TP13
-- ShangCheng Lin,  nº 65645, TP13
--
-- Contribuições:
--   Cristiano Zhou  - Finalizar o trabalho (25%)
--   Sofia Ye        - Finalizar o trabalho (25%)
--   Bruno Xu        - Inicializou o trabalho (25%)
--   ShangCheng Lin  - Inicializou o trabalho (25%)
--
-- Restrições de integridade não suportadas:
--
--   RIA-01: O veículo de um pedido tem de ser possuído pelo sócio no momento
--           do pedido (envolve as tabelas pedido_assistencia e possui).
--   RIA-03: Sócio AND Mecânico COVER Pessoa (cada pessoa tem de existir em
--           socio ou em mecanico).
--   RIA-05: Veículo de Sócio AND Veículo de Assistência COVER Veículo (cada
--           veículo tem de existir em veiculo_socio ou em veiculo_assistencia).
--   RIA-06: A data de nascimento tem de ser 16 ou mais anos anterior à data
--           atual (CHECK não pode usar a data atual).
--   RIA-07: O ano de fabrico tem de ser anterior ou igual ao ano atual (CHECK
--           não pode usar a data atual).
--   RIA-09: Os períodos de posse de um mesmo veículo por um sócio não se
--           podem intersetar (envolve várias linhas de possui).
--   RIA-11: Os turnos de um mecânico não se podem intersetar (envolve várias
--           linhas de turno).
--   RIA-12: Um veículo de assistência não pode ser usado em simultâneo em
--           dois turnos (envolve várias linhas de turno).
--   RIA-13: A data de um pedido tem de estar dentro de um período de posse do
--           veículo pelo sócio (envolve as tabelas pedido_assistencia e
--           possui).
--   RIA-14: A data de início de uma assistência tem de ser posterior à data do
--           pedido (envolve as tabelas atribuido e pedido_assistencia).
--   RIA-37: O número de sequência dos pedidos de cada sócio vai de 1 em
--           diante (só é verificado que é maior ou igual a 1, não que é
--           sequencial).
--   RIA-39: Um pedido só pode estar em ASSISTÊNCIA EM CURSO depois de
--           conhecida a data de início da assistência (envolve as tabelas
--           pedido_assistencia e atribuido).
--   RIA-40: Um pedido só pode estar em ASSISTÊNCIA CONCLUÍDA depois de
--           conhecida a data de fim da assistência (envolve as tabelas
--           pedido_assistencia e atribuido).
--
-- Restrições não aplicáveis nesta etapa (partes do diagrama a cinzento):
--   RIA-02, RIA-29, RIA-30, RIA-31, RIA-35, RIA-36.
--
-- Parte 1: DROP TABLE
 --
DROP TABLE atribuido           CASCADE CONSTRAINTS;
DROP TABLE pedido_assistencia  CASCADE CONSTRAINTS;
DROP TABLE turno               CASCADE CONSTRAINTS;
DROP TABLE possui              CASCADE CONSTRAINTS;
DROP TABLE veiculo_assistencia CASCADE CONSTRAINTS;
DROP TABLE veiculo_socio       CASCADE CONSTRAINTS;
DROP TABLE mecanico            CASCADE CONSTRAINTS;
DROP TABLE socio               CASCADE CONSTRAINTS;
DROP TABLE veiculo             CASCADE CONSTRAINTS;
DROP TABLE pessoa              CASCADE CONSTRAINTS;
--
-- Parte 2: CREATE TABLE
--
CREATE TABLE pessoa (
  nif        NUMBER  (9),
  nic        NUMBER  (8)  CONSTRAINT nn_pessoa_nic        NOT NULL,
  nome       VARCHAR (80) CONSTRAINT nn_pessoa_nome       NOT NULL,
  genero     VARCHAR (9)  CONSTRAINT nn_pessoa_genero     NOT NULL,
  nascimento DATE         CONSTRAINT nn_pessoa_nascimento NOT NULL,
  telemovel  CHAR    (9)  CONSTRAINT nn_pessoa_telemovel  NOT NULL,
--
  CONSTRAINT pk_pessoa
    PRIMARY KEY (nif),
--
  CONSTRAINT un_pessoa_nic                  -- RIA-18.
    UNIQUE (nic),
--
  CONSTRAINT un_pessoa_telemovel            -- RIA-19.
    UNIQUE (telemovel),
--
  CONSTRAINT ck_pessoa_nif                  -- RIA-23.
    CHECK (nif BETWEEN 100000000 AND 999999999),
--
  CONSTRAINT ck_pessoa_nic                  -- RIA-24.
    CHECK (nic > 0),
--
  CONSTRAINT ck_pessoa_genero               -- RIA-25.
    CHECK ((genero = 'Feminino') OR
           (genero = 'Masculino') OR
           (genero = 'Outro')),
--
  CONSTRAINT ck_pessoa_telemovel            -- RIA-26.
    CHECK (REGEXP_LIKE(telemovel, '^9[1236][0-9]{7}$'))
);
--
CREATE TABLE socio (
  nif     NUMBER (9),
  numero  NUMBER (6)  CONSTRAINT nn_socio_numero NOT NULL,
--
  CONSTRAINT pk_socio
    PRIMARY KEY (nif),
--
  CONSTRAINT fk_socio_pessoa                -- ISA, RIA-04.
    FOREIGN KEY (nif) REFERENCES pessoa (nif) ON DELETE CASCADE,
--
  CONSTRAINT un_socio_numero                -- RIA-20.
    UNIQUE (numero),
--
  CONSTRAINT ck_socio_numero                -- RIA-27.
    CHECK (numero > 0)
);
 --
CREATE TABLE mecanico (
  nif            NUMBER (9),
  num_empregado  NUMBER (5)  CONSTRAINT nn_mecanico_num_empregado NOT NULL,
--
  CONSTRAINT pk_mecanico
    PRIMARY KEY (nif),
--
  CONSTRAINT fk_mecanico_pessoa             -- ISA, RIA-04.
    FOREIGN KEY (nif) REFERENCES pessoa (nif) ON DELETE CASCADE,
--
  CONSTRAINT un_mecanico_num_empregado      -- RIA-21.
    UNIQUE (num_empregado),
--
  CONSTRAINT ck_mecanico_num_empregado      -- RIA-28.
    CHECK (num_empregado > 0)
);
 --
CREATE TABLE veiculo (
  matricula  CHAR    (8),
  tipo       VARCHAR (12) CONSTRAINT nn_veiculo_tipo   NOT NULL,
  marca      VARCHAR (40) CONSTRAINT nn_veiculo_marca  NOT NULL,
  modelo     VARCHAR (40) CONSTRAINT nn_veiculo_modelo NOT NULL,
  ano        NUMBER  (4)  CONSTRAINT nn_veiculo_ano    NOT NULL,
--
  CONSTRAINT pk_veiculo
    PRIMARY KEY (matricula),
--
  CONSTRAINT ck_veiculo_matricula           -- RIA-32.
    CHECK (REGEXP_LIKE(matricula, '^([A-Z]{2}-[0-9]{2}-[0-9]{2}|' ||
                                   '[0-9]{2}-[0-9]{2}-[A-Z]{2}|' ||
                                   '[0-9]{2}-[A-Z]{2}-[0-9]{2}|' ||
                                   '[A-Z]{2}-[0-9]{2}-[A-Z]{2})$')),
--
  CONSTRAINT ck_veiculo_tipo                -- RIA-33.
    CHECK ((tipo = 'Automóvel') OR (tipo = 'Moto')),
--
  CONSTRAINT ck_veiculo_ano
    CHECK (ano > 0)
);
 --
CREATE TABLE veiculo_socio (
  matricula  CHAR    (8),
  cor        VARCHAR (20) CONSTRAINT nn_veiculo_socio_cor NOT NULL,
--
  CONSTRAINT pk_veiculo_socio
    PRIMARY KEY (matricula),
--
  CONSTRAINT fk_veiculo_socio_veiculo       -- ISA.
    FOREIGN KEY (matricula) REFERENCES veiculo (matricula) ON DELETE CASCADE
);
--
CREATE TABLE veiculo_assistencia (
  matricula  CHAR   (8),
  numero     NUMBER (4)  CONSTRAINT nn_veiculo_assistencia_numero NOT NULL,
--
  CONSTRAINT pk_veiculo_assistencia
    PRIMARY KEY (matricula),
--
  CONSTRAINT fk_veiculo_assistencia_veiculo -- ISA.
    FOREIGN KEY (matricula) REFERENCES veiculo (matricula) ON DELETE CASCADE,
--
  CONSTRAINT un_veiculo_assistencia_numero  -- RIA-22.
    UNIQUE (numero),
--
  CONSTRAINT ck_veiculo_assistencia_numero  -- RIA-34.
    CHECK (numero > 0)
);
 --
CREATE TABLE possui (
  socio    NUMBER (9),
  veiculo  CHAR   (8),
  desde    DATE,
  ate      DATE,
--
  CONSTRAINT pk_possui
    PRIMARY KEY (socio, veiculo, desde),
--
  CONSTRAINT fk_possui_socio
    FOREIGN KEY (socio) REFERENCES socio (nif),
--
  CONSTRAINT fk_possui_veiculo_socio
    FOREIGN KEY (veiculo) REFERENCES veiculo_socio (matricula),
--
  CONSTRAINT ck_possui_desde_ate            -- RIA-08.
    CHECK (ate > desde)
);
--
CREATE TABLE turno (
  mecanico  NUMBER (9),
  desde     DATE,
  ate       DATE,
  veiculo   CHAR   (8),
--
  CONSTRAINT pk_turno
    PRIMARY KEY (mecanico, desde, ate, veiculo),
--
  CONSTRAINT fk_turno_mecanico
    FOREIGN KEY (mecanico) REFERENCES mecanico (nif),
--
  CONSTRAINT fk_turno_veiculo_assistencia
    FOREIGN KEY (veiculo) REFERENCES veiculo_assistencia (matricula),
--
  CONSTRAINT ck_turno_desde_ate             -- RIA-10.
    CHECK (desde < ate)
);
--
CREATE TABLE pedido_assistencia (
  socio       NUMBER  (9),
  numero_seq  NUMBER  (6),
  data        DATE          CONSTRAINT nn_pedido_assistencia_data     NOT NULL,
  problema    VARCHAR (200) CONSTRAINT nn_pedido_assistencia_problema NOT NULL,
  estado      VARCHAR (30)  CONSTRAINT nn_pedido_assistencia_estado   NOT NULL,
  veiculo     CHAR    (8),
--
  CONSTRAINT pk_pedido_assistencia
    PRIMARY KEY (socio, numero_seq),
--
  CONSTRAINT fk_pedido_assistencia_socio    -- Entidade fraca (Faz).
    FOREIGN KEY (socio) REFERENCES socio (nif) ON DELETE CASCADE,
--
  CONSTRAINT fk_pedido_assistencia_veiculo  -- Associação Para.
    FOREIGN KEY (veiculo) REFERENCES veiculo_socio (matricula),
--
  CONSTRAINT ck_pedido_assistencia_num_seq  -- RIA-37 (em parte).
    CHECK (numero_seq >= 1),
--
  CONSTRAINT ck_pedido_assistencia_estado   -- RIA-38.
    CHECK ((estado = 'ASSISTÊNCIA PEDIDA') OR
           (estado = 'ASSISTÊNCIA EM CURSO') OR
           (estado = 'ASSISTÊNCIA CONCLUÍDA'))
);
--
CREATE TABLE atribuido (
  socio           NUMBER (9),
  numero_seq      NUMBER (6),
  mecanico        NUMBER (9) CONSTRAINT nn_atribuido_mecanico       NOT NULL,
  turno_desde     DATE       CONSTRAINT nn_atribuido_turno_desde    NOT NULL,
  turno_ate       DATE       CONSTRAINT nn_atribuido_turno_ate      NOT NULL,
  veiculo_assist  CHAR   (8) CONSTRAINT nn_atribuido_veiculo_assist NOT NULL,
  desde           DATE       CONSTRAINT nn_atribuido_desde          NOT NULL,
  ate             DATE,
--
  CONSTRAINT pk_atribuido
    PRIMARY KEY (socio, numero_seq),
--
  CONSTRAINT fk_atribuido_pedido
    FOREIGN KEY (socio, numero_seq)
    REFERENCES pedido_assistencia (socio, numero_seq),
--
  CONSTRAINT fk_atribuido_turno             -- Agregação Turno.
    FOREIGN KEY (mecanico, turno_desde, turno_ate, veiculo_assist)
    REFERENCES turno (mecanico, desde, ate, veiculo),
--
  CONSTRAINT ck_atribuido_turno_desde       -- RIA-15.
    CHECK (desde > turno_desde),
--
  CONSTRAINT ck_atribuido_desde_ate         -- RIA-16.
    CHECK (ate > desde),
--
  CONSTRAINT ck_atribuido_turno_ate         -- RIA-17.
    CHECK (ate < turno_ate)
);
--
-- Parte 3: INSERT INTO
--
-- pessoa 
INSERT INTO pessoa (nif, nic, nome, genero, nascimento, telemovel)
     VALUES (123456789, 12345678, 'Carlota Madalena', 'Feminino',
             TO_DATE('15.03.1990', 'DD.MM.YYYY'), '912666678');
INSERT INTO pessoa (nif, nic, nome, genero, nascimento, telemovel)
     VALUES (234567891, 23456789, 'Joao Diogo', 'Masculino',
             TO_DATE('02.11.1985', 'DD.MM.YYYY'), '936543210');
INSERT INTO pessoa (nif, nic, nome, genero, nascimento, telemovel)
     VALUES (325656555, 14574539, 'Salvador Gonçalves', 'Masculino',
             TO_DATE('15.03.1990', 'DD.MM.YYYY'), '912345678');
INSERT INTO pessoa (nif, nic, nome, genero, nascimento, telemovel)
     VALUES (145683857, 34697962, 'Leonor Maria', 'Feminino',
             TO_DATE('02.11.1985', 'DD.MM.YYYY'), '936888810');
--
-- socio
INSERT INTO socio (nif, numero)
     VALUES (123456789, 325464);
INSERT INTO socio (nif, numero)
     VALUES (234567891, 987454);
--
-- mecanico
INSERT INTO mecanico (nif, num_empregado)
     VALUES (325656555, 10001);
INSERT INTO mecanico (nif, num_empregado)
     VALUES (145683857, 10002);
--
-- veiculo
INSERT INTO veiculo (matricula, tipo, marca, modelo, ano)
     VALUES ('AA-56-25', 'Automóvel', 'Mercedes-Benz', 'E-Classe', 2026);
INSERT INTO veiculo (matricula, tipo, marca, modelo, ano)
     VALUES ('CZ-01-24', 'Automóvel', 'BMW', '7 Series', 2026);
INSERT INTO veiculo (matricula, tipo, marca, modelo, ano)
     VALUES ('45-67-BC', 'Moto', 'Neiman Marcus', 'Limited Edition Fighter', 2008);
INSERT INTO veiculo (matricula, tipo, marca, modelo, ano)
     VALUES ('BB-38-69', 'Automóvel', 'Renault', 'Clio', 2020);
--
-- veiculo de um socio
INSERT INTO veiculo_socio (matricula, cor)
     VALUES ('AA-56-25', 'Vermelho');
INSERT INTO veiculo_socio (matricula, cor)
     VALUES ('CZ-01-24', 'Rosa');
--
-- veiculo de um assistencia
INSERT INTO veiculo_assistencia (matricula, numero)
     VALUES ('45-67-BC', 1);
INSERT INTO veiculo_assistencia (matricula, numero)
     VALUES ('BB-38-69', 2);
--
-- possuir 
INSERT INTO possui (socio, veiculo, desde, ate)
     VALUES (234567891, 'AA-56-25',
             TO_DATE('05.01.2026', 'DD.MM.YYYY'),
             TO_DATE('09.01.2026', 'DD.MM.YYYY'));
INSERT INTO possui (socio, veiculo, desde, ate)
     VALUES (123456789, 'AA-56-25',
             TO_DATE('10.01.2026', 'DD.MM.YYYY'), NULL);
INSERT INTO possui (socio, veiculo, desde, ate)
     VALUES (234567891, 'CZ-01-24',
             TO_DATE('20.02.2026', 'DD.MM.YYYY'), NULL);
--
-- turno
INSERT INTO turno (mecanico, desde, ate, veiculo)
     VALUES (325656555,
             TO_DATE('02.11.2026 08:00', 'DD.MM.YYYY HH24:MI'),
             TO_DATE('02.11.2026 16:00', 'DD.MM.YYYY HH24:MI'),
             '45-67-BC');
INSERT INTO turno (mecanico, desde, ate, veiculo)
     VALUES (145683857,
             TO_DATE('02.11.2026 14:00', 'DD.MM.YYYY HH24:MI'),
             TO_DATE('02.11.2026 22:00', 'DD.MM.YYYY HH24:MI'),
             'BB-38-69');
--
-- pedido de assistencia
INSERT INTO pedido_assistencia (socio, numero_seq, data, problema, estado, veiculo)
     VALUES (123456789, 1,
             TO_DATE('02.11.2026 09:30', 'DD.MM.YYYY HH24:MI'),
             'Pneu furado na autoestrada', 'ASSISTÊNCIA CONCLUÍDA',
             'AA-56-25');
INSERT INTO pedido_assistencia (socio, numero_seq, data, problema, estado, veiculo)
     VALUES (234567891, 1,
             TO_DATE('02.11.2026 15:00', 'DD.MM.YYYY HH24:MI'),
             'Bateria descarregada', 'ASSISTÊNCIA EM CURSO',
             'CZ-01-24');
INSERT INTO pedido_assistencia (socio, numero_seq, data, problema, estado, veiculo)
     VALUES (123456789, 2,
             TO_DATE('03.11.2026 10:00', 'DD.MM.YYYY HH24:MI'),
             'Motor não arranca', 'ASSISTÊNCIA PEDIDA',
             'AA-56-25');
--
-- atribuido
INSERT INTO atribuido (socio, numero_seq, mecanico, turno_desde, turno_ate, veiculo_assist, desde, ate)
     VALUES (123456789, 1, 325656555,
             TO_DATE('02.11.2026 08:00', 'DD.MM.YYYY HH24:MI'),
             TO_DATE('02.11.2026 16:00', 'DD.MM.YYYY HH24:MI'),
             '45-67-BC',
             TO_DATE('02.11.2026 10:00', 'DD.MM.YYYY HH24:MI'),
             TO_DATE('02.11.2026 11:30', 'DD.MM.YYYY HH24:MI'));
INSERT INTO atribuido (socio, numero_seq, mecanico, turno_desde, turno_ate, veiculo_assist, desde, ate)
     VALUES (234567891, 1, 145683857,
             TO_DATE('02.11.2026 14:00', 'DD.MM.YYYY HH24:MI'),
             TO_DATE('02.11.2026 22:00', 'DD.MM.YYYY HH24:MI'),
             'BB-38-69',
             TO_DATE('02.11.2026 15:45', 'DD.MM.YYYY HH24:MI'),
             NULL);
--
COMMIT;