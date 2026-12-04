-- Cada execução nova recebe um id próprio; os vínculos antigos ficam na execução 1.
SET @materna_execucao_column_exists = (
    SELECT COUNT(*)
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'tbl_jornada_doacao'
      AND COLUMN_NAME = 'id_execucao'
);
SET @materna_execucao_ddl = IF(
    @materna_execucao_column_exists = 0,
    'ALTER TABLE tbl_jornada_doacao ADD COLUMN id_execucao INT NOT NULL DEFAULT 1 AFTER ciclo',
    'SELECT 1'
);
PREPARE materna_execucao_stmt FROM @materna_execucao_ddl;
EXECUTE materna_execucao_stmt;
DEALLOCATE PREPARE materna_execucao_stmt;

-- Diagnostico somente: revise os registros retornados antes de decidir qualquer
-- alteracao funcional em is_repetivel. Esta migracao nunca altera essa coluna.
SELECT id, id_jornada, ordem, titulo, is_repetivel,
       is_solicita_arquivo, is_agendavel
FROM tbl_etapa
WHERE is_repetivel = TRUE
  AND (is_solicita_arquivo = TRUE OR is_agendavel = TRUE)
ORDER BY id_jornada, ordem, id;

SELECT id_doadora, id_jornada, id_instituicao, id_execucao, id_etapa, COUNT(*) AS quantidade
FROM tbl_jornada_doacao
GROUP BY id_doadora, id_jornada, id_instituicao, id_execucao, id_etapa
HAVING COUNT(*) > 1;

-- Vínculos abertos em execuções antigas podem fazer a API reabrir progresso velho.
-- Diagnóstico apenas: não altera nem encerra registros.
SELECT antiga.id, antiga.id_doadora, antiga.id_jornada, antiga.id_instituicao,
       antiga.id_execucao AS execucao_aberta_antiga,
       mais_recente.ultima_execucao
FROM tbl_jornada_doacao AS antiga
INNER JOIN (
    SELECT id_doadora, id_jornada, id_instituicao, MAX(id_execucao) AS ultima_execucao
    FROM tbl_jornada_doacao
    GROUP BY id_doadora, id_jornada, id_instituicao
) AS mais_recente
    ON mais_recente.id_doadora = antiga.id_doadora
   AND mais_recente.id_jornada = antiga.id_jornada
   AND mais_recente.id_instituicao = antiga.id_instituicao
WHERE antiga.encerrado = FALSE
  AND antiga.id_execucao < mais_recente.ultima_execucao
ORDER BY antiga.id_doadora, antiga.id_jornada, antiga.id_instituicao,
         antiga.id_execucao, antiga.id;

DROP PROCEDURE IF EXISTS procvincularetapadoadora;

DELIMITER $$

CREATE PROCEDURE procvincularetapadoadora (
    IN  p_id_doadora        INT,
    IN  p_id_etapa          INT,
    IN  p_id_instituicao    INT,
    IN  p_id_jornada        INT,
    OUT p_id_jornada_doacao INT
)
BEGIN
    DECLARE v_id_doadora INT;
    DECLARE v_ordem INT;
    DECLARE v_is_repetivel BOOLEAN;
    DECLARE v_id_execucao INT DEFAULT 0;
    DECLARE v_id_existente INT DEFAULT NULL;
    DECLARE v_etapas_anteriores_pendentes INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF NOT EXISTS (SELECT 1 FROM tbl_doadora WHERE id = p_id_doadora) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: doadora nao encontrada.';
    END IF;

    SELECT id INTO v_id_doadora
    FROM tbl_doadora
    WHERE id = p_id_doadora
    FOR UPDATE;

    IF NOT EXISTS (
        SELECT 1
        FROM tbl_etapa AS etapa
        INNER JOIN tbl_jornada AS jornada
            ON jornada.id = etapa.id_jornada
        WHERE etapa.id = p_id_etapa
          AND jornada.id = p_id_jornada
          AND jornada.id_instituicao = p_id_instituicao
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: etapa, jornada ou instituicao nao correspondem.';
    END IF;

    SELECT ordem, is_repetivel
    INTO v_ordem, v_is_repetivel
    FROM tbl_etapa
    WHERE id = p_id_etapa;

    SELECT COALESCE(MAX(id_execucao), 0)
    INTO v_id_execucao
    FROM tbl_jornada_doacao
    WHERE id_doadora = p_id_doadora
      AND id_instituicao = p_id_instituicao
      AND id_jornada = p_id_jornada;

    IF v_id_execucao = 0 THEN
        SET v_id_execucao = 1;
    ELSEIF NOT EXISTS (
        SELECT 1
        FROM tbl_jornada_doacao
        WHERE id_doadora = p_id_doadora
          AND id_instituicao = p_id_instituicao
          AND id_jornada = p_id_jornada
          AND id_execucao = v_id_execucao
          AND encerrado = FALSE
    ) THEN
        SET v_id_execucao = v_id_execucao + 1;
    END IF;

    SELECT MAX(id)
    INTO v_id_existente
    FROM tbl_jornada_doacao
    WHERE id_doadora = p_id_doadora
      AND id_etapa = p_id_etapa
      AND id_instituicao = p_id_instituicao
      AND id_jornada = p_id_jornada
      AND id_execucao = v_id_execucao
      AND encerrado = FALSE
      AND (v_is_repetivel = TRUE OR data_conclusao IS NULL);

    IF v_id_existente IS NOT NULL THEN
        SELECT id INTO v_id_existente
        FROM tbl_jornada_doacao
        WHERE id = v_id_existente
        FOR UPDATE;
        SET p_id_jornada_doacao = v_id_existente;
    ELSE
        IF EXISTS (
            SELECT 1
            FROM tbl_jornada_doacao
            WHERE id_doadora = p_id_doadora
              AND id_etapa = p_id_etapa
              AND id_instituicao = p_id_instituicao
              AND id_jornada = p_id_jornada
              AND id_execucao = v_id_execucao
        ) THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erro: a doadora ja concluiu ou encerrou esta etapa.';
        END IF;

        SELECT COUNT(*)
        INTO v_etapas_anteriores_pendentes
        FROM tbl_etapa AS anterior
        WHERE anterior.id_jornada = p_id_jornada
          AND (
            anterior.ordem < v_ordem
            OR (anterior.ordem = v_ordem AND anterior.id < p_id_etapa)
          )
          AND NOT EXISTS (
            SELECT 1
            FROM tbl_jornada_doacao AS vinculo_anterior
            WHERE vinculo_anterior.id_doadora = p_id_doadora
              AND vinculo_anterior.id_etapa = anterior.id
              AND vinculo_anterior.id_instituicao = p_id_instituicao
              AND vinculo_anterior.id_jornada = p_id_jornada
              AND vinculo_anterior.id_execucao = v_id_execucao
              AND (
                (anterior.is_repetivel = TRUE AND vinculo_anterior.encerrado = TRUE)
                OR (
                    anterior.is_repetivel = FALSE
                    AND vinculo_anterior.data_conclusao IS NOT NULL
                    AND vinculo_anterior.encerrado = FALSE
                )
              )
          );

        IF v_etapas_anteriores_pendentes > 0 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erro: conclua as etapas anteriores antes de criar este vinculo.';
        END IF;

        INSERT INTO tbl_jornada_doacao
            (ciclo, data_conclusao, id_etapa, id_doadora, id_instituicao, id_jornada, id_execucao)
        VALUES
            (IF(v_is_repetivel, 0, 1), NULL, p_id_etapa, p_id_doadora, p_id_instituicao, p_id_jornada, v_id_execucao);

        SET p_id_jornada_doacao = LAST_INSERT_ID();
    END IF;
END$$

DROP PROCEDURE IF EXISTS procagendar$$

CREATE PROCEDURE procagendar (
    IN  p_id_cadastro_horario   INT,
    IN  p_id_jornada_doacao     INT,
    IN  p_id_status_agendamento INT,
    OUT p_id_agendamento        INT
)
BEGIN
    DECLARE v_is_agendavel BOOLEAN;
    DECLARE v_data_conclusao DATE;
    DECLARE v_encerrado BOOLEAN;
    DECLARE v_id_etapa INT;
    DECLARE v_id_etapa_horario INT;
    DECLARE v_agendamento_ativo INT DEFAULT 0;
    DECLARE v_disponivel BOOLEAN;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_id_status_agendamento <> 1 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: novos agendamentos devem iniciar como pendentes.';
    END IF;

    SELECT
        etapa.is_agendavel,
        vinculo.data_conclusao,
        vinculo.encerrado,
        vinculo.id_etapa
    INTO
        v_is_agendavel,
        v_data_conclusao,
        v_encerrado,
        v_id_etapa
    FROM tbl_jornada_doacao AS vinculo
    INNER JOIN tbl_etapa AS etapa ON etapa.id = vinculo.id_etapa
    WHERE vinculo.id = p_id_jornada_doacao
    FOR UPDATE;

    IF v_is_agendavel IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: registro da jornada nao encontrado.';
    END IF;

    IF v_is_agendavel = FALSE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: esta etapa nao permite agendamento.';
    END IF;

    IF v_data_conclusao IS NOT NULL OR v_encerrado = TRUE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: a etapa deste agendamento ja foi encerrada.';
    END IF;

    SELECT COUNT(*)
    INTO v_agendamento_ativo
    FROM tbl_agendamento AS agendamento
    INNER JOIN tbl_status_agendamento AS status
        ON status.id = agendamento.id_status_agendamento
    WHERE agendamento.id_jornada_doacao = p_id_jornada_doacao
      AND LOWER(status.status) IN ('pendente', 'aceito');

    IF v_agendamento_ativo > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: esta etapa ja possui um agendamento ativo.';
    END IF;

    SELECT disponivel, id_etapa
    INTO v_disponivel, v_id_etapa_horario
    FROM tbl_cadastro_horario
    WHERE id = p_id_cadastro_horario
    FOR UPDATE;

    IF v_disponivel IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: horario nao encontrado.';
    END IF;

    IF v_id_etapa_horario <> v_id_etapa THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: o horario nao pertence a etapa agendada.';
    END IF;

    IF v_disponivel = FALSE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: este horario nao esta disponivel.';
    END IF;

    INSERT INTO tbl_agendamento
        (id_jornada_doacao, id_cadastro_horario, id_status_agendamento)
    VALUES
        (p_id_jornada_doacao, p_id_cadastro_horario, p_id_status_agendamento);

    SET p_id_agendamento = LAST_INSERT_ID();
END$$

DROP PROCEDURE IF EXISTS procatualizaragendamento$$

CREATE PROCEDURE procatualizaragendamento (
    IN p_id_agendamento         INT,
    IN p_id_status_agendamento  INT,
    IN p_id_doadora             INT
)
BEGIN
    DECLARE v_id_cadastro_horario INT;
    DECLARE v_id_status_atual INT;
    DECLARE v_id_doadora_agendamento INT;
    DECLARE v_data_conclusao DATE;
    DECLARE v_encerrado BOOLEAN;
    DECLARE v_is_agendavel BOOLEAN;
    DECLARE v_disponivel BOOLEAN;

    DECLARE v_id_status_pendente INT DEFAULT 1;
    DECLARE v_id_status_aceito INT DEFAULT 2;
    DECLARE v_id_status_recusado INT DEFAULT 3;
    DECLARE v_id_status_cancelado INT DEFAULT 4;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_id_status_agendamento NOT IN (
        v_id_status_aceito,
        v_id_status_recusado,
        v_id_status_cancelado
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: o status deve ser Aceito, Recusado ou Cancelado.';
    END IF;

    START TRANSACTION;

    SELECT
        ag.id_cadastro_horario,
        ag.id_status_agendamento,
        jd.id_doadora,
        jd.data_conclusao,
        jd.encerrado,
        etapa.is_agendavel
    INTO
        v_id_cadastro_horario,
        v_id_status_atual,
        v_id_doadora_agendamento,
        v_data_conclusao,
        v_encerrado,
        v_is_agendavel
    FROM tbl_agendamento AS ag
    INNER JOIN tbl_jornada_doacao AS jd
        ON jd.id = ag.id_jornada_doacao
    INNER JOIN tbl_etapa AS etapa
        ON etapa.id = jd.id_etapa
    WHERE ag.id = p_id_agendamento
    FOR UPDATE;

    IF v_id_cadastro_horario IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: agendamento nao encontrado.';
    END IF;

    IF p_id_status_agendamento = v_id_status_aceito
       AND v_id_status_atual = v_id_status_aceito THEN
        DO 0; -- retry idempotente
    ELSEIF p_id_status_agendamento = v_id_status_recusado
       AND v_id_status_atual = v_id_status_recusado THEN
        DO 0; -- retry idempotente
    ELSEIF p_id_status_agendamento = v_id_status_aceito THEN
        IF v_id_status_atual <> v_id_status_pendente THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erro: so e possivel alterar agendamentos pendentes.';
        END IF;

        IF v_is_agendavel = FALSE THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erro: a etapa agendada nao permite agendamento.';
        END IF;

        IF v_data_conclusao IS NOT NULL OR v_encerrado = TRUE THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erro: a etapa deste agendamento ja foi encerrada.';
        END IF;

        SELECT disponivel INTO v_disponivel
        FROM tbl_cadastro_horario
        WHERE id = v_id_cadastro_horario
        FOR UPDATE;

        IF v_disponivel = FALSE THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erro: este horario nao esta mais disponivel.';
        END IF;

        UPDATE tbl_agendamento
        SET id_status_agendamento = v_id_status_aceito
        WHERE id = p_id_agendamento;

        UPDATE tbl_cadastro_horario
        SET disponivel = FALSE
        WHERE id = v_id_cadastro_horario;
    ELSEIF p_id_status_agendamento = v_id_status_recusado THEN
        IF v_id_status_atual <> v_id_status_pendente THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erro: so e possivel alterar agendamentos pendentes.';
        END IF;

        UPDATE tbl_agendamento
        SET id_status_agendamento = v_id_status_recusado
        WHERE id = p_id_agendamento;
    ELSE
        IF p_id_doadora IS NULL OR p_id_doadora <> v_id_doadora_agendamento THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erro: agendamento nao encontrado.';
        END IF;

        IF v_id_status_atual = v_id_status_cancelado THEN
            DO 0; -- retry idempotente após validar a doadora
        ELSEIF v_id_status_atual NOT IN (v_id_status_pendente, v_id_status_aceito) THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erro: somente agendamentos pendentes ou aceitos podem ser cancelados.';
        ELSE

            UPDATE tbl_agendamento
            SET id_status_agendamento = v_id_status_cancelado
            WHERE id = p_id_agendamento;

            IF v_id_status_atual = v_id_status_aceito THEN
                UPDATE tbl_cadastro_horario
                SET disponivel = TRUE
                WHERE id = v_id_cadastro_horario;
            END IF;
        END IF;
    END IF;

    COMMIT;
END$$

DELIMITER ;
-- Atualiza a leitura institucional para exibir somente a execucao ainda ativa.
DROP PROCEDURE IF EXISTS procdoadorainstituicao;

DELIMITER $$

CREATE PROCEDURE procdoadorainstituicao (
    IN p_id_instituicao INT
)
BEGIN
    # Instituicao existe?
    IF NOT EXISTS (SELECT 1 FROM tbl_instituicao WHERE id = p_id_instituicao) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: instituicao nao encontrada.';
    END IF;

    SELECT
        200 AS codigo,
        'Doadoras encontradas com sucesso' AS mensagem,
        COALESCE(JSON_ARRAYAGG(
            JSON_OBJECT(
                # DADOS COMPLETOS DA DOADORA
                'id',              d.id,
                'nome',            d.nome,
                'cpf',             d.cpf,
                'foto',            d.foto,
                'data_nascimento', d.data_nascimento,
                'email',           d.email,
                'is_validado',     d.is_validado,
                'telefone',        t.numero,
                'endereco', JSON_OBJECT(
                    'logradouro',  en.logradouro,
                    'cep',         en.cep,
                    'bairro',      en.bairro,
                    'numero',      en.numero,
                    'complemento', en.complemento,
                    'latitude',    en.latitude,
                    'longitude',   en.longitude,
                    'cidade',      c.nome,
                    'estado',      es.sigla
                ),

                # JORNADA EM QUE ELA ESTA
                'jornada', JSON_OBJECT(
                    'id',        j.id,
                    'nome',      j.nome,
                    'descricao', j.descricao,

                    # NUMERO DE ETAPAS FEITAS
                    'total_etapas_feitas', (
                        SELECT COUNT(DISTINCT jd.id_etapa)
                        FROM tbl_jornada_doacao jd
                        WHERE jd.id_doadora = dj.id_doadora
                          AND jd.id_jornada = dj.id_jornada
                          AND jd.id_execucao = dj.id_execucao
                    ),

                    # NUMERO DE ETAPAS TOTAL DA JORNADA
                    'total_etapas', (
                        SELECT COUNT(*)
                        FROM tbl_etapa et
                        WHERE et.id_jornada = dj.id_jornada
                    ),

                    # ETAPAS QUE ELA JA FEZ (com documentos e agendamentos)
                    'etapas_feitas', COALESCE((
                        SELECT JSON_ARRAYAGG(
                            JSON_OBJECT(
                                'id_jornada_doacao', jd.id,
                                'id_execucao',       jd.id_execucao,
                                'id_etapa',          e.id,
                                'titulo',            e.titulo,
                                'ordem',             e.ordem,
                                'ciclo',             jd.ciclo,
                                'data_conclusao',    jd.data_conclusao,

                                'documentos', COALESCE((
                                    SELECT JSON_ARRAYAGG(
                                        JSON_OBJECT(
                                            'id',            dd.id,
                                            'documento',     dd.documento,
                                            'motivo_recusa', dd.motivo_recusa,
                                            'id_status_documento', dd.id_status_documento,
                                            'status',        status_documento.status
                                        )
                                    )
                                    FROM tbl_documento_doadora dd
                                    INNER JOIN tbl_status_documento_doadora AS status_documento
                                        ON status_documento.id = dd.id_status_documento
                                    WHERE dd.id_jornada_doacao = jd.id
                                ), JSON_ARRAY()),

                                'agendamentos', COALESCE((
                                    SELECT JSON_ARRAYAGG(
                                        JSON_OBJECT(
                                            'id',      a.id,
                                            'dia',     ch.dia,
                                            'horario', ch.horario,
                                            'status',  s.status
                                        )
                                    )
                                    FROM tbl_agendamento a
                                    JOIN tbl_cadastro_horario ch ON ch.id = a.id_cadastro_horario
                                    JOIN tbl_status_agendamento s ON s.id = a.id_status_agendamento
                                    WHERE a.id_jornada_doacao = jd.id
                                ), JSON_ARRAY())
                            )
                        )
                        FROM tbl_jornada_doacao jd
                        JOIN tbl_etapa e ON e.id = jd.id_etapa
                        WHERE jd.id_doadora = dj.id_doadora
                          AND jd.id_jornada = dj.id_jornada
                          AND jd.id_execucao = dj.id_execucao
                    ), JSON_ARRAY()),

                    # ETAPAS QUE FALTAM (da jornada, sem registro da doadora)
                    'etapas_faltantes', COALESCE((
                        SELECT JSON_ARRAYAGG(
                            JSON_OBJECT(
                                'id_etapa',       ef.id,
                                'titulo',         ef.titulo,
                                'descricao',      ef.descricao,
                                'ordem',          ef.ordem,
                                'is_obrigatorio', ef.is_obrigatorio,
                                'is_agendavel',   ef.is_agendavel
                            )
                        )
                        FROM tbl_etapa ef
                        WHERE ef.id_jornada = dj.id_jornada
                          AND NOT EXISTS (
                              SELECT 1
                              FROM tbl_jornada_doacao jx
                              WHERE jx.id_doadora = dj.id_doadora
                                AND jx.id_etapa   = ef.id
                                AND jx.id_execucao = dj.id_execucao
                          )
                    ), JSON_ARRAY())
                )
            )
        ), JSON_ARRAY()) AS doadoras

    FROM (
        SELECT DISTINCT atual.id_doadora, atual.id_jornada, atual.id_execucao
        FROM tbl_jornada_doacao AS atual
        WHERE atual.id_instituicao = p_id_instituicao
          AND atual.encerrado = FALSE
          AND atual.id_execucao = (
              SELECT MAX(mais_recente.id_execucao)
              FROM tbl_jornada_doacao AS mais_recente
              WHERE mais_recente.id_doadora = atual.id_doadora
                AND mais_recente.id_jornada = atual.id_jornada
                AND mais_recente.id_instituicao = atual.id_instituicao
          )
    ) dj
    JOIN tbl_doadora d   ON d.id  = dj.id_doadora
    JOIN tbl_jornada j   ON j.id  = dj.id_jornada
    JOIN tbl_telefone t  ON t.id  = d.id_telefone
    JOIN tbl_endereco en ON en.id = d.id_endereco
    JOIN tbl_cidade c    ON c.id  = en.id_cidade
    JOIN tbl_estado es   ON es.id = c.id_estado;
END$$

DELIMITER ;
