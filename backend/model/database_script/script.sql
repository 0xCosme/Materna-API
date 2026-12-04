-- MATERNA: instalacao completa para banco novo/vazio.
-- Cria esquema, procedures, view e dados de demonstracao.
-- Nao apaga banco existente e nao deve ser executado sobre uma base parcialmente instalada.
-- Para atualizar uma base existente, use as migrations documentadas separadamente.

#ARQUIVO RESPONSAVEL PELA CRIACAO DE TODAS TABELAS
DROP DATABASE IF EXISTS db_tech_bridge_materna;
CREATE DATABASE IF NOT EXISTS db_tech_bridge_materna;

#USA BANCO
use db_tech_bridge_materna;
#ENDERECO
########################################################################################

#CRIAÇÃO DA TABELA estado
create table tbl_estado(
	id 			          int                     not null primary key auto_increment,
    sigla 		          varchar (3)             not null
);

#CRIAÇÃO DA TABELA cidade
create table tbl_cidade(
	id 			          int                     not null primary key auto_increment,
    nome 		          varchar (100)           not null,

    id_estado             int                     not null,

    #fazer relacao entre duas tabelas
    constraint			FK_ESTADO_CIDADE	          # nome do relacionamento
    foreign key			(id_estado)				      # quem sera a FK natabla FK(foren key)
    references			tbl_estado(id)			      # de onde vem a FK
);

#criacao da tabela endereco
create table tbl_endereco(
    id 		             int                    not null primary key auto_increment,
    logradouro 	         varchar(100)    	    not null,
    cep 	             varchar(20) 	        not null,
    bairro 	             varchar(50) 	        not null,
    numero               varchar(10)            not null,
    complemento 	     varchar(50) 	        not null,

    latitude             decimal(11,8)          not null,
    longitude            decimal(11,8)          not null,

    id_cidade            int not null,

    #fazer relacao entre duas tabelas
    constraint			FK_CIDADE_ENDERECO	      # nome do relacionamento
    foreign key			(id_cidade)				        # quem sera a FK natabla FK(foren key)
    references			tbl_cidade(id)			      # de onde vem a FK

);
#########################################################################################################

#CRIAÇÃO DA TABELA telefone
create table tbl_telefone(
	id 			        int                     not null primary key auto_increment,
    numero 		        varchar (25)            not null
);



#DOADORA
###########################################################################################################

#CRIAÇÃO DA TABELA doadora
create table tbl_doadora(
	id 			        int                     not null primary key auto_increment,
    nome 		        varchar (100)           not null,
    cpf 		        varchar (15)            not null,
    foto 		        varchar (255),
    data_nascimento 	date                    not null,
    email            	varchar(255)            not null,
    senha               varchar(255)            not null,
    sal                 varchar(255)            not null,
    is_validado         boolean                 not null default false,

    id_endereco         int                     not null,
    id_telefone         int                     not null,

    #fazer relacao entre duas tabelas
    constraint			FK_ENDERECO_DOADORA          # nome do relacionamento
    foreign key			(id_endereco)				  # quem sera a FK natabla FK(foren key)
    references			tbl_endereco(id),			  # de onde vem a FK


    #fazer relacao entre duas tabelas
    constraint			FK_TELEFONE_DOADORA	          # nome do relacionamento
    foreign key			(id_telefone)				  # quem sera a FK natabla FK(foren key)
    references			tbl_telefone(id)			  # de onde vem a FK

);

################################################################################################################


#INSTITUICAO
###################################################################################################################

#CRIAÇÃO DA TABELA tipo coleta
create table tbl_tipo_coleta(
	id 			int                             not null primary key auto_increment,
    tipo 		varchar (50)                    not null
);

create table tbl_instituicao(
	id 			        int                     not null primary key auto_increment,
    nome 		        varchar (100)           not null,
    cnpj 		        varchar (30)            not null,
    email            	varchar(255)            not null,
    foto                varchar(255),

    id_coleta           int                     not null,
    id_endereco         int                     not null,


    #fazer relacao entre duas tabelas
    constraint			FK_TIPOCOLETA_INSTITUICAO         # nome do relacionamento
    foreign key			(id_coleta)				          # quem sera a FK natabla FK(foren key)
    references			tbl_tipo_coleta(id),			      # de onde vem a FK

    #fazer relacao entre duas tabelas
    constraint			FK_ENDERECO_INSTITUICAO          # nome do relacionamento
    foreign key			(id_endereco)				     # quem sera a FK natabla FK(foren key)
    references			tbl_endereco(id)			     # de onde vem a FK

);

create table tbl_horario_funcionamento(
	id 			        int             not null primary key auto_increment,
    dia 		        int             not null,
    hora_inicio         time            not null,
    hora_fim           	time            not null,


    id_instituicao      int             not null,

    #fazer relacao entre duas tabelas
    constraint			FK_INSTITUICAO_HORARIO               # nome do relacionamento
    foreign key			(id_instituicao)				     # quem sera a FK natabla FK(foren key)
    references			tbl_instituicao(id)			          # de onde vem a FK

);



create table tbl_telefone_instituicao(
	id 			        int             not null primary key auto_increment,

    id_instituicao      int             not null,
    id_telefone         int             not null,

    #fazer relacao entre duas tabelas
    constraint			FK_INSTITUICAO_TELEFONE       # nome do relacionamento
    foreign key			(id_instituicao)    		  # quem sera a FK natabla FK(foren key)
    references			tbl_instituicao(id),		  # de onde vem a FK


    #fazer relacao entre duas tabelas
    constraint			FK_TELEFONE_INSTITUICAO       # nome do relacionamento
    foreign key			(id_telefone)				  # quem sera a FK natabla FK(foren key)
    references			tbl_telefone(id)			  # de onde vem a FK

);

##########################################################################################################################################
#CRIAÇÃO DA TABELA funcionario
create table tbl_funcionario(
	id 			        int                     not null primary key auto_increment,
    nome 		        varchar (100)           not null,
    cpf 		        varchar (15)            not null,
    data_nascimento 	date                    not null,
    email            	varchar(255)            not null,
    adm                 boolean                 not null,
    senha               varchar(255)            not null,
    sal                 varchar(255)            not null,

    id_telefone         int                     not null,
    id_instituicao      int                     not null,

    #fazer relacao entre duas tabelas
    constraint			FK_TELEFONE_FUNCIONARIO	          # nome do relacionamento
    foreign key			(id_telefone)				      # quem sera a FK natabla FK(foren key)
    references			tbl_telefone(id),                 # de onde vem a FK



    #fazer relacao entre duas tabelas
    constraint          FK_INSTITUICAO_FUNCIONARIO    # nome do relacionamento
    foreign key         (id_instituicao)              # quem sera a FK na tabela
    references          tbl_instituicao(id)           # de onde vem a FK

);

#############################################################################################################################

#CRIAÇÃO DA TABELA campanha
create table tbl_campanha(
	id 			    int                     not null primary key auto_increment,
    titulo 		    varchar(100)             not null,
    descricao       text                    not null,
    foto            varchar(255)            not null,
    data_inicio     date                    not null,
    data_fim        date                    not null,
    is_ativo        boolean                 not null,

    id_instituicao  int                     not null,
    id_funcionario  int                     not null,

    #fazer relacao entre duas tabelas
    constraint			FK_INSTITUICAO_CAMPANHA       # nome do relacionamento
    foreign key			(id_instituicao)    		  # quem sera a FK natabla FK(foren key)
    references			tbl_instituicao(id),		  # de onde vem a FK

    #fazer relacao entre duas tabelas
    constraint			FK_FUNCIONARIO_CAMPANHA       # nome do relacionamento
    foreign key			(id_funcionario)    		  # quem sera a FK natabla FK(foren key)
    references			tbl_funcionario(id)		      # de onde vem a FK


);

#####################################################################################################
#tabela jornada
#####################################################################################################

#CRIAÇÃO DA TABELA jornada
create table tbl_jornada(
	id 			            int                         not null primary key auto_increment,
    is_ativo 	            boolean                     not null,
    nome                    varchar(50)                 not null,
    descricao	            text,

    id_instituicao		    int				            not null,

    #fazer relacao entre duas tabelas
    constraint			FK_INSTITUICAO_JORNADA        # nome do relacionamento
    foreign key			(id_instituicao)    		  # quem sera a FK natabla FK(foren key)
    references			tbl_instituicao(id)		      # de onde vem a FK

);




#CRIAÇÃO DA TABELA etapa
create table tbl_etapa(
	id 			            int                     not null primary key auto_increment,
    titulo 		            varchar(100)            not null,
    descricao               text                    not null,
    ordem                   int                     not null,
    documento		        varchar(255),
    is_repetivel            boolean                 not null default false,  -- true na última etapa
    is_agendavel            boolean                 not null,
    is_obrigatorio          boolean                 not null,
    is_solicita_arquivo     boolean                 not null,
    is_precisa_aprovacao    boolean                 not null,

    id_jornada              int                     not null,


    #fazer relacao entre duas tabelas
    constraint			FK_JORNADA_ETAPA          # nome do relacionamento
    foreign key			(id_jornada)    		  # quem sera a FK natabla FK(foren key)
    references			tbl_jornada(id)		      # de onde vem a FK

);

#CRIAÇÃO DA TABELA jornada doacao
create table tbl_jornada_doacao(
	id 			            int                     not null primary key auto_increment,
    ciclo                   int                     not null,
    id_execucao             int                     not null default 1,

    data_conclusao          date,
    encerrado               boolean                 not null default false,

    id_etapa                int                     not null,
    id_doadora              int                     not null,
    id_instituicao          int                     not null,
    id_jornada              int                     not null,

    #fazer relacao entre duas tabelas
    constraint			FK_ETAPA_JORNADADOACAO        # nome do relacionamento
    foreign key			(id_etapa)    		          # quem sera a FK na tabela
    references			tbl_etapa(id),		          # de onde vem a FK

    #fazer relacao entre duas tabelas
    constraint			FK_DOADORA_JORNADADOACAO      # nome do relacionamento
    foreign key			(id_doadora)    		      # quem sera a FK na tabela
    references			tbl_doadora(id),		      # de onde vem a FK

    #fazer relacao entre duas tabelas
    constraint			FK_INSTITUICAO_JORNADADOACAO  # nome do relacionamento
    foreign key			(id_instituicao)    		  # quem sera a FK na tabela
    references			tbl_instituicao(id),		  # de onde vem a FK

    #fazer relacao entre duas tabelas
    constraint			FK_JORNADA_JORNADADOACAO      # nome do relacionamento
    foreign key			(id_jornada)    		      # quem sera a FK na tabela
    references			tbl_jornada(id)		          # de onde vem a FK

);

##############




#CRIAÇÃO DA TABELA cadastro horario
create table tbl_cadastro_horario(
	id 			    int                     not null primary key auto_increment,
    dia 		    date                    not null,
    horario         time                    not null,
    disponivel      boolean                 not null default true,

    id_etapa  		int                     not null,


    #fazer relacao entre duas tabelas
    constraint			FK_ETAPA_CADASTROHORARIO       # nome do relacionamento
    foreign key			(id_etapa)    		                # quem sera a FK natabla FK(foren key)
    references			tbl_etapa(id)		                # de onde vem a FK
);


#CRIAÇÃO DA TABELA statu agendamento
create table tbl_status_agendamento(
	id 			    int                     not null primary key auto_increment,
    status 		    varchar (25)            not null
);

create table tbl_status_documento_doadora(
    id                  int                     not null primary key auto_increment,
    status              varchar(25)             not null
);


#CRIAÇÃO DA TABELA agendamento
create table tbl_agendamento(
	id 			                      int                     not null primary key auto_increment,


	id_jornada_doacao 				  int                     not null,
    id_cadastro_horario				  int                     not null,
    id_status_agendamento			  int                     not null,



	#fazer relacao entre duas tabelas
    constraint			FK_JORNADADOACAO_AGENDAMENTO             # nome do relacionamento
    foreign key			(id_jornada_doacao)    		            # quem sera a FK natabla FK(foren key)
    references			tbl_jornada_doacao(id),		            # de onde vem a FK

    #fazer relacao entre duas tabelas
    constraint			FK_CADASTROHORARIO_AGENDAMENTO          # nome do relacionamento
    foreign key			(id_cadastro_horario)    		        # quem sera a FK natabla FK(foren key)
    references			tbl_cadastro_horario(id),		        # de onde vem a FK

    #fazer relacao entre duas tabelas
    constraint			FK_STATUSAGENDAMENTO_AGENDAMENTO        # nome do relacionamento
    foreign key			(id_status_agendamento)    		        # quem sera a FK natabla FK(foren key)
    references			tbl_status_agendamento(id)		        # de onde vem a FK


);

#CRIAÇÃO DA TABELA documento doadora
create table tbl_documento_doadora(
	id 			            int                     not null primary key auto_increment,
    documento		        varchar(255)             not null,
    motivo_recusa		    varchar(255)             not null,
    id_status_documento     int                     not null default 1,

    id_jornada_doacao       int                     not null,
    id_doadora              int                     not null,



    #fazer relacao entre duas tabelas
    constraint			FK_JORNADADOACAO_DOCUMENTODOADORA       # nome do relacionamento
    foreign key			(id_jornada_doacao)    		            # quem sera a FK natabla FK(foren key)
    references			tbl_jornada_doacao(id),		             # de onde vem a FK

     #fazer relacao entre duas tabelas
    constraint			FK_DOADORA_DOCUMENTODOADORA       # nome do relacionamento
    foreign key			(id_doadora)    		  # quem sera a FK natabla FK(foren key)
    references			tbl_doadora(id),		  # de onde vem a FK

    constraint            FK_STATUS_DOCUMENTO_DOCUMENTODOADORA
    foreign key            (id_status_documento)
    references            tbl_status_documento_doadora(id)

);

create table tbl_codigo_envio(
    id                    int                     not null primary key auto_increment,
    codigo                int                     not null,
    email                 varchar(255)            not null,
    enviado               boolean                 not null default false,
    data_criacao          datetime                not null,

    id_doadora            int                     not null,

    #fazer relacao entre duas tabelas
    constraint			FK_DOADORA_CODIGOENVIO        # nome do relacionamento
    foreign key			(id_doadora)    		      # quem sera a FK na tabela
    references			tbl_doadora(id)		          # de onde vem a FK

);


-- PROCEDURES DE CADASTRO
#ARQUIVO RESPONSAVEL PELA CRIACAO DE TODAS PROCIDURE DE CADASTRO

#CADASTRO DE DOADORA
DELIMITER $$

CREATE PROCEDURE proccadastrardoadora (
    # Doadora
    IN p_nome             VARCHAR(100),
    IN p_cpf              VARCHAR(15),
    IN p_foto             VARCHAR(255),
    IN p_data_nascimento  DATE,
    IN p_email            VARCHAR(255),
    IN p_senha            VARCHAR(255),
    IN p_sal              VARCHAR(255),

    # Telefone
    IN p_telefone         VARCHAR(25),

    # Endereço
    IN p_logradouro       VARCHAR(100),
    IN p_cep              VARCHAR(20),
    IN p_bairro           VARCHAR(50),
    IN p_numero           VARCHAR(10),
    IN p_complemento      VARCHAR(50),
    IN p_latitude         DECIMAL(11,8),
    IN p_longitude        DECIMAL(11,8),

    # Cidade e Estado
    IN p_cidade           VARCHAR(100),
    IN p_sigla_estado     VARCHAR(3),

    # Código de envio
    IN p_codigo           INT
)
BEGIN
    DECLARE v_id_estado    INT;
    DECLARE v_id_cidade    INT;
    DECLARE v_id_endereco  INT;
    DECLARE v_id_telefone  INT;
    DECLARE v_id_doadora   INT;

    # Se qualquer erro acontecer, desfaz tudo
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    # ESTADO: reaproveita se já existir, senão cria
    SELECT id INTO v_id_estado
    FROM tbl_estado
    WHERE sigla = p_sigla_estado
    LIMIT 1;

    IF v_id_estado IS NULL THEN
        INSERT INTO tbl_estado (sigla) VALUES (p_sigla_estado);
        SET v_id_estado = LAST_INSERT_ID();
    END IF;

    # CIDADE: reaproveita se já existir naquele estado, senão cria
    SELECT id INTO v_id_cidade
    FROM tbl_cidade
    WHERE nome = p_cidade
      AND id_estado = v_id_estado
    LIMIT 1;

    IF v_id_cidade IS NULL THEN
        INSERT INTO tbl_cidade (nome, id_estado)
        VALUES (p_cidade, v_id_estado);
        SET v_id_cidade = LAST_INSERT_ID();
    END IF;

    # ENDEREÇO
    INSERT INTO tbl_endereco
        (logradouro, cep, bairro, numero, complemento, latitude, longitude, id_cidade)
    VALUES
        (p_logradouro, p_cep, p_bairro, p_numero, p_complemento, p_latitude, p_longitude, v_id_cidade);
    SET v_id_endereco = LAST_INSERT_ID();

    # TELEFONE
    INSERT INTO tbl_telefone (numero) VALUES (p_telefone);
    SET v_id_telefone = LAST_INSERT_ID();

    # DOADORA
    INSERT INTO tbl_doadora
        (nome, cpf, foto, data_nascimento, email, senha, sal, id_endereco, id_telefone)
    VALUES
        (p_nome, p_cpf, p_foto, p_data_nascimento, p_email, p_senha, p_sal, v_id_endereco, v_id_telefone);
    SET v_id_doadora = LAST_INSERT_ID();

    # CODIGO DE ENVIO (codigo, email, data e hora atuais)
    INSERT INTO tbl_codigo_envio (codigo, email, data_criacao, id_doadora)
    VALUES (p_codigo, p_email, NOW(), v_id_doadora);

    COMMIT;

    # Devolve o id para o DAO (resultado[0][0].id_doadora)
    SELECT v_id_doadora AS id_doadora;
END$$

DELIMITER ;
########################################################################################


#CADASTRO DE FUNCIONARIO


DELIMITER $$

CREATE PROCEDURE proccadastrarfuncionario (
    -- Funcionário
    IN p_nome             VARCHAR(100),
    IN p_cpf              VARCHAR(15),
    IN p_data_nascimento  DATE,
    IN p_email            VARCHAR(255),
    IN p_adm              BOOLEAN,
    IN p_senha            VARCHAR(255),
    IN p_sal              VARCHAR(255),

    -- Telefone
    IN p_telefone         VARCHAR(25),

    -- Instituição onde trabalha
    IN p_id_instituicao   INT
)
BEGIN
    DECLARE v_id_telefone INT;
    DECLARE v_id_funcionario INT;

    -- Se qualquer erro acontecer, desfaz tudo
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- TELEFONE
    INSERT INTO tbl_telefone (numero)
    VALUES (p_telefone);

    SET v_id_telefone = LAST_INSERT_ID();

    -- FUNCIONÁRIO
    INSERT INTO tbl_funcionario (
        nome,
        cpf,
        data_nascimento,
        email,
        adm,
        senha,
        sal,
        id_telefone,
        id_instituicao
    )
    VALUES (
        p_nome,
        p_cpf,
        p_data_nascimento,
        p_email,
        p_adm,
        p_senha,
        p_sal,
        v_id_telefone,
        p_id_instituicao
    );

    SET v_id_funcionario = LAST_INSERT_ID();

    COMMIT;

    -- Retorna o ID para o DAO, igual à procedure da doadora
    SELECT v_id_funcionario AS id_funcionario;

END$$

DELIMITER ;


# CADASTRo DE CAMPANHA
DELIMITER $$

CREATE PROCEDURE proccadastrarcampanha (
    # Campanha
    IN p_titulo           VARCHAR(100),
    IN p_descricao        TEXT,
    IN p_foto             VARCHAR(255),
    IN p_data_inicio      DATE,
    IN p_data_fim         DATE,
    IN p_is_ativo         BOOLEAN,

    # Relacionamentos
    IN p_id_instituicao   INT,
    IN p_id_funcionario   INT
)
BEGIN
    DECLARE v_id_campanha INT;

    # Se qualquer erro acontecer, desfaz tudo
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    # CAMPANHA
    INSERT INTO tbl_campanha
        (titulo, descricao, foto, data_inicio, data_fim,
         is_ativo, id_instituicao, id_funcionario)
    VALUES
        (p_titulo, p_descricao, p_foto, p_data_inicio, p_data_fim,
         p_is_ativo, p_id_instituicao, p_id_funcionario);

    SET v_id_campanha = LAST_INSERT_ID();

    COMMIT;

    # Devolve o ID para o DAO
    SELECT v_id_campanha AS id_campanha;

END$$

DELIMITER ;
#################################################################################


#CADASTRO DE Instituicao
DELIMITER $$

CREATE PROCEDURE proccadastrarinstituicao (
    # Instituição
    IN p_nome             VARCHAR(100),
    IN p_cnpj             VARCHAR(30),
    IN p_email            VARCHAR(255),
    IN p_foto             VARCHAR(255),
    IN p_id_coleta        INT,

    # Telefone da instituição
    IN p_telefone         VARCHAR(25),

    # Endereço
    IN p_logradouro       VARCHAR(100),
    IN p_cep              VARCHAR(20),
    IN p_bairro           VARCHAR(50),
    IN p_numero           VARCHAR(10),
    IN p_complemento      VARCHAR(50),
    IN p_latitude         DECIMAL(11,8),
    IN p_longitude        DECIMAL(11,8),

    # Cidade e Estado
    IN p_cidade           VARCHAR(100),
    IN p_sigla_estado     VARCHAR(3),

    # Horário de funcionamento: dia + abre + fecha (7 dias)
    IN p_dia1 INT, IN p_abre1 TIME, IN p_fecha1 TIME,
    IN p_dia2 INT, IN p_abre2 TIME, IN p_fecha2 TIME,
    IN p_dia3 INT, IN p_abre3 TIME, IN p_fecha3 TIME,
    IN p_dia4 INT, IN p_abre4 TIME, IN p_fecha4 TIME,
    IN p_dia5 INT, IN p_abre5 TIME, IN p_fecha5 TIME,
    IN p_dia6 INT, IN p_abre6 TIME, IN p_fecha6 TIME,
    IN p_dia7 INT, IN p_abre7 TIME, IN p_fecha7 TIME,

    # Funcionário
    IN p_func_nome             VARCHAR(100),
    IN p_func_cpf              VARCHAR(15),
    IN p_func_data_nascimento  DATE,
    IN p_func_email            VARCHAR(255),
    IN p_func_senha            VARCHAR(255),
    IN p_func_sal              VARCHAR(255),
    IN p_func_telefone         VARCHAR(25)
)
BEGIN
    DECLARE v_id_estado             INT;
    DECLARE v_id_cidade             INT;
    DECLARE v_id_endereco           INT;
    DECLARE v_id_telefone           INT;
    DECLARE v_id_instituicao        INT;
    DECLARE v_id_telefone_func      INT;
    DECLARE v_id_funcionario        INT;

    # Se qualquer erro acontecer, desfaz tudo
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    # ESTADO: reaproveita se já existir, senão cria
    SELECT id INTO v_id_estado
    FROM tbl_estado
    WHERE sigla = p_sigla_estado
    LIMIT 1;

    IF v_id_estado IS NULL THEN
        INSERT INTO tbl_estado (sigla) VALUES (p_sigla_estado);
        SET v_id_estado = LAST_INSERT_ID();
    END IF;

    # CIDADE: reaproveita se já existir naquele estado, senão cria
    SELECT id INTO v_id_cidade
    FROM tbl_cidade
    WHERE nome = p_cidade
      AND id_estado = v_id_estado
    LIMIT 1;

    IF v_id_cidade IS NULL THEN
        INSERT INTO tbl_cidade (nome, id_estado)
        VALUES (p_cidade, v_id_estado);
        SET v_id_cidade = LAST_INSERT_ID();
    END IF;

    # ENDEREÇO
    INSERT INTO tbl_endereco
        (logradouro, cep, bairro, numero, complemento, latitude, longitude, id_cidade)
    VALUES
        (p_logradouro, p_cep, p_bairro, p_numero, p_complemento, p_latitude, p_longitude, v_id_cidade);
    SET v_id_endereco = LAST_INSERT_ID();

    # INSTITUIÇÃO
    INSERT INTO tbl_instituicao
        (nome, cnpj, email, foto, id_coleta, id_endereco)
    VALUES
        (p_nome, p_cnpj, p_email, p_foto, p_id_coleta, v_id_endereco);
    SET v_id_instituicao = LAST_INSERT_ID();

    # TELEFONE DA INSTITUIÇÃO
    INSERT INTO tbl_telefone (numero) VALUES (p_telefone);
    SET v_id_telefone = LAST_INSERT_ID();

    # TELEFONE x INSTITUIÇÃO
    INSERT INTO tbl_telefone_instituicao (id_instituicao, id_telefone)
    VALUES (v_id_instituicao, v_id_telefone);

    # HORÁRIO DE FUNCIONAMENTO: grava em tbl_horario_funcionamento (7 linhas)
    INSERT INTO tbl_horario_funcionamento
        (dia, hora_inicio, hora_fim, id_instituicao)
    VALUES
        (p_dia1, p_abre1, p_fecha1, v_id_instituicao),
        (p_dia2, p_abre2, p_fecha2, v_id_instituicao),
        (p_dia3, p_abre3, p_fecha3, v_id_instituicao),
        (p_dia4, p_abre4, p_fecha4, v_id_instituicao),
        (p_dia5, p_abre5, p_fecha5, v_id_instituicao),
        (p_dia6, p_abre6, p_fecha6, v_id_instituicao),
        (p_dia7, p_abre7, p_fecha7, v_id_instituicao);

    # TELEFONE DO FUNCIONÁRIO
    INSERT INTO tbl_telefone (numero) VALUES (p_func_telefone);
    SET v_id_telefone_func = LAST_INSERT_ID();

    # FUNCIONÁRIO (primeiro funcionário da instituição = administrador)
    INSERT INTO tbl_funcionario
        (nome, cpf, data_nascimento, email, adm, senha, sal, id_telefone, id_instituicao)
    VALUES
        (p_func_nome, p_func_cpf, p_func_data_nascimento, p_func_email, TRUE,
         p_func_senha, p_func_sal, v_id_telefone_func, v_id_instituicao);
    SET v_id_funcionario = LAST_INSERT_ID();

    COMMIT;

    # Retorno: os ids saem num SELECT (o knex lê em resultado[0][0])
    SELECT v_id_instituicao AS id_instituicao, v_id_funcionario AS id_funcionario;
END$$

DELIMITER ;
#########################################################################################

#PROCIDURE DE CADASTRO DE Jornada
DELIMITER $$

CREATE PROCEDURE proccadastrarjornada(
    IN  p_is_ativo        BOOLEAN,
    IN  p_nome            VARCHAR(50),
    IN  p_descricao       TEXT,
    IN  p_id_instituicao  INT,
    IN  p_etapas          JSON,      -- array de etapas
    OUT p_codigo          INT        -- 200 = sucesso | 400 = dados inválidos | 404 = instituição inexistente | 500 = erro
)
BEGIN
    DECLARE v_id_jornada INT;

    -- Qualquer erro SQL: desfaz tudo e retorna 500
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_codigo = 500;
        SELECT p_codigo AS codigo, 'Erro ao cadastrar a jornada' AS mensagem;
    END;

    -- Validações básicas
    IF p_nome IS NULL OR TRIM(p_nome) = ''
       OR p_etapas IS NULL
       OR JSON_TYPE(p_etapas) <> 'ARRAY'
       OR JSON_LENGTH(p_etapas) = 0 THEN
        SET p_codigo = 400;
        SELECT p_codigo AS codigo, 'Informe o nome e ao menos uma etapa' AS mensagem;

    ELSEIF NOT EXISTS (SELECT 1 FROM tbl_instituicao WHERE id = p_id_instituicao) THEN
        SET p_codigo = 404;
        SELECT p_codigo AS codigo, 'Instituição não encontrada' AS mensagem;

    ELSE
        START TRANSACTION;

        -- 1) Jornada
        INSERT INTO tbl_jornada (is_ativo, nome, descricao, id_instituicao)
        VALUES (p_is_ativo, p_nome, p_descricao, p_id_instituicao);

        SET v_id_jornada = LAST_INSERT_ID();

        -- 2) Etapas (quantas vierem no JSON)
        INSERT INTO tbl_etapa (
            titulo, descricao, ordem, documento,
            is_repetivel, is_agendavel, is_obrigatorio,
            is_solicita_arquivo, is_precisa_aprovacao, id_jornada
        )
        SELECT
            jt.titulo,
            jt.descricao,
            COALESCE(jt.ordem, jt.seq),   -- se não vier "ordem", usa a posição no array
            jt.documento,                 -- NULL quando a etapa não tem documento
            jt.is_repetivel,
            jt.is_agendavel,
            jt.is_obrigatorio,
            jt.is_solicita_arquivo,
            jt.is_precisa_aprovacao,
            v_id_jornada
        FROM JSON_TABLE(
            p_etapas, '$[*]' COLUMNS (
                seq                  FOR ORDINALITY,
                titulo               VARCHAR(100) PATH '$.titulo',
                descricao            TEXT         PATH '$.descricao',
                ordem                INT          PATH '$.ordem'                NULL ON EMPTY,
                documento            VARCHAR(255) PATH '$.documento'            NULL ON EMPTY,
                is_repetivel         TINYINT      PATH '$.is_repetivel'         DEFAULT '0' ON EMPTY,
                is_agendavel         TINYINT      PATH '$.is_agendavel'         DEFAULT '0' ON EMPTY,
                is_obrigatorio       TINYINT      PATH '$.is_obrigatorio'       DEFAULT '0' ON EMPTY,
                is_solicita_arquivo  TINYINT      PATH '$.is_solicita_arquivo'  DEFAULT '0' ON EMPTY,
                is_precisa_aprovacao TINYINT      PATH '$.is_precisa_aprovacao' DEFAULT '0' ON EMPTY
            )
        ) AS jt;

        COMMIT;
        SET p_codigo = 200;

        -- 3) Retorno: sucesso + jornada cadastrada
        SELECT p_codigo AS codigo, 'Jornada cadastrada com sucesso' AS mensagem, j.*
        FROM tbl_jornada j
        WHERE j.id = v_id_jornada;

        -- 4) Retorno: etapas cadastradas
        SELECT e.*
        FROM tbl_etapa e
        WHERE e.id_jornada = v_id_jornada
        ORDER BY e.ordem;
    END IF;
END$$

DELIMITER ;
#############################################################################################

#PROCIDURE DE CADASTRO DE HORARIO
DELIMITER $$

CREATE PROCEDURE proccadastrarhorario (
    # Horário
    IN p_dia       DATE,
    IN p_horario   TIME,

    # Etapa relacionada
    IN p_id_etapa  INT
)
BEGIN
    DECLARE v_is_agendavel BOOLEAN;
    DECLARE v_etapa_existe INT DEFAULT 0;

    # Se qualquer erro acontecer, desfaz tudo
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    # Verifica se a etapa existe
    SELECT COUNT(*)
    INTO v_etapa_existe
    FROM tbl_etapa
    WHERE id = p_id_etapa;

    IF v_etapa_existe = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: a etapa informada nao existe.';
    END IF;

    # Verifica se a etapa permite agendamento
    SELECT is_agendavel
    INTO v_is_agendavel
    FROM tbl_etapa
    WHERE id = p_id_etapa;

    IF v_is_agendavel <> TRUE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: esta etapa nao permite agendamento.';
    END IF;

    # Cadastra o horário se a etapa for agendável
    INSERT INTO tbl_cadastro_horario (
        dia,
        horario,
        id_etapa
    )
    VALUES (
        p_dia,
        p_horario,
        p_id_etapa
    );

    # Retorno do id cadastrado
    SELECT LAST_INSERT_ID() AS id_cadastro_horario;

    COMMIT;
END$$

DELIMITER ;
###############################################################################


DROP PROCEDURE IF EXISTS procvincularetapadoadora;

#PROCIDURE RESPONSAVEL POR cadastrar jornada doacao
DELIMITER $$

    CREATE PROCEDURE procvincularetapadoadora (
        IN  p_id_doadora        INT,
        IN  p_id_etapa          INT,
        IN  p_id_instituicao    INT,
        IN  p_id_jornada        INT,

        # Retorno: id da linha criada em tbl_jornada_doacao
        OUT p_id_jornada_doacao INT
    )
    BEGIN
        DECLARE v_id_doadora INT;
        DECLARE v_ordem INT;
        DECLARE v_is_repetivel BOOLEAN;
        DECLARE v_id_execucao INT DEFAULT 0;
        DECLARE v_id_existente INT DEFAULT NULL;
        DECLARE v_etapas_anteriores_pendentes INT DEFAULT 0;

        # Se qualquer erro acontecer, desfaz tudo
        DECLARE EXIT HANDLER FOR SQLEXCEPTION
        BEGIN
            ROLLBACK;
            RESIGNAL;
        END;

        # Doadora existe?
        IF NOT EXISTS (SELECT 1 FROM tbl_doadora WHERE id = p_id_doadora) THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erro: doadora nao encontrada.';
        END IF;

        # Serializa a criação de vínculos para impedir duplicações concorrentes.
        SELECT id
        INTO v_id_doadora
        FROM tbl_doadora
        WHERE id = p_id_doadora
        FOR UPDATE;

        # A etapa, jornada e instituição precisam pertencer umas às outras.
        IF NOT EXISTS (
            SELECT 1
            FROM tbl_etapa AS etapa
            INNER JOIN tbl_jornada AS jornada
                ON jornada.id = etapa.id_jornada
            WHERE etapa.id = p_id_etapa
              AND jornada.id = p_id_jornada
              AND jornada.id_instituicao = p_id_instituicao
        ) THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erro: etapa, jornada ou instituicao nao correspondem.';
        END IF;

        SELECT ordem, is_repetivel
        INTO v_ordem, v_is_repetivel
        FROM tbl_etapa
        WHERE id = p_id_etapa;

        SELECT COALESCE(MAX(id_execucao), 0)
        INTO v_id_execucao
        FROM tbl_jornada_doacao
        WHERE id_doadora = p_id_doadora
          AND id_instituicao = p_id_instituicao
          AND id_jornada = p_id_jornada;

        IF v_id_execucao = 0 THEN
            SET v_id_execucao = 1;
        ELSEIF NOT EXISTS (
            SELECT 1
            FROM tbl_jornada_doacao
            WHERE id_doadora = p_id_doadora
              AND id_instituicao = p_id_instituicao
              AND id_jornada = p_id_jornada
              AND id_execucao = v_id_execucao
              AND encerrado = FALSE
        ) THEN
            SET v_id_execucao = v_id_execucao + 1;
        END IF;

        SELECT MAX(id)
        INTO v_id_existente
        FROM tbl_jornada_doacao
        WHERE id_doadora = p_id_doadora
          AND id_etapa = p_id_etapa
          AND id_instituicao = p_id_instituicao
          AND id_jornada = p_id_jornada
          AND id_execucao = v_id_execucao
          AND encerrado = FALSE
          AND (v_is_repetivel = TRUE OR data_conclusao IS NULL);

        IF v_id_existente IS NOT NULL THEN
            SELECT id INTO v_id_existente
            FROM tbl_jornada_doacao
            WHERE id = v_id_existente
            FOR UPDATE;
            SET p_id_jornada_doacao = v_id_existente;
        ELSE
            IF EXISTS (
                SELECT 1
                FROM tbl_jornada_doacao
                WHERE id_doadora = p_id_doadora
                  AND id_etapa = p_id_etapa
                  AND id_instituicao = p_id_instituicao
                  AND id_jornada = p_id_jornada
                  AND id_execucao = v_id_execucao
            ) THEN
                SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Erro: a doadora ja concluiu ou encerrou esta etapa.';
            END IF;

            SELECT COUNT(*)
            INTO v_etapas_anteriores_pendentes
            FROM tbl_etapa AS anterior
            WHERE anterior.id_jornada = p_id_jornada
              AND (
                anterior.ordem < v_ordem
                OR (anterior.ordem = v_ordem AND anterior.id < p_id_etapa)
              )
              AND NOT EXISTS (
                SELECT 1
                FROM tbl_jornada_doacao AS vinculo_anterior
                WHERE vinculo_anterior.id_doadora = p_id_doadora
                  AND vinculo_anterior.id_etapa = anterior.id
                  AND vinculo_anterior.id_instituicao = p_id_instituicao
                  AND vinculo_anterior.id_jornada = p_id_jornada
                  AND vinculo_anterior.id_execucao = v_id_execucao
                  AND (
                    (anterior.is_repetivel = TRUE AND vinculo_anterior.encerrado = TRUE)
                    OR (
                        anterior.is_repetivel = FALSE
                        AND vinculo_anterior.data_conclusao IS NOT NULL
                        AND vinculo_anterior.encerrado = FALSE
                    )
                  )
              );

            IF v_etapas_anteriores_pendentes > 0 THEN
                SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Erro: conclua as etapas anteriores antes de criar este vinculo.';
            END IF;

            INSERT INTO tbl_jornada_doacao
                (ciclo, data_conclusao, id_etapa, id_doadora, id_instituicao, id_jornada, id_execucao)
            VALUES
                (IF(v_is_repetivel, 0, 1), NULL, p_id_etapa, p_id_doadora, p_id_instituicao, p_id_jornada, v_id_execucao);

            SET p_id_jornada_doacao = LAST_INSERT_ID();
        END IF;
    END$$

DELIMITER ;
#########################################################################################################



# PROCIDURE RESPONSAVLE POR SOLICITAR AGENDAMENTO
DROP PROCEDURE IF EXISTS procagendar;

DELIMITER $$

CREATE PROCEDURE procagendar (
    IN  p_id_cadastro_horario   INT,
    IN  p_id_jornada_doacao     INT,
    IN  p_id_status_agendamento INT,

    # Retorno: id do agendamento criado
    OUT p_id_agendamento        INT
)
BEGIN
    DECLARE v_is_agendavel  BOOLEAN;
    DECLARE v_data_conclusao DATE;
    DECLARE v_encerrado     BOOLEAN;
    DECLARE v_id_etapa      INT;
    DECLARE v_id_etapa_horario INT;
    DECLARE v_agendamento_ativo INT DEFAULT 0;
    DECLARE v_disponivel    BOOLEAN;

    # Se qualquer erro acontecer, desfaz tudo
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    # A etapa da doadora e agendavel?
    IF p_id_status_agendamento <> 1 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: novos agendamentos devem iniciar como pendentes.';
    END IF;

    SELECT e.is_agendavel, jd.data_conclusao, jd.encerrado, jd.id_etapa
    INTO v_is_agendavel, v_data_conclusao, v_encerrado, v_id_etapa
    FROM tbl_jornada_doacao jd
    JOIN tbl_etapa e ON e.id = jd.id_etapa
    WHERE jd.id = p_id_jornada_doacao
    FOR UPDATE;

    IF v_is_agendavel IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: registro da jornada nao encontrado.';
    END IF;

    IF v_is_agendavel = FALSE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: esta etapa nao permite agendamento.';
    END IF;

    IF v_data_conclusao IS NOT NULL OR v_encerrado = TRUE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: a etapa deste agendamento ja foi encerrada.';
    END IF;

    SELECT COUNT(*)
    INTO v_agendamento_ativo
    FROM tbl_agendamento AS ag
    INNER JOIN tbl_status_agendamento AS status
        ON status.id = ag.id_status_agendamento
    WHERE ag.id_jornada_doacao = p_id_jornada_doacao
      AND LOWER(status.status) IN ('pendente', 'aceito');

    IF v_agendamento_ativo > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: esta etapa ja possui um agendamento ativo.';
    END IF;

    # O horario existe e esta disponivel?
    SELECT disponivel, id_etapa
    INTO v_disponivel, v_id_etapa_horario
    FROM tbl_cadastro_horario
    WHERE id = p_id_cadastro_horario
    FOR UPDATE;

    IF v_disponivel IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: horario nao encontrado.';
    END IF;

    IF v_id_etapa_horario <> v_id_etapa THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: o horario nao pertence a etapa agendada.';
    END IF;

    IF v_disponivel = FALSE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: este horario nao esta disponivel.';
    END IF;

    # AGENDAMENTO
    INSERT INTO tbl_agendamento
        (id_jornada_doacao, id_cadastro_horario, id_status_agendamento)
    VALUES
        (p_id_jornada_doacao, p_id_cadastro_horario, p_id_status_agendamento);

    SET p_id_agendamento = LAST_INSERT_ID();
END$$

DELIMITER ;
##############################################################################################################


-- PROCEDURES DE ATUALIZACAO
#ARQUIVO RESPONSAVEL PELA CRIACAO DE TODAS PROCIDURE DE ATUALIZACAO

# PROCIDURE DE ATUALIZAR DOADORA
DELIMITER $$

CREATE PROCEDURE procatualizardoadora (
    # Identificação
    IN p_id_doadora       INT,

    # Doadora
    IN p_nome             VARCHAR(100),
    IN p_cpf              VARCHAR(15),
    IN p_foto             VARCHAR(255),
    IN p_data_nascimento  DATE,
    IN p_email            VARCHAR(255),
    IN p_senha            VARCHAR(255),
    IN p_sal              VARCHAR(255),

    # Telefone
    IN p_telefone         VARCHAR(25),

    # Endereço
    IN p_logradouro       VARCHAR(100),
    IN p_cep              VARCHAR(20),
    IN p_bairro           VARCHAR(50),
    IN p_numero           VARCHAR(10),
    IN p_complemento      VARCHAR(50),
    IN p_latitude         DECIMAL(11,8),
    IN p_longitude        DECIMAL(11,8),

    # Cidade e Estado
    IN p_cidade           VARCHAR(100),
    IN p_sigla_estado     VARCHAR(3)
)
BEGIN
    DECLARE v_id_estado    INT;
    DECLARE v_id_cidade    INT;
    DECLARE v_id_endereco  INT;
    DECLARE v_id_telefone  INT;

    # Se qualquer erro acontecer, desfaz tudo
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    # Busca o endereço e o telefone atuais da doadora
    SELECT id_endereco, id_telefone
    INTO v_id_endereco, v_id_telefone
    FROM tbl_doadora
    WHERE id = p_id_doadora;

    # Se a doadora não existir, para com erro
    IF v_id_endereco IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Doadora nao encontrada';
    END IF;

    START TRANSACTION;

    # ESTADO: reaproveita se já existir, senão cria
    SELECT id INTO v_id_estado
    FROM tbl_estado
    WHERE sigla = p_sigla_estado
    LIMIT 1;

    IF v_id_estado IS NULL THEN
        INSERT INTO tbl_estado (sigla) VALUES (p_sigla_estado);
        SET v_id_estado = LAST_INSERT_ID();
    END IF;

    # CIDADE: reaproveita se já existir naquele estado, senão cria
    SELECT id INTO v_id_cidade
    FROM tbl_cidade
    WHERE nome = p_cidade
      AND id_estado = v_id_estado
    LIMIT 1;

    IF v_id_cidade IS NULL THEN
        INSERT INTO tbl_cidade (nome, id_estado)
        VALUES (p_cidade, v_id_estado);
        SET v_id_cidade = LAST_INSERT_ID();
    END IF;

    # ENDEREÇO
    UPDATE tbl_endereco
    SET logradouro  = p_logradouro,
        cep         = p_cep,
        bairro      = p_bairro,
        numero      = p_numero,
        complemento = p_complemento,
        latitude    = p_latitude,
        longitude   = p_longitude,
        id_cidade   = v_id_cidade
    WHERE id = v_id_endereco;

    # TELEFONE
    UPDATE tbl_telefone
    SET numero = p_telefone
    WHERE id = v_id_telefone;

    # DOADORA
    UPDATE tbl_doadora
    SET nome            = p_nome,
        cpf             = p_cpf,
        foto            = p_foto,
        data_nascimento = p_data_nascimento,
        email           = p_email,
        senha           = p_senha,
        sal             = p_sal
    WHERE id = p_id_doadora;

    COMMIT;
END$$

DELIMITER ;

############################################################################################

# PROCIDURE DE ATUALIZAR FUNCIONARIO
DELIMITER $$

CREATE PROCEDURE procatualizarfuncionario (
    # Identificação
    IN p_id_funcionario   INT,

    # Funcionário
    IN p_nome             VARCHAR(100),
    IN p_cpf              VARCHAR(15),
    IN p_data_nascimento  DATE,
    IN p_email            VARCHAR(255),
    IN p_adm              BOOLEAN,
    IN p_senha            VARCHAR(255),
    IN p_sal              VARCHAR(255),

    # Telefone
    IN p_telefone         VARCHAR(25)
)
BEGIN
    DECLARE v_id_telefone  INT;
    DECLARE v_existe       INT DEFAULT 0;

    # Se qualquer erro acontecer, desfaz tudo
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    # Confere se o funcionário existe e busca o telefone atual
    SELECT COUNT(*), MAX(id_telefone)
    INTO v_existe, v_id_telefone
    FROM tbl_funcionario
    WHERE id = p_id_funcionario;

    # Se o funcionário não existir, para com erro
    IF v_existe = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Funcionario nao encontrado';
    END IF;

    START TRANSACTION;

    # TELEFONE
    UPDATE tbl_telefone
    SET numero = p_telefone
    WHERE id = v_id_telefone;

    # FUNCIONÁRIO
    UPDATE tbl_funcionario
    SET nome            = p_nome,
        cpf             = p_cpf,
        data_nascimento = p_data_nascimento,
        email           = p_email,
        adm             = p_adm,
        senha           = p_senha,
        sal             = p_sal
    WHERE id = p_id_funcionario;

    COMMIT;
END$$

DELIMITER ;
###############################################################################################3333

# PROCIDURE DE ATUALIZAR INSTITUICAO
DELIMITER $$

CREATE PROCEDURE procatualizarinstituicao (
    # Identificação
    IN p_id_instituicao   INT,

    # Instituição
    IN p_nome             VARCHAR(100),
    IN p_cnpj             VARCHAR(30),
    IN p_email            VARCHAR(255),
    IN p_foto             VARCHAR(255),
    IN p_id_coleta        INT,

    # Telefone
    IN p_telefone         VARCHAR(25),

    # Endereço
    IN p_logradouro       VARCHAR(100),
    IN p_cep              VARCHAR(20),
    IN p_bairro           VARCHAR(50),
    IN p_numero           VARCHAR(10),
    IN p_complemento      VARCHAR(50),
    IN p_latitude         DECIMAL(11,8),
    IN p_longitude        DECIMAL(11,8),

    # Cidade e Estado
    IN p_cidade           VARCHAR(100),
    IN p_sigla_estado     VARCHAR(3),

    # Horário de funcionamento: dia + abre + fecha (7 dias)
    IN p_dia1 INT, IN p_abre1 TIME, IN p_fecha1 TIME,
    IN p_dia2 INT, IN p_abre2 TIME, IN p_fecha2 TIME,
    IN p_dia3 INT, IN p_abre3 TIME, IN p_fecha3 TIME,
    IN p_dia4 INT, IN p_abre4 TIME, IN p_fecha4 TIME,
    IN p_dia5 INT, IN p_abre5 TIME, IN p_fecha5 TIME,
    IN p_dia6 INT, IN p_abre6 TIME, IN p_fecha6 TIME,
    IN p_dia7 INT, IN p_abre7 TIME, IN p_fecha7 TIME
)
BEGIN
    DECLARE v_id_estado    INT;
    DECLARE v_id_cidade    INT;
    DECLARE v_id_endereco  INT;
    DECLARE v_id_telefone  INT;

    # Se qualquer erro acontecer, desfaz tudo
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    # Busca o endereço atual da instituição
    SELECT id_endereco INTO v_id_endereco
    FROM tbl_instituicao
    WHERE id = p_id_instituicao;

    # Se a instituição não existir, para com erro
    IF v_id_endereco IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Instituicao nao encontrada';
    END IF;

    # Busca o telefone atual da instituição
    SELECT id_telefone INTO v_id_telefone
    FROM tbl_telefone_instituicao
    WHERE id_instituicao = p_id_instituicao
    LIMIT 1;

    START TRANSACTION;

    # ESTADO: reaproveita se já existir, senão cria
    SELECT id INTO v_id_estado
    FROM tbl_estado
    WHERE sigla = p_sigla_estado
    LIMIT 1;

    IF v_id_estado IS NULL THEN
        INSERT INTO tbl_estado (sigla) VALUES (p_sigla_estado);
        SET v_id_estado = LAST_INSERT_ID();
    END IF;

    # CIDADE: reaproveita se já existir naquele estado, senão cria
    SELECT id INTO v_id_cidade
    FROM tbl_cidade
    WHERE nome = p_cidade
      AND id_estado = v_id_estado
    LIMIT 1;

    IF v_id_cidade IS NULL THEN
        INSERT INTO tbl_cidade (nome, id_estado)
        VALUES (p_cidade, v_id_estado);
        SET v_id_cidade = LAST_INSERT_ID();
    END IF;

    # ENDEREÇO
    UPDATE tbl_endereco
    SET logradouro  = p_logradouro,
        cep         = p_cep,
        bairro      = p_bairro,
        numero      = p_numero,
        complemento = p_complemento,
        latitude    = p_latitude,
        longitude   = p_longitude,
        id_cidade   = v_id_cidade
    WHERE id = v_id_endereco;

    # TELEFONE: atualiza se já existir, senão cria e vincula
    IF v_id_telefone IS NULL THEN
        INSERT INTO tbl_telefone (numero) VALUES (p_telefone);
        SET v_id_telefone = LAST_INSERT_ID();

        INSERT INTO tbl_telefone_instituicao (id_instituicao, id_telefone)
        VALUES (p_id_instituicao, v_id_telefone);
    ELSE
        UPDATE tbl_telefone
        SET numero = p_telefone
        WHERE id = v_id_telefone;
    END IF;

    # HORÁRIO DE FUNCIONAMENTO: apaga os 7 dias antigos e grava os novos
    DELETE FROM tbl_horario_funcionamento
    WHERE id_instituicao = p_id_instituicao;

    INSERT INTO tbl_horario_funcionamento
        (dia, hora_inicio, hora_fim, id_instituicao)
    VALUES
        (p_dia1, p_abre1, p_fecha1, p_id_instituicao),
        (p_dia2, p_abre2, p_fecha2, p_id_instituicao),
        (p_dia3, p_abre3, p_fecha3, p_id_instituicao),
        (p_dia4, p_abre4, p_fecha4, p_id_instituicao),
        (p_dia5, p_abre5, p_fecha5, p_id_instituicao),
        (p_dia6, p_abre6, p_fecha6, p_id_instituicao),
        (p_dia7, p_abre7, p_fecha7, p_id_instituicao);

    # INSTITUIÇÃO
    UPDATE tbl_instituicao
    SET nome        = p_nome,
        cnpj        = p_cnpj,
        email       = p_email,
        foto        = p_foto,
        id_coleta   = p_id_coleta
    WHERE id = p_id_instituicao;

    COMMIT;
END$$



DELIMITER ;
############################################################################################################################3

#PROCIDURE RESPONSAVEL POR ATUALIZAR UM AGENDAMENTO PRA ACEITO OU RECUSADO
DELIMITER $$

DROP PROCEDURE IF EXISTS procatualizaragendamento$$

CREATE PROCEDURE procatualizaragendamento (
    IN p_id_agendamento         INT,
    IN p_id_status_agendamento  INT,
    IN p_id_doadora             INT
)
BEGIN
    DECLARE v_id_cadastro_horario INT;
    DECLARE v_id_status_atual INT;
    DECLARE v_id_doadora_agendamento INT;
    DECLARE v_data_conclusao DATE;
    DECLARE v_encerrado BOOLEAN;
    DECLARE v_is_agendavel BOOLEAN;
    DECLARE v_disponivel BOOLEAN;

    DECLARE v_id_status_pendente INT DEFAULT 1;
    DECLARE v_id_status_aceito INT DEFAULT 2;
    DECLARE v_id_status_recusado INT DEFAULT 3;
    DECLARE v_id_status_cancelado INT DEFAULT 4;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_id_status_agendamento NOT IN (
        v_id_status_aceito,
        v_id_status_recusado,
        v_id_status_cancelado
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: o status deve ser Aceito, Recusado ou Cancelado.';
    END IF;

    START TRANSACTION;

    SELECT
        ag.id_cadastro_horario,
        ag.id_status_agendamento,
        jd.id_doadora,
        jd.data_conclusao,
        jd.encerrado,
        etapa.is_agendavel
    INTO
        v_id_cadastro_horario,
        v_id_status_atual,
        v_id_doadora_agendamento,
        v_data_conclusao,
        v_encerrado,
        v_is_agendavel
    FROM tbl_agendamento AS ag
    INNER JOIN tbl_jornada_doacao AS jd
        ON jd.id = ag.id_jornada_doacao
    INNER JOIN tbl_etapa AS etapa
        ON etapa.id = jd.id_etapa
    WHERE ag.id = p_id_agendamento
    FOR UPDATE;

    IF v_id_cadastro_horario IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: agendamento nao encontrado.';
    END IF;

    IF p_id_status_agendamento = v_id_status_aceito
       AND v_id_status_atual = v_id_status_aceito THEN
        DO 0; -- retry idempotente
    ELSEIF p_id_status_agendamento = v_id_status_recusado
       AND v_id_status_atual = v_id_status_recusado THEN
        DO 0; -- retry idempotente
    ELSEIF p_id_status_agendamento = v_id_status_aceito THEN
        IF v_id_status_atual <> v_id_status_pendente THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erro: so e possivel alterar agendamentos pendentes.';
        END IF;

        IF v_is_agendavel = FALSE THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erro: a etapa agendada nao permite agendamento.';
        END IF;

        IF v_data_conclusao IS NOT NULL OR v_encerrado = TRUE THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erro: a etapa deste agendamento ja foi encerrada.';
        END IF;

        SELECT disponivel INTO v_disponivel
        FROM tbl_cadastro_horario
        WHERE id = v_id_cadastro_horario
        FOR UPDATE;

        IF v_disponivel = FALSE THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erro: este horario nao esta mais disponivel.';
        END IF;

        UPDATE tbl_agendamento
        SET id_status_agendamento = v_id_status_aceito
        WHERE id = p_id_agendamento;

        UPDATE tbl_cadastro_horario
        SET disponivel = FALSE
        WHERE id = v_id_cadastro_horario;
    ELSEIF p_id_status_agendamento = v_id_status_recusado THEN
        IF v_id_status_atual <> v_id_status_pendente THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erro: so e possivel alterar agendamentos pendentes.';
        END IF;

        UPDATE tbl_agendamento
        SET id_status_agendamento = v_id_status_recusado
        WHERE id = p_id_agendamento;
    ELSE
        IF p_id_doadora IS NULL OR p_id_doadora <> v_id_doadora_agendamento THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erro: agendamento nao encontrado.';
        END IF;

        IF v_id_status_atual = v_id_status_cancelado THEN
            DO 0; -- retry idempotente após validar a doadora
        ELSEIF v_id_status_atual NOT IN (v_id_status_pendente, v_id_status_aceito) THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erro: somente agendamentos pendentes ou aceitos podem ser cancelados.';
        ELSE

            UPDATE tbl_agendamento
            SET id_status_agendamento = v_id_status_cancelado
            WHERE id = p_id_agendamento;

            IF v_id_status_atual = v_id_status_aceito THEN
                UPDATE tbl_cadastro_horario
                SET disponivel = TRUE
                WHERE id = v_id_cadastro_horario;
            END IF;
        END IF;
    END IF;

    COMMIT;
END$$

DELIMITER ;
DROP PROCEDURE IF EXISTS procaceitardocumentodoadora;
DROP PROCEDURE IF EXISTS procrecusardocumentodoadora;

DELIMITER $$

CREATE PROCEDURE procaceitardocumentodoadora (
    IN p_id_documento INT
)
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM tbl_documento_doadora
        WHERE id = p_id_documento
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Documento nao encontrado.';
    END IF;

    UPDATE tbl_documento_doadora
    SET id_status_documento = 2,
        motivo_recusa = ''
    WHERE id = p_id_documento;
END$$

CREATE PROCEDURE procrecusardocumentodoadora (
    IN p_id_documento INT,
    IN p_motivo_recusa VARCHAR(255)
)
BEGIN
    IF p_motivo_recusa IS NULL OR TRIM(p_motivo_recusa) = '' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'O motivo da recusa e obrigatorio.';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM tbl_documento_doadora
        WHERE id = p_id_documento
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Documento nao encontrado.';
    END IF;

    UPDATE tbl_documento_doadora
    SET id_status_documento = 3,
        motivo_recusa = TRIM(p_motivo_recusa)
    WHERE id = p_id_documento;
END$$

DELIMITER ;
############################################################################################


-- PROCEDURE DE VISUALIZACAO
DROP PROCEDURE IF EXISTS procdoadorainstituicao;

DELIMITER $$

CREATE PROCEDURE procdoadorainstituicao (
    IN p_id_instituicao INT
)
BEGIN
    # Instituicao existe?
    IF NOT EXISTS (SELECT 1 FROM tbl_instituicao WHERE id = p_id_instituicao) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: instituicao nao encontrada.';
    END IF;

    SELECT
        200 AS codigo,
        'Doadoras encontradas com sucesso' AS mensagem,
        COALESCE(JSON_ARRAYAGG(
            JSON_OBJECT(
                # DADOS COMPLETOS DA DOADORA
                'id',              d.id,
                'nome',            d.nome,
                'cpf',             d.cpf,
                'foto',            d.foto,
                'data_nascimento', d.data_nascimento,
                'email',           d.email,
                'is_validado',     d.is_validado,
                'telefone',        t.numero,
                'endereco', JSON_OBJECT(
                    'logradouro',  en.logradouro,
                    'cep',         en.cep,
                    'bairro',      en.bairro,
                    'numero',      en.numero,
                    'complemento', en.complemento,
                    'latitude',    en.latitude,
                    'longitude',   en.longitude,
                    'cidade',      c.nome,
                    'estado',      es.sigla
                ),

                # JORNADA EM QUE ELA ESTA
                'jornada', JSON_OBJECT(
                    'id',        j.id,
                    'nome',      j.nome,
                    'descricao', j.descricao,

                    # NUMERO DE ETAPAS FEITAS
                    'total_etapas_feitas', (
                        SELECT COUNT(DISTINCT jd.id_etapa)
                        FROM tbl_jornada_doacao jd
                        WHERE jd.id_doadora = dj.id_doadora
                          AND jd.id_jornada = dj.id_jornada
                          AND jd.id_execucao = dj.id_execucao
                    ),

                    # NUMERO DE ETAPAS TOTAL DA JORNADA
                    'total_etapas', (
                        SELECT COUNT(*)
                        FROM tbl_etapa et
                        WHERE et.id_jornada = dj.id_jornada
                    ),

                    # ETAPAS QUE ELA JA FEZ (com documentos e agendamentos)
                    'etapas_feitas', COALESCE((
                        SELECT JSON_ARRAYAGG(
                            JSON_OBJECT(
                                'id_jornada_doacao', jd.id,
                                'id_execucao',       jd.id_execucao,
                                'id_etapa',          e.id,
                                'titulo',            e.titulo,
                                'ordem',             e.ordem,
                                'ciclo',             jd.ciclo,
                                'data_conclusao',    jd.data_conclusao,

                                'documentos', COALESCE((
                                    SELECT JSON_ARRAYAGG(
                                        JSON_OBJECT(
                                            'id',            dd.id,
                                            'documento',     dd.documento,
                                            'motivo_recusa', dd.motivo_recusa,
                                            'id_status_documento', dd.id_status_documento,
                                            'status',        status_documento.status
                                        )
                                    )
                                    FROM tbl_documento_doadora dd
                                    INNER JOIN tbl_status_documento_doadora AS status_documento
                                        ON status_documento.id = dd.id_status_documento
                                    WHERE dd.id_jornada_doacao = jd.id
                                ), JSON_ARRAY()),

                                'agendamentos', COALESCE((
                                    SELECT JSON_ARRAYAGG(
                                        JSON_OBJECT(
                                            'id',      a.id,
                                            'dia',     ch.dia,
                                            'horario', ch.horario,
                                            'status',  s.status
                                        )
                                    )
                                    FROM tbl_agendamento a
                                    JOIN tbl_cadastro_horario ch ON ch.id = a.id_cadastro_horario
                                    JOIN tbl_status_agendamento s ON s.id = a.id_status_agendamento
                                    WHERE a.id_jornada_doacao = jd.id
                                ), JSON_ARRAY())
                            )
                        )
                        FROM tbl_jornada_doacao jd
                        JOIN tbl_etapa e ON e.id = jd.id_etapa
                        WHERE jd.id_doadora = dj.id_doadora
                          AND jd.id_jornada = dj.id_jornada
                          AND jd.id_execucao = dj.id_execucao
                    ), JSON_ARRAY()),

                    # ETAPAS QUE FALTAM (da jornada, sem registro da doadora)
                    'etapas_faltantes', COALESCE((
                        SELECT JSON_ARRAYAGG(
                            JSON_OBJECT(
                                'id_etapa',       ef.id,
                                'titulo',         ef.titulo,
                                'descricao',      ef.descricao,
                                'ordem',          ef.ordem,
                                'is_obrigatorio', ef.is_obrigatorio,
                                'is_agendavel',   ef.is_agendavel
                            )
                        )
                        FROM tbl_etapa ef
                        WHERE ef.id_jornada = dj.id_jornada
                          AND NOT EXISTS (
                              SELECT 1
                              FROM tbl_jornada_doacao jx
                              WHERE jx.id_doadora = dj.id_doadora
                                AND jx.id_etapa   = ef.id
                                AND jx.id_execucao = dj.id_execucao
                          )
                    ), JSON_ARRAY())
                )
            )
        ), JSON_ARRAY()) AS doadoras

    FROM (
        SELECT DISTINCT atual.id_doadora, atual.id_jornada, atual.id_execucao
        FROM tbl_jornada_doacao AS atual
        WHERE atual.id_instituicao = p_id_instituicao
          AND atual.encerrado = FALSE
          AND atual.id_execucao = (
              SELECT MAX(mais_recente.id_execucao)
              FROM tbl_jornada_doacao AS mais_recente
              WHERE mais_recente.id_doadora = atual.id_doadora
                AND mais_recente.id_jornada = atual.id_jornada
                AND mais_recente.id_instituicao = atual.id_instituicao
          )
    ) dj
    JOIN tbl_doadora d   ON d.id  = dj.id_doadora
    JOIN tbl_jornada j   ON j.id  = dj.id_jornada
    JOIN tbl_telefone t  ON t.id  = d.id_telefone
    JOIN tbl_endereco en ON en.id = d.id_endereco
    JOIN tbl_cidade c    ON c.id  = en.id_cidade
    JOIN tbl_estado es   ON es.id = c.id_estado;
END$$

DELIMITER ;


-- VIEW DE HORARIOS
CREATE OR REPLACE VIEW vw_horarios AS
SELECT
    ch.id AS id_horario,
    ch.dia AS data,
    ch.horario AS hora,
    ch.disponivel AS disponivel,
    sa.id AS id_status,
    sa.status AS status,
    e.id AS id_etapa,
    e.titulo AS etapa,
    e.id_jornada AS id_jornada,
    j.id_instituicao AS id_instituicao,
    ag.id AS id_agendamento,
    jd.id AS id_jornada_doacao,
    jd.encerrado AS encerrado,
    d.id AS id_doadora,
    d.nome AS doadora_nome,
    d.cpf AS doadora_cpf,
    d.foto AS doadora_foto,
    d.data_nascimento AS doadora_data_nascimento,
    d.email AS doadora_email,
    d.is_validado AS doadora_is_validado,
    t.numero AS doadora_telefone,
    en.logradouro AS doadora_logradouro,
    en.numero AS doadora_numero,
    en.complemento AS doadora_complemento,
    en.bairro AS doadora_bairro,
    en.cep AS doadora_cep,
    ci.nome AS doadora_cidade,
    es.sigla AS doadora_estado,
    (TIMESTAMP(ch.dia, ch.horario) >= NOW()) AS is_proximo
FROM tbl_cadastro_horario ch
INNER JOIN tbl_etapa e ON e.id = ch.id_etapa
INNER JOIN tbl_jornada j ON j.id = e.id_jornada
LEFT JOIN tbl_agendamento ag ON ag.id_cadastro_horario = ch.id
LEFT JOIN tbl_status_agendamento sa ON sa.id = ag.id_status_agendamento
LEFT JOIN tbl_jornada_doacao jd ON jd.id = ag.id_jornada_doacao
LEFT JOIN tbl_doadora d ON d.id = jd.id_doadora
LEFT JOIN tbl_telefone t ON t.id = d.id_telefone
LEFT JOIN tbl_endereco en ON en.id = d.id_endereco
LEFT JOIN tbl_cidade ci ON ci.id = en.id_cidade
LEFT JOIN tbl_estado es ON es.id = ci.id_estado
WHERE NOT EXISTS (
    SELECT 1
    FROM tbl_agendamento ag2
    INNER JOIN tbl_jornada_doacao jd2 ON jd2.id = ag2.id_jornada_doacao
    WHERE ag2.id_cadastro_horario = ch.id
      AND jd2.encerrado = TRUE
)
ORDER BY ch.dia, ch.horario;


-- DADOS DE DEMONSTRACAO (executar somente uma vez, em esquema vazio)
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
