{{
    config(
        materialized='view',
        tags=['claims', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_claims', 'limit_overrides') }}
),
renamed as (
    select
        override_id,
        limit_id,
        customer_id          as patient_id,
        override_type,
        original_value,
        override_value,
        reason,
        approved_by,
        start_date,
        end_date,
        is_active,
        created_at
    from source
)

select * from renamed






