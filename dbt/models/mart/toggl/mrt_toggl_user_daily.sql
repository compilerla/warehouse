{{ config(materialized='table') }}

with timesheets as (
    select
        t.*,
        p.is_billable,
        p.effective_hourly_rate,
        p.days_active,
        up.resolved_rate_whole
    from {{ ref('base_toggl_timesheets') }} t
    left join {{ ref('dim_toggl_project') }} p
        on t.project_name = p.project_name
    left join {{ ref('dim_toggl_user_project') }} up
        on t.email = up.user_email
        and t.project_name = up.project_name
)

select
    d.date,
    d.year,
    d.month,
    d.day,
    d.week,
    d.day_of_week,
    d.is_weekend,
    d.is_month_start,
    d.is_month_end,
    d.quarter,
    d.year_quarter,
    d.year_month,
    email,
    sum(duration_hours) as total_hours,
    sum(case when is_billable then duration_hours end) as billable_hours,
    count(distinct project_name) as project_count,
    count(*) as entry_count,
    max(resolved_rate_whole) as resolved_rate_whole,
    max(effective_hourly_rate) as effective_hourly_rate,
    max(days_active) as days_active

from timesheets
left join {{ ref('dim_toggl_date') }} d
    on timesheets.date = d.date
group by d.date, d.year, d.month, d.day, d.week, d.day_of_week, d.is_weekend, d.is_month_start, d.is_month_end, d.quarter, d.year_quarter, d.year_month, email
