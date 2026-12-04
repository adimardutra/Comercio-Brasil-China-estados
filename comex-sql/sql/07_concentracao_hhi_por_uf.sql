-- 07_concentracao_hhi_por_uf.sql
-- Pergunta 2: quao concentrada e a pauta exportadora de cada estado?
-- Indice HHI = soma dos quadrados da participacao de cada produto (SH4), de 0 a 10.000.
-- Regra pratica: abaixo de 1.500 diversificada; acima de 2.500 muito concentrada.
-- Tecnicas: duas CTEs encadeadas, window function SUM(v) OVER (PARTITION BY uf, ano).
-- Cuidado: em estados que exportam pouco, um unico embarque grande mexe muito no indice.

USE comex;

WITH p AS (
  SELECT uf_nome, ano, sh4, SUM(vl_fob) AS v
  FROM v_exp_estados
  WHERE ano IN (2015, 2025)
  GROUP BY uf_nome, ano, sh4
),
s AS (
  SELECT uf_nome, ano, sh4,
         v / SUM(v) OVER (PARTITION BY uf_nome, ano) AS share
  FROM p
)
SELECT uf_nome,
       ROUND(10000 * SUM(CASE WHEN ano = 2015 THEN share * share END)) AS hhi_2015,
       ROUND(10000 * SUM(CASE WHEN ano = 2025 THEN share * share END)) AS hhi_2025
FROM s
GROUP BY uf_nome
ORDER BY hhi_2025 DESC;
