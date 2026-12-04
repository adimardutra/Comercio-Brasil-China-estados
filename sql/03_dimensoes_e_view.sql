-- 03_dimensoes_e_view.sql
-- Dimensoes de UF, pais e produto (SH4) e a view que mantem so os 27 estados.
-- Os arquivos PAIS.csv e NCM_SH.csv estao em Latin-1 e com quebra de linha do Windows (\r\n).
-- Ajuste CAMINHO para a pasta dos CSVs.

USE comex;

-- ---------- UFs (27 estados) ----------
CREATE TABLE dim_uf (
  sigla   CHAR(2) PRIMARY KEY,
  nome    VARCHAR(30) NOT NULL,
  regiao  VARCHAR(12) NOT NULL
);

INSERT INTO dim_uf VALUES
('AC','Acre','Norte'),('AM','Amazonas','Norte'),('AP','Amapá','Norte'),
('PA','Pará','Norte'),('RO','Rondônia','Norte'),('RR','Roraima','Norte'),
('TO','Tocantins','Norte'),
('AL','Alagoas','Nordeste'),('BA','Bahia','Nordeste'),('CE','Ceará','Nordeste'),
('MA','Maranhão','Nordeste'),('PB','Paraíba','Nordeste'),('PE','Pernambuco','Nordeste'),
('PI','Piauí','Nordeste'),('RN','Rio Grande do Norte','Nordeste'),('SE','Sergipe','Nordeste'),
('DF','Distrito Federal','Centro-Oeste'),('GO','Goiás','Centro-Oeste'),
('MS','Mato Grosso do Sul','Centro-Oeste'),('MT','Mato Grosso','Centro-Oeste'),
('ES','Espírito Santo','Sudeste'),('MG','Minas Gerais','Sudeste'),
('RJ','Rio de Janeiro','Sudeste'),('SP','São Paulo','Sudeste'),
('PR','Paraná','Sul'),('RS','Rio Grande do Sul','Sul'),('SC','Santa Catarina','Sul');

-- Siglas que aparecem em fato_exp e NAO sao estados (ficam fora das analises por UF):
-- ND (nao declarada), RE (reexportacao), MN (mercadoria nacionalizada), CB (consumo de bordo), ZN.
-- Somam cerca de US$ 36 bi em 11 anos (1,3% do total).
SELECT f.uf, COUNT(*) AS linhas, ROUND(SUM(f.vl_fob)/1e9, 2) AS bilhoes_usd
FROM fato_exp f
LEFT JOIN dim_uf u ON u.sigla = f.uf
WHERE u.sigla IS NULL
GROUP BY f.uf
ORDER BY bilhoes_usd DESC;

-- ---------- Paises ----------
CREATE TABLE dim_pais (
  co_pais  CHAR(3) PRIMARY KEY,
  iso3     CHAR(3),
  nome     VARCHAR(60) NOT NULL
);

LOAD DATA LOCAL INFILE 'CAMINHO/PAIS.csv'
INTO TABLE dim_pais
CHARACTER SET latin1
FIELDS TERMINATED BY ';' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(co_pais, @iso_n, iso3, nome, @ing, @esp);

-- ---------- Produtos (SH4) ----------
-- O arquivo tem uma linha por SH6; carregamos em staging e reduzimos a uma linha por SH4.
CREATE TABLE stg_sh (
  co_sh4  CHAR(4),
  no_sh4  VARCHAR(500),
  co_sh2  CHAR(2),
  no_sh2  VARCHAR(500)
);

LOAD DATA LOCAL INFILE 'CAMINHO/NCM_SH.csv'
INTO TABLE stg_sh
CHARACTER SET latin1
FIELDS TERMINATED BY ';' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(@a, @b, @c, @d, co_sh4, no_sh4, @e, @f, co_sh2, no_sh2, @g, @h, @i, @j, @k, @l);

CREATE TABLE dim_sh4 (
  sh4       CHAR(4) PRIMARY KEY,
  nome      VARCHAR(500) NOT NULL,
  sh2       CHAR(2),
  nome_sh2  VARCHAR(500)
);

INSERT INTO dim_sh4
SELECT co_sh4, MAX(no_sh4), MAX(co_sh2), MAX(no_sh2)
FROM stg_sh
GROUP BY co_sh4;

-- ---------- View: apenas exportacoes originadas nos 27 estados ----------
CREATE VIEW v_exp_estados AS
SELECT f.ano, f.mes, f.sh4, f.co_pais, f.uf,
       u.nome AS uf_nome, u.regiao,
       f.kg_liquido, f.vl_fob
FROM fato_exp f
JOIN dim_uf u ON u.sigla = f.uf;

-- Conferencias: 281 paises, 1274 SH4 e total das exportacoes dos estados
SELECT COUNT(*) AS paises FROM dim_pais;
SELECT COUNT(*) AS sh4 FROM dim_sh4;
SELECT ROUND(SUM(vl_fob)/1e9, 1) AS bilhoes_usd FROM v_exp_estados;
