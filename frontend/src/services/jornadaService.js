import { requisicaoApi } from './api'
import { buscarInstituicao } from './instituicaoService'

export async function listarJornada() {
    const [resposta, instituicao] = await Promise.all([
        requisicaoApi('jornada/instituicao/me').catch(error => {
            if (error.status === 404) return null
            throw error
        }),
        buscarInstituicao()
    ])
    const jornadas = resposta?.response?.jornada ?? []
    const jornadasDaInstituicao = instituicao?.jornadas ?? []
    const jornadasLista = Array.isArray(jornadas) ? jornadas : [jornadas]

    return jornadasLista.map(jornada => ({
        ...jornada,
        ...(jornadasDaInstituicao.find(item => Number(item.id) === Number(jornada.id)) ?? {})
    }))
}

export async function cadastrarJornada(dados) {
    return requisicaoApi('jornada', {
        method: 'POST',
        body: JSON.stringify(dados)
    })
}

export async function atualizarStatusJornada(id, isAtivo) {
    return requisicaoApi(`jornada/${id}`, {
        method: 'PATCH',
        body: JSON.stringify({ is_ativo: isAtivo })
    })
}

export async function removerJornada(id) {
    return requisicaoApi(`jornada/${id}`, { method: 'DELETE' })
}
