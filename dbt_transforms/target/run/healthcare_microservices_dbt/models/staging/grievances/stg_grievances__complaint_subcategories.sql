
  
  create view "healthcare"."dev_staging"."stg_grievances__complaint_subcategories__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_SUPPORT"."complaint_subcategories"
)

select * from source
  );
