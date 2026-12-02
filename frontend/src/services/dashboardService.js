import { requisicaoApi } from './api'
import { buscarInstituicao } from './instituicaoService'
import { listarDoadoras } from './doadoraService'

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
        const resposta = await requisicaoApi('agendamento/instituicao/me')
        const horarios = resposta?.response?.agendamento

        return Array.isArray(horarios) ? horarios : []
    } catch (erro) {
        if (erro.status === 404) return []
        throw erro
    }
}

function montarAgendamentos(agenda) {
    if (!Array.isArray(agenda)) return []

    return agenda
        .filter(item => Number(item.id_agendamento) > 0)
        .map(item => ({
            id: item.id_agendamento,
            data: normalizarData(item.data_agendamento ?? item.data),
            horario: normalizarHora(item.horario ?? item.hora),
            nome: item.doadora_nome ?? 'Doadora',
            tipo: item.tipo_atendimento ?? item.etapa ?? 'Atendimento',
            status: STATUS_AGENDAMENTO[item.status_agendamento ?? item.status]
                ?? item.status_agendamento
                ?? item.status
                ?? 'Pendente'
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

    const porDoadora = new Map()

    for (const doadora of doadoras) {
        const jornada = doadora?.jornada
        const totalEtapas = Number(jornada?.total_etapas) || 0
        const etapasFeitas = Number(jornada?.total_etapas_feitas) || 0

        if (!doadora?.id || !Number.isFinite(totalEtapas) || totalEtapas <= 0) continue

        const progresso = Math.min(100, Math.max(0, Math.round((etapasFeitas / totalEtapas) * 100)))
        const atual = porDoadora.get(doadora.id)

        if (!atual || progresso > atual.progresso) {
            porDoadora.set(doadora.id, {
                id: doadora.id,
                nome: doadora.nome ?? 'Doadora',
                progresso
            })
        }
    }

    return [...porDoadora.values()].sort((a, b) => a.nome.localeCompare(b.nome, 'pt-BR'))
}

export async function carregarDashboard(referencia = new Date()) {
    const [agenda, instituicao, doadoras] = await Promise.all([
        buscarAgenda(),
        buscarInstituicao(),
        listarDoadoras()
    ])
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
        doadoras: montarDoadoras(doadoras)
    }
}
