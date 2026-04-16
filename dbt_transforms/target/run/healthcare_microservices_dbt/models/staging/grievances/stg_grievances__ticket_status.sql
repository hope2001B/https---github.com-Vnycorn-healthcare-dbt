
  
  create view "healthcare"."dev_staging"."stg_grievances__ticket_status__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_SUPPORT"."ticket_status"
)

select * from source
  );
