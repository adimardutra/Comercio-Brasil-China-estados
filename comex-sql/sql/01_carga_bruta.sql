-- 01_carga_bruta.sql
-- Cria o banco e a tabela de staging e carrega os arquivos brutos de exportacao (2015 a 2025).
-- Antes de rodar:
--   1) Ajuste CAMINHO para a pasta dos CSVs (use barras normais /).
--   2) Habilite a leitura de arquivos locais: SET GLOBAL local_infile = 1;
--      e, no Workbench, Edit Connection > Advanced > Others: OPT_LOCAL_INFILE=1 (reconecte depois).

CREATE DATABASE IF NOT EXISTS comex CHARACTER SET utf8mb4;
USE comex;

SET GLOBAL local_infile = 1;

-- Staging: guarda so as colunas que serao usadas (codigos como texto para preservar zeros a esquerda)
CREATE TABLE stg_exp (
  co_ano      SMALLINT,
  co_mes      CHAR(2),
  co_ncm      CHAR(8),
  co_pais     CHAR(3),
  sg_uf       CHAR(2),
  kg_liquido  BIGINT,
  vl_fob      BIGINT
);

-- Uma carga por ano. As colunas @unid, @via, @urf e @qt sao lidas e descartadas.
-- O TRIM remove o \r do fim da linha (arquivos com quebra de linha do Windows).
LOAD DATA LOCAL INFILE 'CAMINHO/EXP_2015.csv'
INTO TABLE stg_exp
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(co_ano, co_mes, co_ncm, @unid, co_pais, sg_uf, @via, @urf, @qt, kg_liquido, @fob)
SET vl_fob = TRIM(TRAILING '\r' FROM @fob);

LOAD DATA LOCAL INFILE 'CAMINHO/EXP_2016.csv'
INTO TABLE stg_exp
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(co_ano, co_mes, co_ncm, @unid, co_pais, sg_uf, @via, @urf, @qt, kg_liquido, @fob)
SET vl_fob = TRIM(TRAILING '\r' FROM @fob);

LOAD DATA LOCAL INFILE 'CAMINHO/EXP_2017.csv'
INTO TABLE stg_exp
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(co_ano, co_mes, co_ncm, @unid, co_pais, sg_uf, @via, @urf, @qt, kg_liquido, @fob)
SET vl_fob = TRIM(TRAILING '\r' FROM @fob);

LOAD DATA LOCAL INFILE 'CAMINHO/EXP_2018.csv'
INTO TABLE stg_exp
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(co_ano, co_mes, co_ncm, @unid, co_pais, sg_uf, @via, @urf, @qt, kg_liquido, @fob)
SET vl_fob = TRIM(TRAILING '\r' FROM @fob);

LOAD DATA LOCAL INFILE 'CAMINHO/EXP_2019.csv'
INTO TABLE stg_exp
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(co_ano, co_mes, co_ncm, @unid, co_pais, sg_uf, @via, @urf, @qt, kg_liquido, @fob)
SET vl_fob = TRIM(TRAILING '\r' FROM @fob);

LOAD DATA LOCAL INFILE 'CAMINHO/EXP_2020.csv'
INTO TABLE stg_exp
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(co_ano, co_mes, co_ncm, @unid, co_pais, sg_uf, @via, @urf, @qt, kg_liquido, @fob)
SET vl_fob = TRIM(TRAILING '\r' FROM @fob);

LOAD DATA LOCAL INFILE 'CAMINHO/EXP_2021.csv'
INTO TABLE stg_exp
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(co_ano, co_mes, co_ncm, @unid, co_pais, sg_uf, @via, @urf, @qt, kg_liquido, @fob)
SET vl_fob = TRIM(TRAILING '\r' FROM @fob);

LOAD DATA LOCAL INFILE 'CAMINHO/EXP_2022.csv'
INTO TABLE stg_exp
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(co_ano, co_mes, co_ncm, @unid, co_pais, sg_uf, @via, @urf, @qt, kg_liquido, @fob)
SET vl_fob = TRIM(TRAILING '\r' FROM @fob);

LOAD DATA LOCAL INFILE 'CAMINHO/EXP_2023.csv'
INTO TABLE stg_exp
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(co_ano, co_mes, co_ncm, @unid, co_pais, sg_uf, @via, @urf, @qt, kg_liquido, @fob)
SET vl_fob = TRIM(TRAILING '\r' FROM @fob);

LOAD DATA LOCAL INFILE 'CAMINHO/EXP_2024.csv'
INTO TABLE stg_exp
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(co_ano, co_mes, co_ncm, @unid, co_pais, sg_uf, @via, @urf, @qt, kg_liquido, @fob)
SET vl_fob = TRIM(TRAILING '\r' FROM @fob);

LOAD DATA LOCAL INFILE 'CAMINHO/EXP_2025.csv'
INTO TABLE stg_exp
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ';' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(co_ano, co_mes, co_ncm, @unid, co_pais, sg_uf, @via, @urf, @qt, kg_liquido, @fob)
SET vl_fob = TRIM(TRAILING '\r' FROM @fob);

-- Conferencia: 11 anos, cada um uma unica vez
SELECT co_ano, COUNT(*) AS linhas, ROUND(SUM(vl_fob)/1e9, 1) AS bilhoes_usd
FROM stg_exp
GROUP BY co_ano
ORDER BY co_ano;
