
  
  create view "healthcare"."dev_staging"."stg_grievances__ticket_messages_hist__dbt_tmp" as (
    

with source as (
    select * from "healthcare"."RAW_SUPPORT"."ticket_messages_hist"
)

select * from source
  );
