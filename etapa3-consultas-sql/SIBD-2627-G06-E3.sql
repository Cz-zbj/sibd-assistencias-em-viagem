-- SIBD 2026/2027 - Etapa 3 do Projeto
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
-- 1. Número e nome das sócias nascidas em 1990, que têm pelo menos um
--    veículo da marca Opel e modelo Corsa, com a cor Star Silver, e que,
--    entre 2016 e 2026, fizeram um ou mais pedidos de assistência para
--    esse(s) veículo(s), devendo apenas ser consideradas assistências que
--    tenham sido atribuídas a turnos do mecânico com número de empregado
--    1675. A data de cada pedido e a matrícula do veículo assistido também
--    devem ser mostrados, bem como a idade do veículo, em anos, aquando de
--    cada pedido de assistência. O resultado deve ser ordenado pelo nome e
--    número das sócias de forma ascendente e pela data do pedido de forma
--    descendente.
SELECT S.numero, S.nome, P.data, V.matricula,
        TO_CHAR(P.data, 'YYYY') - V.ano AS idade_veiculo
  FROM socio S, veiculo V, pedido P, turno T
 WHERE (S.numero = V.socio)
    AND (V.matricula = P.veiculo)
    AND (P.turno = T.id)
    AND (S.genero = 'FEMININO')
    AND (TO_CHAR(S.nascimento, 'YYYY') = '1990')
    AND (V.marca = 'Opel')
    AND (V.modelo = 'Corsa')
    AND (V.cor = 'Star Silver')
    AND (TO_CHAR(P.data, 'YYYY') BETWEEN '2016' AND '2026')
    AND (T.mecanico = 1675)
 ORDER BY S.nome ASC, S.numero ASC, P.data DESC;
--
-- 2. Número e nome dos sócios com nome começado pela letra 'D' ou 'M', que
--    nunca fizeram pedidos de assistência entre as 12 e as 18 horas da tarde
--    devido a um problema de pneu furado, ou então que fizeram até um total
--    de cinco pedidos nessas circunstâncias. Adicionalmente, os sócios não
--    podem possuir veículos com a cor Evening Orchid. O resultado deve ser
--    ordenado pelo número de sócio de forma ascendente.
SELECT S.numero, S.nome
  FROM socio S
 WHERE ((S.nome LIKE 'D%') OR (S.nome LIKE 'M%'))
    AND (S.numero NOT IN (SELECT V1.socio
                            FROM veiculo V1
                           WHERE (V1.cor = 'Evening Orchid')
                           )
        )
    AND (S.numero NOT IN (SELECT V2.socio
                            FROM veiculo V2, pedido P
                           WHERE (V2.matricula = P.veiculo)
                            AND (P.problema = 'Pneu furado')
                            AND (TO_CHAR(P.data, 'HH24') BETWEEN '12' AND '17')
                           GROUP BY V2.socio
                          HAVING(COUNT(*) > 5)
                            )
        )
 ORDER BY S.numero ASC;
--
-- 3.Número e nome dos sócios que fizeram tantos pedidos de assistência que
--   já conhecem todos os mecânicos do clube, ou seja, cujas assistências de
--   veículos foram atribuídas a turnos de todos os mecânicos.
--   Adicionalmente, os sócios têm de possuir mais veículos do que a média
--   de veículos por sócio, e as referidas assistências não podem ter
--   demorado mais do que uma hora. O resultado deve ser ordenado pelo
--   número de sócio de forma ascendente.
SELECT S.numero, S.nome
  FROM socio S, veiculo V
 WHERE (S.numero = V.socio)
   AND (NOT EXISTS (SELECT T1.mecanico
                       FROM turno T1
                     WHERE (NOT EXISTS (SELECT P.veiculo
                                          FROM veiculo V2, pedido P, turno T2
                                         WHERE (V2.matricula = P.veiculo)
                                            AND (P.turno = T2.id)
                                            AND (S.numero = V2.socio)
                                            AND (T2.mecanico = T1.mecanico)
                                            AND (P.ate <= P.desde + 1/24)
                                        )
                            )
                    )
        )
 GROUP BY S.numero, S.nome
HAVING (COUNT(*) > (SELECT AVG(COUNT(*))
                      FROM veiculo V3
                     GROUP BY V3.socio))
 ORDER BY S.numero ASC;
--
-- 4.Número e nome dos sócios com maior número de pedidos de assistência em
--   cada ano, separadamente para mulheres e homens, devendo o género do
--   sócio e o número total de pedidos de assistência em cada ano também
--   aparecer no resultado. No caso de haver mais do que um sócio do mesmo
--   género com o mesmo número máximo de pedidos de assistência num ano,
--   devem ser mostrados todos esses sócios. A resultado deve ser ordenado
--   pelo ano de forma descendente e pelo género e número de sócio de forma
--   ascendente. Nota: se, para um dado ano e género de sócio, não tiverem
--   sido feitos pedidos de assistência, essa combinação de ano e género não
--   deve aparecer no resultado.
SELECT TO_CHAR(P.data, 'YYYY') AS ano, S.genero, S.numero, S.nome,
       COUNT(*) AS num_pedidos
  FROM socio S, veiculo V, pedido P
 WHERE (S.numero = V.socio)
   AND (V.matricula = P.veiculo)
   AND (S.genero IN ('FEMININO', 'MASCULINO'))
  GROUP BY TO_CHAR(P.data, 'YYYY'), S.genero, S.numero, S.nome
HAVING (COUNT(*) >= ALL (SELECT COUNT(*)
                           FROM socio S2, veiculo V2, pedido P2
                          WHERE (S2.numero = V2.socio)
                            AND (V2.matricula = P2.veiculo)
                            AND (S2.genero = S.genero)
                            AND (TO_CHAR(P2.data, 'YYYY')) =
                                (TO_CHAR(P.data, 'YYYY'))
                         GROUP BY S2.numero
                        )
        )
 ORDER BY ano DESC, S.genero ASC, S.numero ASC;