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
    from src as o -- origin
    inner join src as h -- horizontal
        on (o.x != h.x and o.y == h.y)
    inner join src as v -- vertical
        on (o.x == v.x and o.y != v.y and abs(o.y - v.y) == abs(o.x - h.x))
    inner join src as a -- across
        on (h.x == a.x and v.y == a.y)

)

select count(*) as val
from distinct_squares
