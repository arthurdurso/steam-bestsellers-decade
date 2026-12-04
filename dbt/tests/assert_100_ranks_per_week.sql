-- Toda semana coletada deve ter exatamente 100 posições.
-- O teste falha se esta query devolver alguma linha (semanas incompletas).
SELECT
  week_start,
  count(*) AS n_ranks
FROM {{ ref('stg_steam__weekly_ranks') }}
GROUP BY week_start
HAVING count(*) <> 100
