select
    {{ report_columns(has_subgroup_code=false) }},
    {{ concentration_columns() }},
    {{ trader_columns('noncommercial', [
        'noncomm_positions_long_all', 'noncomm_positions_short_all', 'noncomm_postions_spread_all',
        'change_in_noncomm_long_all', 'change_in_noncomm_short_all', 'change_in_noncomm_spead_all',
        'traders_noncomm_long_all', 'traders_noncomm_short_all', 'traders_noncomm_spread_all'
    ]) }},
    {{ trader_columns('commercial', [
        'comm_positions_long_all', 'comm_positions_short_all', none,
        'change_in_comm_long_all', 'change_in_comm_short_all', none,
        'traders_comm_long_all', 'traders_comm_short_all', none
    ]) }},
    {{ trader_columns('nonreportable', [
        'nonrept_positions_long_all', 'nonrept_positions_short_all', none,
        'change_in_nonrept_long_all', 'change_in_nonrept_short_all', none,
        none, none, none
    ]) }}
from {{ ref('raw_legacy') }}
