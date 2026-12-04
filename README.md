# Exportações brasileiras 2015 a 2025: análise em SQL (Comex Stat)

Projeto de portfólio em **MySQL** sobre as exportações do Brasil entre 2015 e 2025, a partir dos dados abertos do Comex Stat (MDIC). O foco é mostrar a construção de um pequeno banco analítico e o uso de SQL intermediário e avançado (CTEs, window functions, pivôs com `CASE`, views e joins) para responder perguntas de comércio exterior.

## Perguntas respondidas

1. Quanto cada estado depende da China como destino das exportações, e isso mudou desde 2015?
2. Quão concentrada é a pauta exportadora de cada estado (índice HHI)?
3. Quais produtos mais cresceram entre 2019 e 2025, e o crescimento veio de volume ou de preço?
4. Quais países entraram e saíram do top 10 de destinos?

## Dados

| Arquivo | Conteúdo |
|---|---|
| `EXP_2015.csv` a `EXP_2025.csv` | Exportações por NCM (8 dígitos), país, UF do produto, mês, peso e valor FOB. Cerca de 15 milhões de linhas no total |
| `PAIS.csv` | Código e nome dos países |
| `NCM_SH.csv` | Nomes dos produtos por SH2, SH4 e SH6 |

Fonte: Comex Stat, Ministério do Desenvolvimento, Indústria, Comércio e Serviços (MDIC), seção de dados abertos. `https://www.gov.br/mdic/pt-br/assuntos/comercio-exterior/estatisticas/base-de-dados-bruta`

Os CSVs **não estão no repositório** (são grandes e públicos). Baixe-os e ajuste o caminho nos scripts.

## Modelo de dados

```
stg_exp (bruto, NCM 8 dígitos, ~15 mi linhas)
   |  agregação por ano, mês, SH4, país e UF
   v
fato_exp (~6 mi linhas) ---- dim_pais (281 países)
   |                    \--- dim_sh4  (1.274 produtos)
   |  JOIN com dim_uf (27 estados)
   v
v_exp_estados (view: só exportações originadas em estados)
```

Decisões de modelagem:

- **Staging separada da tabela de fatos:** a carga bruta preserva os dados originais, e a agregação para SH4 reduz o volume e acelera as consultas.
- **Códigos como texto:** `CHAR` para NCM, SH4, país e mês, para não perder zeros à esquerda (`0202`, `097`).
- **View só com estados:** a coluna de UF traz também categorias que não são estados (`ND` não declarada, `RE` reexportação, `MN` mercadoria nacionalizada, `CB` consumo de bordo, `ZN`). Somam cerca de US$ 36 bi em 11 anos (1,3% do total) e ficam de fora das análises por estado.

## Como reproduzir

1. Instale o MySQL Server 8 e o MySQL Workbench.
2. Habilite a carga de arquivos locais: `SET GLOBAL local_infile = 1;` e, no Workbench, em *Edit Connection > Advanced > Others*, adicione `OPT_LOCAL_INFILE=1`.
3. Baixe os arquivos da tabela acima e coloque numa pasta `dados/`.
4. Substitua `CAMINHO` pelo caminho da pasta nos scripts `01` e `03` (use barras normais `/`).
5. Rode os scripts em ordem:

| Script | O que faz |
|---|---|
| `01_carga_bruta.sql` | Cria o banco, a staging e carrega os 11 arquivos |
| `02_fato_exp.sql` | Agrega para SH4 e cria a tabela de fatos |
| `03_dimensoes_e_view.sql` | Cria as dimensões e a view de estados |
| `04_china_por_uf.sql` | Dependência da China por estado |
| `05_top_destinos_2025.sql` | Principais destinos em 2025 |
| `06_mudancas_top10.sql` | Quem entrou e saiu do top 10 |
| `07_concentracao_hhi_por_uf.sql` | Concentração da pauta (HHI) |
| `08_produtos_para_china_por_uf.sql` | Principais produtos vendidos à China por estado |
| `09_crescimento_produtos.sql` | Crescimento de produtos, 2019 a 2025 |
| `10_volume_vs_preco.sql` | Separação entre efeito volume e efeito preço |

Conferência da carga: as exportações somam US$ 186,8 bi em 2015 e US$ 348,3 bi em 2025, e os totais anuais são idênticos na staging e na tabela de fatos.

## Principais achados

### 1. A China é o principal destino e ganhou peso em quase todo o país

Em 2025, a China respondeu por **28,7%** das exportações brasileiras (US$ 99,9 bi), quase três vezes o valor dos Estados Unidos (US$ 37,7 bi, 10,8%). Entre 2015 e 2025 a participação da China cresceu em **19 dos 27 estados**, caiu em 6 e ficou estável em 2.

| Estado | China em 2015 | China em 2025 |
|---|---|---|
| Piauí | 53,8% | 72,5% |
| Tocantins | 39,0% | 55,6% |
| Pará | 23,5% | 45,4% |
| Rio de Janeiro | 26,3% | 37,5% |
| Rondônia | 3,2% | 33,0% |
| Roraima | 0,2% | 26,8% |

Percentual alto com base pequena engana: o Piauí exporta cerca de US$ 1,2 bi no total. Em dólares, os maiores volumes vendidos à China saem do Rio de Janeiro, Minas Gerais, Mato Grosso, Pará e São Paulo.

### 2. A dependência da China é, na prática, dependência de um ou dois produtos

Soja é o principal produto vendido à China em **13 dos 27 estados**. Minério de ferro e petróleo lideram em outros cinco (MG, PA, ES, RJ, SP).

| Estado | Principal produto vendido à China (2025) | US$ milhões |
|---|---|---|
| Rio de Janeiro | Óleos brutos de petróleo | 17.324 |
| Minas Gerais | Minério de ferro | 9.873 |
| Mato Grosso | Soja | 8.920 |
| Pará | Minério de ferro | 8.380 |
| Piauí | Soja | 829 |

No Rio de Janeiro, o petróleo é quase tudo o que o estado vende à China. No Piauí, a soja também é a grande maioria. São Paulo é o único grande estado sem produto dominante (petróleo, carne bovina e soja com valores próximos).

### 3. Concentração da pauta (HHI, 2025)

| Mais concentrados | HHI | Mais diversificados | HHI |
|---|---|---|---|
| Piauí | 6.877 | São Paulo | 324 |
| Rio de Janeiro | 6.322 | Rio Grande do Sul | 580 |
| Alagoas | 5.510 | Santa Catarina | 608 |
| Sergipe | 4.770 | Paraná | 747 |

O Rio de Janeiro ficou mais concentrado (4.054 em 2015) e Roraima e Acre diversificaram bastante (de 6.017 para 1.962 e de 4.988 para 1.418). Em estados que exportam pouco, o índice é instável.

### 4. Quem entrou e saiu do top 10 de destinos (2015 para 2025)

- **Entraram:** Espanha (14º para 5º), Singapura (35º para 7º) e Canadá (22º para 8º).
- **Saíram:** Alemanha (5º para 11º), Japão (6º para 12º) e Itália (10º para 14º).
- **Mantiveram o topo:** China, Estados Unidos, Argentina e Países Baixos ficaram nas posições 1 a 4. As vendas para a China cresceram 184% (US$ 35,2 bi para 99,9 bi), contra 57% para os Estados Unidos.

### 5. Crescimento de produtos, 2019 a 2025

Entre os produtos que passaram de US$ 1 bi em 2025, os maiores crescimentos percentuais são agropecuários: café (+225%), bovinos vivos (+195%), açúcar (+172%) e carne bovina congelada (+156%). Em dólares, os maiores ganhos absolutos foram petróleo bruto (+US$ 20,3 bi), soja (+17,5), café (+10,3), açúcar (+8,9) e carne bovina congelada (+8,8).

### 6. Volume ou preço?

Das 35 linhas analisadas, **19 cresceram principalmente por volume**, 13 por preço e 3 ficaram empatadas. Os grandes produtos em dólares (soja, petróleo, minério de ferro, carne bovina, açúcar, algodão) cresceram sobretudo em quantidade. O café é o caso típico de preço: o volume subiu 2% e o valor por quilo mais que triplicou. Ouro, extratos de café, cobre, óleo de soja e sumos de frutas também foram puxados por preço.

## Técnicas de SQL utilizadas

CTEs (inclusive encadeadas), window functions (`ROW_NUMBER`, `RANK`, `LAG`, `SUM() OVER`), pivô com `MAX(CASE WHEN ...)`, `LEFT JOIN ... IS NULL` para auditoria de qualidade, views, agregação com `GROUP BY` e `HAVING`, carga em massa com `LOAD DATA` e tratamento de codificação (Latin-1) e quebras de linha.

## Limitações

- Valores em **dólares correntes**, sem descontar inflação. Isso exagera o crescimento de todos os produtos, mas não altera os rankings.
- A UF é a do **produto**, não necessariamente a de embarque.
- O país de destino registrado nem sempre é o consumidor final (Países Baixos e Singapura funcionam como polos de redistribuição).
- O "preço" é valor por quilo e mistura efeitos de qualidade e composição. Em bens industriais (tratores, veículos), o peso é uma medida ruim de volume.
- Só exportações. Importações ficaram fora do escopo.

## Próximos passos

- Conectar o Power BI ao banco e montar um painel com as análises.
- Deflacionar os valores para comparar em termos reais.
- Incluir importações e analisar a balança comercial por estado.

## Autor

Adimar Dutra. `[www.linkedin.com/in/adimar-dutra]` | `[https://github.com/adimardutra]`
