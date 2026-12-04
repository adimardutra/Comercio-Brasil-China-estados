-- 08_produtos_para_china_por_uf.sql
-- O que explica a dependencia da China: os 3 principais produtos que cada estado vende para a China em 2025.
-- Tecnicas: ROW_NUMBER() OVER (PARTITION BY uf ORDER BY valor DESC), JOIN com dim_sh4 para os nomes.
-- Resultado: 27 estados x 3 produtos = 81 linhas.

USE comex;

WITH prod AS (
  SELECT uf_nome, sh4, SUM(vl_fob) AS valor
  FROM v_exp_estados
  WHERE ano = 2025 AND co_pais = '160'
  GROUP BY uf_nome, sh4
),
ranq AS (
  SELECT uf_nome, sh4, valor,
         ROW_NUMBER() OVER (PARTITION BY uf_nome ORDER BY valor DESC) AS pos
  FROM prod
)
SELECT r.uf_nome, r.pos, LEFT(d.nome, 45) AS produto, ROUND(r.valor / 1e6) AS milhoes_usd
FROM ranq r
JOIN dim_sh4 d ON d.sh4 = r.sh4
WHERE r.pos <= 3
ORDER BY r.uf_nome, r.pos;
