
  
  create view "healthcare"."dev_staging"."stg_hospital__hospital_fee_waivers__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_RESTAURANT"."restaurant_discounts"
),
renamed as (
    select
        discount_id,
        restaurant_id        as facility_id,
        discount_name,
        discount_type,
        discount_value,
        applies_to,
        item_ids,
        category_ids,
        minimum_quantity,
        minimum_amount,
        start_date,
        end_date,
        is_active,
        created_at,
        updated_at
    from source
)

select * from renamed
  );
