
  
  create view "healthcare"."dev_staging"."stg_hospital__hospital_outreach_programs__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_RESTAURANT"."restaurant_promotions"
),
renamed as (
    select
        promotion_id,
        restaurant_id        as facility_id,
        promotion_name,
        promotion_type,
        description,
        discount_type,
        discount_value,
        minimum_order,
        maximum_discount,
        promo_code,
        start_date,
        end_date,
        usage_limit,
        usage_count,
        per_customer_limit,
        is_active,
        is_stackable,
        target_audience,
        terms_conditions,
        created_at,
        updated_at
    from source
)

select * from renamed
  );
