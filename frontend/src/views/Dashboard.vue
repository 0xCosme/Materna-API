<script setup>
import { computed, onMounted, ref } from 'vue'
import AgendaHoje from '@/components/dashboard/AgendaHoje.vue'
import AgendamentoSemanal from '@/components/dashboard/AgendamentoSemanal.vue'
import CardIndicador from '@/components/dashboard/CardIndicador.vue'
import DoadorasJornada from '@/components/dashboard/DoadorasJornada.vue'
import { carregarDashboard } from '@/services/dashboardService'

defineOptions({ name: 'DashboardView' })

const carregando = ref(true)
const erro = ref('')
const dados = ref({
    instituicao: null,
    cards: {
        agendamentosHoje: 0,
        confirmados: 0,
        pendentes: 0,
        cancelados: 0
    },
    semana: [],
    totalSemanaAtual: 0,
    totalSemanaAnterior: 0,
    agendaHoje: [],
    doadoras: []
})

const hoje = new Date()
const horaAtual = hoje.getHours()

let saudacao = ''

if (horaAtual < 12) {
    saudacao = 'Bom Dia,'
} else if (horaAtual < 18) {
    saudacao = 'Boa Tarde,'
} else {
    saudacao = 'Boa Noite,'
}

const diaSemana = hoje.toLocaleDateString('pt-BR', {
    weekday: 'long'
})

const diaSemanaFormatado = diaSemana.charAt(0).toUpperCase() + diaSemana.slice(1)
const dia = hoje.toLocaleDateString('pt-BR', {
    day: 'numeric'
})

const mes = hoje.toLocaleDateString('pt-BR', {
    month: 'long'
})

const ano = hoje.getFullYear()

const nomeInstituicao = computed(() => dados.value.instituicao?.nome ?? 'Banco de Leite')

async function carregar() {
    carregando.value = true
    erro.value = ''

    try {
        dados.value = await carregarDashboard(hoje)

        if (dados.value.erroAgenda) {
            erro.value = dados.value.erroAgenda.status === 401
                ? 'Sua sessão expirou. Faça login novamente para carregar o dashboard.'
                : 'Não foi possível carregar os agendamentos. Tente novamente.'
        }
    } catch (error) {
        console.error('Erro ao carregar o dashboard:', error)
        erro.value = 'Não foi possível carregar o dashboard.'
    } finally {
        carregando.value = false
    }
}

onMounted(carregar)
</script>

<template>
<main class="w-full bg-[#F8FAFC] p-[30px] ">
    <nav class="mb-[30px]">
        <p class="text-texto-claro text-[14px]">{{ diaSemanaFormatado }}, {{ dia }} de {{ mes }} de {{ ano }}</p>
        <h2>{{ saudacao }} {{ nomeInstituicao }}</h2>
    </nav>

    <div v-if="carregando" class="w-full rounded-[16px] bg-white border border-gray-200 p-[24px] text-texto-claro">
        Carregando dashboard...
    </div>

    <template v-else>
        <div
            v-if="erro"
            class="mb-[24px] flex items-center justify-between gap-4 rounded-[12px] border border-amber-200 bg-amber-50 px-[16px] py-[12px] text-[14px] text-amber-700"
        >
            <span>{{ erro }}</span>
            <button
                type="button"
                class="font-semibold text-amber-800 underline hover:no-underline"
                @click="carregar"
            >
                Tentar novamente
            </button>
        </div>

        <CardIndicador
            :agendamentos-hoje="dados.cards.agendamentosHoje"
            :confirmados="dados.cards.confirmados"
            :pendentes="dados.cards.pendentes"
            :cancelados="dados.cards.cancelados"
        />

        <div class="flex justify-between flex-row items-stretch gap-6 w-full mt-[30px]">
            <div class="flex-1 min-w-0">
                <AgendamentoSemanal
                    :agendamentos="dados.semana"
                    :total-semana-atual="dados.totalSemanaAtual"
                    :total-semana-anterior="dados.totalSemanaAnterior"
                />
            </div>

            <div class="w-[30%] max-w-[350px] min-w-[230px] min-h-0 flex">
                <DoadorasJornada
                    :doadoras="dados.doadoras"
                    :total="dados.doadoras.length"
                />
            </div>
        </div>

        <div class="mt-[30px]">
            <AgendaHoje :agendamentos="dados.agendaHoje" />
        </div>
    </template>
</main>
</template>
