
  
  create view "food_delivery"."dev_staging"."stg_hospital__hospital_accreditation_tiers__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_RESTAURANT"."restaurant_tiers"
)

select * from source
  );
