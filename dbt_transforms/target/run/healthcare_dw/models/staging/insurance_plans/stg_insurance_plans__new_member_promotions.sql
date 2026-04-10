
  
  create view "food_delivery"."dev_staging"."stg_insurance_plans__new_member_promotions__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PROMOTIONS"."new_user_promotions"
)

select * from source
  );
