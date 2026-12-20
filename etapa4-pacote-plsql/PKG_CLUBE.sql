-- SIBD 2026/2027 - Etapa 4 do Projeto
-- Grupo 06
--
-- Cristiano Zhou,  nº 65581, TP13
-- Sofia Ye,        nº 65637, TP13
-- Bruno Xu,        nº 65677, TP13
-- ShangCheng Lin,  nº 65645, TP13
--
-- Contribuições:
--   Cristiano Zhou  - Especificação e codificação do pacote PL/SQL,
--                     testes, e organização do trabalho (25%)
--   Sofia Ye        - Codificação de procedimentos do pacote, script de
--                     demonstração, e revisão (25%)
--   Bruno Xu        - Otimização de desempenho e testes (25%)
--   ShangCheng Lin  - Otimização de desempenho e revisão final (25%)
--
SET SERVEROUTPUT ON
--
-- 1. Registo de sócios, veículos, turnos, e pedidos de assistência.
--
DECLARE
  socio_ana    NUMBER;
  socio_miguel NUMBER;
  turno_manha  NUMBER;
  turno_tarde  NUMBER;
  turno_outro  NUMBER;
BEGIN
  socio_ana := pkg_clube.regista_socio('Ana Silva', 'FEMININO',
                 TO_DATE('15.03.1990', 'DD.MM.YYYY'));
  socio_miguel := pkg_clube.regista_socio('Miguel Santos', 'MASCULINO',
                    TO_DATE('02.07.1985', 'DD.MM.YYYY'));
  DBMS_OUTPUT.PUT_LINE('Sócios registados: ' || socio_ana || ', ' ||
                       socio_miguel);
--
  pkg_clube.regista_veiculo('AA-00-AA', 'Opel', 'Corsa', 2015,
                            'Star Silver', socio_ana);
  pkg_clube.regista_veiculo('00-BB-11', 'Fiat', 'Punto', 2008,
                            'Azul', socio_ana);
  pkg_clube.regista_veiculo('22-CC-33', 'Renault', 'Clio', 2019,
                            'Branco', socio_miguel);
  DBMS_OUTPUT.PUT_LINE('Veículos registados: AA-00-AA, 00-BB-11, 22-CC-33');
--
  turno_manha := pkg_clube.regista_turno(1675,
                   TO_DATE('20.12.2026 08:00', 'DD.MM.YYYY HH24:MI'),
                   TO_DATE('20.12.2026 14:00', 'DD.MM.YYYY HH24:MI'));
  turno_tarde := pkg_clube.regista_turno(1675,
                   TO_DATE('20.12.2026 14:00', 'DD.MM.YYYY HH24:MI'),
                   TO_DATE('20.12.2026 20:00', 'DD.MM.YYYY HH24:MI'));
  turno_outro := pkg_clube.regista_turno(2010,
                   TO_DATE('20.12.2026 08:00', 'DD.MM.YYYY HH24:MI'),
                   TO_DATE('20.12.2026 16:00', 'DD.MM.YYYY HH24:MI'));
  DBMS_OUTPUT.PUT_LINE('Turnos registados: ' || turno_manha || ', ' ||
                       turno_tarde || ', ' || turno_outro);
--
  pkg_clube.regista_pedido('AA-00-AA',
    TO_DATE('20.12.2026 09:00', 'DD.MM.YYYY HH24:MI'), 'Pneu furado');
  pkg_clube.regista_pedido(veiculo_in => 'AA-00-AA',
    data_in  => TO_DATE('20.12.2026 09:00', 'DD.MM.YYYY HH24:MI'),
    turno_in => turno_manha,
    desde_in => TO_DATE('20.12.2026 09:30', 'DD.MM.YYYY HH24:MI'));
  pkg_clube.regista_pedido(veiculo_in => 'AA-00-AA',
    data_in => TO_DATE('20.12.2026 09:00', 'DD.MM.YYYY HH24:MI'),
    ate_in  => TO_DATE('20.12.2026 10:15', 'DD.MM.YYYY HH24:MI'));
  DBMS_OUTPUT.PUT_LINE('Pedido A (AA-00-AA, 09:00) concluído.');
--
  pkg_clube.regista_pedido('22-CC-33',
    TO_DATE('20.12.2026 09:10', 'DD.MM.YYYY HH24:MI'), 'Bateria descarregada');
  pkg_clube.regista_pedido(veiculo_in => '22-CC-33',
    data_in  => TO_DATE('20.12.2026 09:10', 'DD.MM.YYYY HH24:MI'),
    turno_in => turno_outro,
    desde_in => TO_DATE('20.12.2026 09:40', 'DD.MM.YYYY HH24:MI'));
  pkg_clube.regista_pedido(veiculo_in => '22-CC-33',
    data_in => TO_DATE('20.12.2026 09:10', 'DD.MM.YYYY HH24:MI'),
    ate_in  => TO_DATE('20.12.2026 11:00', 'DD.MM.YYYY HH24:MI'));
  DBMS_OUTPUT.PUT_LINE('Pedido B (22-CC-33, 09:10) concluído.');
--
  pkg_clube.regista_pedido('00-BB-11',
    TO_DATE('20.12.2026 13:00', 'DD.MM.YYYY HH24:MI'), 'Motor não arranca');
  pkg_clube.regista_pedido(veiculo_in => '00-BB-11',
    data_in  => TO_DATE('20.12.2026 13:00', 'DD.MM.YYYY HH24:MI'),
    turno_in => turno_manha,
    desde_in => TO_DATE('20.12.2026 13:15', 'DD.MM.YYYY HH24:MI'));
  DBMS_OUTPUT.PUT_LINE('Pedido C (00-BB-11, 13:00) em curso.');
--
  pkg_clube.regista_pedido('AA-00-AA',
    TO_DATE('20.12.2026 15:00', 'DD.MM.YYYY HH24:MI'), 'Furo');
  DBMS_OUTPUT.PUT_LINE('Pedido D (AA-00-AA, 15:00) registado.');
--
  pkg_clube.regista_pedido('AA-00-AA',
    TO_DATE('20.12.2026 12:50', 'DD.MM.YYYY HH24:MI'), 'Luz avariada');
  DBMS_OUTPUT.PUT_LINE('Pedido E (AA-00-AA, 12:50) registado.');
END;
/
--
SELECT * FROM pedido ORDER BY data;
--
-- 2. Veículos do sócio 1 fabricados a partir de 2010.
--
DECLARE
  c_veiculos SYS_REFCURSOR;
  matricula  veiculo.matricula%TYPE;
  marca      veiculo.marca%TYPE;
  modelo     veiculo.modelo%TYPE;
  ano        veiculo.ano%TYPE;
BEGIN
  c_veiculos := pkg_clube.lista_veiculos(1, 2010);
  LOOP
    FETCH c_veiculos INTO matricula, marca, modelo, ano;
    EXIT WHEN c_veiculos%NOTFOUND;
    DBMS_OUTPUT.PUT_LINE(matricula || ' ' || marca || ' ' ||
                         modelo || ' ' || ano);
  END LOOP;
  CLOSE c_veiculos;
END;
/
--
-- 3. Invocações com argumentos que lançam exceções.
--
BEGIN
  DBMS_OUTPUT.PUT_LINE(pkg_clube.regista_socio('Rui Costa', 'MASCULINO',
                         TO_DATE('01.01.2015', 'DD.MM.YYYY')));
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE(SQLERRM);
END;
/
--
BEGIN
  DBMS_OUTPUT.PUT_LINE(pkg_clube.regista_socio('Rui Costa', 'HOMEM',
                         TO_DATE('01.01.2000', 'DD.MM.YYYY')));
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE(SQLERRM);
END;
/
--
BEGIN
  DBMS_OUTPUT.PUT_LINE(pkg_clube.regista_socio(NULL, 'MASCULINO',
                         TO_DATE('01.01.2000', 'DD.MM.YYYY')));
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE(SQLERRM);
END;
/
--
BEGIN
  pkg_clube.regista_veiculo('BB-11-BB', 'Opel', 'Astra', 2030, 'Preto', 1);
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE(SQLERRM);
END;
/
--
BEGIN
  pkg_clube.regista_veiculo('AA-00-AA', 'Fiat', 'Panda', 2010, 'Verde', 1);
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE(SQLERRM);
END;
/
--
BEGIN
  pkg_clube.regista_veiculo('BB-11-BB', 'Opel', 'Astra', 2012, 'Preto', 999);
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE(SQLERRM);
END;
/
--
BEGIN
  pkg_clube.regista_veiculo('ABC123', 'Opel', 'Astra', 2012, 'Preto', 1);
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE(SQLERRM);
END;
/
--
BEGIN
  DBMS_OUTPUT.PUT_LINE(pkg_clube.regista_turno(1675,
    TO_DATE('20.12.2026 12:00', 'DD.MM.YYYY HH24:MI'),
    TO_DATE('20.12.2026 16:00', 'DD.MM.YYYY HH24:MI')));
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE(SQLERRM);
END;
/
--
BEGIN
  DBMS_OUTPUT.PUT_LINE(pkg_clube.regista_turno(3000,
    TO_DATE('21.12.2026 18:00', 'DD.MM.YYYY HH24:MI'),
    TO_DATE('21.12.2026 08:00', 'DD.MM.YYYY HH24:MI')));
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE(SQLERRM);
END;
/
--
BEGIN
  pkg_clube.regista_pedido('ZZ-99-ZZ',
    TO_DATE('20.12.2026 10:00', 'DD.MM.YYYY HH24:MI'), 'Furo');
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE(SQLERRM);
END;
/
--
BEGIN
  pkg_clube.regista_pedido(veiculo_in => 'AA-00-AA',
    data_in => TO_DATE('20.12.2026 09:00', 'DD.MM.YYYY HH24:MI'),
    ate_in  => TO_DATE('20.12.2026 11:00', 'DD.MM.YYYY HH24:MI'));
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE(SQLERRM);
END;
/
--
BEGIN
  pkg_clube.regista_pedido(veiculo_in => 'AA-00-AA',
    data_in  => TO_DATE('20.12.2026 12:50', 'DD.MM.YYYY HH24:MI'),
    turno_in => 1,
    desde_in => TO_DATE('20.12.2026 15:00', 'DD.MM.YYYY HH24:MI'));
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE(SQLERRM);
END;
/
--
BEGIN
  pkg_clube.regista_pedido(veiculo_in => 'AA-00-AA',
    data_in  => TO_DATE('20.12.2026 12:50', 'DD.MM.YYYY HH24:MI'),
    turno_in => 1,
    desde_in => TO_DATE('20.12.2026 13:20', 'DD.MM.YYYY HH24:MI'));
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE(SQLERRM);
END;
/
--
BEGIN
  pkg_clube.regista_pedido(veiculo_in => 'AA-00-AA',
    data_in  => TO_DATE('20.12.2026 12:50', 'DD.MM.YYYY HH24:MI'),
    turno_in => 1);
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE(SQLERRM);
END;
/
--
BEGIN
  pkg_clube.remove_pedido('AA-00-AA',
    TO_DATE('01.01.2026 10:00', 'DD.MM.YYYY HH24:MI'));
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE(SQLERRM);
END;
/
--
BEGIN
  pkg_clube.remove_turno(999);
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE(SQLERRM);
END;
/
--
BEGIN
  pkg_clube.remove_veiculo('ZZ-99-ZZ');
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE(SQLERRM);
END;
/
--
BEGIN
  pkg_clube.remove_socio(999);
EXCEPTION
  WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE(SQLERRM);
END;
/
--
-- 4. Remoção de dados.
--
BEGIN
  pkg_clube.remove_pedido('AA-00-AA',
    TO_DATE('20.12.2026 15:00', 'DD.MM.YYYY HH24:MI'));
  DBMS_OUTPUT.PUT_LINE('Pedido D removido.');
--
  pkg_clube.remove_veiculo('00-BB-11');
  DBMS_OUTPUT.PUT_LINE('Veículo 00-BB-11 removido, com o pedido C.');
--
  pkg_clube.remove_turno(3);
  DBMS_OUTPUT.PUT_LINE('Turno 3 removido, com o pedido B.');
--
  pkg_clube.remove_socio(2);
  DBMS_OUTPUT.PUT_LINE('Sócio 2 removido, com o veículo 22-CC-33.');
END;
/
--
SELECT * FROM socio;
SELECT * FROM veiculo;
SELECT * FROM turno;
SELECT * FROM pedido ORDER BY data;
--
COMMIT;