-- 1 行が 1 つの組み合わせ
select 'legacy_positions' as table_name, count(*) as n from {{ ref('legacy_positions') }} group by report_date, contract_code, instruments, trader_category having count(*) > 1
union all
select 'disaggregated_positions' as table_name, count(*) as n from {{ ref('disaggregated_positions') }} group by report_date, contract_code, instruments, trader_category having count(*) > 1
union all
select 'financial_positions' as table_name, count(*) as n from {{ ref('financial_positions') }} group by report_date, contract_code, instruments, trader_category having count(*) > 1
union all
select 'index_trader_positions' as table_name, count(*) as n from {{ ref('index_trader_positions') }} group by report_date, contract_code, instruments, trader_category having count(*) > 1
union all
select 'open_interest' as table_name, count(*) as n from {{ ref('open_interest') }} group by report_date, contract_code, instruments having count(*) > 1
union all
select 'contracts' as table_name, count(*) as n from {{ ref('contracts') }} group by contract_code having count(*) > 1
