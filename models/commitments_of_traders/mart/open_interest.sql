{# 建玉の合計は、対象の銘柄が最も多い legacy の報告から取る。legacy に無い銘柄と基準日だけ、financial の報告で補う #}
{% set columns %}
    report_date,
    contract_code,
    contract_name,
    instruments,
    open_interest,
    open_interest_change,
    trader_count,
    long_trader_count,
    short_trader_count,
    largest_4_gross_long_percent,
    largest_4_gross_short_percent,
    largest_8_gross_long_percent,
    largest_8_gross_short_percent,
    largest_4_net_long_percent,
    largest_4_net_short_percent,
    largest_8_net_long_percent,
    largest_8_net_short_percent,
    published_at
{% endset %}
select {{ columns }}
from {{ ref('stg_legacy') }}
union all
select {{ columns }}
from {{ ref('stg_financial') }}
anti join {{ ref('stg_legacy') }} using (report_date, contract_code, instruments)
order by contract_code, instruments, report_date
