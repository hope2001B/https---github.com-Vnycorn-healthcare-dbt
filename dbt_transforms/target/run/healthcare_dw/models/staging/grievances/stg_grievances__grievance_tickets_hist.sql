
  
  create view "food_delivery"."dev_staging"."stg_grievances__grievance_tickets_hist__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_SUPPORT"."support_tickets_hist"
)

select * from source
  );
