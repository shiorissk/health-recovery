select
    cast(start as date) as date,
    trimp
from {{ source('raw', 'raw_daily_trimp') }}