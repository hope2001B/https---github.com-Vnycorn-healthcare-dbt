
  
  create view "food_delivery"."dev_staging"."stg_insurance_plans__new_member_benefits__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PROMOTIONS"."first_order_deals"
)

select * from source
  );
