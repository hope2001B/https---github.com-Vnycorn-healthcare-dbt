{{
    config(
        materialized='view',
        tags=['patient', 'staging']
    )
}}
with source as (
    select * from {{ source('raw_patient', 'customer_addresses') }}
),
renamed as (
    select
        address_id,
        customer_id as patient_id,
        null::varchar           as address_type,
        street_address          as event_data,
        null::varchar           as language_preference,
        null::varchar           as city,
        null::varchar           as state,
        null::varchar           as postal_code,
        null::varchar           as country,
        is_default              as is_primary,
        null::boolean           as is_active,
        created_at,
        updated_at
    from source
)
select * from renamed
