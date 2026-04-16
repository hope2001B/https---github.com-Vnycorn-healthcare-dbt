{{
    config(
        materialized='view',
        tags=['provider', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_provider', 'provider_equipment') }}
),
renamed as (
    select
        equipment_id,
        driver_id            as provider_id,
        equipment_type,
        equipment_name,
        serial_number,
        issued_date,
        return_date,
        condition_at_issue,
        condition_at_return,
        deposit_amount,
        deposit_returned,
        status,
        created_at
    from source
)

select * from renamed






