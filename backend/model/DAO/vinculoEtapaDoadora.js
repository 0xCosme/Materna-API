// ajuste o require do knex igual ao que você já usa nos outros DAOs


const knex = require("knex");

// Import do arquivo de configuração para acesso ao banco de dados
const knexDatabaseConfig = require("../database_config/knexConfig.js");

// Criar a conexão com o BD MySQL conforme o arquivo de configuração
const knexConection = knex(knexDatabaseConfig.development);

const insertVinculoEtapaDoadora = async function (vinculo) {
    try {
        return await knexConection.transaction(async trx => {
            await trx.raw(
                "CALL procvincularetapadoadora(?, ?, ?, ?, @id)",
                [
                    vinculo.id_doadora,
                    vinculo.id_etapa,
                    vinculo.id_instituicao,
                    vinculo.id_jornada
                ]
            )

            const [rows] = await trx.raw(
                "SELECT @id AS id_jornada_doacao"
            )

            return {
                id_jornada_doacao: rows[0].id_jornada_doacao
            }
        })

    } catch (error) {

        if (error.sqlState == "45000") {
            return { mensagem: error.sqlMessage }
        }

        console.log(error)
        return false
    }
}

const updateDataConclusaoJornadaDoacao = async function (id, dataConclusao) {
    try {
        return await knexConection.transaction(async trx => {
            const [vinculos] = await trx.raw(`
                SELECT
                    jd.id,
                    jd.id_doadora,
                    jd.id_jornada,
                    jd.id_instituicao,
                    jd.id_etapa,
                    jd.id_execucao,
                    jd.data_conclusao,
                    jd.encerrado,
                    etapa.ordem,
                    etapa.is_repetivel,
                    etapa.is_agendavel,
                    etapa.is_solicita_arquivo
                FROM tbl_jornada_doacao AS jd
                INNER JOIN tbl_etapa AS etapa ON etapa.id = jd.id_etapa
                WHERE jd.id = ?
                FOR UPDATE
            `, [id])

            if (vinculos.length === 0) {
                return { status: "nao_encontrado" }
            }

            const vinculo = vinculos[0]
            if (Number(vinculo.is_repetivel) === 1) {
                return { status: "etapa_repetivel" }
            }
            if (Number(vinculo.encerrado) === 1) {
                return { status: "etapa_encerrada" }
            }
            if (dataConclusao === null) {
                await trx.raw(
                    "UPDATE tbl_jornada_doacao SET data_conclusao = NULL WHERE id = ?",
                    [id]
                )
                return { status: "sucesso" }
            }
            if (vinculo.data_conclusao !== null) {
                return { status: "sucesso" }
            }

            const [etapasAnteriores] = await trx.raw(`
                SELECT COUNT(*) AS pendentes
                FROM tbl_etapa AS anterior
                WHERE anterior.id_jornada = ?
                  AND (
                    anterior.ordem < ?
                    OR (anterior.ordem = ? AND anterior.id < ?)
                  )
                  AND NOT EXISTS (
                    SELECT 1
                    FROM tbl_jornada_doacao AS vinculo_anterior
                    WHERE vinculo_anterior.id_doadora = ?
                      AND vinculo_anterior.id_jornada = ?
                      AND vinculo_anterior.id_instituicao = ?
                      AND vinculo_anterior.id_execucao = ?
                      AND vinculo_anterior.id_etapa = anterior.id
                      AND (
                        (anterior.is_repetivel = TRUE AND vinculo_anterior.encerrado = TRUE)
                        OR (
                            anterior.is_repetivel = FALSE
                            AND vinculo_anterior.data_conclusao IS NOT NULL
                            AND vinculo_anterior.encerrado = FALSE
                        )
                      )
                  )
            `, [
                vinculo.id_jornada,
                vinculo.ordem,
                vinculo.ordem,
                vinculo.id_etapa,
                vinculo.id_doadora,
                vinculo.id_jornada,
                vinculo.id_instituicao,
                vinculo.id_execucao
            ])

            if (Number(etapasAnteriores[0].pendentes) > 0) {
                return { status: "etapa_anterior_pendente" }
            }

            if (Number(vinculo.is_solicita_arquivo) === 1) {
                const [documentos] = await trx.raw(`
                    SELECT 1
                    FROM tbl_documento_doadora
                    WHERE id_jornada_doacao = ?
                      AND id_doadora = ?
                      AND id_status_documento = 2
                    LIMIT 1
                `, [id, vinculo.id_doadora])

                if (documentos.length === 0) {
                    return { status: "documento_nao_aceito" }
                }
            }

            if (Number(vinculo.is_agendavel) === 1) {
                const [agendamentos] = await trx.raw(`
                    SELECT 1
                    FROM tbl_agendamento AS agendamento
                    INNER JOIN tbl_status_agendamento AS status
                        ON status.id = agendamento.id_status_agendamento
                    WHERE agendamento.id_jornada_doacao = ?
                      AND LOWER(status.status) = 'aceito'
                    LIMIT 1
                `, [id])

                if (agendamentos.length === 0) {
                    return { status: "agendamento_nao_aceito" }
                }
            }

            await trx.raw(`
                UPDATE tbl_jornada_doacao
                SET data_conclusao = ?
                WHERE id = ? AND data_conclusao IS NULL AND encerrado = FALSE
            `, [dataConclusao, id])

            return { status: "sucesso" }
        })
    } catch (error) {
        console.error('Erro ao atualizar data de conclusão da jornada de doação:', error)
        return false
    }
}

const definirQuantidadeCiclosJornadaDoacao = async function (id, quantidadeCiclos) {
    try {
        return await knexConection.transaction(async trx => {
            const [vinculos] = await trx.raw(`
                SELECT jd.data_conclusao, jd.encerrado, etapa.is_repetivel
                FROM tbl_jornada_doacao AS jd
                INNER JOIN tbl_etapa AS etapa ON etapa.id = jd.id_etapa
                WHERE jd.id = ?
                FOR UPDATE
            `, [id])

            if (vinculos.length === 0) {
                return { status: "nao_encontrado" }
            }
            if (Number(vinculos[0].is_repetivel) !== 1) {
                return { status: "etapa_nao_repetivel" }
            }
            if (vinculos[0].data_conclusao !== null || vinculos[0].encerrado) {
                return { status: "ja_iniciado" }
            }

            await trx.raw(`
                UPDATE tbl_jornada_doacao
                SET ciclo = ?
                WHERE id = ?
            `, [quantidadeCiclos, id])

            return { status: "sucesso", ciclo: quantidadeCiclos }
        })
    } catch (error) {
        console.error('Erro ao definir a quantidade de ciclos da jornada de doação:', error)
        return false
    }
}

const concluirCicloJornadaDoacao = async function (id, cicloEsperado) {
    try {
        return await knexConection.transaction(async trx => {
            const [vinculos] = await trx.raw(`
                SELECT
                    jd.ciclo,
                    jd.encerrado,
                    jd.id_doadora,
                    jd.id_jornada,
                    jd.id_instituicao,
                    jd.id_etapa,
                    jd.id_execucao,
                    etapa.ordem,
                    etapa.is_repetivel
                FROM tbl_jornada_doacao AS jd
                INNER JOIN tbl_etapa AS etapa ON etapa.id = jd.id_etapa
                WHERE jd.id = ?
                FOR UPDATE
            `, [id])

            if (vinculos.length === 0) return { status: "nao_encontrado" }
            if (Number(vinculos[0].is_repetivel) !== 1) return { status: "etapa_nao_repetivel" }
            if (Number(vinculos[0].encerrado) === 1 || Number(vinculos[0].ciclo) < 1) {
                return { status: "sem_ciclos" }
            }
            if (Number(vinculos[0].ciclo) !== cicloEsperado) {
                return {
                    status: "ciclo_alterado",
                    ciclo: Number(vinculos[0].ciclo)
                }
            }

            const vinculo = vinculos[0]
            const [etapasAnteriores] = await trx.raw(`
                SELECT COUNT(*) AS pendentes
                FROM tbl_etapa AS anterior
                WHERE anterior.id_jornada = ?
                  AND (
                    anterior.ordem < ?
                    OR (anterior.ordem = ? AND anterior.id < ?)
                  )
                  AND NOT EXISTS (
                    SELECT 1
                    FROM tbl_jornada_doacao AS vinculo_anterior
                    WHERE vinculo_anterior.id_doadora = ?
                      AND vinculo_anterior.id_jornada = ?
                      AND vinculo_anterior.id_instituicao = ?
                      AND vinculo_anterior.id_execucao = ?
                      AND vinculo_anterior.id_etapa = anterior.id
                      AND (
                        (anterior.is_repetivel = TRUE AND vinculo_anterior.encerrado = TRUE)
                        OR (
                            anterior.is_repetivel = FALSE
                            AND vinculo_anterior.data_conclusao IS NOT NULL
                            AND vinculo_anterior.encerrado = FALSE
                        )
                      )
                  )
            `, [
                vinculo.id_jornada,
                vinculo.ordem,
                vinculo.ordem,
                vinculo.id_etapa,
                vinculo.id_doadora,
                vinculo.id_jornada,
                vinculo.id_instituicao,
                vinculo.id_execucao
            ])

            if (Number(etapasAnteriores[0].pendentes) > 0) {
                return { status: "etapa_anterior_pendente" }
            }

            const [atualizacao] = await trx.raw(`
                UPDATE tbl_jornada_doacao
                SET data_conclusao = IF(? = 1, CURRENT_DATE, NULL),
                    encerrado = (? = 1),
                    ciclo = ciclo - 1
                WHERE id = ? AND ciclo = ? AND ciclo > 0 AND encerrado = FALSE
            `, [cicloEsperado, cicloEsperado, id, cicloEsperado])

            if (atualizacao.affectedRows === 0) return { status: "sem_ciclos" }

            return {
                status: "sucesso",
                id_jornada_doacao: id,
                ciclo: Number(vinculos[0].ciclo) - 1,
                encerrado: Number(vinculos[0].ciclo) === 1
            }
        })
    } catch (error) {
        console.error("Erro ao concluir ciclo da jornada de doação:", error)
        return false
    }
}

const selectJornadasAtivasPorDoadora = async function (idDoadora) {
    try {
        const sql = `
            SELECT
                doad.id AS id_doadora,
                doad.nome AS nome_doadora,
                COALESCE((
                    SELECT JSON_ARRAYAGG(
                        JSON_OBJECT(
                            'id', jornada.id,
                            'nome', jornada.nome,
                            'descricao', jornada.descricao,
                            'is_ativo', jornada.is_ativo,
                            'instituicao', JSON_OBJECT(
                                'id', instituicao.id,
                                'nome', instituicao.nome
                            ),
                            'etapas_iniciadas', (
                                SELECT COUNT(DISTINCT vinculo.id_etapa)
                                FROM tbl_jornada_doacao AS vinculo
                                WHERE vinculo.id_doadora = doad.id
                                  AND vinculo.id_jornada = jornada.id
                                  AND vinculo.id_instituicao = instituicao.id
                                  AND vinculo.id_execucao = (
                                      SELECT MAX(execucao.id_execucao)
                                      FROM tbl_jornada_doacao AS execucao
                                      WHERE execucao.id_doadora = doad.id
                                        AND execucao.id_jornada = jornada.id
                                        AND execucao.id_instituicao = instituicao.id
                                  )
                            ),
                            'total_etapas', (
                                SELECT COUNT(*)
                                FROM tbl_etapa AS total_etapa
                                WHERE total_etapa.id_jornada = jornada.id
                            ),
                            'etapas', COALESCE((
                                SELECT JSON_ARRAYAGG(
                                    JSON_OBJECT(
                                        'id', etapa.id,
                                        'titulo', etapa.titulo,
                                        'descricao', etapa.descricao,
                                        'ordem', etapa.ordem,
                                        'documento', etapa.documento,
                                        'is_repetivel', etapa.is_repetivel,
                                        'is_agendavel', etapa.is_agendavel,
                                        'is_obrigatorio', etapa.is_obrigatorio,
                                        'is_solicita_arquivo', etapa.is_solicita_arquivo,
                                        'is_precisa_aprovacao', etapa.is_precisa_aprovacao,
                                        'vinculos', COALESCE((
                                            SELECT JSON_ARRAYAGG(
                                                JSON_OBJECT(
                                                    'id', vinculo.id,
                                                    'id_execucao', vinculo.id_execucao,
                                                    'ciclo', vinculo.ciclo,
                                                    'data_conclusao', vinculo.data_conclusao,
                                                    'encerrado', vinculo.encerrado,
                                                    'documentos', COALESCE((
                                                        SELECT JSON_ARRAYAGG(
                                                            JSON_OBJECT(
                                                                'id', documento.id,
                                                                'documento', documento.documento,
                                                                'motivo_recusa', documento.motivo_recusa,
                                                                'id_status_documento', documento.id_status_documento,
                                                                'status', status_documento.status
                                                            )
                                                        )
                                                        FROM tbl_documento_doadora AS documento
                                                        INNER JOIN tbl_status_documento_doadora AS status_documento
                                                            ON status_documento.id = documento.id_status_documento
                                                        WHERE documento.id_jornada_doacao = vinculo.id
                                                    ), JSON_ARRAY()),
                                                    'status', IF(
                                                        etapa.is_repetivel,
                                                        IF(vinculo.encerrado, 'concluida', 'em_andamento'),
                                                        IF(vinculo.data_conclusao IS NULL, 'em_andamento', 'concluida')
                                                    )
                                                )
                                            )
                                            FROM tbl_jornada_doacao AS vinculo
                                            WHERE vinculo.id_doadora = doad.id
                                              AND vinculo.id_jornada = jornada.id
                                              AND vinculo.id_etapa = etapa.id
                                              AND vinculo.id_instituicao = instituicao.id
                                              AND vinculo.id_execucao = (
                                                  SELECT MAX(execucao.id_execucao)
                                                  FROM tbl_jornada_doacao AS execucao
                                                  WHERE execucao.id_doadora = doad.id
                                                    AND execucao.id_jornada = jornada.id
                                                    AND execucao.id_instituicao = instituicao.id
                                              )
                                        ), JSON_ARRAY())
                                    )
                                )
                                FROM tbl_etapa AS etapa
                                WHERE etapa.id_jornada = jornada.id
                            ), JSON_ARRAY())
                        )
                    )
                    FROM tbl_jornada AS jornada
                    INNER JOIN tbl_instituicao AS instituicao
                        ON instituicao.id = jornada.id_instituicao
                    WHERE EXISTS (
                        SELECT 1
                        FROM tbl_jornada_doacao AS jornada_ativa
                        WHERE jornada_ativa.id_doadora = doad.id
                          AND jornada_ativa.id_jornada = jornada.id
                          AND jornada_ativa.id_instituicao = instituicao.id
                          AND jornada_ativa.encerrado = FALSE
                          AND jornada_ativa.id_execucao = (
                              SELECT MAX(execucao.id_execucao)
                              FROM tbl_jornada_doacao AS execucao
                              WHERE execucao.id_doadora = doad.id
                                AND execucao.id_jornada = jornada.id
                                AND execucao.id_instituicao = instituicao.id
                          )
                    )
                ), JSON_ARRAY()) AS jornadas
            FROM tbl_doadora AS doad
            WHERE doad.id = ?
        `

        const [rows] = await knexConection.raw(sql, [idDoadora])
        if (rows.length === 0) {
            return []
        }

        const result = {
            id_doadora: rows[0].id_doadora,
            nome_doadora: rows[0].nome_doadora,
            jornadas: rows[0].jornadas
        }

        if (typeof result.jornadas === "string") {
            result.jornadas = JSON.parse(result.jornadas)
        }

        return result
    } catch (error) {
        console.error("Erro ao buscar jornadas ativas da doadora:", error)
        return false
    }
}

const cancelarJornadaDoacao = async function (idJornadaDoacao, idDoadora) {
    try {
        const resultado = await knexConection.transaction(async (trx) => {
            const [referencias] = await trx.raw(`
                SELECT id_jornada, id_instituicao, id_execucao
                FROM tbl_jornada_doacao
                WHERE id = ? AND id_doadora = ?
                FOR UPDATE
            `, [idJornadaDoacao, idDoadora]);

            if (referencias.length === 0) {
                return { status: "nao_encontrado" };
            }

            const referencia = referencias[0];

            await trx.raw(`
                UPDATE tbl_cadastro_horario AS ch
                INNER JOIN tbl_agendamento AS a
                    ON a.id_cadastro_horario = ch.id
                INNER JOIN tbl_jornada_doacao AS jd
                    ON a.id_jornada_doacao = jd.id
                SET ch.disponivel = true
                WHERE jd.id_doadora = ?
                  AND jd.id_jornada = ?
                  AND jd.id_instituicao = ?
                  AND jd.id_execucao = ?
                  AND jd.encerrado = false
            `, [idDoadora, referencia.id_jornada, referencia.id_instituicao, referencia.id_execucao]);

            const [atualizacao] = await trx.raw(`
                UPDATE tbl_jornada_doacao
                SET encerrado = true
                WHERE id_doadora = ?
                  AND id_jornada = ?
                  AND id_instituicao = ?
                  AND id_execucao = ?
                  AND encerrado = false
            `, [idDoadora, referencia.id_jornada, referencia.id_instituicao, referencia.id_execucao]);

            return {
                status: "sucesso",
                registros_encerrados: atualizacao.affectedRows,
                id_jornada: referencia.id_jornada
            };
        });

        if (resultado.status !== "sucesso" || resultado.registros_encerrados === 0) {
            return false;
        }

        return {
            id_doadora: idDoadora,
            id_jornada: resultado.id_jornada,
            registros_encerrados: resultado.registros_encerrados
        };

    } catch (error) {
        console.error('Erro ao cancelar jornada:', error);
        throw error;
    }
};

const finalizarExecucaoJornada = async function (idDoadora, idJornada, idInstituicao) {
    try {
        return await knexConection.transaction(async trx => {
            const [doadoras] = await trx.raw(
                "SELECT id FROM tbl_doadora WHERE id = ? FOR UPDATE",
                [idDoadora]
            )
            if (doadoras.length === 0) return { status: "doadora_nao_encontrada" }

            const [jornadas] = await trx.raw(
                "SELECT id FROM tbl_jornada WHERE id = ? AND id_instituicao = ?",
                [idJornada, idInstituicao]
            )
            if (jornadas.length === 0) return { status: "jornada_nao_encontrada" }

            const [execucoes] = await trx.raw(`
                SELECT id_execucao
                FROM tbl_jornada_doacao
                WHERE id_doadora = ? AND id_jornada = ? AND id_instituicao = ?
                ORDER BY id_execucao DESC
                LIMIT 1
                FOR UPDATE
            `, [idDoadora, idJornada, idInstituicao])
            if (execucoes.length === 0) return { status: "execucao_nao_encontrada" }

            const idExecucao = Number(execucoes[0].id_execucao)
            const [pendencias] = await trx.raw(`
                SELECT COUNT(*) AS quantidade
                FROM tbl_etapa AS etapa
                WHERE etapa.id_jornada = ?
                  AND (
                    (etapa.is_obrigatorio = TRUE AND NOT EXISTS (
                        SELECT 1
                        FROM tbl_jornada_doacao AS vinculo
                        WHERE vinculo.id_doadora = ?
                          AND vinculo.id_jornada = ?
                          AND vinculo.id_instituicao = ?
                          AND vinculo.id_execucao = ?
                          AND vinculo.id_etapa = etapa.id
                          AND (
                            (etapa.is_repetivel = TRUE AND vinculo.encerrado = TRUE AND vinculo.ciclo = 0)
                            OR (etapa.is_repetivel = FALSE AND vinculo.data_conclusao IS NOT NULL)
                          )
                    ))
                    OR EXISTS (
                        SELECT 1
                        FROM tbl_jornada_doacao AS vinculo
                        WHERE vinculo.id_doadora = ?
                          AND vinculo.id_jornada = ?
                          AND vinculo.id_instituicao = ?
                          AND vinculo.id_execucao = ?
                          AND vinculo.id_etapa = etapa.id
                          AND NOT (
                            (etapa.is_repetivel = TRUE AND vinculo.encerrado = TRUE AND vinculo.ciclo = 0)
                            OR (etapa.is_repetivel = FALSE AND vinculo.data_conclusao IS NOT NULL)
                          )
                    )
                  )
            `, [
                idJornada,
                idDoadora, idJornada, idInstituicao, idExecucao,
                idDoadora, idJornada, idInstituicao, idExecucao
            ])

            if (Number(pendencias[0].quantidade) > 0) {
                return { status: "etapas_pendentes", quantidade: Number(pendencias[0].quantidade) }
            }

            const [atualizacao] = await trx.raw(`
                UPDATE tbl_jornada_doacao
                SET encerrado = TRUE
                WHERE id_doadora = ?
                  AND id_jornada = ?
                  AND id_instituicao = ?
                  AND id_execucao = ?
                  AND encerrado = FALSE
            `, [idDoadora, idJornada, idInstituicao, idExecucao])

            return {
                status: "sucesso",
                id_doadora: idDoadora,
                id_jornada: idJornada,
                id_instituicao: idInstituicao,
                id_execucao: idExecucao,
                registros_encerrados: atualizacao.affectedRows
            }
        })
    } catch (error) {
        console.error("Erro ao finalizar execução da jornada:", error)
        return false
    }
}

module.exports = {
    insertVinculoEtapaDoadora,
    updateDataConclusaoJornadaDoacao,
    definirQuantidadeCiclosJornadaDoacao,
    concluirCicloJornadaDoacao,
    selectJornadasAtivasPorDoadora,
    cancelarJornadaDoacao,
    finalizarExecucaoJornada
}
