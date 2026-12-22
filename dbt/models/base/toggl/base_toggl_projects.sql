{{ config(materialized='view') }}

select
    -- Raw columns
    cast(id as int64) as id,
    cast(workspace_id as int64) as workspace_id,
    cast(client_id as int64) as client_id,
    cast(name as string) as name,
    cast(is_private as boolean) as is_private,
    cast(active as boolean) as is_active,
    cast(at as datetime) as updated_at,
    cast(created_at as datetime) as created_at,
    cast(server_deleted_at as datetime) as server_deleted_at,
    cast(color as string) as color,
    cast(billable as boolean) as is_billable,
    cast(template as boolean) as is_template,
    cast(auto_estimates as boolean) as auto_estimates,
    cast(estimated_hours as float64) as estimated_hours,
    cast(estimated_seconds as int64) as estimated_seconds,
    cast(rate as float64) as rate,
    cast(rate_last_updated as datetime) as rate_last_updated,
    cast(currency as string) as currency,
    cast(workspace_default_currency as string) as workspace_default_currency,
    cast(template_id as int64) as template_id,
    cast(fixed_fee as float64) as fixed_fee,
    cast(actual_hours as float64) as actual_hours,
    cast(actual_seconds as int64) as actual_seconds,
    cast(client_name as string) as client_name,
    cast(start_date as date) as start_date,
    cast(end_date as date) as end_date,
    cast(status as string) as status,
    cast(wid as int64) as wid,
    cast(cid as int64) as cid,
    cast(pull_date as date) as pull_date,

    -- Enriched columns
    rate / 100.0 as rate_whole,
    fixed_fee is not null and fixed_fee > 0 as has_fixed_fee,
    case
        when estimated_hours > 0 then actual_hours / estimated_hours
        else null
    end as utilization_pct

from {{ source('raw_toggl', 'projects') }}
