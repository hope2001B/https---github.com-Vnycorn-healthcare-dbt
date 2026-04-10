
  
  create view "food_delivery"."dev_staging"."stg_grievances__staff_assignments__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_SUPPORT"."agent_assignments"
)

select * from source
  );
