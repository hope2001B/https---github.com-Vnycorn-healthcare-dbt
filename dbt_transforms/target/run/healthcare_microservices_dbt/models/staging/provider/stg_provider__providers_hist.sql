
  
  create view "healthcare"."dev_staging"."stg_provider__providers_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."drivers_hist"
),
renamed as (
    select
        hist_id,
        event_type,
        driver_id            as provider_id,
        event_data,
        event_timestamp,
        first_name,
        last_name,
        email,
        phone,
        status,
        rating_average,
        valid_from,
        valid_to,
        is_current,
        created_at
    from source
)

select * from renamed
  );
