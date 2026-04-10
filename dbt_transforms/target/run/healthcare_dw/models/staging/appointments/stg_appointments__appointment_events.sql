
  
  create view "food_delivery"."dev_staging"."stg_appointments__appointment_events__dbt_tmp" as (
    
with source as (
    select * from "food_delivery"."RAW_ORDERS"."order_events"
),
renamed as (
    select
        event_id,
        order_id     as appointment_id,
        event_type,
        event_data,
        event_timestamp,
        ingested_at
    from source
)
select * from renamed
  );
