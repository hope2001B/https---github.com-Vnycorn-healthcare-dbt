
  
  create view "food_delivery"."dev_staging"."stg_grievances__ticket_attachments__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_SUPPORT"."ticket_attachments"
)

select * from source
  );
