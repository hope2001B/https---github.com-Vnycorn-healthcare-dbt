{{
    config(
        materialized='view',
        tags=['patient', 'staging']
    )
}}
with source as (
    select * from {{ source('raw_patient', 'customer_dietary_restrictions') }}
),
renamed as (
    select
        restriction_id,
        customer_id as patient_id,
        restriction_type,
        restriction_name,
        null::varchar           as severity,
        null::date              as diagnosed_date,
        null::date              as resolved_date,
        is_active,
        null::boolean           as is_chronic,
        created_at,
        updated_at
    from source
)
select * from renamed
