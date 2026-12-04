-- ############################################################
-- MATERNA - DADOS DE DEMONSTRAÇÃO (TCC)
-- Banco: db_tech_bridge_materna
-- Pré-requisito: tabelas criadas e banco VAZIO.
--
-- SENHA DE TODOS OS USUÁRIOS: Materna@123
--
-- CONTA PRINCIPAL DA DEMO:
-- demo@materna.com / Materna@123
--
-- Todas as jornadas possuem 2 etapas institucionais.
-- Total no mobile: 3 etapas fixas + 2 institucionais.
-- ############################################################

USE db_tech_bridge_materna;

SET NAMES utf8mb4;

-- ============================================================
-- STATUS
-- ============================================================

INSERT INTO tbl_status_agendamento
(id, status)
VALUES
(1, 'Pendente'),
(2, 'Aceito'),
(3, 'Recusado'),
(4, 'Cancelado');

INSERT INTO tbl_status_documento_doadora
(id, status)
VALUES
(1, 'Pendente'),
(2, 'Aceito'),
(3, 'Recusado');

-- ============================================================
-- ESTADOS
-- ============================================================

INSERT INTO tbl_estado
(id, sigla)
VALUES
(1, 'SP');

-- ============================================================
-- CIDADES
-- ============================================================

INSERT INTO tbl_cidade
(id, nome, id_estado)
VALUES
(1, 'Barueri', 1),
(2, 'São Paulo', 1),
(3, 'Campinas', 1),
(4, 'Osasco', 1);

-- ============================================================
-- ENDEREÇOS
-- ============================================================

INSERT INTO tbl_endereco
(id, logradouro, cep, bairro, numero, complemento, latitude, longitude, id_cidade)
VALUES
(1, 'Alameda Rio Negro', '06454-000', 'Alphaville', '500', 'Térreo', -23.5057, -46.8493, 1),
(2, 'Avenida Paulista', '01310-100', 'Bela Vista', '1000', 'Bloco A', -23.561684, -46.655981, 2),
(3, 'Rua das Flores', '13010-000', 'Centro', '250', 'Sala 1', -22.90556, -47.06083, 3),
(4, 'Alameda Araguaia', '06455-000', 'Alphaville', '120', 'Apto 31', -23.5008, -46.8467, 1),
(5, 'Rua Antônio Agu', '06013-000', 'Centro', '300', 'Apto 21', -23.524, -46.791, 4),
(6, 'Rua das Acácias', '01311-000', 'Jardins', '150', 'Casa', -23.565, -46.66, 2),
(7, 'Rua das Rosas', '01312-000', 'Paraíso', '200', 'Apto 10', -23.57, -46.65, 2),
(8, 'Rua das Oliveiras', '13020-000', 'Taquaral', '500', 'Casa', -22.895, -47.04, 3),
(9, 'Rua Primavera', '13015-000', 'Centro', '700', 'Apto 30', -22.91, -47.062, 3),
(10, 'Alameda Madeira', '06454-050', 'Alphaville', '90', 'Casa', -23.503, -46.845, 1);

-- ============================================================
-- TELEFONES
-- ============================================================

INSERT INTO tbl_telefone
(id, numero)
VALUES
(1, '(11) 4100-0001'),
(2, '(11) 3000-0002'),
(3, '(19) 3000-0003'),
(4, '(11) 98000-0001'),
(5, '(11) 98000-0002'),
(6, '(11) 98000-0003'),
(7, '(11) 98000-0004'),
(8, '(11) 98000-0005'),
(9, '(19) 98000-0006'),
(10, '(11) 98000-0007'),
(11, '(11) 97000-0001'),
(12, '(11) 97000-0002'),
(13, '(19) 97000-0003');

-- ============================================================
-- TIPOS DE COLETA
-- ============================================================

INSERT INTO tbl_tipo_coleta
(id, tipo)
VALUES
(1, 'Coleta domiciliar'),
(2, 'Coleta no banco de leite'),
(3, 'Coleta domiciliar e no banco de leite');

-- ============================================================
-- INSTITUIÇÕES
-- ============================================================

INSERT INTO tbl_instituicao
(id, nome, cnpj, email, foto, id_coleta, id_endereco)
VALUES
(1, 'Banco de Leite de Barueri', '11.111.111/0001-11', 'contato@bancobarueri.com.br', 'https://placehold.co/800x600/f06292/ffffff/png?text=Banco+Barueri', 3, 1),
(2, 'Banco de Leite Central de São Paulo', '22.222.222/0001-22', 'contato@bancosp.com.br', 'https://placehold.co/800x600/ec407a/ffffff/png?text=Banco+Central+SP', 2, 2),
(3, 'Banco de Leite Materno de Campinas', '33.333.333/0001-33', 'contato@bancocampinas.com.br', 'https://placehold.co/800x600/d81b60/ffffff/png?text=Banco+Campinas', 1, 3);

-- ============================================================
-- HORÁRIOS DE FUNCIONAMENTO
-- Dia 1 = segunda-feira | Dia 5 = sexta-feira
-- ============================================================

INSERT INTO tbl_horario_funcionamento
(id, dia, hora_inicio, hora_fim, id_instituicao)
VALUES
(1, 1, '08:00:00', '17:00:00', 1),
(2, 2, '08:00:00', '17:00:00', 1),
(3, 3, '08:00:00', '17:00:00', 1),
(4, 4, '08:00:00', '17:00:00', 1),
(5, 5, '08:00:00', '17:00:00', 1),

(6, 1, '08:00:00', '16:00:00', 2),
(7, 2, '08:00:00', '16:00:00', 2),
(8, 3, '08:00:00', '16:00:00', 2),
(9, 4, '08:00:00', '16:00:00', 2),
(10, 5, '08:00:00', '16:00:00', 2),

(11, 1, '07:00:00', '18:00:00', 3),
(12, 2, '07:00:00', '18:00:00', 3),
(13, 3, '07:00:00', '18:00:00', 3),
(14, 4, '07:00:00', '18:00:00', 3),
(15, 5, '07:00:00', '18:00:00', 3);

-- ============================================================
-- TELEFONES DAS INSTITUIÇÕES
-- ============================================================

INSERT INTO tbl_telefone_instituicao
(id, id_instituicao, id_telefone)
VALUES
(1, 1, 1),
(2, 2, 2),
(3, 3, 3);

-- ============================================================
-- FUNCIONÁRIOS
-- Senha: Materna@123
-- ============================================================

INSERT INTO tbl_funcionario
(id, nome, cpf, data_nascimento, email, adm, senha, sal, id_telefone, id_instituicao)
VALUES
(
    1,
    'Helena Barbosa',
    '123.456.789-09',
    '1985-03-14',
    'admin.barueri@materna.com',
    TRUE,
    '$2b$10$P15KVH6D3UQTxr/3Fo7jfOC4crcWsG1ljA02I9o7Ro5YnXZKhaDP.',
    '$2b$10$P15KVH6D3UQTxr/3Fo7jfO',
    11,
    1
),
(
    2,
    'Ricardo Tavares',
    '234.567.891-73',
    '1980-07-22',
    'admin.sp@materna.com',
    TRUE,
    '$2b$10$P15KVH6D3UQTxr/3Fo7jfOC4crcWsG1ljA02I9o7Ro5YnXZKhaDP.',
    '$2b$10$P15KVH6D3UQTxr/3Fo7jfO',
    12,
    2
),
(
    3,
    'Patrícia Gomes',
    '345.678.912-28',
    '1988-11-05',
    'admin.campinas@materna.com',
    TRUE,
    '$2b$10$P15KVH6D3UQTxr/3Fo7jfOC4crcWsG1ljA02I9o7Ro5YnXZKhaDP.',
    '$2b$10$P15KVH6D3UQTxr/3Fo7jfO',
    13,
    3
);

-- ============================================================
-- CAMPANHAS
-- ============================================================

INSERT INTO tbl_campanha
(id, titulo, descricao, foto, data_inicio, data_fim, is_ativo, id_instituicao, id_funcionario)
VALUES
(
    1,
    'Agosto Dourado',
    'Campanha de incentivo ao aleitamento materno e à doação de leite humano. Uma doadora pode alimentar até 10 bebês prematuros.',
    'https://placehold.co/800x600/ffb300/ffffff/png?text=Agosto+Dourado',
    '2026-08-01',
    '2026-12-31',
    TRUE,
    1,
    1
),
(
    2,
    'Doe leite, salve vidas',
    'Seu leite é a primeira vacina de um recém-nascido internado. Venha conhecer o banco de leite da sua região.',
    'https://placehold.co/800x600/ec407a/ffffff/png?text=Doe+Leite',
    '2026-10-01',
    '2027-01-31',
    TRUE,
    1,
    1
),
(
    3,
    'Semana da Doação',
    'Durante a semana, a equipe realiza visitas guiadas e tira dúvidas sobre o processo de doação.',
    'https://placehold.co/800x600/8e24aa/ffffff/png?text=Semana+da+Doacao',
    '2026-11-01',
    '2026-12-31',
    TRUE,
    2,
    2
),
(
    4,
    'Mães que doam, vidas que crescem',
    'Histórias reais de doadoras e dos bebês que foram ajudados pelo banco de leite.',
    'https://placehold.co/800x600/d81b60/ffffff/png?text=Maes+que+Doam',
    '2026-09-01',
    '2027-02-28',
    TRUE,
    2,
    2
),
(
    5,
    'Seja uma doadora',
    'Cadastre-se pelo app Materna e comece sua jornada de doação em poucos passos.',
    'https://placehold.co/800x600/f06292/ffffff/png?text=Seja+Doadora',
    '2026-10-15',
    '2027-01-15',
    TRUE,
    3,
    3
),
(
    6,
    'Campanha de Inverno (encerrada)',
    'Campanha realizada durante o inverno para reforçar o estoque de leite.',
    'https://placehold.co/800x600/90a4ae/ffffff/png?text=Inverno',
    '2026-06-01',
    '2026-08-31',
    FALSE,
    3,
    3
);

-- ============================================================
-- JORNADAS
-- ============================================================

INSERT INTO tbl_jornada
(id, is_ativo, nome, descricao, id_instituicao)
VALUES
(
    1,
    TRUE,
    'Jornada de Doação de Leite Materno',
    'Envio de exames e agendamento da coleta de leite materno no Banco de Leite de Barueri.',
    1
),
(
    2,
    TRUE,
    'Jornada de Doação de Leite Materno',
    'Envio de exames e agendamento da coleta de leite materno no Banco de Leite Central de São Paulo.',
    2
),
(
    3,
    TRUE,
    'Jornada de Doação de Leite Materno',
    'Envio de exames e agendamento da coleta de leite materno no Banco de Leite Materno de Campinas.',
    3
);

-- ============================================================
-- ETAPAS INSTITUCIONAIS
--
-- Todas as instituições possuem somente duas etapas:
--
-- 1. Envio de exames
--    Obrigatória: SIM
--    Solicita arquivo: SIM
--    Agendável: NÃO
--    Documento institucional: NULL
--    Precisa de aprovação: NÃO
--
-- 2. Agendamento da coleta
--    Obrigatória: SIM
--    Solicita arquivo: NÃO
--    Agendável: SIM
--    Documento institucional: NULL
--    Precisa de aprovação: NÃO
-- ============================================================

INSERT INTO tbl_etapa
(
    id,
    titulo,
    descricao,
    ordem,
    documento,
    is_repetivel,
    is_agendavel,
    is_obrigatorio,
    is_solicita_arquivo,
    is_precisa_aprovacao,
    id_jornada
)
VALUES

-- Banco de Leite de Barueri

(
    4,
    'Envio de exames',
    'Envie os documentos dos seus exames.',
    1,
    NULL,
    FALSE,
    FALSE,
    TRUE,
    TRUE,
    FALSE,
    1
),
(
    7,
    'Agendamento da coleta',
    'Escolha uma data e um horário para a coleta de leite humano.',
    2,
    NULL,
    FALSE, -- is_repetivel: o aceite libera a próxima etapa
    TRUE,  -- is_agendavel
    TRUE,
    FALSE,
    FALSE,
    1
),

-- Banco de Leite Central de São Paulo

(
    11,
    'Envio de exames',
    'Envie os documentos dos seus exames.',
    1,
    NULL,
    FALSE,
    FALSE,
    TRUE,
    TRUE,
    FALSE,
    2
),
(
    14,
    'Agendamento da coleta',
    'Escolha uma data e um horário para a coleta de leite humano.',
    2,
    NULL,
    TRUE,
    TRUE,
    TRUE,
    FALSE,
    FALSE,
    2
),

-- Banco de Leite Materno de Campinas

(
    18,
    'Envio de exames',
    'Envie os documentos dos seus exames.',
    1,
    NULL,
    FALSE,
    FALSE,
    TRUE,
    TRUE,
    FALSE,
    3
),
(
    21,
    'Agendamento da coleta',
    'Escolha uma data e um horário para a coleta de leite humano.',
    2,
    NULL,
    TRUE,
    TRUE,
    TRUE,
    FALSE,
    FALSE,
    3
);

-- ============================================================
-- DOADORAS
-- Senha: Materna@123
-- ID 1: conta principal da demonstração, sem jornada vinculada.
-- ============================================================

INSERT INTO tbl_doadora
(
    id,
    nome,
    cpf,
    foto,
    data_nascimento,
    email,
    senha,
    sal,
    is_validado,
    id_endereco,
    id_telefone
)
VALUES
(
    1,
    'Demo Doadora',
    '456.789.123-64',
    NULL,
    '1994-04-12',
    'demo@materna.com',
    '$2b$10$P15KVH6D3UQTxr/3Fo7jfOC4crcWsG1ljA02I9o7Ro5YnXZKhaDP.',
    '$2b$10$P15KVH6D3UQTxr/3Fo7jfO',
    TRUE,
    4,
    4
),
(
    2,
    'Maria Silva',
    '567.891.234-82',
    'https://placehold.co/800x600/ba68c8/ffffff/png?text=Maria',
    '1992-05-10',
    'maria@materna.com',
    '$2b$10$P15KVH6D3UQTxr/3Fo7jfOC4crcWsG1ljA02I9o7Ro5YnXZKhaDP.',
    '$2b$10$P15KVH6D3UQTxr/3Fo7jfO',
    TRUE,
    5,
    5
),
(
    3,
    'Ana Oliveira',
    '678.912.345-82',
    'https://placehold.co/800x600/9575cd/ffffff/png?text=Ana',
    '1995-08-15',
    'ana@materna.com',
    '$2b$10$P15KVH6D3UQTxr/3Fo7jfOC4crcWsG1ljA02I9o7Ro5YnXZKhaDP.',
    '$2b$10$P15KVH6D3UQTxr/3Fo7jfO',
    TRUE,
    6,
    6
),
(
    4,
    'Juliana Costa',
    '789.123.456-64',
    'https://placehold.co/800x600/7986cb/ffffff/png?text=Juliana',
    '1991-03-12',
    'juliana@materna.com',
    '$2b$10$P15KVH6D3UQTxr/3Fo7jfOC4crcWsG1ljA02I9o7Ro5YnXZKhaDP.',
    '$2b$10$P15KVH6D3UQTxr/3Fo7jfO',
    TRUE,
    7,
    7
),
(
    5,
    'Fernanda Lima',
    '891.234.567-28',
    'https://placehold.co/800x600/64b5f6/ffffff/png?text=Fernanda',
    '1996-06-18',
    'fernanda@materna.com',
    '$2b$10$P15KVH6D3UQTxr/3Fo7jfOC4crcWsG1ljA02I9o7Ro5YnXZKhaDP.',
    '$2b$10$P15KVH6D3UQTxr/3Fo7jfO',
    TRUE,
    8,
    8
),
(
    6,
    'Camila Rodrigues',
    '912.345.678-73',
    'https://placehold.co/800x600/4db6ac/ffffff/png?text=Camila',
    '1993-01-30',
    'camila@materna.com',
    '$2b$10$P15KVH6D3UQTxr/3Fo7jfOC4crcWsG1ljA02I9o7Ro5YnXZKhaDP.',
    '$2b$10$P15KVH6D3UQTxr/3Fo7jfO',
    TRUE,
    9,
    9
),
(
    7,
    'Larissa Almeida',
    '147.258.369-82',
    NULL,
    '2000-12-01',
    'larissa@materna.com',
    '$2b$10$P15KVH6D3UQTxr/3Fo7jfOC4crcWsG1ljA02I9o7Ro5YnXZKhaDP.',
    '$2b$10$P15KVH6D3UQTxr/3Fo7jfO',
    TRUE,
    10,
    10
);

-- ============================================================
-- JORNADAS VINCULADAS ÀS DOADORAS
-- ============================================================

INSERT INTO tbl_jornada_doacao
(
    id,
    ciclo,
    data_conclusao,
    encerrado,
    id_etapa,
    id_doadora,
    id_instituicao,
    id_jornada
)
VALUES

-- Maria Silva
(4, 1, NULL, FALSE, 4, 2, 1, 1),

-- Ana Oliveira
(8, 1, NULL, FALSE, 4, 3, 1, 1),

-- Juliana Costa
(12, 1, '2026-10-14', FALSE, 11, 4, 2, 2),
(15, 1, '2026-11-18', FALSE, 14, 4, 2, 2),

-- Fernanda Lima
(19, 1, '2026-09-15', TRUE, 11, 5, 2, 2),
(22, 1, '2026-11-12', TRUE, 14, 5, 2, 2),

-- Camila Rodrigues
(26, 1, '2026-11-16', FALSE, 18, 6, 3, 3),
(27, 1, NULL, FALSE, 21, 6, 3, 3);

-- ============================================================
-- HORÁRIOS DISPONÍVEIS PARA COLETA
-- Período: 01/12/2026 a 14/12/2026
-- Segunda a sexta-feira, às 09h e às 14h.
-- ============================================================

INSERT INTO tbl_cadastro_horario
(id, dia, horario, disponivel, id_etapa)
VALUES

-- Banco de Leite de Barueri
-- Etapa 7: Agendamento da coleta

(101, '2026-12-01', '09:00:00', TRUE, 7),
(102, '2026-12-01', '14:00:00', TRUE, 7),
(103, '2026-12-02', '09:00:00', TRUE, 7),
(104, '2026-12-02', '14:00:00', TRUE, 7),
(105, '2026-12-03', '09:00:00', TRUE, 7),
(106, '2026-12-03', '14:00:00', TRUE, 7),
(107, '2026-12-04', '09:00:00', TRUE, 7),
(108, '2026-12-04', '14:00:00', TRUE, 7),
(109, '2026-12-07', '09:00:00', TRUE, 7),
(110, '2026-12-07', '14:00:00', TRUE, 7),
(111, '2026-12-08', '09:00:00', TRUE, 7),
(112, '2026-12-08', '14:00:00', TRUE, 7),
(113, '2026-12-09', '09:00:00', TRUE, 7),
(114, '2026-12-09', '14:00:00', TRUE, 7),
(115, '2026-12-10', '09:00:00', TRUE, 7),
(116, '2026-12-10', '14:00:00', TRUE, 7),
(117, '2026-12-11', '09:00:00', TRUE, 7),
(118, '2026-12-11', '14:00:00', TRUE, 7),
(119, '2026-12-14', '09:00:00', TRUE, 7),
(120, '2026-12-14', '14:00:00', TRUE, 7),

-- Banco de Leite Central de São Paulo
-- Etapa 14: Agendamento da coleta

(221, '2026-12-01', '09:00:00', TRUE, 14),
(222, '2026-12-01', '14:00:00', TRUE, 14),
(223, '2026-12-02', '09:00:00', TRUE, 14),
(224, '2026-12-02', '14:00:00', TRUE, 14),
(225, '2026-12-03', '09:00:00', FALSE, 14),
(226, '2026-12-03', '14:00:00', TRUE, 14),
(227, '2026-12-04', '09:00:00', TRUE, 14),
(228, '2026-12-04', '14:00:00', TRUE, 14),
(229, '2026-12-07', '09:00:00', TRUE, 14),
(230, '2026-12-07', '14:00:00', TRUE, 14),
(231, '2026-12-08', '09:00:00', TRUE, 14),
(232, '2026-12-08', '14:00:00', TRUE, 14),
(233, '2026-12-09', '09:00:00', TRUE, 14),
(234, '2026-12-09', '14:00:00', TRUE, 14),
(235, '2026-12-10', '09:00:00', TRUE, 14),
(236, '2026-12-10', '14:00:00', TRUE, 14),
(237, '2026-12-11', '09:00:00', TRUE, 14),
(238, '2026-12-11', '14:00:00', TRUE, 14),
(239, '2026-12-14', '09:00:00', TRUE, 14),
(240, '2026-12-14', '14:00:00', TRUE, 14),

-- Banco de Leite Materno de Campinas
-- Etapa 21: Agendamento da coleta

(341, '2026-12-01', '09:00:00', TRUE, 21),
(342, '2026-12-01', '14:00:00', TRUE, 21),
(343, '2026-12-02', '09:00:00', TRUE, 21),
(344, '2026-12-02', '14:00:00', FALSE, 21),
(345, '2026-12-03', '09:00:00', TRUE, 21),
(346, '2026-12-03', '14:00:00', TRUE, 21),
(347, '2026-12-04', '09:00:00', TRUE, 21),
(348, '2026-12-04', '14:00:00', TRUE, 21),
(349, '2026-12-07', '09:00:00', TRUE, 21),
(350, '2026-12-07', '14:00:00', TRUE, 21),
(351, '2026-12-08', '09:00:00', TRUE, 21),
(352, '2026-12-08', '14:00:00', TRUE, 21),
(353, '2026-12-09', '09:00:00', TRUE, 21),
(354, '2026-12-09', '14:00:00', TRUE, 21),
(355, '2026-12-10', '09:00:00', TRUE, 21),
(356, '2026-12-10', '14:00:00', TRUE, 21),
(357, '2026-12-11', '09:00:00', TRUE, 21),
(358, '2026-12-11', '14:00:00', TRUE, 21),
(359, '2026-12-14', '09:00:00', TRUE, 21),
(360, '2026-12-14', '14:00:00', TRUE, 21);

-- ============================================================
-- AGENDAMENTOS
-- ============================================================

INSERT INTO tbl_agendamento
(
    id,
    id_jornada_doacao,
    id_cadastro_horario,
    id_status_agendamento
)
VALUES

-- Juliana Costa: agendamento aceito
(1, 15, 225, 2),

-- Camila Rodrigues: agendamento pendente
(2, 27, 344, 1);

-- ============================================================
-- DOCUMENTOS DAS DOADORAS
-- 1 = Pendente
-- 2 = Aceito
-- 3 = Recusado
-- ============================================================

INSERT INTO tbl_documento_doadora
(
    id,
    documento,
    motivo_recusa,
    id_status_documento,
    id_jornada_doacao,
    id_doadora
)
VALUES
(
    1,
    'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf',
    'Resultado ilegível: reenvie o exame completo, com foto nítida e todas as páginas.',
    3,
    4,
    2
),
(
    2,
    'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf',
    '',
    1,
    8,
    3
),
(
    3,
    'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf',
    '',
    2,
    19,
    5
),
(
    4,
    'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf',
    '',
    2,
    26,
    6
),
(
    5,
    'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf',
    '',
    2,
    12,
    4
);

-- ============================================================
-- RESUMO DAS CONTAS DE DEMONSTRAÇÃO
-- ============================================================
--
-- Senha de todos os usuários:
-- Materna@123
--
-- DOADORAS:
--
-- demo@materna.com
-- Sem jornada vinculada.
-- Conta principal da apresentação.
--
-- maria@materna.com
-- Documento recusado.
--
-- ana@materna.com
-- Documento pendente.
--
-- juliana@materna.com
-- Agendamento aceito.
--
-- fernanda@materna.com
-- Jornada finalizada.
--
-- camila@materna.com
-- Agendamento pendente.
--
-- larissa@materna.com
-- Cadastrada, sem jornada.
--
-- FUNCIONÁRIOS:
--
-- admin.barueri@materna.com
-- admin.sp@materna.com
-- admin.campinas@materna.com
--
-- ============================================================
-- FIM DOS INSERTS
-- ============================================================