
  
  create view "healthcare"."dev_staging"."stg_provider__provider_compensation__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_earnings"
),
renamed as (
    select
        delivery_id,
        driver_id            as provider_id,
        order_id             as appointment_id,
        tip_amount,
        event_timestamp,
        earning_id,
        earning_type,
        earning_date,
        base_amount,
        distance_amount,
        time_amount,
        surge_amount,
        bonus_amount,
        total_amount,
        currency,
        status,
        created_at
    from source
)

select * from renamed
  );
