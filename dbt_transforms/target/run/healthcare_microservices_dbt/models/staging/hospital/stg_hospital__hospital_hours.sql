
  
  create view "healthcare"."dev_staging"."stg_hospital__hospital_hours__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_RESTAURANT"."restaurant_hours"
),
renamed as (
    select
        hours_id,
        restaurant_id        as facility_id,
        location_id,
        day_of_week,
        open_time,
        close_time,
        is_closed,
        is_24_hours,
        delivery_open_time,
        delivery_close_time,
        pickup_open_time,
        pickup_close_time,
        kitchen_open_time,
        kitchen_close_time,
        effective_from,
        effective_to,
        created_at,
        updated_at
    from source
)

select * from renamed
  );
