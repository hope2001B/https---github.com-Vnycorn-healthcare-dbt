
  
  create view "food_delivery"."dev_staging"."stg_insurance_plans__plan_codes_hist__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PROMOTIONS"."promo_codes_hist"
)

select * from source
  );
