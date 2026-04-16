{{
    config(
        materialized='view',
        tags=['provider', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_provider', 'provider_licenses') }}
),
renamed as (
    select
        license_id,
        driver_id            as provider_id,
        license_number,
        license_class,
        issuing_state,
        issue_date,
        expiry_date,
        restrictions,
        endorsements,
        document_url,
        verification_status,
        verified_at,
        created_at,
        updated_at
    from source
)

select * from renamed






