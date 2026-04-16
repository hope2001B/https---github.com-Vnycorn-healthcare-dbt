{{
    config(
        materialized='view',
        tags=['provider', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_provider', 'provider_certifications') }}
),
renamed as (
    select
        certification_id,
        driver_id            as provider_id,
        certification_type,
        certification_name,
        issuing_organization,
        issue_date,
        expiry_date,
        certificate_number,
        document_url,
        is_required,
        status,
        created_at
    from source
)

select * from renamed






