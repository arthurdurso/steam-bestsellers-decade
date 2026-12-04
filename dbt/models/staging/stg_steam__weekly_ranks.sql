WITH exploded AS (
  SELECT
    to_date(timestamp_seconds(response.start_date)) AS week_start,
    explode(response.ranks) AS r
  FROM {{ ref('bronze_top_sellers') }} AS response
)

SELECT
    r.appid,
    r.item.name as game_name,
    r.rank,
    week_start,
    r.last_week_rank,
    r.consecutive_weeks
FROM exploded
