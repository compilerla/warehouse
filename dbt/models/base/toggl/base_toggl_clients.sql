{{ config(materialized='view') }}

select
    -- Raw columns
    cast(id as int64) as id,
    cast(archived as boolean) as is_archived,
    cast(name as string) as name,
    cast(at as datetime) as updated_at,
    cast(creator_id as int64) as creator_id,
    cast(pull_date as date) as pull_date,

from {{ source('raw_toggl', 'clients') }}
