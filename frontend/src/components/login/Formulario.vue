<script setup>
import { ref } from 'vue';
import { fazerLogin as autenticar } from '@/services/loginService.js';
import { useRouter } from 'vue-router';

const etapaAtual = ref(1);

function proximaEtapa() {
    etapaAtual.value++;
}

function voltarEtapa() {
    etapaAtual.value--;
}

const tipoCodigo = ref('email')

const email = ref('')
const senha = ref('')
const erro = ref('')
const router = useRouter();

const recuperarSenha = ref(false)
const voltarLogin = ref(false)

async function fazerLogin(){
    erro.value = ''

    if(!email.value.trim() || !senha.value){
        erro.value = 'Preencha o email e senha'
        return
    }

    try {
        const resposta = await autenticar({
            email: email.value.trim(),
            senha: senha.value
        })

        if (!resposta.status) {
            erro.value = 'E-mail ou senha incorretos.'
            return
        }

        localStorage.setItem('token', resposta.response.token)

        router.push('/dashboard')
    } catch (error) {
        console.error(error)
        
        if (error.status === 401) 
            erro.value = 'E-mail ou senha incorretos.'
        else 
            erro.value = 'Erro ao realizar login.'
    }
}

</script>
    
<template>
    <!-- Modal de recuperação de senha -->

    <!-- Etapa 1 -->
    <div
        v-if="recuperarSenha && etapaAtual === 1"
        class="fixed inset-0 z-50 flex items-center justify-center
        overflow-y-auto bg-black/50 p-3 sm:p-6"
    >
        <div
            class="grid w-full max-w-6xl grid-cols-1 overflow-hidden
            rounded-xl bg-white shadow-xl lg:min-h-[650px] lg:grid-cols-2"
        >

            <!-- Lateral rosa -->
            <div class="flex flex-col bg-[#D86B72] p-6 sm:p-8 lg:p-10">

                <!-- Logo -->
                <div class="flex items-center gap-2">
                    <img
                        src="@/assets/logoMaterna.svg"
                        alt="Logo Materna"
                        class="h-14 w-14 object-contain"
                    >

                    <div>
                        <h1 class="text-lg font-bold text-white">Materna</h1>
                        <p class="text-sm text-white">Painel institucional</p>
                    </div>
                </div>

                <!-- Texto -->
                <div class="mt-8 lg:mt-16">
                    <h2 class="mb-5 text-2xl font-bold leading-tight text-white sm:text-3xl">
                        Recuperação de acesso institucional
                    </h2>

                    <p class="text-sm leading-relaxed text-white sm:text-base">
                        Mantenha sua unidade conectada com segurança à rede de bancos de leite humano.
                    </p>
                </div>

                <!-- Informações -->
                <div class="mt-8 flex flex-col gap-5">

                    <div class="flex items-center gap-3">
                        <div class="flex h-8 w-8 shrink-0 items-center justify-center rounded-full bg-white/30">
                            <img src="/src/assets/telaLogin/Seta2.svg" alt="" class="h-3 w-3">
                        </div>
                        <p class="text-sm text-white">Autenticação em duas etapas</p>
                    </div>

                    <div class="flex items-center gap-3">
                        <div class="flex h-8 w-8 shrink-0 items-center justify-center rounded-full bg-white/30">
                            <img src="/src/assets/telaLogin/Seta2.svg" alt="" class="h-3 w-3">
                        </div>
                        <p class="text-sm text-white">Recuperação rápida por e-mail ou SMS</p>
                    </div>

                    <div class="flex items-center gap-3">
                        <div class="flex h-8 w-8 shrink-0 items-center justify-center rounded-full bg-white/30">
                            <img src="/src/assets/telaLogin/Seta2.svg" alt="" class="h-3 w-3">
                        </div>
                        <p class="text-sm text-white">Suporte técnico disponível</p>
                    </div>

                </div>

                <!-- Rodapé -->
                <div class="mt-10 flex flex-wrap items-center justify-between gap-3 border-t border-white/30 pt-5 lg:mt-auto">
                    <p class="text-xs text-white">Ambiente Seguro Institucional</p>
                    <p class="text-xs text-white">Redes BLH Brasil</p>
                </div>

            </div>

            <!-- Formulário de recuperação -->
            <div class="flex min-w-0 items-center justify-center p-6 sm:p-10">

                <div class="w-full max-w-md">

                    <div class="mb-8 inline-flex h-8 items-center rounded-full bg-[#F5E6E9] px-4">
                        <span class="text-xs font-bold text-[#DE6B72]">
                            RECUPERAÇÃO DE SENHA • ETAPA 0 DE 3
                        </span>
                    </div>

                    <h1 class="text-2xl font-bold text-black sm:text-3xl">
                        Esqueceu a senha?
                    </h1>

                    <p class="mb-8 mt-2 text-sm text-gray-500">
                        Insira seus dados para continuar.
                    </p>

                    <div class="flex flex-col gap-2">
                        <label class="text-sm font-semibold text-gray-700">
                            CNPJ
                        </label>

                        <input
                            type="text"
                            placeholder="Seu CNPJ"
                            class="h-12 w-full rounded-md border border-gray-300 bg-white px-3 text-sm outline-none focus:border-[#DE6B72]"
                        >
                    </div>

                    <button
                    @click="proximaEtapa"
                        type="button"
                        class="mt-6 flex h-12 w-full items-center justify-center gap-2 rounded-md bg-[#DE6B72] text-sm font-medium text-white transition hover:opacity-90"
                    >
                        Próximo
                        <img src="/src/assets/telaLogin/Seta.svg" alt="" class="h-3 w-3">
                    </button>

                    <button
                        type="button"
                        @click="recuperarSenha = false"
                        class="mt-5 flex w-full items-center justify-center gap-2 text-sm font-semibold text-[#DE6B72] hover:underline"
                    >
                        <img src="/src/assets/telaLogin/VoltarLogin.svg" alt="" class="h-3 w-4">
                        Voltar para o login
                    </button>
                </div>
            </div>
        </div>
    </div>



    <!-- Etapa 2 -->
    <div
        v-if="recuperarSenha && etapaAtual === 2"
        class="fixed inset-0 z-50 flex items-center justify-center
        overflow-y-auto bg-black/50 p-3 sm:p-6"
    >
        <div
            class="grid w-full max-w-6xl grid-cols-1 overflow-hidden
            rounded-xl bg-white shadow-xl lg:min-h-[650px] lg:grid-cols-2"
        >

            <!-- Lateral rosa -->
            <div class="flex flex-col bg-[#D86B72] p-6 sm:p-8 lg:p-10">

                <!-- Logo -->
                <div class="flex items-center gap-2">
                    <img
                        src="@/assets/logoMaterna.svg"
                        alt="Logo Materna"
                        class="h-14 w-14 object-contain"
                    >

                    <div>
                        <h1 class="text-lg font-bold text-white">Materna</h1>
                        <p class="text-sm text-white">Painel institucional</p>
                    </div>
                </div>

                <!-- Texto -->
                <div class="mt-8 lg:mt-16">
                    <h2 class="mb-5 text-2xl font-bold leading-tight text-white sm:text-3xl">
                        Recuperação de acesso institucional
                    </h2>

                    <p class="text-sm leading-relaxed text-white sm:text-base">
                        Mantenha sua unidade conectada com segurança à rede de bancos de leite humano.
                    </p>
                </div>

                <!-- Informações -->
                <div class="mt-8 flex flex-col gap-5">

                    <div class="flex items-center gap-3">
                        <div class="flex h-8 w-8 shrink-0 items-center justify-center rounded-full bg-white/30">
                            <img src="/src/assets/telaLogin/Seta2.svg" alt="" class="h-3 w-3">
                        </div>
                        <p class="text-sm text-white">Autenticação em duas etapas</p>
                    </div>

                    <div class="flex items-center gap-3">
                        <div class="flex h-8 w-8 shrink-0 items-center justify-center rounded-full bg-white/30">
                            <img src="/src/assets/telaLogin/Seta2.svg" alt="" class="h-3 w-3">
                        </div>
                        <p class="text-sm text-white">Recuperação rápida por e-mail ou SMS</p>
                    </div>

                    <div class="flex items-center gap-3">
                        <div class="flex h-8 w-8 shrink-0 items-center justify-center rounded-full bg-white/30">
                            <img src="/src/assets/telaLogin/Seta2.svg" alt="" class="h-3 w-3">
                        </div>
                        <p class="text-sm text-white">Suporte técnico disponível</p>
                    </div>

                </div>

                <!-- Rodapé -->
                <div class="mt-10 flex flex-wrap items-center justify-between gap-3 border-t border-white/30 pt-5 lg:mt-auto">
                    <p class="text-xs text-white">Ambiente Seguro Institucional</p>
                    <p class="text-xs text-white">Redes BLH Brasil</p>
                </div>

            </div>


            <!-- Formulário de recuperação -->
            <div class="flex min-w-0 items-center justify-center p-6 sm:p-10">

                <div class="w-full max-w-md">

                    <div class="mb-8 inline-flex h-8 items-center rounded-full bg-[#F5E6E9] px-4">
                        <span class="text-xs font-bold text-[#DE6B72]">
                            RECUPERAÇÃO DE SENHA • ETAPA 1 DE 3
                        </span>
                    </div>

                    <h1 class="text-2xl font-bold text-black sm:text-3xl">
                        Como deseja receber o código?
                    </h1>

                     <p class="mb-8 mt-2 text-sm text-gray-500">
                        Selecione por onde você prefere receber o código de segurança de 6 dígitos
                        para confirmar sua identidade.
                    </p>

                    <!--Codigo1-->
                     <div class="grid grid-cols-1 md:grid-cols-2 gap-4">

                    <div
                        @click="tipoCodigo = 'whatsApp'"
                        :class="tipoCodigo === 'whatsApp'
                            ? 'border-[#DE6B72] bg-[#FBF0F1]'
                            : 'border-gray-200 bg-white'"
                        class="min-w-0 min-h-[90px] rounded-xl border-2 p-3 cursor-pointer"
                    >

                        <div class="flex items-start justify-between gap-3">

                            <img
                                src="/src/assets/telaLogin/Email.svg"
                                alt="Email"
                                class="h-8 w-8 object-contain"
                            >

                            <h2 class="text-xs font-bold text-gray-800">
                                E-mail cadastrado
                            </h2>

                            <div
                                class="flex h-6 w-6 shrink-0 items-center justify-center rounded-md border-2"
                                :class="tipoCodigo === 'whatsApp'
                                    ? 'bg-[#DE6B72] border-[#DE6B72]'
                                    : 'bg-white border-gray-300'"
                            >
                            </div>

                        </div>

                        <p class="mt-2 text-[11px] text-gray-600">
                            c***o@bancodeleite.org.br
                        </p>
                    </div>

                        <!--Codigo2-->
                        <div
                            @click="tipoCodigo = 'whatsApp'"
                            :class="tipoCodigo === 'whatsApp'
                                ? 'border-[#DE6B72] bg-[#FBF0F1]'
                                : 'border-gray-200 bg-white'"
                            class="min-w-0 min-h-[90px] rounded-xl border-2 p-3 cursor-pointer"
                        >

                            <div class="flex items-start justify-between gap-3">

                                <img
                                    src="/src/assets/telaLogin/Smartphone.svg"
                                    alt="Selecionado"
                                    class="h-8 w-8 object-contain"
                                >

                                <h2 class="text-xs font-semibold text-gray-800">
                                    Celular / WhatsApp cadastrado
                                </h2>

                                <div
                                    class="flex h-6 w-6 shrink-0 items-center justify-center rounded-md border-2"
                                    :class="tipoCodigo === 'whatsApp'
                                        ? 'bg-[#DE6B72] border-[#DE6B72]'
                                        : 'bg-white border-gray-300'"
                                >
                                </div>

                            </div>

                            <p class="mt-2 text-[11px] text-gray-600">
                                (11) 98765-****
                            </p>

                        </div>

                        <div>
                            <p class="items-center text-[#9CA3AF] text-xs">
                                O envio do código é instantâneo e terá validade de 15 minutos para confirmação segura.
                            </p>
                        </div>

                        <!--Botão-->
                        <button
                            @click="proximaEtapa"
                            type="button"
                            class="mt-6 flex h-12 w-full items-center justify-center gap-2 rounded-md bg-[#DE6B72] text-sm font-medium text-white transition hover:opacity-90"
                        >
                            Enviar código de verificação
                            <img src="/src/assets/telaLogin/Seta.svg" alt="" class="h-3 w-3">
                        </button>

                        <button
                            type="button"
                            @click="recuperarSenha = false"
                            class="mt-5 flex w-full items-center justify-center gap-2 text-sm font-semibold text-[#DE6B72] hover:underline"
                        >
                            <img src="/src/assets/telaLogin/VoltarLogin.svg" alt="" class="h-3 w-4">
                            Voltar para o login
                        </button>

                    </div>
                </div>
            </div>
        </div>
    </div>
    

    <!-- Tela de login -->
    <main class="flex min-h-screen w-full items-center justify-center bg-white px-5 py-10 sm:px-8">

        <div class="w-full max-w-md">

            <!-- Cabeçalho -->
            <div class="mb-8">

                <div class="mb-5 inline-flex h-8 items-center gap-2 rounded-full bg-[#F5E6E9] px-4">
                    <img
                        src="@/assets/telaLogin/Shield.svg"
                        alt="Escudo"
                        class="h-4 w-4 object-contain"
                    >

                    <span class="text-xs text-[#DE6B72]">
                        Acesso institucional
                    </span>
                </div>

                <h1 class="text-2xl font-bold text-black sm:text-3xl">
                    Acesso ao painel
                </h1>

                <p class="mt-1 text-sm text-gray-600">
                    Insira suas credenciais para continuar.
                </p>

            </div>

            <!-- Erro -->
            <div
                v-if="erro"
                class="mb-5 flex w-full items-start gap-2 rounded-lg border border-red-200 bg-red-50 p-3 text-sm text-red-600"
            >
                <span>❌</span>
                <p>{{ erro }}</p>
            </div>

            <!-- E-mail -->
            <div class="mb-5 flex flex-col gap-2">
                <label class="text-sm font-medium text-gray-700">
                    E-mail
                </label>

                <input
                    v-model="email"
                    type="email"
                    placeholder="seu@email.com.br"
                    class="h-11 w-full rounded-md border border-gray-300 bg-white px-3 text-sm outline-none focus:border-[#DE6B72]"
                >
            </div>

            <!-- Senha -->
            <div class="mb-3 flex flex-col gap-2">
                <label class="text-sm font-medium text-gray-700">
                    Senha
                </label>

                <input
                    v-model="senha"
                    type="password"
                    placeholder="..........."
                    class="h-11 w-full rounded-md border border-gray-300 bg-white px-3 text-sm outline-none focus:border-[#DE6B72]"
                >
            </div>

            <!-- Recuperar senha -->
            <div class="mb-6 flex justify-end">
                <button
                    type="button"
                    @click="recuperarSenha = true"
                    class="text-xs font-medium text-[#DE6B72] transition hover:underline"
                >
                    Esqueci minha senha
                </button>
            </div>

            <!-- Entrar -->
            <button
                type="button"
                @click="fazerLogin"
                class="h-11 w-full rounded-md bg-[#DE6B72] text-sm font-medium text-white transition hover:opacity-90"
            >
                Entrar
            </button>

            <!-- Ajuda -->
            <p class="mt-5 text-center text-xs leading-relaxed text-gray-400">
                Problemas de acesso? Fale com o administrador da plataforma.
            </p>

        </div>

    </main>
</template>
