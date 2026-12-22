{{ config(materialized='table') }}

with timesheets as (
    select
        t.*,
        p.is_billable,
        p.effective_hourly_rate,
        p.is_overdue,
        p.days_active,
        p.days_since_updated,
        up.resolved_rate_whole,
        up.resolved_labor_cost_whole,
        u.admin_level,
        u.is_domain_user,
        u.timezone_region
    from {{ ref('base_toggl_timesheets') }} t
    left join {{ ref('dim_toggl_project') }} p
        on t.project_name = p.project_name
    left join {{ ref('dim_toggl_user_project') }} up
        on t.email = up.user_email
        and t.project_name = up.project_name
    left join {{ ref('dim_toggl_user') }} u
        on t.email = u.email
)

select
    project_name,
    count(distinct email) as user_count,
    count(distinct role) as distinct_roles,
    avg(resolved_rate_whole) as avg_rate,
    sum(duration_hours * resolved_labor_cost_whole) as total_labor_cost,
    max(effective_hourly_rate) as effective_hourly_rate,
    max(is_overdue) as is_overdue,
    max(days_active) as days_active,
    max(days_since_updated) as days_since_updated,
    max(admin_level) as admin_level,
    max(is_domain_user) as is_domain_user,
    timezone_region

from timesheets
group by project_name, timezone_region
