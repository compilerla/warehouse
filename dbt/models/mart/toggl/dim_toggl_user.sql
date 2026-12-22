{{ config(materialized='table') }}

select
    user_id,
    email,
    name as user_name,
    role,
    timezone,
    is_active,
    is_inactive,
    has_2fa,
    is_admin,
    rate_whole,
    labor_cost,
    updated_at,
    pull_date,

    -- Derived: staleness
    datediff(pull_date, updated_at) as days_since_updated,

    -- Derived: rate/labor cost presence
    rate_whole is not null as has_rate,
    labor_cost is not null as has_labor_cost,

    -- Derived: admin level
    case
        when organization_admin then 'organization_admin'
        when workspace_admin then 'workspace_admin'
        when admin then 'admin'
        else 'none'
    end as admin_level,

    -- Derived: domain
    email LIKE '%@compiler.la' as is_domain_user,

    -- Derived: timezone region
    case
        when timezone = 'America/Los_Angeles' then 'US_West'
        when timezone = 'America/Chicago' then 'US_Central'
        when timezone = 'America/New_York' then 'US_East'
        else 'Other'
    end as timezone_region

from {{ ref('base_toggl_users') }}
