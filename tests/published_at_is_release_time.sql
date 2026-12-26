-- 公表の日時は、1 つの日時に 1 つの基準日が対応する。CFTC が過去の行を登録し直すと、日時が公表の時刻を表さなくなるので止める
select 'legacy_positions' as table_name, published_at from {{ ref('legacy_positions') }} where published_at is not null group by published_at having count(distinct report_date) > 1
union all
select 'disaggregated_positions' as table_name, published_at from {{ ref('disaggregated_positions') }} where published_at is not null group by published_at having count(distinct report_date) > 1
union all
select 'financial_positions' as table_name, published_at from {{ ref('financial_positions') }} where published_at is not null group by published_at having count(distinct report_date) > 1
union all
select 'index_trader_positions' as table_name, published_at from {{ ref('index_trader_positions') }} where published_at is not null group by published_at having count(distinct report_date) > 1
