
<script setup>
import { cadastro } from '@/stores/cadastroInstituicaoStores'
import { ref } from 'vue'

const processo = ref(true)
const etapaAtual = ref(3)

const etapa = [
    'Instituição',
    'Responsável',
    'Local e Horário',
    'Acesso'
]

const tipoColeta = ref('domicilio')

const dias = ref([
    { nome: 'Segunda-feira', ativo: true, inicio: '08:00', fim: '17:00' },
    { nome: 'Terça-feira', ativo: true, inicio: '08:00', fim: '17:00' },
    { nome: 'Quarta-feira', ativo: true, inicio: '08:00', fim: '17:00' },
    { nome: 'Quinta-feira', ativo: true, inicio: '08:00', fim: '17:00' },
    { nome: 'Sexta-feira', ativo: true, inicio: '08:00', fim: '17:00' },
    { nome: 'Sábado', ativo: false, inicio: '', fim: '' },
    { nome: 'Domingo', ativo: false, inicio: '', fim: '' }
])

function replicarHorario() {
    const inicio = dias.value[0].inicio
    const fim = dias.value[0].fim

    dias.value.slice(1, 5).forEach(dia => {
        dia.ativo = true
        dia.inicio = inicio
        dia.fim = fim
    })
}

function formatarCEP(valor) {
    return valor
        .replace(/\D/g, '')
        .slice(0, 8)
        .replace(/(\d{5})(\d)/, '$1-$2')
}

function salvarHorarios() {
    cadastro.id_coleta = tipoColeta.value === 'domicilio' ? 1 : 2

    cadastro.horarios = dias.value.map((dia, index) => ({
        dia: index + 1,
        abre: dia.ativo ? dia.inicio : '00:00',
        fecha: dia.ativo ? dia.fim : '00:00'
    }))
}
</script>

<template>
    <div class="w-full min-w-0 px-4 py-6 sm:px-6 lg:px-10 xl:px-14">

        <!-- Cabeçalho -->
        <div class="mb-7 w-full">

            <div class="flex w-full items-center justify-between gap-3">

                <div class="flex h-8 items-center rounded-lg bg-[#F5E6E9] px-4">
                    <span class="text-xs font-bold text-[#DE6B72] whitespace-nowrap">
                        ETAPA 3 DE 4
                    </span>
                </div>

                <span class="text-[10px] sm:text-xs text-[#94A3B8] text-right">
                    Endereço e Funcionamento
                </span>

            </div>

            <h1 class="mt-4 text-2xl sm:text-[28px] font-bold text-black">
                Criar conta institucional
            </h1>

            <p class="mt-1 text-sm text-gray-600">
                Defina a localização física do posto de coleta/banco e os horários de atendimento.
            </p>

        </div>

        <!-- Indicador de etapas -->
        <div v-if="processo" class="mb-8 w-full">

            <div class="flex w-full">

                <div
                    v-for="(item, index) in etapa"
                    :key="index"
                    class="flex flex-1 min-w-0 flex-col items-center"
                >

                    <div class="flex w-full items-center">

                        <div
                            class="h-px flex-1"
                            :class="index === 0 ? 'bg-transparent' : 'bg-gray-300'"
                        ></div>

                        <div
                            class="relative z-10 flex h-7 w-7 sm:h-8 sm:w-8 shrink-0 items-center justify-center rounded-full text-xs"
                            :class="index + 1 <= etapaAtual
                                ? 'bg-[#DE6B72] text-white'
                                : 'border border-gray-300 bg-white text-gray-400'"
                        >
                            {{ index + 1 }}
                        </div>

                        <div
                            class="h-px flex-1"
                            :class="index === 3 ? 'bg-transparent' : 'bg-gray-300'"
                        ></div>

                    </div>

                    <p class="mt-2 text-center text-[9px] sm:text-xs font-bold text-[#DE6B72]">
                        {{ item }}
                    </p>

                </div>

            </div>

        </div>

        <!-- Informações do endereço -->
        <div class="mb-4">

            <h2 class="text-sm font-bold text-black">
                3. Endereço da Instituição
            </h2>

            <p class="text-xs text-[#64748B]">
                Local onde as doadoras e receptoras encontram o banco ou posto de coleta.
            </p>

        </div>

        <!-- CEP e Logradouro -->
        <div class="mb-5 grid grid-cols-1 sm:grid-cols-2 gap-4">

            <div class="flex min-w-0 flex-col gap-1">

                <label class="text-xs font-medium text-gray-700">
                    CEP
                </label>

                <input
                    v-model="cadastro.cep"
                    type="text"
                    @input="cadastro.cep = formatarCEP($event.target.value)"
                    placeholder="01310-100"
                    maxlength="9"
                    class="h-[45px] w-full rounded-md border border-gray-300 bg-white px-3 text-sm text-gray-700 outline-none focus:border-[#DE6B72]"
                >

            </div>

            <div class="flex min-w-0 flex-col gap-1">

                <label class="text-xs font-medium text-gray-700">
                    Logradouro
                </label>

                <input
                    v-model="cadastro.logradouro"
                    type="text"
                    placeholder="Ex: Av. Paulista"
                    class="h-[45px] w-full rounded-md border border-gray-300 bg-white px-3 text-sm text-gray-700 outline-none focus:border-[#DE6B72]"
                >

            </div>

        </div>

        <!-- Número e Complemento -->
        <div class="mb-5 grid grid-cols-1 sm:grid-cols-2 gap-4">

            <div class="flex min-w-0 flex-col gap-1">

                <label class="text-xs font-medium text-gray-700">
                    Número
                </label>

                <input
                    v-model="cadastro.numero"
                    type="number"
                    placeholder="1000"
                    class="h-[45px] w-full rounded-md border border-gray-300 bg-white px-3 text-sm text-gray-700 outline-none focus:border-[#DE6B72]"
                >

            </div>

            <div class="flex min-w-0 flex-col gap-1">

                <label class="text-xs font-medium text-gray-700">
                    Complemento
                </label>

                <input
                    v-model="cadastro.complemento"
                    type="text"
                    placeholder="Ex: Bloco B, 3º andar"
                    class="h-[45px] w-full rounded-md border border-gray-300 bg-white px-3 text-sm text-gray-700 outline-none focus:border-[#DE6B72]"
                >

            </div>

        </div>

        <!-- Bairro, Cidade e UF -->
        <div class="mb-5 grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-[1fr_1fr_100px] gap-4">

            <div class="flex min-w-0 flex-col gap-1">

                <label class="text-xs font-medium text-gray-700">
                    Bairro
                </label>

                <input
                    v-model="cadastro.bairro"
                    type="text"
                    placeholder="Bela Vista"
                    class="h-[45px] w-full rounded-md border border-gray-300 bg-white px-3 text-sm text-gray-700 outline-none focus:border-[#DE6B72]"
                >

            </div>

            <div class="flex min-w-0 flex-col gap-1">

                <label class="text-xs font-medium text-gray-700">
                    Cidade
                </label>

                <input
                    v-model="cadastro.cidade"
                    type="text"
                    placeholder="São Paulo"
                    class="h-[45px] w-full rounded-md border border-gray-300 bg-white px-3 text-sm text-gray-700 outline-none focus:border-[#DE6B72]"
                >

            </div>

            <div class="flex min-w-0 flex-col gap-1">

                <label class="text-xs font-medium text-gray-700">
                    UF
                </label>

                <input
                    v-model="cadastro.sigla_estado"
                    type="text"
                    maxlength="2"
                    placeholder="SP"
                    class="h-[45px] w-full rounded-md border border-gray-300 bg-white px-3 text-sm text-gray-700 text-center outline-none focus:border-[#DE6B72]"
                >

            </div>

        </div>

        <div class="my-6 h-px w-full bg-gray-200"></div>

        <!-- Tipo de coleta -->
        <div class="mb-4">

            <h2 class="text-sm font-semibold text-black">
                Coleta em domicílio
            </h2>

            <p class="text-xs text-[#64748B]">
                Indique se a unidade oferece o serviço de busca domiciliar para as mães doadoras cadastradas.
            </p>

        </div>

        <!-- Opções de coleta -->
        <div class="grid grid-cols-1 md:grid-cols-2 gap-4">

            <!-- Coleta domiciliar -->
            <div
                @click="tipoColeta = 'domicilio'"
                :class="tipoColeta === 'domicilio'
                    ? 'border-[#DE6B72] bg-[#FBF0F1]'
                    : 'border-gray-200 bg-white'"
                class="min-w-0 min-h-[90px] rounded-xl border-2 p-3 cursor-pointer"
            >

                <div class="flex items-start justify-between gap-3">

                    <h2 class="text-xs font-semibold text-gray-800">
                        Realiza coleta em casa / domicílio
                    </h2>

                    <div
                        class="flex h-6 w-6 shrink-0 items-center justify-center rounded-md border-2"
                        :class="tipoColeta === 'domicilio'
                            ? 'bg-[#DE6B72] border-[#DE6B72]'
                            : 'bg-white border-gray-300'"
                    >
                        <img
                            v-if="tipoColeta === 'domicilio'"
                            src="/src/assets/InformacaoEndereco/Correto.svg"
                            alt="Selecionado"
                            class="h-4 w-4 object-contain"
                        >
                    </div>

                </div>

                <p class="mt-2 text-[11px] text-gray-600">
                    A equipe da instituição busca o leite humano na residência da doadora.
                </p>

            </div>

            <!-- Coleta no banco -->
            <div
                @click="tipoColeta = 'banco'"
                :class="tipoColeta === 'banco'
                    ? 'border-[#DE6B72] bg-[#FBF0F1]'
                    : 'border-gray-200 bg-white'"
                class="min-w-0 min-h-[90px] rounded-xl border-2 p-3 cursor-pointer"
            >

                <div class="flex items-start justify-between gap-3">

                    <h2 class="text-xs font-semibold text-gray-800">
                        Coleta no banco de leite
                    </h2>

                    <div
                        class="flex h-6 w-6 shrink-0 items-center justify-center rounded-md border-2"
                        :class="tipoColeta === 'banco'
                            ? 'bg-[#DE6B72] border-[#DE6B72]'
                            : 'bg-white border-gray-300'"
                    >
                        <img
                            v-if="tipoColeta === 'banco'"
                            src="/src/assets/InformacaoEndereco/Correto.svg"
                            alt="Selecionado"
                            class="h-4 w-4 object-contain"
                        >
                    </div>

                </div>

                <p class="mt-2 text-[11px] text-gray-600">
                    Recebimento de doações apenas presencialmente na unidade física.
                </p>

            </div>

        </div>

        <div class="my-6 h-px w-full bg-gray-200"></div>

        <!-- Horários de funcionamento -->
        <div class="w-full min-w-0">

            <!-- Cabeçalho -->
            <div class="mb-2 flex flex-col sm:flex-row sm:items-center sm:justify-between gap-2">

                <h2 class="text-xs font-bold tracking-wide text-gray-700">
                    HORÁRIO DE FUNCIONAMENTO POR DIA
                </h2>

                <button
                    type="button"
                    @click="replicarHorario"
                    class="text-left sm:text-right text-xs font-medium text-[#DE6B72] hover:underline"
                >
                    Replicar horário de segunda para dias úteis
                </button>

            </div>

            <p class="mb-4 text-xs text-gray-500">
                Defina os dias e intervalos em que a unidade estará aberta para triagem e coleta de leite humano.
            </p>

            <!-- Lista dos dias -->
            <div class="w-full overflow-hidden rounded-xl border border-gray-200 shadow-sm">

                <div
                    v-for="(dia, index) in dias"
                    :key="dia.nome"
                    class="flex flex-col sm:flex-row sm:items-center sm:justify-between gap-3 border-b border-gray-200 px-3 sm:px-5 py-4 last:border-b-0"
                >

                    <!-- Dia e seleção -->
                    <div class="flex items-center gap-3">

                        <button
                            type="button"
                            @click="dia.ativo = !dia.ativo"
                            :aria-pressed="dia.ativo"
                            class="flex h-6 w-6 shrink-0 items-center justify-center rounded-md border-2"
                            :class="dia.ativo
                                ? 'bg-[#DE6B72] border-[#DE6B72]'
                                : 'bg-white border-gray-300'"
                        >

                            <img
                                v-if="dia.ativo"
                                src="/src/assets/InformacaoEndereco/Correto.svg"
                                alt="Selecionado"
                                class="h-4 w-4 object-contain"
                            >

                        </button>

                        <span class="text-xs font-semibold text-gray-700">
                            {{ dia.nome }}
                        </span>

                    </div>

                    <!-- Horários -->
                    <div class="flex flex-wrap items-center gap-2 sm:gap-3">

                        <span
                            v-if="!dia.ativo"
                            class="rounded-md bg-gray-100 px-3 py-2 text-[11px] text-gray-500"
                        >
                            Fechado
                        </span>

                        <span
                            v-else
                            class="text-xs text-gray-400"
                        >
                            Das
                        </span>

                        <!-- Horário inicial -->
                        <input
                            type="time"
                            v-model="dia.inicio"
                            :disabled="!dia.ativo"
                            class="h-10 w-[105px] sm:w-[115px] rounded-lg border border-gray-200 px-2 sm:px-3 text-xs text-gray-700 shadow-sm outline-none focus:border-[#DE6B72] disabled:bg-gray-50 disabled:text-gray-300"
                        >

                        <span class="text-xs text-gray-400">
                            às
                        </span>

                        <!-- Horário final -->
                        <input
                            type="time"
                            v-model="dia.fim"
                            :disabled="!dia.ativo"
                            class="h-10 w-[105px] sm:w-[115px] rounded-lg border border-gray-200 px-2 sm:px-3 text-xs text-gray-700 shadow-sm outline-none focus:border-[#DE6B72] disabled:bg-gray-50 disabled:text-gray-300"
                        >

                    </div>

                </div>

            </div>

        </div>

        <!-- Linha -->
        <div class="my-7 h-px w-full bg-gray-200"></div>

        <!-- Botões -->
        <div class="flex flex-col-reverse sm:flex-row sm:items-center sm:justify-between gap-3">

            <!-- Voltar -->
            <RouterLink
                to="/cadastro/responsavel"
                class="flex h-12 w-full sm:w-32 items-center justify-center gap-3 rounded-md border border-gray-300 bg-white text-sm font-medium text-black transition hover:bg-gray-50"
            >

                <img
                    src="/src/assets/InformacoesResponsavel/voltar.svg"
                    alt=""
                    class="h-4 w-4 object-contain"
                >

                Voltar

            </RouterLink>

            <!-- Avançar -->
            <RouterLink
                to="/cadastro/finalizado"
                @click="salvarHorarios"
                class="flex h-12 w-full sm:w-32 items-center justify-center gap-3 rounded-md bg-[#DE6B72] text-sm font-medium text-white transition hover:opacity-80"
            >

                Avançar

                <img
                    src="/src/assets/cadastro/Seta2.svg"
                    alt=""
                    class="h-3 w-4 object-contain"
                >

            </RouterLink>

        </div>

        <!-- Linha inferior -->
        <div class="my-7 h-px w-full bg-gray-100"></div>

        <!-- Login -->
        <div class="mb-5 flex flex-wrap items-center justify-center gap-1">

            <p class="text-xs text-black/60 sm:text-sm">
                Já possui uma conta institucional?
            </p>

            <a
                href="#"
                class="text-sm font-semibold text-[#DE6B72] hover:underline"
            >
                Entrar
            </a>

        </div>

    </div>
</template>
