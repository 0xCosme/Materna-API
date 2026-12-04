<script setup>
import { computed, onMounted, ref } from 'vue'

/* ===================== API ===================== */
const API_BASE = import.meta.env.VITE_API_URL || 'http://localhost:9090/v1/materna'
const API_HORARIO_URL = `${API_BASE}/horario`
const API_HORARIO_AGENDA_URL = `${API_HORARIO_URL}/agenda`
const API_AGENDAMENTO_INSTITUICAO_ME_URL = `${API_BASE}/agendamento/instituicao/me`

// Provisório: só é usado enquanto NÃO houver token salvo no navegador.
// Quando existir token, a tela passa a usar /instituicao/me sozinha.
const ID_INSTITUICAO = 4
const API_INSTITUICAO_ME_URL = `${API_BASE}/instituicao/me`
const API_INSTITUICAO_ID_URL = `${API_BASE}/instituicao/${ID_INSTITUICAO}`

// nomes de chave onde o login pode guardar o token (localStorage ou sessionStorage)
const CHAVES_TOKEN = ['token', 'access_token', 'authToken', 'jwt']

function obterToken() {
  for (const chave of CHAVES_TOKEN) {
    const valor = localStorage.getItem(chave) || sessionStorage.getItem(chave)
    if (valor) return valor.replace(/^Bearer\s+/i, '')
  }
  return null
}

function cabecalhos() {
  const token = obterToken()
  return {
    'Content-Type': 'application/json',
    ...(token ? { Authorization: `Bearer ${token}` } : {})
  }
}

/* ===================== Datas e horários ===================== */
function formatarDataISO(data) {
  const ano = data.getFullYear()
  const mes = String(data.getMonth() + 1).padStart(2, '0')
  const dia = String(data.getDate()).padStart(2, '0')
  return `${ano}-${mes}-${dia}`
}

function hojeISO() {
  return formatarDataISO(new Date())
}

function dataParaBR(iso) {
  const [ano, mes, dia] = iso.split('-')
  return `${dia}/${mes}/${ano}`
}

// 'DD/MM/AAAA' -> 'AAAA-MM-DD' (null se a data não existir)
function dataBRparaISO(texto) {
  const partes = String(texto).trim().split('/')
  if (partes.length !== 3 || partes[2].length !== 4) return null

  const [dia, mes, ano] = partes.map(Number)
  const data = new Date(ano, mes - 1, dia)
  const valida = data.getFullYear() === ano
    && data.getMonth() === mes - 1
    && data.getDate() === dia

  return valida ? formatarDataISO(data) : null
}

function horarioNoPassado(diaISO, horario) {
  const agora = new Date()
  const hoje = formatarDataISO(agora)

  if (diaISO < hoje) return true
  if (diaISO > hoje) return false

  const horaAtual = `${String(agora.getHours()).padStart(2, '0')}:${String(agora.getMinutes()).padStart(2, '0')}`
  return horario.slice(0, 5) <= horaAtual
}

// a API devolve 0/1
const ehVerdadeiro = valor => valor === 1 || valor === true || valor === '1'

/* ===================== Etapas (GET /instituicao/me ou /instituicao/:id) ===================== */
const instituicoes = ref([])
const carregandoEtapas = ref(false)

// só jornadas ativas e etapas agendáveis
const jornadasAgendaveis = computed(() => {
  return instituicoes.value
    .flatMap(instituicao => instituicao.jornadas || [])
    .filter(jornada => ehVerdadeiro(jornada.is_ativo))
    .map(jornada => ({
      id: jornada.id,
      nome: jornada.nome,
      etapas: (jornada.etapas || [])
        .filter(etapa => ehVerdadeiro(etapa.is_agendavel))
        .sort((a, b) => a.ordem - b.ordem)
    }))
    .filter(jornada => jornada.etapas.length > 0)
})

const etapasAgendaveis = computed(() => {
  return jornadasAgendaveis.value.flatMap(jornada =>
    jornada.etapas.map(etapa => ({ ...etapa, jornadaNome: jornada.nome }))
  )
})

async function buscarInstituicao(url) {
  const resposta = await fetch(url, { headers: cabecalhos() })
  if (!resposta.ok) throw new Error(`Erro ${resposta.status}`)

  const dados = await resposta.json()
  const inst = dados.response?.instituicao
  return Array.isArray(inst) ? inst : inst ? [inst] : []
}

async function carregarEtapas() {
  carregandoEtapas.value = true
  try {
    // com token: instituição do usuário logado; se falhar (token inválido/expirado), usa o id fixo
    if (obterToken()) {
      try {
        instituicoes.value = await buscarInstituicao(API_INSTITUICAO_ME_URL)
        return
      } catch (erro) {
        // segue para o id fixo
      }
    }

    instituicoes.value = await buscarInstituicao(API_INSTITUICAO_ID_URL)
  } catch (erro) {
    erroFormulario.value = 'Não foi possível carregar as etapas.'
  } finally {
    carregandoEtapas.value = false
  }
}

/* ===================== Calendário (topo da agenda) ===================== */
const dataInicial = hojeISO()
const dataSelecionada = ref(dataInicial)
const mesSelecionado = ref(dataInicial.slice(0, 7))
const calendarioAberto = ref(false)
const anoCalendario = ref(Number(dataInicial.slice(0, 4)))
const mesCalendario = ref(Number(dataInicial.slice(5, 7)))

const meses = [
  { valor: '2026-01', rotulo: 'Janeiro' },
  { valor: '2026-02', rotulo: 'Fevereiro' },
  { valor: '2026-03', rotulo: 'Março' },
  { valor: '2026-04', rotulo: 'Abril' },
  { valor: '2026-05', rotulo: 'Maio' },
  { valor: '2026-06', rotulo: 'Junho' },
  { valor: '2026-07', rotulo: 'Julho' },
  { valor: '2026-08', rotulo: 'Agosto' },
  { valor: '2026-09', rotulo: 'Setembro' },
  { valor: '2026-10', rotulo: 'Outubro' },
  { valor: '2026-11', rotulo: 'Novembro' },
  { valor: '2026-12', rotulo: 'Dezembro' }
]

const mesSelecionadoTexto = computed(() => {
  return meses.find(mes => mes.valor.slice(5) === mesSelecionado.value.slice(5))?.rotulo || ''
})

const anosCalendario = computed(() => {
  return [anoCalendario.value - 1, anoCalendario.value, anoCalendario.value + 1]
})

const diasCalendario = computed(() => {
  const primeiroDia = new Date(anoCalendario.value, mesCalendario.value - 1, 1)
  const ultimoDia = new Date(anoCalendario.value, mesCalendario.value, 0).getDate()
  const inicioVazio = (primeiroDia.getDay() + 6) % 7
  const dias = []

  for (let indice = 0; indice < inicioVazio; indice += 1) dias.push(null)
  for (let dia = 1; dia <= ultimoDia; dia += 1) dias.push(dia)

  return dias
})

const datas = computed(() => {
  const dataSelecionadaAtual = new Date(`${dataSelecionada.value}T12:00:00`)
  return [-1, 0, 1].map(deslocamento => {
    const data = new Date(dataSelecionadaAtual)
    data.setDate(data.getDate() + deslocamento)

    const ano = data.getFullYear()
    const mes = String(data.getMonth() + 1).padStart(2, '0')
    const dia = String(data.getDate()).padStart(2, '0')
    const diaSemana = data
      .toLocaleDateString('pt-BR', { weekday: 'short' })
      .replace('.', '')
      .replace(/^./, letra => letra.toUpperCase())

    return {
      diaSemana,
      dia,
      data: `${ano}-${mes}-${dia}`
    }
  })
})

/* ===================== Dados da agenda ===================== */
const agendamentos = ref([])
const carregandoAgendamentos = ref(false)
const erroAgendamentos = ref('')
const sucessoAgendamentos = ref('')
const agendamentoEmAtualizacao = ref(null)

const secaoAgenda = ref('Atendimentos do dia')
const filtroEtapa = ref('Todas')
const filtroStatus = ref('Todos')
const horariosCadastrados = ref([])
const carregandoHorarios = ref(false)
const erroHorarios = ref('')

function mapearHorario(horario) {
  const disponivel = ehVerdadeiro(horario.disponivel)
  const doadora = horario.doadora_nome
    ? `${horario.doadora_nome}${horario.id_agendamento ? ` #${horario.id_agendamento}` : ''}`
    : horario.id_agendamento
      ? `Agendamento #${horario.id_agendamento}`
      : null

  return {
    id: horario.id_horario,
    data: String(horario.data || '').slice(0, 10),
    horario: horario.hora?.slice(0, 5) || '',
    jornada: horario.nome_jornada || '',
    etapa: horario.etapa || '',
    agendamentos: doadora ? [doadora] : [],
    disponivel,
    encerrado: ehVerdadeiro(horario.encerrado),
    status: horario.status || (disponivel ? 'Disponível' : 'Agendado')
  }
}

function statusAgendamentoPorId(idStatus) {
  const status = Number(idStatus)
  if (status === 1) return 'Pendente'
  if (status === 2) return 'Confirmado'
  if (status === 3) return 'Recusado'
  if (status === 4) return 'Cancelado'
  return ''
}

function normalizarStatusAgendamento(status, idStatus) {
  const valor = String(status || '').trim().toLocaleLowerCase('pt-BR')
  if (valor.includes('pend')) return 'Pendente'
  if (valor.includes('aceit') || valor.includes('confirm')) return 'Confirmado'
  if (valor.includes('recus')) return 'Recusado'
  if (valor.includes('cancel')) return 'Cancelado'

  return statusAgendamentoPorId(idStatus) || String(status || '').trim() || 'Status não informado'
}

function classeStatusAgendamento(status) {
  if (status === 'Pendente') return 'border-amber-200 bg-amber-50 text-amber-700'
  if (status === 'Confirmado') return 'border-emerald-200 bg-emerald-50 text-emerald-700'
  if (status === 'Recusado') return 'border-rose-200 bg-rose-50 text-rose-700'
  if (status === 'Cancelado') return 'border-slate-200 bg-slate-100 text-slate-600'
  return 'border-slate-200 bg-slate-50 text-slate-600'
}

function pontoStatusAgendamento(status) {
  if (status === 'Pendente') return 'bg-amber-500'
  if (status === 'Confirmado') return 'bg-emerald-500'
  if (status === 'Recusado') return 'bg-rose-500'
  if (status === 'Cancelado') return 'bg-slate-400'
  return 'bg-slate-400'
}

function mapearAgendamento(agendamento) {
  const id = agendamento.id_agendamento
  const idStatus = agendamento.id_status_agendamento
  const status = normalizarStatusAgendamento(agendamento.status_agendamento, idStatus)

  if (id === null || id === undefined) {
    throw new Error('A resposta de agendamentos não contém id_agendamento.')
  }

  return {
    id,
    data: String(agendamento.data_agendamento || '').slice(0, 10),
    horario: String(agendamento.horario || '').slice(0, 5),
    nome: agendamento.nome_doadora || 'Doadora',
    descricao: `#${id} - ${agendamento.tipo_atendimento || 'Atendimento'}`,
    status: status || 'Status não informado'
  }
}

async function carregarAgendamentos() {
  carregandoAgendamentos.value = true
  erroAgendamentos.value = ''
  sucessoAgendamentos.value = ''

  try {
    const resposta = await fetch(API_AGENDAMENTO_INSTITUICAO_ME_URL, {
      headers: cabecalhos()
    })
    const dados = await resposta.json()

    if (!resposta.ok) {
      throw new Error(dados.message || `Erro ${resposta.status}`)
    }

    const registros = dados.response?.agendamento
    if (!dados.status || !Array.isArray(registros)) {
      throw new Error(dados.message || 'A resposta de agendamentos está em um formato inválido.')
    }

    agendamentos.value = registros
      .map(mapearAgendamento)
      .sort((a, b) => a.data.localeCompare(b.data) || a.horario.localeCompare(b.horario))
  } catch (erro) {
    erroAgendamentos.value = erro instanceof TypeError
      ? `Não foi possível acessar a API de agendamentos em ${API_AGENDAMENTO_INSTITUICAO_ME_URL}.`
      : erro.message || 'Não foi possível carregar os atendimentos.'
  } finally {
    carregandoAgendamentos.value = false
  }
}

async function carregarHorarios() {
  carregandoHorarios.value = true
  erroHorarios.value = ''

  try {
    const resposta = await fetch(API_HORARIO_AGENDA_URL, { headers: cabecalhos() })
    const dados = await resposta.json()
    if (!resposta.ok) {
      throw new Error(dados.message || `Erro ${resposta.status}`)
    }

    const horarios = dados.response?.horario
    if (!dados.status || !Array.isArray(horarios)) {
      throw new Error(dados.message || 'A resposta da agenda está em um formato inválido.')
    }

    horariosCadastrados.value = horarios
      .map(mapearHorario)
      .sort((a, b) => a.data.localeCompare(b.data) || a.horario.localeCompare(b.horario))
  } catch (erro) {
    erroHorarios.value = erro instanceof TypeError
      ? `Não foi possível acessar a API de agenda em ${API_HORARIO_AGENDA_URL}. Verifique se o backend está ativo e se o CORS permite esta origem.`
      : erro.message || 'Não foi possível carregar os horários.'
  } finally {
    carregandoHorarios.value = false
  }
}

onMounted(() => {
  void carregarEtapas()
  void carregarHorarios()
  void carregarAgendamentos()
})

const agendamentosFiltrados = computed(() => {
  if (secaoAgenda.value === 'Horários cadastrados') return []

  return agendamentos.value.filter(item => item.data === dataSelecionada.value)
})

const etapasDeHorario = computed(() => {
  return [...new Set(horariosCadastrados.value.map(item => item.etapa).filter(Boolean))]
})

const horariosFiltrados = computed(() => {
  return horariosCadastrados.value.filter(item => {
    const dataCorreta = item.data === dataSelecionada.value
    const etapaCorreta = filtroEtapa.value === 'Todas'
      || item.etapa === filtroEtapa.value
    const statusCorreto = filtroStatus.value === 'Todos'
      || (filtroStatus.value === 'Ocupado' && !item.disponivel)
      || (filtroStatus.value === 'Disponível' && item.disponivel)

        return dataCorreta && etapaCorreta && statusCorreto
    })
})

const horariosNaSemana = computed(() => {
  const selecionada = new Date(`${dataSelecionada.value}T12:00:00`)
  const inicioSemana = new Date(selecionada)
  inicioSemana.setDate(selecionada.getDate() - ((selecionada.getDay() + 6) % 7))
  const fimSemana = new Date(inicioSemana)
  fimSemana.setDate(inicioSemana.getDate() + 7)
  const inicioISO = formatarDataISO(inicioSemana)
  const fimISO = formatarDataISO(fimSemana)

  return horariosCadastrados.value.filter(item => item.data >= inicioISO && item.data < fimISO)
})

const vagasOcupadasNaSemana = computed(() => {
  return horariosNaSemana.value.filter(item => !item.disponivel).length
})

const vagasDisponiveisNaSemana = computed(() => {
  return horariosNaSemana.value.filter(item => item.disponivel).length
})

const percentualOcupadoNaSemana = computed(() => {
  if (!horariosNaSemana.value.length) return 0
  return Math.round((vagasOcupadasNaSemana.value / horariosNaSemana.value.length) * 100)
})

async function atualizarStatusAgendamento(item, idStatus) {
  erroAgendamentos.value = ''
  sucessoAgendamentos.value = ''
  agendamentoEmAtualizacao.value = item.id

  try {
    const resposta = await fetch(`${API_BASE}/agendamento/${item.id}`, {
      method: 'PUT',
      headers: cabecalhos(),
      body: JSON.stringify({ id_status_agendamento: idStatus })
    })
    const texto = resposta.status === 204 ? '' : await resposta.text()
    const dados = texto ? JSON.parse(texto) : null

    if (!resposta.ok) {
      throw new Error(dados?.message || texto || `Erro ${resposta.status}`)
    }
    if (dados?.status === false) {
      throw new Error(dados.message || 'Não foi possível atualizar o agendamento.')
    }

    item.status = statusAgendamentoPorId(idStatus)
    sucessoAgendamentos.value = `Agendamento ${item.status.toLocaleLowerCase('pt-BR')}.`
  } catch (erro) {
    erroAgendamentos.value = erro instanceof TypeError
      ? 'Não foi possível conectar à API para atualizar o agendamento.'
      : erro.message || 'Não foi possível atualizar o agendamento.'
  } finally {
    agendamentoEmAtualizacao.value = null
  }
}

function aceitarAgendamento(item) {
  return atualizarStatusAgendamento(item, 2)
}

function recusarAgendamento(item) {
  return atualizarStatusAgendamento(item, 3)
}

/* ===================== Navegação de datas ===================== */
const novoHorario = ref({
  data: dataParaBR(dataInicial),
  id_etapa: '',
  horario: '09:00'
})
const seletorEtapaAberto = ref(false)

const etapaSelecionada = computed(() => {
  return etapasAgendaveis.value.find(
    etapa => String(etapa.id) === String(novoHorario.value.id_etapa)
  )
})

function selecionarEtapa(id) {
  novoHorario.value.id_etapa = String(id)
  seletorEtapaAberto.value = false
}

// se a data do formulário for hoje, o seletor de hora não aceita horas que já passaram
const minHorario = computed(() => {
  if (dataBRparaISO(novoHorario.value.data) !== hojeISO()) return undefined

  const agora = new Date()
  return `${String(agora.getHours()).padStart(2, '0')}:${String(agora.getMinutes()).padStart(2, '0')}`
})

const salvando = ref(false)
const erroFormulario = ref('')
const sucessoFormulario = ref('')

function abrirCalendario() {
  const [ano, mes] = dataSelecionada.value.split('-')
  anoCalendario.value = Number(ano)
  mesCalendario.value = Number(mes)
  calendarioAberto.value = !calendarioAberto.value
}

function selecionarMesCalendario(mes) {
  mesCalendario.value = mes
}

function selecionarAnoCalendario(ano) {
  anoCalendario.value = Number(ano)
}

function selecionarDiaCalendario(dia) {
  if (!dia) return

  const ano = anoCalendario.value
  const mes = String(mesCalendario.value).padStart(2, '0')
  const diaFormatado = String(dia).padStart(2, '0')

  dataSelecionada.value = `${ano}-${mes}-${diaFormatado}`
  mesSelecionado.value = `${ano}-${mes}`
  novoHorario.value.data = `${diaFormatado}/${mes}/${ano}`
  calendarioAberto.value = false
}

function selecionarDia(data) {
  dataSelecionada.value = data
  const [ano, mes, dia] = data.split('-')
  mesSelecionado.value = `${ano}-${mes}`
  novoHorario.value.data = `${dia}/${mes}/${ano}`
}

/* ===================== Calendário do formulário "Novo horário" ===================== */
const calendarioFormAberto = ref(false)
const anoForm = ref(Number(dataInicial.slice(0, 4)))
const mesForm = ref(Number(dataInicial.slice(5, 7)))

const diasCalendarioForm = computed(() => {
  const primeiroDia = new Date(anoForm.value, mesForm.value - 1, 1)
  const ultimoDia = new Date(anoForm.value, mesForm.value, 0).getDate()
  const inicioVazio = (primeiroDia.getDay() + 6) % 7
  const dias = []

  for (let i = 0; i < inicioVazio; i += 1) dias.push(null)
  for (let dia = 1; dia <= ultimoDia; dia += 1) dias.push(dia)

  return dias
})

function isoDiaForm(dia) {
  return `${anoForm.value}-${String(mesForm.value).padStart(2, '0')}-${String(dia).padStart(2, '0')}`
}

function diaPassadoForm(dia) {
  return isoDiaForm(dia) < hojeISO()
}

function abrirCalendarioForm() {
  // abre já no mês da data digitada (ou hoje, se ela for inválida)
  const iso = dataBRparaISO(novoHorario.value.data) || hojeISO()
  const [ano, mes] = iso.split('-')
  anoForm.value = Number(ano)
  mesForm.value = Number(mes)
  calendarioFormAberto.value = true
}

function mudarMesForm(deslocamento) {
  let mes = mesForm.value + deslocamento
  let ano = anoForm.value

  if (mes < 1) { mes = 12; ano -= 1 }
  if (mes > 12) { mes = 1; ano += 1 }

  mesForm.value = mes
  anoForm.value = ano
}

function selecionarDiaForm(dia) {
  if (!dia || diaPassadoForm(dia)) return

  selecionarDia(isoDiaForm(dia)) // atualiza a agenda e o campo de data do formulário
  calendarioFormAberto.value = false
}

/* ===================== Criar horário (POST /horario) ===================== */
async function criarHorario(formulario) {
  erroFormulario.value = ''
  sucessoFormulario.value = ''

  if (!formulario.data || !formulario.id_etapa || !formulario.horario) {
    erroFormulario.value = 'Preencha data, etapa e horário.'
    return
  }

  const diaISO = dataBRparaISO(formulario.data)
  if (!diaISO) {
    erroFormulario.value = 'Data inválida. Use o formato DD/MM/AAAA.'
    return
  }

  const horarioParaApi = formulario.horario.slice(0, 5)
  const horarioParaValidacao = `${horarioParaApi}:00`

  if (horarioNoPassado(diaISO, horarioParaValidacao)) {
    erroFormulario.value = 'Não é possível cadastrar um horário em data ou hora que já passou.'
    return
  }

  const payload = {
    dia: diaISO,
    horario: horarioParaApi,
    id_etapa: Number(formulario.id_etapa)
  }

  salvando.value = true
  try {
    const resposta = await fetch(API_HORARIO_URL, {
      method: 'POST',
      headers: cabecalhos(),
      body: JSON.stringify(payload)
    })

    const textoResposta = resposta.status === 204 ? '' : await resposta.text()
    const resultado = textoResposta ? JSON.parse(textoResposta) : null
    if (!resposta.ok || resultado?.status === false) {
      throw new Error(resultado?.message || textoResposta || `Erro ${resposta.status}`)
    }

    const criado = resultado?.response?.horario
      ?? resultado?.response
      ?? resultado
      ?? {}
    const etapa = etapasAgendaveis.value.find(e => e.id === payload.id_etapa)

    horariosCadastrados.value.push({
      id: criado.id_horario ?? criado.id ?? Date.now(),
      data: payload.dia,
      horario: payload.horario.slice(0, 5),
      jornada: etapa?.jornadaNome || '',
      etapa: etapa?.titulo || '',
      agendamentos: [],
      disponivel: true,
      encerrado: false,
      status: 'Disponível'
    })

    sucessoFormulario.value = 'Horário criado com sucesso!'
    formulario.horario = ''
    formulario.id_etapa = ''
  } catch (erro) {
    erroFormulario.value = erro.message || 'Não foi possível criar o horário.'
  } finally {
    salvando.value = false
  }
}
</script>

<template>
  <main class="min-h-full w-full bg-[#F8FAFC] p-[30px]">
    <section
      v-if="secaoAgenda === 'Horários cadastrados'"
      class="mb-[16px] grid grid-cols-3 gap-[16px]"
    >
      <article class="flex h-[90px] items-center justify-between rounded-[10px] border border-borda bg-white px-[20px]">
        <div>
          <p class="text-[13px] text-[#94A3B8]">Horários na Semana</p>
          <div class="mt-[4px] flex items-end gap-[6px]">
            <strong class="text-[28px] leading-none text-slate-700">{{ horariosNaSemana.length }}</strong>
            <span class="pb-[2px] text-[11px] text-[#94A3B8]">slots</span>
          </div>
        </div>
        <div class="flex h-[38px] w-[38px] items-center justify-center rounded-full bg-[#F8FAFC] text-materna">
          <svg width="18" height="18" viewBox="0 0 18 18" fill="none" aria-hidden="true">
            <rect x="3" y="4" width="12" height="11" rx="2" stroke="currentColor" stroke-width="1.5"/>
            <path d="M6 2V5M12 2V5M3 7H15" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/>
          </svg>
        </div>
      </article>

      <article class="flex h-[90px] items-center justify-between rounded-[10px] border border-borda bg-white px-[20px]">
        <div>
          <p class="text-[13px] text-[#94A3B8]">Horários Indisponíveis</p>
          <div class="mt-[4px] flex items-end gap-[8px]">
            <strong class="text-[28px] leading-none text-slate-700">{{ vagasOcupadasNaSemana }}</strong>
            <span class="pb-[2px] text-[11px] text-[#22A06B]">{{ percentualOcupadoNaSemana }}%</span>
          </div>
        </div>
        <div class="flex h-[38px] w-[38px] items-center justify-center rounded-full bg-[#ECFDF3] text-[#22A06B]">
          <span class="text-[20px]">↗</span>
        </div>
      </article>

      <article class="flex h-[90px] items-center justify-between rounded-[10px] border border-borda bg-white px-[20px]">
        <div>
          <p class="text-[13px] text-[#94A3B8]">Vagas Disponíveis</p>
          <div class="mt-[4px] flex items-end gap-[8px]">
            <strong class="text-[28px] leading-none text-slate-700">{{ vagasDisponiveisNaSemana }}</strong>
            <span class="pb-[2px] text-[11px] text-[#E37A86]">livres</span>
          </div>
        </div>
        <div class="flex h-[38px] w-[38px] items-center justify-center rounded-full bg-[#FFF2F3] text-materna">
          <svg width="18" height="18" viewBox="0 0 18 18" fill="none" aria-hidden="true">
            <circle cx="9" cy="9" r="6.5" stroke="currentColor" stroke-width="1.4"/>
            <path d="M9 5.5V9.25L12 11" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round"/>
          </svg>
        </div>
      </article>
    </section>

    <div class="mb-[30px] grid grid-cols-1 items-center gap-[16px] xl:grid-cols-[minmax(0,1fr)_320px]">
      <div class="flex min-w-0 items-center justify-between gap-[12px]">
        <p class="min-w-[300px] text-[14px] text-texto-claro">
          Gerencie os atendimentos e a disponibilidade de horários.
        </p>

        <div class="flex shrink-0 items-center gap-[8px]">
          <div class="relative">
            <button
              type="button"
              class="flex h-[42px] items-center gap-[8px] rounded-full border border-borda bg-white px-[12px]"
              aria-label="Abrir calendário"
              @click="abrirCalendario"
            >
              <svg width="18" height="18" viewBox="0 0 18 18" fill="none" aria-hidden="true">
                <rect x="3" y="4" width="12" height="11" rx="2" stroke="#DE6771" stroke-width="1.5"/>
                <path d="M6 2V5M12 2V5M3 7H15" stroke="#DE6771" stroke-width="1.5" stroke-linecap="round"/>
              </svg>
              <span class="text-[12px] font-medium uppercase text-texto-claro">
                {{ mesSelecionadoTexto }}
              </span>
            </button>

            <div
              v-if="calendarioAberto"
              class="absolute right-0 top-[48px] z-20 w-[300px] rounded-[14px] border border-borda bg-white p-[14px] shadow-lg"
            >
              <div class="mb-[10px] flex items-center justify-between">
                <button type="button" class="grid h-[28px] w-[28px] place-items-center text-slate-500" @click="anoCalendario -= 1">‹</button>
                <select
                  :value="anoCalendario"
                  class="h-[32px] rounded-[6px] border border-borda px-[8px] text-[12px]"
                  @change="selecionarAnoCalendario($event.target.value)"
                >
                  <option v-for="ano in anosCalendario" :key="ano" :value="ano">{{ ano }}</option>
                </select>
                <button type="button" class="grid h-[28px] w-[28px] place-items-center text-slate-500" @click="anoCalendario += 1">›</button>
              </div>

              <div class="mb-[10px] grid grid-cols-4 gap-[4px]">
                <button
                  v-for="mes in meses"
                  :key="mes.valor"
                  type="button"
                  class="h-[30px] rounded-[6px] text-[10px]"
                  :class="mesCalendario === Number(mes.valor.slice(5))
                    ? 'bg-materna text-white'
                    : 'bg-slate-50 text-texto-claro'"
                  @click="selecionarMesCalendario(Number(mes.valor.slice(5)))"
                >
                  {{ mes.rotulo.slice(0, 3) }}
                </button>
              </div>

              <div class="grid grid-cols-7 text-center text-[10px] font-medium text-texto-claro">
                <span>Seg</span><span>Ter</span><span>Qua</span><span>Qui</span><span>Sex</span><span>Sáb</span><span>Dom</span>
              </div>
              <div class="mt-[4px] grid grid-cols-7 gap-y-[2px]">
                <button
                  v-for="(dia, indice) in diasCalendario"
                  :key="indice"
                  type="button"
                  class="h-[32px] rounded-full text-[12px]"
                  :class="dia
                    ? dataSelecionada === `${anoCalendario}-${String(mesCalendario).padStart(2, '0')}-${String(dia).padStart(2, '0')}`
                      ? 'bg-materna text-white'
                      : 'hover:bg-pink-50'
                    : 'cursor-default'"
                  :disabled="!dia"
                  @click="selecionarDiaCalendario(dia)"
                >
                  {{ dia }}
                </button>
              </div>
            </div>
          </div>

          <button
            v-for="item in datas"
            :key="item.data"
            type="button"
            class="h-[42px] rounded-full border border-borda px-[12px] text-[14px]"
            :class="dataSelecionada === item.data
              ? 'bg-materna text-white'
              : 'bg-white text-slate-700'"
            @click="selecionarDia(item.data)"
          >
            {{ item.diaSemana }} {{ item.dia }}
          </button>
        </div>
      </div>

      <div class="flex h-[42px] justify-end rounded-full border border-borda bg-[#FFF7F8] p-[4px]">
        <button
          type="button"
          class="h-[32px] rounded-full px-[12px] text-[12px] leading-[16px]"
          :class="secaoAgenda === 'Atendimentos do dia'
            ? 'bg-white border border-borda text-materna shadow-[0_1px_2px_rgba(15,23,42,0.04)]'
            : 'text-texto-claro'"
          @click="secaoAgenda = 'Atendimentos do dia'"
        >
          Atendimentos do dia
        </button>
        <button
          type="button"
          class="h-[32px] rounded-full px-[12px] text-[12px] leading-[16px]"
          :class="secaoAgenda === 'Horários cadastrados'
            ? 'bg-white border border-borda text-materna shadow-[0_1px_2px_rgba(15,23,42,0.04)]'
            : 'text-texto-claro'"
          @click="secaoAgenda = 'Horários cadastrados'"
        >
          Horários cadastrados
        </button>
      </div>
    </div>

    <div
      v-if="secaoAgenda === 'Horários cadastrados'"
      class="mb-[16px] flex w-full flex-wrap items-center gap-[8px]"
    >
      <div class="relative w-full sm:w-[190px]">
        <select
          v-model="filtroEtapa"
          class="h-[38px] w-full appearance-none rounded-[8px] border border-borda bg-white px-[14px] pr-[36px] text-[13px] text-[#64748B] outline-none focus:border-[#CBD5E1] focus:ring-0"
        >
          <option value="Todas">Todas as etapas</option>
          <option v-for="etapa in etapasDeHorario" :key="etapa" :value="etapa">
            {{ etapa }}
          </option>
        </select>
        <svg class="pointer-events-none absolute right-[12px] top-1/2 h-[14px] w-[14px] -translate-y-1/2 text-[#94A3B8]" viewBox="0 0 16 16" fill="none" aria-hidden="true">
          <path d="M4 6L8 10L12 6" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
        </svg>
      </div>

      <div class="relative w-full sm:w-[190px]">
        <select
          v-model="filtroStatus"
          class="h-[38px] w-full appearance-none rounded-[8px] border border-borda bg-white px-[14px] pr-[36px] text-[13px] text-[#64748B] outline-none focus:border-[#CBD5E1] focus:ring-0"
        >
          <option value="Todos">Todos os status</option>
          <option value="Ocupado">Ocupado</option>
          <option value="Disponível">Disponível</option>
          <option value="Indisponível">Indisponível</option>
        </select>
        <svg class="pointer-events-none absolute right-[12px] top-1/2 h-[14px] w-[14px] -translate-y-1/2 text-[#94A3B8]" viewBox="0 0 16 16" fill="none" aria-hidden="true">
          <path d="M4 6L8 10L12 6" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
        </svg>
      </div>
    </div>

    <div class="grid grid-cols-1 items-stretch gap-[24px] xl:grid-cols-[minmax(0,1fr)_320px]">
      <article class="rounded-[16px] border border-borda bg-white p-[20px] shadow-[0_1px_2px_rgba(15,23,42,0.02)]">
        <h2 class="mb-[16px] text-[18px] font-bold">{{ secaoAgenda }}</h2>

        <div class="flex flex-col gap-[12px]">
          <template v-if="secaoAgenda === 'Horários cadastrados'">
            <div class="grid grid-cols-[150px_minmax(220px,1fr)_minmax(220px,1fr)_180px] border-b border-borda pb-[10px] text-[11px] font-medium uppercase text-texto-claro">
              <span>Horário</span>
              <span>Serviço &amp; etapa vinculada</span>
              <span>Agendamentos vinculados</span>
              <span>Status da vaga</span>
            </div>
            <div
              v-for="item in horariosFiltrados"
              :key="item.id"
              class="grid min-h-[78px] grid-cols-[150px_minmax(220px,1fr)_minmax(220px,1fr)_180px] items-center border-b border-borda last:border-b-0"
            >
              <div class="flex items-center gap-[8px] text-[12px] font-medium text-texto-claro">
                <span class="flex h-[20px] w-[20px] shrink-0 items-center justify-center rounded-full border border-slate-300">
                  <svg width="12" height="12" viewBox="0 0 12 12" fill="none" aria-hidden="true">
                    <circle cx="6" cy="6" r="4.25" stroke="currentColor" stroke-width="1"/>
                    <path d="M6 3.5V6.25L8 7.25" stroke="currentColor" stroke-width="1" stroke-linecap="round" stroke-linejoin="round"/>
                  </svg>
                </span>
                {{ item.horario }}
                {{ item.horario }}
              </div>
              <div class="min-w-0">
                <p v-if="item.jornada" class="text-[12px] font-medium text-slate-700">{{ item.jornada }}</p>
                <p
                  v-if="item.etapa"
                  class="mt-[4px] w-fit rounded-full bg-[#FFF3F4] px-[8px] py-[3px] text-[9px] text-[#B46A6A]"
                  :class="{ 'mt-0': !item.jornada }"
                >
                  <span class="mr-[4px] text-materna">●</span>{{ item.etapa }}
                </p>
                <p v-if="!item.etapa && !item.jornada" class="text-[12px] text-texto-claro">
                  Etapa não informada
                </p>
              </div>
              <div class="flex min-w-0 flex-wrap gap-[6px] pr-[12px]">
                <template v-if="item.agendamentos.length">
                  <span
                    v-for="agendamento in item.agendamentos"
                    :key="agendamento"
                    class="rounded-full border border-borda bg-slate-50 px-[8px] py-[4px] text-[9px] text-texto-claro"
                  >
                    {{ agendamento }}
                  </span>
                </template>
                <p v-else class="text-[10px] text-[#94A3B8]">Nenhuma doadora alocada</p>
              </div>
              <div>
                <span
                  class="rounded-full px-[8px] py-[4px] text-[10px]"
                  :class="item.disponivel
                    ? 'border border-[#8CD8B9] bg-[#F0FBF7] text-[#459E7E]'
                    : item.encerrado
                      ? 'bg-[#F1F5F9] text-[#64748B]'
                      : 'bg-[#FFF1E7] text-[#D58A55]'"
                >
                  {{ item.status }}
                </span>
              </div>
            </div>
            <p
              v-if="carregandoHorarios"
              class="py-[30px] text-center text-[14px] text-texto-claro"
            >
              Carregando horários...
            </p>
            <p
              v-else-if="erroHorarios"
              class="py-[30px] text-center text-[14px] text-[#DC2626]"
            >
              {{ erroHorarios }}
            </p>
            <p
              v-else-if="horariosFiltrados.length === 0"
              class="py-[30px] text-center text-[14px] text-texto-claro"
            >
              Nenhum horário cadastrado para esta data.
            </p>
          </template>

          <template v-if="secaoAgenda === 'Atendimentos do dia'">
            <p
              v-if="carregandoAgendamentos"
              class="py-[30px] text-center text-[14px] text-texto-claro"
            >
              Carregando atendimentos...
            </p>
            <p
              v-if="erroAgendamentos"
              class="py-[12px] text-center text-[13px] text-[#DC2626]"
            >
              {{ erroAgendamentos }}
            </p>
            <p
              v-if="sucessoAgendamentos"
              class="py-[8px] text-center text-[12px] text-[#3BAA62]"
            >
              {{ sucessoAgendamentos }}
            </p>

            <div
              v-for="item in agendamentosFiltrados"
              :key="item.id"
              class="flex min-h-[78px] items-center rounded-[12px] border border-borda bg-white px-[16px] transition-colors hover:bg-slate-50"
            >
              <div class="mr-[16px] flex w-[70px] items-center gap-[8px] text-[13px] text-texto-claro">
                <span class="h-[8px] w-[8px] rounded-full border border-slate-400"></span>
                {{ item.horario }}
              </div>

              <div class="min-w-0 flex-1">
                <p class="text-[13px] font-bold">{{ item.nome }}</p>
                <p class="mt-[2px] text-[11px] text-texto-claro">{{ item.descricao }}</p>
              </div>

              <div class="mr-[8px] flex flex-wrap items-center gap-[8px]">
                <span
                  class="flex h-[34px] items-center gap-[7px] rounded-full border px-[10px] text-[12px] font-medium"
                  :class="classeStatusAgendamento(item.status)"
                >
                  <span
                    class="h-[7px] w-[7px] rounded-full"
                    :class="pontoStatusAgendamento(item.status)"
                  ></span>
                  {{ item.status }}
                </span>
                <template v-if="item.status === 'Pendente'">
                <button
                  type="button"
                  :disabled="agendamentoEmAtualizacao !== null"
                  class="flex h-[34px] items-center gap-[5px] rounded-[7px] border border-emerald-200 bg-emerald-50 px-[10px] text-[12px] font-medium text-emerald-700 transition-colors hover:bg-emerald-100 disabled:cursor-not-allowed disabled:opacity-60"
                  @click="aceitarAgendamento(item)"
                >
                  <svg width="12" height="12" viewBox="0 0 12 12" fill="none" aria-hidden="true">
                    <path d="M2.25 6L4.75 8.5L9.75 3.5" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" />
                  </svg>
                  {{ agendamentoEmAtualizacao === item.id ? 'Salvando...' : 'Aceitar' }}
                </button>
                <button
                  type="button"
                  :disabled="agendamentoEmAtualizacao !== null"
                  class="flex h-[34px] items-center gap-[5px] rounded-[7px] border border-rose-200 bg-rose-50 px-[10px] text-[12px] font-medium text-rose-700 transition-colors hover:bg-rose-100 disabled:cursor-not-allowed disabled:opacity-60"
                  @click="recusarAgendamento(item)"
                >
                  <svg width="12" height="12" viewBox="0 0 12 12" fill="none" aria-hidden="true">
                    <path d="M3 3L9 9M9 3L3 9" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" />
                  </svg>
                  Recusar
                </button>
                </template>
              </div>
            </div>

            <p
              v-if="!carregandoAgendamentos && !erroAgendamentos && agendamentosFiltrados.length === 0"
              class="py-[30px] text-center text-[14px] text-texto-claro"
            >
              Nenhum atendimento encontrado para esta data.
            </p>
          </template>
        </div>
      </article>

      <aside class="h-full">
        <!-- sem overflow-hidden, para o calendário não ser cortado -->
        <form
          class="flex h-full flex-col rounded-[16px] border border-borda bg-white shadow-[0_1px_2px_rgba(15,23,42,0.02)]"
          @submit.prevent="criarHorario(novoHorario)"
        >
          <header class="rounded-t-[16px] border-b border-borda px-[20px] py-[16px]">
            <h2 class="flex items-center text-[16px] font-bold">
              <span class="mr-[8px] flex h-[24px] w-[24px] items-center justify-center rounded-full bg-[#FFF2F3] text-[16px] text-materna">＋</span>
              Novo horário
            </h2>
          </header>

          <div class="flex flex-1 flex-col gap-[12px] p-[20px]">
            <!-- Data com calendário -->
            <div class="relative">
              <label class="mb-[4px] block text-[12px]">Data</label>

              <div class="relative z-20">
                <input
                  v-model="novoHorario.data"
                  type="text"
                  placeholder="DD/MM/AAAA"
                  autocomplete="off"
                  class="h-[40px] w-full rounded-[7px] border border-borda px-[12px] pr-[38px] text-[12px] outline-none focus:border-materna"
                  @focus="abrirCalendarioForm"
                  @click="abrirCalendarioForm"
                >
                <button
                  type="button"
                  class="absolute right-[10px] top-1/2 -translate-y-1/2 text-materna"
                  aria-label="Abrir calendário"
                  @click="abrirCalendarioForm"
                >
                  <svg width="16" height="16" viewBox="0 0 18 18" fill="none" aria-hidden="true">
                    <rect x="3" y="4" width="12" height="11" rx="2" stroke="currentColor" stroke-width="1.5"/>
                    <path d="M6 2V5M12 2V5M3 7H15" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/>
                  </svg>
                </button>
              </div>

              <!-- fecha ao clicar fora -->
              <div
                v-if="calendarioFormAberto"
                class="fixed inset-0 z-10"
                @click="calendarioFormAberto = false"
              ></div>

              <div
                v-if="calendarioFormAberto"
                class="absolute left-0 right-0 top-[68px] z-20 rounded-[14px] border border-borda bg-white p-[14px] shadow-lg"
              >
                <div class="mb-[10px] flex items-center justify-between">
                  <button type="button" class="grid h-[28px] w-[28px] place-items-center text-slate-500" @click="mudarMesForm(-1)">‹</button>
                  <span class="text-[13px] font-medium text-slate-700">
                    {{ meses[mesForm - 1].rotulo }} {{ anoForm }}
                  </span>
                  <button type="button" class="grid h-[28px] w-[28px] place-items-center text-slate-500" @click="mudarMesForm(1)">›</button>
                </div>

                <div class="grid grid-cols-7 text-center text-[10px] font-medium text-texto-claro">
                  <span>Seg</span><span>Ter</span><span>Qua</span><span>Qui</span><span>Sex</span><span>Sáb</span><span>Dom</span>
                </div>

                <div class="mt-[4px] grid grid-cols-7 gap-y-[2px]">
                  <button
                    v-for="(dia, indice) in diasCalendarioForm"
                    :key="indice"
                    type="button"
                    class="h-[32px] rounded-full text-[12px]"
                    :class="!dia
                      ? 'cursor-default'
                      : diaPassadoForm(dia)
                        ? 'cursor-not-allowed text-slate-300'
                        : dataSelecionada === isoDiaForm(dia)
                          ? 'bg-materna text-white'
                          : 'hover:bg-pink-50'"
                    :disabled="!dia || diaPassadoForm(dia)"
                    @click="selecionarDiaForm(dia)"
                  >
                    {{ dia }}
                  </button>
                </div>
              </div>
            </div>

            <div>
              <label id="etapa-jornada-label" class="mb-[4px] block text-[12px]">
                Etapa da jornada
              </label>
              <div
                class="relative"
                @keydown.esc="seletorEtapaAberto = false"
              >
                <button
                  type="button"
                  role="combobox"
                  aria-labelledby="etapa-jornada-label"
                  aria-haspopup="listbox"
                  :aria-expanded="seletorEtapaAberto"
                  :disabled="carregandoEtapas || jornadasAgendaveis.length === 0"
                  class="flex h-[42px] w-full items-center justify-between rounded-[8px] border border-borda bg-white px-[12px] text-left text-[12px] text-slate-700 outline-none transition-colors hover:border-[#CBD5E1] focus:border-materna focus:ring-2 focus:ring-[#DE6B72]/15 disabled:cursor-not-allowed disabled:bg-slate-50 disabled:text-slate-400"
                  @click="seletorEtapaAberto = !seletorEtapaAberto"
                >
                  <span :class="{ 'text-slate-400': !etapaSelecionada }">
                    {{ carregandoEtapas
                      ? 'Carregando etapas...'
                      : etapaSelecionada?.titulo || 'Selecione uma etapa' }}
                  </span>
                  <svg
                    class="ml-[8px] h-[16px] w-[16px] shrink-0 text-slate-400 transition-transform"
                    :class="{ 'rotate-180': seletorEtapaAberto }"
                    viewBox="0 0 16 16"
                    fill="none"
                    aria-hidden="true"
                  >
                    <path d="M4 6L8 10L12 6" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
                  </svg>
                </button>

                <div
                  v-if="seletorEtapaAberto"
                  role="listbox"
                  aria-labelledby="etapa-jornada-label"
                  class="absolute left-0 right-0 top-[48px] z-30 max-h-[280px] overflow-y-auto rounded-[10px] border border-borda bg-white py-[5px] shadow-[0_12px_30px_rgba(15,23,42,0.14)]"
                >
                  <div v-for="jornada in jornadasAgendaveis" :key="jornada.id">
                    <p class="sticky top-0 border-y border-slate-100 bg-slate-50 px-[12px] py-[8px] text-[10px] font-bold uppercase tracking-[0.04em] text-slate-500">
                      {{ jornada.nome }}
                    </p>
                    <button
                      v-for="etapa in jornada.etapas"
                      :key="etapa.id"
                      type="button"
                      role="option"
                      :aria-selected="String(novoHorario.id_etapa) === String(etapa.id)"
                      class="flex min-h-[38px] w-full items-center justify-between px-[12px] py-[8px] text-left text-[12px] transition-colors"
                      :class="String(novoHorario.id_etapa) === String(etapa.id)
                        ? 'bg-[#FFF2F3] font-semibold text-[#C95B64]'
                        : 'text-slate-700 hover:bg-slate-50'"
                      @click="selecionarEtapa(etapa.id)"
                    >
                      <span>{{ etapa.titulo }}</span>
                      <span
                        v-if="String(novoHorario.id_etapa) === String(etapa.id)"
                        class="ml-[8px] text-[13px] text-materna"
                        aria-hidden="true"
                      >
                        ✓
                      </span>
                    </button>
                  </div>
                </div>
              </div>
              <p
                v-if="!carregandoEtapas && jornadasAgendaveis.length === 0"
                class="mt-[4px] text-[11px] text-[#94A3B8]"
              >
                Nenhuma etapa agendável disponível.
              </p>
            </div>

            <div>
              <label class="mb-[4px] block text-[12px]">Horário</label>
              <input
                v-model="novoHorario.horario"
                type="time"
                :min="minHorario"
                class="h-[40px] w-full rounded-[7px] border border-borda px-[12px] text-[12px] outline-none focus:border-materna"
              >
            </div>

            <p v-if="erroFormulario" class="text-[12px] text-[#DC2626]">{{ erroFormulario }}</p>
            <p v-if="sucessoFormulario" class="text-[12px] text-[#3BAA62]">{{ sucessoFormulario }}</p>

            <button
              type="submit"
              :disabled="salvando"
              class="mt-[4px] h-[40px] w-full rounded-[7px] bg-materna text-[12px] font-bold text-white transition-colors hover:bg-[#C95B64] disabled:opacity-60"
            >
              {{ salvando ? 'Criando...' : 'Criar horário' }}
            </button>
          </div>
        </form>
      </aside>
    </div>
  </main>
</template>
