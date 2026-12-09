-- Pergunta 3 (gêneros): uma linha por ano × tag.
-- Uma tag conta para um item quando está entre as 5 mais relevantes dele (tag_rank <= 5).
-- Um item tem várias tags, então a soma dos shares de um ano passa de 100%.
-- Tags são as atuais (não as da época).

WITH top_tags AS (
  SELECT appid, tag_id, tag_name
  FROM {{ ref('int_app_tags') }}
  WHERE tag_rank <= 5
),

year_totals AS (
  SELECT
    year(week_start) AS year,
    count(*) AS total_slots
  FROM {{ ref('fct_weekly_rank') }}
  GROUP BY 1
),

yearly AS (
  SELECT
    year(ranks.week_start) AS year,
    top_tags.tag_id,
    top_tags.tag_name,
    count(*) AS slots,
    count(DISTINCT ranks.appid) AS n_apps
  FROM {{ ref('fct_weekly_rank') }} AS ranks
  INNER JOIN top_tags
    ON ranks.appid = top_tags.appid
  GROUP BY 1, 2, 3
)

SELECT
  yearly.year,
  yearly.tag_id,
  yearly.tag_name,
  rank() OVER (PARTITION BY yearly.year ORDER BY yearly.slots DESC) AS tag_rank_in_year,
  yearly.slots,
  yearly.slots / year_totals.total_slots AS share_of_slots,
  yearly.n_apps
FROM yearly
INNER JOIN year_totals
  ON yearly.year = year_totals.year
