import { requisicaoApi } from './api'

function interpretarJornadas(valor) {
    if (typeof valor !== 'string') return Array.isArray(valor) ? valor : []
    try {
        const jornadas = JSON.parse(valor)
        return Array.isArray(jornadas) ? jornadas : []
    } catch (error) {
        throw new Error('A API retornou uma lista de jornadas inválida.', { cause: error })
    }
}

export async function cadastrarInstituicao(dados) {
    return requisicaoApi('instituicao', {
        method: 'POST',
        body: JSON.stringify(dados)
    })
}

export async function buscarInstituicao() {
    const resposta = await requisicaoApi('instituicao/me')
    const instituicoes = resposta?.response?.instituicao
    const instituicao = Array.isArray(instituicoes) ? instituicoes[0] ?? null : instituicoes ?? null
    if (instituicao) instituicao.jornadas = interpretarJornadas(instituicao.jornadas)
    return instituicao
}

export async function atualizarInstituicao(id, dados) {
    return requisicaoApi(`instituicao/${id}`, {
        method: 'PUT',
        body: JSON.stringify(dados)
    })
}

export async function listarFuncionarios() {
    try {
        const resposta = await requisicaoApi('funcionario/instituicao/me')
        const funcionarios = resposta?.response?.funcionario
        if (!funcionarios) return []
        return Array.isArray(funcionarios) ? funcionarios : [funcionarios]
    } catch (error) {
        if (error.status === 404) return []
        throw error
    }
}

export async function cadastrarFuncionario(dados) {
    return requisicaoApi('funcionario', {
        method: 'POST',
        body: JSON.stringify(dados)
    })
}

export async function atualizarFuncionario(id, dados) {
    return requisicaoApi(`funcionario/${id}`, {
        method: 'PUT',
        body: JSON.stringify(dados)
    })
}

export async function removerFuncionario(id) {
    return requisicaoApi(`funcionario/${id}`, { method: 'DELETE' })
}
