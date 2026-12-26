select
    {{ report_columns(combined_column=false, has_subgroup_code=false) }},
    {{ trader_columns('noncommercial', [
        'ncomm_postions_long_all_nocit', 'ncomm_postions_short_all_nocit', 'ncomm_postions_spread_all_nocit',
        'change_noncomm_long_all_nocit', 'change_noncomm_short_all_nocit', 'change_noncomm_spead_all_nocit',
        'traders_noncomm_long_all_nocit', 'traders_noncomm_short_all_nocit', 'traders_noncomm_spread_all_nocit'
    ]) }},
    {{ trader_columns('commercial', [
        'comm_positions_long_all_nocit', 'comm_positions_short_all_nocit', none,
        'change_comm_long_all_nocit', 'change_comm_short_all_nocit', none,
        'traders_comm_long_all_nocit', 'traders_comm_short_all_nocit', none
    ]) }},
    {{ trader_columns('index_trader', [
        'cit_positions_long_all', 'cit_positions_short_all', none,
        'change_cit_long_all', 'change_cit_short_all', none,
        'traders_cit_long_all', 'traders_cit_short_all', none
    ]) }},
    {{ trader_columns('nonreportable', [
        'nonrept_positions_long_all', 'nonrept_positions_short_all', none,
        'change_nonrept_long_all', 'change_nonrept_short_all', none,
        none, none, none
    ]) }}
from {{ ref('raw_index_trader') }}
