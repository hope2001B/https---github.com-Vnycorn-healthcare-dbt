
  
  create view "healthcare"."dev_staging"."stg_provider__provider_performance__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_DRIVER"."driver_performance"
),
renamed as (
    select
        performance_id,
        driver_id            as provider_id,
        period_start,
        period_end,
        total_deliveries,
        on_time_deliveries,
        late_deliveries,
        cancelled_deliveries,
        acceptance_rate,
        completion_rate,
        on_time_rate,
        average_rating,
        total_ratings,
        total_complaints,
        total_compliments,
        online_hours,
        active_hours,
        created_at
    from source
)

select * from renamed
  );
