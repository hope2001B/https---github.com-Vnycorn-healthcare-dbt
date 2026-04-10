
  
  create view "food_delivery"."dev_staging"."stg_grievances__ticket_status__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_SUPPORT"."ticket_status"
)

select * from source
  );
