-- Pergunta 4 (lançamentos): uma linha por ano de lançamento × semana desde o lançamento (0 a 52).
-- Coorte: jogos (app_category = 'game') lançados desde a primeira semana coletada que entraram no top 100
-- nas 4 primeiras semanas após o lançamento, e que já completaram 52 semanas de vida.
-- Semana 0 = a semana do ranking (terça a segunda) que contém a data de lançamento.

WITH ranks AS (
  SELECT * FROM {{ ref('fct_weekly_rank') }}
),

releases AS (
  SELECT
    appid,
    release_date,
    year(release_date) AS release_year,
    -- Terça-feira em que começa a semana do lançamento (dayofweek: domingo = 1, terça = 3).
    date_sub(release_date, (dayofweek(release_date) + 4) % 7) AS release_week_start
  FROM {{ ref('dim_app') }}
  WHERE app_category = 'game'
    -- Só lançamentos dentro do período coletado (a partir da primeira semana).
    AND release_date >= (SELECT min(week_start) FROM {{ ref('dim_week') }})
),

app_weeks AS (
  SELECT
    releases.appid,
    releases.release_year,
    datediff(ranks.week_start, releases.release_week_start) DIV 7 AS weeks_since_release,
    ranks.rank
  FROM ranks
  INNER JOIN releases
    ON ranks.appid = releases.appid
),

cohort AS (
  SELECT DISTINCT appid, release_year
  FROM app_weeks
  WHERE weeks_since_release BETWEEN 0 AND 3
),

-- Só entram jogos com 52 semanas completas dentro do período coletado.
eligible AS (
  SELECT cohort.appid, cohort.release_year
  FROM cohort
  INNER JOIN releases
    ON cohort.appid = releases.appid
  WHERE date_add(releases.release_week_start, 52 * 7) <= (SELECT max(week_start) FROM ranks)
),

-- Uma linha por jogo × semana 0..52, com a posição (nula quando fora do top 100).
curve AS (
  SELECT
    eligible.appid,
    eligible.release_year,
    week_offsets.weeks_since_release,
    app_weeks.rank
  FROM eligible
  CROSS JOIN (SELECT explode(sequence(0, 52)) AS weeks_since_release) AS week_offsets
  LEFT JOIN app_weeks
    ON eligible.appid = app_weeks.appid
    AND week_offsets.weeks_since_release = app_weeks.weeks_since_release
)

SELECT
  release_year,
  weeks_since_release,
  count(*) AS n_games,
  count(rank) AS n_in_top100,
  count(rank) / count(*) AS pct_in_top100,
  median(rank) AS median_rank
FROM curve
GROUP BY release_year, weeks_since_release
