import { requisicaoApi } from './api'
import { buscarInstituicao } from './instituicaoService'

async function listar(endPoint, chave) {
    try {
        const resposta = await requisicaoApi(endPoint)
        const dados = resposta?.response?.[chave]
        if (!dados) return []
        return Array.isArray(dados) ? dados : [dados]
    } catch (error) {
        if (error.status === 404) return []
        throw error
    }
}

export function listarHorariosAgenda() {
    return listar('horario/agenda', 'horario')
}

export function listarAgendamentosInstituicao() {
    return listar('agendamento/instituicao/me', 'agendamento')
}

export async function listarEtapasDisponiveis() {
    const instituicao = await buscarInstituicao()
    return (instituicao?.jornadas ?? []).flatMap(jornada =>
        (jornada.etapas ?? []).map(etapa => ({
            id: etapa.id,
            titulo: etapa.titulo,
            jornada: jornada.nome
        }))
    )
}

export function cadastrarHorario(dados) {
    return requisicaoApi('horario', {
        method: 'POST',
        body: JSON.stringify(dados)
    })
}

export function atualizarStatusAgendamento(id, status) {
    return requisicaoApi(`agendamento/${id}`, {
        method: 'PUT',
        body: JSON.stringify({ id_status_agendamento: status === 'Confirmado' ? 2 : 3 })
    })
}
