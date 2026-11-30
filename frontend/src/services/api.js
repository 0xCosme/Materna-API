const Api_Url = import.meta.env.VITE_API_URL

export async function requisicaoApi(endPoint, options = {}) {
    try {
        const token = localStorage.getItem('token')

        const resposta = await fetch(`${Api_Url}/${endPoint}`, {
            ...options,
            headers: {
                'Content-Type': 'application/json',
                ...(token ? { Authorization: `Bearer ${token}` } : {}),
                ...options.headers
            }
        })

        const dados = await resposta.text()

        if (!resposta.ok) {
            console.error('Status:', resposta.status)
            console.error('Resposta do backend:', dados)

            let corpo = null
            try {
                corpo = dados ? JSON.parse(dados) : null
            } catch {
                corpo = null
            }

            const erro = new Error(`Erro na requisição: ${resposta.status}`)
            erro.status = resposta.status
            erro.corpo = corpo
            throw erro
        }

        if (resposta.status === 204 || !dados) {
            return null
        }

        return JSON.parse(dados)

    } catch (error) {
        console.error('Erro na requisição da API:', error)
        throw error
    }
}