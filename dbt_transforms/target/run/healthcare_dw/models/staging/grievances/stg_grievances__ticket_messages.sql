
  
  create view "food_delivery"."dev_staging"."stg_grievances__ticket_messages__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_SUPPORT"."ticket_messages"
)

select * from source
  );
