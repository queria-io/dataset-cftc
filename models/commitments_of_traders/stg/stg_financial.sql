select
    {{ report_columns() }},
    {{ concentration_columns() }},
    {{ trader_columns('dealer', [
        'dealer_positions_long_all', 'dealer_positions_short_all', 'dealer_positions_spread_all',
        'change_in_dealer_long_all', 'change_in_dealer_short_all', 'change_in_dealer_spread_all',
        'traders_dealer_long_all', 'traders_dealer_short_all', 'traders_dealer_spread_all'
    ]) }},
    {{ trader_columns('asset_manager', [
        'asset_mgr_positions_long', 'asset_mgr_positions_short', 'asset_mgr_positions_spread',
        'change_in_asset_mgr_long', 'change_in_asset_mgr_short', 'change_in_asset_mgr_spread',
        'traders_asset_mgr_long_all', 'traders_asset_mgr_short_all', 'traders_asset_mgr_spread'
    ]) }},
    {{ trader_columns('leveraged_funds', [
        'lev_money_positions_long', 'lev_money_positions_short', 'lev_money_positions_spread',
        'change_in_lev_money_long', 'change_in_lev_money_short', 'change_in_lev_money_spread',
        'traders_lev_money_long_all', 'traders_lev_money_short_all', 'traders_lev_money_spread'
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
from {{ ref('raw_financial') }}
