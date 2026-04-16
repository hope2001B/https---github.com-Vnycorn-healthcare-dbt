
  
  create view "healthcare"."dev_staging"."stg_analytics__attribution_events__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_ANALYTICS"."attribution_events"
),
renamed as (
    select
        attribution_id,
        order_id             as appointment_id,
        model_id,
        channel,
        touchpoint_order,
        attribution_weight,
        attributed_revenue,
        created_at
    from source
)

select * from renamed
  );
