-- Pergunta 2 (publishers): uma linha por ano × publisher.
-- "slots" = posições ocupadas no ranking (cada semana tem 100). Um jogo co-publicado
-- conta para cada publisher, então a soma dos shares de um ano pode passar de 100%.
-- Publishers são os atuais (não os da época).

WITH slots AS (
  SELECT
    year(ranks.week_start) AS year,
    ranks.appid,
    ranks.rank,
    publishers.publisher_name
  FROM {{ ref('fct_weekly_rank') }} AS ranks
  INNER JOIN {{ ref('int_app_publishers') }} AS publishers
    ON ranks.appid = publishers.appid
),

year_totals AS (
  SELECT
    year(week_start) AS year,
    count(DISTINCT week_start) AS weeks_in_year,
    count(*) AS total_slots
  FROM {{ ref('fct_weekly_rank') }}
  GROUP BY 1
),

yearly AS (
  SELECT
    year,
    publisher_name,
    count(*) AS slots,
    count_if(rank <= 10) AS slots_in_top10,
    count(DISTINCT appid) AS n_apps,
    min(rank) AS best_rank
  FROM slots
  GROUP BY year, publisher_name
)

SELECT
  yearly.year,
  yearly.publisher_name,
  rank() OVER (PARTITION BY yearly.year ORDER BY yearly.slots DESC) AS publisher_rank,
  yearly.slots,
  yearly.slots / year_totals.total_slots AS share_of_slots,
  yearly.slots_in_top10,
  yearly.n_apps,
  yearly.best_rank,
  year_totals.weeks_in_year
FROM yearly
INNER JOIN year_totals
  ON yearly.year = year_totals.year
