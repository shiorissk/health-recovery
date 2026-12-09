select
    cast(date as date) as date,
    rhr as resting_hr
from {{ source('raw', 'raw_resting_hr') }}