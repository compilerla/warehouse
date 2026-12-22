{{ config(materialized='table') }}

with timesheets as (
    select
        t.*,
        p.fixed_fee,
        p.estimated_hours,
        p.actual_hours,
        p.utilization_pct,
        p.status,
        p.is_overdue,
        p.days_active,
        p.days_since_updated,
        p.effective_hourly_rate,
        up.resolved_rate_whole
    from {{ ref('base_toggl_timesheets') }} t
    left join {{ ref('dim_toggl_project') }} p
        on t.project_name = p.project_name
    left join {{ ref('dim_toggl_user_project') }} up
        on t.email = up.user_email
        and t.project_name = up.project_name
)

select
    project_name,
    max(fixed_fee) as fixed_fee,
    max(estimated_hours) as estimated_hours,
    max(actual_hours) as actual_hours,
    sum(duration_hours * resolved_rate_whole) as billable_amount,
    max(fixed_fee) - sum(duration_hours * resolved_rate_whole) as remaining_budget,
    max(utilization_pct) as utilization_pct,
    max(status) as status,
    max(is_overdue) as is_overdue,
    max(days_active) as days_active,
    max(days_since_updated) as days_since_updated,
    max(effective_hourly_rate) as effective_hourly_rate

from timesheets
group by project_name
