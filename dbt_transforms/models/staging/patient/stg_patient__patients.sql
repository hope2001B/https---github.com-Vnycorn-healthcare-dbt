{{
    config(
        materialized='view',
        tags=['patient', 'staging']
    )
}}
with source as (
    select * from {{ source('raw_patients', 'patients') }}
),
renamed as (
    select
        customer_id         as patient_id,
        customer_id as patient_id,
        first_name,
        last_name,
        first_name || ' ' || last_name as full_name,
        date_of_birth,
        null::integer       as age,
        gender,
        email,
        phone,
        language_preference,
        timezone,
        account_status,
        null::varchar       as status,
        email_verified,
        phone_verified,
        identity_verified,
        null::varchar       as referred_by_patient_id,
        created_at,
        updated_at,
        deleted_at
    from source
)
select * from renamed
