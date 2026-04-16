
  
  create view "healthcare"."dev_staging"."stg_insurance_plans__deductible_thresholds__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."free_delivery_thresholds"
),
renamed as (
    select
        threshold_id,
        zone_id,
        min_order_amount,
        restaurant_id        as facility_id,
        is_active,
        created_at
    from source
)

select * from renamed
  );
