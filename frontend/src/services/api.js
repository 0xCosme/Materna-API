function obterBaseApi() {
    const baseConfigurada = import.meta.env.VITE_API_URL
    if (baseConfigurada) return baseConfigurada.replace(/\/+$/, '')

    return `${window.location.protocol}//${window.location.hostname}:9090/v1/materna`
}

export async function requisicaoApi(endPoint, options = {}) {
    const token = localStorage.getItem('token')
    const headers = new Headers(options.headers)

    if (token) headers.set('Authorization', `Bearer ${token}`)

    if (options.body && !(options.body instanceof FormData) && !headers.has('Content-Type')) {
        headers.set('Content-Type', 'application/json')
    }

    let resposta
    try {
        resposta = await fetch(`${obterBaseApi()}/${endPoint.replace(/^\/+/, '')}`, {
            ...options,
            headers
        })
    } catch (error) {
        const erro = new Error('Não foi possível conectar à API. Verifique sua conexão e tente novamente.')
        erro.cause = error
        throw erro
    }

    const texto = await resposta.text()
    let dados = null

    if (texto) {
        try {
            dados = JSON.parse(texto)
        } catch {
            dados = texto
        }
    }

    if (!resposta.ok) {
        const mensagem = typeof dados === 'object' && dados
            ? dados.field || dados.message
            : dados
        const erro = new Error(mensagem || `Erro na requisição: ${resposta.status}`)
        erro.status = resposta.status
        erro.corpo = dados
        if (resposta.status === 401 && token) {
            localStorage.removeItem('token')
            window.dispatchEvent(new Event('materna:unauthorized'))
        }
        throw erro
    }

    return dados
}
