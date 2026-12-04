
<script setup>
import CriacaoConta from '@/components/cadastroInstitucional/CriacaoConta.vue';
import LateralCadastro from '@/components/cadastroInstitucional/LateralCadastro.vue';
</script>

<template>
    <main class="flex min-h-screen min-w-0 flex-col lg:flex-row">

        <!-- Painel lateral -->
        <LateralCadastro
            class="w-full lg:w-1/2"
            :titulo="`Junte-se à maior
            rede de bancos de
            leite humano`"

            :descricao="`Cadastre sua instituição para modernizar
            agendamentos, acompanhar doadoras em tempo
            real e otimizar coletas.`"

            :informacoes="[
                'Gestão simplificada e automatizada de coletas',
                'Canal direto e seguro com mães doadoras',
                'Relatórios em conformidade com normas sanitárias',
                'Suporte dedicado para equipes e técnicos'
            ]"

            :progresso="true"
            :etapaAtual="1"
            :quantidadeEtapas="4"

            :dados-footer="[
                'Ambiente Seguro Institucional',
                'Redes BLH Brasil'
            ]"
        />

        <!-- Formulário -->
        <div class="w-full min-w-0 flex-1 lg:w-1/2">
            <CriacaoConta />
        </div>

    </main>
</template>
