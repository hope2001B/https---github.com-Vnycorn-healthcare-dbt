{{
    config(
        materialized='view',
        tags=['provider', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_provider', 'provider_documents') }}
),
renamed as (
    select
        document_id,
        driver_id            as provider_id,
        document_type,
        document_number,
        issuing_authority,
        issue_date,
        expiry_date,
        document_url,
        verification_status,
        verified_at,
        verified_by,
        rejection_reason,
        created_at,
        updated_at
    from source
)

select * from renamed






