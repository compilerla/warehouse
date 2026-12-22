{{ config(materialized='table') }}

with timesheets as (
    select
        t.*,
        p.effective_hourly_rate,
        up.resolved_rate_whole,
        up.resolved_labor_cost_whole
    from {{ ref('base_toggl_timesheets') }} t
    left join {{ ref('dim_toggl_project') }} p
        on t.project_name = p.project_name
    left join {{ ref('dim_toggl_user_project') }} up
        on t.email = up.user_email
        and t.project_name = up.project_name
),

tagged as (
    select
        t.*,
        trim(tag) as tag_name
    from timesheets t,
    unnest(split(t.tags, ',')) as tag
    where t.tags is not null and t.tags != ''
)

select
    tag_name,
    sum(duration_hours) as total_hours,
    count(*) as entry_count,
    count(distinct email) as distinct_users,
    count(distinct project_name) as distinct_projects,
    min(date) as first_used,
    max(date) as last_used,
    count(distinct d.month) as active_months,
    max(effective_hourly_rate) as effective_hourly_rate,
    d.year,
    d.quarter,
    d.year_quarter,
    d.year_month

from tagged t
left join {{ ref('dim_toggl_date') }} d
    on t.date = d.date
group by tag_name, d.year, d.quarter, d.year_quarter, d.year_month
