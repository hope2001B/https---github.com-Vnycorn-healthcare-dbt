
  
  create view "healthcare"."dev_staging"."stg_grievances__ticket_messages__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_SUPPORT"."ticket_messages"
)

select * from source
  );
