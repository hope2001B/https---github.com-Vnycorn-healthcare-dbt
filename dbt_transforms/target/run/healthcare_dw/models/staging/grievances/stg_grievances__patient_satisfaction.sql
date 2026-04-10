
  
  create view "food_delivery"."dev_staging"."stg_grievances__patient_satisfaction__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_SUPPORT"."customer_satisfaction"
)

select * from source
  );
