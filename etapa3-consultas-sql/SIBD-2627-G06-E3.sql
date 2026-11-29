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
-- 1. numero e nome das SOCIAS nascido em 1990 -- finish 
--  que tem PELO MENOS um veiculo de marca opel e modelo corsa e cor star silver -- finish
--  entre 2016 e 2026 fez UM OU MAIS pedidos de assistencia para este veiculo -- finish
--  tenham sido ATRIBUIDA a turnos do mecânico com número de empregado 1675.--finish 
-- MOSTRAR a data de cada pedido e a matricula do veiculo assistido -- finish
-- a idade do veiculo em anos -- finish
-- O resultado deve ser ORDENADA pelo nome e número das sócias de forma ascendente --finish
-- e pela data do pedido de forma descendente.--finish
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
--  e que nunca fez o pedido entre 12 e as 18h OU fizeram ate um total de 5 pedidos 
--  eles nao podem usar veiculos com cor Evening Orchid
--  ORDENAR pelo numero de socio em ASC ascendente 
SELECT S.numero, S.nome
  FROM socio S
 WHERE ((S.nome LIKE 'D%') OR (S.nome LIKE 'M%'))
    AND (S.numero NOT IN (SELECT V1.socio
                            FROM veiculo V1
                           WHERE (V1.cor = 'Evening Orchid')
                           ))
    AND (S.numero NOT IN (SELECT V2.socio
                            FROM veiculo V2, pedido P
                           WHERE (V2.matricula = P.veiculo)
                            AND (P.problema = 'Pneu furado')
                            AND (TO_CHAR(P.data, 'HH24') BETWEEN '12' AND '17')
                           GROUP BY V2.socio
                          HAVING(COUNT(*) > 5)
                            ))
 ORDER BY S.numero ASC;
 
 
 
 
 
