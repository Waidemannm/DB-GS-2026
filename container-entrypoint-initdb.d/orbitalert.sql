-- ============================================================
-- ORBITALERT - DDL (Oracle)
-- Mastering Relational and Non-Relational Database
-- FIAP Global Solution 2026/1 - Turma 2TDS Fevereiro
-- Gabriel Sbrana Campos     - RM 565849
-- Moises Waidemann          - RM 563719
-- Thiago Rodrigues da Mota  - RM 563650
-- Richard Freitas           - RM 566127
-- ============================================================

-- ============================================================
-- 1. REMOVER TABELAS ANTIGAS (ordem inversa de dependência)
-- ============================================================
DROP TABLE TB_HISTORICO_ALERTA    CASCADE CONSTRAINTS;
DROP TABLE TB_NOTIFICACAO         CASCADE CONSTRAINTS;
DROP TABLE TB_ANALISE_IA          CASCADE CONSTRAINTS;
DROP TABLE TB_ALERTA              CASCADE CONSTRAINTS;
DROP TABLE TB_TIPO_ALERTA         CASCADE CONSTRAINTS;
DROP TABLE TB_LEITURA_IOT         CASCADE CONSTRAINTS;
DROP TABLE TB_ESTACAO_IOT         CASCADE CONSTRAINTS;
DROP TABLE TB_ZONA_RISCO          CASCADE CONSTRAINTS;
DROP TABLE TB_USUARIO_MUNICIPIO   CASCADE CONSTRAINTS;
DROP TABLE TB_MUNICIPIO           CASCADE CONSTRAINTS;
DROP TABLE TB_USUARIO             CASCADE CONSTRAINTS;
DROP TABLE TB_LOG_ERRO            CASCADE CONSTRAINTS;

-- ============================================================
-- 2. REMOVER SEQUENCES ANTIGAS
-- ============================================================
DROP SEQUENCE SEQ_LOG_ERRO;
DROP SEQUENCE SEQ_USUARIO;
DROP SEQUENCE SEQ_MUNICIPIO;
DROP SEQUENCE SEQ_ZONA_RISCO;
DROP SEQUENCE SEQ_ESTACAO_IOT;
DROP SEQUENCE SEQ_LEITURA_IOT;
DROP SEQUENCE SEQ_TIPO_ALERTA;
DROP SEQUENCE SEQ_ALERTA;
DROP SEQUENCE SEQ_ANALISE_IA;
DROP SEQUENCE SEQ_HISTORICO_ALERTA;
DROP SEQUENCE SEQ_NOTIFICACAO;

-- ============================================================
-- 3. SEQUENCES
-- ============================================================
CREATE SEQUENCE SEQ_LOG_ERRO          START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SEQ_USUARIO           START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SEQ_MUNICIPIO         START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SEQ_ZONA_RISCO        START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SEQ_ESTACAO_IOT       START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SEQ_LEITURA_IOT       START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SEQ_TIPO_ALERTA       START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SEQ_ALERTA            START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SEQ_ANALISE_IA        START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SEQ_HISTORICO_ALERTA  START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE SEQ_NOTIFICACAO       START WITH 1 INCREMENT BY 1 NOCACHE NOCYCLE;

-- ============================================================
-- 4. TABELAS
-- ============================================================

-- ------------------------------------------------------------
-- TB_LOG_ERRO
-- Auditoria de erros gerados pelas procedures
-- ------------------------------------------------------------
CREATE TABLE TB_LOG_ERRO (
    ID_LOG          NUMBER          NOT NULL,
    NM_PROCEDURE    VARCHAR2(100)   NOT NULL,
    NM_USUARIO      VARCHAR2(100)   NOT NULL,
    DT_OCORRENCIA   DATE            DEFAULT SYSDATE NOT NULL,
    CD_ERRO         NUMBER          NOT NULL,
    DS_MENSAGEM     VARCHAR2(4000),
    CONSTRAINT TB_LOG_ERRO_PK PRIMARY KEY (ID_LOG)
);

-- ------------------------------------------------------------
-- TB_USUARIO
-- Gestores e administradores da plataforma
-- ------------------------------------------------------------
CREATE TABLE TB_USUARIO (
    ID_USUARIO      NUMBER          NOT NULL,
    NM_USUARIO      VARCHAR2(150)   NOT NULL,
    DS_EMAIL        VARCHAR2(200)   NOT NULL,
    DS_SENHA_HASH   VARCHAR2(500)   NOT NULL,
    TP_PERFIL       VARCHAR2(10)    NOT NULL,
    ST_ATIVO        VARCHAR2(1)     DEFAULT 'S' NOT NULL,
    DT_CADASTRO     DATE            DEFAULT SYSDATE NOT NULL,
    CONSTRAINT TB_USUARIO_PK        PRIMARY KEY (ID_USUARIO),
    CONSTRAINT TB_USUARIO_EMAIL_UN  UNIQUE      (DS_EMAIL),
    CONSTRAINT CK_USUARIO_PERFIL    CHECK (TP_PERFIL IN ('ADMIN','GESTOR')),
    CONSTRAINT CK_USUARIO_ATIVO     CHECK (ST_ATIVO  IN ('S','N'))
);

-- ------------------------------------------------------------
-- TB_MUNICIPIO
-- Municípios monitorados com coordenadas geográficas
-- ------------------------------------------------------------
CREATE TABLE TB_MUNICIPIO (
    ID_MUNICIPIO    NUMBER          NOT NULL,
    NM_MUNICIPIO    VARCHAR2(200)   NOT NULL,
    NM_ESTADO       VARCHAR2(100)   NOT NULL,
    NR_LATITUDE     NUMBER(10,7)    NOT NULL,
    NR_LONGITUDE    NUMBER(10,7)    NOT NULL,
    NR_POPULACAO    NUMBER,
    ST_ATIVO        CHAR(1)         DEFAULT 'S' NOT NULL,
    DT_CADASTRO     DATE            DEFAULT SYSDATE NOT NULL,
    CONSTRAINT TB_MUNICIPIO_PK   PRIMARY KEY (ID_MUNICIPIO),
    CONSTRAINT CK_MUNICIPIO_ATIVO CHECK (ST_ATIVO IN ('S','N'))
);

-- ------------------------------------------------------------
-- TB_USUARIO_MUNICIPIO
-- Relacionamento N:N entre usuário e município
-- ------------------------------------------------------------
CREATE TABLE TB_USUARIO_MUNICIPIO (
    ID_USUARIO      NUMBER  NOT NULL,
    ID_MUNICIPIO    NUMBER  NOT NULL,
    DT_VINCULO      DATE    DEFAULT SYSDATE NOT NULL,
    CONSTRAINT TB_USUARIO_MUNICIPIO_PK PRIMARY KEY (ID_USUARIO, ID_MUNICIPIO),
    CONSTRAINT FK_USUMUN_USUARIO    FOREIGN KEY (ID_USUARIO)   REFERENCES TB_USUARIO   (ID_USUARIO),
    CONSTRAINT FK_USUMUN_MUNICIPIO  FOREIGN KEY (ID_MUNICIPIO) REFERENCES TB_MUNICIPIO (ID_MUNICIPIO)
);

-- ------------------------------------------------------------
-- TB_ZONA_RISCO
-- Zonas de risco cadastradas por município
-- ------------------------------------------------------------
CREATE TABLE TB_ZONA_RISCO (
    ID_ZONA             NUMBER          NOT NULL,
    ID_MUNICIPIO        NUMBER          NOT NULL,
    NM_ZONA             VARCHAR2(200)   NOT NULL,
    DS_DESCRICAO        VARCHAR2(500),
    NR_LATITUDE         NUMBER(10,7)    NOT NULL,
    NR_LONGITUDE        NUMBER(10,7)    NOT NULL,
    NR_LIMIAR_ALERTA    NUMBER(1)       DEFAULT 3 NOT NULL,
    ST_ATIVO            VARCHAR2(1)     DEFAULT 'S' NOT NULL,
    DT_CADASTRO         DATE            DEFAULT SYSDATE NOT NULL,
    CONSTRAINT TB_ZONA_RISCO_PK     PRIMARY KEY (ID_ZONA),
    CONSTRAINT FK_ZONA_MUNICIPIO    FOREIGN KEY (ID_MUNICIPIO) REFERENCES TB_MUNICIPIO (ID_MUNICIPIO),
    CONSTRAINT CK_ZONA_LIMIAR       CHECK (NR_LIMIAR_ALERTA BETWEEN 1 AND 5),
    CONSTRAINT CK_ZONA_ATIVO        CHECK (ST_ATIVO IN ('S','N'))
);

-- ------------------------------------------------------------
-- TB_ESTACAO_IOT
-- Estações ESP32 instaladas por zona de risco
-- ------------------------------------------------------------
CREATE TABLE TB_ESTACAO_IOT (
    ID_ESTACAO      NUMBER          NOT NULL,
    ID_ZONA         NUMBER          NOT NULL,
    NM_ESTACAO      VARCHAR2(200)   NOT NULL,
    DS_LOCALIZACAO  VARCHAR2(300),
    ST_ATIVO        VARCHAR2(1)     DEFAULT 'S' NOT NULL,
    DT_INSTALACAO   DATE            DEFAULT SYSDATE NOT NULL,
    CONSTRAINT TB_ESTACAO_IOT_PK    PRIMARY KEY (ID_ESTACAO),
    CONSTRAINT FK_ESTACAO_ZONA      FOREIGN KEY (ID_ZONA) REFERENCES TB_ZONA_RISCO (ID_ZONA),
    CONSTRAINT CK_ESTACAO_ATIVO     CHECK (ST_ATIVO IN ('S','N'))
);

-- ------------------------------------------------------------
-- TB_LEITURA_IOT
-- Leituras publicadas pelo ESP32 via MQTT
-- Tabela base para o bloco LAG/LEAD
-- ------------------------------------------------------------
CREATE TABLE TB_LEITURA_IOT (
    ID_LEITURA      NUMBER      NOT NULL,
    ID_ESTACAO      NUMBER      NOT NULL,
    NR_TEMPERATURA  NUMBER(5,2) NOT NULL,
    NR_UMIDADE      NUMBER(5,2) NOT NULL,
    NR_CHUVA_MM     NUMBER(6,2) DEFAULT 0 NOT NULL,
    NR_INDICE_RISCO NUMBER(1) NOT NULL,
    DT_LEITURA      DATE        DEFAULT SYSDATE NOT NULL,
    CONSTRAINT TB_LEITURA_IOT_PK    PRIMARY KEY (ID_LEITURA),
    CONSTRAINT FK_LEITURA_ESTACAO   FOREIGN KEY (ID_ESTACAO) REFERENCES TB_ESTACAO_IOT (ID_ESTACAO),
    CONSTRAINT CK_LEITURA_INDICE    CHECK (NR_INDICE_RISCO BETWEEN 1 AND 5),
    CONSTRAINT CK_LEITURA_UMIDADE   CHECK (NR_UMIDADE BETWEEN 0 AND 100)
);

-- ------------------------------------------------------------
-- TB_TIPO_ALERTA
-- Domínio de tipos de alerta
-- ------------------------------------------------------------
CREATE TABLE TB_TIPO_ALERTA (
    ID_TIPO_ALERTA  NUMBER          NOT NULL,
    NM_TIPO         VARCHAR2(50)    NOT NULL,
    DS_DESCRICAO    VARCHAR2(300),
    CONSTRAINT TB_TIPO_ALERTA_PK    PRIMARY KEY (ID_TIPO_ALERTA),
    CONSTRAINT UK_TIPO_ALERTA_NOME  UNIQUE      (NM_TIPO)
);

-- ------------------------------------------------------------
-- TB_ALERTA
-- Alertas gerados automaticamente pela API Java
-- ------------------------------------------------------------
CREATE TABLE TB_ALERTA (
    ID_ALERTA       NUMBER          NOT NULL,
    ID_ZONA         NUMBER          NOT NULL,
    ID_TIPO_ALERTA  NUMBER          NOT NULL,
    NR_NIVEL_RISCO  NUMBER(1)       NOT NULL,
    ST_STATUS       VARCHAR2(20)    NOT NULL,
    DS_OBSERVACAO   VARCHAR2(1000),
    DT_CRIACAO      DATE            DEFAULT SYSDATE NOT NULL,
    DT_FECHAMENTO   DATE,
    CONSTRAINT TB_ALERTA_PK         PRIMARY KEY (ID_ALERTA),
    CONSTRAINT FK_ALERTA_ZONA       FOREIGN KEY (ID_ZONA)        REFERENCES TB_ZONA_RISCO  (ID_ZONA),
    CONSTRAINT FK_ALERTA_TIPO       FOREIGN KEY (ID_TIPO_ALERTA) REFERENCES TB_TIPO_ALERTA (ID_TIPO_ALERTA),
    CONSTRAINT CK_ALERTA_NIVEL      CHECK (NR_NIVEL_RISCO BETWEEN 1 AND 5),
    CONSTRAINT CK_ALERTA_STATUS     CHECK (ST_STATUS IN ('ATIVO','EM_ATENDIMENTO','FECHADO','CANCELADO')),
    CONSTRAINT CK_ALERTA_FECHAMENTO CHECK (DT_FECHAMENTO IS NULL OR DT_FECHAMENTO >= DT_CRIACAO)
);

-- ------------------------------------------------------------
-- TB_ANALISE_IA
-- Análise textual gerada pela Claude API (1:1 com alerta)
-- ------------------------------------------------------------
CREATE TABLE TB_ANALISE_IA (
    ID_ANALISE      NUMBER          NOT NULL,
    ID_ALERTA       NUMBER          NOT NULL,
    DS_PROMPT       VARCHAR2(2000),
    DS_RESPOSTA     CLOB            NOT NULL,
    DS_MODELO_IA    VARCHAR2(100)   DEFAULT 'claude-sonnet-4-20250514',
    NR_TOKENS_USADOS NUMBER,
    DT_GERACAO      DATE            DEFAULT SYSDATE NOT NULL,
    CONSTRAINT TB_ANALISE_IA_PK     PRIMARY KEY (ID_ANALISE),
    CONSTRAINT FK_ANALISE_ALERTA    FOREIGN KEY (ID_ALERTA) REFERENCES TB_ALERTA (ID_ALERTA),
    CONSTRAINT UK_ANALISE_ALERTA    UNIQUE (ID_ALERTA)
);

-- ------------------------------------------------------------
-- TB_HISTORICO_ALERTA
-- Evolução de status por alerta — populada por trigger
-- ------------------------------------------------------------
CREATE TABLE TB_HISTORICO_ALERTA (
    ID_HISTORICO    NUMBER          NOT NULL,
    ID_ALERTA       NUMBER          NOT NULL,
    ST_STATUS_ANT   VARCHAR2(20),
    ST_STATUS_NOVO  VARCHAR2(20)    NOT NULL,
    NR_INDICE_RISCO NUMBER(1),
    DS_OBSERVACAO   VARCHAR2(500),
    NM_USUARIO_MOD  VARCHAR2(150),
    DT_ALTERACAO    DATE            DEFAULT SYSDATE NOT NULL,
    CONSTRAINT TB_HISTORICO_ALERTA_PK   PRIMARY KEY (ID_HISTORICO),
    CONSTRAINT FK_HISTORICO_ALERTA      FOREIGN KEY (ID_ALERTA) REFERENCES TB_ALERTA (ID_ALERTA)
);

-- ------------------------------------------------------------
-- TB_NOTIFICACAO
-- Notificações enviadas aos gestores
-- ------------------------------------------------------------
CREATE TABLE TB_NOTIFICACAO (
    ID_NOTIFICACAO  NUMBER          NOT NULL,
    ID_USUARIO      NUMBER          NOT NULL,
    ID_ALERTA       NUMBER          NOT NULL,
    TP_NOTIFICACAO  VARCHAR2(20)    NOT NULL,
    DS_TITULO       VARCHAR2(200),
    DS_MENSAGEM     VARCHAR2(2000),
    ST_LIDA         CHAR(1)         DEFAULT 'N' NOT NULL,
    DT_ENVIO        DATE            DEFAULT SYSDATE NOT NULL,
    CONSTRAINT TB_NOTIFICACAO_PK        PRIMARY KEY (ID_NOTIFICACAO),
    CONSTRAINT FK_NOTIF_USUARIO         FOREIGN KEY (ID_USUARIO) REFERENCES TB_USUARIO (ID_USUARIO),
    CONSTRAINT FK_NOTIF_ALERTA          FOREIGN KEY (ID_ALERTA)  REFERENCES TB_ALERTA  (ID_ALERTA),
    CONSTRAINT CK_NOTIF_TIPO            CHECK (TP_NOTIFICACAO IN ('ALERTA','URGENTE','INFO')),
    CONSTRAINT CK_NOTIF_LIDA            CHECK (ST_LIDA IN ('S','N'))
);

-- ============================================================
-- 5. CARGA INICIAL — DADOS FIXOS DE DOMÍNIO
-- ============================================================

INSERT INTO TB_TIPO_ALERTA (ID_TIPO_ALERTA, NM_TIPO, DS_DESCRICAO)
VALUES (SEQ_TIPO_ALERTA.NEXTVAL, 'DESLIZAMENTO',
        'Risco de deslizamento de terra detectado por variação de solo via satélite');

INSERT INTO TB_TIPO_ALERTA (ID_TIPO_ALERTA, NM_TIPO, DS_DESCRICAO)
VALUES (SEQ_TIPO_ALERTA.NEXTVAL, 'ENCHENTE',
        'Risco de enchente por acúmulo de chuva e saturação do solo');

INSERT INTO TB_TIPO_ALERTA (ID_TIPO_ALERTA, NM_TIPO, DS_DESCRICAO)
VALUES (SEQ_TIPO_ALERTA.NEXTVAL, 'SECA',
        'Risco de seca prolongada detectado por índice de vegetação e umidade do solo');

INSERT INTO TB_TIPO_ALERTA (ID_TIPO_ALERTA, NM_TIPO, DS_DESCRICAO)
VALUES (SEQ_TIPO_ALERTA.NEXTVAL, 'EROSAO',
        'Risco de erosão acelerada detectado por variação de cobertura vegetal');
COMMIT;


-- ============================================================
-- ORBITALERT - PROCEDURES DE CARGA (Oracle)
-- Mastering Relational and Non-Relational Database
-- FIAP Global Solution 2026/1 - Turma 2TDS Fevereiro
-- Gabriel Sbrana Campos     - RM 565849
-- Moises Waidemann          - RM 563719
-- Thiago Rodrigues da Mota  - RM 563650
-- Richard Freitas           - RM 566127
-- ============================================================

-- ============================================================
-- PRC_INSERT_LOG_ERRO
-- PRAGMA AUTONOMOUS_TRANSACTION garante que o log seja
-- gravado mesmo quando a transacao principal sofre rollback
-- ============================================================
CREATE OR REPLACE PROCEDURE PRC_INSERT_LOG_ERRO (
    P_NM_PROCEDURE IN TB_LOG_ERRO.NM_PROCEDURE%TYPE,
    P_CD_ERRO      IN TB_LOG_ERRO.CD_ERRO%TYPE,
    P_DS_MENSAGEM  IN TB_LOG_ERRO.DS_MENSAGEM%TYPE
) IS
    PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
    INSERT INTO TB_LOG_ERRO (
        ID_LOG, NM_PROCEDURE, NM_USUARIO,
        DT_OCORRENCIA, CD_ERRO, DS_MENSAGEM
    ) VALUES (
        SEQ_LOG_ERRO.NEXTVAL, P_NM_PROCEDURE, USER,
        SYSDATE, P_CD_ERRO, P_DS_MENSAGEM
    );
    COMMIT;
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        ROLLBACK;
    WHEN VALUE_ERROR THEN
        ROLLBACK;
    WHEN OTHERS THEN
        ROLLBACK;
END PRC_INSERT_LOG_ERRO;
/

-- ============================================================
-- PRC_INSERT_USUARIO
-- ============================================================
CREATE OR REPLACE PROCEDURE PRC_INSERT_USUARIO (
    P_NM_USUARIO    IN TB_USUARIO.NM_USUARIO%TYPE,
    P_DS_EMAIL      IN TB_USUARIO.DS_EMAIL%TYPE,
    P_DS_SENHA_HASH IN TB_USUARIO.DS_SENHA_HASH%TYPE,
    P_TP_PERFIL     IN TB_USUARIO.TP_PERFIL%TYPE,
    P_ST_ATIVO      IN TB_USUARIO.ST_ATIVO%TYPE
) IS
BEGIN
    INSERT INTO TB_USUARIO (
        ID_USUARIO, NM_USUARIO, DS_EMAIL,
        DS_SENHA_HASH, TP_PERFIL, ST_ATIVO, DT_CADASTRO
    ) VALUES (
        SEQ_USUARIO.NEXTVAL, P_NM_USUARIO, P_DS_EMAIL,
        P_DS_SENHA_HASH, P_TP_PERFIL, P_ST_ATIVO, SYSDATE
    );
    COMMIT;
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        PRC_INSERT_LOG_ERRO('PRC_INSERT_USUARIO', SQLCODE, SQLERRM);
        COMMIT;
    WHEN VALUE_ERROR THEN
        PRC_INSERT_LOG_ERRO('PRC_INSERT_USUARIO', SQLCODE, SQLERRM);
        COMMIT;
    WHEN OTHERS THEN
        PRC_INSERT_LOG_ERRO('PRC_INSERT_USUARIO', SQLCODE, SQLERRM);
        COMMIT;
END PRC_INSERT_USUARIO;
/

-- ============================================================
-- PRC_INSERT_MUNICIPIO
-- ============================================================
CREATE OR REPLACE PROCEDURE PRC_INSERT_MUNICIPIO (
    P_NM_MUNICIPIO  IN TB_MUNICIPIO.NM_MUNICIPIO%TYPE,
    P_NM_ESTADO     IN TB_MUNICIPIO.NM_ESTADO%TYPE,
    P_NR_LATITUDE   IN TB_MUNICIPIO.NR_LATITUDE%TYPE,
    P_NR_LONGITUDE  IN TB_MUNICIPIO.NR_LONGITUDE%TYPE,
    P_NR_POPULACAO  IN TB_MUNICIPIO.NR_POPULACAO%TYPE,
    P_ST_ATIVO      IN TB_MUNICIPIO.ST_ATIVO%TYPE
) IS
BEGIN
    INSERT INTO TB_MUNICIPIO (
        ID_MUNICIPIO, NM_MUNICIPIO, NM_ESTADO,
        NR_LATITUDE, NR_LONGITUDE, NR_POPULACAO,
        ST_ATIVO, DT_CADASTRO
    ) VALUES (
        SEQ_MUNICIPIO.NEXTVAL, P_NM_MUNICIPIO, P_NM_ESTADO,
        P_NR_LATITUDE, P_NR_LONGITUDE, P_NR_POPULACAO,
        P_ST_ATIVO, SYSDATE
    );
    COMMIT;
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        PRC_INSERT_LOG_ERRO('PRC_INSERT_MUNICIPIO', SQLCODE, SQLERRM);
        COMMIT;
    WHEN NO_DATA_FOUND THEN
        PRC_INSERT_LOG_ERRO('PRC_INSERT_MUNICIPIO', SQLCODE, SQLERRM);
        COMMIT;
    WHEN OTHERS THEN
        PRC_INSERT_LOG_ERRO('PRC_INSERT_MUNICIPIO', SQLCODE, SQLERRM);
        COMMIT;
END PRC_INSERT_MUNICIPIO;
/

-- ============================================================
-- PRC_INSERT_USUARIO_MUNICIPIO
-- ============================================================
CREATE OR REPLACE PROCEDURE PRC_INSERT_USUARIO_MUNICIPIO (
    P_ID_USUARIO   IN TB_USUARIO_MUNICIPIO.ID_USUARIO%TYPE,
    P_ID_MUNICIPIO IN TB_USUARIO_MUNICIPIO.ID_MUNICIPIO%TYPE
) IS
BEGIN
    INSERT INTO TB_USUARIO_MUNICIPIO (
        ID_USUARIO, ID_MUNICIPIO, DT_VINCULO
    ) VALUES (
        P_ID_USUARIO, P_ID_MUNICIPIO, SYSDATE
    );
    COMMIT;
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        PRC_INSERT_LOG_ERRO('PRC_INSERT_USUARIO_MUNICIPIO', SQLCODE, SQLERRM);
        COMMIT;
    WHEN NO_DATA_FOUND THEN
        PRC_INSERT_LOG_ERRO('PRC_INSERT_USUARIO_MUNICIPIO', SQLCODE, SQLERRM);
        COMMIT;
    WHEN OTHERS THEN
        PRC_INSERT_LOG_ERRO('PRC_INSERT_USUARIO_MUNICIPIO', SQLCODE, SQLERRM);
        COMMIT;
END PRC_INSERT_USUARIO_MUNICIPIO;
/

-- ============================================================
-- PRC_INSERT_ZONA_RISCO
-- ============================================================
CREATE OR REPLACE PROCEDURE PRC_INSERT_ZONA_RISCO (
    P_ID_MUNICIPIO     IN TB_ZONA_RISCO.ID_MUNICIPIO%TYPE,
    P_NM_ZONA          IN TB_ZONA_RISCO.NM_ZONA%TYPE,
    P_DS_DESCRICAO     IN TB_ZONA_RISCO.DS_DESCRICAO%TYPE,
    P_NR_LATITUDE      IN TB_ZONA_RISCO.NR_LATITUDE%TYPE,
    P_NR_LONGITUDE     IN TB_ZONA_RISCO.NR_LONGITUDE%TYPE,
    P_NR_LIMIAR_ALERTA IN TB_ZONA_RISCO.NR_LIMIAR_ALERTA%TYPE,
    P_ST_ATIVO         IN TB_ZONA_RISCO.ST_ATIVO%TYPE
) IS
BEGIN
    INSERT INTO TB_ZONA_RISCO (
        ID_ZONA, ID_MUNICIPIO, NM_ZONA, DS_DESCRICAO,
        NR_LATITUDE, NR_LONGITUDE, NR_LIMIAR_ALERTA,
        ST_ATIVO, DT_CADASTRO
    ) VALUES (
        SEQ_ZONA_RISCO.NEXTVAL, P_ID_MUNICIPIO, P_NM_ZONA, P_DS_DESCRICAO,
        P_NR_LATITUDE, P_NR_LONGITUDE, P_NR_LIMIAR_ALERTA,
        P_ST_ATIVO, SYSDATE
    );
    COMMIT;
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        PRC_INSERT_LOG_ERRO('PRC_INSERT_ZONA_RISCO', SQLCODE, SQLERRM);
        COMMIT;
    WHEN NO_DATA_FOUND THEN
        PRC_INSERT_LOG_ERRO('PRC_INSERT_ZONA_RISCO', SQLCODE, SQLERRM);
        COMMIT;
    WHEN OTHERS THEN
        PRC_INSERT_LOG_ERRO('PRC_INSERT_ZONA_RISCO', SQLCODE, SQLERRM);
        COMMIT;
END PRC_INSERT_ZONA_RISCO;
/

-- ============================================================
-- PRC_INSERT_ESTACAO_IOT
-- ============================================================
CREATE OR REPLACE PROCEDURE PRC_INSERT_ESTACAO_IOT (
    P_ID_ZONA    IN TB_ESTACAO_IOT.ID_ZONA%TYPE,
    P_NM_ESTACAO IN TB_ESTACAO_IOT.NM_ESTACAO%TYPE,
    P_DS_LOCAL   IN TB_ESTACAO_IOT.DS_LOCALIZACAO%TYPE,
    P_ST_ATIVO   IN TB_ESTACAO_IOT.ST_ATIVO%TYPE
) IS
BEGIN
    INSERT INTO TB_ESTACAO_IOT (
        ID_ESTACAO, ID_ZONA, NM_ESTACAO,
        DS_LOCALIZACAO, ST_ATIVO, DT_INSTALACAO
    ) VALUES (
        SEQ_ESTACAO_IOT.NEXTVAL, P_ID_ZONA, P_NM_ESTACAO,
        P_DS_LOCAL, P_ST_ATIVO, SYSDATE
    );
    COMMIT;
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        PRC_INSERT_LOG_ERRO('PRC_INSERT_ESTACAO_IOT', SQLCODE, SQLERRM);
        COMMIT;
    WHEN NO_DATA_FOUND THEN
        PRC_INSERT_LOG_ERRO('PRC_INSERT_ESTACAO_IOT', SQLCODE, SQLERRM);
        COMMIT;
    WHEN OTHERS THEN
        PRC_INSERT_LOG_ERRO('PRC_INSERT_ESTACAO_IOT', SQLCODE, SQLERRM);
        COMMIT;
END PRC_INSERT_ESTACAO_IOT;
/

-- ============================================================
-- PRC_INSERT_LEITURA_IOT
-- ============================================================
CREATE OR REPLACE PROCEDURE PRC_INSERT_LEITURA_IOT (
    P_ID_ESTACAO  IN TB_LEITURA_IOT.ID_ESTACAO%TYPE,
    P_NR_TEMP     IN TB_LEITURA_IOT.NR_TEMPERATURA%TYPE,
    P_NR_UMIDADE  IN TB_LEITURA_IOT.NR_UMIDADE%TYPE,
    P_NR_CHUVA_MM IN TB_LEITURA_IOT.NR_CHUVA_MM%TYPE,
    P_NR_INDICE   IN TB_LEITURA_IOT.NR_INDICE_RISCO%TYPE,
    P_DT_LEITURA  IN TB_LEITURA_IOT.DT_LEITURA%TYPE
) IS
BEGIN
    INSERT INTO TB_LEITURA_IOT (
        ID_LEITURA, ID_ESTACAO, NR_TEMPERATURA,
        NR_UMIDADE, NR_CHUVA_MM, NR_INDICE_RISCO, DT_LEITURA
    ) VALUES (
        SEQ_LEITURA_IOT.NEXTVAL, P_ID_ESTACAO, P_NR_TEMP,
        P_NR_UMIDADE, P_NR_CHUVA_MM, P_NR_INDICE, P_DT_LEITURA
    );
    COMMIT;
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        PRC_INSERT_LOG_ERRO('PRC_INSERT_LEITURA_IOT', SQLCODE, SQLERRM);
        COMMIT;
    WHEN VALUE_ERROR THEN
        PRC_INSERT_LOG_ERRO('PRC_INSERT_LEITURA_IOT', SQLCODE, SQLERRM);
        COMMIT;
    WHEN OTHERS THEN
        PRC_INSERT_LOG_ERRO('PRC_INSERT_LEITURA_IOT', SQLCODE, SQLERRM);
        COMMIT;
END PRC_INSERT_LEITURA_IOT;
/

-- ============================================================
-- PRC_INSERT_ALERTA
-- ============================================================
CREATE OR REPLACE PROCEDURE PRC_INSERT_ALERTA (
    P_ID_ZONA       IN TB_ALERTA.ID_ZONA%TYPE,
    P_ID_TIPO       IN TB_ALERTA.ID_TIPO_ALERTA%TYPE,
    P_NR_NIVEL      IN TB_ALERTA.NR_NIVEL_RISCO%TYPE,
    P_ST_STATUS     IN TB_ALERTA.ST_STATUS%TYPE,
    P_DS_OBS        IN TB_ALERTA.DS_OBSERVACAO%TYPE,
    P_DT_CRIACAO    IN TB_ALERTA.DT_CRIACAO%TYPE,
    P_DT_FECHAMENTO IN TB_ALERTA.DT_FECHAMENTO%TYPE
) IS
BEGIN
    INSERT INTO TB_ALERTA (
        ID_ALERTA, ID_ZONA, ID_TIPO_ALERTA,
        NR_NIVEL_RISCO, ST_STATUS, DS_OBSERVACAO,
        DT_CRIACAO, DT_FECHAMENTO
    ) VALUES (
        SEQ_ALERTA.NEXTVAL, P_ID_ZONA, P_ID_TIPO,
        P_NR_NIVEL, P_ST_STATUS, P_DS_OBS,
        P_DT_CRIACAO, P_DT_FECHAMENTO
    );
    COMMIT;
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        PRC_INSERT_LOG_ERRO('PRC_INSERT_ALERTA', SQLCODE, SQLERRM);
        COMMIT;
    WHEN NO_DATA_FOUND THEN
        PRC_INSERT_LOG_ERRO('PRC_INSERT_ALERTA', SQLCODE, SQLERRM);
        COMMIT;
    WHEN OTHERS THEN
        PRC_INSERT_LOG_ERRO('PRC_INSERT_ALERTA', SQLCODE, SQLERRM);
        COMMIT;
END PRC_INSERT_ALERTA;
/

-- ============================================================
-- PRC_INSERT_ANALISE_IA
-- ============================================================
CREATE OR REPLACE PROCEDURE PRC_INSERT_ANALISE_IA (
    P_ID_ALERTA   IN TB_ANALISE_IA.ID_ALERTA%TYPE,
    P_DS_PROMPT   IN TB_ANALISE_IA.DS_PROMPT%TYPE,
    P_DS_RESPOSTA IN TB_ANALISE_IA.DS_RESPOSTA%TYPE,
    P_DS_MODELO   IN TB_ANALISE_IA.DS_MODELO_IA%TYPE,
    P_NR_TOKENS   IN TB_ANALISE_IA.NR_TOKENS_USADOS%TYPE
) IS
BEGIN
    INSERT INTO TB_ANALISE_IA (
        ID_ANALISE, ID_ALERTA, DS_PROMPT,
        DS_RESPOSTA, DS_MODELO_IA, NR_TOKENS_USADOS, DT_GERACAO
    ) VALUES (
        SEQ_ANALISE_IA.NEXTVAL, P_ID_ALERTA, P_DS_PROMPT,
        P_DS_RESPOSTA, P_DS_MODELO, P_NR_TOKENS, SYSDATE
    );
    COMMIT;
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        PRC_INSERT_LOG_ERRO('PRC_INSERT_ANALISE_IA', SQLCODE, SQLERRM);
        COMMIT;
    WHEN NO_DATA_FOUND THEN
        PRC_INSERT_LOG_ERRO('PRC_INSERT_ANALISE_IA', SQLCODE, SQLERRM);
        COMMIT;
    WHEN OTHERS THEN
        PRC_INSERT_LOG_ERRO('PRC_INSERT_ANALISE_IA', SQLCODE, SQLERRM);
        COMMIT;
END PRC_INSERT_ANALISE_IA;
/

-- ============================================================
-- PRC_INSERT_HISTORICO_ALERTA
-- Normalmente populada pela trigger TRG_HISTORICO_ALERTA
-- Esta procedure permite insercao manual para carga de dados
-- ============================================================
CREATE OR REPLACE PROCEDURE PRC_INSERT_HISTORICO_ALERTA (
    P_ID_ALERTA  IN TB_HISTORICO_ALERTA.ID_ALERTA%TYPE,
    P_ST_ANT     IN TB_HISTORICO_ALERTA.ST_STATUS_ANT%TYPE,
    P_ST_NOVO    IN TB_HISTORICO_ALERTA.ST_STATUS_NOVO%TYPE,
    P_NR_INDICE  IN TB_HISTORICO_ALERTA.NR_INDICE_RISCO%TYPE,
    P_DS_OBS     IN TB_HISTORICO_ALERTA.DS_OBSERVACAO%TYPE,
    P_NM_USUARIO IN TB_HISTORICO_ALERTA.NM_USUARIO_MOD%TYPE
) IS
BEGIN
    INSERT INTO TB_HISTORICO_ALERTA (
        ID_HISTORICO, ID_ALERTA, ST_STATUS_ANT,
        ST_STATUS_NOVO, NR_INDICE_RISCO, DS_OBSERVACAO,
        NM_USUARIO_MOD, DT_ALTERACAO
    ) VALUES (
        SEQ_HISTORICO_ALERTA.NEXTVAL, P_ID_ALERTA, P_ST_ANT,
        P_ST_NOVO, P_NR_INDICE, P_DS_OBS,
        P_NM_USUARIO, SYSDATE
    );
    COMMIT;
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        PRC_INSERT_LOG_ERRO('PRC_INSERT_HISTORICO_ALERTA', SQLCODE, SQLERRM);
        COMMIT;
    WHEN NO_DATA_FOUND THEN
        PRC_INSERT_LOG_ERRO('PRC_INSERT_HISTORICO_ALERTA', SQLCODE, SQLERRM);
        COMMIT;
    WHEN OTHERS THEN
        PRC_INSERT_LOG_ERRO('PRC_INSERT_HISTORICO_ALERTA', SQLCODE, SQLERRM);
        COMMIT;
END PRC_INSERT_HISTORICO_ALERTA;
/

-- ============================================================
-- PRC_INSERT_NOTIFICACAO
-- ============================================================
CREATE OR REPLACE PROCEDURE PRC_INSERT_NOTIFICACAO (
    P_ID_USUARIO  IN TB_NOTIFICACAO.ID_USUARIO%TYPE,
    P_ID_ALERTA   IN TB_NOTIFICACAO.ID_ALERTA%TYPE,
    P_TP_NOTIF    IN TB_NOTIFICACAO.TP_NOTIFICACAO%TYPE,
    P_DS_TITULO   IN TB_NOTIFICACAO.DS_TITULO%TYPE,
    P_DS_MENSAGEM IN TB_NOTIFICACAO.DS_MENSAGEM%TYPE,
    P_ST_LIDA     IN TB_NOTIFICACAO.ST_LIDA%TYPE
) IS
BEGIN
    INSERT INTO TB_NOTIFICACAO (
        ID_NOTIFICACAO, ID_USUARIO, ID_ALERTA,
        TP_NOTIFICACAO, DS_TITULO, DS_MENSAGEM,
        ST_LIDA, DT_ENVIO
    ) VALUES (
        SEQ_NOTIFICACAO.NEXTVAL, P_ID_USUARIO, P_ID_ALERTA,
        P_TP_NOTIF, P_DS_TITULO, P_DS_MENSAGEM,
        P_ST_LIDA, SYSDATE
    );
    COMMIT;
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        PRC_INSERT_LOG_ERRO('PRC_INSERT_NOTIFICACAO', SQLCODE, SQLERRM);
        COMMIT;
    WHEN NO_DATA_FOUND THEN
        PRC_INSERT_LOG_ERRO('PRC_INSERT_NOTIFICACAO', SQLCODE, SQLERRM);
        COMMIT;
    WHEN OTHERS THEN
        PRC_INSERT_LOG_ERRO('PRC_INSERT_NOTIFICACAO', SQLCODE, SQLERRM);
        COMMIT;
END PRC_INSERT_NOTIFICACAO;
/

-- ============================================================
-- TRIGGER TRG_HISTORICO_ALERTA
-- Grava automaticamente cada mudanca de status em TB_ALERTA
-- ============================================================
CREATE OR REPLACE TRIGGER TRG_HISTORICO_ALERTA
    AFTER UPDATE OF ST_STATUS ON TB_ALERTA
    FOR EACH ROW
BEGIN
    INSERT INTO TB_HISTORICO_ALERTA (
        ID_HISTORICO, ID_ALERTA, ST_STATUS_ANT,
        ST_STATUS_NOVO, NR_INDICE_RISCO,
        NM_USUARIO_MOD, DT_ALTERACAO
    ) VALUES (
        SEQ_HISTORICO_ALERTA.NEXTVAL, :NEW.ID_ALERTA, :OLD.ST_STATUS,
        :NEW.ST_STATUS, :NEW.NR_NIVEL_RISCO,
        USER, SYSDATE
    );
EXCEPTION
    WHEN OTHERS THEN
        NULL;
END TRG_HISTORICO_ALERTA;
/

-- ============================================================
-- FN_NIVEL_RISCO_TEXTO
-- Converte indice numerico 1-5 em texto descritivo
-- ============================================================
CREATE OR REPLACE FUNCTION FN_NIVEL_RISCO_TEXTO (
    P_NIVEL IN NUMBER
) RETURN VARCHAR2 IS
    V_TEXTO VARCHAR2(20);
BEGIN
    CASE P_NIVEL
        WHEN 1 THEN V_TEXTO := 'MUITO BAIXO';
        WHEN 2 THEN V_TEXTO := 'BAIXO';
        WHEN 3 THEN V_TEXTO := 'MODERADO';
        WHEN 4 THEN V_TEXTO := 'ALTO';
        WHEN 5 THEN V_TEXTO := 'CRITICO';
        ELSE        V_TEXTO := 'INDEFINIDO';
    END CASE;
    RETURN V_TEXTO;
EXCEPTION
    WHEN OTHERS THEN
        RETURN 'INDEFINIDO';
END FN_NIVEL_RISCO_TEXTO;
/

-- ============================================================
-- FN_ALERTAS_ATIVOS
-- Retorna contagem de alertas ativos por municipio
-- ============================================================
CREATE OR REPLACE FUNCTION FN_ALERTAS_ATIVOS (
    P_ID_MUNICIPIO IN NUMBER
) RETURN NUMBER IS
    V_COUNT NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO   V_COUNT
    FROM   TB_ALERTA A
    JOIN   TB_ZONA_RISCO Z ON A.ID_ZONA = Z.ID_ZONA
    WHERE  Z.ID_MUNICIPIO = P_ID_MUNICIPIO
      AND  A.ST_STATUS    = 'ATIVO';
    RETURN V_COUNT;
EXCEPTION
    WHEN NO_DATA_FOUND THEN RETURN 0;
    WHEN OTHERS        THEN RETURN 0;
END FN_ALERTAS_ATIVOS;
/

-- ============================================================
-- ORBITALERT - CARGA DE DADOS (Oracle)
-- Mastering Relational and Non-Relational Database
-- FIAP Global Solution 2026/1 - Turma 2TDS Fevereiro
-- Gabriel Sbrana Campos     - RM 565849
-- Moises Waidemann          - RM 563719
-- Thiago Rodrigues da Mota  - RM 563650
-- Richard Freitas           - RM 566127
-- ============================================================

-- ============================================================
-- CARGA TB_USUARIO (6 registros: 2 ADMINs + 4 GESTOREs)
-- ============================================================
DECLARE
    V_NM  VARCHAR2(150) := 'Gabriel Sbrana';
    V_EML VARCHAR2(200) := 'gabriel@orbitalert.com.br';
    V_SEN VARCHAR2(500) := '$2a$10$hashBCryptAdminGabriel001';
    V_PRF VARCHAR2(10)  := 'ADMIN';
    V_STA VARCHAR2(1)   := 'S';
BEGIN
    PRC_INSERT_USUARIO(V_NM, V_EML, V_SEN, V_PRF, V_STA);
END;
/

DECLARE
    V_NM  VARCHAR2(150) := 'Moises Waidemann';
    V_EML VARCHAR2(200) := 'moises@orbitalert.com.br';
    V_SEN VARCHAR2(500) := '$2a$10$hashBCryptAdminMoises002';
    V_PRF VARCHAR2(10)  := 'ADMIN';
    V_STA VARCHAR2(1)   := 'S';
BEGIN
    PRC_INSERT_USUARIO(V_NM, V_EML, V_SEN, V_PRF, V_STA);
END;
/

DECLARE
    V_NM  VARCHAR2(150) := 'Carlos Defesa Civil RJ';
    V_EML VARCHAR2(200) := 'carlos.defesa@rj.gov.br';
    V_SEN VARCHAR2(500) := '$2a$10$hashBCryptGestorCarlos003';
    V_PRF VARCHAR2(10)  := 'GESTOR';
    V_STA VARCHAR2(1)   := 'S';
BEGIN
    PRC_INSERT_USUARIO(V_NM, V_EML, V_SEN, V_PRF, V_STA);
END;
/

DECLARE
    V_NM  VARCHAR2(150) := 'Ana Lima Defesa Civil SC';
    V_EML VARCHAR2(200) := 'ana.lima@sc.gov.br';
    V_SEN VARCHAR2(500) := '$2a$10$hashBCryptGestorAna004';
    V_PRF VARCHAR2(10)  := 'GESTOR';
    V_STA VARCHAR2(1)   := 'S';
BEGIN
    PRC_INSERT_USUARIO(V_NM, V_EML, V_SEN, V_PRF, V_STA);
END;
/

DECLARE
    V_NM  VARCHAR2(150) := 'Roberto Prefeitura Petropolis';
    V_EML VARCHAR2(200) := 'roberto@petropolis.rj.gov.br';
    V_SEN VARCHAR2(500) := '$2a$10$hashBCryptGestorRoberto005';
    V_PRF VARCHAR2(10)  := 'GESTOR';
    V_STA VARCHAR2(1)   := 'S';
BEGIN
    PRC_INSERT_USUARIO(V_NM, V_EML, V_SEN, V_PRF, V_STA);
END;
/

DECLARE
    V_NM  VARCHAR2(150) := 'Fernanda Operadora SP';
    V_EML VARCHAR2(200) := 'fernanda@saosebastiao.sp.gov.br';
    V_SEN VARCHAR2(500) := '$2a$10$hashBCryptGestorFernanda006';
    V_PRF VARCHAR2(10)  := 'GESTOR';
    V_STA VARCHAR2(1)   := 'S';
BEGIN
    PRC_INSERT_USUARIO(V_NM, V_EML, V_SEN, V_PRF, V_STA);
END;
/

-- ============================================================
-- CARGA TB_MUNICIPIO (5 municipios reais em zonas de risco)
-- ============================================================
DECLARE
    V_NM  VARCHAR2(200) := 'Petropolis';
    V_EST VARCHAR2(100) := 'Rio de Janeiro';
    V_LAT NUMBER(10,7)  := -22.5050;
    V_LON NUMBER(10,7)  := -43.1789;
    V_POP NUMBER         := 306688;
    V_STA VARCHAR2(1)   := 'S';
BEGIN
    PRC_INSERT_MUNICIPIO(V_NM, V_EST, V_LAT, V_LON, V_POP, V_STA);
END;
/

DECLARE
    V_NM  VARCHAR2(200) := 'Angra dos Reis';
    V_EST VARCHAR2(100) := 'Rio de Janeiro';
    V_LAT NUMBER(10,7)  := -22.9669;
    V_LON NUMBER(10,7)  := -44.3172;
    V_POP NUMBER         := 195351;
    V_STA VARCHAR2(1)   := 'S';
BEGIN
    PRC_INSERT_MUNICIPIO(V_NM, V_EST, V_LAT, V_LON, V_POP, V_STA);
END;
/

DECLARE
    V_NM  VARCHAR2(200) := 'Blumenau';
    V_EST VARCHAR2(100) := 'Santa Catarina';
    V_LAT NUMBER(10,7)  := -26.9194;
    V_LON NUMBER(10,7)  := -49.0661;
    V_POP NUMBER         := 357073;
    V_STA VARCHAR2(1)   := 'S';
BEGIN
    PRC_INSERT_MUNICIPIO(V_NM, V_EST, V_LAT, V_LON, V_POP, V_STA);
END;
/

DECLARE
    V_NM  VARCHAR2(200) := 'Sao Sebastiao';
    V_EST VARCHAR2(100) := 'Sao Paulo';
    V_LAT NUMBER(10,7)  := -23.8219;
    V_LON NUMBER(10,7)  := -45.4044;
    V_POP NUMBER         := 104282;
    V_STA VARCHAR2(1)   := 'S';
BEGIN
    PRC_INSERT_MUNICIPIO(V_NM, V_EST, V_LAT, V_LON, V_POP, V_STA);
END;
/

DECLARE
    V_NM  VARCHAR2(200) := 'Manaus';
    V_EST VARCHAR2(100) := 'Amazonas';
    V_LAT NUMBER(10,7)  := -3.1019;
    V_LON NUMBER(10,7)  := -60.0250;
    V_POP NUMBER         := 2219580;
    V_STA VARCHAR2(1)   := 'S';
BEGIN
    PRC_INSERT_MUNICIPIO(V_NM, V_EST, V_LAT, V_LON, V_POP, V_STA);
END;
/

-- ============================================================
-- CARGA TB_USUARIO_MUNICIPIO
-- ============================================================
-- Carlos (ID 3) → Petropolis (ID 1)
DECLARE
    V_IDU NUMBER := 3;
    V_IDM NUMBER := 1;
BEGIN
    PRC_INSERT_USUARIO_MUNICIPIO(V_IDU, V_IDM);
END;
/

-- Carlos (ID 3) → Angra dos Reis (ID 2)
DECLARE
    V_IDU NUMBER := 3;
    V_IDM NUMBER := 2;
BEGIN
    PRC_INSERT_USUARIO_MUNICIPIO(V_IDU, V_IDM);
END;
/

-- Ana (ID 4) → Blumenau (ID 3)
DECLARE
    V_IDU NUMBER := 4;
    V_IDM NUMBER := 3;
BEGIN
    PRC_INSERT_USUARIO_MUNICIPIO(V_IDU, V_IDM);
END;
/

-- Roberto (ID 5) → Petropolis (ID 1)
DECLARE
    V_IDU NUMBER := 5;
    V_IDM NUMBER := 1;
BEGIN
    PRC_INSERT_USUARIO_MUNICIPIO(V_IDU, V_IDM);
END;
/

-- Fernanda (ID 6) → Sao Sebastiao (ID 4)
DECLARE
    V_IDU NUMBER := 6;
    V_IDM NUMBER := 4;
BEGIN
    PRC_INSERT_USUARIO_MUNICIPIO(V_IDU, V_IDM);
END;
/

-- Gabriel admin (ID 1) → Manaus (ID 5)
DECLARE
    V_IDU NUMBER := 1;
    V_IDM NUMBER := 5;
BEGIN
    PRC_INSERT_USUARIO_MUNICIPIO(V_IDU, V_IDM);
END;
/

-- Moises admin (ID 2) → Manaus (ID 5)
DECLARE
    V_IDU NUMBER := 2;
    V_IDM NUMBER := 5;
BEGIN
    PRC_INSERT_USUARIO_MUNICIPIO(V_IDU, V_IDM);
END;
/

-- Ana (ID 4) → Manaus (ID 5)
DECLARE
    V_IDU NUMBER := 4;
    V_IDM NUMBER := 5;
BEGIN
    PRC_INSERT_USUARIO_MUNICIPIO(V_IDU, V_IDM);
END;
/

-- ============================================================
-- CARGA TB_ZONA_RISCO (8 zonas)
-- ============================================================
DECLARE
    V_IDM NUMBER := 1;
    V_NM  VARCHAR2(200) := 'Morro da Oficina';
    V_DSC VARCHAR2(500) := 'Encosta com alto risco de deslizamento em periodo chuvoso';
    V_LAT NUMBER(10,7) := -22.5100;
    V_LON NUMBER(10,7) := -43.1750;
    V_LIM NUMBER(1) := 3;
    V_STA VARCHAR2(1) := 'S';
BEGIN
    PRC_INSERT_ZONA_RISCO(V_IDM, V_NM, V_DSC, V_LAT, V_LON, V_LIM, V_STA);
END;
/

DECLARE
    V_IDM NUMBER := 1;
    V_NM  VARCHAR2(200) := 'Vale do Cuiaba';
    V_DSC VARCHAR2(500) := 'Area de vale sujeita a enchentes e deslizamentos';
    V_LAT NUMBER(10,7) := -22.5200;
    V_LON NUMBER(10,7) := -43.1900;
    V_LIM NUMBER(1) := 4;
    V_STA VARCHAR2(1) := 'S';
BEGIN
    PRC_INSERT_ZONA_RISCO(V_IDM, V_NM, V_DSC, V_LAT, V_LON, V_LIM, V_STA);
END;
/

DECLARE
    V_IDM NUMBER := 2;
    V_NM  VARCHAR2(200) := 'Mambucaba';
    V_DSC VARCHAR2(500) := 'Comunidade em encosta com historico de deslizamentos';
    V_LAT NUMBER(10,7) := -22.9800;
    V_LON NUMBER(10,7) := -44.3300;
    V_LIM NUMBER(1) := 3;
    V_STA VARCHAR2(1) := 'S';
BEGIN
    PRC_INSERT_ZONA_RISCO(V_IDM, V_NM, V_DSC, V_LAT, V_LON, V_LIM, V_STA);
END;
/

DECLARE
    V_IDM NUMBER := 3;
    V_NM  VARCHAR2(200) := 'Bairro Da Velha';
    V_DSC VARCHAR2(500) := 'Area proxima ao Rio Itajai-Acu com risco de enchente';
    V_LAT NUMBER(10,7) := -26.9300;
    V_LON NUMBER(10,7) := -49.0500;
    V_LIM NUMBER(1) := 3;
    V_STA VARCHAR2(1) := 'S';
BEGIN
    PRC_INSERT_ZONA_RISCO(V_IDM, V_NM, V_DSC, V_LAT, V_LON, V_LIM, V_STA);
END;
/

DECLARE
    V_IDM NUMBER := 3;
    V_NM  VARCHAR2(200) := 'Progresso';
    V_DSC VARCHAR2(500) := 'Bairro historicamente afetado por cheias do rio';
    V_LAT NUMBER(10,7) := -26.9100;
    V_LON NUMBER(10,7) := -49.0700;
    V_LIM NUMBER(1) := 4;
    V_STA VARCHAR2(1) := 'S';
BEGIN
    PRC_INSERT_ZONA_RISCO(V_IDM, V_NM, V_DSC, V_LAT, V_LON, V_LIM, V_STA);
END;
/

DECLARE
    V_IDM NUMBER := 4;
    V_NM  VARCHAR2(200) := 'Boicucanga';
    V_DSC VARCHAR2(500) := 'Encosta proxima ao litoral com risco de deslizamento';
    V_LAT NUMBER(10,7) := -23.8100;
    V_LON NUMBER(10,7) := -45.4200;
    V_LIM NUMBER(1) := 3;
    V_STA VARCHAR2(1) := 'S';
BEGIN
    PRC_INSERT_ZONA_RISCO(V_IDM, V_NM, V_DSC, V_LAT, V_LON, V_LIM, V_STA);
END;
/

DECLARE
    V_IDM NUMBER := 5;
    V_NM  VARCHAR2(200) := 'Zona Portuaria Manaus';
    V_DSC VARCHAR2(500) := 'Orla do Rio Negro sujeita a enchentes sazonais';
    V_LAT NUMBER(10,7) := -3.1400;
    V_LON NUMBER(10,7) := -60.0100;
    V_LIM NUMBER(1) := 3;
    V_STA VARCHAR2(1) := 'S';
BEGIN
    PRC_INSERT_ZONA_RISCO(V_IDM, V_NM, V_DSC, V_LAT, V_LON, V_LIM, V_STA);
END;
/

DECLARE
    V_IDM NUMBER := 5;
    V_NM  VARCHAR2(200) := 'Comunidade Sao Raimundo';
    V_DSC VARCHAR2(500) := 'Comunidade ribeirinha com risco elevado em periodo de cheia';
    V_LAT NUMBER(10,7) := -3.1200;
    V_LON NUMBER(10,7) := -60.0400;
    V_LIM NUMBER(1) := 4;
    V_STA VARCHAR2(1) := 'S';
BEGIN
    PRC_INSERT_ZONA_RISCO(V_IDM, V_NM, V_DSC, V_LAT, V_LON, V_LIM, V_STA);
END;
/

-- ============================================================
-- CARGA TB_ESTACAO_IOT (1 por zona = 8 estacoes)
-- ============================================================
DECLARE
    V_IDZ NUMBER := 1;
    V_NM  VARCHAR2(200) := 'EST-001-PETROPOLIS-A';
    V_LOC VARCHAR2(300) := 'Morro da Oficina - Encosta Norte';
    V_STA VARCHAR2(1)   := 'S';
BEGIN
    PRC_INSERT_ESTACAO_IOT(V_IDZ, V_NM, V_LOC, V_STA);
END;
/

DECLARE
    V_IDZ NUMBER := 2;
    V_NM  VARCHAR2(200) := 'EST-002-PETROPOLIS-B';
    V_LOC VARCHAR2(300) := 'Vale do Cuiaba - Fundo de Vale';
    V_STA VARCHAR2(1)   := 'S';
BEGIN
    PRC_INSERT_ESTACAO_IOT(V_IDZ, V_NM, V_LOC, V_STA);
END;
/

DECLARE
    V_IDZ NUMBER := 3;
    V_NM  VARCHAR2(200) := 'EST-003-ANGRA';
    V_LOC VARCHAR2(300) := 'Mambucaba - Entrada da Comunidade';
    V_STA VARCHAR2(1)   := 'S';
BEGIN
    PRC_INSERT_ESTACAO_IOT(V_IDZ, V_NM, V_LOC, V_STA);
END;
/

DECLARE
    V_IDZ NUMBER := 4;
    V_NM  VARCHAR2(200) := 'EST-004-BLUMENAU-A';
    V_LOC VARCHAR2(300) := 'Da Velha - Proximo ao Rio';
    V_STA VARCHAR2(1)   := 'S';
BEGIN
    PRC_INSERT_ESTACAO_IOT(V_IDZ, V_NM, V_LOC, V_STA);
END;
/

DECLARE
    V_IDZ NUMBER := 5;
    V_NM  VARCHAR2(200) := 'EST-005-BLUMENAU-B';
    V_LOC VARCHAR2(300) := 'Progresso - Margem Direita';
    V_STA VARCHAR2(1)   := 'S';
BEGIN
    PRC_INSERT_ESTACAO_IOT(V_IDZ, V_NM, V_LOC, V_STA);
END;
/

DECLARE
    V_IDZ NUMBER := 6;
    V_NM  VARCHAR2(200) := 'EST-006-SAOSEBASTIAO';
    V_LOC VARCHAR2(300) := 'Boicucanga - Topo da Encosta';
    V_STA VARCHAR2(1)   := 'S';
BEGIN
    PRC_INSERT_ESTACAO_IOT(V_IDZ, V_NM, V_LOC, V_STA);
END;
/

DECLARE
    V_IDZ NUMBER := 7;
    V_NM  VARCHAR2(200) := 'EST-007-MANAUS-A';
    V_LOC VARCHAR2(300) := 'Zona Portuaria - Pier Central';
    V_STA VARCHAR2(1)   := 'S';
BEGIN
    PRC_INSERT_ESTACAO_IOT(V_IDZ, V_NM, V_LOC, V_STA);
END;
/

DECLARE
    V_IDZ NUMBER := 8;
    V_NM  VARCHAR2(200) := 'EST-008-MANAUS-B';
    V_LOC VARCHAR2(300) := 'Sao Raimundo - Beira Rio';
    V_STA VARCHAR2(1)   := 'S';
BEGIN
    PRC_INSERT_ESTACAO_IOT(V_IDZ, V_NM, V_LOC, V_STA);
END;
/

-- ============================================================
-- CARGA TB_LEITURA_IOT
-- 5+ leituras por estacao para o bloco LAG/LEAD funcionar
-- ============================================================

-- Estacao 1 - Morro da Oficina (Petropolis)
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(1, 22.4, 85.2, 12.0, 3, TO_DATE('01/05/2026','DD/MM/YYYY')); END;
/
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(1, 21.8, 88.5, 25.5, 4, TO_DATE('05/05/2026','DD/MM/YYYY')); END;
/
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(1, 20.1, 91.0, 48.2, 5, TO_DATE('10/05/2026','DD/MM/YYYY')); END;
/
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(1, 23.5, 79.3,  5.0, 2, TO_DATE('15/05/2026','DD/MM/YYYY')); END;
/
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(1, 24.2, 72.1,  0.0, 1, TO_DATE('20/05/2026','DD/MM/YYYY')); END;
/
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(1, 21.0, 87.4, 18.3, 3, TO_DATE('25/05/2026','DD/MM/YYYY')); END;
/

-- Estacao 2 - Vale do Cuiaba (Petropolis)
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(2, 19.8, 92.1, 55.0, 5, TO_DATE('01/05/2026','DD/MM/YYYY')); END;
/
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(2, 20.5, 89.3, 42.0, 4, TO_DATE('05/05/2026','DD/MM/YYYY')); END;
/
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(2, 22.1, 82.0, 15.0, 3, TO_DATE('10/05/2026','DD/MM/YYYY')); END;
/
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(2, 23.8, 74.5,  2.0, 1, TO_DATE('15/05/2026','DD/MM/YYYY')); END;
/
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(2, 21.4, 88.0, 30.0, 4, TO_DATE('20/05/2026','DD/MM/YYYY')); END;
/

-- Estacao 3 - Mambucaba (Angra dos Reis)
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(3, 26.3, 80.1,  8.5, 2, TO_DATE('01/05/2026','DD/MM/YYYY')); END;
/
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(3, 25.7, 83.4, 22.0, 3, TO_DATE('08/05/2026','DD/MM/YYYY')); END;
/
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(3, 24.9, 87.2, 38.5, 4, TO_DATE('15/05/2026','DD/MM/YYYY')); END;
/
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(3, 27.1, 75.0,  0.0, 1, TO_DATE('22/05/2026','DD/MM/YYYY')); END;
/
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(3, 25.3, 84.6, 18.0, 3, TO_DATE('29/05/2026','DD/MM/YYYY')); END;
/

-- Estacao 4 - Da Velha (Blumenau)
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(4, 18.2, 90.0, 62.0, 5, TO_DATE('01/05/2026','DD/MM/YYYY')); END;
/
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(4, 19.5, 85.5, 40.0, 4, TO_DATE('07/05/2026','DD/MM/YYYY')); END;
/
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(4, 20.8, 78.2, 12.0, 2, TO_DATE('14/05/2026','DD/MM/YYYY')); END;
/
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(4, 22.0, 71.0,  0.0, 1, TO_DATE('21/05/2026','DD/MM/YYYY')); END;
/
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(4, 19.0, 88.0, 35.0, 4, TO_DATE('28/05/2026','DD/MM/YYYY')); END;
/

-- Estacao 5 - Progresso (Blumenau)
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(5, 17.9, 93.5, 70.0, 5, TO_DATE('02/05/2026','DD/MM/YYYY')); END;
/
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(5, 19.2, 87.0, 45.0, 4, TO_DATE('09/05/2026','DD/MM/YYYY')); END;
/
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(5, 21.3, 80.0, 20.0, 3, TO_DATE('16/05/2026','DD/MM/YYYY')); END;
/
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(5, 23.1, 73.0,  5.0, 2, TO_DATE('23/05/2026','DD/MM/YYYY')); END;
/
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(5, 18.5, 91.0, 55.0, 5, TO_DATE('30/05/2026','DD/MM/YYYY')); END;
/

-- Estacao 6 - Boicucanga (Sao Sebastiao)
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(6, 24.5, 82.0, 20.0, 3, TO_DATE('03/05/2026','DD/MM/YYYY')); END;
/
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(6, 23.8, 85.5, 35.0, 4, TO_DATE('10/05/2026','DD/MM/YYYY')); END;
/
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(6, 25.0, 79.0,  8.0, 2, TO_DATE('17/05/2026','DD/MM/YYYY')); END;
/
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(6, 26.2, 71.0,  0.0, 1, TO_DATE('24/05/2026','DD/MM/YYYY')); END;
/
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(6, 22.9, 88.0, 42.0, 4, TO_DATE('31/05/2026','DD/MM/YYYY')); END;
/

-- Estacao 7 - Zona Portuaria (Manaus)
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(7, 31.5, 78.0,  5.0, 2, TO_DATE('01/05/2026','DD/MM/YYYY')); END;
/
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(7, 29.8, 84.0, 30.0, 3, TO_DATE('11/05/2026','DD/MM/YYYY')); END;
/
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(7, 28.4, 89.0, 58.0, 5, TO_DATE('21/05/2026','DD/MM/YYYY')); END;
/
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(7, 30.2, 81.0, 15.0, 3, TO_DATE('31/05/2026','DD/MM/YYYY')); END;
/

-- Estacao 8 - Sao Raimundo (Manaus)
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(8, 30.8, 80.5, 10.0, 2, TO_DATE('01/05/2026','DD/MM/YYYY')); END;
/
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(8, 29.1, 86.2, 40.0, 4, TO_DATE('11/05/2026','DD/MM/YYYY')); END;
/
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(8, 27.9, 91.0, 65.0, 5, TO_DATE('21/05/2026','DD/MM/YYYY')); END;
/
DECLARE BEGIN PRC_INSERT_LEITURA_IOT(8, 31.0, 77.0,  8.0, 2, TO_DATE('31/05/2026','DD/MM/YYYY')); END;
/

-- ============================================================
-- CARGA TB_ALERTA (15 alertas)
-- ID_TIPO: 1=DESLIZAMENTO 2=ENCHENTE 3=SECA 4=EROSAO
-- ============================================================
DECLARE
    V_IDZ NUMBER := 1; V_IDT NUMBER := 1; V_NVL NUMBER := 4;
    V_STS VARCHAR2(20) := 'FECHADO';
    V_OBS VARCHAR2(1000) := 'Deslizamento confirmado apos chuva intensa de 48h';
    V_DTC DATE := TO_DATE('02/05/2026','DD/MM/YYYY');
    V_DTF DATE := TO_DATE('04/05/2026','DD/MM/YYYY');
BEGIN
    PRC_INSERT_ALERTA(V_IDZ, V_IDT, V_NVL, V_STS, V_OBS, V_DTC, V_DTF);
END;
/

DECLARE
    V_IDZ NUMBER := 1; V_IDT NUMBER := 1; V_NVL NUMBER := 5;
    V_STS VARCHAR2(20) := 'FECHADO';
    V_OBS VARCHAR2(1000) := 'Emergencia maxima - evacuacao realizada com sucesso';
    V_DTC DATE := TO_DATE('10/05/2026','DD/MM/YYYY');
    V_DTF DATE := TO_DATE('12/05/2026','DD/MM/YYYY');
BEGIN
    PRC_INSERT_ALERTA(V_IDZ, V_IDT, V_NVL, V_STS, V_OBS, V_DTC, V_DTF);
END;
/

DECLARE
    V_IDZ NUMBER := 2; V_IDT NUMBER := 1; V_NVL NUMBER := 4;
    V_STS VARCHAR2(20) := 'FECHADO';
    V_OBS VARCHAR2(1000) := 'Risco de deslizamento em encosta apos chuvas';
    V_DTC DATE := TO_DATE('06/05/2026','DD/MM/YYYY');
    V_DTF DATE := TO_DATE('08/05/2026','DD/MM/YYYY');
BEGIN
    PRC_INSERT_ALERTA(V_IDZ, V_IDT, V_NVL, V_STS, V_OBS, V_DTC, V_DTF);
END;
/

DECLARE
    V_IDZ NUMBER := 2; V_IDT NUMBER := 2; V_NVL NUMBER := 3;
    V_STS VARCHAR2(20) := 'EM_ATENDIMENTO';
    V_OBS VARCHAR2(1000) := 'Enchente parcial no vale - monitoramento ativo';
    V_DTC DATE := TO_DATE('20/05/2026','DD/MM/YYYY');
    V_DTF DATE := NULL;
BEGIN
    PRC_INSERT_ALERTA(V_IDZ, V_IDT, V_NVL, V_STS, V_OBS, V_DTC, V_DTF);
END;
/

DECLARE
    V_IDZ NUMBER := 3; V_IDT NUMBER := 1; V_NVL NUMBER := 3;
    V_STS VARCHAR2(20) := 'FECHADO';
    V_OBS VARCHAR2(1000) := 'Risco moderado controlado apos reducao de chuvas';
    V_DTC DATE := TO_DATE('16/05/2026','DD/MM/YYYY');
    V_DTF DATE := TO_DATE('17/05/2026','DD/MM/YYYY');
BEGIN
    PRC_INSERT_ALERTA(V_IDZ, V_IDT, V_NVL, V_STS, V_OBS, V_DTC, V_DTF);
END;
/

DECLARE
    V_IDZ NUMBER := 4; V_IDT NUMBER := 2; V_NVL NUMBER := 4;
    V_STS VARCHAR2(20) := 'FECHADO';
    V_OBS VARCHAR2(1000) := 'Enchente atingiu nivel critico - bombeiros acionados';
    V_DTC DATE := TO_DATE('01/05/2026','DD/MM/YYYY');
    V_DTF DATE := TO_DATE('03/05/2026','DD/MM/YYYY');
BEGIN
    PRC_INSERT_ALERTA(V_IDZ, V_IDT, V_NVL, V_STS, V_OBS, V_DTC, V_DTF);
END;
/

DECLARE
    V_IDZ NUMBER := 4; V_IDT NUMBER := 2; V_NVL NUMBER := 5;
    V_STS VARCHAR2(20) := 'FECHADO';
    V_OBS VARCHAR2(1000) := 'Enchente maxima - bairro evacuado';
    V_DTC DATE := TO_DATE('07/05/2026','DD/MM/YYYY');
    V_DTF DATE := TO_DATE('10/05/2026','DD/MM/YYYY');
BEGIN
    PRC_INSERT_ALERTA(V_IDZ, V_IDT, V_NVL, V_STS, V_OBS, V_DTC, V_DTF);
END;
/

DECLARE
    V_IDZ NUMBER := 5; V_IDT NUMBER := 2; V_NVL NUMBER := 5;
    V_STS VARCHAR2(20) := 'FECHADO';
    V_OBS VARCHAR2(1000) := 'Situacao critica no Progresso - maior cheia do ano';
    V_DTC DATE := TO_DATE('02/05/2026','DD/MM/YYYY');
    V_DTF DATE := TO_DATE('05/05/2026','DD/MM/YYYY');
BEGIN
    PRC_INSERT_ALERTA(V_IDZ, V_IDT, V_NVL, V_STS, V_OBS, V_DTC, V_DTF);
END;
/

DECLARE
    V_IDZ NUMBER := 5; V_IDT NUMBER := 2; V_NVL NUMBER := 4;
    V_STS VARCHAR2(20) := 'EM_ATENDIMENTO';
    V_OBS VARCHAR2(1000) := 'Enchente em monitoramento continuo';
    V_DTC DATE := TO_DATE('30/05/2026','DD/MM/YYYY');
    V_DTF DATE := NULL;
BEGIN
    PRC_INSERT_ALERTA(V_IDZ, V_IDT, V_NVL, V_STS, V_OBS, V_DTC, V_DTF);
END;
/

DECLARE
    V_IDZ NUMBER := 6; V_IDT NUMBER := 1; V_NVL NUMBER := 3;
    V_STS VARCHAR2(20) := 'FECHADO';
    V_OBS VARCHAR2(1000) := 'Risco de deslizamento em Boicucanga estabilizado';
    V_DTC DATE := TO_DATE('11/05/2026','DD/MM/YYYY');
    V_DTF DATE := TO_DATE('12/05/2026','DD/MM/YYYY');
BEGIN
    PRC_INSERT_ALERTA(V_IDZ, V_IDT, V_NVL, V_STS, V_OBS, V_DTC, V_DTF);
END;
/

DECLARE
    V_IDZ NUMBER := 6; V_IDT NUMBER := 1; V_NVL NUMBER := 4;
    V_STS VARCHAR2(20) := 'ATIVO';
    V_OBS VARCHAR2(1000) := 'Deslizamento iminente detectado por satelite';
    V_DTC DATE := TO_DATE('31/05/2026','DD/MM/YYYY');
    V_DTF DATE := NULL;
BEGIN
    PRC_INSERT_ALERTA(V_IDZ, V_IDT, V_NVL, V_STS, V_OBS, V_DTC, V_DTF);
END;
/

DECLARE
    V_IDZ NUMBER := 7; V_IDT NUMBER := 2; V_NVL NUMBER := 3;
    V_STS VARCHAR2(20) := 'FECHADO';
    V_OBS VARCHAR2(1000) := 'Cheia do Rio Negro dentro do nivel esperado';
    V_DTC DATE := TO_DATE('21/05/2026','DD/MM/YYYY');
    V_DTF DATE := TO_DATE('22/05/2026','DD/MM/YYYY');
BEGIN
    PRC_INSERT_ALERTA(V_IDZ, V_IDT, V_NVL, V_STS, V_OBS, V_DTC, V_DTF);
END;
/

DECLARE
    V_IDZ NUMBER := 7; V_IDT NUMBER := 2; V_NVL NUMBER := 5;
    V_STS VARCHAR2(20) := 'ATIVO';
    V_OBS VARCHAR2(1000) := 'Nivel critico do Rio Negro - comunidades em risco';
    V_DTC DATE := TO_DATE('21/05/2026','DD/MM/YYYY');
    V_DTF DATE := NULL;
BEGIN
    PRC_INSERT_ALERTA(V_IDZ, V_IDT, V_NVL, V_STS, V_OBS, V_DTC, V_DTF);
END;
/

DECLARE
    V_IDZ NUMBER := 8; V_IDT NUMBER := 2; V_NVL NUMBER := 4;
    V_STS VARCHAR2(20) := 'EM_ATENDIMENTO';
    V_OBS VARCHAR2(1000) := 'Sao Raimundo sob risco elevado de alagamento';
    V_DTC DATE := TO_DATE('21/05/2026','DD/MM/YYYY');
    V_DTF DATE := NULL;
BEGIN
    PRC_INSERT_ALERTA(V_IDZ, V_IDT, V_NVL, V_STS, V_OBS, V_DTC, V_DTF);
END;
/

DECLARE
    V_IDZ NUMBER := 8; V_IDT NUMBER := 2; V_NVL NUMBER := 5;
    V_STS VARCHAR2(20) := 'ATIVO';
    V_OBS VARCHAR2(1000) := 'Emergencia - nivel maximo atingido em Sao Raimundo';
    V_DTC DATE := TO_DATE('21/05/2026','DD/MM/YYYY');
    V_DTF DATE := NULL;
BEGIN
    PRC_INSERT_ALERTA(V_IDZ, V_IDT, V_NVL, V_STS, V_OBS, V_DTC, V_DTF);
END;
/

-- ============================================================
-- CARGA TB_ANALISE_IA (1 por alerta = 8 analises)
-- ============================================================
DECLARE
    V_IDA NUMBER := 1;
    V_PRM VARCHAR2(2000) := 'Analise de risco: Morro da Oficina, nivel 4, umidade 88%, chuva 25mm';
    V_RSP VARCHAR2(2000) := 'Zona Morro da Oficina com risco ALTO. Sentinel-1 indica variacao de reflectancia de 18%. Umidade 88% e chuva 25mm confirmam instabilidade. Recomendacao: evacuacao preventiva de encostas acima de 30 graus.';
    V_MDL VARCHAR2(100) := 'claude-sonnet-4-20250514';
    V_TKN NUMBER := 842;
BEGIN
    PRC_INSERT_ANALISE_IA(V_IDA, V_PRM, V_RSP, V_MDL, V_TKN);
END;
/

DECLARE
    V_IDA NUMBER := 2;
    V_PRM VARCHAR2(2000) := 'Analise de risco: Morro da Oficina, nivel 5, umidade 91%, chuva 48mm';
    V_RSP VARCHAR2(2000) := 'NIVEL CRITICO - Emergencia maxima. Anomalia de deslocamento de solo de 23mm detectada. Precipitacao de 48mm ultrapassa limiar critico. Evacuacao total obrigatoria e acionamento de sirenes.';
    V_MDL VARCHAR2(100) := 'claude-sonnet-4-20250514';
    V_TKN NUMBER := 1024;
BEGIN
    PRC_INSERT_ANALISE_IA(V_IDA, V_PRM, V_RSP, V_MDL, V_TKN);
END;
/

DECLARE
    V_IDA NUMBER := 3;
    V_PRM VARCHAR2(2000) := 'Analise de risco: Mambucaba, nivel 4, umidade 87%, chuva 38mm';
    V_RSP VARCHAR2(2000) := 'Mambucaba com risco ALTO. Solo saturado confirmado por correlacao orbital e IoT. Precipitacao 38mm em 12h indica instabilidade geotecnica critica. Evacuacao preventiva recomendada.';
    V_MDL VARCHAR2(100) := 'claude-sonnet-4-20250514';
    V_TKN NUMBER := 756;
BEGIN
    PRC_INSERT_ANALISE_IA(V_IDA, V_PRM, V_RSP, V_MDL, V_TKN);
END;
/

DECLARE
    V_IDA NUMBER := 5;
    V_PRM VARCHAR2(2000) := 'Analise de risco: Mambucaba, nivel 3, umidade 83%, chuva 18mm';
    V_RSP VARCHAR2(2000) := 'Mambucaba com risco MODERADO estabilizado. Umidade do solo normalizando. Chuva 18mm dentro dos limites. Retorno gradual de moradores pode ser autorizado com orientacoes de seguranca.';
    V_MDL VARCHAR2(100) := 'claude-sonnet-4-20250514';
    V_TKN NUMBER := 612;
BEGIN
    PRC_INSERT_ANALISE_IA(V_IDA, V_PRM, V_RSP, V_MDL, V_TKN);
END;
/

DECLARE
    V_IDA NUMBER := 6;
    V_PRM VARCHAR2(2000) := 'Analise de risco: Da Velha Blumenau, nivel 4, umidade 85%, chuva 40mm';
    V_RSP VARCHAR2(2000) := 'Bairro Da Velha em alerta elevado. Rio Itajai-Acu em ascensao. Area inundada expandiu 12% em 48h. Evacuacao de areas abaixo de 10m e posicionamento de equipes de resgate recomendados.';
    V_MDL VARCHAR2(100) := 'claude-sonnet-4-20250514';
    V_TKN NUMBER := 891;
BEGIN
    PRC_INSERT_ANALISE_IA(V_IDA, V_PRM, V_RSP, V_MDL, V_TKN);
END;
/

DECLARE
    V_IDA NUMBER := 7;
    V_PRM VARCHAR2(2000) := 'Analise de risco: Progresso Blumenau, nivel 5, umidade 93%, chuva 70mm';
    V_RSP VARCHAR2(2000) := 'EMERGENCIA MAXIMA no Progresso. Maior enchente de 2026. Chuva 70mm e umidade 93% configuram cenario critico historico. Rio Itajai-Acu superou cota de emergencia. Evacuacao total obrigatoria.';
    V_MDL VARCHAR2(100) := 'claude-sonnet-4-20250514';
    V_TKN NUMBER := 1102;
BEGIN
    PRC_INSERT_ANALISE_IA(V_IDA, V_PRM, V_RSP, V_MDL, V_TKN);
END;
/

DECLARE
    V_IDA NUMBER := 10;
    V_PRM VARCHAR2(2000) := 'Analise de risco: Boicucanga SP, nivel 3, umidade 85%, chuva 35mm';
    V_RSP VARCHAR2(2000) := 'Boicucanga com risco MODERADO. Dados Sentinel-1 indicam variacao dentro dos limites de atencao. Precipitacao 35mm requer monitoramento. Vistoria preventiva em encostas recomendada.';
    V_MDL VARCHAR2(100) := 'claude-sonnet-4-20250514';
    V_TKN NUMBER := 634;
BEGIN
    PRC_INSERT_ANALISE_IA(V_IDA, V_PRM, V_RSP, V_MDL, V_TKN);
END;
/

DECLARE
    V_IDA NUMBER := 12;
    V_PRM VARCHAR2(2000) := 'Analise de risco: Zona Portuaria Manaus, nivel 3, umidade 84%, chuva 30mm';
    V_RSP VARCHAR2(2000) := 'Zona Portuaria em atencao. Rio Negro em elevacao gradual dentro da sazonalidade. Precipitacao moderada de 30mm. Monitoramento diario do nivel fluviometrico e alerta preventivo para embarcacoes recomendados.';
    V_MDL VARCHAR2(100) := 'claude-sonnet-4-20250514';
    V_TKN NUMBER := 578;
BEGIN
    PRC_INSERT_ANALISE_IA(V_IDA, V_PRM, V_RSP, V_MDL, V_TKN);
END;
/

-- ============================================================
-- CARGA TB_HISTORICO_ALERTA (manual - alertas fechados)
-- A trigger popula automaticamente a partir de agora
-- ============================================================
DECLARE BEGIN PRC_INSERT_HISTORICO_ALERTA(1, NULL,            'ATIVO',           4, 'Alerta criado automaticamente pela API',          'sistema'); END;
/
DECLARE BEGIN PRC_INSERT_HISTORICO_ALERTA(1, 'ATIVO',         'EM_ATENDIMENTO',  4, 'Gestor Carlos iniciou protocolo de resposta',     'Carlos Defesa Civil RJ'); END;
/
DECLARE BEGIN PRC_INSERT_HISTORICO_ALERTA(1, 'EM_ATENDIMENTO','FECHADO',         4, 'Situacao controlada apos cessacao das chuvas',    'Carlos Defesa Civil RJ'); END;
/
DECLARE BEGIN PRC_INSERT_HISTORICO_ALERTA(2, NULL,            'ATIVO',           5, 'Emergencia maxima detectada pelo sistema',         'sistema'); END;
/
DECLARE BEGIN PRC_INSERT_HISTORICO_ALERTA(2, 'ATIVO',         'EM_ATENDIMENTO',  5, 'Defesa Civil acionada - evacuacao em andamento',  'Roberto Prefeitura Petropolis'); END;
/
DECLARE BEGIN PRC_INSERT_HISTORICO_ALERTA(2, 'EM_ATENDIMENTO','FECHADO',         5, 'Evacuacao concluida - area segura',               'Roberto Prefeitura Petropolis'); END;
/
DECLARE BEGIN PRC_INSERT_HISTORICO_ALERTA(6, NULL,            'ATIVO',           4, 'Alerta de enchente criado automaticamente',       'sistema'); END;
/
DECLARE BEGIN PRC_INSERT_HISTORICO_ALERTA(6, 'ATIVO',         'EM_ATENDIMENTO',  4, 'Bombeiros acionados - operacao de resgate',       'Ana Lima Defesa Civil SC'); END;
/
DECLARE BEGIN PRC_INSERT_HISTORICO_ALERTA(6, 'EM_ATENDIMENTO','FECHADO',         4, 'Nivel do rio normalizou - area liberada',          'Ana Lima Defesa Civil SC'); END;
/
DECLARE BEGIN PRC_INSERT_HISTORICO_ALERTA(7, NULL,            'ATIVO',           5, 'Maior enchente do ano detectada',                  'sistema'); END;
/
DECLARE BEGIN PRC_INSERT_HISTORICO_ALERTA(7, 'ATIVO',         'EM_ATENDIMENTO',  5, 'Plano de contingencia municipal acionado',         'Ana Lima Defesa Civil SC'); END;
/
DECLARE BEGIN PRC_INSERT_HISTORICO_ALERTA(7, 'EM_ATENDIMENTO','FECHADO',         5, 'Bairro evacuado com sucesso - sem vitimas',        'Ana Lima Defesa Civil SC'); END;
/
DECLARE BEGIN PRC_INSERT_HISTORICO_ALERTA(11, NULL,           'ATIVO',           4, 'Deslizamento iminente detectado por satelite',    'sistema'); END;
/
DECLARE BEGIN PRC_INSERT_HISTORICO_ALERTA(13, NULL,           'ATIVO',           5, 'Nivel critico do Rio Negro atingido',              'sistema'); END;
/
DECLARE BEGIN PRC_INSERT_HISTORICO_ALERTA(15, NULL,           'ATIVO',           5, 'Emergencia maxima em Sao Raimundo',                'sistema'); END;
/

-- ============================================================
-- CARGA TB_NOTIFICACAO
-- ============================================================
DECLARE BEGIN PRC_INSERT_NOTIFICACAO(3,  1,  'URGENTE', 'ALERTA NIVEL 4 - Morro da Oficina',           'Risco ALTO detectado. Indice 4/5. Acesse o app para detalhes.',         'N'); END;
/
DECLARE BEGIN PRC_INSERT_NOTIFICACAO(5,  1,  'URGENTE', 'ALERTA NIVEL 4 - Morro da Oficina',           'Risco ALTO detectado. Indice 4/5. Acesse o app para detalhes.',         'S'); END;
/
DECLARE BEGIN PRC_INSERT_NOTIFICACAO(3,  2,  'ALERTA',  'EMERGENCIA - Morro da Oficina CRITICO',       'NIVEL MAXIMO. Evacuacao imediata necessaria.',                          'S'); END;
/
DECLARE BEGIN PRC_INSERT_NOTIFICACAO(5,  2,  'ALERTA',  'EMERGENCIA - Morro da Oficina CRITICO',       'NIVEL MAXIMO. Evacuacao imediata necessaria.',                          'S'); END;
/
DECLARE BEGIN PRC_INSERT_NOTIFICACAO(3,  4,  'INFO',    'Enchente monitorada - Vale do Cuiaba',        'Situacao em monitoramento ativo. Nivel 3/5.',                           'N'); END;
/
DECLARE BEGIN PRC_INSERT_NOTIFICACAO(4,  6,  'URGENTE', 'ALERTA NIVEL 4 - Da Velha Blumenau',         'Rio Itajai-Acu em ascensao. Prepare protocolo de evacuacao.',           'S'); END;
/
DECLARE BEGIN PRC_INSERT_NOTIFICACAO(4,  7,  'ALERTA',  'EMERGENCIA - Progresso Blumenau',            'NIVEL MAXIMO. Maior enchente de 2026. Evacuacao total em andamento.',   'S'); END;
/
DECLARE BEGIN PRC_INSERT_NOTIFICACAO(4,  9,  'URGENTE', 'Enchente ativa - Progresso',                 'Monitoramento continuo. Nivel 4/5. Aguarde instrucoes.',                'N'); END;
/
DECLARE BEGIN PRC_INSERT_NOTIFICACAO(6,  11, 'ALERTA',  'ALERTA NIVEL 4 - Boicucanga',               'Deslizamento iminente detectado por satelite.',                         'N'); END;
/
DECLARE BEGIN PRC_INSERT_NOTIFICACAO(1,  13, 'ALERTA',  'EMERGENCIA - Rio Negro nivel CRITICO',       'Nivel maximo do Rio Negro. Comunidades em risco.',                      'N'); END;
/
DECLARE BEGIN PRC_INSERT_NOTIFICACAO(2,  14, 'URGENTE', 'ALERTA - Sao Raimundo Manaus',              'Risco elevado de alagamento em Sao Raimundo. Indice 4/5.',              'N'); END;
/
DECLARE BEGIN PRC_INSERT_NOTIFICACAO(1,  15, 'ALERTA',  'EMERGENCIA MAXIMA - Sao Raimundo',          'Nivel maximo atingido. Evacuacao imediata das familias ribeirinhas.',   'N'); END;
/

COMMIT;


-- ============================================================
-- ORBITALERT - BLOCOS ANONIMOS COM JOIN
-- Mastering Relational and Non-Relational Database
-- FIAP Global Solution 2026/1 - Turma 2TDS Fevereiro
-- Gabriel Sbrana Campos     - RM 565849
-- Moises Waidemann          - RM 563719
-- Thiago Rodrigues da Mota  - RM 563650
-- Richard Freitas           - RM 566127
-- ============================================================

-- ============================================================
-- RELATORIO 1
-- Alertas ativos por municipio com zona de risco e nivel
-- JOIN: TB_ALERTA + TB_ZONA_RISCO + TB_MUNICIPIO + TB_TIPO_ALERTA
-- ============================================================
DECLARE
    V_MUNICIPIO  VARCHAR2(200);
    V_ZONA       VARCHAR2(200);
    V_TIPO       VARCHAR2(50);
    V_NIVEL      NUMBER(1);
    V_NIVEL_TEXT VARCHAR2(20);
    V_STATUS     VARCHAR2(20);
    V_CRIACAO    DATE;
BEGIN
    DBMS_OUTPUT.PUT_LINE('==============================================');
    DBMS_OUTPUT.PUT_LINE('RELATORIO 1 - ALERTAS ATIVOS POR MUNICIPIO');
    DBMS_OUTPUT.PUT_LINE('==============================================');
    DBMS_OUTPUT.PUT_LINE(RPAD('MUNICIPIO',20) || RPAD('ZONA',25) || RPAD('TIPO',15) || RPAD('NIVEL',10) || RPAD('STATUS',18) || 'CRIADO EM');
    DBMS_OUTPUT.PUT_LINE(RPAD('-',110,'-'));

    FOR R IN (
        SELECT
            M.NM_MUNICIPIO,
            Z.NM_ZONA,
            T.NM_TIPO,
            A.NR_NIVEL_RISCO,
            A.ST_STATUS,
            A.DT_CRIACAO
        FROM TB_ALERTA A
        JOIN TB_ZONA_RISCO   Z ON A.ID_ZONA       = Z.ID_ZONA
        JOIN TB_MUNICIPIO    M ON Z.ID_MUNICIPIO  = M.ID_MUNICIPIO
        JOIN TB_TIPO_ALERTA  T ON A.ID_TIPO_ALERTA = T.ID_TIPO_ALERTA
        WHERE A.ST_STATUS IN ('ATIVO', 'EM_ATENDIMENTO')
        ORDER BY A.NR_NIVEL_RISCO DESC, M.NM_MUNICIPIO
    ) LOOP
        V_NIVEL_TEXT := FN_NIVEL_RISCO_TEXTO(R.NR_NIVEL_RISCO);
        DBMS_OUTPUT.PUT_LINE(
            RPAD(R.NM_MUNICIPIO, 20) ||
            RPAD(R.NM_ZONA, 25)      ||
            RPAD(R.NM_TIPO, 15)      ||
            RPAD(R.NR_NIVEL_RISCO || ' - ' || V_NIVEL_TEXT, 10) ||
            RPAD(R.ST_STATUS, 18)    ||
            TO_CHAR(R.DT_CRIACAO, 'DD/MM/YYYY')
        );
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('==============================================');
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Nenhum alerta ativo encontrado.');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Erro: ' || SQLERRM);
END;
/

-- ============================================================
-- RELATORIO 2
-- Quantidade de alertas por tipo nos ultimos 30 dias
-- JOIN: TB_ALERTA + TB_TIPO_ALERTA
-- GROUP BY + ORDER BY
-- ============================================================
DECLARE
    V_TIPO    VARCHAR2(50);
    V_TOTAL   NUMBER;
    V_ATIVOS  NUMBER;
    V_FECHADOS NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('==============================================');
    DBMS_OUTPUT.PUT_LINE('RELATORIO 2 - ALERTAS POR TIPO (ULTIMOS 30 DIAS)');
    DBMS_OUTPUT.PUT_LINE('==============================================');
    DBMS_OUTPUT.PUT_LINE(RPAD('TIPO',20) || RPAD('TOTAL',10) || RPAD('ATIVOS',12) || 'FECHADOS');
    DBMS_OUTPUT.PUT_LINE(RPAD('-',55,'-'));

    FOR R IN (
        SELECT
            T.NM_TIPO,
            COUNT(A.ID_ALERTA)                                         AS QT_TOTAL,
            COUNT(CASE WHEN A.ST_STATUS IN ('ATIVO','EM_ATENDIMENTO')
                       THEN 1 END)                                     AS QT_ATIVOS,
            COUNT(CASE WHEN A.ST_STATUS = 'FECHADO'
                       THEN 1 END)                                     AS QT_FECHADOS
        FROM TB_TIPO_ALERTA T
        LEFT JOIN TB_ALERTA A
               ON A.ID_TIPO_ALERTA = T.ID_TIPO_ALERTA
              AND A.DT_CRIACAO    >= SYSDATE - 30
        GROUP BY T.NM_TIPO
        ORDER BY QT_TOTAL DESC
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(
            RPAD(R.NM_TIPO,   20) ||
            RPAD(R.QT_TOTAL,  10) ||
            RPAD(R.QT_ATIVOS, 12) ||
            R.QT_FECHADOS
        );
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('==============================================');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Erro: ' || SQLERRM);
END;
/

-- ============================================================
-- RELATORIO 3
-- Ranking de municipios por media de nivel de risco
-- JOIN: TB_ALERTA + TB_ZONA_RISCO + TB_MUNICIPIO
-- GROUP BY + ORDER BY + funcao analitica
-- ============================================================
DECLARE
    V_RANK     NUMBER := 0;
BEGIN
    DBMS_OUTPUT.PUT_LINE('==============================================');
    DBMS_OUTPUT.PUT_LINE('RELATORIO 3 - RANKING DE MUNICIPIOS POR RISCO MEDIO');
    DBMS_OUTPUT.PUT_LINE('==============================================');
    DBMS_OUTPUT.PUT_LINE(RPAD('POS',5) || RPAD('MUNICIPIO',22) || RPAD('ESTADO',18) || RPAD('MEDIA RISCO',14) || RPAD('QT ALERTAS',12) || 'ALERTAS ATIVOS');
    DBMS_OUTPUT.PUT_LINE(RPAD('-',80,'-'));

    FOR R IN (
        SELECT
            M.NM_MUNICIPIO,
            M.NM_ESTADO,
            ROUND(AVG(A.NR_NIVEL_RISCO), 2) AS MEDIA_RISCO,
            COUNT(A.ID_ALERTA)              AS QT_ALERTAS,
            FN_ALERTAS_ATIVOS(M.ID_MUNICIPIO) AS QT_ATIVOS
        FROM TB_MUNICIPIO M
        JOIN TB_ZONA_RISCO Z ON Z.ID_MUNICIPIO = M.ID_MUNICIPIO
        JOIN TB_ALERTA     A ON A.ID_ZONA      = Z.ID_ZONA
        GROUP BY M.ID_MUNICIPIO, M.NM_MUNICIPIO, M.NM_ESTADO
        ORDER BY MEDIA_RISCO DESC
    ) LOOP
        V_RANK := V_RANK + 1;
        DBMS_OUTPUT.PUT_LINE(
            RPAD(V_RANK,           5)  ||
            RPAD(R.NM_MUNICIPIO,  22)  ||
            RPAD(R.NM_ESTADO,     18)  ||
            RPAD(R.MEDIA_RISCO,   14)  ||
            RPAD(R.QT_ALERTAS,    12)  ||
            R.QT_ATIVOS
        );
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('==============================================');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Erro: ' || SQLERRM);
END;
/

-- ============================================================
-- RELATORIO 4
-- Leituras IoT por estacao com media de umidade e chuva
-- JOIN: TB_LEITURA_IOT + TB_ESTACAO_IOT + TB_ZONA_RISCO + TB_MUNICIPIO
-- GROUP BY + ORDER BY
-- ============================================================
DECLARE
BEGIN
    DBMS_OUTPUT.PUT_LINE('==============================================');
    DBMS_OUTPUT.PUT_LINE('RELATORIO 4 - LEITURAS IOT POR ESTACAO');
    DBMS_OUTPUT.PUT_LINE('==============================================');
    DBMS_OUTPUT.PUT_LINE(RPAD('ESTACAO',22) || RPAD('ZONA',22) || RPAD('QT LEIT',10) || RPAD('MEDIA UMID',13) || RPAD('MEDIA CHUVA',13) || 'ULTIMO INDICE');
    DBMS_OUTPUT.PUT_LINE(RPAD('-',90,'-'));

    FOR R IN (
        SELECT
            E.NM_ESTACAO,
            Z.NM_ZONA,
            COUNT(L.ID_LEITURA)          AS QT_LEITURAS,
            ROUND(AVG(L.NR_UMIDADE),  2) AS MEDIA_UMIDADE,
            ROUND(AVG(L.NR_CHUVA_MM), 2) AS MEDIA_CHUVA,
            MAX(L.NR_INDICE_RISCO)       AS ULTIMO_INDICE
        FROM TB_ESTACAO_IOT E
        JOIN TB_ZONA_RISCO  Z ON E.ID_ZONA    = Z.ID_ZONA
        JOIN TB_LEITURA_IOT L ON L.ID_ESTACAO = E.ID_ESTACAO
        GROUP BY E.ID_ESTACAO, E.NM_ESTACAO, Z.NM_ZONA
        ORDER BY MEDIA_UMIDADE DESC
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(
            RPAD(R.NM_ESTACAO,    22) ||
            RPAD(R.NM_ZONA,       22) ||
            RPAD(R.QT_LEITURAS,   10) ||
            RPAD(R.MEDIA_UMIDADE, 13) ||
            RPAD(R.MEDIA_CHUVA,   13) ||
            FN_NIVEL_RISCO_TEXTO(R.ULTIMO_INDICE)
        );
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('==============================================');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Erro: ' || SQLERRM);
END;
/

-- ============================================================
-- RELATORIO 5
-- Gestores por municipio com quantidade de alertas gerenciados
-- JOIN: TB_USUARIO + TB_USUARIO_MUNICIPIO + TB_MUNICIPIO +
--       TB_ZONA_RISCO + TB_ALERTA
-- GROUP BY + ORDER BY
-- ============================================================
DECLARE
BEGIN
    DBMS_OUTPUT.PUT_LINE('==============================================');
    DBMS_OUTPUT.PUT_LINE('RELATORIO 5 - GESTORES E ALERTAS POR MUNICIPIO');
    DBMS_OUTPUT.PUT_LINE('==============================================');
    DBMS_OUTPUT.PUT_LINE(RPAD('GESTOR',28) || RPAD('MUNICIPIO',22) || RPAD('PERFIL',10) || 'QT ALERTAS');
    DBMS_OUTPUT.PUT_LINE(RPAD('-',75,'-'));

    FOR R IN (
        SELECT
            U.NM_USUARIO,
            M.NM_MUNICIPIO,
            U.TP_PERFIL,
            COUNT(A.ID_ALERTA) AS QT_ALERTAS
        FROM TB_USUARIO           U
        JOIN TB_USUARIO_MUNICIPIO UM ON UM.ID_USUARIO   = U.ID_USUARIO
        JOIN TB_MUNICIPIO          M ON M.ID_MUNICIPIO  = UM.ID_MUNICIPIO
        LEFT JOIN TB_ZONA_RISCO    Z ON Z.ID_MUNICIPIO  = M.ID_MUNICIPIO
        LEFT JOIN TB_ALERTA        A ON A.ID_ZONA       = Z.ID_ZONA
        GROUP BY U.ID_USUARIO, U.NM_USUARIO, M.NM_MUNICIPIO, U.TP_PERFIL
        ORDER BY M.NM_MUNICIPIO, QT_ALERTAS DESC
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(
            RPAD(R.NM_USUARIO,    28) ||
            RPAD(R.NM_MUNICIPIO,  22) ||
            RPAD(R.TP_PERFIL,     10) ||
            R.QT_ALERTAS
        );
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('==============================================');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Erro: ' || SQLERRM);
END;
/

-- ============================================================
-- ORBITALERT - BLOCO LAG/LEAD
-- Mastering Relational and Non-Relational Database
-- FIAP Global Solution 2026/1 - Turma 2TDS Fevereiro
-- Gabriel Sbrana Campos     - RM 565849
-- Moises Waidemann          - RM 563719
-- Thiago Rodrigues da Mota  - RM 563650
-- Richard Freitas           - RM 566127
-- ============================================================

-- ============================================================
-- BLOCO LAG/LEAD
-- Evolucao temporal do indice de risco por estacao IoT
-- Exibe: indice anterior (LAG), atual e proximo (LEAD)
-- Exibe 'Vazio' quando nao ha linha anterior ou proxima
-- Tabela base: TB_LEITURA_IOT
-- ============================================================
DECLARE
    V_ESTACAO     VARCHAR2(200);
    V_ZONA        VARCHAR2(200);
    V_DT_LEITURA  DATE;
    V_INDICE_ANT  VARCHAR2(20);
    V_INDICE_ATU  NUMBER(1);
    V_INDICE_PRX  VARCHAR2(20);
    V_UMIDADE     NUMBER(5,2);
    V_CHUVA       NUMBER(6,2);
BEGIN
    DBMS_OUTPUT.PUT_LINE('=========================================================');
    DBMS_OUTPUT.PUT_LINE('ANALISE TEMPORAL - EVOLUCAO DO INDICE DE RISCO POR ESTACAO');
    DBMS_OUTPUT.PUT_LINE('(LAG = leitura anterior | ATU = atual | LEAD = proxima)');
    DBMS_OUTPUT.PUT_LINE('=========================================================');
    DBMS_OUTPUT.PUT_LINE(
        RPAD('ESTACAO',          22) ||
        RPAD('ZONA',             20) ||
        RPAD('DATA',             13) ||
        RPAD('ANTERIOR',        12) ||
        RPAD('ATUAL',           10) ||
        RPAD('PROXIMO',         12) ||
        RPAD('UMIDADE%',        12) ||
        'CHUVA mm'
    );
    DBMS_OUTPUT.PUT_LINE(RPAD('-', 105, '-'));

    FOR R IN (
        SELECT
            E.NM_ESTACAO,
            Z.NM_ZONA,
            L.DT_LEITURA,
            L.NR_UMIDADE,
            L.NR_CHUVA_MM,
            L.NR_INDICE_RISCO AS INDICE_ATUAL,
            LAG(L.NR_INDICE_RISCO)  OVER (
                PARTITION BY L.ID_ESTACAO
                ORDER BY L.DT_LEITURA
            ) AS INDICE_ANTERIOR,
            LEAD(L.NR_INDICE_RISCO) OVER (
                PARTITION BY L.ID_ESTACAO
                ORDER BY L.DT_LEITURA
            ) AS INDICE_PROXIMO
        FROM TB_LEITURA_IOT  L
        JOIN TB_ESTACAO_IOT  E ON E.ID_ESTACAO   = L.ID_ESTACAO
        JOIN TB_ZONA_RISCO   Z ON Z.ID_ZONA      = E.ID_ZONA
        ORDER BY E.NM_ESTACAO, L.DT_LEITURA
    ) LOOP
        -- Trata NULL do LAG como 'Vazio'
        IF R.INDICE_ANTERIOR IS NULL THEN
            V_INDICE_ANT := 'Vazio';
        ELSE
            V_INDICE_ANT := TO_CHAR(R.INDICE_ANTERIOR) || ' - ' ||
                            FN_NIVEL_RISCO_TEXTO(R.INDICE_ANTERIOR);
        END IF;

        -- Trata NULL do LEAD como 'Vazio'
        IF R.INDICE_PROXIMO IS NULL THEN
            V_INDICE_PRX := 'Vazio';
        ELSE
            V_INDICE_PRX := TO_CHAR(R.INDICE_PROXIMO) || ' - ' ||
                            FN_NIVEL_RISCO_TEXTO(R.INDICE_PROXIMO);
        END IF;

        DBMS_OUTPUT.PUT_LINE(
            RPAD(R.NM_ESTACAO,                              22) ||
            RPAD(R.NM_ZONA,                                 20) ||
            RPAD(TO_CHAR(R.DT_LEITURA, 'DD/MM/YYYY'),       13) ||
            RPAD(V_INDICE_ANT,                              12) ||
            RPAD(R.INDICE_ATUAL || ' - ' ||
                 FN_NIVEL_RISCO_TEXTO(R.INDICE_ATUAL),      10) ||
            RPAD(V_INDICE_PRX,                              12) ||
            RPAD(R.NR_UMIDADE,                              12) ||
            R.NR_CHUVA_MM
        );
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('=========================================================');
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Nenhuma leitura IoT encontrada.');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Erro: ' || SQLERRM);
END;
/

-- ============================================================
-- ORBITALERT - CURSORES EXPLICITOS
-- Mastering Relational and Non-Relational Database
-- FIAP Global Solution 2026/1 - Turma 2TDS Fevereiro
-- Gabriel Sbrana Campos     - RM 565849
-- Moises Waidemann          - RM 563719
-- Thiago Rodrigues da Mota  - RM 563650
-- Richard Freitas           - RM 566127
-- ============================================================

-- ============================================================
-- CURSOR 1
-- Leituras IoT com classificacao de risco por IF/ELSIF
-- Classifica cada leitura em: Seguro / Atencao / Critico
-- ============================================================
DECLARE
    CURSOR C_LEITURAS IS
        SELECT
            E.NM_ESTACAO,
            Z.NM_ZONA,
            L.NR_TEMPERATURA,
            L.NR_UMIDADE,
            L.NR_CHUVA_MM,
            L.NR_INDICE_RISCO,
            L.DT_LEITURA
        FROM TB_LEITURA_IOT  L
        JOIN TB_ESTACAO_IOT  E ON E.ID_ESTACAO = L.ID_ESTACAO
        JOIN TB_ZONA_RISCO   Z ON Z.ID_ZONA    = E.ID_ZONA
        ORDER BY L.NR_INDICE_RISCO DESC, L.DT_LEITURA;

    V_CLASSIFICACAO VARCHAR2(20);
    V_TOTAL_SEG     NUMBER := 0;
    V_TOTAL_ATE     NUMBER := 0;
    V_TOTAL_CRI     NUMBER := 0;
BEGIN
    DBMS_OUTPUT.PUT_LINE('==============================================');
    DBMS_OUTPUT.PUT_LINE('CURSOR 1 - CLASSIFICACAO DE RISCO DAS LEITURAS IOT');
    DBMS_OUTPUT.PUT_LINE('==============================================');
    DBMS_OUTPUT.PUT_LINE(RPAD('ESTACAO',22) || RPAD('ZONA',22) || RPAD('INDICE',9) || RPAD('CLASSI.',12) || RPAD('UMID%',8) || RPAD('CHUVA',8) || 'DATA');
    DBMS_OUTPUT.PUT_LINE(RPAD('-',95,'-'));

    FOR R IN C_LEITURAS LOOP
        IF R.NR_INDICE_RISCO <= 2 THEN
            V_CLASSIFICACAO := 'SEGURO';
            V_TOTAL_SEG := V_TOTAL_SEG + 1;
        ELSIF R.NR_INDICE_RISCO = 3 THEN
            V_CLASSIFICACAO := 'ATENCAO';
            V_TOTAL_ATE := V_TOTAL_ATE + 1;
        ELSE
            V_CLASSIFICACAO := 'CRITICO';
            V_TOTAL_CRI := V_TOTAL_CRI + 1;
        END IF;

        DBMS_OUTPUT.PUT_LINE(
            RPAD(R.NM_ESTACAO,  22) ||
            RPAD(R.NM_ZONA,     22) ||
            RPAD(R.NR_INDICE_RISCO || ' - ' || FN_NIVEL_RISCO_TEXTO(R.NR_INDICE_RISCO), 9) ||
            RPAD(V_CLASSIFICACAO,   12) ||
            RPAD(R.NR_UMIDADE,       8) ||
            RPAD(R.NR_CHUVA_MM,      8) ||
            TO_CHAR(R.DT_LEITURA, 'DD/MM/YYYY')
        );
    END LOOP;

    DBMS_OUTPUT.PUT_LINE(RPAD('-',95,'-'));
    DBMS_OUTPUT.PUT_LINE('SUMARIZACAO: Seguro=' || V_TOTAL_SEG || ' | Atencao=' || V_TOTAL_ATE || ' | Critico=' || V_TOTAL_CRI);
    DBMS_OUTPUT.PUT_LINE('==============================================');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Erro no cursor 1: ' || SQLERRM);
END;
/

-- ============================================================
-- CURSOR 2
-- Alertas por status com tempo de resposta calculado
-- Usa CASE para categorizar o tempo de resposta
-- ============================================================
DECLARE
    CURSOR C_ALERTAS_STATUS IS
        SELECT
            A.ID_ALERTA,
            M.NM_MUNICIPIO,
            Z.NM_ZONA,
            T.NM_TIPO,
            A.NR_NIVEL_RISCO,
            A.ST_STATUS,
            A.DT_CRIACAO,
            A.DT_FECHAMENTO,
            CASE
                WHEN A.DT_FECHAMENTO IS NULL THEN NULL
                ELSE ROUND((A.DT_FECHAMENTO - A.DT_CRIACAO) * 24, 1)
            END AS HORAS_RESPOSTA
        FROM TB_ALERTA      A
        JOIN TB_ZONA_RISCO  Z ON Z.ID_ZONA       = A.ID_ZONA
        JOIN TB_MUNICIPIO   M ON M.ID_MUNICIPIO  = Z.ID_MUNICIPIO
        JOIN TB_TIPO_ALERTA T ON T.ID_TIPO_ALERTA = A.ID_TIPO_ALERTA
        ORDER BY A.NR_NIVEL_RISCO DESC, A.DT_CRIACAO;

    V_TEMPO_TEXTO VARCHAR2(30);
    V_TOTAL_RAPIDO NUMBER := 0;
    V_TOTAL_NORMAL NUMBER := 0;
    V_TOTAL_LENTO  NUMBER := 0;
    V_TOTAL_ABERTO NUMBER := 0;
BEGIN
    DBMS_OUTPUT.PUT_LINE('==============================================');
    DBMS_OUTPUT.PUT_LINE('CURSOR 2 - ALERTAS COM TEMPO DE RESPOSTA');
    DBMS_OUTPUT.PUT_LINE('==============================================');
    DBMS_OUTPUT.PUT_LINE(RPAD('ID',6) || RPAD('MUNICIPIO',20) || RPAD('TIPO',15) || RPAD('NVL',5) || RPAD('STATUS',18) || RPAD('HORAS',10) || 'AVALIACAO');
    DBMS_OUTPUT.PUT_LINE(RPAD('-',90,'-'));

    FOR R IN C_ALERTAS_STATUS LOOP
        CASE
            WHEN R.HORAS_RESPOSTA IS NULL      THEN V_TEMPO_TEXTO := 'Em aberto';   V_TOTAL_ABERTO := V_TOTAL_ABERTO + 1;
            WHEN R.HORAS_RESPOSTA <= 12        THEN V_TEMPO_TEXTO := 'Rapido';       V_TOTAL_RAPIDO := V_TOTAL_RAPIDO + 1;
            WHEN R.HORAS_RESPOSTA <= 48        THEN V_TEMPO_TEXTO := 'Normal';       V_TOTAL_NORMAL := V_TOTAL_NORMAL + 1;
            ELSE                                    V_TEMPO_TEXTO := 'Lento';        V_TOTAL_LENTO  := V_TOTAL_LENTO  + 1;
        END CASE;

        DBMS_OUTPUT.PUT_LINE(
            RPAD(R.ID_ALERTA,       6)  ||
            RPAD(R.NM_MUNICIPIO,   20)  ||
            RPAD(R.NM_TIPO,        15)  ||
            RPAD(R.NR_NIVEL_RISCO,  5)  ||
            RPAD(R.ST_STATUS,      18)  ||
            RPAD(NVL(TO_CHAR(R.HORAS_RESPOSTA), '-'), 10) ||
            V_TEMPO_TEXTO
        );
    END LOOP;

    DBMS_OUTPUT.PUT_LINE(RPAD('-',90,'-'));
    DBMS_OUTPUT.PUT_LINE('SUMARIZACAO: Rapido=' || V_TOTAL_RAPIDO || ' | Normal=' || V_TOTAL_NORMAL || ' | Lento=' || V_TOTAL_LENTO || ' | Em aberto=' || V_TOTAL_ABERTO);
    DBMS_OUTPUT.PUT_LINE('==============================================');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Erro no cursor 2: ' || SQLERRM);
END;
/

-- ============================================================
-- CURSOR 3
-- Estacoes sem leitura nos ultimos 7 dias ou inativas
-- Usa IF para classificar o motivo da inatividade
-- ============================================================
DECLARE
    CURSOR C_ESTACOES_INATIVAS IS
        SELECT
            E.ID_ESTACAO,
            E.NM_ESTACAO,
            Z.NM_ZONA,
            M.NM_MUNICIPIO,
            E.ST_ATIVO,
            MAX(L.DT_LEITURA) AS ULTIMA_LEITURA
        FROM TB_ESTACAO_IOT E
        JOIN TB_ZONA_RISCO  Z ON Z.ID_ZONA       = E.ID_ZONA
        JOIN TB_MUNICIPIO   M ON M.ID_MUNICIPIO  = Z.ID_MUNICIPIO
        LEFT JOIN TB_LEITURA_IOT L ON L.ID_ESTACAO = E.ID_ESTACAO
        GROUP BY E.ID_ESTACAO, E.NM_ESTACAO, Z.NM_ZONA, M.NM_MUNICIPIO, E.ST_ATIVO
        HAVING MAX(L.DT_LEITURA) < SYSDATE - 7
            OR MAX(L.DT_LEITURA) IS NULL
            OR E.ST_ATIVO = 'N'
        ORDER BY M.NM_MUNICIPIO;

    V_MOTIVO     VARCHAR2(40);
    V_TOTAL      NUMBER := 0;
BEGIN
    DBMS_OUTPUT.PUT_LINE('==============================================');
    DBMS_OUTPUT.PUT_LINE('CURSOR 3 - ESTACOES INATIVAS OU SEM LEITURA RECENTE');
    DBMS_OUTPUT.PUT_LINE('==============================================');
    DBMS_OUTPUT.PUT_LINE(RPAD('ESTACAO',22) || RPAD('MUNICIPIO',20) || RPAD('ATIVA',8) || RPAD('ULTIMA LEITURA',18) || 'MOTIVO');
    DBMS_OUTPUT.PUT_LINE(RPAD('-',85,'-'));

    FOR R IN C_ESTACOES_INATIVAS LOOP
        IF R.ST_ATIVO = 'N' THEN
            V_MOTIVO := 'Estacao desativada';
        ELSIF R.ULTIMA_LEITURA IS NULL THEN
            V_MOTIVO := 'Sem leituras registradas';
        ELSE
            V_MOTIVO := 'Sem leitura ha ' || TRUNC(SYSDATE - R.ULTIMA_LEITURA) || ' dias';
        END IF;

        V_TOTAL := V_TOTAL + 1;

        DBMS_OUTPUT.PUT_LINE(
            RPAD(R.NM_ESTACAO,  22) ||
            RPAD(R.NM_MUNICIPIO,20) ||
            RPAD(R.ST_ATIVO,     8) ||
            RPAD(NVL(TO_CHAR(R.ULTIMA_LEITURA,'DD/MM/YYYY'), 'Nunca'), 18) ||
            V_MOTIVO
        );
    END LOOP;

    DBMS_OUTPUT.PUT_LINE(RPAD('-',85,'-'));
    DBMS_OUTPUT.PUT_LINE('Total de estacoes com problema: ' || V_TOTAL);
    DBMS_OUTPUT.PUT_LINE('==============================================');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Erro no cursor 3: ' || SQLERRM);
END;
/

-- ============================================================
-- CURSOR 4
-- Municipios com total de alertas + sumarizacao por nivel
-- Usa IF para destacar municipios criticos (>= 3 alertas)
-- ============================================================
DECLARE
    CURSOR C_MUNICIPIOS_ALERTAS IS
        SELECT
            M.ID_MUNICIPIO,
            M.NM_MUNICIPIO,
            M.NM_ESTADO,
            COUNT(A.ID_ALERTA)                                     AS QT_TOTAL,
            COUNT(CASE WHEN A.NR_NIVEL_RISCO >= 4 THEN 1 END)      AS QT_CRITICOS,
            COUNT(CASE WHEN A.ST_STATUS = 'ATIVO' THEN 1 END)      AS QT_ATIVOS,
            ROUND(AVG(A.NR_NIVEL_RISCO), 2)                        AS MEDIA_NIVEL
        FROM TB_MUNICIPIO  M
        JOIN TB_ZONA_RISCO Z ON Z.ID_MUNICIPIO  = M.ID_MUNICIPIO
        JOIN TB_ALERTA     A ON A.ID_ZONA       = Z.ID_ZONA
        GROUP BY M.ID_MUNICIPIO, M.NM_MUNICIPIO, M.NM_ESTADO
        ORDER BY QT_TOTAL DESC;

    V_SITUACAO       VARCHAR2(20);
    V_TOTAL_MUN      NUMBER := 0;
    V_TOTAL_ALERTAS  NUMBER := 0;
    V_TOTAL_CRITICOS NUMBER := 0;
BEGIN
    DBMS_OUTPUT.PUT_LINE('==============================================');
    DBMS_OUTPUT.PUT_LINE('CURSOR 4 - SUMARIZACAO DE ALERTAS POR MUNICIPIO');
    DBMS_OUTPUT.PUT_LINE('==============================================');
    DBMS_OUTPUT.PUT_LINE(RPAD('MUNICIPIO',22) || RPAD('ESTADO',18) || RPAD('TOTAL',8) || RPAD('CRITICOS',10) || RPAD('ATIVOS',8) || RPAD('MEDIA',8) || 'SITUACAO');
    DBMS_OUTPUT.PUT_LINE(RPAD('-',85,'-'));

    FOR R IN C_MUNICIPIOS_ALERTAS LOOP
        IF R.QT_ATIVOS >= 2 OR R.MEDIA_NIVEL >= 4 THEN
            V_SITUACAO := 'EMERGENCIA';
        ELSIF R.QT_TOTAL >= 3 OR R.MEDIA_NIVEL >= 3 THEN
            V_SITUACAO := 'ATENCAO';
        ELSE
            V_SITUACAO := 'MONITORADO';
        END IF;

        V_TOTAL_MUN      := V_TOTAL_MUN      + 1;
        V_TOTAL_ALERTAS  := V_TOTAL_ALERTAS  + R.QT_TOTAL;
        V_TOTAL_CRITICOS := V_TOTAL_CRITICOS + R.QT_CRITICOS;

        DBMS_OUTPUT.PUT_LINE(
            RPAD(R.NM_MUNICIPIO, 22) ||
            RPAD(R.NM_ESTADO,    18) ||
            RPAD(R.QT_TOTAL,      8) ||
            RPAD(R.QT_CRITICOS,  10) ||
            RPAD(R.QT_ATIVOS,     8) ||
            RPAD(R.MEDIA_NIVEL,   8) ||
            V_SITUACAO
        );
    END LOOP;

    DBMS_OUTPUT.PUT_LINE(RPAD('-',85,'-'));
    DBMS_OUTPUT.PUT_LINE('SUMARIZACAO GERAL:');
    DBMS_OUTPUT.PUT_LINE('  Municipios monitorados : ' || V_TOTAL_MUN);
    DBMS_OUTPUT.PUT_LINE('  Total de alertas       : ' || V_TOTAL_ALERTAS);
    DBMS_OUTPUT.PUT_LINE('  Alertas criticos (4-5) : ' || V_TOTAL_CRITICOS);
    DBMS_OUTPUT.PUT_LINE('==============================================');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Erro no cursor 4: ' || SQLERRM);
END;
/


-- ============================================================
-- ORBITALERT - BLOCOS ANONIMOS
-- Mastering Relational and Non-Relational Database
-- FIAP Global Solution 2026/1 - Turma 2TDS Fevereiro
-- Gabriel Sbrana Campos     - RM 565849
-- Moises Waidemann          - RM 563719
-- Thiago Rodrigues da Mota  - RM 563650
-- Richard Freitas           - RM 566127
-- ============================================================

-- ============================================================
-- BLOCO 1
-- Estrutura condicional IF/ELSIF/ELSE
-- Verifica nivel de risco de um alerta e exibe recomendacao
-- Excecao: NO_DATA_FOUND + OTHERS
-- ============================================================
DECLARE
    V_ID_ALERTA     NUMBER := 1;
    V_NIVEL         NUMBER;
    V_MUNICIPIO     VARCHAR2(200);
    V_ZONA          VARCHAR2(200);
    V_RECOMENDACAO  VARCHAR2(500);
BEGIN
    SELECT A.NR_NIVEL_RISCO, M.NM_MUNICIPIO, Z.NM_ZONA
    INTO   V_NIVEL, V_MUNICIPIO, V_ZONA
    FROM   TB_ALERTA     A
    JOIN   TB_ZONA_RISCO Z ON Z.ID_ZONA      = A.ID_ZONA
    JOIN   TB_MUNICIPIO  M ON M.ID_MUNICIPIO = Z.ID_MUNICIPIO
    WHERE  A.ID_ALERTA = V_ID_ALERTA;

    IF V_NIVEL = 5 THEN
        V_RECOMENDACAO := 'EVACUACAO TOTAL IMEDIATA - Acione sirenes e Defesa Civil estadual.';
    ELSIF V_NIVEL = 4 THEN
        V_RECOMENDACAO := 'EVACUACAO PREVENTIVA - Mobilizar equipes de resgate e bloquear vias.';
    ELSIF V_NIVEL = 3 THEN
        V_RECOMENDACAO := 'ALERTA MODERADO - Manter equipes em prontidao e monitorar a cada 2h.';
    ELSIF V_NIVEL = 2 THEN
        V_RECOMENDACAO := 'ATENCAO - Aumentar frequencia de monitoramento IoT para cada 30 min.';
    ELSE
        V_RECOMENDACAO := 'SITUACAO NORMAL - Monitoramento padrao ativo.';
    END IF;

    DBMS_OUTPUT.PUT_LINE('==============================================');
    DBMS_OUTPUT.PUT_LINE('BLOCO 1 - AVALIACAO DE RISCO DO ALERTA');
    DBMS_OUTPUT.PUT_LINE('==============================================');
    DBMS_OUTPUT.PUT_LINE('Municipio : ' || V_MUNICIPIO);
    DBMS_OUTPUT.PUT_LINE('Zona      : ' || V_ZONA);
    DBMS_OUTPUT.PUT_LINE('Nivel     : ' || V_NIVEL || ' - ' || FN_NIVEL_RISCO_TEXTO(V_NIVEL));
    DBMS_OUTPUT.PUT_LINE('Acao      : ' || V_RECOMENDACAO);
    DBMS_OUTPUT.PUT_LINE('==============================================');
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Erro: Alerta ID ' || V_ID_ALERTA || ' nao encontrado.');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Erro inesperado: ' || SQLERRM);
END;
/

-- ============================================================
-- BLOCO 2
-- Estrutura de repeticao FOR LOOP
-- Percorre todos os municipios e exibe contagem de alertas
-- Excecao: VALUE_ERROR + OTHERS
-- ============================================================
DECLARE
    V_TOTAL_ALERTAS NUMBER;
    V_ATIVOS        NUMBER;
    V_NIVEL_MEDIO   NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('==============================================');
    DBMS_OUTPUT.PUT_LINE('BLOCO 2 - FOR LOOP: RESUMO DE ALERTAS POR MUNICIPIO');
    DBMS_OUTPUT.PUT_LINE('==============================================');

    FOR R IN (
        SELECT M.NM_MUNICIPIO, M.ID_MUNICIPIO
        FROM   TB_MUNICIPIO M
        WHERE  M.ST_ATIVO = 'S'
        ORDER BY M.NM_MUNICIPIO
    ) LOOP
        SELECT COUNT(A.ID_ALERTA),
               COUNT(CASE WHEN A.ST_STATUS IN ('ATIVO','EM_ATENDIMENTO') THEN 1 END),
               NVL(ROUND(AVG(A.NR_NIVEL_RISCO),2), 0)
        INTO   V_TOTAL_ALERTAS, V_ATIVOS, V_NIVEL_MEDIO
        FROM   TB_ZONA_RISCO Z
        LEFT JOIN TB_ALERTA A ON A.ID_ZONA = Z.ID_ZONA
        WHERE  Z.ID_MUNICIPIO = R.ID_MUNICIPIO;

        DBMS_OUTPUT.PUT_LINE(
            RPAD(R.NM_MUNICIPIO, 22) ||
            ' | Total: '   || RPAD(V_TOTAL_ALERTAS, 4) ||
            ' | Ativos: '  || RPAD(V_ATIVOS, 4)        ||
            ' | Media: '   || V_NIVEL_MEDIO
        );
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('==============================================');
EXCEPTION
    WHEN VALUE_ERROR THEN
        DBMS_OUTPUT.PUT_LINE('Erro de valor: ' || SQLERRM);
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Erro inesperado: ' || SQLERRM);
END;
/

-- ============================================================
-- BLOCO 3
-- Estrutura de repeticao WHILE LOOP
-- Percorre leituras IoT de uma estacao ate atingir indice critico
-- Excecao: NO_DATA_FOUND + OTHERS
-- ============================================================
DECLARE
    V_ID_ESTACAO   NUMBER := 1;
    V_CONT         NUMBER := 0;
    V_MAX_LEIT     NUMBER;
    V_INDICE       NUMBER;
    V_DATA         DATE;
    V_UMIDADE      NUMBER;
    V_ENCONTROU    BOOLEAN := FALSE;
BEGIN
    SELECT COUNT(*) INTO V_MAX_LEIT
    FROM   TB_LEITURA_IOT
    WHERE  ID_ESTACAO = V_ID_ESTACAO;

    DBMS_OUTPUT.PUT_LINE('==============================================');
    DBMS_OUTPUT.PUT_LINE('BLOCO 3 - WHILE LOOP: BUSCA DE LEITURA CRITICA');
    DBMS_OUTPUT.PUT_LINE('Estacao ID: ' || V_ID_ESTACAO);
    DBMS_OUTPUT.PUT_LINE('==============================================');

    WHILE V_CONT < V_MAX_LEIT LOOP
        V_CONT := V_CONT + 1;

        SELECT NR_INDICE_RISCO, DT_LEITURA, NR_UMIDADE
        INTO   V_INDICE, V_DATA, V_UMIDADE
        FROM  (
            SELECT NR_INDICE_RISCO, DT_LEITURA, NR_UMIDADE,
                   ROWNUM AS RN
            FROM   TB_LEITURA_IOT
            WHERE  ID_ESTACAO = V_ID_ESTACAO
            ORDER BY DT_LEITURA
        )
        WHERE RN = V_CONT;

        DBMS_OUTPUT.PUT_LINE(
            'Leitura ' || RPAD(V_CONT, 3) ||
            ' | Data: '   || TO_CHAR(V_DATA,'DD/MM/YYYY') ||
            ' | Indice: ' || V_INDICE || ' (' || FN_NIVEL_RISCO_TEXTO(V_INDICE) || ')' ||
            ' | Umidade: ' || V_UMIDADE || '%'
        );

        IF V_INDICE >= 5 THEN
            DBMS_OUTPUT.PUT_LINE('>>> INDICE CRITICO ENCONTRADO NA LEITURA ' || V_CONT || ' <<<');
            V_ENCONTROU := TRUE;
            EXIT;
        END IF;
    END LOOP;

    IF NOT V_ENCONTROU THEN
        DBMS_OUTPUT.PUT_LINE('Nenhuma leitura critica encontrada nas ' || V_MAX_LEIT || ' leituras.');
    END IF;

    DBMS_OUTPUT.PUT_LINE('==============================================');
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Erro: Estacao ou leitura nao encontrada.');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Erro inesperado: ' || SQLERRM);
END;
/

-- ============================================================
-- BLOCO 4
-- Estrutura de repeticao LOOP...EXIT WHEN
-- Percorre zonas de risco e verifica limiar de alerta
-- Excecao: TOO_MANY_ROWS + OTHERS
-- ============================================================
DECLARE
    CURSOR C_ZONAS IS
        SELECT Z.ID_ZONA, Z.NM_ZONA, Z.NR_LIMIAR_ALERTA, M.NM_MUNICIPIO
        FROM   TB_ZONA_RISCO Z
        JOIN   TB_MUNICIPIO  M ON M.ID_MUNICIPIO = Z.ID_MUNICIPIO
        WHERE  Z.ST_ATIVO = 'S'
        ORDER BY Z.ID_ZONA;

    V_ZONA       C_ZONAS%ROWTYPE;
    V_INDICE_MAX NUMBER;
    V_STATUS_COR VARCHAR2(20);
BEGIN
    DBMS_OUTPUT.PUT_LINE('==============================================');
    DBMS_OUTPUT.PUT_LINE('BLOCO 4 - LOOP EXIT WHEN: VERIFICACAO DE LIMIARES');
    DBMS_OUTPUT.PUT_LINE('==============================================');
    DBMS_OUTPUT.PUT_LINE(RPAD('ZONA',25) || RPAD('MUNICIPIO',20) || RPAD('LIMIAR',9) || RPAD('MAX IOT',10) || 'SITUACAO');
    DBMS_OUTPUT.PUT_LINE(RPAD('-',80,'-'));

    OPEN C_ZONAS;
    LOOP
        FETCH C_ZONAS INTO V_ZONA;
        EXIT WHEN C_ZONAS%NOTFOUND;

        SELECT NVL(MAX(NR_INDICE_RISCO), 0)
        INTO   V_INDICE_MAX
        FROM   TB_LEITURA_IOT L
        JOIN   TB_ESTACAO_IOT E ON E.ID_ESTACAO = L.ID_ESTACAO
        WHERE  E.ID_ZONA = V_ZONA.ID_ZONA;

        IF V_INDICE_MAX >= V_ZONA.NR_LIMIAR_ALERTA THEN
            V_STATUS_COR := 'LIMIAR ATINGIDO';
        ELSE
            V_STATUS_COR := 'Dentro do limite';
        END IF;

        DBMS_OUTPUT.PUT_LINE(
            RPAD(V_ZONA.NM_ZONA,        25) ||
            RPAD(V_ZONA.NM_MUNICIPIO,   20) ||
            RPAD(V_ZONA.NR_LIMIAR_ALERTA, 9) ||
            RPAD(V_INDICE_MAX,          10) ||
            V_STATUS_COR
        );
    END LOOP;
    CLOSE C_ZONAS;

    DBMS_OUTPUT.PUT_LINE('==============================================');
EXCEPTION
    WHEN TOO_MANY_ROWS THEN
        DBMS_OUTPUT.PUT_LINE('Erro: Multiplas linhas retornadas inesperadamente.');
        IF C_ZONAS%ISOPEN THEN CLOSE C_ZONAS; END IF;
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Erro inesperado: ' || SQLERRM);
        IF C_ZONAS%ISOPEN THEN CLOSE C_ZONAS; END IF;
END;
/

-- ============================================================
-- BLOCO 5
-- Manipulacao de dados tabela para variavel e variavel para tabela
-- SELECT INTO + INSERT com variaveis
-- Duplica analise IA de alerta fechado para novo alerta
-- Excecao: NO_DATA_FOUND + DUP_VAL_ON_INDEX + OTHERS
-- ============================================================
DECLARE
    V_ID_ALERTA_ORIG  NUMBER := 1;
    V_ID_ALERTA_NOVO  NUMBER := 15;
    V_DS_PROMPT       TB_ANALISE_IA.DS_PROMPT%TYPE;
    V_DS_RESPOSTA     TB_ANALISE_IA.DS_RESPOSTA%TYPE;
    V_DS_MODELO       TB_ANALISE_IA.DS_MODELO_IA%TYPE;
    V_NR_TOKENS       TB_ANALISE_IA.NR_TOKENS_USADOS%TYPE;
    V_ID_NOVO         NUMBER;
BEGIN
    -- Tabela para variavel (SELECT INTO)
    SELECT DS_PROMPT, DS_RESPOSTA, DS_MODELO_IA, NR_TOKENS_USADOS
    INTO   V_DS_PROMPT, V_DS_RESPOSTA, V_DS_MODELO, V_NR_TOKENS
    FROM   TB_ANALISE_IA
    WHERE  ID_ALERTA = V_ID_ALERTA_ORIG;

    -- Adapta o prompt para o novo alerta
    V_DS_PROMPT := 'Analise adaptada para alerta ' || V_ID_ALERTA_NOVO || ': ' || SUBSTR(V_DS_PROMPT, 1, 150);

    -- Variavel para tabela (INSERT)
    V_ID_NOVO := SEQ_ANALISE_IA.NEXTVAL;

    INSERT INTO TB_ANALISE_IA (
        ID_ANALISE, ID_ALERTA, DS_PROMPT,
        DS_RESPOSTA, DS_MODELO_IA, NR_TOKENS_USADOS, DT_GERACAO
    ) VALUES (
        V_ID_NOVO, V_ID_ALERTA_NOVO, V_DS_PROMPT,
        V_DS_RESPOSTA, V_DS_MODELO, V_NR_TOKENS, SYSDATE
    );
    COMMIT;

    DBMS_OUTPUT.PUT_LINE('==============================================');
    DBMS_OUTPUT.PUT_LINE('BLOCO 5 - MANIPULACAO TABELA <-> VARIAVEIS');
    DBMS_OUTPUT.PUT_LINE('==============================================');
    DBMS_OUTPUT.PUT_LINE('Analise original (alerta ' || V_ID_ALERTA_ORIG || ') copiada para alerta ' || V_ID_ALERTA_NOVO);
    DBMS_OUTPUT.PUT_LINE('Novo ID de analise gerado: ' || V_ID_NOVO);
    DBMS_OUTPUT.PUT_LINE('Modelo IA utilizado: ' || V_DS_MODELO);
    DBMS_OUTPUT.PUT_LINE('Tokens: ' || V_NR_TOKENS);
    DBMS_OUTPUT.PUT_LINE('==============================================');
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Erro: Analise do alerta ' || V_ID_ALERTA_ORIG || ' nao encontrada.');
    WHEN DUP_VAL_ON_INDEX THEN
        DBMS_OUTPUT.PUT_LINE('Erro: Alerta ' || V_ID_ALERTA_NOVO || ' ja possui analise cadastrada.');
        ROLLBACK;
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Erro inesperado: ' || SQLERRM);
        ROLLBACK;
END;
/

-- ============================================================
-- BLOCO 6
-- Atualizacao em massa com FOR LOOP + IF
-- Recalcula status de alertas com base na data de fechamento
-- Excecao: VALUE_ERROR + NO_DATA_FOUND + OTHERS
-- ============================================================
DECLARE
    V_COUNT_ATUALIZ NUMBER := 0;
    V_COUNT_OK      NUMBER := 0;
    V_NOVO_STATUS   VARCHAR2(20);
BEGIN
    DBMS_OUTPUT.PUT_LINE('==============================================');
    DBMS_OUTPUT.PUT_LINE('BLOCO 6 - VERIFICACAO E CORRECAO DE STATUS DE ALERTAS');
    DBMS_OUTPUT.PUT_LINE('==============================================');

    FOR R IN (
        SELECT ID_ALERTA, ST_STATUS, DT_CRIACAO, DT_FECHAMENTO, NR_NIVEL_RISCO
        FROM   TB_ALERTA
        ORDER BY ID_ALERTA
    ) LOOP
        -- Define status esperado com base na data de fechamento
        IF R.DT_FECHAMENTO IS NOT NULL AND R.ST_STATUS NOT IN ('FECHADO','CANCELADO') THEN
            V_NOVO_STATUS   := 'FECHADO';
            V_COUNT_ATUALIZ := V_COUNT_ATUALIZ + 1;

            UPDATE TB_ALERTA
            SET    ST_STATUS     = V_NOVO_STATUS,
                   DT_FECHAMENTO = R.DT_FECHAMENTO
            WHERE  ID_ALERTA = R.ID_ALERTA;

            DBMS_OUTPUT.PUT_LINE(
                'Alerta ' || RPAD(R.ID_ALERTA, 4) ||
                ' | Status anterior: ' || RPAD(R.ST_STATUS, 18) ||
                ' | Corrigido para: ' || V_NOVO_STATUS
            );
        ELSIF R.DT_FECHAMENTO IS NULL AND R.ST_STATUS = 'FECHADO' THEN
            V_NOVO_STATUS   := 'ATIVO';
            V_COUNT_ATUALIZ := V_COUNT_ATUALIZ + 1;

            UPDATE TB_ALERTA
            SET    ST_STATUS = V_NOVO_STATUS
            WHERE  ID_ALERTA = R.ID_ALERTA;

            DBMS_OUTPUT.PUT_LINE(
                'Alerta ' || RPAD(R.ID_ALERTA, 4) ||
                ' | Status anterior: ' || RPAD(R.ST_STATUS, 18) ||
                ' | Corrigido para: ' || V_NOVO_STATUS
            );
        ELSE
            V_COUNT_OK := V_COUNT_OK + 1;
        END IF;
    END LOOP;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE(RPAD('-',60,'-'));
    DBMS_OUTPUT.PUT_LINE('Alertas corrigidos : ' || V_COUNT_ATUALIZ);
    DBMS_OUTPUT.PUT_LINE('Alertas consistentes: ' || V_COUNT_OK);
    DBMS_OUTPUT.PUT_LINE('==============================================');
EXCEPTION
    WHEN VALUE_ERROR THEN
        DBMS_OUTPUT.PUT_LINE('Erro de valor: ' || SQLERRM);
        ROLLBACK;
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Erro: Nenhum alerta encontrado para verificacao.');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Erro inesperado: ' || SQLERRM);
        ROLLBACK;
END;
/


-- ============================================================
-- ORBITALERT - PACKAGE PKG_ORBITALERT
-- Mastering Relational and Non-Relational Database
-- FIAP Global Solution 2026/1 - Turma 2TDS Fevereiro
-- Gabriel Sbrana Campos     - RM 565849
-- Moises Waidemann          - RM 563719
-- Thiago Rodrigues da Mota  - RM 563650
-- Richard Freitas           - RM 566127
-- ============================================================

-- ============================================================
-- ESPECIFICACAO DA PACKAGE (interface publica)
-- ============================================================
CREATE OR REPLACE PACKAGE PKG_ORBITALERT AS

    -- Constantes de nivel de risco
    C_NIVEL_MUITO_BAIXO CONSTANT NUMBER := 1;
    C_NIVEL_BAIXO       CONSTANT NUMBER := 2;
    C_NIVEL_MODERADO    CONSTANT NUMBER := 3;
    C_NIVEL_ALTO        CONSTANT NUMBER := 4;
    C_NIVEL_CRITICO     CONSTANT NUMBER := 5;

    -- Retorna texto do nivel de risco
    FUNCTION FN_TEXTO_NIVEL (P_NIVEL IN NUMBER) RETURN VARCHAR2;

    -- Retorna total de alertas ativos de um municipio
    FUNCTION FN_ALERTAS_ATIVOS_MUN (P_ID_MUNICIPIO IN NUMBER) RETURN NUMBER;

    -- Retorna media de indice de risco de uma zona nos ultimos N dias
    FUNCTION FN_MEDIA_RISCO_ZONA (
        P_ID_ZONA  IN NUMBER,
        P_DIAS     IN NUMBER DEFAULT 30
    ) RETURN NUMBER;

    -- Cria alerta automatico se indice da estacao atingir o limiar
    PROCEDURE PRC_AVALIAR_LEITURA (
        P_ID_ESTACAO  IN NUMBER,
        P_NR_INDICE   IN NUMBER
    );

    -- Fecha todos os alertas de uma zona que estao em EM_ATENDIMENTO
    PROCEDURE PRC_FECHAR_ALERTAS_ZONA (
        P_ID_ZONA    IN NUMBER,
        P_DS_MOTIVO  IN VARCHAR2
    );

    -- Exibe relatorio resumido de um municipio
    PROCEDURE PRC_RELATORIO_MUNICIPIO (P_ID_MUNICIPIO IN NUMBER);

END PKG_ORBITALERT;
/

-- ============================================================
-- CORPO DA PACKAGE (implementacao)
-- ============================================================
CREATE OR REPLACE PACKAGE BODY PKG_ORBITALERT AS

    -- ----------------------------------------------------------
    -- FN_TEXTO_NIVEL
    -- ----------------------------------------------------------
    FUNCTION FN_TEXTO_NIVEL (P_NIVEL IN NUMBER) RETURN VARCHAR2 IS
        V_TEXTO VARCHAR2(20);
    BEGIN
        CASE P_NIVEL
            WHEN 1 THEN V_TEXTO := 'MUITO BAIXO';
            WHEN 2 THEN V_TEXTO := 'BAIXO';
            WHEN 3 THEN V_TEXTO := 'MODERADO';
            WHEN 4 THEN V_TEXTO := 'ALTO';
            WHEN 5 THEN V_TEXTO := 'CRITICO';
            ELSE        V_TEXTO := 'INDEFINIDO';
        END CASE;
        RETURN V_TEXTO;
    EXCEPTION
        WHEN OTHERS THEN RETURN 'INDEFINIDO';
    END FN_TEXTO_NIVEL;

    -- ----------------------------------------------------------
    -- FN_ALERTAS_ATIVOS_MUN
    -- ----------------------------------------------------------
    FUNCTION FN_ALERTAS_ATIVOS_MUN (P_ID_MUNICIPIO IN NUMBER) RETURN NUMBER IS
        V_COUNT NUMBER;
    BEGIN
        SELECT COUNT(*)
        INTO   V_COUNT
        FROM   TB_ALERTA A
        JOIN   TB_ZONA_RISCO Z ON Z.ID_ZONA      = A.ID_ZONA
        WHERE  Z.ID_MUNICIPIO = P_ID_MUNICIPIO
          AND  A.ST_STATUS   IN ('ATIVO','EM_ATENDIMENTO');
        RETURN V_COUNT;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN RETURN 0;
        WHEN OTHERS        THEN RETURN 0;
    END FN_ALERTAS_ATIVOS_MUN;

    -- ----------------------------------------------------------
    -- FN_MEDIA_RISCO_ZONA
    -- ----------------------------------------------------------
    FUNCTION FN_MEDIA_RISCO_ZONA (
        P_ID_ZONA IN NUMBER,
        P_DIAS    IN NUMBER DEFAULT 30
    ) RETURN NUMBER IS
        V_MEDIA NUMBER;
    BEGIN
        SELECT NVL(ROUND(AVG(L.NR_INDICE_RISCO), 2), 0)
        INTO   V_MEDIA
        FROM   TB_LEITURA_IOT L
        JOIN   TB_ESTACAO_IOT E ON E.ID_ESTACAO = L.ID_ESTACAO
        WHERE  E.ID_ZONA   = P_ID_ZONA
          AND  L.DT_LEITURA >= SYSDATE - P_DIAS;
        RETURN V_MEDIA;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN RETURN 0;
        WHEN OTHERS        THEN RETURN 0;
    END FN_MEDIA_RISCO_ZONA;

    -- ----------------------------------------------------------
    -- PRC_AVALIAR_LEITURA
    -- Cria alerta automatico se indice >= limiar da zona
    -- ----------------------------------------------------------
    PROCEDURE PRC_AVALIAR_LEITURA (
        P_ID_ESTACAO IN NUMBER,
        P_NR_INDICE  IN NUMBER
    ) IS
        V_ID_ZONA      NUMBER;
        V_LIMIAR       NUMBER;
        V_ID_TIPO      NUMBER;
        V_JA_EXISTE    NUMBER;
    BEGIN
        -- Busca zona e limiar a partir da estacao
        SELECT E.ID_ZONA, Z.NR_LIMIAR_ALERTA
        INTO   V_ID_ZONA, V_LIMIAR
        FROM   TB_ESTACAO_IOT E
        JOIN   TB_ZONA_RISCO  Z ON Z.ID_ZONA = E.ID_ZONA
        WHERE  E.ID_ESTACAO = P_ID_ESTACAO;

        -- Verifica se ja existe alerta ativo para esta zona
        SELECT COUNT(*) INTO V_JA_EXISTE
        FROM   TB_ALERTA
        WHERE  ID_ZONA  = V_ID_ZONA
          AND  ST_STATUS IN ('ATIVO','EM_ATENDIMENTO');

        -- Cria alerta somente se indice >= limiar e nao existe alerta ativo
        IF P_NR_INDICE >= V_LIMIAR AND V_JA_EXISTE = 0 THEN
            -- Determina tipo de alerta (1=DESLIZAMENTO se nivel alto, 2=ENCHENTE caso contrario)
            IF P_NR_INDICE >= 4 THEN
                V_ID_TIPO := 1;
            ELSE
                V_ID_TIPO := 2;
            END IF;

            INSERT INTO TB_ALERTA (
                ID_ALERTA, ID_ZONA, ID_TIPO_ALERTA,
                NR_NIVEL_RISCO, ST_STATUS, DS_OBSERVACAO, DT_CRIACAO
            ) VALUES (
                SEQ_ALERTA.NEXTVAL, V_ID_ZONA, V_ID_TIPO,
                P_NR_INDICE, 'ATIVO',
                'Alerta criado automaticamente pela package PKG_ORBITALERT',
                SYSDATE
            );
            COMMIT;

            DBMS_OUTPUT.PUT_LINE(
                'Alerta criado automaticamente | Zona: ' || V_ID_ZONA ||
                ' | Indice: ' || P_NR_INDICE || ' (' || FN_TEXTO_NIVEL(P_NR_INDICE) || ')'
            );
        ELSE
            DBMS_OUTPUT.PUT_LINE(
                'Indice ' || P_NR_INDICE || ' abaixo do limiar ' || V_LIMIAR ||
                ' ou ja existe alerta ativo para esta zona.'
            );
        END IF;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            PRC_INSERT_LOG_ERRO('PKG_ORBITALERT.PRC_AVALIAR_LEITURA', SQLCODE, SQLERRM);
        WHEN OTHERS THEN
            PRC_INSERT_LOG_ERRO('PKG_ORBITALERT.PRC_AVALIAR_LEITURA', SQLCODE, SQLERRM);
            ROLLBACK;
    END PRC_AVALIAR_LEITURA;

    -- ----------------------------------------------------------
    -- PRC_FECHAR_ALERTAS_ZONA
    -- ----------------------------------------------------------
    PROCEDURE PRC_FECHAR_ALERTAS_ZONA (
        P_ID_ZONA   IN NUMBER,
        P_DS_MOTIVO IN VARCHAR2
    ) IS
        V_COUNT NUMBER := 0;
    BEGIN
        FOR R IN (
            SELECT ID_ALERTA
            FROM   TB_ALERTA
            WHERE  ID_ZONA  = P_ID_ZONA
              AND  ST_STATUS IN ('ATIVO','EM_ATENDIMENTO')
        ) LOOP
            UPDATE TB_ALERTA
            SET    ST_STATUS     = 'FECHADO',
                   DT_FECHAMENTO = SYSDATE,
                   DS_OBSERVACAO = P_DS_MOTIVO
            WHERE  ID_ALERTA = R.ID_ALERTA;

            V_COUNT := V_COUNT + 1;
        END LOOP;

        COMMIT;
        DBMS_OUTPUT.PUT_LINE(V_COUNT || ' alerta(s) fechado(s) na zona ' || P_ID_ZONA);
    EXCEPTION
        WHEN OTHERS THEN
            PRC_INSERT_LOG_ERRO('PKG_ORBITALERT.PRC_FECHAR_ALERTAS_ZONA', SQLCODE, SQLERRM);
            ROLLBACK;
    END PRC_FECHAR_ALERTAS_ZONA;

    -- ----------------------------------------------------------
    -- PRC_RELATORIO_MUNICIPIO
    -- ----------------------------------------------------------
    PROCEDURE PRC_RELATORIO_MUNICIPIO (P_ID_MUNICIPIO IN NUMBER) IS
        V_NM_MUN     VARCHAR2(200);
        V_NM_EST     VARCHAR2(100);
        V_ATIVOS     NUMBER;
        V_MEDIA      NUMBER;
    BEGIN
        SELECT NM_MUNICIPIO, NM_ESTADO
        INTO   V_NM_MUN, V_NM_EST
        FROM   TB_MUNICIPIO
        WHERE  ID_MUNICIPIO = P_ID_MUNICIPIO;

        V_ATIVOS := FN_ALERTAS_ATIVOS_MUN(P_ID_MUNICIPIO);

        DBMS_OUTPUT.PUT_LINE('==============================================');
        DBMS_OUTPUT.PUT_LINE('RELATORIO: ' || V_NM_MUN || ' - ' || V_NM_EST);
        DBMS_OUTPUT.PUT_LINE('Alertas ativos: ' || V_ATIVOS);
        DBMS_OUTPUT.PUT_LINE('----------------------------------------------');

        FOR Z IN (
            SELECT ID_ZONA, NM_ZONA, NR_LIMIAR_ALERTA
            FROM   TB_ZONA_RISCO
            WHERE  ID_MUNICIPIO = P_ID_MUNICIPIO
              AND  ST_ATIVO     = 'S'
        ) LOOP
            V_MEDIA := FN_MEDIA_RISCO_ZONA(Z.ID_ZONA, 30);
            DBMS_OUTPUT.PUT_LINE(
                'Zona: ' || RPAD(Z.NM_ZONA, 25) ||
                ' | Limiar: ' || Z.NR_LIMIAR_ALERTA ||
                ' | Media risco (30d): ' || V_MEDIA
            );
        END LOOP;

        DBMS_OUTPUT.PUT_LINE('==============================================');
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            DBMS_OUTPUT.PUT_LINE('Municipio ID ' || P_ID_MUNICIPIO || ' nao encontrado.');
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('Erro: ' || SQLERRM);
    END PRC_RELATORIO_MUNICIPIO;

END PKG_ORBITALERT;
/

-- ============================================================
-- TESTES DA PACKAGE
-- ============================================================
-- Teste 1: Exibe texto do nivel de risco
BEGIN
    DBMS_OUTPUT.PUT_LINE('Nivel 5 = ' || PKG_ORBITALERT.FN_TEXTO_NIVEL(5));
    DBMS_OUTPUT.PUT_LINE('Nivel 2 = ' || PKG_ORBITALERT.FN_TEXTO_NIVEL(2));
END;
/

-- Teste 2: Conta alertas ativos do municipio 1 (Petropolis)
DECLARE
    V_ATIVOS NUMBER;
BEGIN
    V_ATIVOS := PKG_ORBITALERT.FN_ALERTAS_ATIVOS_MUN(1);
    DBMS_OUTPUT.PUT_LINE('Alertas ativos em Petropolis: ' || V_ATIVOS);
END;
/

-- Teste 3: Media de risco da zona 1 nos ultimos 30 dias
DECLARE
    V_MEDIA NUMBER;
BEGIN
    V_MEDIA := PKG_ORBITALERT.FN_MEDIA_RISCO_ZONA(1, 30);
    DBMS_OUTPUT.PUT_LINE('Media de risco zona 1 (30 dias): ' || V_MEDIA);
END;
/

-- Teste 4: Relatorio completo do municipio 3 (Blumenau)
BEGIN
    PKG_ORBITALERT.PRC_RELATORIO_MUNICIPIO(3);
END;
/
