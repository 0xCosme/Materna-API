<script setup>
import CadastroCampanha from '@/components/campanha/CadastroCampanha.vue';
import CardCampanha from '@/components/campanha/CardCampanha.vue';
import { listarCampanha, deletarCampanha } from '@/services/campanhaService';
import { nextTick, onMounted, ref } from 'vue';

const campanha = ref([])
const erro = ref('')
const carregando = ref(false)
const mostrarCadastroCampanha = ref(false)
const cadastroRef = ref(null)

async function carregarCampanhas() {
    carregando.value = true
    erro.value = ''
    try {
        campanha.value = await listarCampanha()
    } catch (error) {
        console.error(error)
        erro.value = error.message || 'Não foi possível carregar as campanhas.'
    } finally {
        carregando.value = false
    }
}

onMounted(carregarCampanhas)

const campanhaSelecionada = ref(null)

async function editarCampanha(dadosCampanha) {
    campanhaSelecionada.value = dadosCampanha
    mostrarCadastroCampanha.value = true

    await nextTick()

    cadastroRef.value?.scrollIntoView({
        behavior: 'smooth',
        block: 'start'
    })
}

async function excluirCampanha(id) {
    try {
        await deletarCampanha(id)
        await carregarCampanhas()
    } catch (error) {
        console.error('Erro ao excluir campanha:', error)
        erro.value = error.message || 'Não foi possível excluir a campanha.'
    }
}

async function campanhaSalva() {
    mostrarCadastroCampanha.value = false
    campanhaSelecionada.value = null
    await carregarCampanhas()
}
</script>

<template>
    <main class="bg-[#F8FAFC] p-[30px] w-full min-h-full">
        <nav class="flex justify-between gap-[10px]"
            v-if="!mostrarCadastroCampanha">
            <span class="text-[16px] text-texto-claro">Divulgue campanhas de incentivo à doação para as doadoras no aplicativo.</span>
            
            <button 
            @click="
                campanhaSelecionada = null;
                mostrarCadastroCampanha = true
            "
            class="group bg-materna px-[16px] py-[8px] flex justify-center items-center rounded-[8px] gap-[8px] hover:bg-pink-50 hover:text-slate-600 transition-colors">
                <img class="h-[16px] w-[14px] transition-all group-hover:brightness-0 group-hover:opacity-60" src="@/assets/campanha/+.svg" alt="Icon de +">
                <p class="text-white group-hover:text-slate-600 font-medium text-[14px]">Nova campanha</p>
            </button>
        </nav>

        <Transition 
        enter-active-class="transition-all duration-300 ease-out"
        enter-from-class="opacity-0 -translate-y-2"
        enter-to-class="opacity-100 translate-y-0"
        >
            <div ref="cadastroRef">
            <CadastroCampanha
                v-if="mostrarCadastroCampanha"
                :campanha-edicao="campanhaSelecionada"
                @fechar="mostrarCadastroCampanha = false"
                @salva="campanhaSalva"
            />
            </div>

        </Transition>

        <div class="flex flex-wrap gap-[25px] mt-[30px]">
            <CardCampanha 
            v-for="itensCampanha in campanha"
            :key="itensCampanha.id"
            :campanha="itensCampanha"
            @deletar="excluirCampanha"
            @editar="editarCampanha"/>
            <p v-if="carregando" class="w-full py-8 text-center text-sm text-slate-500">Carregando campanhas...</p>
            <p v-else-if="erro" class="w-full rounded-lg border border-red-200 bg-red-50 p-4 text-sm text-red-700" role="alert">{{ erro }}</p>
            <p v-else-if="!campanha.length && !mostrarCadastroCampanha" class="w-full py-8 text-center text-sm text-slate-500">Nenhuma campanha cadastrada.</p>
        </div>
    </main>
</template>