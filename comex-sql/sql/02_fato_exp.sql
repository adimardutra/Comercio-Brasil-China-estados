-- 02_fato_exp.sql
-- Agrega a staging (NCM de 8 digitos) para SH4 por ano, mes, pais e UF.
-- Reduz ~15 milhoes de linhas para cerca de 6 milhoes e converte o mes para numero.
-- A insercao e feita ano a ano para nao estourar o tempo limite do cliente.
-- (Se ainda assim cair a conexao, aumente Edit > Preferences > SQL Editor > DBMS connection read timeout.)

USE comex;

CREATE TABLE fato_exp (
  ano         SMALLINT NOT NULL,
  mes         TINYINT  NOT NULL,
  sh4         CHAR(4)  NOT NULL,
  co_pais     CHAR(3)  NOT NULL,
  uf          CHAR(2)  NOT NULL,
  kg_liquido  BIGINT,
  vl_fob      BIGINT
);

INSERT INTO fato_exp
SELECT co_ano, CAST(co_mes AS UNSIGNED), LEFT(co_ncm, 4), co_pais, sg_uf, SUM(kg_liquido), SUM(vl_fob)
FROM stg_exp
WHERE co_ano = 2015
GROUP BY co_ano, CAST(co_mes AS UNSIGNED), LEFT(co_ncm, 4), co_pais, sg_uf;

INSERT INTO fato_exp
SELECT co_ano, CAST(co_mes AS UNSIGNED), LEFT(co_ncm, 4), co_pais, sg_uf, SUM(kg_liquido), SUM(vl_fob)
FROM stg_exp
WHERE co_ano = 2016
GROUP BY co_ano, CAST(co_mes AS UNSIGNED), LEFT(co_ncm, 4), co_pais, sg_uf;

INSERT INTO fato_exp
SELECT co_ano, CAST(co_mes AS UNSIGNED), LEFT(co_ncm, 4), co_pais, sg_uf, SUM(kg_liquido), SUM(vl_fob)
FROM stg_exp
WHERE co_ano = 2017
GROUP BY co_ano, CAST(co_mes AS UNSIGNED), LEFT(co_ncm, 4), co_pais, sg_uf;

INSERT INTO fato_exp
SELECT co_ano, CAST(co_mes AS UNSIGNED), LEFT(co_ncm, 4), co_pais, sg_uf, SUM(kg_liquido), SUM(vl_fob)
FROM stg_exp
WHERE co_ano = 2018
GROUP BY co_ano, CAST(co_mes AS UNSIGNED), LEFT(co_ncm, 4), co_pais, sg_uf;

INSERT INTO fato_exp
SELECT co_ano, CAST(co_mes AS UNSIGNED), LEFT(co_ncm, 4), co_pais, sg_uf, SUM(kg_liquido), SUM(vl_fob)
FROM stg_exp
WHERE co_ano = 2019
GROUP BY co_ano, CAST(co_mes AS UNSIGNED), LEFT(co_ncm, 4), co_pais, sg_uf;

INSERT INTO fato_exp
SELECT co_ano, CAST(co_mes AS UNSIGNED), LEFT(co_ncm, 4), co_pais, sg_uf, SUM(kg_liquido), SUM(vl_fob)
FROM stg_exp
WHERE co_ano = 2020
GROUP BY co_ano, CAST(co_mes AS UNSIGNED), LEFT(co_ncm, 4), co_pais, sg_uf;

INSERT INTO fato_exp
SELECT co_ano, CAST(co_mes AS UNSIGNED), LEFT(co_ncm, 4), co_pais, sg_uf, SUM(kg_liquido), SUM(vl_fob)
FROM stg_exp
WHERE co_ano = 2021
GROUP BY co_ano, CAST(co_mes AS UNSIGNED), LEFT(co_ncm, 4), co_pais, sg_uf;

INSERT INTO fato_exp
SELECT co_ano, CAST(co_mes AS UNSIGNED), LEFT(co_ncm, 4), co_pais, sg_uf, SUM(kg_liquido), SUM(vl_fob)
FROM stg_exp
WHERE co_ano = 2022
GROUP BY co_ano, CAST(co_mes AS UNSIGNED), LEFT(co_ncm, 4), co_pais, sg_uf;

INSERT INTO fato_exp
SELECT co_ano, CAST(co_mes AS UNSIGNED), LEFT(co_ncm, 4), co_pais, sg_uf, SUM(kg_liquido), SUM(vl_fob)
FROM stg_exp
WHERE co_ano = 2023
GROUP BY co_ano, CAST(co_mes AS UNSIGNED), LEFT(co_ncm, 4), co_pais, sg_uf;

INSERT INTO fato_exp
SELECT co_ano, CAST(co_mes AS UNSIGNED), LEFT(co_ncm, 4), co_pais, sg_uf, SUM(kg_liquido), SUM(vl_fob)
FROM stg_exp
WHERE co_ano = 2024
GROUP BY co_ano, CAST(co_mes AS UNSIGNED), LEFT(co_ncm, 4), co_pais, sg_uf;

INSERT INTO fato_exp
SELECT co_ano, CAST(co_mes AS UNSIGNED), LEFT(co_ncm, 4), co_pais, sg_uf, SUM(kg_liquido), SUM(vl_fob)
FROM stg_exp
WHERE co_ano = 2025
GROUP BY co_ano, CAST(co_mes AS UNSIGNED), LEFT(co_ncm, 4), co_pais, sg_uf;

-- Conferencia: os totais anuais devem ser identicos aos da staging
SELECT ano, COUNT(*) AS linhas, ROUND(SUM(vl_fob)/1e9, 1) AS bilhoes_usd
FROM fato_exp
GROUP BY ano
ORDER BY ano;
