select
    cast(date as date) as date,
    hrv as hrv_ms
from {{ source('raw', 'raw_hrv') }}