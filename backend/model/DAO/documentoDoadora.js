const knex = require("knex")
const knexDatabaseConfig = require("../database_config/knexConfig.js")

const knexConection = knex(knexDatabaseConfig.development)

const selectDocumentosByIdDoadora = async function (idDoadora) {
    try {
        const sql = `
            SELECT
                documento.id AS id_documento,
                documento.documento,
                documento.motivo_recusa,
                documento.id_status_documento,
                status.status,
                documento.id_jornada_doacao,
                documento.id_doadora
            FROM tbl_documento_doadora AS documento
            INNER JOIN tbl_status_documento_doadora AS status
                ON status.id = documento.id_status_documento
            WHERE documento.id_doadora = ?
            ORDER BY documento.id DESC
        `

        const [result] = await knexConection.raw(sql, [idDoadora])
        return result
    } catch (error) {
        console.error("Erro ao buscar documentos da doadora:", error)
        return false
    }
}

const insertDocumentoDoadora = async function (documentoDoadora) {
    try {
        return await knexConection.transaction(async trx => {
            const [vinculos] = await trx.raw(`
                SELECT
                    vinculo.id,
                    vinculo.id_doadora,
                    vinculo.data_conclusao,
                    vinculo.encerrado,
                    etapa.is_solicita_arquivo,
                    etapa.is_precisa_aprovacao
                FROM tbl_jornada_doacao AS vinculo
                INNER JOIN tbl_etapa AS etapa ON etapa.id = vinculo.id_etapa
                WHERE vinculo.id = ? AND vinculo.id_doadora = ?
                FOR UPDATE
            `, [documentoDoadora.id_jornada_doacao, documentoDoadora.id_doadora])

            if (vinculos.length === 0) return null
            const vinculo = vinculos[0]
            if (vinculo.data_conclusao !== null || Number(vinculo.encerrado) === 1) {
                return { erro: "etapa_encerrada" }
            }
            if (Number(vinculo.is_solicita_arquivo) !== 1) {
                return { erro: "etapa_nao_solicita_documento" }
            }

            // Repetir o mesmo POST após timeout não cria um segundo documento;
            // documentos diferentes só podem ser enviados após uma recusa.
            const [existentes] = await trx.raw(`
                SELECT id, id_status_documento
                FROM tbl_documento_doadora
                WHERE id_jornada_doacao = ? AND id_doadora = ?
                  AND id_status_documento IN (1, 2)
                ORDER BY id DESC
                LIMIT 1
            `, [vinculo.id, vinculo.id_doadora])
            if (existentes.length > 0) {
                const [mesmoDocumento] = await trx.raw(`
                    SELECT 1
                    FROM tbl_documento_doadora
                    WHERE id = ? AND documento = ?
                    LIMIT 1
                `, [existentes[0].id, documentoDoadora.documento])
                if (mesmoDocumento.length === 0) {
                    return { erro: "documento_ativo_existente" }
                }
                return {
                    id_documento: existentes[0].id,
                    id_status_documento: existentes[0].id_status_documento
                }
            }

            const statusInicial = Number(vinculo.is_precisa_aprovacao) === 1 ? 1 : 2
            const [result] = await trx.raw(`
                INSERT INTO tbl_documento_doadora
                    (documento, motivo_recusa, id_status_documento, id_jornada_doacao, id_doadora)
                VALUES (?, '', ?, ?, ?)
            `, [documentoDoadora.documento, statusInicial, vinculo.id, vinculo.id_doadora])

            return {
                id_documento: result.insertId,
                id_status_documento: statusInicial
            }
        })
    } catch (error) {
        console.error("Erro ao salvar documento da doadora:", error)
        return false
    }
}

const recusarDocumentoDoadora = async function (idDocumento, motivoRecusa) {
    try {
        return await knexConection.transaction(async trx => {
            const [documentos] = await trx.raw(`
                SELECT id_status_documento, motivo_recusa
                FROM tbl_documento_doadora
                WHERE id = ?
                FOR UPDATE
            `, [idDocumento])

            if (documentos.length === 0) return null
            if (
                Number(documentos[0].id_status_documento) === 3 &&
                documentos[0].motivo_recusa === motivoRecusa
            ) return true
            if (Number(documentos[0].id_status_documento) !== 1) {
                return { status: "ja_finalizado" }
            }

            await trx.raw(`
                UPDATE tbl_documento_doadora
                SET id_status_documento = 3,
                    motivo_recusa = ?
                WHERE id = ? AND id_status_documento = 1
            `, [motivoRecusa, idDocumento])

            return true
        })
    } catch (error) {
        console.error("Erro ao recusar documento da doadora:", error)
        return false
    }
}

const aceitarDocumentoDoadora = async function (idDocumento) {
    try {
        return await knexConection.transaction(async trx => {
            const [documentos] = await trx.raw(`
                SELECT id_status_documento
                FROM tbl_documento_doadora
                WHERE id = ?
                FOR UPDATE
            `, [idDocumento])

            if (documentos.length === 0) return null
            if (Number(documentos[0].id_status_documento) === 2) return true
            if (Number(documentos[0].id_status_documento) !== 1) {
                return { status: "ja_finalizado" }
            }

            await trx.raw(`
                UPDATE tbl_documento_doadora
                SET id_status_documento = 2,
                    motivo_recusa = ''
                WHERE id = ? AND id_status_documento = 1
            `, [idDocumento])

            return true
        })
    } catch (error) {
        console.error("Erro ao aceitar documento da doadora:", error)
        return false
    }
}

module.exports = {
    selectDocumentosByIdDoadora,
    insertDocumentoDoadora,
    recusarDocumentoDoadora,
    aceitarDocumentoDoadora
}
