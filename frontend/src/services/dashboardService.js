import { requisicaoApi } from './api'

const STATUS_AGENDAMENTO = {
    Aceito: 'Confirmado',
    Pendente: 'Pendente',
    Recusado: 'Recusado',
    Cancelado: 'Cancelado'
}

const DIAS_SEMANA = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb']

function normalizarData(valor) {
    if (!valor) return ''

    if (typeof valor === 'string') {
        return valor.slice(0, 10)
    }

    const ano = valor.getFullYear()
    const mes = String(valor.getMonth() + 1).padStart(2, '0')
    const dia = String(valor.getDate()).padStart(2, '0')

    return `${ano}-${mes}-${dia}`
}

function normalizarHora(valor) {
    if (!valor) return ''

    if (typeof valor === 'string') {
        const hora = valor.includes('T') ? valor.split('T')[1] : valor
        return hora.slice(0, 5)
    }

    const hora = String(valor.getHours()).padStart(2, '0')
    const minuto = String(valor.getMinutes()).padStart(2, '0')

    return `${hora}:${minuto}`
}

function dataLocalISO(data = new Date()) {
    const ano = data.getFullYear()
    const mes = String(data.getMonth() + 1).padStart(2, '0')
    const dia = String(data.getDate()).padStart(2, '0')

    return `${ano}-${mes}-${dia}`
}

function inicioDaSemana(data) {
    const inicio = new Date(data.getFullYear(), data.getMonth(), data.getDate())
    const diaSemana = inicio.getDay()
    const deslocamento = diaSemana === 0 ? -6 : 1 - diaSemana

    inicio.setDate(inicio.getDate() + deslocamento)

    return inicio
}

function somarDias(data, quantidade) {
    const novaData = new Date(data)
    novaData.setDate(novaData.getDate() + quantidade)

    return novaData
}

async function buscarAgenda() {
    try {
        const resposta = await requisicaoApi('horario/agenda', {}, true)
        if (!resposta?.status) throw new Error(resposta?.message || 'Não foi possível carregar a agenda.')
        const horarios = resposta?.response?.horario

        return Array.isArray(horarios) ? horarios : []
    } catch (erro) {
        throw erro
    }
}

async function buscarInstituicao() {
    try {
        const resposta = await requisicaoApi('instituicao/me', {}, true)
        if (!resposta?.status) throw new Error(resposta?.message || 'Não foi possível carregar os dados da instituição.')
        const instituicao = resposta?.response?.instituicao

        return Array.isArray(instituicao) ? instituicao[0] : instituicao
    } catch (erro) {
        throw erro
    }
}

async function buscarDoadoras(instituicao) {
    if (!instituicao?.id) throw new Error('A instituição vinculada à sessão não foi encontrada.')

    try {
        const resposta = await requisicaoApi(`instituicao/${instituicao.id}/doadoras`, {}, true)
        if (!resposta?.status) throw new Error(resposta?.message || 'Não foi possível carregar as doadoras.')
        return resposta.response?.doadoras ?? []
    } catch (erro) {
        throw erro
    }
}

function obterEtapasUnicas(etapas = []) {
    const unicas = new Map()

    for (const etapa of etapas) {
        const identificador = etapa?.id_etapa
            ? `id-${etapa.id_etapa}`
            : `${String(etapa?.titulo ?? '').toLowerCase()}-${etapa?.ordem ?? ''}`

        if (!unicas.has(identificador)) {
            unicas.set(identificador, etapa)
        }
    }

    return [...unicas.values()]
}

function montarAgendamentos(agenda) {
    if (!Array.isArray(agenda)) return []

    return agenda
        .filter(item => Number(item.id_agendamento) > 0)
        .map(item => ({
            id: item.id_agendamento,
            data: normalizarData(item.data),
            horario: normalizarHora(item.hora),
            nome: item.doadora_nome ?? 'Doadora',
            tipo: item.etapa ?? 'Atendimento',
            status: STATUS_AGENDAMENTO[item.status] ?? item.status ?? 'Pendente'
        }))
}

function montarCards(agendamentos, referencia) {
    const hoje = dataLocalISO(referencia)
    const agendamentosHoje = agendamentos.filter(item => item.data === hoje)

    return {
        agendamentosHoje: agendamentosHoje.length,
        confirmados: agendamentosHoje.filter(item => item.status === 'Confirmado').length,
        pendentes: agendamentosHoje.filter(item => item.status === 'Pendente').length,
        cancelados: agendamentosHoje.filter(item => item.status === 'Cancelado').length
    }
}

function montarSemana(agendamentos, referencia) {
    const inicioAtual = inicioDaSemana(referencia)
    const inicioAnterior = somarDias(inicioAtual, -7)
    const contagemPorData = new Map()

    for (const item of agendamentos) {
        contagemPorData.set(item.data, (contagemPorData.get(item.data) ?? 0) + 1)
    }

    const semana = DIAS_SEMANA.map((dia, indice) => {
        const data = dataLocalISO(somarDias(inicioAtual, indice))

        return {
            dia,
            quantidade: contagemPorData.get(data) ?? 0
        }
    })

    const totalSemanaAtual = semana.reduce((total, item) => total + item.quantidade, 0)
    const totalSemanaAnterior = DIAS_SEMANA.reduce((total, _, indice) => {
        const data = dataLocalISO(somarDias(inicioAnterior, indice))

        return total + (contagemPorData.get(data) ?? 0)
    }, 0)

    return { semana, totalSemanaAtual, totalSemanaAnterior }
}

function montarDoadoras(doadoras) {
    if (!Array.isArray(doadoras)) return []

    const resultado = new Map()

    for (const doadora of doadoras) {
        const jornada = doadora?.jornada

        if (!doadora?.id || !jornada) continue

        const feitas = Array.isArray(jornada.etapas_feitas)
            ? jornada.etapas_feitas
            : []
        const faltantes = Array.isArray(jornada.etapas_faltantes)
            ? jornada.etapas_faltantes
            : []

        const etapasFeitasUnicas = obterEtapasUnicas(feitas)
        const todasEtapas = obterEtapasUnicas([
            ...feitas,
            ...faltantes
        ])

        const totalInformado = Number(jornada.total_etapas) || 0
        const totalEtapas = Math.max(totalInformado, todasEtapas.length)

        if (totalEtapas <= 0) continue

        const concluidas = etapasFeitasUnicas.filter(etapa => etapa?.data_conclusao)
        const faltantesSemConclusao = faltantes.length > 0

        // Não manter doadoras com jornada encerrada/finalizada no acompanhamento ativo.
        if (!faltantesSemConclusao && concluidas.length >= totalEtapas) continue

        const progresso = Math.min(
            100,
            Math.max(
                0,
                Math.round((etapasFeitasUnicas.length / totalEtapas) * 100)
            )
        )

        resultado.set(doadora.id, {
            id: doadora.id,
            nome: doadora.nome ?? 'Doadora',
            progresso
        })
    }

    return [...resultado.values()].sort((a, b) =>
        a.nome.localeCompare(b.nome, 'pt-BR')
    )
}

export async function carregarDashboard(referencia = new Date()) {
    const [agendaResultado, instituicaoResultado] = await Promise.allSettled([
        buscarAgenda(), buscarInstituicao()
    ])
    const doadorasResultado = instituicaoResultado.status === 'fulfilled'
        ? await Promise.allSettled([buscarDoadoras(instituicaoResultado.value)]).then(([resultado]) => resultado)
        : { status: 'rejected', reason: instituicaoResultado.reason }

    const agenda = agendaResultado.status === 'fulfilled' ? agendaResultado.value : []
    const instituicao = instituicaoResultado.status === 'fulfilled' ? instituicaoResultado.value : null
    const doadoras = doadorasResultado.status === 'fulfilled' ? doadorasResultado.value : []
    const agendamentos = montarAgendamentos(agenda)
    const { semana, totalSemanaAtual, totalSemanaAnterior } = montarSemana(agendamentos, referencia)
    const hoje = dataLocalISO(referencia)

    return {
        instituicao,
        cards: montarCards(agendamentos, referencia),
        semana,
        totalSemanaAtual,
        totalSemanaAnterior,
        agendaHoje: agendamentos
            .filter(item => item.data === hoje)
            .sort((a, b) => a.horario.localeCompare(b.horario)),
        doadoras: montarDoadoras(doadoras),
        erros: [agendaResultado, instituicaoResultado, doadorasResultado]
            .filter(resultado => resultado.status === 'rejected')
            .map(resultado => resultado.reason)
    }
}
