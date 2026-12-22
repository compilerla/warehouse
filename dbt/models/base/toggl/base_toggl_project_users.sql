{{ config(materialized='view') }}

with project_users as (
    select * from {{ source('raw_toggl', 'project_users') }}
),

users as (
    select user_id, rate, labor_cost from {{ ref('base_toggl_users') }}
)

select
    pu.id,
    pu.user_id,
    pu.project_id,
    pu.workspace_id,
    pu.rate,
    pu.labor_cost,
    u.rate / 100.0 as default_rate_whole,
    u.labor_cost as default_labor_cost_whole,
    cast(pu.pull_date as date) as pull_date

from project_users pu
left join users u
    on pu.user_id = u.user_id
