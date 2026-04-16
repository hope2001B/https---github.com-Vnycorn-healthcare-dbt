

with source as (
    select * from "healthcare"."RAW_RESTAURANT"."restaurant_holidays"
),
renamed as (
    select
        holiday_id,
        restaurant_id        as facility_id,
        location_id,
        holiday_name,
        holiday_date,
        is_closed,
        modified_open_time,
        modified_close_time,
        notes,
        created_at,
        updated_at
    from source
)

select * from renamed