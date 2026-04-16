
  
  create view "healthcare"."dev_staging"."stg_hospital__hospital_outreach_programs__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_RESTAURANT"."restaurant_promotions"
)

select * from source
  );
