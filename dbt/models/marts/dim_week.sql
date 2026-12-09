-- Calendário no grão do fato: uma linha por semana do ranking (terça a segunda, UTC).
-- As semanas são geradas por uma spine, e não lidas do fato: se uma semana faltar
-- na ingestão, ela continua existindo aqui, e o teste de relationships acusa o buraco.
-- O intervalo vai da primeira à última semana coletada, então cresce sozinho a cada carga.
-- sale_name: promoção sazonal que cobre pelo menos 4 dos 7 dias da semana. As promoções
-- terminam às 10h (Pacífico) do end_date, por isso o end_date conta como dia exclusivo.

WITH bounds AS (
  SELECT
    min(week_start) AS first_week,
    max(week_start) AS last_week
  FROM {{ ref('stg_steam__weekly_ranks') }}
),

weeks AS (
  SELECT explode(sequence(first_week, last_week, INTERVAL 7 DAYS)) AS week_start
  FROM bounds
),

sales AS (
  SELECT * FROM {{ ref('steam_seasonal_sales') }}
),

weeks_with_sales AS (
  SELECT
    weeks.week_start,
    sales.sale_name,
    datediff(
      least(sales.end_date, date_add(weeks.week_start, 7)),
      greatest(sales.start_date, weeks.week_start)
    ) AS sale_days_in_week
  FROM weeks
  LEFT JOIN sales
    ON datediff(
      least(sales.end_date, date_add(weeks.week_start, 7)),
      greatest(sales.start_date, weeks.week_start)
    ) >= 4
)

SELECT
  week_start,
  date_add(week_start, 6) AS week_end,
  -- Número sequencial da semana (0 = primeira semana coletada). Serve para achar
  -- semanas seguidas ("a semana anterior é week_index - 1").
  row_number() OVER (ORDER BY week_start) - 1 AS week_index,
  year(week_start) AS year,
  quarter(week_start) AS quarter,
  month(week_start) AS month,
  weekofyear(week_start) AS week_of_year,
  sale_name,
  sale_name IS NOT NULL AS is_sale_week,
  coalesce(sale_days_in_week, 0) AS sale_days_in_week
FROM weeks_with_sales
