<script setup>
import { computed } from 'vue'

// const totalSemanaAtual = 3
// const totalSemanaAnterior = 0

const props = defineProps({
    agendamentos: {
        type: Array,
        default: () => []
    },
    totalSemanaAtual: {
        type: Number,
        default: 0
    },
    totalSemanaAnterior: {
        type: Number,
        default: 0
    }
})

const dadosValidos = computed(() => {
  return (
    Number.isFinite(props.totalSemanaAtual) &&
    Number.isFinite(props.totalSemanaAnterior) &&
    props.totalSemanaAtual >= 0 &&
    props.totalSemanaAnterior >= 0
  )
})

const percentualDaSemana = computed(() =>{

    if (!dadosValidos.value) {
    return null
  }

    if (props.totalSemanaAnterior === 0) return null

    let envioPercentual = ((props.totalSemanaAtual- props.totalSemanaAnterior)/props.totalSemanaAnterior)*100
    return envioPercentual
})

const textoPercentual = computed(() => {
    if(percentualDaSemana.value === null)
        return 'Sem dados da semana anterior'
    else if(percentualDaSemana.value > 0)
        return  `↗ +${percentualDaSemana.value.toFixed(0)}% vs. semana anterior`
    else if(percentualDaSemana.value < 0)
        return  `↘ ${percentualDaSemana.value.toFixed(0)}% vs. semana anterior`
    else 
        return '→ 0% vs. semana anterior'
})

const corPeloPercentual = computed(() => {
    if(percentualDaSemana.value === null)
        return 'text-gray-400'
    else if(percentualDaSemana.value >0)
        return 'text-[#57BA6A]'
    else if(percentualDaSemana.value <0)
        return 'text-materna'
    else
        return 'text-gray-400'
})

// const agendamento = [
//     {dia: 'Seg',quantidade: 5},
//     {dia: 'Ter',quantidade: 1},
//     {dia: 'Qua',quantidade: 5},
//     {dia: 'Qui',quantidade: 7},
//     {dia: 'Sex',quantidade: 6},
//     {dia: 'Sáb',quantidade: 4},
// ]

const maiorQuantidade = computed(() => {
    const quantidades = props.agendamentos.map(item => Number(item.quantidade) || 0)

    return Math.max(1, ...quantidades)
})

</script>

<template>
    <div class="w-full min-h-[352px] rounded-[16px] bg-white p-[24px] border border-gray-200">
        <h3 class="text-[18px] font-bold">Agendamentos da semana</h3>

        <div
        v-if="dadosValidos && totalSemanaAnterior === 0"
        class="mt-2 rounded-lg bg-pink-50 px-3 py-2 text-[13px] text-slate-600">
            Aguarde uma semana para comparar os agendamentos e calcular o percentual em relação à semana anterior.
        </div>

        <p v-else class="text-[14px]" :class="corPeloPercentual">{{textoPercentual}}</p>
        <div class="h-[220px] flex flex-row gap-[8px]">
            <div v-for="itemAgendamento in agendamentos" :key="itemAgendamento.dia"
            class=" flex-1 h-full flex flex-col items-center justify-end">
                <div class="w-full max-w-[90px] bg-materna rounded-tl-[2px] rounded-tr-[2px]" 
                :style="{
                height: `${(itemAgendamento.quantidade / maiorQuantidade) * 100}%`
                }">
                </div>
                
            </div>
        </div>
       <hr class="my-4 border-1 border-gray-100 ">

        <div class="flex flex-row gap-[8px] mt-3">
            <div
                v-for="itemAgendamento in agendamentos"
                :key="itemAgendamento.dia"
                class="flex-1 text-center"
            >
                <span class="text-texto-claro">{{ itemAgendamento.dia }}</span>
            </div>
        </div>
    </div>
</template>