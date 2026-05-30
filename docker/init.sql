CREATE DATABASE IF NOT EXISTS discharge;
USE discharge;

CREATE TABLE IF NOT EXISTS leitura (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    dt DATETIME NOT NULL,
    consumo DOUBLE,
    potencia_reativa_atrasada DOUBLE,
    potencia_reativa_adiantada DOUBLE,
    emissao DOUBLE,
    fator_potencia_atrasado DOUBLE,
    fator_potencia_adiantado DOUBLE,
    status_semana VARCHAR(50),
    dia_semana VARCHAR(50),
    fkempresa INT
);

CREATE TABLE IF NOT EXISTS historico_mensagens (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    mensagem TEXT,
    data_hora DATETIME DEFAULT CURRENT_TIMESTAMP,
    fkEmpresa INT
);
