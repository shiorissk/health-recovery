SELECT COALESCE(r.date, h.date) AS date, r.resting_hr, h.hrv_ms
FROM {{ ref('stg_resting_hr') }} as r
FULL JOIN  {{ ref('stg_hrv') }} as h
ON r.date = h.date
   