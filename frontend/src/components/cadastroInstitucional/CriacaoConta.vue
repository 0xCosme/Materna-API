<script setup>

import { cadastro } from '@/stores/cadastroInstituicaoStores'
import { useRouter } from 'vue-router'

function formatarCNPJ(valor) {
    return valor
        .replace(/\D/g, '')
        .slice(0, 14)
        .replace(/^(\d{2})(\d)/, '$1.$2')
        .replace(/^(\d{2})\.(\d{3})(\d)/, '$1.$2.$3')
        .replace(/\.(\d{3})(\d)/, '.$1/$2')
        .replace(/(\d{4})(\d)/, '$1-$2')
}


const router = useRouter()

const avancar = () => {
    console.log('Botão Avançar foi clicado')
    console.log('CNPJ salvo:', cadastro.cnpj)

    console.log('CNPJ:', cadastro.cnpj)
    console.log('E-mail:', cadastro.email)

    router.push('/cadastro/responsavel')
}
</script>

<template>
    <div>
        <!-- Cabeçalho -->
        <div class="mb-7 w-full text-left px-5 sm:px-8 lg:px-16 xl:px-28">

            <div class="w-full flex items-center justify-between">

                <!-- Etapa -->
                <div
                    class="h-8 w-26 rounded-lg flex mt-24"
                    style="background-color:#F5E6E9;"
                >
                    <span
                        class="font-bold rounded-full text-xs text-[12px] items-center px-3 mt-2"
                        style="color: #DE6B72;"
                    >
                        ETAPA 1 DE 4
                    </span>
                </div>

                <span class="text-[12px] text-[#94A3B8] mt-20">
                    Dados da Instituição
                </span>

            </div>

            <h1 class="text-[2rem] font-bold text-black mt-2">
                Criar conta institucional
            </h1>

            <p class="text-sm text-gray-600 text-[14px] mb-9">
                Crie sua senha de acesso seguro para o painel institucional.
            </p>

        </div>

        <!-- Indicador de etapas -->
        <div class="mb-8 flex w-full px-5 sm:px-8 lg:px-16 xl:px-28">

            <div
                v-for="(etapa, index) in [
                    'Instituição',
                    'Responsável',
                    'Local e Horário',
                    'Acesso'
                ]"
                :key="index"
                class="flex flex-1 flex-col items-center"
            >

                <div class="flex w-full items-center">

                    <div
                        class="h-[1px] flex-1"
                        :class="index === 0 ? 'bg-transparent' : 'bg-gray-300'"
                    ></div>

                    <div
                        class="relative z-10 shrink-0 flex h-8 w-8 items-center justify-center rounded-full text-xs"
                        :class="index === 0
                            ? 'bg-[#DE6B72] text-white'
                            : 'border border-gray-300 bg-white text-gray-400'"
                    >
                        {{ index + 1 }}
                    </div>

                    <div
                        class="h-[1px] flex-1"
                        :class="index === 3 ? 'bg-transparent' : 'bg-gray-300'"
                    ></div>

                </div>

                <p class="mt-2 whitespace-nowrap text-[12px] text-[#DE6B72] font-bold mb-2">
                    {{ etapa }}
                </p>

            </div>
        </div>

        <!-- Informações -->
        <div class="items-center w-full px-5 sm:px-8 lg:px-16 xl:px-28 mb-5">

            <h1 class="text-[16px] font-bold text-black">
                1. Informações Institucionais
            </h1>

            <p class="text-[12px] text-[#64748B]">
                Insira a razão social e dados corporativos da entidade de saúde.
            </p>

        </div>

        <!-- Formulário / Nome -->
        <div class="w-full min-w-0 text-left px-5 sm:px-8 lg:px-16 xl:px-28 mb-3">

            <div class="flex flex-col gap-2 font-semibold">

                <label class="text-[14px] text-gray-700">
                    Nome da instituição / Razão Social
                </label>

                <input
                v-model="cadastro.nome"
                    type="text"
                    placeholder="Ex: Banco de Leite Humano Santa Clara"
                    class="h-[40px] w-full rounded-md border border-gray-300
                    bg-white px-3 text-[14px] text-gray-700
                    outline-none focus:border-[#D1D5DB]"
                >

            </div>
        </div>

        <!-- Formulário / CNPJ -->
        <div class="w-full min-w-0 text-left px-5 sm:px-8 lg:px-16 xl:px-28 mb-3">

            <div class="flex flex-col gap-2">

                <label class="text-[14px] text-gray-700 font-semibold">
                    CNPJ
                </label>

            <input
                :value="cadastro.cnpj"
                @input="cadastro.cnpj = formatarCNPJ($event.target.value)"
                type="text"
                maxlength="18"
                placeholder="00.000.000/0000-00"
                class="h-[40px] w-full rounded-md border border-gray-300
                bg-white px-3 text-[14px] text-gray-700
                outline-none focus:border-[#D1D5DB]"
            >


            </div>
        </div>

        <!-- Formulário / E-mail -->
       <div class="w-full min-w-0 text-left px-5 sm:px-8 lg:px-16 xl:px-28 mb-3">

            <div class="flex flex-col gap-2">

                <label class="text-[14px] text-gray-700 font-semibold">
                    E-mail institucional oficial
                </label>

                <input
                v-model="cadastro.email"
                    type="text"
                    placeholder="contato@bancodeleite.org.br"
                    class="h-[40px] w-full rounded-md border border-gray-300
                    bg-white px-3 text-[14px] text-gray-700
                    outline-none focus:border-[#D1D5DB]"
                >

            </div>
        </div>

        <!-- Formulário / Telefone -->
        <div class="w-full min-w-0 text-left px-5 sm:px-8 lg:px-16 xl:px-28 mb-3">

            <div class="flex flex-col gap-2">

                <label class="text-[14px] text-gray-700 font-semibold">
                    Telefone fixo / Recepção 
                </label>

                <input
                v-model="cadastro.telefone"
                    type="text"
                    placeholder="(11) 3214-5678"
                    maxlength="14"
                    class="h-[40px] w-full rounded-md border border-gray-300
                    bg-white px-3 text-[14px] text-gray-700
                    outline-none focus:border-[#D1D5DB]"
                >

            </div>
        </div>

        <!-- Linha divisória superior -->
        <div class="mt-8 w-full px-5 sm:px-8 lg:px-28">
            <div class="mb-5 h-px w-full bg-gray-100"></div>
        </div>

        <!-- Botão Avançar -->
        <div class="flex w-full justify-end px-5 sm:px-8 lg:px-16 xl:px-28">

            <button
                type="button"
                @click="avancar"
                class="flex h-[48px] w-32 items-center justify-center
                gap-1 rounded-md bg-[#DE6B72] text-sm font-medium
                text-white transition hover:opacity-80"
            >
                Avançar

                <img
                    src="/src/assets/cadastro/Seta2.svg"
                    alt="Seta"
                    class="h-3 w-4 object-contain"
                >
            </button>

        </div>

        <!-- Linha inferior -->
        <div class="mt-6 w-full px-5 sm:px-8 lg:px-28">
            <div class="h-px w-full bg-gray-100"></div>
        </div>

        <!-- Login -->
        <div class="mt-5 mb-4 flex w-full justify-center gap-1">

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
