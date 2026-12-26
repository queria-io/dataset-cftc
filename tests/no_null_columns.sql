-- 知らない値や読めない日付が届いたら、空のまま公開せずに止める
select 'legacy_positions' as table_name, count(*) as n from {{ ref('legacy_positions') }} where report_date is null or contract_code is null or contract_name is null or instruments is null or long_contracts is null or short_contracts is null or open_interest is null having count(*) > 0
union all
select 'disaggregated_positions' as table_name, count(*) as n from {{ ref('disaggregated_positions') }} where report_date is null or contract_code is null or contract_name is null or instruments is null or long_contracts is null or short_contracts is null or open_interest is null having count(*) > 0
union all
select 'financial_positions' as table_name, count(*) as n from {{ ref('financial_positions') }} where report_date is null or contract_code is null or contract_name is null or instruments is null or long_contracts is null or short_contracts is null or open_interest is null having count(*) > 0
union all
select 'index_trader_positions' as table_name, count(*) as n from {{ ref('index_trader_positions') }} where report_date is null or contract_code is null or contract_name is null or instruments is null or long_contracts is null or short_contracts is null or open_interest is null having count(*) > 0
