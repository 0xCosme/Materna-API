import { requisicaoApi } from './api'

function extrairResposta(dados, chave) {
    const resultado = dados?.response?.[chave]
    return Array.isArray(resultado) ? resultado : resultado ? [resultado] : []
}

export function calcularProgressoJornada(doadora) {
    const jornada = doadora?.jornada
    if (!jornada?.total_etapas) return 0

    return Math.min(100, Math.round((jornada.total_etapas_feitas / jornada.total_etapas) * 100))
}

export async function listarDoadoras() {
    const instituicoes = extrairResposta(
        await requisicaoApi('instituicao/me'),
        'instituicao'
    )
    const instituicao = instituicoes[0]
    if (!instituicao?.id) return []

    try {
        const resposta = await requisicaoApi(`instituicao/${instituicao.id}/doadoras`)
        return extrairResposta(resposta, 'doadoras')
    } catch (error) {
        if (error.status === 404) return []
        throw error
    }
}

export async function buscarPerfilDoadora(id) {
    const doadoras = await listarDoadoras()
    return doadoras.find(doadora => Number(doadora.id) === Number(id)) ?? null
}

export async function aceitarDocumento(id) {
    return requisicaoApi(`documento/${id}/aceitar`, { method: 'PATCH' })
}

export async function recusarDocumento(id, motivo) {
    return requisicaoApi(`documento/${id}/recusar`, {
        method: 'PATCH',
        body: JSON.stringify({ motivo_recusa: motivo })
    })
}

export async function atualizarAgendamento(id, status) {
    const statusId = status === 'Aceito' ? 2 : 3
    return requisicaoApi(`agendamento/${id}`, {
        method: 'PUT',
        body: JSON.stringify({ id_status_agendamento: statusId })
    })
}

export async function definirCiclos(id, quantidade) {
    return requisicaoApi(`vinculo-etapa-doadora/${id}/ciclos`, {
        method: 'PATCH',
        body: JSON.stringify({ quantidade_ciclos: quantidade })
    })
}

export async function concluirCiclo(id) {
    return requisicaoApi(`vinculo-etapa-doadora/${id}/concluir`, { method: 'PATCH' })
}

export async function cancelarJornada(id, idDoadora) {
    return requisicaoApi(`vinculo-etapa-doadora/${id}/cancelar`, {
        method: 'PUT',
        body: JSON.stringify({ id_doadora: Number(idDoadora) })
    })
}
