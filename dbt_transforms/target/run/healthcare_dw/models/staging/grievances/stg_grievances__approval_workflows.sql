
  
  create view "food_delivery"."dev_staging"."stg_grievances__approval_workflows__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_SUPPORT"."approval_workflows"
)

select * from source
  );
