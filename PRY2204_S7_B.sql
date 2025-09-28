-- *** 1. ELIMINACION DE OBJETOS EXISTENTES ***
DROP TABLE DOMINIO CASCADE CONSTRAINTS;
DROP TABLE TITULACION_PERSONAL CASCADE CONSTRAINTS;
DROP TABLE PERSONAL CASCADE CONSTRAINTS;
DROP TABLE TITULO CASCADE CONSTRAINTS;
DROP TABLE GENERO CASCADE CONSTRAINTS;
DROP TABLE ESTADO_CIVIL CASCADE CONSTRAINTS;
DROP TABLE COMPANIA CASCADE CONSTRAINTS;
DROP TABLE COMUNA CASCADE CONSTRAINTS;
DROP TABLE REGION CASCADE CONSTRAINTS;
DROP TABLE IDIOMA CASCADE CONSTRAINTS;
DROP SEQUENCE SEC_COMUNA_ID;
DROP SEQUENCE SEC_COMPANIA_ID;

-- *** 2. CREACIÓN DE SECUENCIAS ***
CREATE SEQUENCE SEC_COMUNA_ID
    START WITH 1101
    INCREMENT BY 6
    NOMAXVALUE NOCACHE;

CREATE SEQUENCE SEC_COMPANIA_ID
    START WITH 10
    INCREMENT BY 5
    NOMAXVALUE NOCACHE;

-- *** 3. CREACIÓN DE TABLAS ***
CREATE TABLE REGION (
    id_region       NUMBER(2)    GENERATED ALWAYS AS IDENTITY (START WITH 7 INCREMENT BY 2) PRIMARY KEY,
    nombre_region   VARCHAR2(25) NOT NULL
);

CREATE TABLE IDIOMA (
    id_idioma       NUMBER(3)    GENERATED ALWAYS AS IDENTITY (START WITH 25 INCREMENT BY 3) PRIMARY KEY,
    nombre_idioma   VARCHAR2(30) NOT NULL
);

CREATE TABLE COMUNA (
    id_comuna       NUMBER(5)    NOT NULL,
    comuna_nombre   VARCHAR2(25) NOT NULL,
    cod_region      NUMBER(2)    NOT NULL,
    PRIMARY KEY (id_comuna, cod_region),
    CONSTRAINT COMUNA_FK_REGION FOREIGN KEY (cod_region)
        REFERENCES REGION (id_region)
);

CREATE TABLE COMPANIA (
    id_empresa      NUMBER(2)    PRIMARY KEY,
    nombre_empresa  VARCHAR2(25) NOT NULL,
    calle           VARCHAR2(50) NOT NULL,
    numeracion      NUMBER(5)    NOT NULL,
    renta_promedio  NUMBER(10)   NOT NULL,
    -- 🛑 SOLUCIÓN AL ORA-01438: Precision ajustada a 5 dígitos totales, 3 decimales
    pct_aumento     NUMBER(5,3)  NULL, 
    cod_comuna      NUMBER(5)    NOT NULL,
    cod_region      NUMBER(2)    NOT NULL,
    CONSTRAINT COMPANIA_UN_NOMBRE UNIQUE (nombre_empresa),
    CONSTRAINT COMPANIA_FK_COMUNA FOREIGN KEY (cod_comuna, cod_region)
        REFERENCES COMUNA (id_comuna, cod_region)
);

CREATE TABLE ESTADO_CIVIL (
    id_estado_civil     VARCHAR2(2)  PRIMARY KEY,
    descripcion_est_civil VARCHAR2(25) NOT NULL
);

CREATE TABLE GENERO (
    id_genero           VARCHAR2(2) PRIMARY KEY,
    descripcion_genero  VARCHAR2(25) NOT NULL
);

CREATE TABLE TITULO (
    id_titulo           VARCHAR2(3)  PRIMARY KEY,
    descripcion_titulo  VARCHAR2(60) NOT NULL
);

CREATE TABLE PERSONAL (
    rut_persona             NUMBER(8)    PRIMARY KEY,
    dv_persona              CHAR(1)      NOT NULL,
    primer_nombre           VARCHAR2(25) NOT NULL,
    segundo_nombre          VARCHAR2(25),
    primer_apellido         VARCHAR2(25) NOT NULL,
    segundo_apellido        VARCHAR2(25) NOT NULL,
    fecha_contratacion      DATE         NOT NULL,
    fecha_nacimiento        DATE         NOT NULL,
    email                   VARCHAR2(100),
    calle                   VARCHAR2(50) NOT NULL,
    numeracion              NUMBER(5)    NOT NULL,
    sueldo                  NUMBER(10)   NOT NULL,
    cod_comuna              NUMBER(5)    NOT NULL,
    cod_region              NUMBER(2)    NOT NULL,
    cod_genero              VARCHAR2(2),
    cod_estado_civil        VARCHAR2(2),
    cod_empresa             NUMBER(2)    NOT NULL,
    encargado_rut           NUMBER(8),
    CONSTRAINT PERSONAL_FK_GENERO FOREIGN KEY (cod_genero) REFERENCES GENERO (id_genero),
    CONSTRAINT PERSONAL_FK_ESTADO_CIVIL FOREIGN KEY (cod_estado_civil) REFERENCES ESTADO_CIVIL (id_estado_civil),
    CONSTRAINT PERSONAL_FK_COMPANIA FOREIGN KEY (cod_empresa) REFERENCES COMPANIA (id_empresa),
    CONSTRAINT PERSONAL_FK_COMUNA FOREIGN KEY (cod_comuna, cod_region) REFERENCES COMUNA (id_comuna, cod_region),
    CONSTRAINT PERSONAL_FK_ENCARGADO FOREIGN KEY (encargado_rut) REFERENCES PERSONAL (rut_persona)
);

CREATE TABLE TITULACION_PERSONAL (
    cod_titulo          VARCHAR2(3) NOT NULL,
    persona_rut         NUMBER(8)   NOT NULL,
    fecha_titulacion    DATE        NOT NULL,
    PRIMARY KEY (cod_titulo, persona_rut),
    CONSTRAINT TITULACION_PERSONAL_FK_TITULO FOREIGN KEY (cod_titulo) REFERENCES TITULO (id_titulo),
    CONSTRAINT TITULACION_PERSONAL_FK_PERSONAL FOREIGN KEY (persona_rut) REFERENCES PERSONAL (rut_persona)
);

CREATE TABLE DOMINIO (
    id_idioma   NUMBER(3)    NOT NULL,
    persona_rut NUMBER(8)    NOT NULL,
    nivel       VARCHAR2(25) NOT NULL,
    PRIMARY KEY (id_idioma, persona_rut),
    CONSTRAINT DOMINIO_FK_IDIOMA FOREIGN KEY (id_idioma) REFERENCES IDIOMA (id_idioma),
    CONSTRAINT DOMINIO_FK_PERSONAL FOREIGN KEY (persona_rut) REFERENCES PERSONAL (rut_persona)
);

ALTER TABLE PERSONAL ADD CONSTRAINT PERSONAL_UN_EMAIL UNIQUE (email);
ALTER TABLE PERSONAL ADD CONSTRAINT PERSONAL_CHK_DV CHECK (dv_persona IN ('0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 'K'));
ALTER TABLE PERSONAL ADD CONSTRAINT PERSONAL_CHK_SUELDO_MIN CHECK (sueldo >= 450000);

INSERT INTO REGION (nombre_region) VALUES ('ARICA Y PARINACOTA'); -- ID: 7
INSERT INTO REGION (nombre_region) VALUES ('METROPOLITANA');       -- ID: 9
INSERT INTO REGION (nombre_region) VALUES ('LA ARAUCANIA');        -- ID: 11

-- 4.2. IDIOMA
INSERT INTO IDIOMA (nombre_idioma) VALUES ('Ingles');    -- ID: 25
INSERT INTO IDIOMA (nombre_idioma) VALUES ('Chino');     -- ID: 28
INSERT INTO IDIOMA (nombre_idioma) VALUES ('Aleman');    -- ID: 31
INSERT INTO IDIOMA (nombre_idioma) VALUES ('Espanol');   -- ID: 34
INSERT INTO IDIOMA (nombre_idioma) VALUES ('Frances');   -- ID: 37

-- 4.3. COMUNA
INSERT INTO COMUNA (id_comuna, comuna_nombre, cod_region) VALUES (SEC_COMUNA_ID.NEXTVAL, 'Arica', 7);       -- IDs: (1101, 7)
INSERT INTO COMUNA (id_comuna, comuna_nombre, cod_region) VALUES (SEC_COMUNA_ID.NEXTVAL, 'Santiago', 9);  -- IDs: (1107, 9)
INSERT INTO COMUNA (id_comuna, comuna_nombre, cod_region) VALUES (SEC_COMUNA_ID.NEXTVAL, 'Temuco', 11);     -- IDs: (1113, 11)

-- 4.4. COMPANIA
INSERT INTO COMPANIA (id_empresa, nombre_empresa, calle, numeracion, renta_promedio, pct_aumento, cod_comuna, cod_region)
VALUES (SEC_COMPANIA_ID.NEXTVAL, 'CCryRojas', 'Amapolas', 506, 1857000, 0.5, 1101, 7); 

INSERT INTO COMPANIA (id_empresa, nombre_empresa, calle, numeracion, renta_promedio, pct_aumento, cod_comuna, cod_region)
VALUES (SEC_COMPANIA_ID.NEXTVAL, 'SenTTy', 'Los Alamos', 3490, 897000, 0.025, 1101, 7); 

INSERT INTO COMPANIA (id_empresa, nombre_empresa, calle, numeracion, renta_promedio, pct_aumento, cod_comuna, cod_region)
VALUES (SEC_COMPANIA_ID.NEXTVAL, 'Praxia LTDA', 'Las Camelias', 11098, 2157000, 0.035, 1107, 9); 

INSERT INTO COMPANIA (id_empresa, nombre_empresa, calle, numeracion, renta_promedio, pct_aumento, cod_comuna, cod_region)
VALUES (SEC_COMPANIA_ID.NEXTVAL, 'TIC spa', 'FLORES S.A.', 4357, 857000, NULL, 1107, 9); 

INSERT INTO COMPANIA (id_empresa, nombre_empresa, calle, numeracion, renta_promedio, pct_aumento, cod_comuna, cod_region)
VALUES (SEC_COMPANIA_ID.NEXTVAL, 'SANTANA LTDA', 'AVDA VIC. MACKENA', 106, 757000, 0.015, 1101, 7); 

INSERT INTO COMPANIA (id_empresa, nombre_empresa, calle, numeracion, renta_promedio, pct_aumento, cod_comuna, cod_region)
VALUES (SEC_COMPANIA_ID.NEXTVAL, 'FLORES Y ASOCIADOS', 'PEDRO LATORRE', 557, 589000, 0.015, 1107, 9); 

INSERT INTO COMPANIA (id_empresa, nombre_empresa, calle, numeracion, renta_promedio, pct_aumento, cod_comuna, cod_region)
VALUES (SEC_COMPANIA_ID.NEXTVAL, 'J.A. HOFFMAN', 'LATINA D.32', 509, 1857000, 0.025, 1113, 11); 

INSERT INTO COMPANIA (id_empresa, nombre_empresa, calle, numeracion, renta_promedio, pct_aumento, cod_comuna, cod_region)
VALUES (SEC_COMPANIA_ID.NEXTVAL, 'CAGLIARI D.', 'ALAMEDA', 206, 1857000, NULL, 1107, 9); 

INSERT INTO COMPANIA (id_empresa, nombre_empresa, calle, numeracion, renta_promedio, pct_aumento, cod_comuna, cod_region)
VALUES (SEC_COMPANIA_ID.NEXTVAL, 'ROJAS HNOS LTDA', 'SUCRE', 106, 957000, 0.005, 1113, 11); 

INSERT INTO COMPANIA (id_empresa, nombre_empresa, calle, numeracion, renta_promedio, pct_aumento, cod_comuna, cod_region)
VALUES (SEC_COMPANIA_ID.NEXTVAL, 'FRIENDS P. S.A', 'SUECIA', 506, 857000, 0.015, 1113, 11); 

SELECT
    nombre_empresa AS "Nombre Empresa",
    calle || ' ' || numeracion AS "Dirección",
    renta_promedio AS "Renta Promedio",
    
    ROUND(renta_promedio * (1 + pct_aumento)) AS "Simulación de Renta"
FROM
    COMPANIA
ORDER BY
    renta_promedio DESC,
    nombre_empresa ASC;
    

SELECT
    id_empresa AS "CODIGO",
    nombre_empresa AS "EMPRESA",
    renta_promedio AS "PROM RENTA ACTUAL",
    ROUND(pct_aumento + 0.15, 3) AS "PCT AUMENTADO EN 15%",
    ROUND(renta_promedio * (pct_aumento + 0.15)) AS "RENTA AUMENTADA"

FROM
    COMPANIA
ORDER BY
    "PROM RENTA ACTUAL" ASC,
    "EMPRESA" DESC;