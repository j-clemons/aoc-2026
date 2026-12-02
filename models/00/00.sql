with raw as (
    select * from {{ ref('_00') }}
)

select col as val
from raw
