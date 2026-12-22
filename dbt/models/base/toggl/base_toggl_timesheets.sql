{{ config(materialized='view') }}

with source as (
    select * from {{ source('raw_toggl', 'timesheets') }}
),

parsed as (
    select
        -- Raw columns (normalized to lowercase)
        cast("Email" as string) as email,
        cast("Project" as string) as project_name,
        cast("Task" as string) as task_name,
        cast("Client" as string) as client_name,
        cast("Start date" as date) as start_date,
        cast("Start time" as string) as start_time,
        cast("Duration" as string) as duration,
        cast("Description" as string) as description,
        cast("Tags" as string) as tags,

        -- Derived: start_datetime from date + start_time
        timestamp(
            cast("Start date" as date),
            cast("Start time" as string)
        ) as start_datetime,

        -- Derived: duration_seconds from HH:MM:SS
        (
            cast(split("Duration", ':')[safe_offset(0)] as int64) * 3600
            + cast(split("Duration", ':')[safe_offset(1)] as int64) * 60
            + cast(split("Duration", ':')[safe_offset(2)] as int64)
        ) as duration_seconds,

        -- Derived: duration_minutes (integer division)
        (
            cast(split("Duration", ':')[safe_offset(0)] as int64) * 60
            + cast(split("Duration", ':')[safe_offset(1)] as int64)
        ) as duration_minutes,

        -- Derived: duration_hours (float division)
        (
            cast(split("Duration", ':')[safe_offset(0)] as float64) * 3600
            + cast(split("Duration", ':')[safe_offset(1)] as float64) * 60
            + cast(split("Duration", ':')[safe_offset(2)] as float64)
        ) / 3600.0 as duration_hours,

        -- Derived: end_datetime
        timestamp_add(
            timestamp(
                cast("Start date" as date),
                cast("Start time" as string)
            ),
            interval (
                cast(split("Duration", ':')[safe_offset(0)] as int64) * 3600
                + cast(split("Duration", ':')[safe_offset(1)] as int64) * 60
                + cast(split("Duration", ':')[safe_offset(2)] as int64)
            ) second
        ) as end_datetime,

        -- Derived: end_time (HH:MM:SS from end_datetime)
        substr(
            format_timestamp('%H:%M:%S',
                timestamp_add(
                    timestamp(
                        cast("Start date" as date),
                        cast("Start time" as string)
                    ),
                    interval (
                        cast(split("Duration", ':')[safe_offset(0)] as int64) * 3600
                        + cast(split("Duration", ':')[safe_offset(1)] as int64) * 60
                        + cast(split("Duration", ':')[safe_offset(2)] as int64)
                    ) second
                )
            ),
            1, 8
        ) as end_time,

        -- pull_date from external table
        cast(pull_date as date) as pull_date

    from source
    where "Duration" is not null and "Duration" != ''
)

select * from parsed
