
  
  create view "healthcare"."dev_staging"."stg_grievances__ticket_priorities__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_SUPPORT"."ticket_priorities"
)

select * from source
  );
