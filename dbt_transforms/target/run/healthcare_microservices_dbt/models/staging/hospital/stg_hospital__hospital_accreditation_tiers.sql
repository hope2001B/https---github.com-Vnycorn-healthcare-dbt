
  
  create view "healthcare"."dev_staging"."stg_hospital__hospital_accreditation_tiers__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_RESTAURANT"."restaurant_tiers"
)

select * from source
  );
