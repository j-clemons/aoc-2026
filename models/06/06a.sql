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

anchors as (

    select
        id as anchor_id,
        ax,
        ay

    from {{ ref('_06_anchors') }}

),

anchor_uv as (

    select
        anchor_id,
        (ax + ay) as au,
        (ax - ay) as av

    from anchors

),

bfs using key (anchor_id, node_id) as (

    select
        anchor_id,
        anchor_id as node_id,
        0 as dist

    from anchors

    union

    select
        b.anchor_id,
        e.dst,
        b.dist + 1

    from bfs b
    join edges e on b.node_id = e.src
    left join recurring.bfs r
    on r.anchor_id = b.anchor_id
    and r.node_id = e.dst

    where r.dist is null

),

node_bounds as (
    select 
        b.node_id,
        max(a.au - b.dist) as min_u,
        min(a.au + b.dist) as max_u,
        max(a.av - b.dist) as min_v,
        min(a.av + b.dist) as max_v
    from bfs b
    join anchor_uv a on b.anchor_id = a.anchor_id
    group by b.node_id
),

raw_candidates as (
    select 
        nb.node_id,
        (u.u + v.v) // 2 as x,
        (u.u - v.v) // 2 as y
    from node_bounds nb
    cross join LATERAL generate_series(nb.min_u, nb.max_u) as u(u)
    cross join LATERAL generate_series(nb.min_v, nb.max_v) as v(v)
    join bfs b on b.node_id = nb.node_id
    join anchor_uv a on b.anchor_id = a.anchor_id
    where abs(u.u % 2) = abs(v.v % 2)
    group by nb.node_id, u.u, v.v
    having bool_and(greatest(abs(u.u - a.au), abs(v.v - a.av)) = b.dist)
),

solved using key (node_id) as (
    select anchor_id as node_id, ax AS x, ay AS y
    from anchors

    UNIon

    select 
        c.node_id,
        min(c.x) as x,
        min(c.y) as y
    from raw_candidates c
    join edges e on c.node_id = e.src
    join solved s on e.dst = s.node_id
    left join recurring.solved r_id on r_id.node_id = c.node_id
    left join recurring.solved r_xy on r_xy.x = c.x AND r_xy.y = c.y
    where r_id.node_id is null
      and r_xy.node_id is null
      and abs(c.x - s.x) + abs(c.y - s.y) = 1
    group by c.node_id
    having count(distinct (c.x, c.y)) = 1
)
select * from solved where node_id = 2026
