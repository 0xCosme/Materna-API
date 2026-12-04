
<script setup>
import { cadastro } from '@/stores/cadastroInstituicaoStores.js';
import LateralCredenciais from './LateralCredenciais.vue';
import { ref } from 'vue';
import { cadastrarInstituicao } from '@/services/instituicaoService.js';
import { useRouter } from 'vue-router';

const router = useRouter();
const confirmarSenha = ref('');

const processo = ref(true);
const etapaAtual = ref(4);

const etapa = [
    'Instituição',
    'Responsável',
    'Local e Horário',
    'Acesso'
];

function converterDataParaAPI(data) {
    if (!data) return '';

    const [dia, mes, ano] = data.split('/');
    return `${ano}-${mes}-${dia}`;
}

const termodDeUso = ref(false);

const finalizarCadastro = async () => {
    if (cadastro.funcionario.senha !== confirmarSenha.value) {
        alert('As senhas não coincidem!');
        return;
    }

    if (!termodDeUso.value) {
        alert('Você precisa aceitar os termos de uso!');
        return;
    }

    try {
        const dadosEnvio = {
            ...cadastro,
            foto: cadastro.foto || null,
            telefone: cadastro.telefone.replace(/\D/g, ''),

            funcionario: {
                ...cadastro.funcionario,
                cpf: cadastro.funcionario.cpf,
                data_nascimento: converterDataParaAPI(
                    cadastro.funcionario.data_nascimento
                ),
                telefone: cadastro.funcionario.telefone.replace(/\D/g, '')
            }
        };

        console.log('Data digitada:', cadastro.funcionario.data_nascimento);
        console.log('Data enviada:', dadosEnvio.funcionario.data_nascimento);
        console.log('CPF enviado:', dadosEnvio.funcionario.cpf);
        console.log('JSON ENVIADO PARA API:', JSON.stringify(dadosEnvio, null, 2));

        const resposta = await cadastrarInstituicao(dadosEnvio);

        console.log('Cadastro realizado com sucesso!', resposta);

        if (resposta.status === true) {
            router.push('/login');
        }

    } catch (error) {
        console.error('Erro ao cadastrar instituição:', error);
    }
};
</script>

<template>
    <main class="w-full min-w-0 overflow-x-hidden">

        <!-- Cabeçalho -->
        <div class="mb-7 w-full px-4 pt-6 text-left sm:px-6 lg:px-10 xl:px-14">

            <div class="flex w-full items-center justify-between gap-3">

                <div class="mt-4 flex h-8 shrink-0 items-center rounded-lg bg-[#F5E6E9] px-3 sm:mt-10">
                    <span class="text-[11px] font-bold text-[#DE6B72] sm:text-[12px]">
                        ETAPA 4 DE 4
                    </span>
                </div>

                <span class="mt-4 text-right text-[11px] text-[#94A3B8] sm:mt-10 sm:text-[12px]">
                    Acesso e Confirmação
                </span>

            </div>

            <h1 class="mt-4 text-2xl font-bold text-black sm:text-[2rem]">
                Criar conta institucional
            </h1>

            <p class="mb-7 text-[13px] text-gray-600 sm:text-[14px]">
                Crie sua senha de acesso seguro para o painel institucional e conclua o cadastro.
            </p>

        </div>

        <!-- Indicador de etapas -->
        <div
            v-if="processo"
            class="mb-8 flex w-full max-w-[960px] px-3 sm:px-8 lg:px-12"
        >
            <div
                v-for="(nomeEtapa, index) in etapa"
                :key="index"
                class="flex min-w-0 flex-1 flex-col items-center"
            >

                <div class="flex w-full items-center">

                    <div
                        class="h-px flex-1"
                        :class="index === 0 ? 'bg-transparent' : 'bg-gray-300'"
                    ></div>

                    <div
                        class="relative z-10 flex h-7 w-7 shrink-0 items-center justify-center rounded-full text-xs sm:h-8 sm:w-8"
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

                <p class="mb-2 mt-2 whitespace-nowrap text-[9px] font-bold text-[#DE6B72] sm:text-[12px]">
                    {{ nomeEtapa }}
                </p>

            </div>
        </div>

        <!-- Informações -->
        <div class="mb-5 px-4 sm:px-6 lg:px-10 xl:px-14">

            <h1 class="text-[16px] font-bold text-black">
                4. Credenciais de Acesso
            </h1>

            <p class="text-[12px] text-[#64748B]">
                Defina as credenciais para gerenciar a conta da unidade no ConectaLeite.
            </p>

        </div>

        <!-- E-mail -->
        <div class="mb-4 w-full min-w-0 px-4 text-left sm:px-6 lg:px-10 xl:px-14">

            <div class="flex flex-col gap-2">

                <label class="text-[14px] font-semibold text-gray-700">
                    E-mail de Acesso
                </label>

                <input
                    v-model="cadastro.funcionario.email"
                    type="text"
                    placeholder="Ex: contato@bancodeleite.org.br"
                    class="h-[40px] w-full min-w-0 rounded-md border border-gray-300 bg-white px-3 text-[14px] text-gray-700 outline-none focus:border-[#D1D5DB]"
                >

            </div>

        </div>

        <!-- Senhas -->
        <div class="grid w-full grid-cols-1 gap-4 px-4 text-left sm:grid-cols-2 sm:px-6 lg:px-10 xl:px-14">

            <div class="flex min-w-0 flex-col gap-2">

                <label class="text-[14px] font-semibold text-gray-700">
                    Criar Senha
                </label>

                <input
                    v-model="cadastro.funcionario.senha"
                    type="password"
                    placeholder="Mínimo 8 caracteres"
                    class="h-[40px] w-full min-w-0 rounded-md border border-gray-300 bg-white px-3 text-[14px] text-gray-700 outline-none focus:border-[#D1D5DB]"
                >

            </div>

            <div class="flex min-w-0 flex-col gap-2">

                <label class="text-[14px] font-semibold text-gray-700">
                    Confirmar Senha
                </label>

                <input
                    v-model="confirmarSenha"
                    type="password"
                    placeholder="Repita a senha"
                    class="h-[40px] w-full min-w-0 rounded-md border border-gray-300 bg-white px-3 text-[14px] text-gray-700 outline-none focus:border-[#D1D5DB]"
                >

            </div>

        </div>

        <!-- Requisitos -->
        <div class="mx-4 mb-4 mt-5 w-auto rounded-xl border border-[#E2E8F0]/80 bg-[#E2E8F0]/10 p-3 sm:mx-6 lg:mx-10 xl:mx-14">

            <p class="mb-2 text-[12px] font-bold text-[#334155]">
                Requisitos de segurança:
            </p>

            <div class="flex flex-wrap items-center gap-2">

                <span class="flex items-center gap-2 rounded-md border border-[#DE6B72] bg-[#DE6B72]/10 px-2 py-1 text-[11px] text-[#DE6B72]">

                    <img
                        src="/src/assets/credenciais/CorretoRosa.svg"
                        alt="Correto"
                        class="h-3 w-3 object-contain"
                    >

                    Mínimo 8 dígitos
                </span>

                <span class="flex items-center gap-2 rounded-md border border-[#DE6B72] bg-[#DE6B72]/10 px-2 py-1 text-[11px] text-[#DE6B72]">

                    <img
                        src="/src/assets/credenciais/CorretoRosa.svg"
                        alt="Correto"
                        class="h-3 w-3 object-contain"
                    >

                    1 letra maiúscula
                </span>

                <span class="flex items-center gap-2 rounded-md border border-[#DE6B72] bg-[#DE6B72]/10 px-2 py-1 text-[11px] text-[#DE6B72]">

                    <img
                        src="/src/assets/credenciais/CorretoRosa.svg"
                        alt="Correto"
                        class="h-3 w-3 object-contain"
                    >

                    1 número ou símbolo
                </span>

            </div>

        </div>

        <!-- Resumo -->
        <div class="mx-4 mb-4 w-auto rounded-xl border border-[#DE6B72]/20 bg-[#DE6B72]/10 p-3 sm:mx-6 lg:mx-10 xl:mx-14">

            <div class="flex items-center gap-2">

                <div class="flex h-8 w-8 shrink-0 items-center justify-center rounded-md bg-[#DE6B72]/20">

                    <img
                        src="/src/assets/credenciais/logoResumo.svg"
                        alt="Resumo"
                        class="h-5 w-5 object-contain"
                    >

                </div>

                <h1 class="text-[12px] font-bold text-[#DE6B72]">
                    Resumo da Instituição
                </h1>

            </div>

            <p class="mt-2 break-words text-[11px] text-[#334155]">
                Banco de Leite Humano Santa Clara • CNPJ 00.000.000/0001-00 • Resp: Dra. Mariana Silva
            </p>

        </div>

        <!-- Termos de Uso -->
        <label class="mb-6 mt-5 flex cursor-pointer items-start gap-3 px-4 sm:px-6 lg:px-10 xl:px-14">

            <input
                type="checkbox"
                v-model="termodDeUso"
                class="mt-1 h-4 w-4 shrink-0 cursor-pointer rounded accent-[#DE6B72]"
            >

            <span class="mt-1 text-[13px] font-medium leading-[1.5] text-[#475569] sm:text-[14px]">

                Concordo com os

                <a
                    href="#"
                    class="text-[#DE6B72] underline underline-offset-4"
                >
                    Termos de Uso
                </a>

                e autorizo o tratamento de dados conforme a

                <a
                    href="#"
                    class="text-[#DE6B72] underline underline-offset-4"
                >
                    Política de Privacidade e LGPD
                </a>

            </span>

        </label>

        <!-- Linha -->
        <div class="mt-7 w-full px-4 sm:px-6 lg:px-10 xl:px-14">
            <div class="mb-3 h-px w-full bg-gray-100"></div>
        </div>

        <!-- Botões -->
        <div class="mt-7 flex w-full flex-col justify-between gap-4 px-4 sm:flex-row sm:px-6 lg:px-10 xl:px-14">

            <RouterLink
                to="/cadastro/endereco"
                class="flex h-[48px] w-full items-center justify-center gap-3 rounded-md border border-gray-300 bg-white text-[16px] font-medium text-black transition hover:bg-gray-50 sm:w-34"
            >

                <img
                    src="/src/assets/InformacoesResponsavel/voltar.svg"
                    alt="Voltar"
                    class="h-4 w-4 object-contain"
                >

                Voltar

            </RouterLink>

            <button
                @click="finalizarCadastro"
                type="button"
                class="flex h-[48px] w-full items-center justify-center gap-3 rounded-md bg-[#DE6B72] text-sm text-white transition hover:opacity-80 sm:w-48"
            >

                Finalizar cadastro

                <img
                    src="/src/assets/cadastro/Seta2.svg"
                    alt="Seta"
                    class="h-3 w-4 object-contain"
                >

            </button>

        </div>

        <!-- Linha inferior -->
        <div class="mt-12 w-full px-4 sm:px-6 lg:px-10 xl:px-14">
            <div class="mb-3 h-px w-full bg-gray-100"></div>
        </div>

        <!-- Rodapé -->
        <div class="mb-6 mt-4 flex w-full flex-wrap items-center justify-center gap-1 px-4 text-center">

            <p class="text-[13px] text-black/60 sm:text-[14px]">
                Já possui uma conta institucional?
            </p>

            <RouterLink
                to="/login"
                class="text-[14px] font-semibold text-[#DE6B72] hover:underline sm:text-[15px]"
            >
                Entrar
            </RouterLink>

        </div>

    </main>
</template>
