

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."limited_time_offers"
),
renamed as (
    select
        offer_id,
        name,
        description,
        offer_type,
        discount_value,
        restaurant_id        as facility_id,
        start_time,
        end_time,
        is_active,
        created_at
    from source
)

select * from renamed