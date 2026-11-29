-- Limpar dados antigos (filhos primeiro, pais depois).
DELETE FROM pedido;
DELETE FROM turno;
DELETE FROM veiculo;
DELETE FROM socio;

-- ----------------------------------------------------------------------------
-- Sócios.
-- ----------------------------------------------------------------------------

-- Pedido 1.
INSERT INTO socio (numero, nome, genero, nascimento)
VALUES (1, 'Ana Silva',     'FEMININO',  TO_DATE('15.03.1990', 'DD.MM.YYYY'));
INSERT INTO socio (numero, nome, genero, nascimento)
VALUES (2, 'Beatriz Costa', 'FEMININO',  TO_DATE('22.07.1990', 'DD.MM.YYYY'));
INSERT INTO socio (numero, nome, genero, nascimento)
VALUES (3, 'Carla Dias',    'FEMININO',  TO_DATE('05.01.1991', 'DD.MM.YYYY'));
INSERT INTO socio (numero, nome, genero, nascimento)
VALUES (4, 'Daniel Reis',   'MASCULINO', TO_DATE('10.10.1990', 'DD.MM.YYYY'));
INSERT INTO socio (numero, nome, genero, nascimento)
VALUES (5, 'Ana Silva',     'FEMININO',  TO_DATE('30.11.1990', 'DD.MM.YYYY'));

-- Pedido 2.
INSERT INTO socio (numero, nome, genero, nascimento)
VALUES (6, 'Miguel Santos', 'MASCULINO', TO_DATE('12.02.1985', 'DD.MM.YYYY'));
INSERT INTO socio (numero, nome, genero, nascimento)
VALUES (7, 'Duarte Matos',  'MASCULINO', TO_DATE('03.06.1988', 'DD.MM.YYYY'));
INSERT INTO socio (numero, nome, genero, nascimento)
VALUES (8, 'Marta Lopes',   'FEMININO',  TO_DATE('19.09.1992', 'DD.MM.YYYY'));
INSERT INTO socio (numero, nome, genero, nascimento)
VALUES (9, 'Diana Faria',   'FEMININO',  TO_DATE('27.04.1995', 'DD.MM.YYYY'));
INSERT INTO socio (numero, nome, genero, nascimento)
VALUES (10, 'Rui Costa',    'MASCULINO', TO_DATE('08.12.1980', 'DD.MM.YYYY'));

-- ----------------------------------------------------------------------------
-- Veículos.
-- ----------------------------------------------------------------------------

-- Pedido 1.
INSERT INTO veiculo (matricula, marca, modelo, ano, cor, socio)
VALUES ('AA-01-AA', 'Opel', 'Corsa', 2010, 'Star Silver', 1);
INSERT INTO veiculo (matricula, marca, modelo, ano, cor, socio)
VALUES ('BB-02-BB', 'Opel', 'Corsa', 2015, 'Star Silver', 2);
INSERT INTO veiculo (matricula, marca, modelo, ano, cor, socio)
VALUES ('CC-03-CC', 'Opel', 'Corsa', 2016, 'Red',         2);
INSERT INTO veiculo (matricula, marca, modelo, ano, cor, socio)
VALUES ('DD-04-DD', 'Opel', 'Corsa', 2014, 'Star Silver', 3);
INSERT INTO veiculo (matricula, marca, modelo, ano, cor, socio)
VALUES ('EE-05-EE', 'Opel', 'Corsa', 2013, 'Star Silver', 4);
INSERT INTO veiculo (matricula, marca, modelo, ano, cor, socio)
VALUES ('FF-06-FF', 'Opel', 'Corsa', 2012, 'Star Silver', 5);

-- Pedido 2.
INSERT INTO veiculo (matricula, marca, modelo, ano, cor, socio)
VALUES ('GG-07-GG', 'Renault', 'Clio',  2018, 'Blue',           6);
INSERT INTO veiculo (matricula, marca, modelo, ano, cor, socio)
VALUES ('HH-08-HH', 'Fiat',    'Punto', 2017, 'White',          7);
INSERT INTO veiculo (matricula, marca, modelo, ano, cor, socio)
VALUES ('II-09-II', 'Seat',    'Ibiza', 2020, 'Evening Orchid', 9);

-- ----------------------------------------------------------------------------
-- Turnos.
-- ----------------------------------------------------------------------------

INSERT INTO turno (id, mecanico, desde, ate)
VALUES (1, 1675, TO_DATE('10.05.2018 08:00', 'DD.MM.YYYY HH24:MI'),
                 TO_DATE('10.05.2018 16:00', 'DD.MM.YYYY HH24:MI'));
INSERT INTO turno (id, mecanico, desde, ate)
VALUES (2, 1675, TO_DATE('15.02.2023 08:00', 'DD.MM.YYYY HH24:MI'),
                 TO_DATE('15.02.2023 16:00', 'DD.MM.YYYY HH24:MI'));
INSERT INTO turno (id, mecanico, desde, ate)
VALUES (3, 1675, TO_DATE('01.06.2015 08:00', 'DD.MM.YYYY HH24:MI'),
                 TO_DATE('01.06.2015 16:00', 'DD.MM.YYYY HH24:MI'));
INSERT INTO turno (id, mecanico, desde, ate)
VALUES (4, 2000, TO_DATE('20.07.2021 08:00', 'DD.MM.YYYY HH24:MI'),
                 TO_DATE('20.07.2021 16:00', 'DD.MM.YYYY HH24:MI'));
INSERT INTO turno (id, mecanico, desde, ate)
VALUES (5, 1675, TO_DATE('08.01.2020 08:00', 'DD.MM.YYYY HH24:MI'),
                 TO_DATE('08.01.2020 16:00', 'DD.MM.YYYY HH24:MI'));
INSERT INTO turno (id, mecanico, desde, ate)
VALUES (6, 1675, TO_DATE('12.04.2022 08:00', 'DD.MM.YYYY HH24:MI'),
                 TO_DATE('12.04.2022 16:00', 'DD.MM.YYYY HH24:MI'));
INSERT INTO turno (id, mecanico, desde, ate)
VALUES (7, 1675, TO_DATE('30.09.2019 08:00', 'DD.MM.YYYY HH24:MI'),
                 TO_DATE('30.09.2019 16:00', 'DD.MM.YYYY HH24:MI'));

-- ----------------------------------------------------------------------------
-- Pedidos para o pedido de dados 1.
-- ----------------------------------------------------------------------------

-- Ana (1): deve aparecer (2018).
INSERT INTO pedido (veiculo, data, problema, estado, turno, desde, ate)
VALUES ('AA-01-AA', TO_DATE('10.05.2018 09:00', 'DD.MM.YYYY HH24:MI'),
        'Bateria descarregada', 'ASSISTÊNCIA CONCLUÍDA', 1,
        TO_DATE('10.05.2018 09:30', 'DD.MM.YYYY HH24:MI'),
        TO_DATE('10.05.2018 10:30', 'DD.MM.YYYY HH24:MI'));

-- Ana (1): deve aparecer (2023).
INSERT INTO pedido (veiculo, data, problema, estado, turno, desde, ate)
VALUES ('AA-01-AA', TO_DATE('15.02.2023 09:00', 'DD.MM.YYYY HH24:MI'),
        'Pneu furado', 'ASSISTÊNCIA CONCLUÍDA', 2,
        TO_DATE('15.02.2023 09:30', 'DD.MM.YYYY HH24:MI'),
        TO_DATE('15.02.2023 10:30', 'DD.MM.YYYY HH24:MI'));

-- Ana (1): NÃO deve aparecer (2015, fora do intervalo).
INSERT INTO pedido (veiculo, data, problema, estado, turno, desde, ate)
VALUES ('AA-01-AA', TO_DATE('01.06.2015 09:00', 'DD.MM.YYYY HH24:MI'),
        'Motor nao arranca', 'ASSISTÊNCIA CONCLUÍDA', 3,
        TO_DATE('01.06.2015 09:30', 'DD.MM.YYYY HH24:MI'),
        TO_DATE('01.06.2015 10:30', 'DD.MM.YYYY HH24:MI'));

-- Ana (1): NÃO deve aparecer (mecânico 2000).
INSERT INTO pedido (veiculo, data, problema, estado, turno, desde, ate)
VALUES ('AA-01-AA', TO_DATE('20.07.2021 09:00', 'DD.MM.YYYY HH24:MI'),
        'Pneu furado', 'ASSISTÊNCIA CONCLUÍDA', 4,
        TO_DATE('20.07.2021 09:30', 'DD.MM.YYYY HH24:MI'),
        TO_DATE('20.07.2021 10:30', 'DD.MM.YYYY HH24:MI'));

-- Beatriz (2): deve aparecer.
INSERT INTO pedido (veiculo, data, problema, estado, turno, desde, ate)
VALUES ('BB-02-BB', TO_DATE('08.01.2020 09:00', 'DD.MM.YYYY HH24:MI'),
        'Sem combustivel', 'ASSISTÊNCIA CONCLUÍDA', 5,
        TO_DATE('08.01.2020 09:30', 'DD.MM.YYYY HH24:MI'),
        TO_DATE('08.01.2020 10:30', 'DD.MM.YYYY HH24:MI'));

-- Beatriz (2): NÃO deve aparecer (cor Red).
INSERT INTO pedido (veiculo, data, problema, estado, turno, desde, ate)
VALUES ('CC-03-CC', TO_DATE('08.01.2020 11:00', 'DD.MM.YYYY HH24:MI'),
        'Pneu furado', 'ASSISTÊNCIA CONCLUÍDA', 5,
        TO_DATE('08.01.2020 11:20', 'DD.MM.YYYY HH24:MI'),
        TO_DATE('08.01.2020 12:00', 'DD.MM.YYYY HH24:MI'));

-- Beatriz (2): NÃO deve aparecer (ainda sem turno).
INSERT INTO pedido (veiculo, data, problema, estado, turno, desde, ate)
VALUES ('BB-02-BB', TO_DATE('03.03.2024 09:00', 'DD.MM.YYYY HH24:MI'),
        'Pneu furado', 'ASSISTÊNCIA PEDIDA', NULL, NULL, NULL);

-- Carla (3): NÃO deve aparecer (nascida em 1991).
INSERT INTO pedido (veiculo, data, problema, estado, turno, desde, ate)
VALUES ('DD-04-DD', TO_DATE('12.04.2022 09:00', 'DD.MM.YYYY HH24:MI'),
        'Bateria descarregada', 'ASSISTÊNCIA CONCLUÍDA', 6,
        TO_DATE('12.04.2022 09:30', 'DD.MM.YYYY HH24:MI'),
        TO_DATE('12.04.2022 10:30', 'DD.MM.YYYY HH24:MI'));

-- Daniel (4): NÃO deve aparecer no 1 (masculino).
-- No 2: 1 pneu furado às 13h (<= 5), por isso DEVE aparecer.
INSERT INTO pedido (veiculo, data, problema, estado, turno, desde, ate)
VALUES ('EE-05-EE', TO_DATE('12.04.2022 13:00', 'DD.MM.YYYY HH24:MI'),
        'Pneu furado', 'ASSISTÊNCIA CONCLUÍDA', 6,
        TO_DATE('12.04.2022 13:20', 'DD.MM.YYYY HH24:MI'),
        TO_DATE('12.04.2022 14:00', 'DD.MM.YYYY HH24:MI'));

-- Ana (5), homónima: deve aparecer.
INSERT INTO pedido (veiculo, data, problema, estado, turno, desde, ate)
VALUES ('FF-06-FF', TO_DATE('30.09.2019 09:00', 'DD.MM.YYYY HH24:MI'),
        'Furo no radiador', 'ASSISTÊNCIA CONCLUÍDA', 7,
        TO_DATE('30.09.2019 09:30', 'DD.MM.YYYY HH24:MI'),
        TO_DATE('30.09.2019 10:30', 'DD.MM.YYYY HH24:MI'));

-- ----------------------------------------------------------------------------
-- Pedidos para o pedido de dados 2.
-- (Estado ASSISTÊNCIA PEDIDA: ainda sem turno, desde, e até.)
-- ----------------------------------------------------------------------------

-- Miguel (6): 6 pneus furados entre as 12h e as 18h (> 5).
-- NÃO deve aparecer.
INSERT INTO pedido (veiculo, data, problema, estado, turno, desde, ate)
VALUES ('GG-07-GG', TO_DATE('01.03.2024 13:00', 'DD.MM.YYYY HH24:MI'),
        'Pneu furado', 'ASSISTÊNCIA PEDIDA', NULL, NULL, NULL);
INSERT INTO pedido (veiculo, data, problema, estado, turno, desde, ate)
VALUES ('GG-07-GG', TO_DATE('02.03.2024 13:00', 'DD.MM.YYYY HH24:MI'),
        'Pneu furado', 'ASSISTÊNCIA PEDIDA', NULL, NULL, NULL);
INSERT INTO pedido (veiculo, data, problema, estado, turno, desde, ate)
VALUES ('GG-07-GG', TO_DATE('03.03.2024 13:00', 'DD.MM.YYYY HH24:MI'),
        'Pneu furado', 'ASSISTÊNCIA PEDIDA', NULL, NULL, NULL);
INSERT INTO pedido (veiculo, data, problema, estado, turno, desde, ate)
VALUES ('GG-07-GG', TO_DATE('04.03.2024 13:00', 'DD.MM.YYYY HH24:MI'),
        'Pneu furado', 'ASSISTÊNCIA PEDIDA', NULL, NULL, NULL);
INSERT INTO pedido (veiculo, data, problema, estado, turno, desde, ate)
VALUES ('GG-07-GG', TO_DATE('05.03.2024 13:00', 'DD.MM.YYYY HH24:MI'),
        'Pneu furado', 'ASSISTÊNCIA PEDIDA', NULL, NULL, NULL);
INSERT INTO pedido (veiculo, data, problema, estado, turno, desde, ate)
VALUES ('GG-07-GG', TO_DATE('06.03.2024 13:00', 'DD.MM.YYYY HH24:MI'),
        'Pneu furado', 'ASSISTÊNCIA PEDIDA', NULL, NULL, NULL);

-- Duarte (7): 5 pneus furados às 14h (= 5, ainda conta) e
-- 2 pneus furados às 19h (fora do horário, não contam).
-- DEVE aparecer.
INSERT INTO pedido (veiculo, data, problema, estado, turno, desde, ate)
VALUES ('HH-08-HH', TO_DATE('01.04.2024 14:00', 'DD.MM.YYYY HH24:MI'),
        'Pneu furado', 'ASSISTÊNCIA PEDIDA', NULL, NULL, NULL);
INSERT INTO pedido (veiculo, data, problema, estado, turno, desde, ate)
VALUES ('HH-08-HH', TO_DATE('02.04.2024 14:00', 'DD.MM.YYYY HH24:MI'),
        'Pneu furado', 'ASSISTÊNCIA PEDIDA', NULL, NULL, NULL);
INSERT INTO pedido (veiculo, data, problema, estado, turno, desde, ate)
VALUES ('HH-08-HH', TO_DATE('03.04.2024 14:00', 'DD.MM.YYYY HH24:MI'),
        'Pneu furado', 'ASSISTÊNCIA PEDIDA', NULL, NULL, NULL);
INSERT INTO pedido (veiculo, data, problema, estado, turno, desde, ate)
VALUES ('HH-08-HH', TO_DATE('04.04.2024 14:00', 'DD.MM.YYYY HH24:MI'),
        'Pneu furado', 'ASSISTÊNCIA PEDIDA', NULL, NULL, NULL);
INSERT INTO pedido (veiculo, data, problema, estado, turno, desde, ate)
VALUES ('HH-08-HH', TO_DATE('05.04.2024 14:00', 'DD.MM.YYYY HH24:MI'),
        'Pneu furado', 'ASSISTÊNCIA PEDIDA', NULL, NULL, NULL);
INSERT INTO pedido (veiculo, data, problema, estado, turno, desde, ate)
VALUES ('HH-08-HH', TO_DATE('06.04.2024 19:00', 'DD.MM.YYYY HH24:MI'),
        'Pneu furado', 'ASSISTÊNCIA PEDIDA', NULL, NULL, NULL);
INSERT INTO pedido (veiculo, data, problema, estado, turno, desde, ate)
VALUES ('HH-08-HH', TO_DATE('07.04.2024 19:00', 'DD.MM.YYYY HH24:MI'),
        'Pneu furado', 'ASSISTÊNCIA PEDIDA', NULL, NULL, NULL);

-- Marta (8): sem veículos nem pedidos (nunca fez). DEVE aparecer.
-- Diana (9): tem veículo Evening Orchid. NÃO deve aparecer.
-- Rui (10): nome não começa por D nem M. NÃO deve aparecer.

COMMIT;