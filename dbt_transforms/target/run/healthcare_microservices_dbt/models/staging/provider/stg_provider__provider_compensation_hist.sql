
  
  create view "healthcare"."dev_staging"."stg_provider__provider_compensation_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_earnings_hist"
),
renamed as (
    select
        earning_id,
        driver_id            as provider_id,
        order_id             as appointment_id,
        earning_type,
        total_amount,
        event_timestamp,
        hist_id,
        status,
        valid_from,
        valid_to,
        is_current,
        created_at
    from source
)

select * from renamed
  );
