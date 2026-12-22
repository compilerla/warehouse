{{ config(materialized='table') }}

select
    id as client_id,
    is_archived as is_active,
    name as client_name,
    updated_at as updated_at,
    creator_id,
    pull_date

from {{ ref('base_toggl_clients') }}
