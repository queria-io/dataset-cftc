select
    {{ report_columns() }},
    {{ trader_columns('producer_merchant', [
        'prod_merc_positions_long', 'prod_merc_positions_short', none,
        'change_in_prod_merc_long', 'change_in_prod_merc_short', none,
        'traders_prod_merc_long_all', 'traders_prod_merc_short_all', none
    ]) }},
    {{ trader_columns('swap_dealer', [
        'swap_positions_long_all', 'swap__positions_short_all', 'swap__positions_spread_all',
        'change_in_swap_long_all', 'change_in_swap_short_all', 'change_in_swap_spread_all',
        'traders_swap_long_all', 'traders_swap_short_all', 'traders_swap_spread_all'
    ]) }},
    {{ trader_columns('managed_money', [
        'm_money_positions_long_all', 'm_money_positions_short_all', 'm_money_positions_spread',
        'change_in_m_money_long_all', 'change_in_m_money_short_all', 'change_in_m_money_spread',
        'traders_m_money_long_all', 'traders_m_money_short_all', 'traders_m_money_spread_all'
    ]) }},
    {{ trader_columns('other_reportable', [
        'other_rept_positions_long', 'other_rept_positions_short', 'other_rept_positions_spread',
        'change_in_other_rept_long', 'change_in_other_rept_short', 'change_in_other_rept_spread',
        'traders_other_rept_long_all', 'traders_other_rept_short', 'traders_other_rept_spread'
    ]) }},
    {{ trader_columns('nonreportable', [
        'nonrept_positions_long_all', 'nonrept_positions_short_all', none,
        'change_in_nonrept_long_all', 'change_in_nonrept_short_all', none,
        none, none, none
    ]) }}
from {{ ref('raw_disaggregated') }}
