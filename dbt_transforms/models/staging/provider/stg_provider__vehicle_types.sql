{{
    config(
        materialized='view',
        tags=['provider', 'staging']
    )
}}

with source as (
    select * from {{ source('raw_provider', 'vehicle_inspections') }}
),
renamed as (
    select
        inspection_id,
        vehicle_id,
        driver_id            as provider_id,
        inspection_type,
        inspection_date,
        inspector_id,
        inspector_name,
        overall_result,
        exterior_condition,
        interior_condition,
        lights_working,
        brakes_condition,
        tires_condition,
        notes,
        next_inspection_due,
        created_at
    from source
)

select * from renamed






