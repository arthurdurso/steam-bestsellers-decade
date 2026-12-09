-- Uma linha por jogo × publisher. Um jogo pode ter mais de um publisher
-- (ex.: co-publicação), e cada um conta para o jogo.

SELECT DISTINCT
  appid,
  trim(publisher_name) AS publisher_name
FROM {{ ref('stg_steam__apps') }}
LATERAL VIEW explode(publishers) AS publisher_name
WHERE trim(publisher_name) <> ''
