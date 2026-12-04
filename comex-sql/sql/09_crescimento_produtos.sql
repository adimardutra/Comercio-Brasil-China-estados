-- 09_crescimento_produtos.sql
-- Pergunta 3: quais produtos mais cresceram (2019 vs 2025)?
-- Base 2019 e nao 2020 porque 2020 foi o ano de queda da pandemia e inflaria os percentuais.
-- Filtro: so produtos com mais de US$ 1 bi em 2025, para nao listar itens pequenos com percentuais enormes.
-- Tecnicas: LAG() OVER (PARTITION BY sh4 ORDER BY ano).
-- Valores em dolares correntes, sem descontar inflacao.

USE comex;

WITH t AS (
  SELECT sh4, ano, SUM(vl_fob) AS v
  FROM fato_exp
  WHERE ano IN (2019, 2025)
  GROUP BY sh4, ano
),
c AS (
  SELECT sh4, ano, v,
         LAG(v) OVER (PARTITION BY sh4 ORDER BY ano) AS v_ant
  FROM t
)
SELECT LEFT(d.nome, 45) AS produto,
       ROUND(c.v_ant / 1e9, 2) AS bi_2019,
       ROUND(c.v / 1e9, 2)     AS bi_2025,
       ROUND(100 * (c.v / c.v_ant - 1)) AS cresc_pct
FROM c
JOIN dim_sh4 d ON d.sh4 = c.sh4
WHERE c.ano = 2025 AND c.v_ant IS NOT NULL AND c.v >= 1e9
ORDER BY cresc_pct DESC;
