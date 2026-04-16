
  
  create view "healthcare"."dev_staging"."stg_analytics__app_events_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_ANALYTICS"."app_events_hist"
),
renamed as (
    select
        event_id,
        event_type_id,
        customer_id          as patient_id,
        event_data,
        event_timestamp,
        hist_id,
        valid_from,
        valid_to,
        operation
    from source
)

select * from renamed
  );
