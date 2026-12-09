-- Uma linha por jogo × tag, com o nome da tag e a posição dela na lista do jogo.
-- A Steam ordena as tags por relevância: tag_rank = 1 é a tag principal do jogo.

WITH app_tags AS (
  SELECT
    appid,
    posexplode(tag_ids) AS (pos, tag_id)
  FROM {{ ref('stg_steam__apps') }}
)

SELECT
  a.appid,
  a.tag_id,
  t.tag_name,
  a.pos + 1 AS tag_rank
FROM app_tags AS a
LEFT JOIN {{ ref('steam_tags') }} AS t
  ON a.tag_id = t.tag_id
