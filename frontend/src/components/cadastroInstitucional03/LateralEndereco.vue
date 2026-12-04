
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
                class="w-14 h-14 sm:w-16 sm:h-16 object-contain"
            >

            <div>
                <h1 class="text-[17px] font-bold text-white">
                    Materna
                </h1>

                <p class="text-white text-sm">
                    Painel institucional
                </p>
            </div>
        </div>

        <!-- Informação -->
        <div class="mt-8 sm:mt-10 lg:mt-40 mb-8
        w-full min-w-0 px-2 sm:px-3 lg:px-10">

            <h2 class="text-[27px] sm:text-[32px] lg:text-[38px]
            font-bold leading-tight text-white
            whitespace-pre-line mb-5">
                {{ titulo }}
            </h2>

            <p class="mt-1 text-[15px] sm:text-[16px]
            lg:text-[17px] text-white whitespace-pre-line">
                {{ descricao }}
            </p>
        </div>

        <!-- Informações -->
        <div class="w-full pl-2 sm:pl-3 lg:pl-10
        flex flex-col items-start gap-2">

            <div
                v-for="texto in informacoes"
                :key="texto"
                class="flex items-center gap-3 w-full"
            >

                <div class="flex h-8 w-8 shrink-0 items-center
                justify-center rounded-full bg-white/30">

                    <img
                        src="/src/assets/telaLogin/Seta.svg"
                        alt="Seta"
                        class="h-3 w-3 object-contain"
                    >

                </div>

                <p class="text-[13px] sm:text-[14px]
                lg:text-[15px] leading-relaxed text-white">
                    {{ texto }}
                </p>

            </div>
        </div>

        <!-- Barra de progresso -->
        <div class="w-full px-2 sm:px-3 lg:px-4
        mt-10 lg:mt-40">

            <div class="h-px w-full bg-white/20 mb-8"></div>

            <div class="h-2 w-full rounded-full bg-black/20">

                <div
                    class="h-2 rounded-full bg-white"
                    :style="{
                        width: `${(etapaAtual / quantidadeEtapas) * 100}%`
                    }"
                ></div>

            </div>
        </div>

        <!-- Linha inferior -->
        <div class="w-full px-2 sm:px-3 lg:px-4
        mt-10 lg:mt-40 mb-16">

            <div class="h-px w-full bg-white/20"></div>

        </div>

        <!-- Footer -->
        <div class="mt-auto w-full pb-6">

            <div class="flex w-full flex-row items-center justify-between gap-2">

                <p
                    v-for="item in dadosFooter"
                    :key="item"
                    class="text-[10px] sm:text-xs text-white tracking-wide"
                >
                    {{ item }}
                </p>

            </div>

        </div>

    </div>
</template>
