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
-- 1. numero e nome das SOCIAS nascido em 1990 que tem 
--    PELO MENOS um veiculo de marca opel e modelo corsa e cor star silver 
--  entre 2016 e 2026 fez UM OU MAIS pedidos de assistencia para este veiculo 
--  tenham sido ATRIBUIDA a turnos do mecânico com número de empregado 1675. 
-- MOSTRAR a data de cada pedido e a matricula do veiculo assistido
-- a idade do veiculo em anos
-- O resultado deve ser ORDENADA 
--                      pelo nome e número das sócias de forma ascendente 
--                      e pela data do pedido de forma descendente
--
SELECT S.numero, S.nome, p.data, V.matricula,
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
-- 2. numero e nome dos socios com nome começado pelo D ou M --finish
--  e que nunca fez o pedido entre 12 e as 18h OU 
--                                          fizeram ate um total de 5 pedidos 
--  eles nao podem usar veiculos com cor Evening Orchid
--  ORDENAR pelo numero de socio em ASC ascendente 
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
-- 3. numero e nomes dos socios que ja fizeram tantos pedidos e que ja conhecem 
--      todos os mecanicos do clube 
--      ou seja cujas assistências de veículos 
--      foram atribuídas a turnos de todos os mecânicos
--  OS SOCIOS têm de possuir mais veículos do que a média de veículos por sócio
--     referidas assistências não podem ter demorado mais do que uma hora
-- ORDENAR pelo numero de socio ASC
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
-- 4. numero e nome dos socios com maior numero de pedido em cada ano.
-- separado para mulheres e homem LOGO 
-- o genero e o numero total de pedidos em cada ano deve aparecer no resultado
-- NO CASO se tiver um sovio de mesmo genio e com o mesmo numero de pedido
-- deve ser mostrado todos esses socios 
-- ORDENADO pelo ano de forma decrescente e pelo genero e o numero de socio ASC 
-- se uma pessoa nao fez o pedido LOGO
-- essa combinacao de genero com o ano nao deve ser mostrado no resultado 
SELECT
  FROM 
 WHERE 
 ORDER
 
 
