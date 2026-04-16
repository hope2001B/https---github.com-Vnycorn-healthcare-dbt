{{
    config(
        materialized='view',
        tags=['hospital', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_hospital', 'hospital_certifications') }}
),
renamed as (
    select
        certification_id,
        restaurant_id        as facility_id,
        certification_type,
        certification_name,
        issuing_authority,
        certificate_number,
        issue_date,
        expiry_date,
        status,
        document_url,
        verified,
        verified_by,
        verified_at,
        created_at,
        updated_at
    from source
)

select * from renamed





