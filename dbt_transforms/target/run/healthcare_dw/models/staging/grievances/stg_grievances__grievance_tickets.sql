
  
  create view "food_delivery"."dev_staging"."stg_grievances__grievance_tickets__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_SUPPORT"."support_tickets"
)

select * from source
  );
