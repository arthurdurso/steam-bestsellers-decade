-- Pergunta 6 (modelos de negócio): uma linha por ano, com o espaço dos itens gratuitos no ranking.
-- Limitação: is_free é o status ATUAL. Um jogo que virou gratuito depois (ex.: PUBG, em 2022)
-- conta como gratuito também nos anos em que era pago.

WITH ranks AS (
  SELECT
    year(ranks.week_start) AS year,
    ranks.appid,
    ranks.rank,
    apps.is_free
  FROM {{ ref('fct_weekly_rank') }} AS ranks
  LEFT JOIN {{ ref('dim_app') }} AS apps
    ON ranks.appid = apps.appid
)

SELECT
  year,
  count(*) AS total_slots,
  count_if(is_free) AS free_slots,
  count_if(is_free) / count(*) AS share_free_slots,
  count_if(is_free AND rank <= 10) / count_if(rank <= 10) AS share_free_top10_slots,
  count(DISTINCT CASE WHEN is_free THEN appid END) AS n_free_apps
FROM ranks
GROUP BY year
