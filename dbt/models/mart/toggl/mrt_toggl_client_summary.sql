{{ config(materialized='table') }}

with timesheets as (
    select
        t.*,
        p.is_billable,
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
    client_name,
    sum(duration_hours) as total_hours,
    sum(case when is_billable then duration_hours end) as billable_hours,
    sum(case when is_billable then duration_hours * resolved_rate_whole end) as billable_amount,
    count(distinct project_name) as project_count,
    count(distinct email) as user_count,
    count(distinct d.month) as active_months,
    max(effective_hourly_rate) as effective_hourly_rate,
    d.year,
    d.quarter,
    d.year_quarter,
    d.year_month

from timesheets t
left join {{ ref('dim_toggl_date') }} d
    on t.date = d.date
group by client_name, d.year, d.quarter, d.year_quarter, d.year_month
