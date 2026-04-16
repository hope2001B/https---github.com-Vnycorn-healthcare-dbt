
  
  create view "healthcare"."dev_staging"."stg_insurance_plans__plan_benefits__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."bundle_deals"
),
renamed as (
    select
        bundle_id,
        name,
        description,
        original_price,
        bundle_price,
        savings_percentage,
        restaurant_id        as facility_id,
        is_active,
        created_at
    from source
)

select * from renamed
  );
