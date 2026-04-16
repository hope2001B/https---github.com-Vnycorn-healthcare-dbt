
  
  create view "healthcare"."dev_staging"."stg_grievances__ticket_categories__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_SUPPORT"."ticket_categories"
)

select * from source
  );
