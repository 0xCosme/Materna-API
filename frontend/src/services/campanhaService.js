import { requisicaoApi } from "./api";

export async function listarCampanha(){
    try {
        const resposta = await requisicaoApi('campanha')
        const campanhas = resposta?.response?.campanha
        if (!campanhas) return []
        return Array.isArray(campanhas) ? campanhas : [campanhas]
    } catch (error) {
        if (error.status === 404) return []
        throw error
    }
}

export async function cadastrarCampanha(dados){

    const resposta = await requisicaoApi('campanha',{
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
        },
        body: JSON.stringify(dados),
    })

    return resposta
}

export async function atualizarCampanha(id,dados) {
    const resposta = await requisicaoApi(`campanha/${id}`, {
        method: 'PUT',
        headers: {
            'Content-Type': 'application/json',
        },
        body: JSON.stringify(dados),
    })

    return resposta
}

export async function deletarCampanha(id) {
    const resposta = await requisicaoApi(`campanha/${id}`, {
        method: 'DELETE'
    })

    return resposta
}