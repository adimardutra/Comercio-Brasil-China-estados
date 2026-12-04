-- 04_china_por_uf.sql
-- Pergunta 1: quanto cada estado depende da China como destino das exportacoes (2015 vs 2025)?
-- Tecnicas: CTE, SUM(CASE WHEN ...) para separar numerador e denominador, pivo com MAX(CASE WHEN ...).
-- Obs.: co_pais '160' = China (conferir em dim_pais).
-- Leitura: percentual alto com base pequena engana (ex.: Piaui exporta ~US$ 1,2 bi); veja total_2025_bi.

USE comex;

WITH base AS (
  SELECT uf_nome, ano,
         SUM(vl_fob) AS total,
         SUM(CASE WHEN co_pais = '160' THEN vl_fob ELSE 0 END) AS china
  FROM v_exp_estados
  WHERE ano IN (2015, 2025)
  GROUP BY uf_nome, ano
)
SELECT uf_nome,
       ROUND(100 * MAX(CASE WHEN ano = 2015 THEN china / total END), 1) AS pct_china_2015,
       ROUND(100 * MAX(CASE WHEN ano = 2025 THEN china / total END), 1) AS pct_china_2025,
       ROUND(MAX(CASE WHEN ano = 2025 THEN total END) / 1e9, 1)         AS total_2025_bi
FROM base
GROUP BY uf_nome
ORDER BY pct_china_2025 DESC;
