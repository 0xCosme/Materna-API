
<script setup>
defineProps({
    titulo: String,
    descricao: String,
    informacoes: Array,
    progresso: Boolean,
    etapaAtual: Number,
    quantidadeEtapas: Number,
    dadosFooter: Array
})
</script>

<template>
    <div class="relative flex min-h-0 w-full flex-col
    bg-[#df7880] px-5 py-6
    lg:h-screen lg:min-h-screen lg:flex-1 lg:px-7 lg:py-0">

        <!-- Header -->
        <div class="flex items-center gap-2
        lg:absolute lg:top-4 lg:left-10 lg:mt-8 lg:px-5">

            <img
                src="@/assets/logoMaterna.svg"
                alt="logo"
                class="h-12 w-12 object-contain lg:h-16 lg:w-16"
            >

            <div>
                <h1 class="text-[17px] font-bold text-white">
                    Materna
                </h1>

                <p class="text-sm text-white">
                    Painel institucional
                </p>
            </div>
        </div>

        <!-- Informação -->
        <div class="mt-8 mb-6 w-full min-w-0
        lg:mt-40 lg:mb-8 lg:px-10">

            <h2 class="mb-4 text-2xl font-bold leading-tight
            text-white whitespace-pre-line
            sm:text-3xl lg:text-[40px] lg:leading-10">

                {{ titulo }}

            </h2>

            <p class="mt-1 text-sm text-white whitespace-pre-line
            sm:text-base lg:text-[18px]">

                {{ descricao }}

            </p>
        </div>

        <!-- Informações -->
        <div class="flex w-full flex-col items-start gap-2
        lg:pl-10">

            <div
                v-for="texto in informacoes"
                :key="texto"
                class="flex items-center gap-3"
            >

                <div class="flex h-8 w-8 shrink-0 items-center
                justify-center rounded-full bg-white/30">

                    <img
                        src="/src/assets/telaLogin/Seta.svg"
                        alt="Seta"
                        class="h-3 w-3 object-contain"
                    >

                </div>

                <p class="text-sm leading-6 text-white sm:text-[15px]
                lg:leading-9">

                    {{ texto }}

                </p>

            </div>
        </div>

        <!-- Barra de progresso -->
        <div class="mt-8 w-full lg:mt-40 lg:px-10">

            <div class="mb-8 h-px w-full bg-white/20"></div>

            <div class="h-2 w-full rounded-full bg-black/20">

                <div class="h-2 w-[25%] rounded-full bg-white"></div>

            </div>
        </div>

        <!-- Linha inferior -->
        <div class="mt-8 w-full lg:mt-40 lg:px-10">

            <div class="mb-8 h-px w-full bg-white/20"></div>

        </div>

        <!-- Footer -->
        <div class="mt-auto w-full pb-6">

            <div
            class="flex w-full flex-row items-center justify-between gap-2">

                <p
                    v-for="item in dadosFooter"
                    :key="item"
                    class="px-2 text-[10px] tracking-wide
                    text-white sm:text-xs lg:px-10"
                >
                    {{ item }}
                </p>

            </div>
        </div>

    </div>
</template>
