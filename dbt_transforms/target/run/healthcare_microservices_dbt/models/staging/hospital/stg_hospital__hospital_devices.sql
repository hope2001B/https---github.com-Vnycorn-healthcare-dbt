
  
  create view "healthcare"."dev_staging"."stg_hospital__hospital_devices__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_RESTAURANT"."restaurant_devices"
),
renamed as (
    select
        device_id,
        restaurant_id        as facility_id,
        location_id,
        device_type,
        device_name,
        device_model,
        serial_number,
        os_version,
        app_version,
        status,
        last_seen_at,
        last_order_at,
        ip_address,
        mac_address,
        created_at,
        updated_at
    from source
)

select * from renamed
  );
