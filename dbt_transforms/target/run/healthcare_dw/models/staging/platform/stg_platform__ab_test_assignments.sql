
  
  create view "food_delivery"."dev_staging"."stg_platform__ab_test_assignments__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PLATFORM"."ab_test_assignments"
)

select * from source
  );
