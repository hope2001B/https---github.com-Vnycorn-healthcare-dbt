
  
  create view "healthcare"."dev_staging"."stg_grievances__ticket_attachments__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_SUPPORT"."ticket_attachments"
)

select * from source
  );
