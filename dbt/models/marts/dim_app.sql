-- Uma linha por item que já esteve no ranking (jogo, DLC, software ou hardware).
-- Os metadados são os atuais, não os históricos: nome, publishers e tags são os de hoje.

SELECT
  apps.appid,
  coalesce(apps.game_name, '(removed from store)') AS game_name,
  CASE apps.app_type
    WHEN 0 THEN 'game'
    WHEN 4 THEN 'dlc'
    WHEN 6 THEN 'software'
    WHEN 10 THEN 'hardware'
    ELSE 'other'
  END AS app_category,
  apps.is_free,
  apps.is_visible,
  apps.release_date,
  year(apps.release_date) AS release_year,
  array_join(apps.publishers, ', ') AS publishers,
  tags.tag_name AS primary_tag
FROM {{ ref('stg_steam__apps') }} AS apps
LEFT JOIN {{ ref('int_app_tags') }} AS tags
  ON apps.appid = tags.appid
  AND tags.tag_rank = 1
