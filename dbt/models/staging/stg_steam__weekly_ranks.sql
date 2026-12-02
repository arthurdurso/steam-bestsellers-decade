WITH exploded AS (
  SELECT
    from_unixtime(response.start_date) AS week_start,
    explode(response.ranks) AS r
  FROM read_files('/Volumes/steam/bronze/raw/top_sellers/', format => 'json')
)

SELECT
    r.appid,
    r.item.name as game_name,
    r.rank,
    week_start,
    r.last_week_rank,
    r.consecutive_weeks
FROM exploded
