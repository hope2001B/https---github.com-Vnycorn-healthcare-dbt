
  
  create view "healthcare"."dev_staging"."stg_hospital__hospital_performance__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_RESTAURANT"."restaurant_performance"
),
renamed as (
    select
        performance_id,
        restaurant_id        as facility_id,
        date,
        total_orders,
        completed_orders,
        cancelled_orders,
        rejected_orders,
        gross_revenue,
        net_revenue,
        average_order_value,
        average_prep_time,
        average_rating,
        new_customers,
        repeat_customers,
        acceptance_rate,
        cancellation_rate,
        on_time_rate,
        created_at,
        updated_at
    from source
)

select * from renamed
  );
