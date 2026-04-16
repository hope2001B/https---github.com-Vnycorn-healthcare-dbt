

with source as (
    select * from "healthcare"."RAW_MARKETING"."push_opens"
),
renamed as (
    select
        open_id,
        promo_id,
        customer_id          as patient_id,
        send_id,
        discount_amount,
        event_timestamp,
        opened_at,
        action_taken
    from source
)

select * from renamed