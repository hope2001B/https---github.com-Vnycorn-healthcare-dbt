
  
  create view "food_delivery"."dev_staging"."stg_grievances__ticket_priorities__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_SUPPORT"."ticket_priorities"
)

select * from source
  );
