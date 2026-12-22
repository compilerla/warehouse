{{ config(materialized='table') }}

with base as (
    select
        pu.user_id,
        pu.project_id,
        u.email as user_email,
        p.name as project_name,
        p.client_name,
        p.is_billable as is_billable_project,
        coalesce(pu.rate, u.rate) / 100.0 as resolved_rate_whole,
        coalesce(pu.labor_cost, u.labor_cost) as resolved_labor_cost_whole
    from {{ ref('base_toggl_project_users') }} pu
    left join {{ ref('base_toggl_users') }} u
        on pu.user_id = u.user_id
    left join {{ ref('base_toggl_projects') }} p
        on pu.project_id = p.id
)

select * from base
