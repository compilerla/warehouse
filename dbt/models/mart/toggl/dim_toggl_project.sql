{{ config(materialized='table') }}

select
    -- Raw columns
    id as project_id,
    workspace_id,
    client_id,
    name as project_name,
    is_private,
    is_active,
    is_billable,
    is_template,
    auto_estimates,
    estimated_hours,
    estimated_seconds,
    rate_whole,
    currency,
    template_id,
    fixed_fee,
    actual_hours,
    actual_seconds,
    client_name,
    start_date,
    end_date,
    status,
    wid,
    cid,
    has_fixed_fee,
    utilization_pct,
    updated_at,
    pull_date,

    -- Derived: project lifecycle
    datediff(pull_date, created_at) as days_active,
    datediff(end_date, pull_date) as days_remaining,
    end_date < pull_date and not is_active as is_overdue,
    end_date <= pull_date as is_ended,
    datediff(pull_date, updated_at) as days_since_updated,

    -- Derived: money (fixed_fee focused)
    case
        when fixed_fee is not null and actual_hours > 0 then fixed_fee / actual_hours
        else null
    end as effective_hourly_rate,

    -- Derived: engagement
    case
        when days_active > 0 then cast(actual_hours as float64) / cast(days_active as float64)
        else null
    end as avg_daily_hours

from {{ ref('base_toggl_projects') }}
