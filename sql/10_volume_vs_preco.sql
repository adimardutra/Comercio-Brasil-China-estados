-- 10_volume_vs_preco.sql
-- O crescimento de cada produto (2019 vs 2025) veio de volume (kg) ou de preco (valor por kg)?
-- (1 + valor_pct) = (1 + volume_pct) * (1 + preco_pct)
-- Limite do metodo: "preco" aqui e valor por quilo em dolares correntes e mistura efeito de mix/qualidade;
-- para bens industriais (tratores, veiculos) o peso e uma medida ruim de volume.

USE comex;

WITH t AS (
  SELECT sh4, ano, SUM(vl_fob) AS v, SUM(kg_liquido) AS kg
  FROM fato_exp
  WHERE ano IN (2019, 2025)
  GROUP BY sh4, ano
),
p AS (
  SELECT sh4,
         MAX(CASE WHEN ano = 2019 THEN v  END) AS v19,
         MAX(CASE WHEN ano = 2025 THEN v  END) AS v25,
         MAX(CASE WHEN ano = 2019 THEN kg END) AS kg19,
         MAX(CASE WHEN ano = 2025 THEN kg END) AS kg25
  FROM t
  GROUP BY sh4
)
SELECT LEFT(d.nome, 40) AS produto,
       ROUND(100 * (v25 / v19 - 1))                   AS valor_pct,
       ROUND(100 * (kg25 / kg19 - 1))                 AS volume_pct,
       ROUND(100 * ((v25 / kg25) / (v19 / kg19) - 1)) AS preco_pct
FROM p
JOIN dim_sh4 d ON d.sh4 = p.sh4
WHERE v25 >= 1e9 AND v19 > 0 AND kg19 > 0 AND kg25 > 0
ORDER BY valor_pct DESC;
