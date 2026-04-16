

with source as (
    select * from "healthcare"."RAW_PLATFORM"."platform_fees"
),
renamed as (
    select
        fee_id,
        order_id             as appointment_id,
        fee_type,
        amount,
        percentage,
        base_amount,
        description,
        created_at
    from source
)

select * from renamed