{{ config(materialized='table') }}

with timesheets as (
    select
        t.*,
        p.is_billable,
        p.effective_hourly_rate,
        up.resolved_rate_whole,
        up.resolved_labor_cost_whole
    from {{ ref('base_toggl_timesheets') }} t
    left join {{ ref('dim_toggl_project') }} p
        on t.project_name = p.project_name
    left join {{ ref('dim_toggl_user_project') }} up
        on t.email = up.user_email
        and t.project_name = up.project_name
)

select
    d.month,
    d.year,
    d.quarter,
    d.year_quarter,
    d.year_month,
    email,
    sum(duration_hours) as total_hours,
    sum(case when is_billable then duration_hours end) as billable_hours,
    sum(case when not is_billable then duration_hours end) as non_billable_hours,
    sum(case when is_billable then duration_hours end)
        / nullif(sum(duration_hours), 0) as billable_pct,
    count(distinct project_name) as project_count,
    avg(resolved_rate_whole) as avg_rate,
    sum(duration_hours * resolved_labor_cost_whole) as total_labor_cost,
    max(effective_hourly_rate) as effective_hourly_rate

from timesheets t
left join {{ ref('dim_toggl_date') }} d
    on t.date = d.date
group by d.month, d.year, d.quarter, d.year_quarter, d.year_month, email
