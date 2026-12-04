
<script setup>
import Formulario from '@/components/login/Formulario.vue'
import LateralInformativo from '@/components/login/LateralInformativo.vue'
</script>

<template>
    <main class="flex min-h-screen w-full min-w-0 flex-col lg:flex-row">

        <!-- Lateral rosa -->
        <div class="w-full min-w-0 lg:w-1/2 lg:flex-none">
            <LateralInformativo
                :titulo="`Gestão completa do seu 
                banco de leite humano`"
                :descricao="`Acompanhe a agenda, gerencie doadoras, organize 
                campanhas e visualize relatórios em um único painel, 
                pensado para o dia a dia da instituição.`"
                :informacoes="[
                    'Agenda e disponibilidade em tempo real',
                    'Acompanhamento da jornada das doadoras',
                    'Relatórios de comparecimento e alcance'
                ]"
                :progresso="false"
                :dados-footer="[
                    'Materna · Plataforma de apoio à doação de leite humano'
                ]"
            />
        </div>

        <!-- Formulário -->
        <div class="w-full min-w-0 flex-1">
            <Formulario />
        </div>

    </main>
</template>
