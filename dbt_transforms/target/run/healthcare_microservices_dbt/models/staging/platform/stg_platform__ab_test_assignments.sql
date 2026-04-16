
  
  create view "healthcare"."dev_staging"."stg_platform__ab_test_assignments__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_PLATFORM"."ab_test_assignments"
)

select * from source
  );
