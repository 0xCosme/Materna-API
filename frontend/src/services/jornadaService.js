import { requisicaoApi } from "./api";

export async function listarJornada() {
    const resposta = await requisicaoApi('instituicao/me', {}, true)

    if (!resposta || !resposta.status) {
        return []
    }

    const instituicao = resposta.response?.instituicao
    const instituicoes = Array.isArray(instituicao)
        ? instituicao
        : instituicao
            ? [instituicao]
            : []

    return instituicoes.flatMap(item =>
        Array.isArray(item.jornadas) ? item.jornadas : []
    )
}

export async function cadastrarJornada(dados) {
    return await requisicaoApi('jornada', {
        method: 'POST',
        body: JSON.stringify(dados)
    }, true)
}

export async function atualizarStatusJornada(id, isAtivo) {
    return await requisicaoApi(`jornada/${id}`, {
        method: 'PATCH',
        body: JSON.stringify({
            is_ativo: isAtivo
        })
    }, true)
}
