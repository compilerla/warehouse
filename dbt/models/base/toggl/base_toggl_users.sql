{{ config(materialized='view') }}

select
    -- Raw columns
    cast(email as string) as email,
    cast(name as string) as name,
    cast(at as datetime) as updated_at,
    cast(id as int64) as id,
    cast(user_id as int64) as user_id,
    cast(uid as string) as uid,
    cast(workspace_id as int64) as workspace_id,
    cast(wid as int64) as wid,
    cast(group_ids as string) as group_ids,
    cast(role as string) as role,
    cast(labor_cost as float64) as labor_cost,
    cast(labor_cost_last_updated as datetime) as labor_cost_last_updated,
    cast(rate as float64) as rate,
    cast(rate_last_updated as datetime) as rate_last_updated,
    cast(timezone as string) as timezone,
    cast(active as boolean) as is_active,
    cast(inactive as boolean) as is_inactive,
    cast(two_factor_auth_enabled as boolean) as has_2fa,
    cast(admin as boolean) as admin,
    cast(organization_admin as boolean) as organization_admin,
    cast(workspace_admin as boolean) as workspace_admin,
    cast(avatar_file_name as string) as avatar_file_name,
    cast(pull_date as date) as pull_date,

    -- Enriched columns
    rate / 100.0 as rate_whole,
    admin or organization_admin or workspace_admin as is_admin

from {{ source('raw_toggl', 'users') }}
