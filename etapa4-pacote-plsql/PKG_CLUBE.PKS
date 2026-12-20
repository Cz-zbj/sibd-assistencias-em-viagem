-- SIBD 2026/2027 - Etapa 4 do Projeto
-- Grupo 06
--
-- Cristiano Zhou,  nº 65581, TP13
-- Sofia Ye,        nº 65637, TP13
-- Bruno Xu,        nº 65677, TP13
-- ShangCheng Lin,  nº 65645, TP13
--
-- Exceções lançadas pelos procedimentos e funções do pacote:
--
--   -20001  Sócio com menos de 16 anos (RIA-06).
--   -20002  Sócio inexistente.
--   -20003  Ano de fabrico posterior ao ano atual (RIA-07).
--   -20004  Veículo inexistente.
--   -20005  Turno interseta outro turno do mesmo mecânico (RIA-11).
--   -20006  Turno inexistente.
--   -20007  Combinação de argumentos inválida em regista_pedido.
--   -20008  Pedido de assistência inexistente.
--   -20009  Pedido de assistência no estado errado para a operação.
--   -20010  Assistência fora do período do turno (RIA-15, RIA-17).
--   -20011  Assistência interseta outra assistência do mesmo mecânico.
--   -20090  Violação de PRIMARY KEY.
--   -20091  Violação de UNIQUE.
--   -20092  Violação de FOREIGN KEY (referência inexistente).
--   -20093  Violação de FOREIGN KEY (dados referenciados).
--   -20094  Violação de NOT NULL.
--   -20095  Violação de CHECK.
--
CREATE OR REPLACE PACKAGE pkg_clube IS
--
  FUNCTION regista_socio(
    nome_in         IN socio.nome%TYPE,
    genero_in       IN socio.genero%TYPE,
    nascimento_in   IN socio.nascimento%TYPE)
    RETURN NUMBER;
-- 
  PROCEDURE regista_veiculo(
    matricula_in IN veiculo.matricula%TYPE,
    marca_in     IN veiculo.marca%TYPE,
    modelo_in    IN veiculo.modelo%TYPE,
    ano_in       IN veiculo.ano%TYPE,
    cor_in       IN veiculo.cor%TYPE,
    socio_in     IN veiculo.socio%TYPE);
--
  FUNCTION regista_turno(
    mecanico_in IN turno.mecanico%TYPE,
    desde_in    IN turno.desde%TYPE,
    ate_in      IN turno.ate%TYPE)
    RETURN NUMBER;
-- 
  PROCEDURE regista_pedido(
    veiculo_in  IN pedido.veiculo%TYPE,
    data_in     IN pedido.data%TYPE,
    problema_in IN pedido.problema%TYPE := NULL,
    turno_in    IN pedido.turno%TYPE    := NULL,
    desde_in    IN pedido.desde%TYPE    := NULL,
    ate_in      IN pedido.ate%TYPE      := NULL);
--
  PROCEDURE remove_pedido(
    veiculo_in IN pedido.veiculo%TYPE,
    data_in    IN pedido.data%TYPE);
--
  PROCEDURE remove_turno(
    id_in IN turno.id%TYPE);
--
  PROCEDURE remove_veiculo(
    matricula_in IN veiculo.matricula%TYPE);
--
  PROCEDURE remove_socio(
    numero_in IN socio.numero%TYPE);
--
  FUNCTION lista_veiculos(
    socio_in IN veiculo.socio%TYPE,
    ano_in   IN veiculo.ano%TYPE)
    RETURN SYS_REFCURSOR;
END pkg_clube;
/