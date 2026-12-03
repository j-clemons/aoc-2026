with raw_program as (
    select
        unnest(range(0, len(program) + 1)) as idx,
        unnest(string_split('r' || program, '')) as pgm
    from {{ ref('_02') }}
),

waypoints as (

    select
        unnest(range(0, len('roygbv'))) as idx,
        unnest(string_split('roygbv', '')) as waypoint

),

distances as (
    select
        rp.pgm,
        wp.idx,
        lead(wp.idx) over (order by rp.idx asc) as next_idx,
        ((next_idx - wp.idx - 1 + 6) % 6) + 1 as dist

    from raw_program as rp
    left join waypoints as wp
        on rp.pgm = wp.waypoint
)

select sum(dist) as val

from distances
