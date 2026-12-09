WITH exploded AS (
  SELECT
    to_date(timestamp_seconds(response.start_date)) AS week_start,
    explode(response.ranks) AS r
  FROM {{ ref('bronze_top_sellers') }}
),

ranked AS (
  SELECT
    r.appid,
    -- Jogos removidos da loja vêm com nome vazio: vira nulo, para os testes enxergarem.
    nullif(r.item.name, '') AS game_name,
    coalesce(r.item.visible, false) AS is_visible,
    r.item.type AS app_type,
    coalesce(r.item.is_free, false) AS is_free,
    to_date(timestamp_seconds(r.item.release.steam_release_date)) AS release_date,
    r.item.basic_info.publishers.name AS publishers,
    r.item.tagids AS tag_ids,
    row_number() OVER (PARTITION BY r.appid ORDER BY week_start DESC) AS row_num
  FROM exploded
)

SELECT
    appid,
    game_name,
    is_visible,
    app_type,
    is_free,
    release_date,
    publishers,
    tag_ids
FROM ranked
WHERE row_num = 1
