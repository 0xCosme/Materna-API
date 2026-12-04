<script setup>
import { computed } from 'vue';

    // const jornadaDoadoras =[
    //     {nome:"Maria Silva",progresso: 80},
    //     {nome:"Ana Souza",progresso: 40},
    //     {nome:"Carla Nunes",progresso: 100},
    //     {nome:"João Ribeiro",progresso: 20}
    // ]

    // function validarPorcentagem(progresso){
    //     if(!Number.isFinite(progresso))
    //         return 'Erro'
    //     else if(progresso <0)
    //         return 0
    //     else if(progresso >100)
    //         return 100
    //     else
    //         return progresso
    // }

    const props = defineProps({
        doadoras:{
            type: Array,
            default:() => []
        },
        total:{
            type:Number,
            default:0
        }
    })

    const doadorasVisiveis = computed(() => props.doadoras.slice(0, 4))

    function validarPorcentagem(progresso) {
        if (!Number.isFinite(progresso))
            return 0
        else if (progresso < 0)
            return 0
        else if (progresso > 100)
            return 100
        else
            return progresso
    }
</script>

<template>
    <div class="w-full flex flex-col justify-around min-h-[352px] box-border rounded-[16px] bg-white p-[24px] border border-gray-200">
       <h3 class="text-[18px] font-bold mb-[5px]">Doadoras em jornada</h3>
       <div v-if="total < 1" class="flex items-center gap-[8px]">
            <p class="text-[30px] font-bold">{{ total}}</p>
            <span class="text-[12px] text-texto-claro">Doadoras em acompanhamento</span>
        </div>

        <p v-if="total === 0" class="text-[14px] text-texto-claro">
            Nenhuma doadora em jornada no momento.
        </p>

        <div v-for="doadora in doadorasVisiveis" :key="doadora.id" class="pb-[16px]">
            <div class="flex justify-between pb-[6px] text-[14px]">
                <p>{{ doadora.nome }}</p>
                <span class="text-texto-claro">{{validarPorcentagem(doadora.progresso) }}%</span>
            </div>

            <div class="w-full h-[6px] bg-[#E2E8F0] rounded-full ">
                <div class="h-full bg-[#D96572] rounded-full"
                    :style="{width: `${validarPorcentagem(doadora.progresso)}%`}"></div>
            </div>
        </div>

        <p v-if="total > doadorasVisiveis.length" class="text-[12px] text-texto-claro pb-[8px]">
            +{{ total - doadorasVisiveis.length }} doadora(s) em jornada
        </p>

        <RouterLink
            to="doadora"
            class="text-materna hover:underline">
                Ver todas ↗
        </RouterLink>
    </div>
</template>
