<script setup>
import { urlDaImagem } from '@/composable/urlDaImagem'
import { atualizarFuncionario, buscarFuncionariosInstituicao, cadastrarFuncionario } from '@/services/funcionarioService'
import { buscarMinhaInstituicao, atualizarInstituicao } from '@/services/instituicaoService'
import { onMounted, ref } from 'vue'

const carregandoCEP = ref(false)
const erroCEP = ref('')
const modalInstituicao = ref(false)
const modalResponsavel = ref(false)
const modalUsuario = ref(false)
const idColeta = ref(null)

const senhaResponsavel = ref('')
const confirmarSenhaResponsavel = ref('')
const mostrarSenhaResponsavel = ref(false)
const mostrarConfirmarSenhaResponsavel = ref(false)

const {
    campoArquivo,
    arquivoImagem,
    previewImagem,
    receberImagem,
    enviarImagem
} = urlDaImagem()

const instituicao = ref({
    id: null,
    nome: '',
    cnpj: '',
    telefone: '',
    email: '',
})

const instituicaoRascunho = ref({ ...instituicao.value })

const responsavel = ref({
    id: null,
    nome: '',
    cargo: '',
    cpf: '',
    telefone: '',
    email: '',
    nascimento: '',
})

const responsavelRascunho = ref({ ...responsavel.value })

const endereco = ref({
    cep: '',
    logradouro: '',
    numero: '',
    complemento: '',
    bairro: '',
    cidade: '',
    uf: '',
})

const enderecoRascunho = ref({ ...endereco.value })

const fotoInstituicaoRascunho = ref('')
const seletorFoto = ref(null)

const usuarios = ref([])
const usuariosRascunho = ref([])

const usuarioIndiceEdicao = ref(null)

const usuarioFormulario = ref({
    nome: '',
    email: '',
    cpf: '',
    telefone: '',
    data_nascimento: '',
    senha: '',
    confirmarSenha: '',
    tipo: 'Ativo',
})

const mostrarSenha = ref(false)
const mostrarConfirmarSenha = ref(false)

async function carregarInstituicao() {
    const dados = await buscarMinhaInstituicao()

    if (!dados) {
        console.error('Não foi possível carregar os dados da instituição.')
        return
    }

    idColeta.value = dados.id_coleta

    instituicao.value = {
        id: dados.id,
        nome: dados.nome ?? '',
        cnpj: dados.cnpj ?? '',
        telefone: dados.telefone ?? '',
        email: dados.email ?? '',
    }

    instituicaoRascunho.value = { ...instituicao.value }

    endereco.value = {
        cep: formatarCEP(dados.cep),
        logradouro: dados.logradouro ?? '',
        numero: dados.numero ?? '',
        complemento: dados.complemento ?? '',
        bairro: dados.bairro ?? '',
        cidade: dados.cidade ?? '',
        uf: dados.sigla_estado ?? '',
    }

    enderecoRascunho.value = { ...endereco.value }

    fotoInstituicaoRascunho.value = dados.foto ?? ''
}

async function carregarFuncionarios() {
    const dados = await buscarFuncionariosInstituicao()

    console.log('Funcionários da instituição:', dados)

    usuarios.value = dados.map(funcionario => {
        const nome = funcionario.nome ?? ''

        const iniciais = nome
            .split(/\s+/)
            .filter(Boolean)
            .slice(0, 2)
            .map(parte => parte[0])
            .join('')
            .toUpperCase()

        return {
            id: funcionario.id,
            iniciais,
            nome,
            email: funcionario.email ?? '',
            tipo: Number(funcionario.adm) === 1
                ? 'Administrador'
                : 'Ativo',
        }
    })

    usuariosRascunho.value = usuarios.value.map(usuario => ({ ...usuario }))

    
    const principal = dados.find(
        funcionario => Number(funcionario.adm) === 1
    )
    console.log('Data original da API:', principal?.data_nascimento)
    if (!principal) return

    const dataNascimento = principal.data_nascimento
        ? new Date(principal.data_nascimento).toLocaleDateString('pt-BR', {
            timeZone: 'UTC'
        })
        : ''

    responsavel.value = {
        id: principal.id,
        nome: principal.nome ?? '',
        email: principal.email ?? '',
        telefone: principal.telefone ?? '',
        cpf: principal.cpf ?? '',
        nascimento: dataNascimento,
        cargo: 'Administrador',
    }
    console.log('Data exibida no formulário:', responsavel.value.nascimento)
    responsavelRascunho.value = { ...responsavel.value }
}

onMounted(() => {
    carregarInstituicao()
    carregarFuncionarios()
})

function formatarCEP(valor) {
    return String(valor ?? '')
        .replace(/\D/g, '')
        .slice(0, 8)
        .replace(/^(\d{5})(\d)/, '$1-$2')
}

async function buscarEnderecoPorCEP() {
    const cep = enderecoRascunho.value.cep.replace(/\D/g, '')

    erroCEP.value = ''

    if (cep.length !== 8) return

    carregandoCEP.value = true

    try {
        const resposta = await fetch(
            `https://viacep.com.br/ws/${cep}/json/`
        )

        if (!resposta.ok) {
            throw new Error('Não foi possível consultar o CEP.')
        }

        const dados = await resposta.json()

        console.log('Resposta do ViaCEP:', dados)

        if (dados.erro) {
            throw new Error('CEP não encontrado.')
        }

        enderecoRascunho.value.logradouro = dados.logradouro ?? ''
        enderecoRascunho.value.bairro = dados.bairro ?? ''
        enderecoRascunho.value.cidade = dados.localidade ?? ''
        enderecoRascunho.value.uf = dados.uf ?? ''

    } catch (erro) {
        console.error('Erro ao consultar CEP:', erro)
        erroCEP.value = erro.message || 'Não foi possível localizar esse CEP.'
    } finally {
        carregandoCEP.value = false
    }
}

function atualizarCEP(event) {
    enderecoRascunho.value.cep = formatarCEP(event.target.value)
    buscarEnderecoPorCEP()
}

function formatarCNPJ(valor) {
    return String(valor ?? '')
        .replace(/\D/g, '')
        .slice(0, 14)
        .replace(/^(\d{2})(\d)/, '$1.$2')
        .replace(/^(\d{2})\.(\d{3})(\d)/, '$1.$2.$3')
        .replace(/\.(\d{3})(\d)/, '.$1/$2')
        .replace(/(\d{4})(\d)/, '$1-$2')
}

async function salvar() {
    if (!instituicao.value.id) {
        alert('Não foi possível identificar a instituição.')
        return
    }

    let foto = fotoInstituicaoRascunho.value

if (arquivoImagem.value) {
    try {
        foto = await enviarImagem()

        if (!foto) {
            alert('Não foi possível enviar a foto.')
            return
        }
    } catch (erro) {
        console.error('Erro ao enviar imagem:', erro)
        alert('Não foi possível enviar a foto.')
        return
    }
}

    const dadosInstituicao = {
        nome: instituicaoRascunho.value.nome,
        cnpj: instituicaoRascunho.value.cnpj,
        telefone: instituicaoRascunho.value.telefone.replace(/\D/g, ''),
        email: instituicaoRascunho.value.email,
        foto: foto,
        id_coleta: idColeta.value,

        cep: enderecoRascunho.value.cep,
        logradouro: enderecoRascunho.value.logradouro,
        numero: enderecoRascunho.value.numero,
        complemento: enderecoRascunho.value.complemento,
        bairro: enderecoRascunho.value.bairro,
        cidade: enderecoRascunho.value.cidade,
        sigla_estado: enderecoRascunho.value.uf,
    }
console.log('DADOS DA INSTITUIÇÃO:', instituicao.value)
console.log('ID DA COLETA:', idColeta.value)
console.log('ENDEREÇO ENVIADO:', {
    cep: enderecoRascunho.value.cep,
    logradouro: enderecoRascunho.value.logradouro,
    numero: enderecoRascunho.value.numero,
    bairro: enderecoRascunho.value.bairro,
    cidade: enderecoRascunho.value.cidade,
    uf: enderecoRascunho.value.uf
})
console.log('PAYLOAD COMPLETO:', dadosInstituicao)
    const resposta = await atualizarInstituicao(
        instituicao.value.id,
        dadosInstituicao
    )

    if (!resposta || !resposta.status) {
        console.error('Erro ao atualizar instituição:', resposta)
        alert('Não foi possível atualizar os dados da instituição.')
        return
    }

    fotoInstituicaoRascunho.value = foto
    arquivoImagem.value = null

    if (campoArquivo.value) {
        campoArquivo.value.value = ''
    }

    instituicao.value = { ...instituicaoRascunho.value }
    endereco.value = { ...enderecoRascunho.value }

    alert('Dados da instituição atualizados com sucesso!')

    if (resposta && resposta.status) {
        window.location.reload()
    }
}

function abrirEditarInstituicao() {
    instituicaoRascunho.value = { ...instituicao.value }
    modalInstituicao.value = true
}

function confirmarInstituicao() {
    instituicao.value = { ...instituicaoRascunho.value }
    modalInstituicao.value = false
}

function cancelarInstituicao() {
    instituicaoRascunho.value = { ...instituicao.value }
    modalInstituicao.value = false
}

function abrirEditarResponsavel() {
    responsavelRascunho.value = { ...responsavel.value }

    senhaResponsavel.value = ''
    confirmarSenhaResponsavel.value = ''

    mostrarSenhaResponsavel.value = false
    mostrarConfirmarSenhaResponsavel.value = false

    modalResponsavel.value = true
}

function confirmarResponsavel() {
    responsavel.value = { ...responsavelRascunho.value }
    modalResponsavel.value = false
}

function cancelarResponsavel() {
    responsavelRascunho.value = { ...responsavel.value }

    senhaResponsavel.value = ''
    confirmarSenhaResponsavel.value = ''

    mostrarSenhaResponsavel.value = false
    mostrarConfirmarSenhaResponsavel.value = false

    modalResponsavel.value = false
}

function selecionarFoto(event) {
    const arquivo = event.target.files?.[0]
    if (!arquivo) return

    if (!['image/png', 'image/jpeg'].includes(arquivo.type)) {
        alert('Selecione uma imagem PNG ou JPG.')
        event.target.value = ''
        return
    }

    receberImagem(arquivo)
}

function removerFoto() {
    fotoInstituicaoRascunho.value = ''
    arquivoImagem.value = null

    if (campoArquivo.value) {
        campoArquivo.value.value = ''
    }
}
function removerUsuario(indice) {
    usuariosRascunho.value.splice(indice, 1)
}

function abrirAdicionarUsuario() {
    usuarioIndiceEdicao.value = null

    usuarioFormulario.value = {
        nome: '',
        email: '',
        cpf: '',
        telefone: '',
        data_nascimento: '',
        senha: '',
        confirmarSenha: '',
        tipo: 'Ativo',
    }

    mostrarSenha.value = false
    mostrarConfirmarSenha.value = false
    modalUsuario.value = true
}

function abrirEditarUsuario(usuario, indice) {
    usuarioIndiceEdicao.value = indice

    usuarioFormulario.value = {
        nome: usuario.nome,
        email: usuario.email,
        cpf: usuario.cpf ?? '',
        telefone: usuario.telefone ?? '',
        senha: '',
        confirmarSenha: '',
        tipo: usuario.tipo,
    }

    modalUsuario.value = true
}

async function salvarUsuario() {
    const nome = usuarioFormulario.value.nome.trim()
    const email = usuarioFormulario.value.email.trim()
    const cpf = formatarCPF(usuarioFormulario.value.cpf)
    const telefone = usuarioFormulario.value.telefone.replace(/\D/g, '')

    if (!nome || !email || !cpf || !telefone) {
        alert('Preencha todos os campos obrigatórios.')
        return
    }

    const iniciais = nome
        .split(/\s+/)
        .filter(Boolean)
        .slice(0, 2)
        .map(parte => parte[0])
        .join('')
        .toUpperCase()

    if (usuarioIndiceEdicao.value === null) {

        if (!usuarioFormulario.value.data_nascimento) {
            alert('Informe a data de nascimento.')
            return
        }

        if (!usuarioFormulario.value.senha) {
            alert('Informe uma senha provisória.')
            return
        }

        if (usuarioFormulario.value.senha !== usuarioFormulario.value.confirmarSenha) {
            alert('As senhas não coincidem.')
            return
        }

        if (!instituicao.value.id) {
            alert('Não foi possível identificar a instituição.')
            return
        }

        const dadosFuncionario = {
            nome,
            cpf,
            data_nascimento: usuarioFormulario.value.data_nascimento,
            email,
            adm: false,
            senha: usuarioFormulario.value.senha,
            telefone,
            id_instituicao: instituicao.value.id,
        }

        const resposta = await cadastrarFuncionario(dadosFuncionario)

        if (!resposta || !resposta.status) {
            alert('Não foi possível cadastrar o funcionário.')
            console.error('Erro ao cadastrar funcionário:', resposta)
            return
        }

        await carregarFuncionarios()

        modalUsuario.value = false

        alert('Funcionário cadastrado com sucesso!')

        return
    }

    // EDITAR FUNCIONÁRIO
    const usuario = usuariosRascunho.value[usuarioIndiceEdicao.value]

    usuario.iniciais = iniciais
    usuario.nome = nome
    usuario.email = email
    usuario.cpf = cpf
    usuario.telefone = usuarioFormulario.value.telefone

    modalUsuario.value = false
}

function formatarDataParaApi(data) {
    if (!data) return ''

    const partes = data.split('/')

    if (partes.length !== 3) return ''

    const [dia, mes, ano] = partes

    if (!dia || !mes || !ano) return ''

    return `${ano}-${mes.padStart(2, '0')}-${dia.padStart(2, '0')}`
}

function formatarCPF(valor) {
    return valor
        .replace(/\D/g, '')
        .slice(0, 11)
        .replace(/(\d{3})(\d)/, '$1.$2')
        .replace(/(\d{3})(\d)/, '$1.$2')
        .replace(/(\d{3})(\d{1,2})$/, '$1-$2')
}

</script>

<template>
    <main class="min-h-full w-full bg-[#F8FAFC] p-[30px]">
        <section class="flex flex-col gap-[16px]">
            <article class="rounded-[10px] border border-[#E4E7EC] bg-white p-[20px]">
                <header class="flex items-center justify-between pb-[14px]">
                    <div class="flex items-center gap-[8px] text-[13px] font-semibold text-[#475569]">
                        <span class="flex h-[16px] w-[16px] items-center justify-center rounded-[4px] bg-[#FFF0F2] text-materna">
                            <svg viewBox="0 0 16 16" class="h-[11px] w-[11px]" fill="none" stroke="currentColor" stroke-width="1.4">
                                <path d="M3 14V4h10v10M5 14V7h6v7M1.5 14h13M6 10h1M9 10h1M6 12h1M9 12h1M5 4V2h6v2"/>
                            </svg>
                        </span>
                        Dados da instituição
                    </div>
                    <button type="button" @click="abrirEditarInstituicao"
                        class="flex h-[30px] items-center gap-[6px] rounded-[7px] border border-[#F0D1D5] bg-[#FFF7F8] px-[10px] text-[11px] font-medium text-materna">
                        <span class="text-[14px]">✎</span>
                        Editar
                    </button>
                </header>

                <div class="flex items-center gap-[10px] rounded-[8px] border border-[#E8EBEF] p-[10px]">
                    <div class="flex h-[48px] w-[48px] shrink-0 items-center justify-center rounded-[8px] bg-[#F1F4F5]">
                        <img v-if="previewImagem || fotoInstituicaoRascunho" :src="previewImagem || fotoInstituicaoRascunho" alt="Logotipo da instituição" class="h-full w-full rounded-[8px] object-cover" />
                        <span v-else class="h-[18px] w-[18px] rotate-45 rounded-[3px] bg-materna"></span>
                    </div>
                    <div class="min-w-0">
                        <p class="text-[11px] font-semibold text-[#475569]">Logotipo ou foto da instituição</p>
                        <p class="mt-[2px] text-[9px] text-[#94A3B8]">PNG, JPG ou PDF. Comprimento recomendado: 500x500px.</p>
                        <input ref="campoArquivo" type="file" accept="image/png,image/jpeg" class="hidden" @change="selecionarFoto" />
                        <button type="button" @click="campoArquivo?.click()" class="mt-[5px] flex h-[20px] items-center gap-[5px] rounded-[5px] border border-[#F0D1D5] px-[7px] text-[9px] text-materna">
                            <span>⌁</span> Alterar foto
                        </button>
                    </div>
                    <button type="button" @click="removerFoto" class="ml-[40px] h-[20px] rounded-[5px] border border-[#E8EBEF] px-[7px] text-[9px] text-[#64748B]">Remover</button>
                </div>

                <div class="mt-[16px] grid gap-x-[20px] gap-y-[12px]">
                    <label class="text-[10px] text-[#94A3B8]">Nome da instituição
                        <input v-model="instituicao.nome" disabled
                            class="mt-[4px] h-[36px] w-full rounded-[7px] border border-[#EEF0F3] px-[10px] text-[11px] text-[#475569] outline-none focus:border-materna disabled:cursor-not-allowed disabled:bg-[#F8FAFC]" />
                    </label>
                    <div class="grid grid-cols-1 gap-[16px] md:grid-cols-2">
                        <label class="text-[10px] text-[#94A3B8]">CNPJ
                            <input v-model="instituicao.cnpj" disabled
                                class="mt-[4px] h-[36px] w-full rounded-[7px] border border-[#EEF0F3] px-[10px] text-[11px] text-[#475569] outline-none focus:border-materna disabled:cursor-not-allowed disabled:bg-[#F8FAFC]" />
                        </label>
                        <label class="text-[10px] text-[#94A3B8]">Telefone
                            <input v-model="instituicao.telefone" disabled
                                class="mt-[4px] h-[36px] w-full rounded-[7px] border border-[#EEF0F3] px-[10px] text-[11px] text-[#475569] outline-none focus:border-materna disabled:cursor-not-allowed disabled:bg-[#F8FAFC]" />
                        </label>
                    </div>
                    <label class="text-[10px] text-[#94A3B8]">E-mail da instituição
                        <input v-model="instituicao.email" disabled
                            class="mt-[4px] h-[36px] w-full rounded-[7px] border border-[#EEF0F3] px-[10px] text-[11px] text-[#475569] outline-none focus:border-materna disabled:cursor-not-allowed disabled:bg-[#F8FAFC]" />
                    </label>
                </div>
            </article>

            <article class="rounded-[10px] border border-[#E4E7EC] bg-white p-[20px]">
                <header class="flex items-center justify-between">
                    <div class="flex items-center gap-[8px] text-[12px] font-semibold text-[#475569]">
                        <span class="text-materna">♙</span>
                        Dados do responsável
                    </div>
                    <button type="button" @click="abrirEditarResponsavel"
                        class="flex h-[30px] items-center gap-[6px] rounded-[7px] border border-[#F0D1D5] bg-[#FFF7F8] px-[10px] text-[11px] font-medium text-materna">
                        <span>✎</span> Editar responsável
                    </button>
                </header>

                <div class="mt-[12px] rounded-[7px] border border-[#E5E7EB] p-[14px]">
                <div class="grid grid-cols-1 items-center gap-[12px] md:grid-cols-[70px_minmax(0,1fr)_minmax(0,1fr)]">
                    <div class="flex h-[48px] w-[48px] items-center justify-center rounded-full bg-[#FFE7EA] text-[13px] font-semibold text-materna">{{ responsavel.nome.split(' ').map(p => p[0]).slice(0, 2).join('').toUpperCase() }}</div>
                    <label class="min-w-0 text-[9px] text-[#94A3B8]">Nome completo
                        <input v-model="responsavel.nome" disabled
                            class="mt-[4px] block h-[36px] w-full rounded-[7px] border border-[#EEF0F3] px-[10px] text-[11px] text-[#475569] outline-none focus:border-materna disabled:cursor-not-allowed disabled:bg-[#F8FAFC]" />
                    </label>
                    <label class="min-w-0 text-[9px] text-[#94A3B8]">Telefone direto
                        <input v-model="responsavel.telefone" disabled
                            class="mt-[4px] block h-[36px] w-full rounded-[7px] border border-[#EEF0F3] px-[10px] text-[11px] text-[#475569] outline-none focus:border-materna disabled:cursor-not-allowed disabled:bg-[#F8FAFC]" />
                    </label>
                </div>

                <div class="mt-[10px] grid grid-cols-1 gap-x-[16px] gap-y-[10px] md:grid-cols-2">
                    <label class="text-[9px] text-[#94A3B8]">CPF
                        <input v-model="responsavel.cpf" disabled
                            class="mt-[4px] block h-[36px] w-full rounded-[7px] border border-[#EEF0F3] px-[10px] text-[11px] text-[#475569] outline-none focus:border-materna disabled:cursor-not-allowed disabled:bg-[#F8FAFC]" />
                    </label>
                    <label class="text-[9px] text-[#94A3B8]">Data de nascimento
                        <input v-model="responsavel.nascimento" disabled
                            class="mt-[4px] block h-[36px] w-full rounded-[7px] border border-[#EEF0F3] px-[10px] text-[11px] text-[#475569] outline-none focus:border-materna disabled:cursor-not-allowed disabled:bg-[#F8FAFC]" />
                    </label>
                    <label class="text-[9px] text-[#94A3B8]">Cargo
                        <input v-model="responsavel.cargo" disabled
                            class="mt-[4px] block h-[36px] w-full rounded-[7px] border border-[#EEF0F3] px-[10px] text-[11px] text-[#475569] outline-none focus:border-materna disabled:cursor-not-allowed disabled:bg-[#F8FAFC]" />
                    </label>
                    <label class="text-[9px] text-[#94A3B8]">E-mail corporativo
                        <input v-model="responsavel.email" disabled
                            class="mt-[4px] block h-[36px] w-full rounded-[7px] border border-[#EEF0F3] px-[10px] text-[11px] text-[#475569] outline-none focus:border-materna disabled:cursor-not-allowed disabled:bg-[#F8FAFC]" />
                    </label>
                    </div>
                </div>
            </article>

            <article class="rounded-[10px] border border-[#E4E7EC] bg-white p-[20px]">
                <header class="flex items-center gap-[8px] pb-[12px] text-[12px] font-semibold text-[#475569]">
                    <span class="text-materna">●</span> Endereço
                </header>
                <div class="grid grid-cols-1 gap-x-[16px] gap-y-[12px] md:grid-cols-2">
                    <label class="text-[10px] text-[#94A3B8]">CEP
                        <input 
                            :value="enderecoRascunho.cep"
                            @input="atualizarCEP"
                            maxlength="9"
                            placeholder="00000-000"
                        class="mt-[4px] h-[36px] w-full rounded-[7px] border border-[#EEF0F3] px-[10px] text-[11px] text-[#475569] outline-none" />
                    
                        <span v-if="carregandoCEP" class="mt-1 block text-[9px] text-[#94A3B8]">
                            Consultando CEP...
                        </span>

                        <span v-if="erroCEP" class="mt-1 block text-[9px] text-red-500">
                            {{ erroCEP }}
                        </span>
                    </label>
                    <label class="text-[10px] text-[#94A3B8]">Logradouro
                        <input v-model="enderecoRascunho.logradouro" class="mt-[4px] h-[36px] w-full rounded-[7px] border border-[#EEF0F3] px-[10px] text-[11px] text-[#475569] outline-none" />
                    </label>
                    <label class="text-[10px] text-[#94A3B8]">Número
                        <input v-model="enderecoRascunho.numero" class="mt-[4px] h-[36px] w-full rounded-[7px] border border-[#EEF0F3] px-[10px] text-[11px] text-[#475569] outline-none" />
                    </label>
                    <label class="text-[10px] text-[#94A3B8]">Complemento
                        <input v-model="enderecoRascunho.complemento" class="mt-[4px] h-[36px] w-full rounded-[7px] border border-[#EEF0F3] px-[10px] text-[11px] text-[#475569] outline-none" />
                    </label>
                    <label class="text-[10px] text-[#94A3B8]">Bairro
                        <input v-model="enderecoRascunho.bairro" class="mt-[4px] h-[36px] w-full rounded-[7px] border border-[#EEF0F3] px-[10px] text-[11px] text-[#475569] outline-none" />
                    </label>
                    <div class="grid grid-cols-[minmax(0,1fr)_70px] gap-[12px]">
                        <label class="text-[10px] text-[#94A3B8]">Cidade
                            <input v-model="enderecoRascunho.cidade" class="mt-[4px] h-[36px] w-full rounded-[7px] border border-[#EEF0F3] px-[10px] text-[11px] text-[#475569] outline-none" />
                        </label>
                        <label class="text-[10px] text-[#94A3B8]">UF
                            <input v-model="enderecoRascunho.uf" class="mt-[4px] h-[36px] w-full rounded-[7px] border border-[#EEF0F3] px-[10px] text-[11px] text-[#475569] outline-none" />
                        </label>
                    </div>
                </div>
            </article>

            <article class="rounded-[10px] border border-[#E4E7EC] bg-white p-[20px]">
                <header class="flex items-center gap-[8px] text-[12px] font-semibold text-[#475569]">
                    <span class="text-materna">◷</span> Horário de atendimento
                </header>
                <div class="mt-[10px]">
                    <p class="text-[10px] text-[#94A3B8]">Horário</p>
                    <p class="mt-[5px] text-[11px] text-[#475569]">Seg - Sex, 08:00 - 17:00</p>
                </div>
            </article>

            <article class="rounded-[10px] border border-[#E4E7EC] bg-white p-[20px]">
                <header class="flex items-center justify-between">
                    <div>
                        <div class="flex items-center gap-[8px] text-[12px] font-semibold text-[#475569]">
                            <span class="text-materna">♙</span> Usuários com Acesso ao Sistema
                        </div>
                        <p class="mt-[2px] text-[9px] text-[#94A3B8]">Gerencie os usuários que possuem acesso ao painel institucional.</p>
                    </div>
                    <button type="button" @click="abrirAdicionarUsuario" class="h-[32px] rounded-[7px] bg-materna px-[12px] text-[11px] font-medium text-white">+ Adicionar Usuário</button>
                </header>

                <div class="mt-[14px] overflow-hidden rounded-[8px] border border-[#E8EBEF]">
                    <div v-for="(usuario, indice) in usuariosRascunho" :key="usuario.email"
                        class="grid h-[48px] grid-cols-[52px_1fr_1fr_100px_50px] items-center border-b border-[#EEF0F3] px-[12px] last:border-b-0">
                        <div class="flex h-[32px] w-[32px] items-center justify-center rounded-full bg-[#FFE7EA] text-[10px] font-semibold text-materna">{{ usuario.iniciais }}</div>
                        <div class="text-[10px] font-semibold text-[#475569]">{{ usuario.nome }}</div>
                        <div class="text-[9px] text-[#94A3B8]">{{ usuario.email }}</div>
                        <div>
                            <span class="rounded-full bg-[#E8F7F3] px-[8px] py-[3px] text-[9px] text-[#4A9A84]">{{ usuario.tipo }}</span>
                        </div>
                        <div class="flex justify-end gap-[8px] text-[#94A3B8]">
                            <button type="button" title="Editar" @click="abrirEditarUsuario(usuario, indice)" class="text-[13px]">✎</button>
                            <button type="button" title="Remover funcionário" aria-label="Remover funcionário" @click="removerUsuario(indice)" class="flex h-[24px] w-[24px] items-center justify-center rounded-[6px] text-[#94A3B8] transition-colors hover:bg-[#FFF1F2] hover:text-materna">
                                <svg width="14" height="14" viewBox="0 0 14 14" fill="none" aria-hidden="true">
                                    <path d="M2.5 3.5H11.5M5 3.5V2.5H9V3.5M3.5 3.5L4 11.5H10L10.5 3.5M5.5 6V9M8.5 6V9" stroke="currentColor" stroke-width="1.2" stroke-linecap="round" stroke-linejoin="round"/>
                                </svg>
                            </button>
                        </div>
                    </div>
                </div>
            </article>
        </section>

        <div class="flex justify-end pt-[16px]">
            <button type="button" @click="salvar"
                class="h-[38px] w-[74px] rounded-[7px] bg-materna text-[12px] font-semibold text-white">
                Salvar
            </button>
        </div>

        <div v-if="modalInstituicao" class="fixed inset-0 z-50 flex items-center justify-center bg-slate-900/30 p-[20px]">
            <section class="w-full max-w-[560px] rounded-[12px] bg-white shadow-xl">
                <header class="flex items-center justify-between border-b border-borda px-[20px] py-[16px]">
                    <h2 class="text-[15px] font-semibold text-[#475569]">Editar dados da instituição</h2>
                    <button type="button" @click="modalInstituicao = false" class="grid h-[30px] w-[30px] place-items-center rounded-full text-[18px] text-[#94A3B8] hover:bg-slate-50">×</button>
                </header>
                <div class="grid grid-cols-1 gap-[12px] p-[20px] md:grid-cols-2">
                    <label class="text-[10px] text-[#94A3B8] md:col-span-2">Nome da instituição
                        <input v-model="instituicaoRascunho.nome" class="mt-[4px] h-[40px] w-full rounded-[7px] border border-borda px-[10px] text-[12px] text-[#475569] outline-none focus:border-materna" />
                    </label>
                    <label class="text-[10px] text-[#94A3B8]">CNPJ
                        <input 
                        :value="instituicaoRascunho.cnpj"
                        @input="instituicaoRascunho.cnpj = formatarCNPJ($event.target.value)"
                        maxlength="18"
                        class="mt-[4px] h-[40px] w-full rounded-[7px] border border-borda px-[10px] text-[12px] text-[#475569] outline-none focus:border-materna" />
                    </label>
                    <label class="text-[10px] text-[#94A3B8]">Telefone
                        <input v-model="instituicaoRascunho.telefone" class="mt-[4px] h-[40px] w-full rounded-[7px] border border-borda px-[10px] text-[12px] text-[#475569] outline-none focus:border-materna" />
                    </label>
                    <label class="text-[10px] text-[#94A3B8] md:col-span-2">E-mail da instituição
                        <input v-model="instituicaoRascunho.email" type="email" class="mt-[4px] h-[40px] w-full rounded-[7px] border border-borda px-[10px] text-[12px] text-[#475569] outline-none focus:border-materna" />
                    </label>
                </div>
                <footer class="flex justify-end gap-[8px] border-t border-borda px-[20px] py-[14px]">
                    <button type="button" @click="cancelarInstituicao" class="h-[36px] rounded-[7px] border border-borda px-[14px] text-[12px] text-[#64748B]">Cancelar</button>
                    <button type="button" @click="confirmarInstituicao" class="h-[36px] rounded-[7px] bg-materna px-[14px] text-[12px] font-semibold text-white">Confirmar</button>
                </footer>
            </section>
        </div>

        <div v-if="modalResponsavel" class="fixed inset-0 z-50 flex items-center justify-center bg-slate-900/30 p-[20px]">
            <section class="w-full max-w-[560px] rounded-[12px] bg-white shadow-xl">
                <header class="flex items-center justify-between border-b border-borda px-[20px] py-[16px]">
                    <h2 class="text-[15px] font-semibold text-[#475569]">Editar responsável</h2>
                    <button type="button" @click="cancelarResponsavel" class="grid h-[30px] w-[30px] place-items-center rounded-full text-[18px] text-[#94A3B8] hover:bg-slate-50">×</button>
                </header>
                <div class="grid grid-cols-1 gap-[12px] p-[20px] md:grid-cols-2">
                    <label class="text-[10px] text-[#94A3B8] md:col-span-2">Nome completo
                        <input v-model="responsavelRascunho.nome" class="mt-[4px] h-[40px] w-full rounded-[7px] border border-borda px-[10px] text-[12px] text-[#475569] outline-none focus:border-materna" />
                    </label>
                    <label class="text-[10px] text-[#94A3B8]">CPF
                        <input v-model="responsavelRascunho.cpf" class="mt-[4px] h-[40px] w-full rounded-[7px] border border-borda px-[10px] text-[12px] text-[#475569] outline-none focus:border-materna" />
                    </label>
                    <label class="text-[10px] text-[#94A3B8]">Data de nascimento
                        <input v-model="responsavelRascunho.nascimento" class="mt-[4px] h-[40px] w-full rounded-[7px] border border-borda px-[10px] text-[12px] text-[#475569] outline-none focus:border-materna" />
                    </label>
                    <label class="text-[10px] text-[#94A3B8]">Telefone direto
                        <input v-model="responsavelRascunho.telefone" class="mt-[4px] h-[40px] w-full rounded-[7px] border border-borda px-[10px] text-[12px] text-[#475569] outline-none focus:border-materna" />
                    </label>
                    <label class="text-[10px] text-[#94A3B8]">Cargo
                        <input v-model="responsavelRascunho.cargo" class="mt-[4px] h-[40px] w-full rounded-[7px] border border-borda px-[10px] text-[12px] text-[#475569] outline-none focus:border-materna" />
                    </label>
                    <label class="text-[10px] text-[#94A3B8] md:col-span-2">E-mail corporativo
                        <input v-model="responsavelRascunho.email" type="email" class="mt-[4px] h-[40px] w-full rounded-[7px] border border-borda px-[10px] text-[12px] text-[#475569] outline-none focus:border-materna" />
                    </label>
                    <div class="grid grid-cols-1 gap-[12px]">
                        <label class="text-[10px] text-[#94A3B8]">Nova senha *
                            <div class="relative mt-[4px]">
                                <input
                                    v-model="senhaResponsavel"
                                    :type="mostrarSenhaResponsavel ? 'text' : 'password'"
                                    placeholder="Digite a nova senha"
                                    class="h-[40px] w-full rounded-[7px] border border-borda px-[10px] pr-[55px] text-[12px] text-[#475569] outline-none focus:border-materna"
                                />
                                <button
                                    type="button"
                                    @click="mostrarSenhaResponsavel = !mostrarSenhaResponsavel"
                                    class="absolute right-[10px] top-1/2 -translate-y-1/2 text-[10px] text-[#94A3B8]"
                                >
                                    {{ mostrarSenhaResponsavel ? 'Ocultar' : 'Mostrar' }}
                                </button>
                            </div>
                        </label>

                        <label class="text-[10px] text-[#94A3B8]">Confirmar nova senha *
                            <div class="relative mt-[4px]">
                                <input
                                    v-model="confirmarSenhaResponsavel"
                                    :type="mostrarConfirmarSenhaResponsavel ? 'text' : 'password'"
                                    placeholder="Confirme a nova senha"
                                    class="h-[40px] w-full rounded-[7px] border border-borda px-[10px] pr-[55px] text-[12px] text-[#475569] outline-none focus:border-materna"
                                />
                                <button
                                    type="button"
                                    @click="mostrarConfirmarSenhaResponsavel = !mostrarConfirmarSenhaResponsavel"
                                    class="absolute right-[10px] top-1/2 -translate-y-1/2 text-[10px] text-[#94A3B8]"
                                >
                                    {{ mostrarConfirmarSenhaResponsavel ? 'Ocultar' : 'Mostrar' }}
                                </button>
                            </div>
                        </label>
                    </div>
                </div>
                <footer class="flex justify-end gap-[8px] border-t border-borda px-[20px] py-[14px]">
                    <button type="button" @click="cancelarResponsavel" class="h-[36px] rounded-[7px] border border-borda px-[14px] text-[12px] text-[#64748B]">Cancelar</button>
                    <button type="button" @click="confirmarResponsavel" class="h-[36px] rounded-[7px] bg-materna px-[14px] text-[12px] font-semibold text-white">Confirmar</button>
                </footer>
            </section>
        </div>

        <div v-if="modalUsuario" class="fixed inset-0 z-50 flex items-center justify-center bg-slate-900/30 p-[20px]" @click.self="modalUsuario = false">
            <section class="w-full max-w-[640px] rounded-[14px] bg-white shadow-xl">
                <header class="flex items-start justify-between px-[34px] pb-[24px] pt-[26px]">
                    <div class="flex gap-[14px]">
                        <div class="flex h-[48px] w-[48px] shrink-0 items-center justify-center rounded-full bg-[#FFF1F2] text-materna">
                            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" aria-hidden="true">
                                <circle cx="9" cy="8" r="3" stroke="currentColor" stroke-width="1.7"/>
                                <path d="M3.5 18V16.5C3.5 13.74 5.74 11.5 8.5 11.5H9.5C12.26 11.5 14.5 13.74 14.5 16.5V18" stroke="currentColor" stroke-width="1.7" stroke-linecap="round"/>
                                <path d="M17 8V14M14 11H20" stroke="currentColor" stroke-width="1.7" stroke-linecap="round"/>
                            </svg>
                        </div>
                        <div>
                            <h2 class="text-[20px] font-bold text-[#1F2937]">
                                {{ usuarioIndiceEdicao === null ? 'Adicionar Novo Usuário' : 'Editar Usuário' }}
                            </h2>
                            <p class="mt-[6px] max-w-[430px] text-[13px] leading-[20px] text-[#64748B]">
                                Cadastre um novo colaborador para gerenciar e acessar o painel institucional
                            </p>
                        </div>
                    </div>
                    <button type="button" @click="modalUsuario = false" class="grid h-[36px] w-[36px] place-items-center rounded-full text-[28px] leading-none text-[#9CA3AF] hover:bg-slate-50">×</button>
                </header>

                <form class="px-[34px] pb-[26px]" @submit.prevent="salvarUsuario">
                    <div class="grid grid-cols-1 gap-[14px]">
                        <label class="text-[13px] font-semibold text-[#374151]">Nome Completo *
                            <input v-model="usuarioFormulario.nome" required placeholder="Ex: Mariana Silveira"
                                class="mt-[8px] h-[50px] w-full rounded-[10px] border border-[#DCE2E8] px-[14px] text-[13px] font-normal text-[#475569] outline-none placeholder:text-[#94A3B8] focus:border-materna" />
                        </label>

                        <label class="text-[13px] font-semibold text-[#374151]">E-mail Corporativo de Acesso *
                            <input v-model="usuarioFormulario.email" type="email" required placeholder="mariana.silveira@bancoleite-a.org.br"
                                class="mt-[8px] h-[50px] w-full rounded-[10px] border border-[#DCE2E8] px-[14px] text-[13px] font-normal text-[#475569] outline-none placeholder:text-[#94A3B8] focus:border-materna" />
                        </label>

                        <div class="flex flex-col gap-1.5">
                            <label
                                for="data_nascimento"
                                class="text-sm font-medium text-texto-claro"
                            >
                                Data de nascimento *
                            </label>

                            <input
                                id="data_nascimento"
                                type="date"
                                v-model="usuarioFormulario.data_nascimento"
                                required
                                class="w-full h-10 px-3 rounded-lg border border-borda bg-white text-sm text-texto-claro outline-none transition focus:border-materna focus:ring-2 focus:ring-materna/10"
                            />
                        </div>

                        <div class="grid grid-cols-1 gap-[14px] md:grid-cols-2">
                            <label class="text-[13px] font-semibold text-[#374151]">CPF *
                                <input
                                    :value="usuarioFormulario.cpf"
                                    @input="usuarioFormulario.cpf = formatarCPF($event.target.value)"
                                    required
                                    maxlength="14"
                                    placeholder="000.000.000-00"
                                    class="mt-[8px] h-[50px] w-full rounded-[10px] border border-[#DCE2E8] px-[14px] text-[13px] font-normal text-[#475569] outline-none placeholder:text-[#94A3B8] focus:border-materna" />
                            </label>
                            <label class="text-[13px] font-semibold text-[#374151]">Telefone / WhatsApp
                                <input v-model="usuarioFormulario.telefone" placeholder="(11) 90000-0000"
                                    class="mt-[8px] h-[50px] w-full rounded-[10px] border border-[#DCE2E8] px-[14px] text-[13px] font-normal text-[#475569] outline-none placeholder:text-[#94A3B8] focus:border-materna" />
                            </label>
                        </div>

                        <template v-if="usuarioIndiceEdicao === null">
                            <div class="grid grid-cols-1 gap-[14px] md:grid-cols-2">
                                <label class="text-[13px] font-semibold text-[#374151]">Senha Provisória *
                                    <div class="relative mt-[8px]">
                                        <input v-model="usuarioFormulario.senha" :type="mostrarSenha ? 'text' : 'password'" required
                                            class="h-[50px] w-full rounded-[10px] border border-[#DCE2E8] px-[14px] pr-[44px] text-[13px] font-normal text-[#475569] outline-none focus:border-materna" />
                                        <button type="button" @click="mostrarSenha = !mostrarSenha" class="absolute right-[14px] top-1/2 -translate-y-1/2 text-[#94A3B8]" aria-label="Mostrar senha">
                                            <svg width="18" height="18" viewBox="0 0 18 18" fill="none" aria-hidden="true">
                                                <path d="M1.5 9C3.33 5.67 6 4 9 4C12 4 14.67 5.67 16.5 9C14.67 12.33 12 14 9 14C6 14 3.33 12.33 1.5 9Z" stroke="currentColor" stroke-width="1.3"/>
                                                <circle cx="9" cy="9" r="2" stroke="currentColor" stroke-width="1.3"/>
                                            </svg>
                                        </button>
                                    </div>
                                </label>
                                <label class="text-[13px] font-semibold text-[#374151]">Confirmar Senha *
                                    <div class="relative mt-[8px]">
                                        <input v-model="usuarioFormulario.confirmarSenha" :type="mostrarConfirmarSenha ? 'text' : 'password'" required
                                            class="h-[50px] w-full rounded-[10px] border border-[#DCE2E8] px-[14px] pr-[44px] text-[13px] font-normal text-[#475569] outline-none focus:border-materna" />
                                        <button type="button" @click="mostrarConfirmarSenha = !mostrarConfirmarSenha" class="absolute right-[14px] top-1/2 -translate-y-1/2 text-[#94A3B8]" aria-label="Mostrar confirmação de senha">
                                            <svg width="18" height="18" viewBox="0 0 18 18" fill="none" aria-hidden="true">
                                                <path d="M1.5 9C3.33 5.67 6 4 9 4C12 4 14.67 5.67 16.5 9C14.67 12.33 12 14 9 14C6 14 3.33 12.33 1.5 9Z" stroke="currentColor" stroke-width="1.3"/>
                                                <circle cx="9" cy="9" r="2" stroke="currentColor" stroke-width="1.3"/>
                                            </svg>
                                        </button>
                                    </div>
                                </label>
                            </div>
                        </template>

                    </div>

                    <footer class="mt-[24px] flex justify-end gap-[12px]">
                        <button type="button" @click="modalUsuario = false" class="h-[44px] rounded-[8px] border border-borda px-[24px] text-[13px] font-medium text-[#64748B]">Cancelar</button>
                        <button type="submit" class="flex h-[44px] items-center gap-[8px] rounded-[8px] bg-materna px-[22px] text-[13px] font-semibold text-white">
                            <svg width="16" height="16" viewBox="0 0 16 16" fill="none" aria-hidden="true">
                                <path d="M8 14L2.5 3.5L5.5 5.5L8 1.5L10.5 5.5L13.5 3.5L8 14Z" stroke="currentColor" stroke-width="1.3" stroke-linejoin="round"/>
                                <path d="M8 6V11" stroke="currentColor" stroke-width="1.3" stroke-linecap="round"/>
                            </svg>
                            Salvar e Enviar Acesso
                        </button>
                    </footer>
                </form>
            </section>
        </div>
    </main>
</template>