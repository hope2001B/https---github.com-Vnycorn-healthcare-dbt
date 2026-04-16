
  
  create view "healthcare"."dev_staging"."stg_provider__provider_practice_locations__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_locations"
),
renamed as (
    select
        location_id,
        driver_id            as provider_id,
        latitude,
        longitude,
        accuracy_meters,
        created_at,
        altitude_meters,
        speed_mph,
        heading,
        battery_level,
        is_online,
        is_on_delivery,
        order_id             as appointment_id,
        recorded_at
    from source
)

select * from renamed
  );
