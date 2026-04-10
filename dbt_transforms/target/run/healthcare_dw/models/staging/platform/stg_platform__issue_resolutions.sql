
  
  create view "food_delivery"."dev_staging"."stg_platform__issue_resolutions__dbt_tmp" as (
    

with source as (
    select * from "food_delivery"."RAW_PLATFORM"."issue_resolutions"
)

select * from source
  );
