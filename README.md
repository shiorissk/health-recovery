# health-recovery

Does a hard training day show up in my recovery over the following days? This project uses five years of my own Apple Watch data (resting heart rate, heart rate variability and about 2,300 workouts) to find out.

The analysis started in a Python notebook. I'm now rebuilding the data preparation as an **ELT pipeline with dbt and DuckDB**, so that each transformation is a small, tested SQL model.

## How the data flows

```
export.xml  ->  notebook (parse with Python)  ->  DuckDB raw tables  ->  dbt models  ->  charts
```

The notebook parses the Apple Health XML into pandas DataFrames and writes the daily resting HR and HRV into `health.duckdb` as `raw_resting_hr` and `raw_hrv`.

In `health_dbt/` there are two layers so far:

- `staging/`: `stg_resting_hr` and `stg_hrv` just cast the timestamps to dates and rename the columns (`resting_hr`, `hrv_ms`).
- `marts/`: `daily_metrics` joins them into one row per day.

Each model has `unique` / `not_null` tests on the date column (8 tests at the moment). `dbt build` runs the models and the tests together.

## The data

About five years of Apple Watch data (Nov 2019 to Oct 2026). The best period is Dec 2019 to Oct 2024, after that there are more gaps. There are roughly 656,000 heart rate samples and 2,300 workouts, mostly walking, yoga, strength training, cycling and tennis.

The export and the database file are not in the repo since it's my personal health data.

## What I did in the notebook

To get a training load for each workout I used Banister's TRIMP (with the constants for women):

```
TRIMP = D * dHR * 0.86 * exp(1.67 * dHR)
dHR   = (HR_avg - HR_rest) / (HR_max - HR_rest)
```

D is the duration in minutes. I set HR_rest to 51 (my median resting HR) and HR_max to 180. HR_max is a guess based on the highest values I could find in the data, so I want to check later how much the results change with 175 or 185.

From daily TRIMP I calculated acute load (7-day rolling mean) and chronic load (42-day rolling mean).

For recovery I looked at how much resting HR and HRV differ from my own baseline (the previous 30 days). Then I took the hardest 10 % of training days (180 days) and averaged that difference from 2 days before to 5 days after each one.

## What I found (so far)

Over the years my HRV has gone down (median 67 ms in 2020, 56 ms in 2025-26) and resting HR has gone up (47 to 58 bpm).

The result I didn't expect: my resting HR is about 1 bpm lower the day *before* a hard training day, and it doesn't really go up afterwards.

HRV dips a little (about 1 ms) on the hard day and the next day and is slightly higher 3 to 5 days later, but the effect is small compared to the noise.

Things to keep in mind:
- Heart rate is sampled quite rarely during workouts (median 3 samples per workout), so TRIMP is a rough estimate for many of them.
- HR_max is estimated, not measured.
- This is one person and observational data, so it shows patterns, not cause and effect.

## Running it

You need Python with `pandas`, `matplotlib`, `duckdb` and `dbt-duckdb`.

1. Put your Apple Health export in `apple_health_export/export.xml`.
2. Run the notebook. The last cell creates `health.duckdb`.
3. Add a profile to `~/.dbt/profiles.yml`:
   ```yaml
   health_dbt:
     target: dev
     outputs:
       dev:
         type: duckdb
         path: /absolute/path/to/health.duckdb
   ```
4. Run:
   ```bash
   cd health_dbt
   dbt build
   ```
