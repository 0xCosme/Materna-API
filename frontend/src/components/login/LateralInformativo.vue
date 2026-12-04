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
    <div class="relative flex min-h-[300px] w-full min-w-0 flex-col bg-[#df7880] px-5 py-8
    sm:px-7 lg:min-h-screen lg:flex-1 lg:px-7 lg:py-0">

        <!-- Header -->
        <div class="flex items-center gap-2
        lg:absolute lg:top-4 lg:left-10 lg:mt-8">

            <img
                src="@/assets/logoMaterna.svg"
                alt="logo"
                class="h-14 w-14 object-contain sm:h-16 sm:w-16"
            >

            <div>
                <h1 class="text-lg font-bold text-white">
                    Materna
                </h1>

                <p class="text-sm text-white">
                    Painel institucional
                </p>
            </div>
        </div>

        <!-- Informação -->
        <div class="mt-8 mb-8 w-full min-w-0 px-2 sm:px-3
        lg:mt-70 lg:mb-10 lg:px-10">

            <h2 class="mb-5 whitespace-pre-line text-left
            text-[27px] font-bold leading-tight text-white
            sm:text-[32px] lg:text-[40px]">

                {{ titulo }}

            </h2>

            <p class="mt-2 whitespace-pre-line text-[15px]
            leading-relaxed text-white sm:text-base lg:text-[18px]">

                {{ descricao }}

            </p>
        </div>

        <!-- Informações -->
        <div class="flex w-full min-w-0 flex-col items-start
        gap-3 pl-2 sm:pl-3 lg:pl-10">

            <div
                v-for="texto in informacoes"
                :key="texto"
                class="flex w-full min-w-0 items-center gap-3"
            >

                <div class="flex h-8 w-8 shrink-0 items-center
                justify-center rounded-full bg-white/30">

                    <img
                        src="/src/assets/telaLogin/Seta.svg"
                        alt="Seta"
                        class="h-3 w-3 object-contain"
                    >

                </div>

                <p class="text-sm leading-relaxed text-white
                sm:text-base lg:text-lg">

                    {{ texto }}

                </p>

            </div>
        </div>

        <!-- Barra de progresso -->
        <div v-if="progresso"
        class="mt-8 w-full px-2 sm:px-3 lg:mt-10 lg:px-10">

            <div class="mb-6 h-px w-full bg-white/20"></div>

            <div class="h-2 w-full overflow-hidden rounded-full bg-black/20">

                <div
                    class="h-full rounded-full bg-white transition-all"
                    :style="{
                        width: quantidadeEtapas
                            ? `${(etapaAtual / quantidadeEtapas) * 100}%`
                            : '0%'
                    }"
                ></div>

            </div>

        </div>

            <!-- Footer -->
        <div class="mt-8 w-full px-2 pb-2 sm:px-3
        lg:absolute lg:bottom-6 lg:left-0 lg:mt-0 lg:px-10 lg:pb-0">

            <div class="flex w-full items-center justify-start">

                <p
                    v-for="item in dadosFooter"
                    :key="item"
                    class="text-[10px] text-white sm:text-xs"
                >
                    {{ item }}
                </p>

            </div>
        </div>
    </div>
</template>
