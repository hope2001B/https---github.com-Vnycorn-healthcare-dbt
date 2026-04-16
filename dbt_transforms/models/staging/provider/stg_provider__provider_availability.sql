{{
    config(
        materialized='view',
        tags=['provider', 'staging']
    )
}}
with source as (
    select * from {{ source('raw_provider', 'provider_availability') }}
),
renamed as (
    select
        event_id                as availability_id,
        driver_id               as provider_id,
        null::varchar           as day_of_week,
        start_time,
        null::time              as end_time,
        null::varchar           as facility_id,
        null::varchar           as clinic_room,
        null::boolean           as is_telehealth,
        null::boolean           as is_available,
        reason                  as unavailability_reason,
        null::date              as effective_from,
        null::date              as effective_to,
        created_at,
        null::timestamp         as updated_at
    from source
)
select * from renamed
