-- 05_top_destinos_2025.sql
-- Principais destinos das exportacoes brasileiras em 2025, com a participacao de cada pais.
-- Tecnicas: JOIN com dimensao, window function SUM(SUM(...)) OVER () para o total geral sem segunda consulta.
-- Ressalva: o destino registrado nem sempre e o consumidor final (Paises Baixos e Singapura sao polos de redistribuicao).

USE comex;

SELECT p.nome AS pais,
       ROUND(SUM(f.vl_fob)/1e9, 1) AS bilhoes_usd,
       ROUND(100 * SUM(f.vl_fob) / SUM(SUM(f.vl_fob)) OVER (), 1) AS pct_total
FROM fato_exp f
JOIN dim_pais p ON p.co_pais = f.co_pais
WHERE f.ano = 2025
GROUP BY p.nome
ORDER BY bilhoes_usd DESC
LIMIT 10;
