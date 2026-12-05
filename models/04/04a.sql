{{ config(static_analysis='baseline') }}
with raw as (

    select string_agg(col, '') as col

    from {{ ref('_04') }}

),

get_map_entries as (

    select
        map_from_entries(
            list_filter(
                map_entries(
                    map(
                        range(1, length(col) + 1),
                        string_split(col, '')
                    )
                ),
                lambda x: x.value != '?'
            )
        ) as ins

    from raw

),

calculate_min_ins as (
    select
        ins,
        length(list_distinct(map_values(ins))) as dist_ins,
        coalesce(list_filter(
            range(dist_ins, list_max(map_keys(ins)) + 1),
            lambda m: len(
                list_distinct([(x.key % m, x.value) for x in map_entries(ins)])
            )
            = len(list_distinct([x.key % m for x in map_entries(ins)]))
        )[1], 1) as min_ins_len
    from get_map_entries
)

select sum(min_ins_len) as val
from calculate_min_ins
