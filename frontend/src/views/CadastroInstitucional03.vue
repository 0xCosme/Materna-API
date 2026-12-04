<script setup>
import InformacaoEndereco from '@/components/cadastroInstitucional03/InformacaoEndereco.vue'
import LateralEndereco from '@/components/cadastroInstitucional03/LateralEndereco.vue'
</script>

<template>
    <main class="flex min-h-screen w-full min-w-0 flex-col lg:flex-row">

        <!-- Lateral rosa -->
        <div class="w-full min-w-0 lg:sticky lg:top-0 lg:h-screen lg:w-[42%] lg:flex-none">
            <LateralEndereco
                :titulo="`Junte-se à maior
                rede de bancos de
            leite humano`"

                :descricao="`Cadastre sua instituição para modernizar
                gendamentos, acompanhar doadoras em tempo
                real e otimizar coletas.`"

                :informacoes="[
                    'Gestão simplificada e automatizada de coletas',
                    'Canal direto e seguro com mães doadoras',
                    'Relatórios em conformidade com normas sanitárias',
                    'Suporte dedicado para equipes e técnicos'
                ]"

                :progresso="true"
                :etapaAtual="3"
                :quantidadeEtapas="4"

                :dados-footer="[
                    'Ambiente Seguro Institucional',
                    'Redes BLH Brasil'
                ]"
            />
        </div>

        <!-- Formulário -->
        <div class="w-full min-w-0 flex-1">
            <InformacaoEndereco />
        </div>

    </main>
</template>
