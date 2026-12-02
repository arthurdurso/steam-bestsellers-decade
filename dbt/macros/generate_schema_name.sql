{#
  Por padrão, o dbt concatena o schema do profile com o schema do modelo
  (ex.: "silver" + "bronze" = "silver_bronze"). Aqui, quando o modelo define
  um schema, usamos exatamente esse nome (bronze, silver, gold).
#}
{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- if custom_schema_name is none -%}
        {{ target.schema }}
    {%- else -%}
        {{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}
