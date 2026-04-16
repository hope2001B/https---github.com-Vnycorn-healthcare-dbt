
  
  create view "healthcare"."dev_staging"."stg_hospital__hospital_performance_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_RESTAURANT"."restaurant_performance_hist"
),
renamed as (
    select
        hist_id,
        restaurant_id        as facility_id,
        date,
        total_orders,
        gross_revenue,
        average_rating,
        snapshot_type,
        created_at
    from source
)

select * from renamed
  );
