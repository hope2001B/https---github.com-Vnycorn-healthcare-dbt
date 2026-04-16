
  
  create view "healthcare"."dev_staging"."stg_provider__provider_work_schedules__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_shifts"
),
renamed as (
    select
        shift_id,
        driver_id            as provider_id,
        shift_date,
        scheduled_start,
        scheduled_end,
        actual_start,
        actual_end,
        status,
        zone_id,
        break_minutes,
        deliveries_completed,
        earnings,
        created_at,
        updated_at
    from source
)

select * from renamed
  );
