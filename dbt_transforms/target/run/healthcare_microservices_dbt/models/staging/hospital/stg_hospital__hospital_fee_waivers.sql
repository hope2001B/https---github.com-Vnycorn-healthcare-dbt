
  
  create view "healthcare"."dev_staging"."stg_hospital__hospital_fee_waivers__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_RESTAURANT"."restaurant_discounts"
)

select * from source
  );
