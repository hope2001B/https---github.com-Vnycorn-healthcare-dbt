{{
    config(
        materialized='view',
        tags=['healthcare_platform', 'staging']
    )
}}

with source as (
    select * from {{ source('RAW_PLATFORM', 'special_instructions') }}
),
renamed as (
    select
        instruction_id,
        order_id             as appointment_id,
        order_item_id,
        instruction_type,
        instruction_text,
        created_at
    from source
)

select * from renamed





