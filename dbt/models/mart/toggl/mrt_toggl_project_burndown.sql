{{ config(materialized='table') }}

with timesheets as (
    select
        t.*,
        p.fixed_fee,
        p.is_ended,
        p.effective_hourly_rate,
        up.resolved_rate_whole
    from {{ ref('base_toggl_timesheets') }} t
    left join {{ ref('dim_toggl_project') }} p
        on t.project_name = p.project_name
    left join {{ ref('dim_toggl_user_project') }} up
        on t.email = up.user_email
        and t.project_name = up.project_name
),

monthly as (
    select
        d.month,
        project_name,
        sum(duration_hours * resolved_rate_whole) as monthly_billable_amount
    from timesheets t
    left join {{ ref('dim_toggl_date') }} d
        on t.date = d.date
    group by d.month, project_name
)

select
    project_name,
    max(fixed_fee) as fixed_fee,
    sum(monthly_billable_amount) as cumulative_billable_amount,
    max(fixed_fee) - sum(monthly_billable_amount) as remaining_budget,
    max(is_ended) as is_ended,
    max(effective_hourly_rate) as effective_hourly_rate

from monthly
group by project_name
