{{ config(materialized='streaming_table') }}

-- Uma linha por arquivo (= uma semana), exatamente como veio da API.
-- STREAM + read_files = Auto Loader: cada atualização lê só os arquivos novos do Volume.
SELECT
  *,
  _metadata.file_path AS _source_file,
  current_timestamp() AS _ingested_at
FROM STREAM read_files(
  '/Volumes/steam/bronze/raw/top_sellers/',
  format => 'json'
)
