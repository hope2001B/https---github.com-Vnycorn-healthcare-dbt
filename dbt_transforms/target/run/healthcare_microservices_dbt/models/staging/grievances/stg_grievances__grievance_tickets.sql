
  
  create view "healthcare"."dev_staging"."stg_grievances__grievance_tickets__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_SUPPORT"."support_tickets"
)

select * from source
  );
