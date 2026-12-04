import { requisicaoApi } from './api'
import { listarDoadorasInstituicao } from '@/services/instituicaoService'


function normalizarTexto(texto) {
    return String(texto ?? '')
        .normalize('NFD')
        .replace(/[\u0300-\u036f]/g, '')
        .toLowerCase()
}

function obterEtapasUnicas(etapas = []) {
    const unicas = new Map()

    for (const etapa of etapas) {
        const identificador = etapa.id_etapa
            ? `id-${etapa.id_etapa}`
            : `${normalizarTexto(etapa.titulo)}-${etapa.ordem}`

        if (!unicas.has(identificador)) {
            unicas.set(identificador, etapa)
        }
    }

    return [...unicas.values()]
}

export function calcularProgressoJornada(doadora) {
    const jornada = doadora?.jornada

    if (!jornada) return 0

    const feitas = jornada.etapas_feitas ?? []
    const faltantes = jornada.etapas_faltantes ?? []

    // Considera as etapas vinculadas, sem contar repetições de ciclos.
    const etapasVinculadas = obterEtapasUnicas(feitas)

    const todasEtapas = obterEtapasUnicas([
        ...feitas,
        ...faltantes
    ])

    const total = Math.max(
        Number(jornada.total_etapas ?? 0),
        todasEtapas.length
    )

    if (total <= 0) return 0

    return Math.min(
        100,
        Math.round((etapasVinculadas.length / total) * 100)
    )
}

export function identificarStatusDoadora(doadora) {
    const jornada = doadora?.jornada

    if (!jornada) return 'Iniciada'

    const feitas = jornada.etapas_feitas ?? []
    const faltantes = jornada.etapas_faltantes ?? []

    const etapasFeitasUnicas = obterEtapasUnicas(feitas)

    const concluidas = obterEtapasUnicas(
        feitas.filter(etapa => etapa.data_conclusao)
    )

    const todasEtapas = obterEtapasUnicas([
        ...feitas,
        ...faltantes
    ])

    const total = Math.max(
        Number(jornada.total_etapas ?? 0),
        todasEtapas.length
    )

    if (
        total > 0 &&
        faltantes.length === 0 &&
        concluidas.length >= total
    ) {
        return 'Finalizada'
    }

    const chegouNaColeta = feitas.some(etapa => {
        const titulo = normalizarTexto(etapa.titulo)

        return titulo.includes('coleta') ||
               titulo.includes('doacao de leite')
    })

    if (chegouNaColeta) return 'Ativas'

    if (
        etapasFeitasUnicas.length <= 1 &&
        concluidas.length === 0
    ) {
        return 'Iniciada'
    }

    return 'Em andamento'
}


export async function listarDoadoras() {
    return await listarDoadorasInstituicao()
}

export async function buscarPerfilDoadora(id) {
    const doadoras = await listarDoadorasInstituicao()

    return doadoras.find(
        (doadora) => Number(doadora.id) === Number(id)
    ) ?? null
}

export async function definirQuantidadeCiclos(id, quantidade) {
    return await requisicaoApi(`vinculo-etapa-doadora/${id}/ciclos`, {
        method: 'PATCH',
        body: JSON.stringify({
            quantidade_ciclos: Number(quantidade),
        }),
    }, true)
}

export async function concluirCiclo(id, cicloEsperado) {
    return await requisicaoApi(`vinculo-etapa-doadora/${id}/concluir`, {
        method: 'PATCH',
        body: JSON.stringify({
            ciclo_esperado: Number(cicloEsperado),
        }),
    }, true, true)
}

export async function cancelarJornada(id, idDoadora) {
    return await requisicaoApi(`vinculo-etapa-doadora/${id}/cancelar`, {
        method: 'PUT',
        body: JSON.stringify({
            id_doadora: Number(idDoadora),
        }),
    }, true)
}

export async function aceitarDocumento(idDocumento) {
    return await requisicaoApi(`documento/${idDocumento}/aceitar`, {
        method: 'PATCH',
    }, true)
}

export async function recusarDocumento(idDocumento, motivoRecusa) {
    return await requisicaoApi(`documento/${idDocumento}/recusar`, {
        method: 'PATCH',
        body: JSON.stringify({
            motivo_recusa: motivoRecusa
        }),
    }, true)
}

const doadoras = [
    {
        id: 12,
        nome: 'Maria Silva',
        cpf: '12345678901',
        foto: null,
        data_nascimento: '1995-04-20',
        email: 'maria@example.com',
        is_validado: true,
        telefone: '(11) 98123-4567',
        endereco: {
            logradouro: 'Rua das Flores',
            cep: '01001000',
            bairro: 'Centro',
            numero: '100',
            complemento: null,
            latitude: null,
            longitude: null,
            cidade: 'São Paulo',
            estado: 'SP'
        },
        jornada: {
            id: 3,
            nome: 'Jornada de doação',
            descricao: 'Acompanhamento da doadora',
            total_etapas_feitas: 4,
            total_etapas: 5,
            etapas_feitas: [
                {
                    id_jornada_doacao: 21,
                    id_etapa: 8,
                    titulo: 'Conheça a doação',
                    ordem: 1,
                    ciclo: 1,
                    data_conclusao: null,
                    documentos: [],
                    agendamentos: []
                },
                {
                    id_jornada_doacao: 22,
                    id_etapa: 9,
                    titulo: 'Orientações',
                    ordem: 2,
                    ciclo: 1,
                    data_conclusao: null,
                    documentos: [],
                    agendamentos: []
                },
                {
                    id_jornada_doacao: 23,
                    id_etapa: 10,
                    titulo: 'Documento de início',
                    ordem: 3,
                    ciclo: 1,
                    data_conclusao: null,
                    documentos: [
                        {
                            id: 6,
                            documento: '',
                            id_status_documento: 1,
                            status: 'Pendente',
                            motivo_recusa: null
                        }
                    ],
                    agendamentos: []
                },
                {
                    id_jornada_doacao: 24,
                    id_etapa: 11,
                    titulo: 'Agendamento',
                    ordem: 4,
                    ciclo: 1,
                    data_conclusao: null,
                    documentos: [],
                    agendamentos: [
                        {
                            id: 31,
                            dia: '2026-06-22',
                            horario: '14:00:00',
                            status: 'Pendente'
                        }
                    ]
                },
                {
                    id_jornada_doacao: 25,
                    id_etapa: 12,
                    titulo: 'Coleta',
                    ordem: 5,
                    ciclo: 3,
                    ciclo_total: 3,
                    encerrado: false,
                    data_conclusao: null,
                    documentos: [],
                    agendamentos: []
                }
            ],
            etapas_faltantes: []
        }
    }
]
