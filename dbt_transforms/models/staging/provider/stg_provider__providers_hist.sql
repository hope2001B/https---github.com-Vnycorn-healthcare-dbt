{{
    config(
        materialized='view',
        tags=['provider', 'staging', 'history']
    )
}}

with source as (
    select * from {{ source('raw_provider', 'providers_hist') }}
),
renamed as (
    select
        hist_id,
        event_type,
        driver_id            as provider_id,
        event_data,
        event_timestamp,
        first_name,
        last_name,
        email,
        phone,
        status,
        rating_average,
        valid_from,
        valid_to,
        is_current,
        created_at
    from source
)

select * from renamed







