-- Limpa TODOS os dados de demonstração e zera os IDs (use antes de rodar o materna_seed_demo.sql de novo).
-- ATENÇÃO: apaga o conteúdo das tabelas abaixo.
USE db_tech_bridge_materna;
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE tbl_codigo_envio;
TRUNCATE TABLE tbl_documento_doadora;
TRUNCATE TABLE tbl_agendamento;
TRUNCATE TABLE tbl_cadastro_horario;
TRUNCATE TABLE tbl_jornada_doacao;
TRUNCATE TABLE tbl_etapa;
TRUNCATE TABLE tbl_jornada;
TRUNCATE TABLE tbl_campanha;
TRUNCATE TABLE tbl_funcionario;
TRUNCATE TABLE tbl_telefone_instituicao;
TRUNCATE TABLE tbl_horario_funcionamento;
TRUNCATE TABLE tbl_instituicao;
TRUNCATE TABLE tbl_tipo_coleta;
TRUNCATE TABLE tbl_doadora;
TRUNCATE TABLE tbl_telefone;
TRUNCATE TABLE tbl_endereco;
TRUNCATE TABLE tbl_cidade;
TRUNCATE TABLE tbl_estado;
TRUNCATE TABLE tbl_status_documento_doadora;
TRUNCATE TABLE tbl_status_agendamento;
SET FOREIGN_KEY_CHECKS = 1;
