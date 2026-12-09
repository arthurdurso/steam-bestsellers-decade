-- Pergunta 1 (longevidade): uma linha por item que já esteve no top 100.
-- Quantas semanas ficou, qual a maior sequência sem sair, e quantas semanas em 1º lugar.

WITH ranks AS (
  SELECT
    ranks.appid,
    ranks.week_start,
    ranks.rank,
    weeks.week_index
  FROM {{ ref('fct_weekly_rank') }} AS ranks
  INNER JOIN {{ ref('dim_week') }} AS weeks
    ON ranks.week_start = weeks.week_start
),

-- Gaps and islands: semanas seguidas do mesmo item têm a mesma diferença
-- entre o índice da semana e a ordem da aparição.
streaks AS (
  SELECT
    appid,
    week_index - row_number() OVER (PARTITION BY appid ORDER BY week_index) AS streak_id
  FROM ranks
),

longest_streak AS (
  SELECT
    appid,
    max(streak_weeks) AS longest_streak_weeks
  FROM (
    SELECT appid, streak_id, count(*) AS streak_weeks
    FROM streaks
    GROUP BY appid, streak_id
  )
  GROUP BY appid
),

totals AS (
  SELECT
    appid,
    count(*) AS weeks_in_top100,
    count_if(rank <= 10) AS weeks_in_top10,
    count_if(rank = 1) AS weeks_at_rank_1,
    min(rank) AS best_rank,
    min(week_start) AS first_week,
    max(week_start) AS last_week
  FROM ranks
  GROUP BY appid
)

SELECT
  totals.appid,
  apps.game_name,
  apps.app_category,
  apps.is_free,
  apps.release_date,
  totals.weeks_in_top100,
  totals.weeks_in_top10,
  totals.weeks_at_rank_1,
  totals.best_rank,
  longest_streak.longest_streak_weeks,
  totals.first_week,
  totals.last_week
FROM totals
INNER JOIN longest_streak
  ON totals.appid = longest_streak.appid
LEFT JOIN {{ ref('dim_app') }} AS apps
  ON totals.appid = apps.appid
