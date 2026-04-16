
  
  create view "healthcare"."dev_staging"."stg_analytics__app_events__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_ANALYTICS"."app_events"
),
renamed as (
    select
        event_id,
        event_type_id,
        customer_id          as patient_id,
        event_data,
        timestamp,
        created_at,
        session_id,
        event_name,
        platform,
        app_version,
        device_type,
        os_version
    from source
)

select * from renamed
  );
