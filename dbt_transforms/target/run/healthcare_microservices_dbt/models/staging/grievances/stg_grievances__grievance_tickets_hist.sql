
  
  create view "healthcare"."dev_staging"."stg_grievances__grievance_tickets_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_SUPPORT"."support_tickets_hist"
)

select * from source
  );
