
  
  create view "food_delivery"."dev_staging"."stg_hospital__hospital_billing_rates_hist__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_RESTAURANT"."restaurant_commission_history"
)

select * from source
  );
