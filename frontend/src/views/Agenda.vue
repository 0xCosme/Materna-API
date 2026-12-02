<script setup>
import { computed, onMounted, ref } from 'vue'
import {
  atualizarStatusAgendamento,
  cadastrarHorario as salvarHorario,
  listarAgendamentosInstituicao,
  listarEtapasDisponiveis,
  listarHorariosAgenda
} from '@/services/agendaService'

function dataLocalISO(data = new Date()) {
  return `${data.getFullYear()}-${String(data.getMonth() + 1).padStart(2, '0')}-${String(data.getDate()).padStart(2, '0')}`
}

function dataLegivel(data) {
  const [ano, mes, dia] = data.split('-')
  return `${dia}/${mes}/${ano}`
}

const hoje = new Date()
const dataSelecionada = ref(dataLocalISO(hoje))
const mesSelecionado = ref(dataLocalISO(hoje).slice(0, 7))
const calendarioAberto = ref(false)
const anoCalendario = ref(hoje.getFullYear())
const mesCalendario = ref(hoje.getMonth() + 1)
const meses = computed(() => Array.from({ length: 12 }, (_, indice) => ({
  valor: `${mesSelecionado.value.slice(0, 4)}-${String(indice + 1).padStart(2, '0')}`,
  rotulo: new Date(2000, indice, 1).toLocaleDateString('pt-BR', { month: 'long' })
})))

const mesSelecionadoTexto = computed(() => {
  const numeroMes = Number(mesSelecionado.value.slice(5)) - 1
  return meses.value[numeroMes]?.rotulo || ''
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

const agendamentos = ref([])

const novoHorario = ref({
  data: dataLegivel(dataLocalISO(hoje)),
  jornada: '',
  horario: ''
})

const secaoAgenda = ref('Atendimentos do dia')
const filtroEtapa = ref('Todas')
const filtroStatus = ref('Todos')
const horariosCadastrados = ref([])
const etapasDisponiveis = ref([])
const carregando = ref(false)
const salvandoHorario = ref(false)
const erroAgenda = ref('')
const acaoEmAndamento = ref('')

function normalizarAgendamento(item) {
  const status = item.status_agendamento ?? item.status
  return {
    id: item.id_agendamento,
    data: String(item.data_agendamento ?? item.data ?? '').slice(0, 10),
    horario: String(item.horario ?? item.hora ?? '').slice(0, 5),
    nome: item.nome_doadora ?? item.doadora_nome ?? 'Doadora',
    descricao: item.tipo_atendimento ?? item.etapa ?? 'Atendimento',
    status: status === 'Aceito' ? 'Confirmado' : status ?? 'Pendente'
  }
}

function normalizarHorarios(horarios) {
  const porId = new Map()
  for (const item of horarios) {
    const id = item.id_horario ?? item.id_cadastro_horario ?? item.id
    const etapa = etapasDisponiveis.value.find(itemEtapa => Number(itemEtapa.id) === Number(item.id_etapa))
    const horario = porId.get(id) ?? {
      id,
      data: String(item.data ?? item.dia ?? '').slice(0, 10),
      horario: String(item.hora ?? item.horario ?? '').slice(0, 5),
      horarioFim: '',
      jornada: item.nome_jornada ?? etapa?.jornada ?? '',
      etapa: item.etapa ?? 'Etapa da jornada',
      agendamentos: [],
      status: item.disponivel ? 'Disponível' : 'Lotado'
    }

    if (item.id_etapa) {
      etapasDisponiveis.value.push({
        id: item.id_etapa,
        titulo: item.etapa ?? `Etapa ${item.id_etapa}`
      })
    }
    if (item.id_agendamento && item.doadora_nome) {
      horario.agendamentos.push(`${item.doadora_nome}${item.id_doadora ? ` #${item.id_doadora}` : ''}`)
    }
    if (item.disponivel === false || item.disponivel === 0) horario.status = 'Lotado'
    porId.set(id, horario)
  }

  const etapas = new Map()
  for (const etapa of etapasDisponiveis.value) etapas.set(etapa.id, etapa)
  etapasDisponiveis.value = [...etapas.values()]
  return [...porId.values()]
}

async function carregarAgenda() {
  carregando.value = true
  erroAgenda.value = ''
  try {
    const [dadosAgendamentos, dadosHorarios, etapas] = await Promise.all([
      listarAgendamentosInstituicao(),
      listarHorariosAgenda(),
      listarEtapasDisponiveis()
    ])
    agendamentos.value = dadosAgendamentos.map(normalizarAgendamento)
    etapasDisponiveis.value = etapas
    horariosCadastrados.value = normalizarHorarios(dadosHorarios)
  } catch (error) {
    erroAgenda.value = error.message || 'Não foi possível carregar a agenda.'
  } finally {
    carregando.value = false
  }
}

onMounted(carregarAgenda)

const agendamentosFiltrados = computed(() => {
  if (secaoAgenda.value === 'Horários cadastrados') return []

  return agendamentos.value.filter(item => item.data === dataSelecionada.value)
})

const horariosFiltrados = computed(() => {
  return horariosCadastrados.value.filter(item => {
    const dataCorreta = item.data === dataSelecionada.value
    const etapaCorreta = filtroEtapa.value === 'Todas'
      || item.etapa?.includes(filtroEtapa.value)
    const statusCorreto = filtroStatus.value === 'Todos'
      || (filtroStatus.value === 'Lotado' && item.status === 'Lotado')
      || (filtroStatus.value === 'Disponível' && item.status.startsWith('Disponível'))

    return dataCorreta && etapaCorreta && statusCorreto
  })
})

const totalHorarios = computed(() => horariosCadastrados.value.length)
const horariosOcupados = computed(() =>
  horariosCadastrados.value.filter(item => item.status === 'Lotado').length
)
const horariosDisponiveis = computed(() =>
  horariosCadastrados.value.filter(item => item.status.startsWith('Disponível')).length
)

function aceitarAgendamento(item) {
  alterarStatusAgendamento(item, 'Confirmado')
}

function recusarAgendamento(item) {
  alterarStatusAgendamento(item, 'Recusado')
}

async function alterarStatusAgendamento(item, status) {
  if (acaoEmAndamento.value) return
  acaoEmAndamento.value = item.id
  erroAgenda.value = ''
  try {
    await atualizarStatusAgendamento(item.id, status)
    item.status = status
  } catch (error) {
    erroAgenda.value = error.message || 'Não foi possível atualizar o agendamento.'
  } finally {
    acaoEmAndamento.value = ''
  }
}

function selecionarDataCalendario(evento) {
  const data = evento.target.value
  if (!data) return

  const [ano, mes, dia] = data.split('-')
  dataSelecionada.value = data
  mesSelecionado.value = `${ano}-${mes}`
  novoHorario.value.data = `${dia}/${mes}/${ano}`
}

function alterarMes(evento) {
  mesSelecionado.value = evento.target.value

  const [ano, mes] = mesSelecionado.value.split('-')
  const dataAtual = new Date(`${dataSelecionada.value}T12:00:00`)
  const diaAtual = dataAtual.getDate()
  const ultimoDia = new Date(Number(ano), Number(mes), 0).getDate()
  const novoDia = Math.min(diaAtual, ultimoDia)

  dataSelecionada.value = `${ano}-${mes}-${String(novoDia).padStart(2, '0')}`
  novoHorario.value.data = `${String(novoDia).padStart(2, '0')}/${mes}/${ano}`
}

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

async function criarHorario(formulario) {
  erroAgenda.value = ''
  if (!formulario.jornada || !formulario.horario || !formulario.data) {
    erroAgenda.value = 'Informe a data, a etapa e o horário.'
    return
  }

  const [dia, mes, ano] = formulario.data.split('/')
  const data = `${ano}-${mes}-${dia}`
  if (!/^\d{4}-\d{2}-\d{2}$/.test(data) || Number.isNaN(Date.parse(`${data}T00:00:00`))) {
    erroAgenda.value = 'Informe uma data válida no formato DD/MM/AAAA.'
    return
  }

  salvandoHorario.value = true
  try {
    const resposta = await salvarHorario({
      dia: data,
      horario: formulario.horario,
      id_etapa: Number(formulario.jornada)
    })
    if (!resposta?.status) throw new Error(resposta?.field || 'Não foi possível cadastrar o horário.')
    formulario.horario = ''
    await carregarAgenda()
  } catch (error) {
    erroAgenda.value = error.message || 'Não foi possível cadastrar o horário.'
  } finally {
    salvandoHorario.value = false
  }
}
</script>

<template>
  <main class="min-h-full w-full bg-[#F8FAFC] p-[30px]">
    <p v-if="erroAgenda" class="mb-[16px] rounded-lg border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-700" role="alert">
      {{ erroAgenda }}
    </p>
    <p v-if="carregando" class="mb-[16px] rounded-lg border border-slate-200 bg-white px-4 py-3 text-sm text-slate-500" role="status">
      Carregando agenda...
    </p>
    <section
      v-if="secaoAgenda === 'Horários cadastrados'"
      class="mb-[16px] grid grid-cols-3 gap-[16px]"
    >
      <article class="flex h-[90px] items-center justify-between rounded-[10px] border border-borda bg-white px-[20px]">
        <div>
          <p class="text-[13px] text-[#94A3B8]">Horários na Semana</p>
          <div class="mt-[4px] flex items-end gap-[6px]">
            <strong class="text-[28px] leading-none text-slate-700">{{ totalHorarios }}</strong>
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
          <p class="text-[13px] text-[#94A3B8]">Vagas Ocupadas</p>
          <div class="mt-[4px] flex items-end gap-[8px]">
            <strong class="text-[28px] leading-none text-slate-700">{{ horariosOcupados }}</strong>
            <span class="pb-[2px] text-[11px] text-[#22A06B]">
              {{ totalHorarios ? Math.round((horariosOcupados / totalHorarios) * 100) : 0 }}%
            </span>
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
            <strong class="text-[28px] leading-none text-slate-700">{{ horariosDisponiveis }}</strong>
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
          <option v-for="etapa in etapasDisponiveis" :key="etapa.id" :value="etapa.titulo">
            {{ etapa.titulo }}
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
          <option value="Lotado">Lotado</option>
          <option value="Disponível">Disponível</option>
        </select>
        <svg class="pointer-events-none absolute right-[12px] top-1/2 h-[14px] w-[14px] -translate-y-1/2 text-[#94A3B8]" viewBox="0 0 16 16" fill="none" aria-hidden="true">
          <path d="M4 6L8 10L12 6" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
        </svg>
      </div>
    </div>

    <div class="grid grid-cols-1 items-stretch gap-[24px] xl:grid-cols-[minmax(0,1fr)_320px]">
      <article class="rounded-[16px] border border-borda bg-white p-[20px] shadow-[0_1px_2px_rgba(15,23,42,0.02)]">
        <h2 class="mb-[16px] text-[18px] font-bold">
          {{ secaoAgenda }}
        </h2>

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
                {{ item.horario }}<template v-if="item.horarioFim"> - {{ item.horarioFim }}</template>
              </div>
              <div class="min-w-0">
                <p class="text-[12px] font-medium text-slate-700">{{ item.jornada || 'Etapa não informada' }}</p>
                <p class="mt-[4px] w-fit rounded-full bg-[#FFF3F4] px-[8px] py-[3px] text-[9px] text-[#B46A6A]">
                  <span class="mr-[4px] text-materna">●</span>{{ item.etapa }}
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
                  :class="item.status.startsWith('Disponível')
                    ? 'border border-[#8CD8B9] bg-[#F0FBF7] text-[#459E7E]'
                    : item.status === 'Lotado'
                      ? 'bg-[#FEECEF] text-[#D85F68]'
                      : 'bg-[#FFF1E7] text-[#D58A55]'"
                >
                  {{ item.status === 'Lotado' ? 'Lotado' : item.status }}
                </span>
              </div>
            </div>
            <p
              v-if="horariosFiltrados.length === 0"
              class="py-[30px] text-center text-[14px] text-texto-claro"
            >
              Nenhum horário cadastrado para esta data.
            </p>
          </template>

          <div
            v-if="secaoAgenda === 'Atendimentos do dia'"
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

            <div v-if="item.status === 'Pendente'" class="mr-[8px] flex items-center gap-[8px]">
              <span class="flex h-[34px] items-center gap-[7px] rounded-full border border-[#FED7AA] bg-[#FFF7ED] px-[10px] text-[12px] font-medium text-[#C86A32]">
                <span class="h-[7px] w-[7px] rounded-full bg-[#F97316]"></span>
                Pendente
              </span>
              <button
                type="button"
                :disabled="acaoEmAndamento === item.id"
                class="flex h-[34px] items-center gap-[5px] rounded-[7px] border border-[#BDE9C9] bg-[#ECFDF3] px-[10px] text-[12px] font-medium text-[#3BAA62] transition-colors hover:bg-[#DDF7E5]"
                @click="aceitarAgendamento(item)"
              >
                <svg width="12" height="12" viewBox="0 0 12 12" fill="none" aria-hidden="true">
                  <path d="M2.25 6L4.75 8.5L9.75 3.5" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" />
                </svg>
                Aceitar
              </button>
              <button
                type="button"
                :disabled="acaoEmAndamento === item.id"
                class="flex h-[34px] items-center gap-[5px] rounded-[7px] border border-[#FECACA] bg-[#FEF2F2] px-[10px] text-[12px] font-medium text-[#DC2626] transition-colors hover:bg-[#FFE7E7]"
                @click="recusarAgendamento(item)"
              >
                <svg width="12" height="12" viewBox="0 0 12 12" fill="none" aria-hidden="true">
                  <path d="M3 3L9 9M9 3L3 9" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" />
                </svg>
                Recusar
              </button>
            </div>

            <span
              v-else
              class="mr-[8px] flex w-[112px] items-center justify-center gap-[6px] rounded-full border px-[8px] py-[4px] text-[12px]"
              :class="item.status === 'Confirmado'
                ? 'border-[#BDE9C9] bg-[#ECFDF3] text-[#3BAA62]'
                : 'border-[#FECACA] bg-[#FEF2F2] text-[#DC2626]'"
            >
              <span
                class="h-[6px] w-[6px] rounded-full"
                :class="item.status === 'Confirmado' ? 'bg-[#55B87A]' : 'bg-[#EF4444]'"
              ></span>
              {{ item.status }}
            </span>
          </div>

          <p
            v-if="secaoAgenda === 'Atendimentos do dia' && agendamentosFiltrados.length === 0"
            class="py-[30px] text-center text-[14px] text-texto-claro"
          >
            Nenhum atendimento encontrado para esta data.
          </p>
        </div>
      </article>

      <aside class="h-full">
        <form
          class="flex h-full flex-col overflow-hidden rounded-[16px] border border-borda bg-white shadow-[0_1px_2px_rgba(15,23,42,0.02)]"
          @submit.prevent="criarHorario(novoHorario)"
        >
          <header class="border-b border-borda px-[20px] py-[16px]">
            <h2 class="flex items-center text-[16px] font-bold">
              <span class="mr-[8px] flex h-[24px] w-[24px] items-center justify-center rounded-full bg-[#FFF2F3] text-[16px] text-materna">＋</span>
              Novo horário
            </h2>
          </header>

          <div class="flex flex-1 flex-col gap-[12px] p-[20px]">
            <div>
              <label class="mb-[4px] block text-[12px]">Data</label>
              <input v-model="novoHorario.data" type="text" class="h-[40px] w-full rounded-[7px] border border-borda px-[12px] text-[12px] outline-none focus:border-materna">
            </div>

            <div>
              <label class="mb-[4px] block text-[12px]">Etapa da jornada</label>
              <select v-model="novoHorario.jornada" class="h-[40px] w-full rounded-[7px] border border-borda bg-white px-[12px] text-[12px] outline-none focus:border-materna">
                <option value="">Selecione uma etapa</option>
                <option v-for="etapa in etapasDisponiveis" :key="etapa.id" :value="etapa.id">
                  {{ etapa.titulo }}
                </option>
              </select>
              <p v-if="!etapasDisponiveis.length" class="mt-1 text-[10px] text-amber-700">
                Cadastre pelo menos um horário existente ou crie uma jornada com etapas antes de agendar.
              </p>
            </div>

            <div>
              <label class="mb-[4px] block text-[12px]">Horário</label>
              <input v-model="novoHorario.horario" type="time" class="h-[40px] w-full rounded-[7px] border border-borda px-[12px] text-[12px] outline-none focus:border-materna">
            </div>

            <button type="submit" :disabled="salvandoHorario || !etapasDisponiveis.length" class="mt-[4px] h-[40px] w-full rounded-[7px] bg-materna text-[12px] font-bold text-white transition-colors hover:bg-[#C95B64] disabled:cursor-not-allowed disabled:opacity-50">
              {{ salvandoHorario ? 'Salvando...' : 'Criar horário' }}
            </button>
          </div>
        </form>
      </aside>
    </div>
  </main>
</template>