
  
  create view "healthcare"."dev_staging"."stg_hospital__hospital_billing_rates_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_RESTAURANT"."restaurant_commission_history"
)

select * from source
  );
