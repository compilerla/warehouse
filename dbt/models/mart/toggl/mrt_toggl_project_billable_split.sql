{{ config(materialized='table') }}

with timesheets as (
    select
        t.*,
        p.is_billable,
        p.effective_hourly_rate
    from {{ ref('base_toggl_timesheets') }} t
    left join {{ ref('dim_toggl_project') }} p
        on t.project_name = p.project_name
)

select
    d.month,
    d.year,
    d.quarter,
    d.year_quarter,
    d.year_month,
    project_name,
    is_billable,
    sum(duration_hours) as total_hours,
    sum(case when is_billable then duration_hours end) as billable_hours,
    sum(case when not is_billable then duration_hours end) as non_billable_hours,
    max(effective_hourly_rate) as effective_hourly_rate

from timesheets t
left join {{ ref('dim_toggl_date') }} d
    on t.date = d.date
group by d.month, d.year, d.quarter, d.year_quarter, d.year_month, project_name, is_billable
