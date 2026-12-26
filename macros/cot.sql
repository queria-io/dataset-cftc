{# どの報告にもある列 #}
{% macro report_columns(combined_column=true, has_subgroup_code=true) %}
    report_date_as_yyyy_mm_dd::timestamp::date as report_date,
    {% if combined_column %}
    case futonly_or_combined when 'FutOnly' then 'futures_only' when 'Combined' then 'futures_and_options' end as instruments,
    {% else %}
    'futures_and_options' as instruments,
    {% endif %}
    trim(cftc_contract_market_code) as contract_code,
    {{ squeeze('contract_market_name') }} as contract_name,
    {# 「銘柄 - 取引所」の形で届く。銘柄の名前にも「 - 」が入ることがあるので、最後の区切りで分ける #}
    nullif(trim(regexp_extract(market_and_exchange_names, '^.* - (.*)$', 1)), '') as exchange_name,
    trim(cftc_market_code) as exchange_code,
    {{ squeeze('commodity_name') }} as commodity_name,
    {{ squeeze('commodity_subgroup_name') }} as commodity_subgroup_name,
    {{ squeeze('commodity_group_name') }} as commodity_group_name,
    {{ 'cftc_subgroup_code' if has_subgroup_code else 'null' }}::varchar as commodity_subgroup_code,
    {{ squeeze('contract_units') }} as contract_units,
    open_interest_all::bigint as open_interest,
    {# CFTC の API に行が登録された時刻。2022-09-06 までの分は、まとめてか後から手で登録されていて、公表の日時を表さない #}
    case when report_date_as_yyyy_mm_dd::timestamp >= '2022-09-13' then ":created_at"::timestamptz end as published_at
{% endmacro %}

{% macro squeeze(column) %}nullif(trim(regexp_replace({{ column }}, '\s+', ' ', 'g')), ''){% endmacro %}

{# 取引者の区分 1 つ分の列。元の列名は報告ごとに付け方が違うので、すべて書く #}
{% macro trader_columns(category, columns) %}
    {% for name in ['long', 'short', 'spreading', 'long_change', 'short_change', 'spreading_change', 'long_traders', 'short_traders', 'spreading_traders'] %}
    {{ columns[loop.index0] or 'null' }}::bigint as {{ category }}_{{ name }}{{ "," if not loop.last }}
    {% endfor %}
{% endmacro %}

{# 上位 4 者・8 者の割合と、報告義務のある取引者の数 #}
{% macro concentration_columns() %}
    change_in_open_interest_all::bigint as open_interest_change,
    traders_tot_all::bigint as trader_count,
    traders_tot_rept_long_all::bigint as long_trader_count,
    traders_tot_rept_short_all::bigint as short_trader_count,
    conc_gross_le_4_tdr_long::double as largest_4_gross_long_percent,
    conc_gross_le_4_tdr_short::double as largest_4_gross_short_percent,
    conc_gross_le_8_tdr_long::double as largest_8_gross_long_percent,
    conc_gross_le_8_tdr_short::double as largest_8_gross_short_percent,
    conc_net_le_4_tdr_long_all::double as largest_4_net_long_percent,
    conc_net_le_4_tdr_short_all::double as largest_4_net_short_percent,
    conc_net_le_8_tdr_long_all::double as largest_8_net_long_percent,
    conc_net_le_8_tdr_short_all::double as largest_8_net_short_percent
{% endmacro %}

{# 区分ごとの列を縦に並べ、1 行を 1 つの区分にする #}
{% macro positions(model, categories) %}
{% for category in categories %}
select
    report_date,
    contract_code,
    contract_name,
    instruments,
    '{{ category }}' as trader_category,
    {{ category }}_long as long_contracts,
    {{ category }}_short as short_contracts,
    {{ category }}_spreading as spreading_contracts,
    {{ category }}_long - {{ category }}_short as net_contracts,
    {{ category }}_long_change as long_contracts_change,
    {{ category }}_short_change as short_contracts_change,
    {{ category }}_spreading_change as spreading_contracts_change,
    {{ category }}_long_traders as long_trader_count,
    {{ category }}_short_traders as short_trader_count,
    {{ category }}_spreading_traders as spreading_trader_count,
    open_interest,
    published_at
from {{ model }}
{{ "union all" if not loop.last }}
{% endfor %}
order by contract_code, instruments, trader_category, report_date
{% endmacro %}
