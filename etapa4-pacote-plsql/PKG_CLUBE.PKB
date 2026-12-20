-- SIBD 2026/2027 - Etapa 4 do Projeto
-- Grupo 06
--
-- Cristiano Zhou,  nº 65581, TP13
-- Sofia Ye,        nº 65637, TP13
-- Bruno Xu,        nº 65677, TP13
-- ShangCheng Lin,  nº 65645, TP13
--
CREATE OR REPLACE PACKAGE BODY pkg_clube IS
--
  estado_pedida    CONSTANT pedido.estado%TYPE := 'ASSISTÊNCIA PEDIDA';
  estado_em_curso  CONSTANT pedido.estado%TYPE := 'ASSISTÊNCIA EM CURSO';
  estado_concluida CONSTANT pedido.estado%TYPE := 'ASSISTÊNCIA CONCLUÍDA';
--
  -- Idade mínima de um sócio no registo (RIA-06).
  idade_minima_socio CONSTANT NUMBER := 16;
--
  -- Converte exceções de restrições declarativas em exceções com mensagens
  -- inteligíveis. Só é visível dentro do pacote. Se a exceção não vier de
  -- uma restrição declarativa, não faz nada e quem invoca faz RAISE.
  PROCEDURE trata_excecao_declarativa
  IS
    restricao VARCHAR(128)  := NULL;
    coluna    VARCHAR(128)  := NULL;
    mensagem  VARCHAR(4000) := NULL;
  BEGIN
    -- Ex. 'ORA-02290: check constraint (SIBD06.CK_SOCIO_GENERO) violated'
    --     devolve 'CK_SOCIO_GENERO'.
    restricao := REGEXP_SUBSTR(SQLERRM, '(PK|UN|FK|CK)_[A-Z0-9_]+');
--
    IF (SQLCODE = -1) THEN
      IF (restricao = 'UN_TURNO_MECANICO_DESDE') THEN
        RAISE_APPLICATION_ERROR(-20091,
          'O mecânico já tem um turno a começar nessa data.');
      ELSIF (restricao = 'PK_SOCIO') THEN
        mensagem := 'Já existe um sócio com esse número.';
      ELSIF (restricao = 'PK_VEICULO') THEN
        mensagem := 'Já existe um veículo com essa matrícula.';
      ELSIF (restricao = 'PK_TURNO') THEN
        mensagem := 'Já existe um turno com esse identificador.';
      ELSIF (restricao = 'PK_PEDIDO') THEN
        mensagem := 'Já existe um pedido de assistência para esse ' ||
                    'veículo nessa data.';
      ELSE
        mensagem := 'Dados duplicados (' || restricao || ').';
      END IF;
      RAISE_APPLICATION_ERROR(-20090, mensagem);
--
    ELSIF (SQLCODE = -2291) THEN
      IF (restricao = 'FK_VEICULO_SOCIO') THEN
        mensagem := 'O sócio indicado não existe.';
      ELSIF (restricao = 'FK_PEDIDO_VEICULO') THEN
        mensagem := 'O veículo indicado não existe.';
      ELSIF (restricao = 'FK_PEDIDO_TURNO') THEN
        mensagem := 'O turno indicado não existe.';
      ELSE
        mensagem := 'Referência a dados inexistentes (' || restricao || ').';
      END IF;
      RAISE_APPLICATION_ERROR(-20092, mensagem);
--
    ELSIF (SQLCODE = -2292) THEN
      RAISE_APPLICATION_ERROR(-20093,
        'Os dados a remover são referenciados por outros dados (' ||
        restricao || ').');
--
    ELSIF (SQLCODE IN (-1400, -1407)) THEN
      coluna := REGEXP_SUBSTR(SQLERRM, '"[A-Z0-9_]+"\."[A-Z0-9_]+"\)');
      coluna := REPLACE(REPLACE(coluna, '"', ''), ')', '');
      RAISE_APPLICATION_ERROR(-20094,
        'Falta indicar um valor obrigatório (' || coluna || ').');
--
    ELSIF (SQLCODE = -2290) THEN
      IF (restricao = 'CK_SOCIO_NUMERO') THEN
        mensagem := 'O número de sócio tem de ser positivo.';
      ELSIF (restricao = 'CK_SOCIO_GENERO') THEN
        mensagem := 'O género tem de ser FEMININO, MASCULINO, ou OUTRO.';
      ELSIF (restricao = 'CK_SOCIO_NASCIMENTO') THEN
        mensagem := 'A data de nascimento não pode ser anterior a 1900.';
      ELSIF (restricao = 'CK_VEICULO_MATRICULA') THEN
        mensagem := 'A matrícula não tem um formato válido ' ||
                    '(ex. AA-00-00, 00-00-AA, 00-AA-00, ou AA-00-AA).';
      ELSIF (restricao = 'CK_VEICULO_ANO') THEN
        mensagem := 'O ano de fabrico tem de ser posterior a 1900.';
      ELSIF (restricao = 'CK_TURNO_ID') THEN
        mensagem := 'O identificador do turno tem de ser positivo.';
      ELSIF (restricao IN ('CK_TURNO_DESDE', 'CK_TURNO_ATE')) THEN
        mensagem := 'As datas do turno não podem ser anteriores a 1900.';
      ELSIF (restricao = 'CK_TURNO_DESDE_ATE') THEN
        mensagem := 'O turno tem de começar antes de terminar (RIA-10).';
      ELSIF (restricao = 'CK_PEDIDO_DATA') THEN
        mensagem := 'A data do pedido não pode ser anterior a 1900.';
      ELSIF (restricao = 'CK_PEDIDO_ESTADO') THEN
        mensagem := 'O estado do pedido não é coerente com as datas ' ||
                    'da assistência (RIA-38, RIA-39, RIA-40).';
      ELSIF (restricao = 'CK_PEDIDO_DESDE_DATA') THEN
        mensagem := 'A assistência tem de começar depois da data do ' ||
                    'pedido (RIA-14).';
      ELSIF (restricao = 'CK_PEDIDO_DESDE_ATE') THEN
        mensagem := 'A assistência tem de terminar depois de ter ' ||
                    'começado (RIA-16).';
      ELSE
        mensagem := 'Condição violada (' || restricao || ').';
      END IF;
      RAISE_APPLICATION_ERROR(-20095, mensagem);
    END IF;
  END trata_excecao_declarativa;
--
  PROCEDURE obtem_pedido(
    veiculo_in IN  pedido.veiculo%TYPE,
    data_in    IN  pedido.data%TYPE,
    estado_out OUT pedido.estado%TYPE,
    turno_out  OUT pedido.turno%TYPE,
    desde_out  OUT pedido.desde%TYPE)
  IS
  BEGIN
    SELECT estado, turno, desde
      INTO estado_out, turno_out, desde_out
      FROM pedido
     WHERE (veiculo = veiculo_in)
       AND (data = data_in);
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20008,
        'Não existe pedido de assistência para o veículo ' || veiculo_in ||
        ' na data ' || TO_CHAR(data_in, 'DD.MM.YYYY HH24:MI') || '.');
  END obtem_pedido;
--
  PROCEDURE obtem_turno(
    id_in        IN  turno.id%TYPE,
    mecanico_out OUT turno.mecanico%TYPE,
    desde_out    OUT turno.desde%TYPE,
    ate_out      OUT turno.ate%TYPE)
  IS
  BEGIN
    SELECT mecanico, desde, ate
      INTO mecanico_out, desde_out, ate_out
      FROM turno
     WHERE (id = id_in);
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20006,
        'Não existe turno com o identificador ' || id_in || '.');
  END obtem_turno;
--
  FUNCTION regista_socio(
    nome_in       IN socio.nome%TYPE,
    genero_in     IN socio.genero%TYPE,
    nascimento_in IN socio.nascimento%TYPE)
    RETURN NUMBER
  IS
    numero_novo socio.numero%TYPE := NULL;
  BEGIN
    -- RIA-06: o sócio faz 16 anos 16*12 meses depois de nascer.
    IF (ADD_MONTHS(nascimento_in, 12 * idade_minima_socio) > SYSDATE) THEN
      RAISE_APPLICATION_ERROR(-20001,
        'O sócio tem de ter ' || idade_minima_socio ||
        ' ou mais anos (RIA-06).');
    END IF;
--
    SELECT NVL(MAX(numero), 0) + 1
      INTO numero_novo
      FROM socio;
--
    INSERT INTO socio (numero, nome, genero, nascimento)
         VALUES (numero_novo, nome_in, genero_in, nascimento_in);
--
    RETURN numero_novo;
  EXCEPTION
    WHEN OTHERS THEN
      trata_excecao_declarativa;
      RAISE;
  END regista_socio;
--
  PROCEDURE regista_veiculo(
    matricula_in IN veiculo.matricula%TYPE,
    marca_in     IN veiculo.marca%TYPE,
    modelo_in    IN veiculo.modelo%TYPE,
    ano_in       IN veiculo.ano%TYPE,
    cor_in       IN veiculo.cor%TYPE,
    socio_in     IN veiculo.socio%TYPE)
  IS
  BEGIN
    -- RIA-07: o ano de fabrico não pode ser posterior ao ano atual.
    IF (ano_in > EXTRACT(YEAR FROM SYSDATE)) THEN
      RAISE_APPLICATION_ERROR(-20003,
        'O ano de fabrico (' || ano_in || ') não pode ser posterior ' ||
        'ao ano atual (RIA-07).');
    END IF;
--
    INSERT INTO veiculo (matricula, marca, modelo, ano, cor, socio)
         VALUES (matricula_in, marca_in, modelo_in, ano_in, cor_in, socio_in);
  EXCEPTION
    WHEN OTHERS THEN
      trata_excecao_declarativa;
      RAISE;
  END regista_veiculo;
--
  FUNCTION regista_turno(
    mecanico_in IN turno.mecanico%TYPE,
    desde_in    IN turno.desde%TYPE,
    ate_in      IN turno.ate%TYPE)
    RETURN NUMBER
  IS
    id_novo             turno.id%TYPE := NULL;
    turnos_intersetados NUMBER        := 0;
  BEGIN
    -- RIA-11: dois períodos intersetam-se se cada um começar antes de o
    -- outro terminar.
    SELECT COUNT(*)
      INTO turnos_intersetados
      FROM turno
     WHERE (mecanico = mecanico_in)
       AND (desde < ate_in)
       AND (ate > desde_in);
--
    IF (turnos_intersetados > 0) THEN
      RAISE_APPLICATION_ERROR(-20005,
        'O turno interseta outro turno do mecânico ' || mecanico_in ||
        ' (RIA-11).');
    END IF;
--
    SELECT NVL(MAX(id), 0) + 1
      INTO id_novo
      FROM turno;
--
    INSERT INTO turno (id, mecanico, desde, ate)
         VALUES (id_novo, mecanico_in, desde_in, ate_in);
--
    RETURN id_novo;
  EXCEPTION
    WHEN OTHERS THEN
      trata_excecao_declarativa;
      RAISE;
  END regista_turno;
--
  -- Argumentos indicados: só problema -> ASSISTÊNCIA PEDIDA;
  -- turno e desde -> ASSISTÊNCIA EM CURSO; 
  -- só ate -> ASSISTÊNCIA CONCLUÍDA.
  PROCEDURE regista_pedido(
    veiculo_in  IN pedido.veiculo%TYPE,
    data_in     IN pedido.data%TYPE,
    problema_in IN pedido.problema%TYPE := NULL,
    turno_in    IN pedido.turno%TYPE    := NULL,
    desde_in    IN pedido.desde%TYPE    := NULL,
    ate_in      IN pedido.ate%TYPE      := NULL)
  IS
    estado_atual   pedido.estado%TYPE  := NULL;
    turno_atual    pedido.turno%TYPE   := NULL;
    desde_atual    pedido.desde%TYPE   := NULL;
    mecanico_turno turno.mecanico%TYPE := NULL;
    desde_turno    turno.desde%TYPE    := NULL;
    ate_turno      turno.ate%TYPE      := NULL;
    assistencias_intersetadas NUMBER   := 0;
  BEGIN
    IF ((turno_in IS NULL) AND (desde_in IS NULL) AND (ate_in IS NULL)) THEN
      INSERT INTO pedido (veiculo, data, problema, estado)
           VALUES (veiculo_in, data_in, problema_in, estado_pedida);
--
    ELSIF ((turno_in IS NOT NULL) AND (desde_in IS NOT NULL) AND
           (ate_in IS NULL)) THEN
      obtem_pedido(veiculo_in, data_in, estado_atual, turno_atual,
                   desde_atual);
      IF (estado_atual <> estado_pedida) THEN
        RAISE_APPLICATION_ERROR(-20009,
          'Só um pedido no estado ' || estado_pedida ||
          ' pode passar ao estado ' || estado_em_curso || '.');
      END IF;
--
      -- RIA-15: a assistência começa dentro do período do turno.
      obtem_turno(turno_in, mecanico_turno, desde_turno, ate_turno);
      IF ((desde_in < desde_turno) OR (desde_in >= ate_turno)) THEN
        RAISE_APPLICATION_ERROR(-20010,
          'A assistência tem de começar dentro do período do turno ' ||
          turno_in || ' (RIA-15).');
      END IF;
--
      SELECT COUNT(*)
        INTO assistencias_intersetadas
        FROM pedido P, turno T
       WHERE (P.turno = T.id)
         AND (T.mecanico = mecanico_turno)
         AND (P.desde <= desde_in)
         AND ((P.ate IS NULL) OR (P.ate > desde_in));
--
      IF (assistencias_intersetadas > 0) THEN
        RAISE_APPLICATION_ERROR(-20011,
          'A assistência interseta outra assistência do mecânico ' ||
          mecanico_turno || '.');
      END IF;
--
      UPDATE pedido
         SET estado = estado_em_curso,
             turno  = turno_in,
             desde  = desde_in
       WHERE (veiculo = veiculo_in)
         AND (data = data_in);
--
    ELSIF ((turno_in IS NULL) AND (desde_in IS NULL) AND
           (ate_in IS NOT NULL)) THEN
      obtem_pedido(veiculo_in, data_in, estado_atual, turno_atual,
                   desde_atual);
      IF (estado_atual <> estado_em_curso) THEN
        RAISE_APPLICATION_ERROR(-20009,
          'Só um pedido no estado ' || estado_em_curso ||
          ' pode passar ao estado ' || estado_concluida || '.');
      END IF;
--
      -- RIA-17: a assistência termina dentro do período do turno.
      obtem_turno(turno_atual, mecanico_turno, desde_turno, ate_turno);
      IF (ate_in > ate_turno) THEN
        RAISE_APPLICATION_ERROR(-20010,
          'A assistência tem de terminar dentro do período do turno ' ||
          turno_atual || ' (RIA-17).');
      END IF;
--
      SELECT COUNT(*)
        INTO assistencias_intersetadas
        FROM pedido P, turno T
       WHERE (P.turno = T.id)
         AND (T.mecanico = mecanico_turno)
         AND (NOT ((P.veiculo = veiculo_in) AND (P.data = data_in)))
         AND (P.desde < ate_in)
         AND ((P.ate IS NULL) OR (P.ate > desde_atual));
--
      IF (assistencias_intersetadas > 0) THEN
        RAISE_APPLICATION_ERROR(-20011,
          'A assistência interseta outra assistência do mecânico ' ||
          mecanico_turno || '.');
      END IF;
--
      UPDATE pedido
         SET estado = estado_concluida,
             ate    = ate_in
       WHERE (veiculo = veiculo_in)
         AND (data = data_in);
--
    ELSE
      RAISE_APPLICATION_ERROR(-20007,
        'Combinação de argumentos inválida: indique só o problema ' ||
        '(pedida), o turno e o início (em curso), ou só o fim ' ||
        '(concluída).');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      trata_excecao_declarativa;
      RAISE;
  END regista_pedido;
--
  PROCEDURE remove_pedido(
    veiculo_in IN pedido.veiculo%TYPE,
    data_in    IN pedido.data%TYPE)
  IS
  BEGIN
    DELETE FROM pedido
     WHERE (veiculo = veiculo_in)
       AND (data = data_in);
--
    IF (SQL%ROWCOUNT = 0) THEN
      RAISE_APPLICATION_ERROR(-20008,
        'Não existe pedido de assistência para o veículo ' || veiculo_in ||
        ' na data ' || TO_CHAR(data_in, 'DD.MM.YYYY HH24:MI') || '.');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      trata_excecao_declarativa;
      RAISE;
  END remove_pedido;
--
  PROCEDURE remove_turno(
    id_in IN turno.id%TYPE)
  IS
  BEGIN
    FOR pedido_turno IN (SELECT veiculo, data
                           FROM pedido
                          WHERE (turno = id_in)) LOOP
      remove_pedido(pedido_turno.veiculo, pedido_turno.data);
    END LOOP;
--
    DELETE FROM turno
     WHERE (id = id_in);
--
    IF (SQL%ROWCOUNT = 0) THEN
      RAISE_APPLICATION_ERROR(-20006,
        'Não existe turno com o identificador ' || id_in || '.');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      trata_excecao_declarativa;
      RAISE;
  END remove_turno;
--
  PROCEDURE remove_veiculo(
    matricula_in IN veiculo.matricula%TYPE)
  IS
  BEGIN
    FOR pedido_veiculo IN (SELECT veiculo, data
                             FROM pedido
                            WHERE (veiculo = matricula_in)) LOOP
      remove_pedido(pedido_veiculo.veiculo, pedido_veiculo.data);
    END LOOP;
--
    DELETE FROM veiculo
     WHERE (matricula = matricula_in);
--
    IF (SQL%ROWCOUNT = 0) THEN
      RAISE_APPLICATION_ERROR(-20004,
        'Não existe veículo com a matrícula ' || matricula_in || '.');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      trata_excecao_declarativa;
      RAISE;
  END remove_veiculo;
--
  PROCEDURE remove_socio(
    numero_in IN socio.numero%TYPE)
  IS
  BEGIN
    FOR veiculo_socio IN (SELECT matricula
                            FROM veiculo
                           WHERE (socio = numero_in)) LOOP
      remove_veiculo(veiculo_socio.matricula);
    END LOOP;
--
    DELETE FROM socio
     WHERE (numero = numero_in);
--
    IF (SQL%ROWCOUNT = 0) THEN
      RAISE_APPLICATION_ERROR(-20002,
        'Não existe sócio com o número ' || numero_in || '.');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      trata_excecao_declarativa;
      RAISE;
  END remove_socio;
--
  FUNCTION lista_veiculos(
    socio_in IN veiculo.socio%TYPE,
    ano_in   IN veiculo.ano%TYPE)
    RETURN SYS_REFCURSOR
  IS
    cursor_veiculos SYS_REFCURSOR;
  BEGIN
    OPEN cursor_veiculos FOR
      SELECT matricula, marca, modelo, ano
        FROM veiculo
       WHERE (socio = socio_in)
         AND (ano >= ano_in);
--
    RETURN cursor_veiculos;
  END lista_veiculos;
--
END pkg_clube;
/