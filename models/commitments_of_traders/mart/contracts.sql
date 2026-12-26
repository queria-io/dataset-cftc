{# 名前や取引所は変わることがあるので、最も新しい基準日の行から取る #}
with rows as (
    {% for report in ['legacy', 'disaggregated', 'financial', 'index_trader'] %}
    select
        '{{ report }}' as report, contract_code, report_date, contract_name, exchange_code, exchange_name, commodity_name,
        commodity_subgroup_code, commodity_subgroup_name, commodity_group_name, contract_units
    from {{ ref('stg_' ~ report) }}
    {{ "union all" if not loop.last }}
    {% endfor %}
),

contracts as (
    select
        contract_code,
        {% for column in ['contract_name', 'exchange_code', 'exchange_name', 'commodity_name', 'commodity_subgroup_code',
                          'commodity_subgroup_name', 'commodity_group_name', 'contract_units'] %}
        arg_max({{ column }}, report_date) as {{ column }},
        {% endfor %}
        bool_or(report = 'disaggregated') as has_disaggregated_positions,
        bool_or(report = 'financial') as has_financial_positions,
        bool_or(report = 'index_trader') as has_index_trader_positions,
        min(report_date) as first_report_date,
        max(report_date) as last_report_date
    from rows
    group by contract_code
),

{# 分類の名前が空の銘柄は、分類のコードから補う。1 つのコードに複数の名前があるときは補わない #}
subgroups as (
    select
        commodity_subgroup_code,
        any_value(commodity_subgroup_name) as subgroup_name,
        any_value(commodity_group_name) as group_name
    from contracts
    where commodity_subgroup_code is not null and commodity_subgroup_name is not null
    group by commodity_subgroup_code
    having count(distinct commodity_subgroup_name) = 1
)

select
    contract_code,
    contract_name,
    exchange_code,
    exchange_name,
    commodity_name,
    coalesce(commodity_subgroup_name, subgroup_name) as commodity_subgroup_name,
    coalesce(commodity_group_name, group_name) as commodity_group_name,
    contract_units,
    has_disaggregated_positions,
    has_financial_positions,
    has_index_trader_positions,
    first_report_date,
    last_report_date
from contracts
left join subgroups using (commodity_subgroup_code)
order by contract_code
