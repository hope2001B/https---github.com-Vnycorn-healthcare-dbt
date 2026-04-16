{{
    config(
        materialized='view',
        tags=['hospital', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_hospital', 'hospital_owners') }}
),
renamed as (
    select
        owner_id,
        restaurant_id        as facility_id,
        user_id,
        first_name,
        last_name,
        email,
        phone,
        ownership_percentage,
        is_primary_owner,
        title,
        ssn_last_four,
        date_of_birth,
        address_line1,
        address_line2,
        city,
        state,
        postal_code,
        country,
        identity_verified,
        background_check_status,
        created_at,
        updated_at
    from source
)

select * from renamed





