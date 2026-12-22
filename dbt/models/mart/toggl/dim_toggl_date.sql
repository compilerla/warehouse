{{ config(materialized='table') }}

with dates as (
    select date
    from unnest(generate_date_array('2023-01-01', '2030-12-31')) as date
)

select
    date,
    cast(extract(year from date) as int64) as year,
    cast(extract(month from date) as int64) as month,
    cast(extract(day from date) as int64) as day,
    cast(extract(week from date) as int64) as week,
    dayname(date) as day_of_week,
    extract(dayofweek from date) in (1, 7) as is_weekend,
    extract(day from date) = 1 as is_month_start,
    extract(day from date) = day(last_day(date)) as is_month_end,
    cast(extract(quarter from date) as int64) as quarter,
    format('%04d-%02d', extract(year from date), extract(month from date)) as year_month,
    format('%04d-%01d', extract(year from date), extract(quarter from date)) as year_quarter

from dates
