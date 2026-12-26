-- 配布元の更新が止まったら気づけるようにする
{{ config(severity='warn') }}
select 'legacy_positions' as table_name, max(report_date) as latest from {{ ref('legacy_positions') }} having max(report_date) < current_date - 14
union all
select 'disaggregated_positions' as table_name, max(report_date) as latest from {{ ref('disaggregated_positions') }} having max(report_date) < current_date - 14
union all
select 'financial_positions' as table_name, max(report_date) as latest from {{ ref('financial_positions') }} having max(report_date) < current_date - 14
union all
select 'index_trader_positions' as table_name, max(report_date) as latest from {{ ref('index_trader_positions') }} having max(report_date) < current_date - 14
