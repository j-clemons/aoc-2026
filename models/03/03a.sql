{{ config(static_analysis='baseline') }}
with raw as (

    select
        col,
        row_number() over () as y
    from {{ ref('_03') }}

),

src as (

    select
        y,
        unnest([i for i in range(0, length(col) + 1) if col[i] = '#']) as x
    from raw

),

distinct_squares as (

    select distinct
        list_sort([
            row(o.x, o.y),
            row(h.x, h.y),
            row(v.x, v.y),
            row(a.x, a.y),
        ]) as square
    from src as o
    inner join src as h
        on
            o.x < h.x
            and (o.x, o.y) is distinct from (h.x, h.y)
    inner join src as v
        on
            (o.x, o.y) is distinct from (v.x, v.y)
            and (h.x, h.y) is distinct from (v.x, v.y)
            and list_distance([o.x, o.y], [h.x, h.y])
            == list_distance([o.x, o.y], [v.x, v.y])
            and o.y > v.y
    inner join src as a
        on
            (h.x, h.y) is distinct from (a.x, a.y)
            and (v.x, v.y) is distinct from (a.x, a.y)
            and o.x < a.x
            and list_distance([o.x, o.y], [h.x, h.y])
            == list_distance([a.x, a.y], [h.x, h.y])
            and list_distance([o.x, o.y], [h.x, h.y])
            == list_distance([a.x, a.y], [v.x, v.y])
            and list_distance([o.x, o.y], [a.x, a.y])
            == list_distance([h.x, h.y], [v.x, v.y])

)

select count(*) as val
from distinct_squares
