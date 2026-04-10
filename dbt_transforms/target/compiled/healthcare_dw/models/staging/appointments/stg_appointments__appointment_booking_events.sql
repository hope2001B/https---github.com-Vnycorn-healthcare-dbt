
with source as (
    select * from "food_delivery"."RAW_ORDERS"."checkout_events"
),
renamed as (
    select
        event_id,
        order_id          as appointment_id,
        null::varchar     as event_type,
        null::varchar     as event_data,
        event_timestamp
    from source
)
select * from renamed