import { requisicaoApi } from "./api"

export async function cadastrarInstituicao(dados){

    const resposta = await requisicaoApi('instituicao',{
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
        },
        body: JSON.stringify(dados),
    })

    return resposta
}

export async function buscarMinhaInstituicao() {
    const resposta = await requisicaoApi('instituicao/me', {}, true)

    console.log('Resposta completa da instituição:', resposta)

    if (!resposta || !resposta.status) return null

    const dados = resposta.response.instituicao

    return Array.isArray(dados) ? dados[0] : dados
}

export async function atualizarInstituicao(id, dados) {
    const resposta = await requisicaoApi(`instituicao/${id}`, {
        method: 'PUT',
        headers: {
            'Content-Type': 'application/json',
        },
        body: JSON.stringify(dados),
    }, true)

    console.log('Resposta ao atualizar instituição:', resposta)

    return resposta
}



export async function listarDoadorasInstituicao() {
    const instituicao = await buscarMinhaInstituicao()

    console.log('Instituição identificada:', instituicao)

    if (!instituicao?.id) {
        console.error('Não foi possível identificar a instituição.')
        return []
    }

    const resposta = await requisicaoApi(
        `instituicao/${instituicao.id}/doadoras`,
        {},
        true
    )

    console.log('Resposta das doadoras:', resposta)

    if (!resposta || !resposta.status) return []

    return resposta.response?.doadoras ?? []
}

