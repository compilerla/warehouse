{{ config(materialized='table') }}

with timesheets as (
    select
        t.*,
        u.rate_whole,
        u.labor_cost,
        u.role,
        u.is_admin,
        u.admin_level,
        u.is_domain_user,
        u.timezone_region,
        p.effective_hourly_rate
    from {{ ref('base_toggl_timesheets') }} t
    left join {{ ref('dim_toggl_user') }} u
        on t.email = u.email
    left join {{ ref('dim_toggl_project') }} p
        on t.project_name = p.project_name
)

select
    email,
    max(rate_whole) as user_rate_whole,
    max(labor_cost) as labor_cost_whole,
    max(role) as role,
    max(is_admin) as is_admin,
    count(distinct project_name) as project_count,
    sum(duration_hours) as total_hours,
    max(effective_hourly_rate) as effective_hourly_rate,
    max(admin_level) as admin_level,
    max(is_domain_user) as is_domain_user,
    timezone_region

from timesheets
group by email, timezone_region
