
  
  create view "food_delivery"."dev_staging"."stg_platform__patient_support_messages__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PLATFORM"."support_messages"
)

select * from source
  );
