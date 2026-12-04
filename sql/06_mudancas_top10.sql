-- 06_mudancas_top10.sql
-- Pergunta 4: quais paises entraram e sairam do top 10 de destinos entre 2015 e 2025?
-- Tecnicas: RANK() OVER (PARTITION BY ano ...), pivo, HAVING e COALESCE na ordenacao.
-- O HAVING mantem quem estava no top 10 em pelo menos um dos anos; quem saiu mostra a posicao de 2025.

USE comex;

WITH tot AS (
  SELECT f.ano, p.nome, SUM(f.vl_fob) AS valor
  FROM fato_exp f
  JOIN dim_pais p ON p.co_pais = f.co_pais
  WHERE f.ano IN (2015, 2025)
  GROUP BY f.ano, p.nome
),
r AS (
  SELECT ano, nome, valor,
         RANK() OVER (PARTITION BY ano ORDER BY valor DESC) AS pos
  FROM tot
)
SELECT nome,
       MAX(CASE WHEN ano = 2015 THEN pos END) AS pos_2015,
       MAX(CASE WHEN ano = 2025 THEN pos END) AS pos_2025,
       ROUND(MAX(CASE WHEN ano = 2015 THEN valor END) / 1e9, 1) AS bi_2015,
       ROUND(MAX(CASE WHEN ano = 2025 THEN valor END) / 1e9, 1) AS bi_2025
FROM r
GROUP BY nome
HAVING pos_2015 <= 10 OR pos_2025 <= 10
ORDER BY COALESCE(pos_2025, 99), pos_2015;
