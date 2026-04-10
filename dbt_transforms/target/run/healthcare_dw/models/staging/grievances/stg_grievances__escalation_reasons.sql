
  
  create view "food_delivery"."dev_staging"."stg_grievances__escalation_reasons__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_SUPPORT"."escalation_reasons"
)

select * from source
  );
