
  
  create view "food_delivery"."dev_staging"."stg_grievances__staff_assignments_hist__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_SUPPORT"."agent_assignments_hist"
)

select * from source
  );
