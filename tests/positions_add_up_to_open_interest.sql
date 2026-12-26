-- 買いと売りは、どちらもスプレッドを足すと建玉の合計になる。
-- 元の値は区分ごとに四捨五入されているので、区分 1 つにつき 1 枚までの差は通す
select 'legacy_positions' as table_name, report_date, contract_code, instruments
from {{ ref('legacy_positions') }}
group by report_date, contract_code, instruments
having abs(sum(long_contracts + coalesce(spreading_contracts, 0)) - any_value(open_interest)) > count(*)
    or abs(sum(short_contracts + coalesce(spreading_contracts, 0)) - any_value(open_interest)) > count(*)
union all
select 'disaggregated_positions' as table_name, report_date, contract_code, instruments
from {{ ref('disaggregated_positions') }}
group by report_date, contract_code, instruments
having abs(sum(long_contracts + coalesce(spreading_contracts, 0)) - any_value(open_interest)) > count(*)
    or abs(sum(short_contracts + coalesce(spreading_contracts, 0)) - any_value(open_interest)) > count(*)
union all
select 'financial_positions' as table_name, report_date, contract_code, instruments
from {{ ref('financial_positions') }}
group by report_date, contract_code, instruments
having abs(sum(long_contracts + coalesce(spreading_contracts, 0)) - any_value(open_interest)) > count(*)
    or abs(sum(short_contracts + coalesce(spreading_contracts, 0)) - any_value(open_interest)) > count(*)
union all
select 'index_trader_positions' as table_name, report_date, contract_code, instruments
from {{ ref('index_trader_positions') }}
group by report_date, contract_code, instruments
having abs(sum(long_contracts + coalesce(spreading_contracts, 0)) - any_value(open_interest)) > count(*)
    or abs(sum(short_contracts + coalesce(spreading_contracts, 0)) - any_value(open_interest)) > count(*)
