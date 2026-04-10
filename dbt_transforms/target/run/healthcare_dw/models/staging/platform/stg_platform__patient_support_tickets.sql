
  
  create view "food_delivery"."dev_staging"."stg_platform__patient_support_tickets__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PLATFORM"."support_tickets"
)

select * from source
  );
