with raw as (
    select * from {{ ref('_01') }}
),

agg as (
    select
        col,
        count(*) as ct
    from raw
    group by col
    order by ct desc
    limit 3
)

select product(col) as val

from agg
