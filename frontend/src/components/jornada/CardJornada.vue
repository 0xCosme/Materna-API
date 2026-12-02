<script setup>
import { ref } from 'vue'
import { atualizarStatusJornada } from '@/services/jornadaService'
const props = defineProps({
    jornada: {
        type: Object,
        required: true
    }
})

const ficaAtivo = ref(Number(props.jornada.is_ativo) === 1)
const erro = ref('')
const alterando = ref(false)

async function alterarStatus() {
    if (alterando.value) return
    const statusAnterior = ficaAtivo.value
    const novoStatus = !statusAnterior
    ficaAtivo.value = novoStatus
    alterando.value = true
    erro.value = ''

    try {
        const resposta = await atualizarStatusJornada(props.jornada.id, novoStatus)
        if (!resposta || !resposta.status) {
            throw new Error('Não foi possível atualizar a jornada.')
        }
    } catch (error) {
        ficaAtivo.value = statusAnterior
        erro.value = error.message || 'Não foi possível atualizar o status.'
    } finally {
        alterando.value = false
    }
}
</script>

<template>
    <article 
    class="w-full max-w-[491px] h-[502px] flex flex-col bg-[#FFFFFF] border-2 border-borda rounded-[12px] p-[24px]">
        <nav class="flex flex-row justify-between mb-[16px] bg-blac">
            <div>
                <h2 class="text-[18px] font-bold">{{ jornada.nome }}</h2>
                <span class="text-[14px] font-regular">{{ jornada.descricao }}</span>
            </div>
            <div>
                <div class="flex flex-col items-end gap-2">
                    <span class="h-[26px] flex items-center justify-center gap-[6px] py-[4px] px-[10px] rounded-full"
                    :class="ficaAtivo
                    ? 'bg-materna/10 text-materna border border-materna'
                    : 'bg-[#ECEEEF] text-[#404849] border-2 border-[#C1C7C8]'">

                        <span
                            class="w-[6px] h-[6px] rounded-full shrink-0"
                            :class="ficaAtivo
                                ? 'bg-materna'
                                : 'bg-[#C1C7C8]'"
                        ></span>
                        {{ ficaAtivo ? 'Ativa' : 'Inativa' }}
                    </span>

                    <button
                    type="button"
                    role="switch"
                    :aria-checked="ficaAtivo"
                    :disabled="alterando"
                    @click="alterarStatus"
                    class="w-[42px] h-[23px] rounded-full flex items-center px-[3px] transition-colors disabled:cursor-wait disabled:opacity-60"
                    :class="ficaAtivo ? 'bg-materna' : 'bg-[#D1D5DB]'">
                        <span
                        class="w-[17px] h-[17px] rounded-full bg-white transition-transform"
                        :class="ficaAtivo ? 'translate-x-[19px]' : 'translate-x-0'"
                        ></span>
                    </button>
                </div>
            </div>
        </nav>

        <p v-if="erro" class="mb-3 rounded-md bg-red-50 px-3 py-2 text-xs text-red-700" role="alert">
            {{ erro }}
        </p>

        <main class="flex flex-col gap-[24px] min-h-0 overflow-y-auto">
            <div
            v-for="etapas in jornada.etapas ?? []"
            :key="etapas.id"
            class="flex flex-row items-center gap-[16px]">
                <div class="w-[32px] h-[32px] shrink-0 bg-[#FEF2F2] flex justify-center items-center rounded-full">
                    <img class="w-[15px]" src="@/assets/jornada/bandeira.svg" alt="Um icon que representa os arquivos">
                </div>
                <div class="flex flex-col">
                    <span class="text-[14px] font-medium">{{ etapas.titulo }}</span>
                    <p class="text-[12px] text-[#6F797A]">{{ etapas.descricao }}</p>
                </div>
            </div>
            <p v-if="!jornada.etapas?.length" class="text-sm text-slate-500">
                Os detalhes das etapas não foram retornados pela API.
            </p>
        </main>
    </article>
</template>