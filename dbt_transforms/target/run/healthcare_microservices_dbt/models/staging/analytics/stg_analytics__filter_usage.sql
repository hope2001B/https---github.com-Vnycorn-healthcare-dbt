
  
  create view "healthcare"."dev_staging"."stg_analytics__filter_usage__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_ANALYTICS"."filter_usage"
),
renamed as (
    select
        usage_id,
        filter_id,
        customer_id          as patient_id,
        filter_value,
        session_id,
        led_to_order,
        timestamp
    from source
)

select * from renamed
  );
