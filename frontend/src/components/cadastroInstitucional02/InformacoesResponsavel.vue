
<script setup>
import { cadastro } from '@/stores/cadastroInstituicaoStores';
import { ref } from 'vue';

const processo = ref(true)
const etapaAtual = ref(2)

const etapas = [
    'Instituição',
    'Responsável',
    'Local e Horário',
    'Acesso'
]

// Formatar CPF
function formatarCPF(valor) {
    return valor
        .replace(/\D/g, '')
        .slice(0, 11)
        .replace(/(\d{3})(\d)/, '$1.$2')
        .replace(/(\d{3})(\d)/, '$1.$2')
        .replace(/(\d{3})(\d{1,2})$/, '$1-$2')
}

// Formatar data de nascimento
function formatarData(valor) {
    return valor
        .replace(/\D/g, '')
        .slice(0, 8)
        .replace(/(\d{2})(\d)/, '$1/$2')
        .replace(/(\d{2})(\d)/, '$1/$2')
}
</script>

<template>

    <div class="w-full min-w-0">

        <!-- Cabeçalho -->
        <div class="mb-7 w-full text-left
        px-5 sm:px-8 lg:px-16 xl:px-28">

            <div class="w-full flex items-center justify-between">

                <!-- Etapa -->
                <div
                    class="h-8 w-[102px] rounded-lg flex items-center
                    justify-center mt-8 lg:mt-24"
                    style="background-color:#F5E6E9;"
                >
                    <span
                        class="font-bold text-[12px]"
                        style="color: #DE6B72;"
                    >
                        ETAPA 2 DE 4
                    </span>
                </div>

                <!-- Dados -->
                <span class="text-[10px] sm:text-[12px]
                text-[#94A3B8] mt-8 lg:mt-20">
                    Dados da Instituição
                </span>

            </div>

            <h1 class="text-[24px] sm:text-[28px] lg:text-[2rem]
            font-bold text-black mt-2">
                Criar conta institucional
            </h1>

            <p class="text-sm text-gray-600 text-[14px] mb-9">
                Preencha os dados do responsável legal ou técnico pela unidade.
            </p>

        </div>

        <!-- Indicador de etapas -->
        <div
            v-if="processo"
            class="mb-8 flex w-full max-w-[960px]
            px-5 sm:px-8 lg:px-16 xl:px-28"
        >

            <div
                v-for="(etapa, index) in etapas"
                :key="index"
                class="flex flex-1 flex-col items-center min-w-0"
            >

                <div class="flex w-full items-center">

                    <!-- Linha esquerda -->
                    <div
                        class="h-[1px] flex-1"
                        :class="index === 0
                            ? 'bg-transparent'
                            : 'bg-gray-300'"
                    ></div>

                    <!-- Número -->
                    <div
                        class="relative z-10 shrink-0 flex
                        h-7 w-7 sm:h-8 sm:w-8 items-center
                        justify-center rounded-full text-xs"
                        :class="index + 1 <= etapaAtual
                            ? 'bg-[#DE6B72] text-white'
                            : 'border border-gray-300 bg-white text-gray-400'"
                    >
                        {{ index + 1 }}
                    </div>

                    <!-- Linha direita -->
                    <div
                        class="h-[1px] flex-1"
                        :class="index === 3
                            ? 'bg-transparent'
                            : 'bg-gray-300'"
                    ></div>

                </div>

                <!-- Nome da etapa -->
                <p class="mt-2 whitespace-nowrap
                text-[9px] sm:text-[12px]
                text-[#DE6B72] font-bold mb-2">
                    {{ etapa }}
                </p>

            </div>

        </div>

        <!-- Informações do responsável -->
        <div class="w-full items-center
        px-5 sm:px-8 lg:px-16 xl:px-28 mb-4">

            <h1 class="text-[14px] font-bold text-black">
                2. Informações do Responsável
            </h1>

            <p class="text-[12px] text-[#64748B]">
                Dados da pessoa física gestora ou técnica responsável pela conta da unidade.
            </p>

        </div>

        <!-- Nome completo -->
        <div class="w-full min-w-0 text-left
        px-5 sm:px-8 lg:px-16 xl:px-28 mb-4">

            <div class="flex flex-col gap-1">

                <label class="text-[14px] font-medium text-gray-700">
                    Nome completo do responsável
                </label>

                <input
                    v-model="cadastro.funcionario.nome"
                    type="text"
                    placeholder="Ex: Dra. Mariana Vasconcelos Silva"
                    class="h-[47px] w-full rounded-md border border-gray-300
                    bg-white px-3 text-[14px] text-gray-700
                    outline-none focus:border-[#D1D5DB]"
                >

            </div>

        </div>

        <!-- CPF e Data de Nascimento -->
        <div class="grid grid-cols-1 sm:grid-cols-2 gap-4
        w-full px-5 sm:px-8 lg:px-16 xl:px-28">

            <!-- CPF -->
            <div class="w-full text-left mb-4">

                <div class="flex flex-col gap-1">

                    <label class="text-[14px] font-medium text-gray-700">
                        CPF
                    </label>

                    <input
                        :value="cadastro.funcionario.cpf"
                        @input="cadastro.funcionario.cpf = formatarCPF($event.target.value)"
                        type="text"
                        maxlength="14"
                        placeholder="000.000.000-00"
                        class="h-[47px] w-full rounded-md border border-gray-300
                        bg-white px-3 text-[14px] text-gray-700
                        outline-none focus:border-[#D1D5DB]"
                    >

                </div>

            </div>

            <!-- Data de Nascimento -->
            <div class="w-full text-left mb-4">

                <div class="flex flex-col gap-1">

                    <label class="text-[14px] font-medium text-gray-700">
                        Data de Nascimento
                    </label>

                    <input
                        v-model="cadastro.funcionario.data_nascimento"
                        type="text"
                        @input="cadastro.funcionario.data_nascimento = formatarData($event.target.value)"
                        maxlength="10"
                        placeholder="DD/MM/AAAA"
                        required
                        class="h-[47px] w-full rounded-md border border-gray-300
                        bg-white px-3 text-[14px] text-gray-700
                        outline-none focus:border-[#D1D5DB]"
                    >

                </div>

            </div>

        </div>

        <!-- Telefone -->
        <div class="w-full space-y-4
        px-5 sm:px-8 lg:px-16 xl:px-28 mb-4">

            <div class="flex flex-col gap-1">

                <label class="text-[14px] font-medium text-gray-700">
                    Telefone / WhatsApp
                </label>

                <input
                    v-model="cadastro.funcionario.telefone"
                    type="text"
                    placeholder="(11) 98765-4321"
                    maxlength="15"
                    class="h-[47px] w-full rounded-md border border-gray-300
                    bg-white px-3 text-[14px] text-gray-700
                    outline-none focus:border-[#D1D5DB]"
                >

            </div>

        </div>

        <!-- E-mail -->
        <div class="w-full space-y-4
        px-5 sm:px-8 lg:px-16 xl:px-28 mb-4">

            <div class="flex flex-col gap-1">

                <label class="text-[14px] font-medium text-gray-700">
                    E-mail do responsável
                </label>

                <input
                    v-model="cadastro.funcionario.email"
                    type="text"
                    placeholder="mariana.silva@bancodeleite.org.br"
                    class="h-[47px] w-full rounded-md border border-gray-300
                    bg-white px-3 text-[14px] text-gray-700
                    outline-none focus:border-[#D1D5DB]"
                >

            </div>

        </div>

        <!-- Linha divisória -->
        <div class="w-full
        px-5 sm:px-8 lg:px-16 xl:px-28 mt-7">

            <div class="h-px w-full bg-gray-100 mb-7"></div>

        </div>

        <!-- Botões -->
        <div class="flex w-full justify-between items-center gap-3
        px-5 sm:px-8 lg:px-16 xl:px-28">

            <!-- Voltar -->
            <RouterLink
                to="/cadastro/instituicao"
                class="w-32 sm:w-36 h-[48px] shrink-0 rounded-md
                bg-white border border-gray-300
                flex items-center justify-center gap-3
                text-black text-sm sm:text-base
                hover:bg-gray-50 transition"
            >

                <img
                    src="/src/assets/InformacoesResponsavel/voltar.svg"
                    alt="Voltar"
                    class="w-4 h-4 object-contain"
                >

                Voltar

            </RouterLink>

            <!-- Avançar -->
            <RouterLink
                to="/cadastro/endereco"
                class="w-32 sm:w-36 h-[48px] shrink-0 rounded-md
                bg-[#DE6B72] flex items-center justify-center gap-3
                text-white text-sm sm:text-base
                hover:opacity-80 transition"
            >

                Avançar

                <img
                    src="/src/assets/cadastro/Seta2.svg"
                    alt="Avançar"
                    class="w-4 h-3 object-contain"
                >

            </RouterLink>

        </div>

        <!-- Linha inferior -->
        <div class="w-full
        px-5 sm:px-8 lg:px-16 xl:px-28 mt-7">

            <div class="h-px w-full bg-gray-100 mb-3"></div>

        </div>

        <!-- Login -->
        <div class="w-full flex flex-wrap
        items-center justify-center gap-1
        mt-4 mb-6 px-5 text-center">

            <p class="text-xs text-black/60 sm:text-[14px]">
                Já possui uma conta institucional?
            </p>

            <a
                href="#"
                class="text-[15px] text-[#DE6B72]
                font-semibold hover:underline"
            >
                Entrar
            </a>

        </div>

    </div>

</template>
