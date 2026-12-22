{{ config(materialized='view') }}

select
    cast(id as int64) as id,
    cast(name as string) as name,
    cast(at as datetime) as updated_at,
    cast(creator_id as int64) as creator_id,
    true as is_active,
    cast(pull_date as date) as pull_date

from {{ source('raw_toggl', 'tags') }}
