-- Completa a tabela de código de envio quando o banco foi criado pelo script
-- completo legado, que não incluía esta tabela exigida pelos procedimentos e
-- pelo reset da demonstração.
USE db_tech_bridge_materna;

CREATE TABLE IF NOT EXISTS tbl_codigo_envio (
    id INT NOT NULL PRIMARY KEY AUTO_INCREMENT,
    codigo INT NOT NULL,
    email VARCHAR(255) NOT NULL,
    enviado BOOLEAN NOT NULL DEFAULT FALSE,
    data_criacao DATETIME NOT NULL,
    id_doadora INT NOT NULL,
    CONSTRAINT FK_DOADORA_CODIGOENVIO
        FOREIGN KEY (id_doadora) REFERENCES tbl_doadora(id)
);
