{{ config(static_analysis='baseline') }}
with recursive raw as (

    select
        string_split(col, '-') as raw_src_dst,
        raw_src_dst[1] as src,
        unnest(string_split(raw_src_dst[2], ',')) as dst
    from {{ ref('_06') }}

),

edges as (

    select distinct
        src,
        dst
    from (

        select 
        src,
        dst
        from raw

        union all
        
        select
        dst as src,
        src as dst

        from raw

    ) as all_edges

),

corners as (

    select 
       src,
        count(*) as ct

    from edges
    group by 1 

    having ct = 2

),

bfs using key (start_node, current_node) as (

    select
        src as start_node,
        src as current_node,
        0 as distance

    from corners

    union

    select
        b.start_node,
        e.dst as current_node,
        b.distance + 1 as distance

    from bfs b
    join edges e on b.current_node = e.src
    left join recurring.bfs r
    on r.start_node = b.start_node
    and r.current_node = e.dst
    where r.distance is null

)

select 
    current_node as node,
    min(distance) as eq_distance

from bfs
group by 1
having count(distinct start_node) = 4
and min(distance) = max(distance)
