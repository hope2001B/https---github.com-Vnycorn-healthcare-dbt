
  
  create view "healthcare"."dev_staging"."stg_analytics__session_data__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_ANALYTICS"."session_data"
),
renamed as (
    select
        session_id,
        customer_id          as patient_id,
        start_time,
        end_time,
        duration_seconds,
        page_views,
        events_count,
        platform,
        device_type,
        is_converted,
        order_id             as appointment_id
    from source
)

select * from renamed
  );
