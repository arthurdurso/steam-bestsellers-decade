-- Pergunta 5 (promoções sazonais): uma linha por semana, com indicadores para comparar
-- semanas de promoção com semanas normais.
--   n_new_entries: itens que não estavam no top 100 na semana anterior (variedade).
--   pct_catalog_slots: posições ocupadas por itens lançados há mais de 1 ano (jogos antigos).
-- A primeira semana coletada não tem semana anterior, então n_new_entries fica nulo nela.

WITH ranks AS (
  SELECT
    ranks.week_start,
    ranks.appid,
    weeks.sale_name,
    weeks.is_sale_week,
    apps.release_date,
    weeks.week_index
  FROM {{ ref('fct_weekly_rank') }} AS ranks
  INNER JOIN {{ ref('dim_week') }} AS weeks
    ON ranks.week_start = weeks.week_start
  LEFT JOIN {{ ref('dim_app') }} AS apps
    ON ranks.appid = apps.appid
),

flagged AS (
  SELECT
    *,
    -- Novo na semana: a aparição anterior do item não foi na semana imediatamente anterior.
    coalesce(
      lag(week_index) OVER (PARTITION BY appid ORDER BY week_index) <> week_index - 1,
      true
    ) AS is_new_entry,
    release_date < date_sub(week_start, 365) AS is_catalog_title
  FROM ranks
)

SELECT
  week_start,
  sale_name,
  is_sale_week,
  CASE WHEN week_index > 0 THEN count_if(is_new_entry) END AS n_new_entries,
  count_if(is_catalog_title) / count(release_date) AS pct_catalog_slots,
  median(datediff(week_start, release_date) / 365.25) AS median_years_since_release
FROM flagged
GROUP BY week_start, week_index, sale_name, is_sale_week
