
  
  create view "healthcare"."dev_staging"."stg_insurance_plans__new_member_benefits__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PROMOTIONS"."first_order_deals"
)

select * from source
  );
