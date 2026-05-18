{% macro convert_to_usd(column_name) %}
{{column_name}} * (select price from {{ref('btcusdmax')}} where to_date(replace(snapped_at, ' UTC', '')) = current_date())
{% endmacro %}  