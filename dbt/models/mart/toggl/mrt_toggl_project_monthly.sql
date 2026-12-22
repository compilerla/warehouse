{{ config(materialized='table') }}

with timesheets as (
    select
        t.*,
        p.is_billable,
        p.effective_hourly_rate,
        p.days_active,
        up.resolved_rate_whole,
        p.estimated_hours,
        p.utilization_pct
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
    project_name,
    sum(duration_hours) as total_hours,
    sum(case when is_billable then duration_hours end) as billable_hours,
    sum(case when is_billable then duration_hours * resolved_rate_whole end) as billable_amount,
    count(distinct email) as user_count,
    count(*) as entry_count,
    max(estimated_hours) as estimated_hours,
    max(utilization_pct) as utilization_pct,
    max(effective_hourly_rate) as effective_hourly_rate,
    max(days_active) as days_active

from timesheets t
left join {{ ref('dim_toggl_date') }} d
    on t.date = d.date
group by d.month, d.year, d.quarter, d.year_quarter, d.year_month, project_name
