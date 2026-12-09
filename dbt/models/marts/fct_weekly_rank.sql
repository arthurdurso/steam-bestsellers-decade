-- Uma linha por semana × posição do ranking (top 100 por receita, EUA).
-- Só chaves e medidas: os atributos da semana (ano, promoção) estão na dim_week,
-- e os do item (nome, tipo, lançamento) estão na dim_app.

SELECT
  week_start,
  rank,
  appid,
  last_week_rank,
  consecutive_weeks
FROM {{ ref('stg_steam__weekly_ranks') }}
